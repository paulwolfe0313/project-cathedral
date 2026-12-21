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
make("pier",168,354,1,{"Cut stone","Ribs and plinth","Chisel strokes","Drapery","Royal wax","Struck tally"},function(k)
  if k==1 then
    band(0,0,86,354,ink)
    for j=0,15 do
      local y=23*j
      band(0,y,85,22,iron);band(1,y,82,1,"31374a")
      band(79,y+1,3,20,"242a40")
      band(84,y+1,1,20,cold)
      for x=0,77 do
        if (x*13+j*47)%27==2 then px(x,y+7+(x*31+j*11)%14,"151e2f") end
      end
    end
  elseif k==2 then
    for _,x in ipairs({-2,10,59,72}) do
      bar(x,0,10,354)
      band(x+5,0,4,354,"101726")
      band(x+6,0,1,354,"272e40")
    end
    for j=0,8 do
      local y=j*43+4
      band(0,y,84,2,ink);band(0,y,84,1,"3c485b")
    end
    for _,y in ipairs({46,52,237,245,251,321,326}) do
      band(0,y,89,6,ink)
      band(0,y+1,88,3,iron);band(0,y+1,88,1,cold)
      for x=5,89,12 do band(x,y+2,2,2,"3e4657") end
    end
    for j=0,24 do
      local x=86+math.floor(28*math.sqrt(1-j/24))
      line(87,8+j,x+4,j+8,iron);px(x+4,j+8,cold)
    end
  elseif k==3 then
    for j=0,4 do
      local a=20+j
      line(a,104,39,68+j,ink)
      line(58-j,104,39,68+j,cold)
    end
    band(25,107,29,119,ink)
    for j=0,6 do
      line(25+j,107,39,78+j,cold);line(54-j,107,39,78+j,cold)
      band(24+j*5,114,2,113,iron)
    end
    for r=0,4 do
      line(28,207+r,49,180+r,ink);line(49,207+r,28,180+r,ink)
    end
    for j=0,2 do
      for b=0,3 do line(31+b*4,272+j*13,30+b*4,280+j*13,cold) end
      line(28,279+j*13,46,273+j*13,"555368")
    end
  elseif k==4 then
    bar(14,70,50,5)
    for x=0,31 do
      local last=157-math.floor(math.abs(16-x)*.93)-((x*57)%5)
      local pal={"221525","331927","4d2331","562632","472335","401e31","301a26","210f24"}
      band(24+x,74,1,last-74,pal[x%8+1])
      if x%8==3 then band(24+x,84,1,16,"652c36") end
      px(24+x,last-4,old)
    end
    for x=0,3 do stud(26+x*9,73) end
  elseif k==5 then
    for r=0,2 do crest(39,110,11-r,({old,black,"773735"})[r+1]) end
    for x=-2,2 do
      band(39+x*2,105+math.abs(x),1,10-math.abs(x),old)
    end
    line(34,111,38,116,honey);line(38,116,44,111,old)
    band(37,116,5,2,old)
    line(32,124,39,132,old);line(39,132,46,124,old)
  else
    band(112,6,56,23,ink);band(113,7,54,20,oak);band(114,8,52,18,black)
    for j=0,1 do
      band(115,8+17*j,50,1,old)
      stud(116,13+7*j);stud(163,13+7*j)
    end
    local sig={"1000101000010001010101","0101001000010001010101","0010001000010001010101","0010001000001010010101","0101001000001010010101","1000101111000100010101"}
    for j,row in ipairs(sig) do
      for i=1,#row-2 do if row:sub(i,i)=="1" then
        band(124+math.floor(i*1.6),10+j*2,1,2,j==1 and hot or honey)
      end end
    end
  end
end)
