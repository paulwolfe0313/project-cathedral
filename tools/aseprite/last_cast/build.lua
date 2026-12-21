-- Generate into a private, blank staging directory, then inspect before adoption.
-- The production exporter opens the saved layered masters. It never calls this file.
local root=assert(app.params.root)
local dir=assert(app.params.dest)
local tools=root.."/tools/aseprite/last_cast/"
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local baton=dofile(tools.."baton.lua")
local guard,hood,pose=dofile(tools.."scores.lua")(D)
local painting=dofile(tools.."figures.lua")(D,baton)
local pin=dofile(tools.."pivots.lua")
local function generate(name,tags)
 local file=app.fs.joinPath(dir,name..".aseprite")
 assert(not app.fs.isFile(file),"Protect "..file)
 local mask=name=="mask"
 local layers=painting(mask)
 local s=Sprite(192,160,ColorMode.RGB)
 D.paper(192,160,96,104)
 local L={}
 s:deleteCel(s.layers[1]:cel(1))
 local palette=Palette(#D.list+1)
 for j,color in ipairs(D.list) do palette:setColor(j,Color(color)) end
 s:setPalette(palette)
 layers[#layers+1]={"Pivots",function(q) pin.write(D,q) end}
 for i,v in ipairs(layers) do
  L[i]=i==1 and s.layers[1] or s:newLayer()
  L[i].name=v[1]
  L[i].isVisible=v[1]~="Pivots"
 end
 local n=0
 local ranges={}
 local old=D.put
 for i,tag in ipairs(tags) do
  local a=n+1
  for j=1,#tag[2]-1 do
   n=n+1
   if n>1 then s:newEmptyFrame() end
   local q=pose(mask,tag,j)
   D.put=function(p,k)
    if p[2]<0 then old({q.flip and -p[1] or p[1],p[2]},k) end
   end
   local dur=tag[2][j+1]-tag[2][j]
   s.frames[n].duration=(math.floor(tag[2][j+1]*1000/60+.5)-math.floor(tag[2][j]*1000/60+.5))*.001
   for k,l in ipairs(layers) do
    if k==#layers then D.put=q.flip and function(p,k) old({-p[1],p[2]},k) end or old end
    D.clear()
    l[2](q)
    if D.im:shrinkBounds().width>0 then D.save(s,L[k],n) end
   end
   D.put=old
  end
  ranges[i]={a,n}
 end
 for i,tag in ipairs(tags) do
  local ht=s:newTag(ranges[i][1],ranges[i][2])
  ht.name=tag[1]
  ht.color=Color{r=mask and 125 or 196,g=i%2==0 and 112 or 85,b=mask and 163 or 68}
 end
 s:saveAs(file)
 s:close()
 local saved=assert(app.open(file))
 assert(#saved.tags==#tags and #saved.frames==n and #saved.layers==#layers)
 print(name,n.." cels",#tags.." tags",#layers.." layers")
 saved:close()
end
generate("guard",guard)
generate("mask",hood)
