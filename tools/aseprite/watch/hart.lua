-- Exposed bridge-ribs on a cervid skeleton. Sink the forequarters first
-- at death. The first measure rises crown first out of the water.
return function(D,q,save)
 local K=dofile(app.params.root.."/tools/aseprite/watch/kit.lua")(D,q)
 local key=q.key
 local p,add,axis,mid,line,put,dot=D.p,D.add,D.axis,D.lerp,D.line,D.put,D.dot
 local stroke,band=D.stroke,D.band
 local bone,far,moss,skin="#PQklmn","#NOOPQR","#NOPQQR","#xNOPQR"
 local surge=q.tag=="rush"
 local dive=surge and key(0,.35,1,.77) or key(0,-.2,.66,.12)
 if q.score and q.attack then
  local bow={rush=.11,root=.48,tines=-.17,needles=-.34}
  dive=dive+bow[q.tag]*q.score.prep
 elseif q.score and q.tag=="stagger" then
  dive=dive+q.score.y*.09
 end
 local flip=q.tag=="transform" and math.sin(q.t*math.pi) or 0
 local down=q.down
 local rise=q.move and math.abs(q.stride)*6 or q.breath*1.6
 local hip=p(-31-3*q.stride,-57+rise+5*dive-2*q.lag)
 local chest=p(19+2*q.stride,-63-rise+15*dive+q.brace*7-6*q.alert)
 local withers=add(chest,-8,-8)
 local neck=add(chest,15-7*q.snap,-16+16*dive)
 local head=add(neck,17+5*dive,-2+q.lag*3+18*dive+q.look*8-9*flip)
 local function sink(a,weight)
  if q.tag=="emerge" then return add(a,0,down*108) end
  return add(a,0,math.min(1,down*weight)*(-a[2]-8))
 end
 hip=sink(hip,.99) chest=sink(chest,1.5) neck=sink(neck,1.3)
 head=sink(head,1.1) withers=sink(withers,1.32)
 if q.death>0 then head=add(head,12*q.death,0) end
 q.head=head q.heart=chest
 local ang=14+36*dive-16*flip+10*q.look-19*q.snap-28*down
 local function garland(a,len,n)
  local last=a
  for j=1,len do
   local u=add(a,math.sin(j*.4+n)*1.3+(q.lag*3-6*dive)*j/len,j)
   line(last,u,j%6>2 and "O" or "P")
   if j%4==0 then line(u,add(u,-3,3),n%2==0 and "Q" or "P") end
   last=u
  end
  put(add(last,0,2+(q.i+3*n)%9),"R")
 end
 local function branch(a,b,r1,r2,ramp)
  stroke(a,b,r1,r2,ramp,true)
  line(add(a,-1,-1),add(b,-1,-1),ramp==bone and "l" or "Q")
 end
 local function spray(a)
  for side=-1,1,2 do
   local last=add(a,side*7,-5)
   for i=1,5 do
    local pt=add(a,side*i*7,-5-i*i*1.6+q.breath*2)
    stroke(last,pt,4-i*.53,3-i*.4,"#OPQRST")
    stroke(pt,add(pt,side*9,-11),2.6,1,"#QRST")
    put(add(pt,0,-3-(q.i+i*3)%9),"T")
    last=pt
   end
  end
  K.grid(a,{".....T.....","....TRS....","..RSRTRSR..",".RQQTTTQQR.","..PQQTRQP..","...PSTS....","....TR.....",".....S....."},0,1)
 end
 if q.tag=="crown" then
  q.head=p(0,-76) q.heart=q.head
  spray(q.head) save(10) return
 end
 local function rack(fore)
  local fork=axis(head,ang-13+(fore and -5 or 12))
  local sign=fore and -1 or 1
  local ramp=fore and bone or far
  local last=fork(-5,-7)
  local stem=fore and {{-17,-20},{-36,-22},{-51,-29},{-75,-33},{-85,-50}} or {{2,-23},{18,-35},{23,-45},{29,-53},{26,-65}}
  for i,pt in ipairs(stem) do
   local b=fork(pt[1],pt[2])
   branch(last,b,6-i*.7,5-i*.8,ramp)
   if i<=4 then
    local tine=fork(pt[1]+sign*(i%2==1 and 3 or 9),pt[2]-10-i)
    local tip=add(tine,sign*6,-12+2*i)
    branch(b,tine,4-i*.4,2.2,ramp)
    branch(tine,tip,2.2,1,ramp)
    if i%2==1 then branch(tine,add(tine,-sign*6,-9),2.6,1,ramp) end
    if fore and i>1 then garland(b,9+i*2,i) end
   end
   last=b
  end
 end
 rack(false)
 for j=1,6 do
  local a=add(hip,-4,-2*j)
  stroke(a,add(a,-20-j-q.stride*6,14+q.lag*6),4,1,moss,true)
 end
 save(1)
 local function leg(near,front)
  local t=(q.cycle+(near and 0 or .5)+(front and 0 or .57))%1
  local x=(near and 1 or -1)*10
  local lift=0
  if q.move then
   x=22*(1-4*t)
   if t>=.5 then x=-22*math.cos((t-.5)*math.pi*2) lift=-16*math.sin(t*math.pi*2) end
  elseif q.attack then
   local choose=front and near or not front and not near
   local f=q.key(0,1,.1,0)
   lift=(choose and 17 or 3)*f
   if q.score then
    if q.tag=="tines" then lift=(front and 21 or 0)*f end
    if q.tag=="root" then lift=(front and near and 28 or 0)*f end
    if q.tag=="needles" then lift=(front and 0 or 6)*f end
   end
   x=x+f*(front and 12 or -9)+q.cut*(1-q.back)*(front and 10 or -5)
  end
  local top=add(front and chest or hip,near and -3 or 3,4)
  local hoof=p((front and 26 or -31)+x,-6-lift)
  if down>0 then hoof=mid(hoof,add(top,front and 23 or -26,5),down) end
  local elbow=add(mid(top,hoof,.4),front and -11 or 16,-3)
  local hock=add(mid(elbow,hoof,.56),front and 6 or -11,-4-lift*.22)
  local ramp=near and bone or far
  stroke(top,elbow,11,5,near and skin or far,true)
  stroke(add(top,-2,0),elbow,4.7,3.3,ramp)
  stroke(elbow,hock,5,3.3,ramp)
  stroke(add(elbow,-5,0),add(hock,-3,0),2.4,1.6,skin)
  stroke(hock,hoof,3.8,2.5,ramp)
  dot(hock,4,"N") dot(hock,2,near and "l" or "Q")
  stroke(hoof,add(hoof,3,4),4.3,5.1,near and "#NNOPQk" or "#xNOP")
  line(add(hoof,2,0),add(hoof,4,6),"#")
  if near then garland(elbow,11,front and 1 or 2) end
 end
 leg(false,true) leg(false,false) save(2)
 leg(true,true) leg(true,false) save(3)
 stroke(hip,withers,13,20,skin,true)
 stroke(withers,chest,20,18,skin,true)
 stroke(chest,neck,13,10,skin,true)
 stroke(neck,head,11,9,skin,true)
 for j=0,15 do
  local a=add(mid(hip,withers,j/15),0,-10-q.breath-4*math.sin(j/5))
  stroke(a,add(a,-5,-4-j%4),3.7,1.3,bone,true)
  line(a,add(a,1,3),"O")
 end
 for j=0,7 do
  local a=add(mid(hip,chest,.28+j*.09),0,-10)
  local b=add(a,-7,8+q.breath)
  local e=add(a,-4+2*q.lag,16+j*1.45+q.breath*2)
  stroke(a,b,3.6,3.5,bone)
  stroke(b,e,3.3,1.7,bone)
  line(add(b,2,1),add(e,1,0),"P")
  put(b,"n")
  if j%3==1 then garland(e,16,j) end
 end
 for j=1,5 do
  local a=add(mid(chest,head,j/6),-1,-8)
  stroke(a,add(a,-11,17),4,2,skin,true)
  garland(a,14+j*2,j)
 end
 K.chain(add(chest,-12,1),add(head,-6,4),23,30,"D")
 save(5)
 local face=axis(head,ang)
 K.grid(head,{
 "....#QQR##.....##SR#.............",
 "...#QSTTSRQ###QRRTSR#............",
 "..#QRSSTTSRRRSSTTSSR#............",
 ".#PQRSSSTTSSSTTTSSSRQ#...........",
 ".#OPQRRSSRRQRSSTSSRQP#...........",
 "..#OPQRR#NN#OQSSTSRQ#............",
 "...#OPRN###NOQRSTTSR#............",
 "...#OPQ#xRQ#NOQRSSTSR##..........",
 "...#OQS#RTS##NQRRSSTTSR####......",
 "....#QSQ#R#NOQQPRSSSTTSSSSRQ##...",
 "....#OPSSRQOPPOOPQRRRRRSSTTSRR#..",
 ".....#OPQQPPN#NPPPOOPPPQSTTSQP#..",
 "......#OPQN##x#NOPOOOPPQRQRN#N#..",
 ".......#PP#xxx###PN##POQSTSSRP#..",
 "........#P###O#R#S#Q#S#PRSRRQ#...",
 ".........###.###.##.##.##R#.#...."},ang,1.15)
 stroke(face(-9,5),face(13,12+q.breath*2),4,2.6,bone)
 for i=1,5 do put(face(i*3-4,8+q.breath),"m") end
 rack(true)
 q.a=face(-7,-1) q.b=face(19,6)
 if surge then
  q.a=face(1,-11) q.b=face(29,-53)
  if q.score then
   local branch=axis(head,ang-1)
   q.a=branch(2,-9) q.b=branch(29,-53)
  end
 end
 save(6)
 if flip>0 or q.tag=="transform" then spray(head) end
 for i=0,7 do
  local v=add(chest,math.sin(i*4)*46,14+(q.i*4+i*17)%46)
  line(v,add(v,0,-2),"Q") put(v,"S")
 end
 if down>.4 then
  for i=1,30 do
   local a=p(-68+i*4,-2-3*math.sin(i+q.lag))
   line(a,add(a,4,1),"R")
  end
 end
 save(10)
end
