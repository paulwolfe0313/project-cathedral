-- Standalone structural QA in Aseprite. All coordinates are from saved cels.
local root=assert(app.params.root)
local total,failed=0,0
local around={191,192,193,1,-1,-191,-192,-193}
local function check(n,f,layers,code)
 local pixels={}
 local vox=code
 local ids={body=0,weapon=1+((code+f)%3),off=(code//11+f)%3,amulet=(code//19+f)%3}
 for _,key in ipairs{"head","chest","arms","legs","boots"} do
  ids[key]=vox%3
  vox=vox//3
 end
 for _,part in ipairs(layers) do
  if ids[part.slot]==part.id then
   for _,i in ipairs(part.mask) do pixels[i]=true end
  end
 end
 local start=next(pixels)
 local queue={start}
 pixels[start]=nil
 local i=1
 while i<=#queue do
  local at=queue[i]
  for _,off in ipairs(around) do
   local adjacent=at+off
   if pixels[adjacent] then
    queue[#queue+1]=adjacent
    pixels[adjacent]=nil
   end
  end
  i=i+1
 end
 total=total+1
 if next(pixels) then
  failed=failed+1
  local p=next(pixels)
  if failed<=10 then print("DETACHED",n,f,code,p%192-96,p//192-104) end
 end
end
local motion=app.params.motion=="1"
local stem=motion and "motion_" or "wanderer_"
-- Base-3 digits correspond to head, chest, arms, legs and boots.
local samples={0,121,242,2,33,130,240,181}
for _,n in ipairs(motion and {56} or {48,56,64}) do
 local s=assert(app.open(root.."/art_source/characters/soldier/"..stem..n..".aseprite"))
 assert(s.width==192 and s.height==160 and s.colorMode==ColorMode.RGB)
 assert((motion or #s.frames==6) and s.tags[1].name=="idle")
 for f=1,#s.frames do
  local layers={}
  for _,group in ipairs(s.layers) do
   for _,layer in ipairs(group.layers) do
    local cel=layer:cel(f)
    if not motion and layer.name~="cloak_0_back" then assert(cel,layer.name) end
    local slot,id=layer.name:match("^([^_]+)_(%d+)_")
    if slot and cel then
     local mask={}
     for pt in cel.image:pixels() do
      local alpha=app.pixelColor.rgbaA(pt())
      assert(alpha==0 or alpha==255)
      if alpha==255 then
       local x,y=pt.x+cel.position.x,pt.y+cel.position.y
       assert(x>0 and x<191 and y>0 and y<(motion and 159 or 104),layer.name)
       mask[#mask+1]=x+y*192
      end
     end
     layers[#layers+1]={slot=slot,id=tonumber(id),mask=mask}
    end
   end
  end
  if motion then
   assert(#layers>=30)
   for _,code in ipairs(samples) do check(n,f,layers,code) end
  else
   assert(#layers>=51)
   for code=0,242 do check(n,f,layers,code) end
  end
 end
end
print("Aseprite composites checked",total,"detached",failed)
assert(failed==0,"Detached pixels detected")
