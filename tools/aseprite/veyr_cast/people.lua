-- Original profiles with shared Watch leg, arm and glove joints. Origin relative
-- to the stance. The archer's base elevation is applied after aiming the line.
return function(D,id,code)
 local p,add,mid,axis,line,put,stroke,grid,band,dot=D.p,D.add,D.lerp,D.axis,D.line,D.put,D.stroke,D.grid,D.band,D.dot
 local e,arc,track,oval,ring=D.ease,D.arc,D.track,D.oval,D.ring
 local sin,cos,pi=math.sin,math.cos,math.pi
 local layers={"Court objects","Far leg","Coattails","Boot and knee","Load","Far sleeve","Chest","Waist and livery","Profile","Implement","Near sleeve","Guard","Grip","Insignia","Line and impact","Pivots"}
 local bow,guard,worker=code=="BOW",code=="GRD",code=="DOL"
 local pike,inspect,chain,crown=id=="pikeman",id=="inspector",id=="hookman",id=="halberdier"
 local tall,cross,hunt,signal=id=="parapet",id=="crossbow",id=="hunter",id=="signal"
 local dead,mallet,haul,tongs,mender=id=="bearer",id=="mason",id=="hauler",id=="founder",id=="mender"
 local leather,iron,cloth,gold="#abcde","#01234568","#hijklm","#ABCDEF"
 local mat=guard and iron or (bow and (hunt and "#abcde" or "#NOPQR") or (mender and "#abcdef" or "#hijkl"))
 local heads={
   pike={
    "....####....","..##6784##..",".#57564331#.",".#7443212D#.",".#3FEEDDDB#.","#231100001##",
    "####x##tusx#","..#C14#abp#.",".#0203#llm#.",".#21##cih#..","..##x10##..."},
   inspector={
    "...######....","..#242354#...",".#45764411#..",".#3432x001#..","##FDECCDDF##.",
    "#01111100000#",".##i#rb#sts#.","..#i#eqob#tu#","..#libbdtsb#.","..#i##ayqrs#.","...#11xx##..."},
   helmet={
    "....####....","..##DE853##.",".#353822335#",".#64581x13D#",".#FEEDCCDDC#","##211x0###0#",
    "#33115#xMqx#","#21145#2x1#.",".#2135D456#.",".#21321245#.","..#x01334#..","...####....."},
   bow={
    "....#####....","...#ldede#...","..#76c3e42#..",".#843d23120#.","#653cCEECCB##","##00x11x0x0x#",
    "..#i#prp#s#..","..#hbrrqp#u#.","..#ahbbqsr#..","...#haxboq#..","....#00xx#..."},
   hood={
    "....####.....","...#eeec#....","..#fdccc###..",".#deedcddec#.",".#eebc#aha#..","#bcecd##po#..",
    "#codbd#qt#s#.","#bcdb#xqrts#.","#dbbaoqbpr#..","#baahp#qsp#..","#a#ph#####..."},
   living={
    "..######..",".#iijkl##.","#hgllmkkj#","#jdbccddb#","#aorrrprq#","#dqbrq#p#.",
    ".#cqqrspt#",".#acretr#.",".#pbbaqpp#","..##obqq#.","....####.."},
   gone={
    ".######....","#lijkllk#..","#kljjjilk#.","#ijkkmlji#.","#hiiijijj#.",".#ijhlk##x#",
    ".#lhjhl#0#.",".#ikiijkhm#","..#hjh#hj#.","..##llihi#.","....#hh##.."}
 }
 local masks=pike and heads.pike or inspect and heads.inspector or guard and heads.helmet or hunt and heads.hood or bow and heads.bow or mender and heads.living or heads.gone
 local function cart_wheel(axle)
  D.wheel(axle,15)
  local x,y=table.unpack(axle)
  D.plank(p(x-13,y-15),p(x+25,y-15),4)
  stroke(p(x+22,y-14),p(x+20,y-29),2,2,leather)
  D.sack(p(x+8,y-18),14)
 end
 local function place(q)
  if pike then
   D.cart(-53,0,true)
   D.rope(p(-33,-32),p(-22,-28),8,"f")
   grid(p(-30,-24),{"######","#mnml#","#khhk#","#lkkk#","#hkhk#","#lllm#","######"})
  elseif inspect then
   D.plank(p(-62,-26),p(-25,-26),3)
   for _,x in ipairs({-56,-34}) do stroke(p(x,-24),p(x,-3),3,3,leather) end
   stroke(p(-56,-27),p(-56,-39),2.2,2.4,gold)
   D.plank(p(-59,-40),p(-53,-40),2)
   D.plank(p(-48,-31),p(-26,-31),3)
   for j=1,4 do line(p(-53+j,-32-j),p(-41+j,-32-j),j%2==0 and "l" or "k") end
   q.K.fire(p(-56,-42),3)
  elseif chain then
   D.plank(p(-92,-4),p(-28,-4),4)
   D.wheel(p(-58,-33),25)
   q.K.chain(p(-33,-35),p(-45,-3),4,10,"8")
   stroke(p(-58,-33),p(-71,-8),4,5,leather)
   ring(p(-58,-33),5,"E")
  elseif cross or mallet then
   local x=cross and 24 or 52
   for j=1,(cross and 3 or 1) do
    local y=-6-(j-1)*11
    for u=-5,5 do
     local shade=({"#","6","5","4","4","3","3","3","2","1","#"})[u+6]
     line(p(x-11+math.max(0,-u-3),y+u),p(x+13-math.max(0,math.abs(u)-3),y+u),shade)
    end
    line(p(x-11,y-3),p(x-11,y+3),"1")
    line(p(x+12,y-4),p(x+12,y+4),"1")
    line(p(x-10,y-2),p(x-10,y+4),"4")
    line(p(x+7,y),p(x+11,y-1),"2")
    line(p(x-7,y-4),p(x+8,y-4),"5")
    arc({p(x+5,y-4),p(x+2,y-1),p(x+5,y+3)},"2")
   end
  elseif signal then
   stroke(p(-37,-4),p(-37,-30),4,3,iron)
   for i=-2,2 do q.K.fire(p(-37+i*3,-35),i) end
   for i=-2,2 do
    line(p(-37+i*3,-30),p(-37+i*5,-40),"0")
    put(p(-37+i*5,-40),"D")
   end
   line(p(-47,-41),p(-27,-41),"E") line(p(-45,-31),p(-29,-31),"C")
  elseif hunt then
   cart_wheel(p(181,-15))
   for j=1,5 do
    local x=17+j*10
    line(p(x,-1+j%2),p(x+3,-1+j%2),"h")
    put(p(x+4,-2+j%2),"k")
   end
  elseif haul then
   stroke(p(202,-4),p(202,-56),6,6,leather,true)
   for j=1,4 do line(p(195,-25+j*3),p(207,-25+j*3),"e") end
   ring(p(193,-31),4,"5")
  elseif mender then
   D.plank(p(-55,-6),p(-19,-6),6)
   D.sack(p(-32,-12),-27)
  end
  if tall or cross then
   local h=tall and 42 or 51
   for j=0,2 do stroke(p(177+j*8,-4),p(177+j*8,-h+j*2),5,5,"#zabccde",true) end
   for j=0,1 do D.plank(p(170,-8-j*20),p(200,-9-j*20),3) end
  end
 end
 local function pikehead(q,a)
  local tip=a(crown and 57 or 79,0)
  local ferrule=a(crown and -22 or -31,0)
  stroke(ferrule,tip,2,1.7,"#acde")
  line(ferrule,tip,"d")
  stroke(ferrule,add(mid(ferrule,tip,.07),0,0),2.2,2,"#23457")
  for j=0,3 do band(ferrule,tip,.085+j*.021,2,j%2==0 and "2" or "E") end
  if crown then
   local at=a(46,0)
   for j=-10,10 do
    local r=math.sqrt(100-j*j)
    line(a(44+j,-5),a(44+j,-10-r*.36),"1")
    line(a(44+j,-7),a(44+j,-9-r*.36),"4")
    put(a(44+j,-10-r*.36),"8")
   end
   stroke(a(44,-9),a(44,5),5,3,"#013467")
   stroke(a(44,5),a(37,11),4,1.2,"#12356")
   stroke(a(44,-1),a(60,0),4,1,"#134568")
   ring(at,3,"E") put(at,"F")
   tip=a(60,0)
  else
   stroke(a(61,0),a(66,0),2.7,2.9,"#12368")
   stroke(a(68,0),a(81,0),4,1,"#124678")
   line(a(65,0),a(81,0),"8")
   line(a(67,1),a(77,1),"3")
   stroke(a(63,-5),a(63,5),1.7,1.7,gold)
   for j=1,3 do line(a(62-j,3),a(58-j,5+q.lag*2),j==1 and "Q" or "P") end
  end
  return tip
 end
 local function tub(a)
  for j=-10,9 do
   local i=math.abs(j)
   line(a(j,-6),a(j*.78,5),"#")
   line(a(j,-5),a(j*.8,4),j%4==0 and "b" or i>6 and "c" or "d")
  end
  for _,v in ipairs({-5,2,4}) do
   line(a(-9,v),a(9,v),"1") line(a(-8,v+1),a(8,v+1),"4")
  end
  for j=-3,3 do stroke(a(j*2,-6),a(j*2,-8+j%3),2,2,"#23456") end
  for j=-10,10,20 do dot(a(j,0),2,"1") put(a(j,0),"E") end
 end
 local function falling(f,src,count)
  for j=1,count do
   local age=f-20-j%5
   if age>=0 and age<7 then
    local y=math.min(-2,src[2]+age*age*3-j%4)
    local x=src[1]+age*(3+j%4)
    if y>=-2 then y=y-(age%2)*(j%3) end
    stroke(p(x,y),p(x+1,y-1),j%3+1,j%3+1,"#234567")
   end
  end
 end
 -- Pike shaft, baton, chain tip, hooked steel or working grip.
 -- Needle and tongs have separate lever tracks. None of the drawn edges
 -- drives a collision test. Pauses are authored even on the return.
 local function grips(q)
  local f=q.i
  local w,a,b,z=q.wake,q.set,q.thrust,q.exhale
  local x,y,dir,spread
  if pike or crown then
   x,y,dir,spread=track(f,crown and {
    {1,12,-30,-82,13},{9,12,-30,-82,13},{12,7,-36,-64,14},{15,0,-41,-101,11},{18,-5,-49,-139,16},
    {19,-5,-49,-139,16},{20,-2,-51,-101,18},{21,10,-41,-43,19},{22,15,-27,19,20},{24,15,-27,19,20},
    {28,3,-26,20,19},{29,6,-27,11,18},{31,14,-33,-49,15},{32,12,-31,-79,13}}
    or {{1,13,-31,-76,13},{9,13,-31,-76,13},{12,10,-33,-61,15},{15,7,-28,-57,17},
        {16,4,-33,-41,20},{18,-3,-35,-12,22},{19,-3,-35,-12,22},{20,3,-35,-6,20},
        {21,18,-32,-3,16},{22,21,-31,-2,14},{24,21,-31,-2,14},{26,18,-30,-1,14},
        {29,9,-32,-31,17},{32,13,-31,-76,13}})
   q.r=p(x,y+z)
   q.axis=axis(q.r,dir)
   q.l=q.axis(spread-4*b,0)
  elseif inspect then
   local check=e(f,17,20)-e(f,21,24)
   local knock=e(f,22,24)-e(f,25,29)
   q.l=add(q.chest,14+10*check,-2+check*3)
   q.r=add(q.chest,12-15*w+knock*17,-4+w*9+z*2-knock*12)
   q.axis=axis(q.r,track(f,{{1,62},{12,78},{15,-38},{20,-109},{22,-86},{24,11},{25,23},{29,62}}))
  elseif chain then
   q.l=add(q.chest,14,-2)
   local angle=math.rad(-335*e(f,12,19))
   q.r=add(q.chest,5+math.cos(angle)*9+6*b,3+math.sin(angle)*16)
   local tx,ty=track(f,{{1,28,-21},{9,30,-26},{12,19,-11},{14,-8,-46},{16,-32,-24},{18,6,-13},{19,43,-8},
      {20,55,-6},{22,82,-13},{23,90,-9},{25,78,-7},{27,55,-8},{30,29,-15},{32,28,-19}})
   q.tip=p(tx,ty+q.lag*2)
  elseif dead then
   -- The wrists hoist first. Delay both shoulder and sternum until frame 16.
   x,y,dir=track(f,{{1,17,-30,1},{8,17,-30,1},{12,18,-30,1},{13,16,-48,-6},{15,16,-49,-6},
    {17,14,-53,-6},{19,13,-53,0},{20,23,-51,28},{21,29,-45,69},{23,30,-40,109},{25,29,-40,109},
    {28,23,-33,46},{30,17,-32,0},{32,17,-30,1}})
   q.axis=axis(p(x,y+q.tic),dir+q.tic*3)
   q.r=q.axis(-10,0) q.l=q.axis(10,0)
  elseif mallet then
   x,y,dir=track(f,{{1,9,-29,12},{9,9,-29,12},{12,9,-29,12},{13,-2,-43,-45},{15,-3,-44,-49},
    {17,-3,-51,-116},{19,-3,-51,-116},{20,-3,-51,-116},{21,7,-44,-60},{22,16,-29,18},
    {27,16,-29,18},{30,10,-26,10},{32,9,-29,12}})
   q.r=p(x,y+q.tic) q.axis=axis(q.r,dir) q.l=q.axis(13,0)
  elseif haul then
   q.l=add(q.chest,11+5*w,12-6*w)
   q.r=add(q.chest,-7+15*w-15*b,17-7*w-5*b)
  elseif tongs then
   q.r=add(q.chest,8+8*b,8+q.tic-20*(e(f,12,13)-e(f,19,22)))
   q.l=add(q.chest,12+5*b,5)
   q.axis=axis(mid(q.r,q.l,.5),-9*w+10-8*b)
  else
   q.l=add(q.chest,10,3-z*3)
   q.r=add(q.chest,2+z*5,-3+z*6)
  end
 end
 local function archery(q)
  local f=q.i
  local lift=e(f,10,15)-e(f,24,30)
  local draw=e(f,12,18)-e(f,19,20)
  local loose=e(f,19,20)-e(f,23,27)
  local angle=(hunt and 5 or signal and -42 or tall and 24 or 0)*lift+((tall and -5 or -27)+q.lag*3)*(1-lift)
  local firing=cross and p(22,-36) or hunt and p(24,-28) or signal and p(17,-55) or p(23,-40)
  q.l=mid(add(q.chest,tall and 17 or 11,8),firing,lift)
  q.h=axis(q.l,angle)
  q.r=mid(add(q.chest,1,-2),q.h(-11-12*draw,0),lift)
  if cross then
   q.r=add(q.l,-16,2)
   if f>=26 then
    local u=(f-26)*1.8
    q.r=add(q.r,4*math.cos(u),4*math.sin(u))
   end
  elseif hunt and f<14 then
   q.r=mid(p(13,-7),add(q.head,5,2),e(f,8,11)-e(f,12,14))
  elseif f>=20 then
   q.r=add(q.chest,-4-8*loose,-1-3*loose+7*(1-loose))
  end
  q.draw=draw
  q.nock=q.h(-11-draw*12,0)
  q.angle=angle
 end
 local function arrow(q)
  local f=q.i
  local h=q.h
  local len=tall and 27 or cross and 13 or hunt and 18 or 23
  local nock=q.nock
  for side=-1,1,2 do
   local a=h(-1,side*4)
   local b=h(-4-q.draw*2,side*len*.58)
   local c=h(-10-q.draw*2,side*len)
   stroke(a,b,2.2,1.9,signal and side<0 and "#IJKLM" or "#abdef")
   stroke(b,c,1.9,1.1,signal and side<0 and "#IJKLM" or "#abdef")
   line(a,c,cross and "4" or "d")
   line(c,nock,cross and "6" or "l")
   line(c,h(-10,side*(len+1)),"g")
   for j=1,3 do put(h(-2-j,side*(j+6)),signal and "M" or "D") end
  end
  if cross then
   stroke(h(-28,1),h(6,0),3.5,2.3,"#acde")
   line(h(-26,-2),h(6,-2),"5")
   ring(h(-16,2),4,"5") ring(h(-16,2),2,"C")
   line(h(-16,2),q.r,"D")
  else
   stroke(h(0,-5),h(0,5),2,2,leather)
   for j=-5,4,3 do line(h(-2,j),h(1,j-1),"f") end
  end
  if signal and f>=12 and f<=19 then q.K.fire(add(nock,11,-2),2) end
  return h(-10,-len)
 end
 local function flight(q)
  local f=q.i
  if f<12 or f>28 then return end
  local endpt=hunt and p(167,-14) or tall and p(173,32) or signal and p(148,-1) or p(173,-36)
  local n=signal and 25 or 24
  local reach=math.min(1,(f-19)/(n-19))
  local start=q.h(6,0)
  local dir=q.angle
  local tip
  if f<20 then
   tip=axis(q.nock,dir)(cross and 22 or 30,0)
  elseif signal then
   local x,y,a=track(f,{{20,29,-68,-48},{21,47,-104,-53},{22,84,-132,-11},
                          {23,117,-117,42},{24,135,-62,71},{25,148,-1,78}})
   tip=p(x,y) dir=a
  else
   tip=mid(start,endpt,reach)
   dir=hunt and 5 or tall and 24 or 0
  end
  local shaft=axis(tip,dir)
  local size=cross and 20 or 29
  line(shaft(-size,1),shaft(0,1),"#")
  line(shaft(-size,0),shaft(0,0),"g")
  line(shaft(-3,-1),shaft(0,0),"9")
  line(shaft(-size,-2),shaft(-size+4,0),"6") line(shaft(-size,2),shaft(-size+4,0),"m")
  if signal then
   q.K.fire(shaft(-2,-2),3)
   if f>=17 and f<=24 then
    for i=-2,2 do line(add(endpt,i*7,-1),add(endpt,i*7+4,0),"E") end
   end
  end
  if f>=n then D.sparks(f-n,endpt[1],endpt[2],7,8) end
  return tip
 end
 local function implement(q)
  local f=q.i
  local a=q.axis
  if pike or crown then return pikehead(q,a)
  elseif bow then return arrow(q)
  elseif inspect then
   if f<13 or f==32 then
    local stamp=add(q.r,1,6)
    stroke(q.r,stamp,1.9,1.7,gold) dot(stamp,3,"B") line(add(stamp,-2,1),add(stamp,2,1),"G")
    if f<9 then
     grid(add(stamp,-4,3),{"######","#nmklm#","#lhlkm#","#mlklm#","#ijk#"})
    end
   else
    stroke(a(-5,0),a(23,0),2,3,"#acde")
    band(a(-5,0),a(23,0),.91,3,"D")
    band(a(-5,0),a(23,0),.88,3,"2")
   end
   return a(23,0)
  elseif chain then
   local sag=(1-q.thrust)*(5+q.lag*2)
   local links=math.max(5,math.floor(math.abs(q.tip[1]-q.r[1])/3))
   q.K.chain(q.r,q.tip,sag,links,"8")
   for j=1,links do
    local t=j/links
    local v=add(mid(q.r,q.tip,t),0,sin(math.pi*t)*sag)
    if j%2==0 then ring(v,2,"2") put(add(v,1,-2),"6") else line(add(v,-1,-1),add(v,1,0),"5") end
   end
   local hook=axis(q.tip,track(f,{{1,0},{12,2},{16,120},{18,265},{20,302},{23,360},{32,360}}))
   stroke(hook(-1,0),hook(5,3),2,3,iron)
   stroke(hook(5,3),hook(11,-3),3,1.2,iron)
   ring(q.tip,3,"D")
   return hook(11,-3)
  elseif dead then tub(a) return a(10,-6)
  elseif mallet then
   stroke(a(-8,0),a(44,0),2.7,2.4,leather)
   stroke(a(39,-8),a(39,8),7,8,"#acde",true)
   for j=-6,6,12 do stroke(a(33,j),a(44,j),2.6,2.6,iron) end
   dot(a(39,0),3,"1") put(a(39,-1),"8")
   return a(39,13)
  elseif tongs then
   local open=e(f,15,19)-e(f,22,23)
   for j=-1,1,2 do
    local y=j*(3+9*open)
    local jaw=a(47,y)
    stroke(j<0 and q.l or q.r,a(21,0),2.2,2.6,"#01234")
    stroke(a(21,0),jaw,2.6,3.3,"#01234")
    stroke(jaw,a(51,y-j*3),3.3,1.5,iron)
    line(a(45,y),a(50,y-j*2),"7")
   end
   ring(a(21,0),3,"E") put(a(21,0),"F")
   return a(50,0)
  elseif mender then
   D.rope(q.r,q.l,11,"g")
   D.rope(q.r,add(q.shoulder,-4,-4),3,"e")
  end
  return q.l
 end
 local function equipment(q)
  local f=q.i
  if inspect then
   grid(add(q.l,-6,-8),{
    "..#########..",".#656545456#.","#6CCDCDEECC5#","#40HIJJIHH02#","#303JIHHI203#","#3C2IJEDCC04#",
    "#2C2IHFKK504#","#23JHIDKJ203#","#202JJIHH002#","#2A3JKEEJ304#","#2A2IHKJI204#",
    "#203HHIHI203#","#1EDDDCCCCC2#",".#132343432#.","..#########.."})
   ring(q.l,3,"D")
  end
  if pike or crown then
   local top=add(q.shoulder,-4,-5)
   local tie=add(q.shoulder,-5,6)
   local blue=app.pixelColor.rgba(96,165,236,255)
   stroke(top,tie,2.3,1.7,crown and "#HIJK" or "#NOPQ")
   line(top,tie,crown and "M" or blue)
   D.rope(tie,add(q.shoulder,4,4),4,crown and "D" or blue)
   ring(add(q.shoulder,1,0),3,"E")
   put(add(q.shoulder,0,-3),"G")
   if pike then line(tie,add(tie,-3+q.lag,9),blue) end
  elseif guard or bow then
   ring(add(q.shoulder,-1,-1),2,"E") put(add(q.shoulder,-1,-3),"G")
   if signal then
    line(add(q.shoulder,-6,-2),add(q.shoulder,3,3),"L")
    line(add(q.shoulder,-6,-1),add(q.shoulder,3,4),"K")
   end
  elseif worker and not mender then
   local a=add(q.shoulder,-7,-3)
   grid(a,{"######...","#jklmm#..","#hkhhm##.","#hkhjm##.","#lkmml##.","..######."})
   grid(add(a,3,-2),{"######","#mmnm#","#hmhh#","#hmhm#","#hmhh#","#mmnm#","######"})
   put(add(a,4,0),"B")
   local start=haul and add(q.shoulder,1,-5) or q.r
   local snap=e(f,12,13)-e(f,25,30)
   if haul then
    D.rope(start,p(192-q.travel,-31),24*(1-e(f,12,14))+q.tic*2,q.wake>.6 and "g" or "d")
    for j=0,3 do line(add(start,-3,j*2),add(start,5,j*2+4),"d") end
   else
    local top=add(start,-13+14*snap,-24-16*snap+3*q.tic)
    D.rope(start,top,5*(1-snap),snap>.5 and "l" or "i")
    for j=1,6 do put(add(top,0,-j),app.pixelColor.rgba(155,145,111,116-16*j)) end
    ring(start,3,"C")
    if tongs then D.rope(add(q.shoulder,-3,7),add(top,-4,1),3,"k") end
   end
  end
 end
 local function profile(q)
  local f=q.i
  local h=q.head
  stroke(add(q.chest,0,-2),h,5,4,worker and "#hijk" or "#01234")
  if crown then
   for j=-1,1 do
    local m=add(h,-4+j*2,-5)
    stroke(m,add(m,-7,-5-j),2,2,"#HIJKL")
    stroke(add(m,-7,-5-j),add(m,-15+q.lag*2,4+j*3),2,1,"#HIJKL")
   end
  elseif tall then
   local endpt=add(h,-13+q.lag*2,-14+q.lag)
   stroke(add(h,-3,-3),endpt,2.5,1,"#jklmn")
   line(add(h,-4,-5),endpt,"9")
   for j=1,4 do line(add(h,-2-j*2,-1-j*2),add(h,-6-j*2,-6-j*2),j%2==0 and "7" or "l") end
  elseif hunt then
   stroke(add(h,-4,-1),add(h,-12,10+q.lag),4,2,"#abcde")
  end
  q.K.grid(h,masks,q.angle_head,q.k)
  if tongs then
   line(add(h,-4,-2),add(h,3,-2),"A")
   line(add(h,-4,-3),add(h,3,-3),"C")
   ring(add(h,2,-1),3,"B")
   dot(add(h,2,-1),2,"1")
  end
  if chain then
   line(add(h,-6,-1),add(h,-4,7),"4")
   q.K.chain(add(h,-6,2),add(h,2,3),6,7,"5")
  end
 end
 return layers,function(f,save)
  local q=D.profile(f)
  local K=q.K
  local w,a,b,z=q.wake,q.set,q.thrust,q.exhale
  q.k=(crown and 1.16 or (chain or mallet) and 1.12 or hunt and .96 or 1)
  local k=q.k
  q.tic=worker and not mender and ((f==4 and -2) or (f==5 and -1) or (f==7 and 1) or 0) or 0
  local air=worker and not mender and (f==6 and -1 or 0) or z
  local late=e(f,16,18)-e(f,19,21)
  q.base=tall and -59 or 0
  q.travel=haul and math.floor(track(f,{{1,0},{18,0},{19,3},{20,22},{21,55},{22,93},{23,131},{24,166},{25,178},{27,175},{32,174}})) or 0
  local lean=guard and (2*w-4*a+11*b) or worker and (4-6*late+8*b) or 0
  local bend=guard and (a*1.4+b*3) or worker and (4-4*late+3*b) or 0
  local step=guard and 9*b or 1
  if bow then
   lean=hunt and (10-8*w) or (-2*w+3*b)
   bend=hunt and (8-6*w+9*(e(f,12,15)-e(f,25,30))) or cross and 3*w or 1
   step=4*w
  elseif haul then lean=5+9*e(f,15,20) bend=5+4*b
  elseif mender then lean=3+z*1.7 bend=2+z
  elseif chain then lean=2+5*b bend=1+4*b
  end
  q.score={step=step,lift=guard and (3*(e(f,18,20)-e(f,20,22))) or bow and 2*(e(f,8,10)-e(f,10,12)) or 0,brace=2*w}
  q.hip=p(lean*.36,-26*k+bend)
  q.chest=add(q.hip,lean*.59,-15*k+air*.75+math.max(0,bend-2)*.45)
  q.shoulder=add(q.chest,-4+5*b,-1)
  local far=add(q.chest,4+2*b,-1)
  q.head=add(q.chest,worker and not mender and 6 or 2,worker and not mender and -7 or -10*k)
  q.angle_head=worker and not mender and 24-10*late or hunt and 15-13*w or guard and -2+5*b or 0
  if cross then q.head=add(q.head,3,1) end
  if bow then archery(q) else grips(q) end
  place(q)
  D.x=100+q.travel D.y=160+q.base
  D.shade(0,16)
  save(1)
  local mirror=tall and (f<9 or f==32)
  local old=D.put
  if mirror then D.put=function(v,c) old(p(-v[1],v[2]),c) end end
  local metal=guard and not inspect
  K.leg(false,metal) save(2)
  if guard or bow then
   local coat=inspect and "#HIJK" or crown and "#HIJKLM" or chain and "#abcde" or "#NOPQR"
   local n=crown and 32 or chain and 17 or 20
   local a=add(q.chest,-5,2)
   local h=add(a,-6+q.lag-7*b,n)
   stroke(a,h,6,5,coat,true)
   for j=0,2 do
    local v=add(h,j*3-3,2)
    line(add(a,-1,-2),v,j%2==1 and coat:sub(-2,-2) or coat:sub(-3,-3))
    line(v,add(v,1,1+j%2),j%2==0 and "D" or "B")
   end
  end
  save(3)
  K.leg(true,metal) save(4)
  if bow then
   local a=add(q.chest,-7,13)
   local h=add(q.chest,-14,-5)
   stroke(a,h,3.7,4.8,leather)
   for j=1,3 do
    local b=add(h,-5+j*2,-6-j*2)
    line(h,b,"d")
    line(add(b,0,2),add(b,-2,-3),j%2==1 and "k" or "m")
    line(add(b,-2,-1),add(b,0,3),"8")
   end
   band(a,h,.9,4,"E")
  elseif mender or dead or haul then
   stroke(add(q.shoulder,-9,-3),add(q.shoulder,3,-3),4,5,"#hijklm",true)
   D.rope(add(q.shoulder,-10,-1),add(q.hip,-5,1),9,"d")
  end
  save(5)
  K.arm(far,q.l,false,guard and "#x01234" or "#hijk",false,k)
  save(6)
  local girth=(mallet or chain) and 10 or 8
  stroke(q.hip,q.chest,6.7*k,girth*k,mat,true)
  if guard then
   local a=add(q.chest,1,-4)
   local b=add(q.hip,0,-3)
   stroke(a,b,8*k,6*k,inspect and "#abcde" or iron,true)
   for j=1,3 do band(a,b,.4+.15*j,6,j%2==0 and "5" or "2") end
   line(add(a,4,1),add(b,2,1),"7")
   if crown then
    stroke(add(a,-4,-1),add(a,7,-3),4,4,"#1234567")
    line(add(a,-5,-3),add(a,9,-5),"E")
   end
  elseif worker then
   for i=0,3 do
    local a=add(q.chest,2-i,3+i*2)
    line(a,add(a,4,-2),"i") put(add(a,1,1),"l")
   end
   if tongs then stroke(add(q.chest,2,4),add(q.hip,2,10),6,7,"#zabcd",true) end
  end
  save(7)
  if crown or inspect then
   for j=-1,1,2 do
    local a=add(q.hip,j*4,-2)
    local b=add(q.hip,j*(6+step*.37)+q.lag,inspect and 7 or 14-j)
    stroke(a,b,4,3.4,"#HIJKL",true) line(add(a,j,2),add(b,j,1),"J")
    band(a,b,.93,3,"D")
   end
  end
  local left,right=add(q.hip,-7,-1),add(q.hip,6,0)
  stroke(left,right,2.8,2.6,leather)
  line(add(left,0,-1),add(right,0,-1),"d")
  ring(add(q.hip,3,0),2,"D")
  if guard then dot(add(q.hip,-5,3),3,"b") line(add(q.hip,-6,2),add(q.hip,-3,1),"f") end
  if bow or worker then
   stroke(add(q.chest,5,-2),add(q.hip,-5,-2),2.2,2.3,leather)
   line(add(q.chest,5,-3),add(q.hip,-6,-2),"e")
  end
  save(8)
  profile(q) save(9)
  local tip=implement(q)
  save(10)
  K.arm(q.shoulder,q.r,true,chain and "#abcde" or mat,dead and f>=13 and f<20,k)
  if bow then K.hand(q.l,true,leather,k) end
  save(11)
  if guard and not chain then K.plate(q.shoulder,crown and 7 or 6,true,crown and "F" or "D")
  elseif chain then
   stroke(add(q.shoulder,-3,-3),add(q.shoulder,2,1),7,6,"#abcde",true)
   for j=1,4 do line(add(q.shoulder,-8,j-3),add(q.shoulder,-4,j+1),"c") end
  elseif bow then
   stroke(add(q.shoulder,-3,-2),add(q.shoulder,2,0),4,4,mat,true)
  end
  save(12)
  K.hand(q.r,true,guard and iron or worker and "#ijklm" or leather,k)
  if dead or mallet or tongs or pike or crown then K.hand(q.l,false,guard and iron or "#ijklm",k) end
  if hunt and f<=14 then dot(add(q.r,2,1),1,"F") end
  save(13)
  equipment(q) save(14)
  if bow then tip=flight(q) or tip
  elseif dead then falling(f,p(38,-38),16)
  elseif mallet and f>=22 then D.sparks(f-22,54,-12,13,13)
  elseif crown and f>=22 and f<=28 then D.sparks(f-22,tip[1]-8,-1,6,6)
  elseif haul and f>=20 then D.sparks(f-20,-14,0,6,10)
  end
  save(15)
  D.put=old
  D.x=100 D.y=160
  local function world(v) return p(q.travel+(mirror and -v[1] or v[1]),q.base+v[2]) end
  return world(p(0,0)),world(q.r),world(tip),world(q.l),world(q.hip),world(q.shoulder)
 end
end
