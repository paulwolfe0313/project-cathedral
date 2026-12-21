-- The clerk's face exists between scraps of paper, the widow between folds,
-- the bellman in a coat, the patrol only within its own lamp. No living torso.
return function(D,id)
 local p,add,mid,axis,line,put,stroke,grid,band,dot=D.p,D.add,D.lerp,D.axis,D.line,D.put,D.stroke,D.grid,D.band,D.dot
 local e,arc,track,oval,ring=D.ease,D.arc,D.track,D.oval,D.ring
 local sin,cos,pi=math.sin,math.cos,math.pi
 local rgba=app.pixelColor.rgba
 local blue=rgba(91,151,169,92)
 local ash=rgba(160,203,211,142)
 local ink=rgba(11,9,30,216)
 local black=rgba(10,9,24,132)
 local milk=rgba(210,222,189,130)
 local layers={"Station","Displaced shade","Far sleeve","Remnant","Hollow","Near sleeve","Interrupted task","Pattern","Break","Pivots"}
 local function cuff(v,a)
  local m=axis(v,a)
  stroke(m(-4,0),m(3,0),5,3,"#12345",true)
  for j=-1,1 do
   line(m(j,-4),m(j,4),j==1 and "7" or j==0 and "R" or "O")
   line(m(4,j*2),m(7+(j==0 and 2 or 0),j*2+1),j==0 and "T" or "R")
  end
  dot(m(-4,0),4,"Q") dot(m(-4,0),3,"#") put(m(-5,-3),"S")
 end
 local function mask(v,f,s)
  local m=axis(v,s)
  if f>2 and f<31 then
   arc({m(-6,-1),m(-5,-6),m(1,-7),m(4,-6)},ash)
   arc({m(3,3),m(2,6),m(-2,5)},milk)
   arc({m(4,-2),m(5,1),m(3,1)},"R")
   line(m(-3,-2),m(1,-1),"Q")
   line(m(-1,-1),m(1,-1),"9")
   arc({m(-6,-3),m(-7,1),m(-5,4),m(-3,6)},ash)
   line(m(-7,-5),m(-4,-8),"Q")
   line(m(-5,-8),m(0,-9),milk)
   line(m(1,-7),m(5,-4),"S")
   line(m(-2,3),m(2,3),ink)
   put(m(4,-2),"8") put(m(3,4),"S")
   if f>=10 and f<=21 then
    line(m(-2,0),m(0,1),"P")
    arc({m(-5,0),m(-4,4),m(-2,7)},blue)
   end
  end
 end
 local function scraps(q,at)
  for j=1,8 do
   local t=(q.i*2+j*5)%30
   local a=add(at,6*sin(t*.37+j)+j,-t*.8)
   line(a,add(a,-1,1),j%2==0 and ash or blue)
  end
 end
 local function clerk(q,save)
  local f=q.i
  local stop=e(f,10,13)-e(f,22,27)
  local arm=e(f,15,19)-e(f,20,22)
  local x=-10
  D.shade(0,40)
  for j=-1,1,2 do
   local top=p(j*18,-23)
   stroke(top,p(j*22,-3),4,3,"#acde")
   band(top,p(j*22,-3),.38,4,"C")
   D.plank(p(j*22-5,-2),p(j*22+5,-2),2)
  end
  D.plank(p(-30,-23),p(34,-23),3)
  D.plank(p(-26,-18),p(27,-18),3)
  for j=1,3 do
   local k=p(-25+j*15,-18)
   arc({add(k,-5,-1),add(k,-5,1),add(k,5,1),add(k,5,-1)},"A")
   line(add(k,-2,0),add(k,2,0),"E")
  end
  for j=1,5 do
   local a=p(-34+j%3,-27-j*3)
   line(a,add(a,16,1),"i") line(add(a,0,1),add(a,16,2),"k")
   line(add(a,0,2),add(a,16,3),"a") put(add(a,2,2),"D")
  end
  grid(p(21,-35),{"..###..","..#5#..",".#313#.","#32401#","#31211#","#P1201#","#1x001#",".#####."})
  save(1)
  local face=p(0,-56+q.lag*2-stop*2)
  local left=p(-6+q.lag*3,-36-stop*3)
  local right=p(20+q.exhale*3+stop*3,-41-stop*7-arm*10)
  local tip=p(6+q.exhale*5+stop*6+arm*10,-31-stop*7-arm*11)
  for j=1,5 do
   local v=add(face,-10+j*3,-8+j%2)
   line(v,add(v,-7,5+j*2),j%2==0 and blue or black)
  end
  save(2)
  cuff(left,19) save(3)
  for j=-1,1,2 do
   for i=1,5 do line(p(3,-28-i),p(3+j*14,-26-i),i==1 and "j" or "m") end
   line(p(3,-28),p(3+j*14,-26),"b")
   for i=0,4 do put(p(3+j*(3+i*2),-30),"h") end
  end
  local page=p(3,-31)
  local endpt=add(page,-8+q.lag*4,-4-q.lag*3)
  line(page,endpt,"l") line(endpt,add(endpt,0,-3),"m")
  save(4)
  mask(face,f,7-stop*11) save(5)
  cuff(right,153)
  line(add(right,-1,4),add(right,3,1),"9") save(6)
  local tail=add(right,11+arm*3,-10+arm*6)
  stroke(add(right,3,-3),tail,2,1,"#PQRST")
  line(tip,tail,"n")
  for j=1,4 do line(add(tail,-j,j),add(tail,-j-3,j),"S") end
  put(tip,"#")
  save(7)
  scraps(q,add(face,-16,6))
  local length=18+151*e(f,13,20)
  for _,pair in ipairs({{19,97},{125,169}}) do
   for u=pair[1],math.min(pair[2],length) do
    if f<30 then
     local a=p(u,1+sin(u*.22))
     line(add(a,0,2),add(a,0,-2),ink)
     put(a,f<21 and "S" or "Q")
     if u%9==1 then line(a,add(a,4,-3),ash) end
    end
   end
  end
  save(8)
  if f>=21 and f<=28 then
   for _,pair in ipairs({{21,95},{126,168}}) do
    for u=pair[1],pair[2],5 do
     local height=(e(f,20,22)-e(f,24,28))*(24+17*math.abs(sin(u)))
     local a,b=p(u,1),p(u+sin(u*.21)*5,-height)
     stroke(a,b,3,1,"#NOPS")
     line(a,b,"Q") put(b,"T")
     line(add(b,-2,-2),add(b,-3,-6),blue)
    end
   end
  end
  save(9)
  return p(0,0),right,tip,left,page,face
 end
 local function widow(q,save)
  local f=q.i
  local lift=e(f,11,18)-e(f,25,30)
  local fall=e(f,20,23)-e(f,25,30)
  local walk=e(f,1,8)-e(f,29,32)
  local x=-14+20*walk+36*lift
  -- A lintel pin and two blocked courses remain after the hem tears free.
  for j=0,9 do
   for i=0,2 do
    local a=p(-56+17*i+(j%2)*4,-5-j*8)
    for k=-3,3 do line(add(a,-7,k),add(a,8,k),k==-3 and "3" or k==3 and "0" or "1") end
    line(add(a,-7,-3),add(a,-7,3),"2")
   end
  end
  D.plank(p(-59,-84),p(107,-84),4)
  for _,dx in ipairs({-59,-8,101}) do
   stroke(p(dx,-83),p(dx,-77),3,2,"#123445") put(p(dx,-80),"D")
  end
  save(1)
  D.shade(x,18)
  local pin=p(-8,-77)
  local face=p(x,-55+q.lag+3*fall)
  for j=1,7 do
   local v=p(x-j*2,-6-j%5)
   line(v,add(v,j,4),blue)
  end
  save(2)
  local left=add(face,-11,15)
  cuff(left,74) save(3)
  for j=-8,8 do
   local a=add(face,j,-7+math.abs(j)*.6)
   local b=add(face,1.2*j-3,19+j%7+sin(j*4)*6)
   line(a,b,math.abs(j)>5 and "2" or j%2==0 and ink or black)
   line(b,add(b,-3+q.lag*4,10+sin(j)*8),blue)
  end
  arc({add(face,-8,4),add(face,-7,-6),add(face,0,-9),add(face,7,-5),add(face,8,5)},"S")
  save(4)
  mask(face,f,15) save(5)
  local grip=add(face,13,12)
  cuff(grip,20) save(6)
  local tip=p(x+14+46*lift,-50-27*lift+3*q.lag)
  D.rope(pin,tip,6*(1-lift),"R")
  save(7)
  for j=1,118 do
   local t=j/118
   local a=mid(pin,tip,t)
   local dist=5+fall*69+2*sin(j*.7)+3*sin(j*.22)
   local b=add(a,(1-fall)*-4+q.lag*sin(j*.22)*3,dist)
   local col=({"P","O",black,black,ink,ink,"N","O","Q",blue,"P","O"})[j%12+1]
   local knee=add(mid(a,b,.6),q.lag*2,0)
   line(a,knee,col) line(knee,b,col)
   if j%8==0 then
    line(b,add(b,0,2),ash)
    put(mid(a,b,.96),"R")
    put(mid(a,b,.9),"Q")
   end
  end
  save(8)
  if fall>.4 then
   for j=1,10 do D.sparks(f-22,-9+j*11,-2,5,6) end
  end
  save(9)
  return p(x,0),grip,tip,left,pin,face
 end
 local function bellman(q,save)
  local f=q.i
  local raise=e(f,11,17)-e(f,24,29)
  local arm=e(f,19,21)-e(f,21,25)
  local a=p(-1,-50+q.lag-4*raise)
  local g=p(16+12*arm,-29-36*raise+23*arm+2*q.lag)
  local coat=p(0,-31-4*raise)
  D.shade(0,23)
  save(1)
  scraps(q,add(coat,-11,25)) save(2)
  stroke(a,add(coat,-12,5),4,3,"#NOPQ",true) save(3)
  for j=-1,1,2 do
   local y=add(a,j*6,4)
   local v=add(coat,j*4,0)
   local tail=add(v,j*6+q.lag*3,21+(j==1 and 2 or -4))
   stroke(y,v,5,4,"#NOPQR",true)
   stroke(v,tail,5,6,"#NOPQ",true)
   line(add(v,j*3,0),add(tail,j*4,-2),"P")
   line(add(tail,0,5),add(tail,j*4,-1),"R")
   line(add(y,-j*3,0),add(v,-j*2,0),"R")
   line(add(v,-j*2,0),add(tail,-j*3,2),"Q")
   for i=1,3 do put(add(v,0,-3*i),"E") end
   line(tail,add(tail,j*3,3),"R")
  end
  save(4)
  ring(a,6,"R") oval(a,5,4,ink)
  stroke(add(coat,-6,-1),add(coat,6,0),2,2,"#OQR")
  ring(coat,2,"E")
  line(add(a,-6,-4),add(a,4,-5),"6")
  save(5)
  local elbow=p(10,-30-17*raise+5*arm)
  stroke(add(a,6,5),elbow,5,3,"#NOPQR",true)
  stroke(elbow,g,3,4,"#NOPQR",true)
  cuff(g,-32-38*raise)
  save(6)
  local h=axis(g,-11+raise*151+arm*104+q.lag*3)
  line(h(0,0),h(0,6),"D")
  stroke(h(0,7),h(0,13),4,6,"#ABCDEF")
  line(h(-7,13),h(7,13),"E") line(h(-6,14),h(6,14),"A")
  arc({h(-2,9),h(0,11),h(-1,13)},"1")
  local tip=h(arm*4,17)
  line(h(0,14),tip,"e") dot(tip,2,"D") put(tip,"G")
  save(7)
  if f>=14 and f<=20 then ring(tip,3+f%3,ash) end
  save(8)
  if f>=20 and f<=29 then
   local x=16+19*(f-20)
   for j=-2,2 do
    for d=-24,23 do
     local v=p(x+cos(d*.056)*19+j*2,-27+d)
     put(v,j==0 and "T" or j%2==0 and blue or ash)
    end
   end
   for j=1,9 do
    local u=p(x-2*j,-5-j*5)
    line(u,add(u,6,0),ash)
   end
  end
  save(9)
  return p(0,0),g,tip,elbow,coat,a
 end
 local function echo(q,save)
  local f=q.i
  local walk=math.max(0,math.min(1,(f-4)/6))-e(f,26,30)
  local pass=e(f,13,20)-e(f,23,28)
  local x=-14+walk*38
  local light=p(x,-34+q.lag*2)
  local head=add(light,-12,-16)
  local tip=p(x+120*pass,0)
  save(1)
  if f>5 and f<=27 then
   local foot=p(x-18,-1)
   local a=mid(foot,tip,.62)
   local b=add(tip,5,-3)
   for sign=-1,1,2 do
    local boot=add(foot,4*sign,3*sign)
    local knee=add(mid(boot,a,.54),-5,4*sign+q.lag)
    for j=-2,2 do
     local color=math.abs(j)==2 and black or ink
     line(add(boot,0,j),add(knee,0,j),color)
     line(add(knee,0,j),add(a,0,j),color)
    end
    oval(boot,3,2,ink)
   end
   for j=-5,5 do
    line(add(a,1,j*.66),add(b,0,j),math.abs(j)==5 and black or ink)
   end
   line(add(b,-3,5),add(a,4,7),ink)
   line(add(a,-23,-3),add(tip,7,-12),ink)
   line(add(a,-24,-3),add(tip,5,-13),black)
   oval(add(tip,14,-3),9,4,ink)
   arc({add(tip,5,-4),add(tip,15,-8),add(tip,23,-7)},ash)
  end
  save(2)
  local pulse=math.max(0,math.min(1,(f-5)*.5,(28-f)*.5))
  for i=30,2,-1 do
   local shade=(1-i/31)*pulse
   oval(light,i,i,rgba(233,157,68,math.floor(155*shade)))
  end
  save(3)
  local hand=add(light,0,-11)
  if pulse>0 then
   local at=add(light,-15,7)
   stroke(at,add(head,0,7),6,7,"#123445",true)
   for j=-1,1,2 do
    local a=add(at,6*j,0)
    local b=add(at,j*6+q.lag*2,8)
    line(a,b,"3")
    line(b,add(b,-2,3),"2")
   end
   q.K.grid(head,{"..#####..",".#66554#.","#6544322#","#DCCCDDD#","##1xx#g##",".#14#bqc#",".#13ool#.","..#####.."},-9,1)
   q.K.arm(add(head,-3,7),hand,true,"#122345",false,.88)
  end
  save(4)
  if pulse>0 then
   arc({add(head,-6,0),add(head,-5,-3),add(head,-2,-5)},"R")
  end
  save(5)
  if pulse>0 then cuff(hand,45) end
  save(6)
  grid(add(light,-4,-6),{"....D....","...#B#...","..#CDC#..",".#BBBCB#.","#BFDDFCB#",".#MLFFM#.",".#LEGGF#.",".#LFGGF#.",".#DEFFE#.",".#BDEDA#.","#CDCCCCB#",".##DAD##."})
  if pulse>0 then line(hand,add(light,0,-6),"D") end
  save(7)
  if pass>0 then scraps(q,add(light,4,8)) end
  save(8)
  if f>=18 and f<=25 then
   for i=1,6 do line(add(tip,-6*i,1),add(tip,-6*i+3,1),"R") end
  end
  save(9)
  return p(x,0),hand,tip,light,add(light,-16,5),head
 end
 local draw=({clerk=clerk,widow=widow,bellman=bellman,echo=echo})[id]
 return layers,function(f,save) return draw(D.profile(f),save) end
end
