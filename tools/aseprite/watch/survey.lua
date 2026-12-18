-- Read saved marker cels independently of construction. The visible sheet
-- comes from export_art.ps1. The two edge points also encode contact in red.
local I=app.params.kind
local cfg=dofile(app.params.root.."/tools/aseprite/watch/roster.lua")[I]
local s=assert(app.open(app.params.source))
assert(s.width==cfg.w and s.height==cfg.h and #s.tags>0)
local guides={}
for _,l in ipairs(s.layers) do guides[l.name]=l end
local frames={}
for f,frame in ipairs(s.frames) do
 local row={}
 local names={"Heart","Crown","Hilt","Tip"}
 if I=="watchman" then
  for _,k in ipairs{"Light","Grip","Near sole","Far sole"} do names[#names+1]=k end
 end
 for _,name in ipairs(names) do
  local cel=assert(guides[name]:cel(f),name..f)
  local rect=cel.image:shrinkBounds()
  assert(rect.width==1 and rect.height==1 and not guides[name].isVisible)
  row[#row+1]=cel.position.x+rect.x-cfg.x
  row[#row+1]=cel.position.y+rect.y-cfg.y
  if name=="Tip" then row[9]=app.pixelColor.rgbaR(cel.image:getPixel(rect.x,rect.y))>200 end
 end
 frames[f]=row
end
-- Compact duplicate and transparent spans only on the runtime page.
-- Keep the full-frame export for authoring and interchange.
local atlas,seen,unique={}, {}, 0
local W=cfg.boss and 2048 or 1024
local page=Image(W,4096,ColorMode.RGB)
local x,y,h=1,1,0
for f=1,#s.frames do
 local img=Image(cfg.w,cfg.h,ColorMode.RGB)
 img:drawSprite(s,f)
 local bounds=img:shrinkBounds()
 assert(bounds.width>0,"Blank cel "..f)
 local key=img.bytes
 if not seen[key] then
  local w,t=bounds.width,bounds.height
  if x+w+1>W then x=1 y=y+h+2 h=0 end
  assert(y+t<4096,"Page overrun")
  page:drawImage(Image(img,bounds),Point(x,y))
  seen[key]={x,y,w,t,cfg.x-bounds.x,cfg.y-bounds.y}
  x=x+w+2 h=math.max(h,t)
  unique=unique+1
 end
 atlas[f]=seen[key]
end
local packed=Image(page,Rectangle(0,0,W,y+h+1))
packed:saveAs(app.params.dest..".png")
print("DISTINCT",I,unique,packed.width,packed.height)
local file=assert(io.open(app.params.dest,"w"))
file:write(json.encode({pivot={cfg.x,cfg.y},frames=frames,atlas=atlas,unique=unique,moves=cfg.moves,height=cfg.height}),"\n")
file:close()
print(I,#s.tags,"tags",#s.frames,"frames")
