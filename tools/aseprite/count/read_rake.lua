-- Reopen a saved worker independently of the drawing recipe. Coordinates are
-- world pixels relative to the toe line. The red channel of Tip means live.
local s=assert(app.open(app.params.source))
assert(s.width==176 and s.height==96)
local layers,frames={},{}
for _,layer in ipairs(s.layers) do layers[layer.name]=layer end
for f,frame in ipairs(s.frames) do
 local row={}
 for j,name in ipairs{"Heart","Crown","Hilt","Tip","Near hand","Far hand","Near sole","Far sole"} do
  local lay=assert(layers[name])
  local cel=assert(lay:cel(f))
  local bounds=cel.image:shrinkBounds()
  assert(not lay.isVisible and bounds.width==1 and bounds.height==1,"Invalid "..name.." on "..f)
  row[#row+1]=cel.position.x+bounds.x-56
  row[#row+1]=cel.position.y+bounds.y-88
  if j==4 then row[#row+1]=app.pixelColor.rgbaR(cel.image:getPixel(bounds.x,bounds.y))>200 end
 end
 frames[f]=row
end
local file=assert(io.open(app.params.dest,"w"))
file:write(json.encode({pivot={56,88},frames=frames}),"\n")
file:close()
print(#s.frames,"raker poses",#s.layers,"layers")
s:close()
