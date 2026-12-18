-- The trot pairs opposite limbs. Gallop offsets the footfalls under the
-- shoulders. Hocks fold backwards, carpi fold forwards, paws roll through.
return function(D,q,save)
 local path=app.params.root.."/tools/aseprite/watch/"
 local K=dofile(path.."kit.lua")(D,q)
 local p,add,mid,axis,line,put=D.p,D.add,D.lerp,D.axis,D.line,D.put
 local stroke,band=D.stroke,D.band
 local gallop=q.tag=="run"
 local sniff=q.look*8+(q.tag=="idle" and 1+q.lag or 0)
 local dive=q.key(0,1,-.6,.25)
 local rise=q.move and ((gallop and 3 or 1.4)*math.abs(q.stride)) or q.breath*.7
 local flank=p(-14+q.stride*1.5,-18-rise+2*dive)
 local chest=p(11-q.stride*2-3*dive-6*q.snap,-21+rise+dive*7+q.brace*3)
 local gather=q.score and q.attack and q.score.prep or 0
 if q.score and q.attack then
  if q.tag=="pounce" then
   flank=add(flank,-5*gather,-6*gather)
   chest=add(chest,-4*gather,2*gather)
  elseif q.tag=="snap" then
   chest=add(chest,3*gather,-12*gather)
  else
   chest=add(chest,-3*gather,-3*gather)
  end
 elseif q.score and q.tag=="stagger" then
  chest=add(chest,q.score.x,q.score.y*1.4)
 end
 flank=mid(flank,p(-12,-6),q.down)
 chest=mid(chest,p(10,-5),q.down)
 local neck=add(chest,7,2*dive+sniff*.55-4*q.alert-1)
 local skull=add(neck,9+q.key(0,-4,5,1),sniff*.64+q.lag*1.5-2*q.alert+q.snap*4)
 local gape=1+q.key(0,2,q.tag=="snap" and 9 or 6,1)
 if q.down>0 then skull=mid(skull,p(28,-5),q.down) end
 q.heart=chest q.head=skull
 local a=add(flank,-4,-1)
 for i=1,8 do
  local b=add(flank,-4-i*3.4,i*1.3+math.sin(i*.5+q.lag)*3-i*(q.alert+q.down))
  stroke(a,b,3.8-i*.29,3.5-i*.28,"#xhiij",true)
  a=b
 end
 save(1)
 local function leg(near,fore)
  local t=(q.cycle+(near and 0 or .5)+(fore and 0 or (gallop and .31 or .51)))%1
  local dx=(near and 1 or -1)*4
  local lift=0
  if q.move then
   local reach=gallop and 15 or 10
   if t<.5 then dx=reach*(1-4*t)
   else dx=-reach*math.cos((t-.5)*math.pi*2) lift=-(gallop and 10 or 6)*math.sin(2*t*math.pi) end
  end
  if q.score and q.tag=="pounce" then
   local i=q.i
   local extend=({0,0,0,0,-1,-2,-1,2,7,9,7,3,1,0,0,0})[i]
   dx=dx+(fore and extend or -extend)-3*gather
   lift=fore and (i==8 and 4 or i==9 and 3 or 0) or (i==9 and 7 or i==10 and 4 or 0)
  end
  if q.tag=="fall" then lift=fore and 3 or 8 end
  local top=fore and chest or flank
  local paw=mid(p((fore and 14 or -17)+dx,-3-lift),add(top,fore and 12 or -14,3),q.down)
  local joint=add(mid(top,paw,.49),fore and -4 or 6,-1)
  local hock=add(mid(joint,paw,.55),fore and 1 or -6,-2)
  local fur=near and "#xhiijk" or "#xx012"
  stroke(top,joint,fore and 5 or 6,3.3,fur,true)
  stroke(joint,hock,3.2,2.8,fur)
  stroke(hock,paw,2.6,2,fur)
  stroke(paw,add(paw,4,1),2.6,1.9,fur)
  band(hock,paw,.4,2,near and "C" or "1")
  put(add(paw,4,1),near and "l" or "4")
 end
 leg(false,true) leg(false,false) save(2)
 leg(true,true) leg(true,false) save(3)
 stroke(flank,chest,6.9,8.9,"#xhiijk",true)
 stroke(add(chest,-4,-1),neck,9,7,"#xhijj",true)
 for j=0,5 do
  local rib=add(chest,-14+j*2,-4)
  line(rib,add(rib,-3,5+j*.44),"h")
  line(add(rib,1,0),add(rib,-2,4+j*.4),"j")
 end
 for j=0,5 do
  local root=add(neck,-3-j*2,-4)
  stroke(root,add(root,-8+q.lag,-5+j%3),3,1,"#xhiij")
 end
 stroke(add(chest,-7,-8),add(chest,-13,5),2.4,2.1,"#abcd")
 band(add(chest,-7,-8),add(chest,-13,5),.48,2,"E")
 K.plate(add(flank,1,-1),4,true,"C")
 save(5)
 local ang=8+sniff*2-5*q.alert-18*q.snap+q.down*9
 local face=axis(skull,ang)
 K.grid(skull,{"#........#.........","##......##.........","#h##..#hj#.........",".#ji##ijh#.........",".#hkjijji##........",".#jkihhijkj#.......","..#ijjk#0JM##......","..#hjjjhlhhhh#####.","..#ihijjiijjjiixxx#","..#ihiijkkkkkljxx#.","...#hx#n#xn#n####..","...#hh############."},ang,1)
 q.a=face(1,3) q.b=face(9,4)
 local jaw=face(9,3+gape)
 stroke(face(-4,3),jaw,3.4,2.1,"#hiij")
 line(face(-2,1),add(jaw,0,-2),"I")
 put(add(jaw,-1,-3),"n") put(add(jaw,-4,-4),"l")
 save(6)
 K.plate(chest,6,true,"D")
 stroke(add(neck,-2,-7),add(neck,-4,7),2.3,2.3,"#abcd")
 K.chain(add(neck,-4,6),add(chest,-9,9),3+q.breath,9,"C")
 line(add(neck,-4,6),add(neck,-8+q.lag*4,12),"c")
 save(9)
end
