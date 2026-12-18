-- Pell wears the remains of a reliquary. The shear handles and blades
-- pivot around one rivet. Socket B is the moving edge of the lower jaw.
return function(D,q,save)
 local K=dofile(app.params.root.."/tools/aseprite/watch/kit.lua")(D,q)
 local at,key=q.at,q.key
 local p,add,axis,mid,line,put,dot=D.p,D.add,D.axis,D.lerp,D.line,D.put,D.dot
 local stroke,band=D.stroke,D.band
 local red,metal,wax="#HIJKKL","#01234567","#BdklmnG"
 local split=q.tag=="transform" and q.t or 0
 local function candle(a,i,h)
  local b=add(a,0,-h)
  stroke(a,b,3,2.4,wax,true)
  line(add(b,1,2),add(b,1,5+i%3),"m")
  line(b,add(b,1,-3),"a")
  K.fire(add(b,1,-3),i)
 end
 local function thorn(o)
  for i=-2,2 do
   local endp=add(o,i*12,-22+math.abs(i)*3+math.sin(i+q.lag)*2)
   stroke(add(o,i*3,-3),endp,3.4,1.5,"#BCEF")
   line(add(o,i*3,-3),endp,"M")
   candle(endp,i,4+i%3)
   for j=1,3 do put(add(endp,j*2-4,-9-(q.i*3+j*5)%14),j==2 and "F" or "L") end
  end
 end
 if q.tag=="crown" then
  q.head=p(0,-76) q.heart=q.head
  thorn(q.head) save(10) return
 end
 K.cape(at(-5,-12),15,56,-20+q.stride*6,"#HIIJK")
 K.cape(at(-3,-8),11,44,-32+q.lag*3,"#aabbc")
 K.chain(at(-7,-14),at(-27+q.lag*4,5),15,23,"C")
 save(1)
 K.leg(false,true,1.85) save(2)
 K.leg(true,true,1.85) save(3)
 local waxcast=q.tag=="wax"
 local chop=q.tag=="cut"
 local bx=key(27,9,41,38)
 local by=key(24,32,32,34)
 local angle=key(-24,3,0,5)
 if chop then
  angle=key(-24,-118,23,30)
  bx=key(27,-4,36,33)
  by=key(24,-13,13,17)
 elseif waxcast then
  angle=key(-24,-65,-34,0)
  by=key(24,-9,9,19)
 end
 if q.score and q.tag=="shears" then
  -- The threat passes below the knee. Jaws converge before withdrawal.
  angle=({-24,-17,-13,-10,-8,-7,-4,1,6,7,7,6,4,0,-13,-24})[q.i]
  by=by+q.score.prep*4+q.score.swing*5
 end
 local hinge=add(q.arm,bx,by)
 if q.score and q.death>0 then
  hinge=mid(hinge,p(37,-8),q.death)
  angle=angle*(1-q.death)
 end
 hinge[2]=math.min(-9,hinge[2])
 local gape=key(9,24,3,1)
 if q.score and q.tag=="shears" then
  gape=({9,10,12,16,19,21,17,8,3,1,1,1,2,4,7,9})[q.i]
 elseif q.score and q.death>0 then
  gape=9-8*q.death
 end
 local a,b=axis(hinge,angle-gape),axis(hinge,angle+gape)
 local g,h=a(-21,0),b(-19,0)
 if waxcast then h=add(q.far,key(9,1,24,16),key(18,-26,-14,2)) end
 K.arm(q.far,h,false,"#011234")
 K.plate(q.far,12,false,"D")
 save(4)
 stroke(at(0,-13),at(0,1),17,13,metal,true)
 K.cape(at(0,-4),13,32,-2+q.lag*4,red)
 for i=-2,2 do
  local btm=at(i*3+q.lag,14-math.abs(i)*2)
  line(at(i*3,-3),btm,i==0 and "E" or "C")
  dot(btm,2,"A") put(btm,"E")
 end
 for j=0,4 do
  local a1=at(-8,-11+2*j)
  local b1=at(2,-8+2*j)
  local c1=at(9,-10+2*j)
  stroke(a1,b1,3.6,3.1,metal)
  stroke(b1,c1,3.5,3,"#012344")
  line(a1,b1,j==4 and "E" or "5")
  line(b1,c1,"1")
  put(add(a1,2,0),"E")
 end
 stroke(at(-8,-1),at(8,-1),3.8,3,"#ABCDC")
 K.grid(at(3,-1),{".#DEDD#.","#EBAABE#","#DAEEDA#","#ECABBE#",".#CDDC#."},q.lean,1)
 stroke(at(-8,-15),at(8,-15),8.4,7.3,wax,true)
 for j=0,10 do
  local u=at(-8+j*1.6,-15)
  local endp=add(u,0,6+math.sin(j*8)*4+j%3*3)
  stroke(u,endp,2.9,1.5,wax)
  put(add(endp,0,-1),"n")
 end
 K.chain(at(-7,-15),at(8,-15),12,21,"E")
 K.chain(at(-8,-14),at(7,-13),16,20,"D")
 save(5)
 local head=add(q.head,1,-6-q.alert*4)
 q.head=head
 local tilt=q.lean*.46-13*split
 K.grid(head,{
 ".....#A#...#C#...#A#.....",
 "....#CDC#.#EFD#.#CDC#....",
 "...#DEECDCEFCDEDDCEED#...",
 "...#EBCCDEEFEFEEDCCBE#...",
 "...#BCDEDCCDCDCCDEDCB#...",
 "...#CDlmllmnnnmlmlmCC#...",
 "..#CDklmnlmmmllkkllkDC#..",
 "..#DklmnnmllkkkkjklmlD#..",
 ".#CkkmlmmlkjjiiiijkmlkC#.",
 ".#DlmlkkijhiihhhhijlmkD#.",
 ".#BkklihhhhzzzzzzzhiklB#.",
 ".#ClmkhzHIJKLLLKKIHhkmD#.",
 ".#DkljzzxxxJMFMJxxxhklC#.",
 ".#CkljzHxxHIJLKJHxxhjll#.",
 "..#jkizzzzzajkjazzzhikD#.",
 "..#iikjzziijjmkiizihjjC#.",
 "...#CjkjhzzzhihzzhjkiC#..",
 "...#BhkijIIHHHHIhjjhkB#..",
 "....#CjjikjijijiiijjD#...",
 "....#CDjkjBkmkDikiDC#....",
 ".....#CDklCkjkDjjCD#.....",
 "......#BiBCikidCB##......",
 ".......#A##iih##.........",
 "...........##............"},tilt,1.05)
 local skull=axis(head,tilt)
 if q.down<.7 then
  for i=-1,1 do candle(skull(i*7,-10),i,7-math.abs(i)*3+q.breath) end
 end
 save(6)
 for j,v in ipairs{a,b} do
  local steel=j==1 and "#1234578" or "#122346"
  stroke(v(-26,0),v(15,0),3.6,4,steel)
  stroke(v(12,0),v(66,0),5.4,1.1,steel)
  for i=1,3 do
   line(v(14,3-i),v(61,0),i==1 and "7" or "2")
   band(v(6,0),v(19,0),i*.27,4,i==3 and "E" or "B")
  end
  local last=v(-11,0)
  for i=1,20 do
   local t=i*math.pi/10
   local nextp=v(-22+11*math.cos(t),6*math.sin(t))
   stroke(last,nextp,2.4,2.3,"#BCDDF") last=nextp
  end
 end
 dot(hinge,6,"#") dot(hinge,5,"D") dot(hinge,4,"B") dot(hinge,2,"F") put(hinge,"n")
 q.a=a(4,0) q.b=a(65,0)
 q.b[2]=math.min(-3,q.b[2])
 K.hand(h,false,metal,1.56)
 if waxcast then
  q.b=add(h,3,-4) K.fire(q.b,4)
 end
 save(7)
 K.arm(q.arm,g,true,metal)
 K.plate(q.arm,14,true,"F")
 for j=-2,2 do
  local u=add(q.arm,5*j,-10+math.abs(j)*2)
  stroke(u,add(u,0,3+(j+1)%3*3),3.6,1.3,wax)
  if j%2==0 and q.down<.68 then candle(u,j,5+math.abs(j)*2) end
 end
 K.chain(add(q.arm,-11,1),add(q.arm,5,4),8,12,"D")
 save(8)
 if split>0 then thorn(head) end
 for i=1,5 do
  local v=add(q.arm,math.sin(i*4)*13,4+(q.i*3+i*11)%47)
  line(v,add(v,0,-2),"E") put(v,"G")
 end
 save(10)
end
