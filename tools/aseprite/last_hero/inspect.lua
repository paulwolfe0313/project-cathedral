local d=assert(app.params.dest)
local s=assert(app.open(d.."/linen.aseprite"))
local rows={
 {"idle",1,2,3,4,5,6},{"walk",1,4,7,10,13,16,19},{"run",1,3,5,8,11,13,16,19},
 {"bare_cross",1,2,3,4,5,6,7,8,9,10,11,12},{"bare_return",1,2,3,4,5,6,7,8,9,10,11,12},
 {"bare_charge",1,2,3,4,5,6,7},{"bare_heavy",1,2,4,5,6,7,8,9,10,11,12,14},
 {"bare_hurt",1,2,3,4,5,6,7,8},{"bare_rear_hurt",1,2,3,4,5,6,7,8},
 {"cross",1,2,3,4,5,6,7,8,9,10,11,12},{"heavy",1,2,4,5,6,7,8,9,10,11,12,14},
 {"take",1,2,3,4,5,6,7,8},{"roll",1,3,4,5,6,7,8,9,10,11,12,14},
 {"slide",1,2,3,4,6,8,12,15,18,19,20,22},{"plummet",1,2,3,4,5,6,7,8,9,10},
 {"vial_drink",1,3,6,9,11,13,15,17,20,22,24,26},
 {"death",1,2,3,4,5,6,7,8,9}}
local tags={}
for _,tag in ipairs(s.tags) do tags[tag.name]=tag.fromFrame.frameNumber end
local w,h=110,91
local sheet=Image(12*w,#rows*h,ColorMode.RGB)
sheet:clear(app.pixelColor.rgba(28,31,46,255))
for n,row in ipairs(rows) do
 if tags[row[1]] then for i=2,#row do
  local idx=tags[row[1]]+row[i]-1
  local at=Point((i-2)*w,(n-1)*h)
  for j=0,w-3 do sheet:drawPixel(at.x+j,at.y+83,app.pixelColor.rgba(61,64,81,255)) end
  local paper=Image(192,160,ColorMode.RGB)
  paper:drawSprite(s,idx)
  sheet:drawImage(Image(paper,Rectangle(51,21,w,h)),at)
 end end
end
sheet:saveAs(d.."/editor.png")
local big=Image(sheet,Rectangle(0,0,6*w,6*h))
big:resize(big.width*2,big.height*2)
big:saveAs(d.."/editor_2x.png")
print("Source readback",#s.frames,#s.tags,#s.layers)
s:close()
