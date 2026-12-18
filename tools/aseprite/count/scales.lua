-- Weighing bed, return chains, tensioners, the loose and suspended tests.
local root=assert(app.params.root)
local dest=assert(app.params.dest).."/scales.aseprite"
assert(not app.fs.isFile(dest),"Existing master")
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local p,add,mid,axis,line,put,stroke,grid,band=D.p,D.add,D.lerp,D.axis,D.line,D.put,D.stroke,D.grid,D.band
local s=Sprite(128,96,ColorMode.RGB)
D.paper(128,96,64,96)
local L={}
for i,n in ipairs({"Cast","Bindings","Glints","Powder","Guide"}) do
 local l=i==1 and s.layers[1] or s:newLayer()
 l.name=n l.isVisible=i<=4 L[i]=l
end
local proof=Image(1024,384,ColorMode.RGB)
local function cel(i,n)
 if D.im:shrinkBounds().width>0 then D.save(s,L[n],i+1) end
 D.clear()
end
local function bar(x,y,w,ramp)
 for k=1,#ramp do line(p(x,y+k-1),p(x+w-1,y+k-1),ramp:sub(k,k)) end
end
local function ring(at,r,ink,thin)
 local start
 for deg=0,360,6 do
  local a=axis(at,deg)(r,0)
  if start then line(start,a,ink) end
  start=a
 end
end
local function bolts(q)
 grid(add(q,-2,-2),{".#1##","#0752#","#1431#","#1110#",".###."})
end
local function drum(i,at,step)
 for j=0,8 do
  local a=axis(at,j*45+step)
  stroke(a(14,0),a(17,0),3,3,"#011123")
 end
 for r=15,2,-1 do ring(at,r,({"#","1","4","2","1","0","A","C","B","A","1","0","1","2"})[16-r]) end
 for j=0,6 do
  local a=axis(at,j*60+step)
  line(a(6,0),a(14,0),"3")
  line(a(6,1),a(14,1),"1")
  put(a(11,-2),"C")
 end
 cel(i,1)
 stroke(add(at,-5,-16),add(at,0,0),6,6,"#011234")
 ring(at,5,"C") ring(at,4,"A") bolts(at)
end
D.clear()
for i=0,31 do
 if i>0 then s:newEmptyFrame() end
 s.frames[i+1].duration=.083
 if i<4 then
  bar(-39,-18,78,"#A101210x#")
  bar(-36,-18,72,i==0 and "DFGFEDCBB#" or "CBBA0001xx")
  for j=-34,32,6 do
   local a=p(j,-17)
   line(a,add(a,0,6),"A")
   put(add(a,1,2),i==0 and "F" or "C")
   put(add(a,3,5),"x")
  end
  cel(i,1)
  for j=-1,1,2 do
   grid(p(j*33-4,-19),{"..#DB#...","#DFFEECA#","#FGDCCCB#","#DC222CB#","#DB124BC#","#CB001BA#","#ABBAABA#",".##ABB##."})
   if i==0 then line(p(j*32,-19),p(j*27,-19),"G") end
  end
  grid(p(-9,-17),{".#CCBEBCCRCCBCAB#.","#CDABBBEEBCBBWACB#","#DCOA1DCA1DBCADAB#","0CC01CEB1DBx1BBAB#","#1CC101BB1BE0CBA#.",".#x1BAAABBBBABB#..","..############...."})
  cel(i,2)
  if i==0 then
   grid(p(-8,-28),{".......#GD#.....","......#GGFC#....",".....#EGFEEB#...","....#FGGEDDCB#..","...#FGFEEBCDCB#.","...#FFDBA#ADBB#.","...#EDB0#1DCBB#.","...#FEBCBCDCBA#.",".#DEFGGGFFEDDC#.","#EGFEDDDEEEDCCB#","#FEBACDEEDCCBBAB","#CABCBAABBBAAAB#",".##FFFEEDDDEED#."})
  elseif i==1 then bar(-8,-18,16,"12x01")
  elseif i==2 then bar(-8,-18,16,"CCBBA")
  else bar(-8,-16,16,"EDB") end
  cel(i,3)
 elseif i==4 or i==5 then
  for j=0,13 do
   local offset=i==4 and 0 or math.floor(math.sin(2*math.pi*j/14)*5)
   local pos=p(offset-3,-87+j*6)
   local odd=j%2==1
   grid(pos,odd and {"..#1#..","..#4x..","..#40..","..#21..","..#10..","..#20..","..x30..","..#10..","..#2x.."} or {".#212#.","#24#11#","#21.01#","#21.00#","#10.02#","#10.01#","#10.02#","#02#10#",".#21x#."})
   if i==4 and j%2==0 then put(add(pos,2,1),"5") end
  end
  cel(i,1)
 elseif i==6 or i==26 then
  if i==6 then bar(-29,-44,58,"#x01123310x#") end
  drum(i,p(0,-22),i==6 and 0 or 18)
  cel(i,2)
 elseif i==7 then
  grid(p(-6,-45),{"...#3334#....","..#364554#...","..#4300133#..",".#01x#xx12#..",".#0230x021#..","#011112231#..","#############"})
  for j=0,37 do
   local k=math.max(0,6-j,j-34)
   local y=-38+j
   bar(-20+k,y,40-k*2,"#")
   if j>0 and j<37 then
    bar(-19+k,y,38-k*2,"0")
    bar(-18+k,y,35-k*2,"2")
    line(p(-14+k,y),p(8,y),"1")
    put(p(-17+k,y),j%7<4 and "5" or "4")
    put(p(15-k,y),"3")
    put(p(16-k,y),"0")
    line(p(13-k,y),p(14-k,y),"3")
   end
  end
  cel(i,1)
  for _,x in ipairs({-12,9}) do
   bar(x-1,-36,5,("A"):rep(34))
   bar(x,-35,2,("C"):rep(32))
   bar(x,-35,1,("D"):rep(28))
  end
  for _,y in ipairs({-34,-9}) do
   bar(-20,y,40,"#DCCBA#")
   for _,x in ipairs({-14,12}) do bolts(p(x,y+3)) end
  end
  grid(p(-6,-27),{"...#DCCC#...","..#DFGECC#..",".#FFDCBECA#.","#DEC#0ACDA#.","#FB#0#1DCB#.","#DA1#x1CBA#.","#CB1101BBB#.","#EBCABBCCB#.","#FEEDDDECB#.","#EEEBCDCDB#.","#DB#00ACBA#.","#BA#x#ABAA#.","#CA1#0ACBA#.","#EE222CCCA#.","#DDEEEDCCB#.",".#BBBCCAA#.."})
  cel(i,2)
  bar(-15,-37,27,"4")
  bar(-12,-3,28,"2")
  for j=0,5 do line(p(j*4-14,-3),p(j*4-11,-7),"5") end
  cel(i,3)
 elseif i<12 then
  local r=10+(i-8)*4
  for j=-4,4 do
   local w=r-math.floor(j*j*.5)
   line(p(-w,-6+j),p(w,-6+j),app.pixelColor.rgba(12,6,16,185-22*math.abs(j)))
  end
  cel(i,1)
 elseif i<16 then
  local f=i-12
  for j=1,18 do
   local way=j%2==1 and -1 or 1
   local at=p(way*(5+f*4+j*2),-6-math.floor((j%5+1)*(f+2)+j%3*3)-f*2)
   if j%3==0 then grid(at,{".52","321","10."})
   else line(at,add(at,way*2,-1),j%2==0 and "F" or "E") end
  end
  cel(i,4)
 elseif i<20 then
  local a=axis(p(0,-8),35+90*(i-16))
  for j=-6,6 do
   local w=6-math.floor(j*j*.1)
   line(a(-w,j),a(w,j),"#")
   if math.abs(j)<6 then line(a(-w+1,j),a(w-1,j),({"G","F","E","F","D","C","B","C","C","B","A"})[j+6]) end
  end
  ring(p(0,-8),3,"A") ring(p(0,-8),2,"B")
  line(a(-3,0),a(2,0),"G")
  line(a(0,-2),a(0,3),"F")
  cel(i,1)
 elseif i<=21 then
  local wide=i==20 and 14 or 22
  for j=-1,1,2 do
   local at=p(j*wide,-6)
   line(at,add(at,-j*7,-4),"L")
   line(at,add(at,-j*7,-3),"G")
   line(at,add(at,-j*7,3),"L")
   if i==21 then
    for k=1,2 do
     local b=add(at,j*6*k,0)
     line(b,add(b,-j*3,-2),"L")
     line(b,add(b,-j*3,-1),"F")
    end
   end
  end
  bar(-4,-6,9,"EB")
  cel(i,3)
 elseif i<=25 then
  for j=0,18 do
   local q=p((j%2==0 and -1 or 1)*(17+j%5*2),-46+j*2+(i-25)*4)
   if j%3==0 then put(q,"j") else put(q,"2") end
  end
  cel(i,4)
 elseif i==27 then
  grid(p(-6,-12),{"...#CEEB#....","..#FGFDB#....","..#ECDB#.....","..#354#......","..#321#....2#","..#531#...35#","..#3410##152#","..#253210311#","...#3344321#.","....#00210#..",".....#####..."})
  cel(i,2)
 else
  local size=({6,10,4,2})[i-27]
  local q=p(4,-17)
  for _,k in ipairs({0,90,180,270}) do
   local a=axis(q,k)
   line(q,a(size,0),"F")
   line(q,a(size-2,0),"9")
   put(a(1,1),"G")
  end
  cel(i,3)
 end
 put(p(0,-1),"G")
 cel(i,5)
 local img=Image(128,96,ColorMode.RGB)
 img:drawSprite(s,i+1)
 proof:drawImage(img,Point(i%8*128,math.floor(i/8)*96))
end
for _,t in ipairs({{1,4,"bed"},{5,6,"chain"},{7,7,"drum"},{8,8,"test"},{9,12,"shadow"},{13,16,"impact"},{17,20,"brass"},{21,22,"mark"},{23,26,"dust"},{27,28,"lift"},{29,32,"gleam"}}) do
 local tag=s:newTag(t[1],t[2])
 tag.name=t[3]
end
s:saveAs(dest)
if app.params.proof then proof:saveAs(app.params.proof) end
print("Scales",#s.frames,#s.layers,#s.tags,dest)