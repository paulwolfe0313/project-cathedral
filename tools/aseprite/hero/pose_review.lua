-- Read a saved master. The source and timeline never change.
local s=assert(app.open(app.params.source))
local dest=assert(app.params.dest)
local base=app.params.base or ""
local c=app.pixelColor.rgba
local bg=c(32,39,51,255)
local mid=c(42,50,63,255)
local ruler=c(99,125,132,255)
local function plate(tag,zoom)
 local from=tag.fromFrame.frameNumber
 local count=tag.toFrame.frameNumber-from+1
 local cols=math.max(1,math.min(6,math.ceil(count/3)))
 if tag.name=="roll" then cols=7 end
 local w,h=176,tag.name=="plunge" and 156 or 123
 local out=Image(w*cols,h*math.ceil(count/cols),ColorMode.RGB)
 out:clear(bg)
 for i=0,count-1 do
  local x,y=(i%cols)*w,(i//cols)*h
  if i%2==1 then out:clear(Rectangle(x,y,w,h),mid) end
  local cell=Image(s.width,s.height,ColorMode.RGB)
  cell:drawSprite(s,from+i)
  for j=1,168 do out:drawPixel(x+j,y+100,ruler) end
  for j=16,w-12,8 do out:drawPixel(x+j,y+101,ruler) end
  out:drawPixel(x+80,y+102,c(231,184,89,255))
  out:drawImage(Image(cell,Rectangle(16,4,w,h)),Point(x,y))
 end
 out:resize(out.width*zoom,out.height*zoom)
 out:saveAs(dest.."/"..base..tag.name..".png")
end
for _,tag in ipairs(s.tags) do
 if (not app.params.tag or app.params.tag==tag.name) then
  plate(tag,tonumber(app.params.zoom) or (tag.name=="roll" and 2 or 1))
 end
end
