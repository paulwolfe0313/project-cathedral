-- Reopen a SAVED master in batch mode, including hidden equipment variants.
-- Nothing here edits a cel, switches visibility or writes a source document.
local P=dofile(app.params.root.."/tools/aseprite/hero/layout.lua")
local src=assert(app.params.source)
local sprite=assert(app.open(src))
local n=assert(tonumber(app.params.size))
local stem=app.params.dest.."/wanderer_"..n
assert(sprite.width==P.w and sprite.height==P.h)
local result={version=1,size=n,origin={P.ox,P.oy},canvas={P.w,P.h},frames={},tags={}}
for _,tag in ipairs(sprite.tags) do
 table.insert(result.tags,{tag.name,tag.fromFrame.frameNumber-1,tag.toFrame.frameNumber-1})
end
assert(#result.tags>0)
local layers,known={},{}
local function visit(group)
 for _,layer in ipairs(group.layers) do
  if layer.isGroup then visit(layer)
  else
   assert(not known[layer.name],"Duplicate part "..layer.name)
   known[layer.name]=layer
   if layer.name~="Sockets" and layer.name~="Anatomy_reference" then
    local slot,id=layer.name:match("^([^_]+)_(%d+)_")
    assert(slot,layer.name)
    layers[#layers+1]={layer=layer,slot=slot,id=tonumber(id)}
   end
  end
 end
end
visit(sprite)
assert(known.Sockets and known.Anatomy_reference and known.cloak_0_back)
local images={}
local width,left,top,tall=1024,1,1,0
local cache={}
local function place(img)
 local key=string.pack("<II",img.width,img.height)..img.bytes
 if cache[key] then return cache[key] end
 if left+img.width+1>=width then left=1 top=top+tall+2 tall=0 end
 local region={left,top,img.width,img.height}
 images[#images+1]={img,Point(left,top)}
 left=left+img.width+2
 tall=math.max(tall,img.height)
 cache[key]=region
 return region
end
for f,fr in ipairs(sprite.frames) do
 local frame={ms=math.floor(fr.duration*1000+0.5),joints={},parts={}}
 local rig=assert(known.Sockets:cel(f),"Missing socket markers on frame "..f)
 for pt in rig.image:pixels() do
  local c=pt()
  if app.pixelColor.rgbaA(c)>0 then
   local name=assert(P.keys[app.pixelColor.rgbaB(c)])
   assert(not frame.joints[name],"Duplicate socket "..name)
   frame.joints[name]={pt.x+rig.position.x-P.ox,pt.y+rig.position.y-P.oy}
  end
 end
 for _,name in ipairs(P.keys) do assert(frame.joints[name],name) end
 for index,row in ipairs(layers) do
  local cel=row.layer:cel(f)
  if cel then
   local img=cel.image
   local rect=img:shrinkBounds()
   assert(rect.width>0 and rect.height>0,row.layer.name)
   local x=cel.position.x+rect.x
   local y=cel.position.y+rect.y
   assert(x>0 and y>0 and x+rect.width<P.w and y+rect.height<P.h,row.layer.name)
   local crop=Image(img,rect)
   local t={key=row.layer.name,slot=row.slot,id=row.id,box=place(crop),at={x-P.ox,y-P.oy},
    order=index+(cel.zIndex or 0),rank=index}
   if row.slot=="weapon" then
    local low,high=rect.height,-1
    for j=0,rect.height-1 do
     if app.pixelColor.rgbaA(crop:getPixel(rect.width-1,j))>0 then low=math.min(j,low) high=j end
    end
    t.tip={t.at[1]+rect.width-1,t.at[2]+math.floor((low+high)/2)}
   end
   table.insert(frame.parts,t)
  end
 end
 table.sort(frame.parts,function(a,b)
  if a.order==b.order then return a.rank<b.rank end
  return a.order<b.order
 end)
 result.frames[f]=frame
end
local atlas=Image(width,top+tall+1,ColorMode.RGB)
for _,part in ipairs(images) do atlas:drawImage(part[1],part[2]) end
atlas:saveAs(stem.."_parts.png")
local file=assert(io.open(stem.."_rig.json","w"))
file:write(json.encode(result),"\n")
file:close()
print("RIG",n,#layers,#result.frames,#images,atlas.width,atlas.height)
-- Review sheets are derived examples only. Runtime uses the independent atlas.
for tier=1,2 do
 local columns=math.min(6,#result.frames)
 local sheet=Image(P.w*columns,P.h*math.ceil(#result.frames/columns),ColorMode.RGB)
 for f,frame in ipairs(result.frames) do
  for _,part in ipairs(frame.parts) do
   local wanted=({body=0,weapon=tier+1,amulet=0,off=0,icon=-1,cloak=-1})[part.slot] or tier
   if part.id==wanted then
    local x=((f-1)%columns)*P.w+P.ox+part.at[1]
    local y=((f-1)//columns)*P.h+P.oy+part.at[2]
    sheet:drawImage(Image(atlas,Rectangle(table.unpack(part.box))),Point(x,y))
   end
  end
 end
 sheet:saveAs(stem..(tier==1 and "_vigil.png" or "_warden.png"))
end
