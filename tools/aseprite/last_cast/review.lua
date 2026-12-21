-- Standalone readback. Opens saved masters and recovers each anchor and tick.
-- Corrections for coincident pins live in Pivots' pixel alpha (see pivots.lua).
local root=assert(app.params.root)
local pins=dofile(root.."/tools/aseprite/last_cast/pivots.lua")
local base=app.params.source or root.."/art_source/characters/last_cast"
local proof=assert(app.params.dest)
local function read(name)
 local source=app.fs.joinPath(base,name..".aseprite")
 local s=assert(app.open(source))
 assert(s.width==192 and s.height==160 and s.colorMode==ColorMode.RGB)
 local pin=s.layers[#s.layers]
 assert(not pin.isVisible and pin.name=="Pivots")
 local n=#s.frames
 local f=assert(io.open(app.fs.joinPath(proof,name.."_marks.json"),"w"))
 local tagmap={}
 local tags={}
 local first=1
 local selected={}
 for _,t in ipairs(s.tags) do
  assert(t.fromFrame.frameNumber==first,t.name.." gap")
  local lo,hi=t.fromFrame.frameNumber,t.toFrame.frameNumber
  local cumul={}
  local dur=0
  for a=lo,hi do
   local d=s.frames[a].duration*60
   dur=dur+math.floor(d+.5)
   cumul[#cumul+1]=tostring(dur)
  end
  if t.name=="strike" then assert(dur==64) end
  tags[#tags+1]=string.format('"%s":[%d,%d,%s]',t.name,lo-1,dur,table.concat(cumul,","))
  tagmap[t.name]={lo,hi}
  first=hi+1
 end
 assert(first==n+1)
 f:write('{"tags":{',table.concat(tags,","),'},\n"marks":[\n')
 local function add(tag,idx)
  local t=tagmap[tag]
  for _,i in ipairs(idx) do
   selected[#selected+1]=t[1]+i-1
   assert(t[1]+i-1<=t[2],tag)
  end
 end
 if name=="mask" then
  add("walk",{1,4,7,10}) add("listen",{1,4}) add("order",{2,5})
 else
  add("walk",{1,4,7,10}) add("listen",{1}) add("turn",{3,6,10})
  add("key",{4,9}) add("unlock",{5,8}) add("retreat",{3}) add("wait",{3}) add("reach",{2,6})
  add("strike",{1,4,7,9,11,14,17,19,21,25})
  add("hurt",{2,5}) add("fall",{5,9}) add("down",{4}) add("empty",{4})
 end
 local width,height=116,83
 local function blank(cols,rows)
  local canvas=Image(cols*width,rows*height,ColorMode.RGB)
  local a,b,c=app.pixelColor.rgba(39,40,55,255),app.pixelColor.rgba(38,40,50,255),app.pixelColor.rgba(60,57,65,255)
  canvas:clear(a)
  for i=0,rows-1 do
   for x=0,canvas.width-1 do canvas:drawPixel(x,i*height+77,c) end
  end
  return canvas
 end
 local sel=blank(8,math.ceil(#selected/8))
 local all=blank(10,math.ceil(n/10))
 local function mount(board,cols,id,im)
  local x=(id-1)%cols*width-96+52
  local y=math.floor((id-1)/cols)*height-104+77
  board:drawImage(im,Point(x,y))
 end
 for a=1,n do
  local d=pins.read(s,assert(pin:cel(a)))
  local names={}
  for id in pairs(d) do names[#names+1]=id end
  table.sort(names)
  local row={}
  for _,id in ipairs(names) do row[#row+1]=string.format('"%s":[%d,%d]',id,table.unpack(d[id])) end
  f:write("{",table.concat(row,","),"}",a==n and "" or ",","\n")
  local im=Image(s.spec)
  im:drawSprite(s,a)
  local r=im:shrinkBounds()
  assert(r.x>0 and r.y>0 and r.x+r.width<im.width and r.y+r.height<im.height)
  mount(all,10,a,im)
  for i,v in ipairs(selected) do if a==v then mount(sel,8,i,im) end end
 end
 f:write("]}\n")
 f:close()
 local function save(img,suffix,k)
  if k>1 then img:resize{width=img.width*k,height=img.height*k,method="nearest"} end
  img:saveAs(app.fs.joinPath(proof,name..suffix..".png"))
 end
 save(sel,"_key",2)
 save(all,"_proof",1)
 print("Reopened "..name.." / "..#tags.." tags / "..n.." frames / "..#s.layers.." layers")
 s:close()
end
read("mask")
read("guard")
