-- One-time master construction, run with Aseprite -b. Export saved edits separately.
local root=assert(app.params.root)
local path=root.."/tools/aseprite/hero/"
local target=assert(app.params.dest)
local P=dofile(path.."layout.lua")
local ink={}
for name,hex in pairs(dofile(path.."palette.lua")) do
 local c=tonumber(hex,16)
 ink[name]=app.pixelColor.rgba(c>>16,(c>>8)&255,c&255,255)
end
local parts={}
for _,source in ipairs{"base","steel","swords","seals"} do
 dofile(path..source..".lua")(function(group,id,x,y,grid)
  parts[#parts+1]={group,id,x,y,grid}
 end)
end

local function paint(n,f,key,x0,y0,grid)
 local im=Image(P.w,P.h,ColorMode.RGB)
 local slot=key:match("^([^_]+)_")
 local arm=(slot=="arms" or slot=="off" or slot=="weapon")
 local special=(P.heads[n] or {})[key]
 if special then x0,y0,grid=table.unpack(special) end
 local handheld=slot=="weapon" or slot=="off"
 local joint=slot=="off" and 6 or 10
 local jx,jy=table.unpack(P.joints[joint])
 local ax,ay=P.point(n,joint,f)
 local function put(x,y,c)
  if c then im:drawPixel(x,y,c) end
 end
 local row=0
 for line in grid:gmatch("[^\n\r]+") do
  local y=y0+row
  for col=1,#line do
   local x=x0+col-1
   local color=line:sub(col,col)
   local c=ink[color]
   assert(c or color=="." or color==" ","Unknown shade "..color)
   if key=="head_0_head" and f==5 and color=="v" then c=ink.p end
   if slot=="icon" then
    put(P.ox+x,P.oy-10+y,c)
   elseif handheld then
    -- Protect the temper line and guard from seam edits. Shorten only the
    -- last full blade segment in the small study.
    local endx=({weapon_1_levy_sword=33,weapon_2_sentinels_edge=41,weapon_3_vesper=48})[key]
    if n==48 and endx and x>=endx then
     if x>=endx+3 then put(ax+x-jx-3,ay+y-jy-1,c) end
    else
     put(ax+x-jx,ay+y-jy,c)
    end
   elseif special then
    put(P.ox+x,P.oy-n+y+P.breath(y,f,false),c)
   else
    local tx,ty=P.xy(n,x,y)
    local omit,wide,tall=false,false,false
    for _,seam in ipairs(P.study[n].seam) do
     if x==seam then
      if n==48 then omit=true else wide=true end
     end
    end
    for _,seam in ipairs(P.study[n].skip) do
     if y==seam then
      if n==48 then omit=true else tall=true end
     end
    end
    if not omit then
     local u=P.ox+tx
     local v=P.oy-n+ty+P.breath(y,f,arm)
     if key=="body_0_tithe_ribbon" and y>=32 and (f==2 or f==3) then u=u-1 end
     local drop=P.breath(y+1,f,arm)>P.breath(y,f,arm)
     local dx=x<0 and -1 or 1
     for i=0,(wide and 1 or 0) do
      put(u+dx*i,v,c)
      if tall or drop then put(u+dx*i,v+1,c) end
      if tall and drop then put(u+dx*i,v+2,c) end
     end
    end
   end
  end
  row=row+1
 end
 return im
end

local function reference(n,f,joints)
 local im=Image(P.w,P.h,ColorMode.RGB)
 if joints then
  for i,_ in ipairs(P.keys) do
   local x,y=P.point(n,i,f)
   im:drawPixel(x,y,P.marker(i))
  end
  return im
 end
 for _,pair in ipairs{{1,2},{2,3},{3,4},{4,5},{5,6},{2,7},{7,8},{8,9},{9,10},{2,11},{11,12},{12,13},{13,15},{15,17},{12,14},{14,16},{16,18}} do
  local x,y=P.point(n,pair[1],f)
  local u,v=P.point(n,pair[2],f)
  local steps=math.max(math.abs(x-u),math.abs(y-v))
  for k=0,steps do
   im:drawPixel(math.floor(x+(u-x)*k/steps+0.5),math.floor(y+(v-y)*k/steps+0.5),ink.T)
  end
 end
 return im
end

for _,n in ipairs{48,56,64} do
 local out=target.."/wanderer_"..n..".aseprite"
 assert(not app.fs.isFile(out),"Refusing to overwrite "..out)
 local s=Sprite(P.w,P.h,ColorMode.RGB)
 local empty=s.layers[1]
 for i=2,#P.durations do s:newEmptyFrame() end
 for f,t in ipairs(P.durations) do s.frames[f].duration=t/1000 end
 local idle=s:newTag(1,#P.durations)
 idle.name="idle"
 idle.repeats=0
 local lead
 local function layer(parent,key,visible)
  local l=s:newLayer()
  l.name=key
  l.parent=parent
  l.isVisible=visible
  if key=="chest_0_clothing" then lead=l end
  return l
 end
 local function set(l,f,img)
  local rect=img:shrinkBounds()
  assert(rect.width>0 and rect.height>0,l.name)
  s:newCel(l,f,Image(img,rect),Point(rect.x,rect.y))
 end
 local cloak=s:newGroup()
 cloak.name="00 Future cloak"
 layer(cloak,"cloak_0_back",false)
 for index=1,14 do
  local parent
  for _,piece in ipairs(parts) do
   local group,key,x,y,grid=table.unpack(piece)
   if tonumber(group:sub(1,2))==index then
    if not parent then parent=s:newGroup() parent.name=group end
    local slot,id=key:match("^([^_]+)_(%d+)_")
    local l=layer(parent,key,id=="0" or (slot=="weapon" and id=="1"))
    for f=1,#P.durations do set(l,f,paint(n,f,key,x,y,grid)) end
   end
  end
  parent.isCollapsed=true
 end
 local guides=s:newGroup()
 guides.name="15 Guides - hidden"
 local anatomy=layer(guides,"Anatomy_reference",true)
 local joints=layer(guides,"Sockets",true)
 for f=1,#P.durations do
  set(anatomy,f,reference(n,f,false))
  set(joints,f,reference(n,f,true))
 end
 guides.isVisible=false
 s:deleteLayer(empty)
 app.frame=1
 app.layer=lead
 s:saveAs(out)
 print("MASTER "..out)
end
