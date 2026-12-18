-- Aseprite --batch --script-param root=<repo> --script-param dest=<empty proof dir>
--   [--script-param only=cur,pikeman] --script tools/aseprite/veyr_cast/build.lua
-- Creates new proof files only. Use tools/export_art.ps1 on the accepted masters.
local root=assert(app.params.root)
local dest=assert(app.params.dest)
local here=root.."/tools/aseprite/veyr_cast/"
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local kit=dofile(root.."/tools/aseprite/watch/kit.lua")
local catalog=assert(io.open(root.."/scripts/veyr_cast/roster.json","r"))
local rows={}
for id,stem in catalog:read("*a"):gmatch('"id"%s*:%s*"([^"]+)".-"stem"%s*:%s*"([^"]+)"') do
 rows[#rows+1]={id=id,stem=stem}
end
assert(#rows==24,"expected complete roster")
catalog:close()
local function include(stem)
 return not app.params.only or (","..app.params.only..","):find(","..stem..",",1,true)
end
local function path(stem)
 local file=app.fs.joinPath(dest,stem..".aseprite")
 assert(not app.fs.isFile(file),"Won't replace a master: "..file)
 return file
end
local function addlayers(s,names)
 local table_colors=dofile(root.."/tools/aseprite/hero/palette.lua")
 local tint=Palette(1+1+10+26+20)
 local n=1
 for k in ("#0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRST"):gmatch(".") do
  if table_colors[k] then
   local c=tonumber(table_colors[k],16)
   tint:setColor(n,Color{r=c>>16,g=(c>>8)&255,b=c&255,a=255})
   n=n+1
  end
 end
 s:setPalette(tint)
 s:deleteCel(s.layers[1]:cel(1))
 local layers={}
 for i,name in ipairs(names) do
  local layer=i==1 and s.layers[1] or s:newLayer()
  layer.name=name
  layer.isVisible=name~="Pivots"
  layers[i]=layer
 end
 return layers
end
local function opencheck(name,tags,layers,n)
 local file=app.fs.joinPath(dest,name..".aseprite")
 local s=assert(app.open(file))
 assert(#s.frames==n and #s.tags==#tags and #s.layers==#layers,name)
 for j,t in ipairs(tags) do
  local a=s.tags[j]
  assert(a.name==t[1] and a.fromFrame.frameNumber==t[2] and a.toFrame.frameNumber==t[3],name.." tags")
 end
 for i,l in ipairs(s.layers) do
  assert(l.name==layers[i] and l.isVisible==(l.name~="Pivots"),name.." "..l.name)
  if l.name=="Pivots" then
   for f=1,n do assert(l:cel(f),name.." guide "..f) end
  end
 end
 local ms=0
 for f=1,n do ms=ms+math.floor(s.frames[f].duration*1000+.5) end
 if n==32 then assert(ms==4000,name.." "..ms) end
 print(name,n.." frames",ms.." ms",#tags.." tags",#layers.." layers",file)
 s:close()
end
D.readback=opencheck
D.layers=addlayers
D.path=path
D.kit=kit
dofile(here.."bench.lua")(D)
if include("courts") then dofile(here.."courts.lua")(D) end
local tags={{"work",1,8},{"alert",9,12},{"prepare",13,19},{"commit",20,21},{"strike",22,25},{"recover",26,32}}
local function create(stem,code,n)
 local file=path(stem)
 local label=n==8 and {{"mend",1,8}} or tags
 local family=({GRD="people",BOW="people",DOL="people",GHO="ghosts",RAT="beasts",DOG="beasts"})[code]
 local layers,paint=dofile(here..family..".lua")(D,stem,code)
 local s=Sprite(336,176,ColorMode.RGB)
 local L=addlayers(s,layers)
 D.paper(336,176,100,160)
 for f=1,n do
  if f>1 then s:newEmptyFrame() end
  s.frames[f].duration=(f<=8 and .2 or (f==19 or f==32) and .2 or (f>=20 and f<=25) and (f==25 and .065 or .067) or .1)
  local function save(i)
   if D.im:shrinkBounds().width>0 then D.save(s,L[i],f) end
   D.clear()
  end
  D.clear()
  local foot,hand,tip,off,hip,shoulder=paint(f,save)
  for j,at in ipairs({foot,hand,tip,off,hip,shoulder}) do D.put(at,({"T","G","L","R","K","4"})[j]) end
  save(#L)
 end
 for _,t in ipairs(label) do s:newTag(t[2],t[3]).name=t[1] end
 local proof=Image(336*2,176*4,ColorMode.RGB)
 proof:clear(app.pixelColor.rgba(89,85,95,255))
 local poses=n==32 and {1,10,15,19,21,23,25,29} or {1,2,3,4,5,6,7,8}
 for i,j in ipairs(poses) do
  local im=Image(336,176,ColorMode.RGB)
  im:drawSprite(s,j)
  local bounds=im:shrinkBounds()
  assert(bounds.x>0 and bounds.y>0 and bounds.x+bounds.width<336 and bounds.y+bounds.height<176,stem.." sheet edge")
  proof:drawImage(im,Point(((i-1)%2)*336,((i-1)//2)*176))
 end
 proof:saveAs(app.fs.joinPath(dest,stem..".png"))
 s:saveAs(file)
 s:close()
 opencheck(stem,label,layers,n)
end
if include("mender") then create("mender","DOL",8) end
for _,index in ipairs({17,1,5,21,9,13,2,3,4,6,7,8,10,11,12,14,15,16,18,19,20,22,23,24}) do
 local r=rows[index]
 if include(r.stem) then create(r.stem,r.id:sub(1,3),32) end
end
