local path=app.params.root.."/tools/aseprite/watch/"
return function(D,q,save)
 local K=dofile(path.."kit.lua")(D,q)
 local p,add,mid,axis,put,grid,line,dot=D.p,D.add,D.lerp,D.axis,D.put,D.grid,D.line,D.dot
 local stroke,band=D.stroke,D.band
 local id,m,z,at,key=q.id,q.tag,q.k,q.at,q.key
 local guard=id=="guardian"
 local bow=id=="archer"
 local cloth=bow and "#NOPPQ" or guard and "#012233" or "#HHIJ"
 local far=bow and "#aabbcd" or "#x01234"
 local mat=bow and "#abcde" or "#0123457"
 local g=add(q.arm,10*z,11*z)
 local h=add(q.far,9*z,8*z)
 local theta,edge
 local tension=0
 if bow then
  -- The string is held by the near hand until the eighth frame.
  local focus=(m=="arrow" or m=="fire") and 1 or 0
  local pull=focus*math.min(1,(q.i-1)/6)*(1-q.back)
  tension=q.i<8 and pull or 0
  h=add(q.far,11+9*pull,9-10*pull)
  g=add(q.arm,8+7*pull-12*tension,12-12*pull)
  if m=="bash" then
   g=add(q.arm,key(7,-6,19,15),key(12,9,4,9))
   h=add(q.far,key(11,9,14,11),key(9,3,1,6))
  end
 elseif guard then
  theta=key(-45,-136,18,36)
  if m=="sweep" then theta=key(-45,144,3,28) end
  if m=="crush" then theta=key(-45,-111,28,46) end
  g=add(q.arm,key(9,-3,16,12)*z,key(12,-7,7,13)*z)
  h=axis(g,theta)(14,0)
  edge=axis(g,theta)(key(45,42,51,45),0)
  edge[2]=math.min(-11,edge[2])
  h=mid(g,edge,.34)
 else
  theta=m=="return" and key(-31,42,-17,-67) or key(-31,-145,5,44)
  g=add(q.arm,key(8,-4,17,9),key(10,-9,5,14))
  if m=="return" then g=add(q.arm,key(8,2,17,12),key(10,16,6,-3)) end
  edge=axis(g,theta)(key(32,29,32,19),0)
 end
 if q.score then
  local pose=q.score
  -- The long hold braces both hands overhead. A sweep draws back at
  -- knee level. Drop the stone head before attempting to pull it free.
  if guard and q.attack then
   local arcs={
    slam={-45,-56,-83,-113,-137,-139,-106,-49,10,21,31,32,31,21,-10,-45},
    sweep={-45,-19,4,29,61,86,67,36,15,8,5,9,13,2,-17,-45},
    crush={-45,-62,-74,-84,-98,-104,-92,-31,18,26,32,34,32,24,-4,-45}
   }
   theta=arcs[m][q.i]
   if m=="sweep" then
    g=add(g,-5*pose.prep,25*pose.prep+7*pose.swing)
   elseif m=="crush" then
    g=add(g,13*pose.prep,-2*pose.prep)
   end
   edge=axis(g,theta)(key(45,m=="sweep" and 18 or 42,51,46),0)
   edge[2]=math.min(-11,edge[2])
   h=mid(g,edge,.36)
  elseif bow and q.attack then
   local draw=({0,1,2,5,7,8,8,7,5,3,2,1,0,0,0,0})[q.i]
   if m=="fire" then
    g=add(g,-pose.prep*3,-draw)
    h=add(h,-pose.prep*2,-draw)
   elseif m=="arrow" then
    g=add(g,-pose.prep*4,0)
    h=add(h,2*pose.prep,0)
   else
    g=add(g,-pose.prep*3,-draw)
    h=add(h,-pose.prep*7,draw)
   end
  elseif not bow and not guard and m=="delay" then
   theta=({-31,-20,-9,4,19,18,-9,-35,-6,11,24,39,44,22,-11,-31})[q.i]
   g=add(g,-pose.prep*5,pose.prep*16)
   edge=axis(g,theta)(key(32,25,32,18),0)
  end
  -- Release the held weapon as the hand hits stone.
  if q.death>0 then
   g=mid(g,p(13*z,guard and -10 or -4),q.death)
   h=mid(h,p(19*z,-5),q.death)
   if not bow then
    theta=theta*(1-q.death)
    edge=axis(g,theta)(guard and 45 or 32,0)
    if guard then h=mid(g,edge,.34) end
   end
  end
 end
 if edge then edge[2]=math.min(-3,edge[2]) end
 K.cape(at(-4,-14),6*z,26*z,-9-q.stride*2,cloth)
 if bow then
  local top=at(-10,-23)
  stroke(at(-8,1),top,4.1,4.6,"#abccd")
  band(at(-8,1),top,.87,4,"D")
  for i=-1,1 do
   local a=add(top,i*3,-6-i)
   line(add(top,i,3),a,"j")
   line(add(a,-1,-2),add(a,0,1),"m")
  end
 end
 save(1)
 K.leg(false,not bow) save(2)
 K.leg(true,not bow) save(3)
 K.arm(q.far,h,false,far)
 if guard then K.plate(q.far,10,false,"C") end
 save(4)
 stroke(at(0,-15),q.hip,8.4*z,7.6*z,mat,true)
 if bow then
  K.cape(at(-1,-4),6,10,-1,"#NNOQP")
  for j=-13,-4,3 do
   line(at(-6,j),at(6,j+1),"a")
   line(at(-6,j-1),at(4,j),"d")
  end
  stroke(at(-7,-17),at(4,-2),2,1.85,"#bde")
  put(at(0,-7),"G")
 else
  for j=-13,1,4 do
   local center=at(-q.yaw*3,j+2)
   line(at(-7,j),center,"6") line(center,at(6,j),"3")
   line(at(-7,j+1),add(center,0,1),"1") line(add(center,0,1),at(6,j+1),"#")
   put(center,guard and "D" or "7")
  end
  stroke(at(-2,1),at(0,9),5*z,2*z,cloth)
  if guard then
   K.chain(at(-7,-15),at(8,-14),11+q.lag,14,"E")
   K.chain(at(-6,-2),at(-10,6),6,9,"D")
   K.grid(at(0,-8),{"...E...","..EFE..",".EDCDE.","...D...","...D...","...C..."},q.lean,1.5)
  end
 end
 stroke(at(-5,-1),at(5,-1),2.3*z,2.4*z,"#abcde")
 put(at(1,-1),"F")
 stroke(at(-6,-16),at(6,-16),4*z,3*z,cloth,true)
 save(5)
 local head=add(q.head,0,guard and -3 or -1)
 q.head=head
 local tilt=q.lean*.67+q.look*9+q.down*22
 if bow then
  K.grid(head,{".....#####.....","...#RSRQPP##...","..#RQPQOQRSQ#..",".#RQPPQPOOPQR#.","#QPOPPO##xxOPQ#","#POQPO#opqr###.","#QOPPO#pqvoMt#.","#POONO#povqr#..","#NOOPO#vvqsp#..",".#NPOON#vpo#...","..#ONPQOP##....","..#NOPQRRQ#....",".#NOOOPQPO#...."},tilt,1)
  local light=at(6,-15)
  line(light,add(light,0,-3),"m") K.fire(add(light,0,-3),1)
 elseif guard then
  K.grid(head,{"....C...C....","...#E#.#E#...","..#3765642#..",".#487664352#.","#57434343212#","#33242232210#","#DCEFFEEEDBC#","#31100000002#","#210HMLGMLH1#","#21C344453C1#","#10314242301#",".#0C233342#..",".#00232210#..","..#001210#...","....####....."},tilt,1.39)
 else
  K.grid(head,{"......#......",".....#3#.....","....#562#....","...#57412#...","..#574#342#..",".#67323213#..",".#343121124#.","#1323100113#.","#2BDDEDEEEED#","#1030101x013#","#1HHLMMMGGGM#","#02x11120132#",".#0x2125143#.","..#101132#2#.","...#001222#..","....##010#..."},tilt,.94)
 end
 save(6)
 if bow then
  local b=axis(h,key(-18,-5,0,4)+q.down*68)
  local string=mid(b(-3,0),g,tension)
  for _,sign in ipairs{-1,1} do
   local tip=b(-3,18*sign)
   line(string,tip,"k")
   stroke(h,b(3,8*sign),1.7,1.4,"#cef")
   line(b(3,8*sign),b(-4,15*sign),"d")
   line(b(2,8*sign),b(-5,15*sign),"e")
   line(b(-5,15*sign),tip,"D")
   put(tip,"G")
  end
  q.a=h q.b=b(3,0)
  if m=="arrow" or m=="fire" then
   q.b=b(7,0)
   if q.i<8 then
    line(string,q.b,"l") line(add(string,1,-1),add(string,4,0),"n")
    dot(q.b,1,"F") put(q.b,"9")
    if m=="fire" then K.fire(q.b,2) end
   end
  elseif m=="bash" then
   q.a=g q.b=add(g,12,-2)
   stroke(g,q.b,2.1,1,"#2468")
  end
  K.hand(h,false,far,1)
 elseif guard then
  local hilt=axis(g,theta)
  stroke(hilt(-10,0),edge,2.8,2.7,"#13467")
  if q.score then
   for j=1,6 do
    local a=mid(g,edge,j/7)
    line(add(a,0,-1),add(a,0,1),"D")
   end
  else
   for i=-9,33,6 do line(hilt(i,-2),hilt(i,2),"D") end
  end
  K.hand(h,false,far,z)
  K.grid(edge,{".......##.......","....#..66..#....","...#E#4552#D#...","..#6643332253#..",".#E5865334564C#.","#65331233312331#","..#34254C3523#..","..#D353EFE43D#..","..#12233C3212#..","#33211323201123#",".#C4322333212C#.","..#3423321112#..","...#D#1331#B#...","....#..22..#....",".......##......."},theta,1.48)
  q.a=add(edge,-3,-3) q.b=add(edge,3,3)
 else
  local v=axis(g,theta)
  stroke(v(-4,0),edge,2.75,1.7,"#213568")
  line(v(5,-1),edge,"7") line(v(3,-4),v(3,5),"D")
  put(v(11,-1),"2")
  q.a=v(4,0) q.b=edge
 end
 save(7)
 K.arm(q.arm,g,true,mat)
 if not bow then
  K.plate(q.arm,guard and 11 or 5,true,guard and "E" or "C")
  if guard then
   for i=-1,1 do
    local a=add(q.arm,i*6,-7)
    stroke(a,add(a,0,-7+math.abs(i)*4),3,1,"#2467")
   end
  end
 else band(q.arm,g,.4,2.5,"C") end
 save(8)
end
