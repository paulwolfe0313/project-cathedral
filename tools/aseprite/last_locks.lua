-- The warm service grille and the black wicket are opposite hands of the same smith.
-- Run only in an empty staging directory. The saved masters are canonical.
local dir=assert(app.params.dest)
local ink,iron,cold,shine="090c17","1b2535","40536a","8293a0"
local black,oak,old,honey,hot="201621","55302b","895037","cf9050","ffda88"
local hues={}
local im
local function px(x,y,c,a)
  if x<0 or x>=im.width or y<0 or y>=im.height then return end
  local k=c..tostring(a or 255)
  if not hues[k] then hues[k]=app.pixelColor.rgba(tonumber(c:sub(1,2),16),tonumber(c:sub(3,4),16),tonumber(c:sub(5,6),16),a or 255) end
  im:drawPixel(x,y,hues[k])
end
local function band(x,y,w,h,c,a)
  for u=x,x+w-1 do for v=y,y+h-1 do px(u,v,c,a) end end
end
local function line(x,y,u,v,c)
  local n=math.max(1,math.abs(x-u),math.abs(y-v))
  for j=0,n do px(math.floor(x+(u-x)*j/n+.5),math.floor(y+(v-y)*j/n+.5),c) end
end
local function halo(x,y,w,h,c,power)
  for a=-w,w do for b=-h,h do
    local s=math.max(0,1-math.sqrt((a/w)^2+(b/h)^2))
    if s>0 then px(x+a,y+b,c,math.floor(s*s*power)) end
  end end
end
local function stud(x,y)
  band(x-1,y-1,3,3,black);px(x-1,y,old);px(x,y,honey);px(x,y-1,hot)
end
local function bar(x,y,w,h)
  band(x,y,w,h,ink);band(x+1,y+1,w-2,h-2,iron)
  band(x+1,y+1,1,h-2,cold);band(x+1,y+1,w-2,1,cold)
  for j=2,h-2,10 do band(x+1,y+j,1,2,shine) end
end
local function crest(x,y,r,c)
  for z=0,90 do
    local q=math.pi*z/45
    px(x+math.floor(math.cos(q)*r+.5),y+math.floor(math.sin(q)*r+.5),c)
  end
end
local function lantern(x,y)
  line(x,y-18,x,y-4,black)
  for j=y-16,y-5,3 do px(x,j,cold) end
  line(x-6,y+1,x,y-5,ink);line(x+6,y+1,x,y-5,ink)
  for k=-4,4 do band(x+k,y-math.floor((5-math.abs(k))*.75),1,4,oak) end
  band(x-6,y,13,13,ink);band(x-4,y+1,9,10,old);band(x-3,y+2,7,8,honey)
  band(x-1,y+3,3,6,hot);band(x,y+5,1,4,"fff6ce")
  band(x-5,y,11,1,honey);band(x-5,y+11,11,1,oak)
  for _,u in ipairs({x-2,x+2}) do band(u,y+1,1,10,oak) end
  line(x-4,y+12,x,y+16,black);line(x+4,y+12,x,y+16,black);px(x,y+16,hot)
end
local function make(name,w,h,count,names,draw)
  local path=app.fs.joinPath(dir,name..".aseprite")
  assert(not app.fs.isFile(path),"Keep edited sources")
  local s=Sprite(w,h,ColorMode.RGB)
  local layers={}
  for k,title in ipairs(names) do
    local l=k==1 and s.layers[1] or s:newLayer()
    l.name=title
    layers[k]=l
  end
  for f=1,count do
    if f>1 then s:newEmptyFrame() end
    s.frames[f].duration=({100,67,83,67,50,50,67,50,67,67,83,100})[f]
    for k,l in ipairs(layers) do
      im=Image(w,h,ColorMode.RGB)
      draw(k,f-1)
      if not im:isEmpty() then s:newCel(l,f,im,Point(0,0)) end
    end
  end
  local tag=s:newTag(1,count)
  tag.name=count>1 and "wards_throw_and_swing" or "west_landing"
  s:saveAs(path)
  s:close()
  local check=app.open(path)
  assert(#check.layers==#names and #check.frames==count and check.colorMode==ColorMode.RGB)
  print(name.." reopened "..#check.layers.." layers / "..#check.frames.." cels")
  check:close()
end
make("locks",160,120,12,{"Rear jambs","Crown and collars","Forged leaf","Hinge knuckles","Lock and bolt","Key bow and wards","Gilt catches"},function(layer,f)
  local open=({0,0,0,0,0,0,0,4,12,21,30,36})[f+1]
  for n=0,1 do
    local x=40+n*80
    local strike=x-16+open
    if layer==1 then
      for _,side in ipairs({-1,1}) do
        local a=x+side*24
        bar(a-4,24,9,94)
        band(a-5,111,11,6,ink);band(a-4,112,9,2,cold)
        for j=34,107,24 do
          bar(a-5,j,11,6);band(a-4,j+1,9,1,old);stud(a,j+3)
        end
        for r=0,4 do
          line(a,24+r,x,5+r,({ink,cold,iron,oak,ink})[r+1])
        end
      end
      bar(x-27,29,55,5)
    elseif layer==2 then
      for j=-14,14,7 do
        local y=9+math.abs(j)
        band(x+j-2,y,5,28-y,ink);band(x+j-1,y,2,28-y,cold)
      end
      for r=10,0,-1 do crest(x,18,r,r==10 and ink or r==9 and old or black) end
      crest(x,18,7,honey);crest(x,18,5,oak)
      if n==0 then
        line(x-4,18,x,14,hot);line(x-4,18,x,22,honey);band(x-3,18,8,1,honey)
      else
        for j=-3,3,3 do band(x+j,15,1,7,honey);px(x+j,14,hot) end
        band(x-4,20,9,2,old)
      end
    elseif layer==3 then
      local w=x+20-strike
      for j=0,5 do
        local a=strike+math.floor(w*j/5)
        bar(a-2,34,4,82)
        if j>0 and j<5 then
          px(a,43+j%2*5,shine)
          for k=0,2 do line(a-k,49+k,a,54,old);line(a+k,49+k,a,54,honey) end
        end
      end
      for _,y in ipairs({36,64,105}) do
        bar(strike-2,y,w+5,6)
        for j=0,3 do stud(strike+math.floor(w*j/3),y+3) end
      end
      if n==0 then
        line(strike,70,x+20,102,oak);line(strike,71,x+20,103,ink)
        line(strike,102,x+20,70,old)
      end
    elseif layer==4 then
      for _,y in ipairs({38,65,103}) do
        band(x+18,y-1,6,10,black);band(x+19,y,4,8,old);band(x+20,y,1,7,honey)
        band(x+16,y+3,9,2,oak);px(x+19,y+3,hot)
      end
    elseif layer==5 then
      local shift=({0,0,0,0,1,4,8,10,10,10,10,10})[f+1]
      if open==0 then bar(x-25+shift,85,16,5) end
      local a=strike+1
      for j=-6,6 do
        local w=math.min(5,8-math.abs(j))
        band(a-w,88+j,2*w+1,1,black);band(a-w+1,88+j,2*w-1,1,old)
      end
      crest(a,88,4,honey);crest(a,88,3,oak);band(a-1,86,3,3,ink);band(a,89,1,3,ink)
    elseif layer==6 and f>0 and f<=6 then
      local a=strike+1
      local dx=({-13,-10,-7,-6,-4,-7})[f]
      line(a+dx,88,a,88,hot);line(a+dx,89,a,89,oak)
      crest(a+dx,88,f==4 and 1 or 3,honey)
      band(a-3,87+(f>=4 and -2 or 2),2,3,honey)
    elseif layer==7 then
      if f==5 or f==6 then
        band(x-19,83,1,9,honey);band(x-22,87,7,1,hot)
      end
      for _,v in ipairs({-24,24}) do px(x+v,29,honey) end
    end
  end
end)
make("landing",448,206,1,{"Shade in the recess","Crown pier","Stone courses","Sconce spill","Cut lanterns","Floor and threshold","Wax and lime"},function(k,f)
  if k==1 then
    band(0,0,448,199,"090d19",64)
    for j=0,447 do
      local a=j<102 and 170 or 94
      band(j,123,1,75,"0b101e",a)
    end
  elseif k==2 then
    for r=0,7 do
      local y=r*25
      bar(0,y,82,25)
      band(0,y,60,24,"101527")
      band(57,y+2,8,20,iron)
      line(67,y+1,76,y+1,cold)
    end
    for x=15,66,13 do bar(x,0,10,198) end
    for y=6,189,44 do bar(7,y,74,9) end
  elseif k==3 then
    for x=5,446,15 do
      line(x,200,x+8,200,cold)
      line(x+3,201,x+9,201,iron)
    end
  elseif k==4 then
    halo(372,108,96,104,"e98a38",145);halo(372,199,82,26,"faac53",127)
    halo(122,99,48,68,"b86844",97)
  elseif k==5 then
    lantern(372,103);lantern(122,94)
  elseif k==6 then
    for j=0,20 do
      line(327+j*2,198,328+j*2,198,j%3==0 and old or oak)
    end
  elseif k==7 then
    for _,x in ipairs({80,99,174,224,310,376,381,414}) do
      band(x,196,3,2,cold);px(x+2,195,shine)
    end
  end
end)
