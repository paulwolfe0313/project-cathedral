-- Validate actual saved, editable art. Do not mutate or save the open sprites.
local source=assert(app.params.source)
local key=assert(app.params.id)
local dims={
 office={890,380,1}, ropewalk={1360,900,1}, yard={640,360,1},
 archive={725,380,1}, lift={806,680,1}, cistern={1240,572,1},
 rig={1024,512,1}, crew={192,64,18}, signatures={640,384,1},
 raker={176,96,48}, ninth={2240,1000,1}, rigging={640,384,1}, beyond={960,500,1}
}
local expected=assert(dims[key])
local s=assert(app.open(source))
assert(s.width==expected[1] and s.height==expected[2] and #s.frames==expected[3],key.." dimension or frame count")
assert(#s.layers>=5 and #s.palettes>0,key.." missing layers or palette")
local guideCount=0
local visible=0
for j,lay in ipairs(s.layers) do
 if lay.isVisible then
  visible=visible+1
 else
  guideCount=guideCount+1
  assert(lay.name~="" and #lay.cels>0,key.." empty hidden layer")
 end
end
local grounded={office=300,archive=300,yard=300,ropewalk=218,lift=600,cistern=492}
if grounded[key] then
 local guide=s.layers[#s.layers]
 assert(not guide.isVisible and guide.name:find("Guide"),key.." missing ground guide")
 local cel=assert(guide:cel(1))
 local marker=cel.image:getPixel(9-cel.position.x,grounded[key]-cel.position.y)
 assert(app.pixelColor.rgbaA(marker)==255,key.." missing bottom anchor")
end
if key=="crew" then
 local guide=s.layers[#s.layers]
 assert(not guide.isVisible and guide.name:find("Guide"))
 for f,fr in ipairs(s.frames) do
  local found=0
  local cel=assert(guide:cel(f))
  local y=55-cel.position.y
  for x=0,cel.image.width-1 do
   if app.pixelColor.rgbaA(cel.image:getPixel(x,y))>0 then found=found+1 end
  end
  assert(found==3,"three worker heel lines required")
 end
end
assert(guideCount>=1 and visible>=4,key.." need visible paint and hidden guides")
local covered=0
for _,tag in ipairs(s.tags) do
 assert(tag.fromFrame.frameNumber==covered+1,key.." incorrect tag start")
 covered=tag.toFrame.frameNumber
end
assert(covered==#s.frames,key.." uncovered frames")
local tags={}
for j,t in ipairs(s.tags) do tags[j]=t.name.." "..t.fromFrame.frameNumber.."-"..t.toFrame.frameNumber end
local out=assert(io.open(app.params.report,"w"))
out:write(key," | ",visible," paint + ",guideCount," hidden | ",#s.palettes[1]," palette entries | ",table.concat(tags,", "),"\n")
out:close()
s:close()
