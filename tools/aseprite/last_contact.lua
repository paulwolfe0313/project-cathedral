-- Last Prisoner • contact atlas. Open a copy of the master to revise pixels.
-- 20x20 with 1px padding beyond the furthest mark. Impact at (10,10).
local file = assert(app.params.out, "Supply out with --script-param")
assert(not app.fs.isFile(file), "Refusing to overwrite an editable master")
local s = Sprite(20,20,ColorMode.RGB)
s.filename = file
local layers = {s.layers[1], s:newLayer(), s:newLayer(), s:newLayer()}
for i,n in ipairs{"01 • Cast shadow","02 • Displaced material","03 • Ridge light","04 • Contact datum — hidden"} do layers[i].name = n end
layers[4].isVisible=false
local row = 0
local pal = {
  -- shadow, half-light, rim, hot pin
  linen={"422b30","a58368","f3d9a2","fff6d6"},
  cheek={"521e23","be6240","f1a969","fff7d6"},
  ash={"41232d","9a5530","e6a65a","ffde91"},
  iron={"342837","746475","b2c5bd","ffffff"},
  plate={"703222","d06c20","ffb73c","fff9bf"},
  trace={"304054","4d8da8","70ddd8","cdfff4"},
  brace={"502c25","c48e55","fac665","ffe799"},
  buckle={"6f392e","cb7c36","ffc357","fffbd8"},
  injury={"472027","8c3334","c85038","f49b5c"},
  blood={"301722","581d28","902b38","bd3b36"},
  grit={"392b36","674d4d","ab8467","f3bd7c"},
  shield={"463537","6d7271","acae8c","fcefce"}
}
local function round(x) return math.floor(x+.5) end
local function frame(name,i)
  row=row+1
  if row>1 then s:newEmptyFrame() end
  s.frames[row].duration=({.017,.017,.016,.033,.05,.066})[i]
  local inks={}
  for k,v in ipairs(pal[name]) do inks[k]=Color{r=tonumber(v:sub(1,2),16),g=tonumber(v:sub(3,4),16),b=tonumber(v:sub(5,6),16),a=255} end
  local img={}
  for j=1,4 do img[j]=Image(20,20,ColorMode.RGB) end
  img[4]:drawPixel(10,10,Color{r=244,g=47,b=198})
  local function p(x,y,shade)
    x,y=round(x)+10,round(y)+10
    if x<1 or x>18 or y<1 or y>18 then return end
    local lay=shade==1 and 1 or (shade==2 and 2 or 3)
    img[lay]:drawPixel(x,y,inks[shade])
  end
  local function stroke(x,y,u,v,shade)
    local n=math.max(1,math.abs(round(u)-round(x)),math.abs(round(v)-round(y)))
    for j=0,n do p(x+(u-x)*j/n,y+(v-y)*j/n,shade) end
  end
  local t=i-1
  if name=="buckle" then
    -- pressure fracture grows into two broken halves. Negative spaces
    -- widen in opposite quadrants while the small gilt pins fall away.
    local r=({3,5,6,7,8,8})[i]
    for j=0,63 do
      local at=j*math.pi/32
      if (j+7)%32 > 2+i and (i<5 or j%10>2*i-7) then
        local x,y=math.cos(at),math.sin(at)
        if i<5 then p(x*(r-1),y*(r-1),1) end
        p(x*r,y*r,(j%8==0 and i<4) and 4 or (i<4 and 3 or 2))
      end
    end
    p(3+t,1-t,3) p(-3-t,-1+t,3)
  elseif name=="brace" or name=="shield" then
    local r=({1,2,4,4,5,5})[i]
    for y=-r,r do
      local x=(r-math.abs(y))*.55
      if i<4 or y<1 then
        p(x-1,y,1) p(x,y,i<3 and 4 or 2)
      end
    end
    if name=="shield" then p(-t,-3-t,3) p(-t,3+t*.6,2) end
  elseif name=="injury" then
    -- Pale cloth stays visible between two rust-colored compression marks.
    for j=0,2 do
      local x=-3+j*2-t*.3
      if j==0 or i<5 then
        stroke(x-1,-4+t,x+1,2+t*.6,1)
        stroke(x,-4+t,x+2,1+t*.6,i<4 and 3 or 2)
      end
    end
  elseif name=="blood" then
    for k,path in ipairs{{1,-1,1,-.8},{0,2,1.55,.1},{1,0,.6,-1.4}} do
      local x=path[1]+path[3]*t
      local y=path[2]+path[4]*t+.18*t*t
      if k<3 or i<4 then
        p(x,y+1,1) p(x,y,i<3 and 4 or 3)
      end
    end
  else
    local hard=name=="plate" or name=="iron" or name=="trace"
    local face=name=="cheek"
    local cloth=name=="linen"
    local splinter=name=="ash" or name=="grit"
    if t<=2 then
      stroke(-1,-1,1,2,1) stroke(-1,1,2,-1,3)
      p(0,0,4) p(1,0,4)
      if face or hard then stroke(-1,1,2,-3,4) end
    end
    local points = hard and {{1.8,-.5},{-.8,-1.5},{.7,1.5},{-.95,.3}} or
      cloth and {{.45,-1.24},{.90,.1},{-.87,-.18},{-.43,.76}} or
      {{1.13,-1.22},{.38,.68},{-.49,-.88},{-.89,.46}}
    for k,d in ipairs(points) do
      local lag=(k==3 and 1 or 0)
      if t>=lag and (k<=2 or t<4) then
        local age=t-lag
        local x=d[1]*(1.25+age)
        local y=d[2]*(1.25+age)+((name=="trace" and -.08 or (cloth and .03 or .13))*age*age)
        local lit=i<3 and 4 or (i<5 and 3 or 2)
        if hard and age<4 then
          stroke(x,y,x-1.6*d[1],y-1.6*d[2],2)
          p(x,y,lit)
        elseif splinter and k==1 and age<4 then
          stroke(x-1,y+1,x+1,y,1) p(x,y,lit) p(x+1,y-1,3)
        else
          if i<4 then p(x,y+1,1) end
          p(x,y,lit)
          if cloth and k==1 and age<3 then p(x+1,y,2) end
        end
      end
    end
  end
  for j,l in ipairs(layers) do
    if not img[j]:isEmpty() then s:newCel(l,row,img[j],Point(0,0)) end
  end
end
for _,name in ipairs{"linen","cheek","ash","iron","plate","trace","brace","buckle","injury","blood","grit","shield"} do
  for i=1,6 do frame(name,i) end
  local tag=s:newTag(row-5,row)
  tag.name=name
end
s:saveAs(file)
s:close()
local copy=app.open(file)
assert(#copy.layers==4 and #copy.frames==72 and #copy.tags==12)
for _,f in ipairs(copy.frames) do assert(copy.layers[4]:cel(f),"Missing contact datum") end
print("CONTACT readback",#copy.frames,#copy.tags)
copy:close()
