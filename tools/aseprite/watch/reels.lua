-- Native GL captures. Cadence comes directly from the recorder. Only
-- the second Vial file changes speed. No synthesized in-between frames.
local dest=assert(app.params.root).."/.godot/watch-review/"
for id in assert(app.params.takes):gmatch("%a+") do
 local folder=dest..id.."/"
 local file=assert(io.open(folder.."count.txt","r"))
 local n,step=file:read("*n","*n")
 file:close()
 local s=Sprite(640,360,ColorMode.RGB)
 local layer=s.layers[1]
 app.transaction(function()
  for i=0,n-1 do
   local im=Image{fromFile=folder..string.format("%03d.png",i)}
   assert(im and im.width==640 and im.height==360)
   if i==0 then layer:cel(1).image=im
   else s:newEmptyFrame() s:newCel(layer,i+1,im,Point(0,0)) end
  end
 end)
 local function encode(name,mul)
  local ms=step*100*mul/60
  local path=dest..name..".gif"
  for i=1,n do
   s.frames[i].duration=(math.floor(i*ms+.5)-math.floor((i-1)*ms+.5))/100
  end
  s:saveAs(path)
  local check=assert(app.open(path))
  local length=0
  for _,f in ipairs(check.frames) do length=length+f.duration end
  assert(math.abs(length-n*ms/100)<.021,"GIF timing "..length)
  print(name,#check.frames,length)
  check:close()
 end
 encode(id,1)
 if id=="drink" then encode("drink_slow",4) end
 s:close()
end
