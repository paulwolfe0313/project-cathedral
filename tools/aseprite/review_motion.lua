-- Encode actual Godot viewport samples. No interpolation or re-timing apart
-- from GIF centiseconds. Use --script-param take=nave (cuts, aim, study, sentinel).
local dest=assert(app.params.root).."/.godot/motion-review/"
local id=assert(app.params.take)
assert(id:match("^%w+$"))
local folder=dest..id.."/"
local file=assert(io.open(folder.."count.txt","r"))
local n=assert(tonumber(file:read("*a")))
file:close()
local out=dest..id..".gif"
local s=Sprite(640,360,ColorMode.RGB)
local layer=s.layers[1]
app.transaction(function()
 for i=0,n-1 do
  local im=Image{fromFile=folder..string.format("%03d.png",i)}
  assert(im and im.width==640 and im.height==360)
  if i==0 then layer:cel(1).image=im
  else
   s:newEmptyFrame()
   s:newCel(layer,i+1,im,Point(0,0))
  end
  s.frames[i+1].duration=(i%3==1 and .04 or .03)
 end
end)
s:saveAs(out)
s:close()
local playback=assert(app.open(out))
local seconds=0
for _,frame in ipairs(playback.frames) do seconds=seconds+frame.duration end
assert(math.abs(seconds-n/30)<.02,"GIF duration drift")
print(id,#playback.frames,"frames",seconds,"s")
playback:close()
