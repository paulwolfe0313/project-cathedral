local path=app.params.root.."/tools/aseprite/watch/"
return function(D,q,save)
 local K=dofile(path.."kit.lua")(D,q)
 local p,add,mid,axis,put,line,dot=D.p,D.add,D.lerp,D.axis,D.put,D.line,D.dot
 local stroke,band=D.stroke,D.band
 local z,at,key,m=q.k,q.at,q.key,q.tag
 local pole=q.id=="halberdier"
 local drowned=q.id=="penitent"
 local ghost=q.id=="wraith"
 local caster=not pole and not drowned
 local mantle=ghost and "#NOPQR" or (drowned and "#hijjk" or (pole and "#HIJK" or "#x1234"))
 local ramp=pole and "#0123467" or (drowned and "#iPQRS" or (ghost and "#NOPRS" or "#112345"))
 local amplitude=key(0,1,.27,0)
 local g=add(q.arm,9*z,13*z)
 local h=add(q.far,9*z,10*z)
 local angle,blade
 if pole then
  angle=key(-14,-4,0,3)
  g=add(q.arm,key(6,-11,14,16),key(12,10,7,9))
  if m=="low" then
   angle=key(-14,22,11,19)
   g=add(q.arm,key(6,-8,14,9),key(12,17,13,11))
  elseif m=="cleave" then
   angle=key(-14,-106,12,20)
   g=add(q.arm,key(6,-3,16,16),key(12,-7,7,8))
  end
  local dist=key(67,54,70,62)
  blade=axis(g,angle)(dist,0)
  blade[2]=math.min(-9,blade[2])
  h=mid(g,blade,.29)
 elseif drowned then
  g=add(q.arm,key(11,-4,16,9),key(13,4,7,15))
  h=add(q.far,key(12,6,19,8),key(10,6,8,13))
  if m=="grab" then g=add(q.arm,key(11,3,18,11),key(13,2,3,14)) end
  angle=key(24,-84,7,55)
  if m=="lunge" then angle=key(24,11,0,-18) end
  if q.down>.4 then angle=-5 end
  blade=axis(g,angle)(key(20,21,25,19),0)
  blade[2]=math.min(-4,blade[2])
 else
  local raised=m=="curse" or m=="bless"
  local opening=key(0,.4,1,.54)
  g=add(q.arm,9+opening*11,9+2*q.breath-key(0,16,raised and 23 or 9,13))
  h=add(q.far,8+5*q.breath+amplitude*5,8+3*q.lag-key(0,8,raised and 18 or 4,5))
  if ghost then h=add(q.far,11+8*q.lag,12+q.stride*4-opening*6) end
 end
 if q.score then
  local prep=q.score.prep
  if pole and q.death>0 then
   angle=angle*(1-q.death)
   g=mid(g,p(15,-6),q.death)
   blade=axis(g,angle)(66,0)
   h=mid(g,blade,.29)
  elseif drowned and m=="grab" then
   -- Turn the hook away to open the hand.
   local palm=({0,4,9,14,16,16,15,14,11,9,7,4,2,1,0,0})[q.i]
   angle=({24,31,66,119,151,161,157,138,123,105,82,72,68,56,41,24})[q.i]
   g=add(g,-prep*5,prep*8)
   h=add(h,palm,-prep*6)
   blade=axis(g,angle)(18,0)
   blade[2]=math.min(-4,blade[2])
  elseif caster and q.attack then
   -- Two raised palms for aid, thrust down to fix a curse, gather both
   -- hands into the veil to shift. The Wraith reaches ahead of its body.
   local hands={
    star={5,5,0,3},curse={-4,14,2,7},bless={4,-10,-13,-16},shift={-12,8,-6,2},
    chime={1,-10,-12,9},dash={8,9,-20,2},veil={-11,-2,-7,-12}
   }
   local r=hands[m]
   g=add(g,r[1]*prep,r[2]*prep)
   h=add(h,r[3]*prep,r[4]*prep)
  end
 end
 if q.down>.6 then
  g[2]=math.min(-4,g[2])
  h[2]=math.min(-5,h[2])
 end
 if pole then
  K.cape(at(-4,-14),6,38,-14+q.stride*3,"#HIJK")
 elseif drowned then
  K.cape(at(-5,-11),6,24,-11,"#hijj")
 else
  K.cape(at(-4,-16),10,ghost and 31 or 37,-9+q.lag*3,mantle)
  K.chain(at(-6,-13),add(at(-13,6),q.lag*4,0),9,14,"D")
  K.chain(at(-2,-13),add(at(-18,2),q.lag*5,0),7,12,ghost and "R" or "D")
 end
 save(1)
 if not ghost then
  K.leg(false,pole) save(2)
  K.leg(true,pole) save(3)
 end
 K.arm(q.far,h,false,drowned and "#hPQRS" or "#01234")
 if caster then
  stroke(q.far,add(h,-3,4),4,3,mantle,true)
  K.chain(h,add(h,q.lag*4,10),3,7,"D")
 end
 save(4)
 stroke(at(0,-15),q.hip,7*z,6*z,ramp,true)
 if pole then
  K.cape(at(-1,-6),5,22,q.lag*2,"#HIJK")
  line(at(0,1),at(0,12),"C")
  line(at(-2,6),at(2,6),"D")
  for i=0,3 do
   local a,b,c=at(-6,-12+3*i),at(1,-10+3*i),at(6,-12+3*i)
   line(a,b,"6") line(b,c,"3")
   line(add(a,0,1),add(b,0,1),"1") line(add(b,0,1),add(c,0,1),"#")
   put(a,"C")
  end
  stroke(at(-6,-15),at(6,-15),3,4,"#HIJK")
 elseif drowned then
  K.cape(at(-1,-4),7,16,-4,"#hijjk")
  for i=0,3 do
   line(at(-5,-12+3*i),at(4,-10+3*i),"O")
   line(at(0,-11+3*i),at(4,-12+3*i),"S")
  end
  stroke(at(-6,-14),at(3,-3),2.4,2.1,"#hijk")
  K.chain(at(5,-15),at(-6,-5),3,12,"C")
  K.chain(at(-6,-1),at(8,0),7+q.lag,12,"C")
 else
  K.cape(at(-1,-7),8,ghost and 27 or 32,q.stride*2,mantle)
  stroke(at(-5,-13),at(4,-13),4,4,mantle,true)
  K.chain(at(-7,-15),at(6,-15),6,11,"E")
  K.chain(at(-6,-12),at(6,-12),7,10,"D")
  local gem=at(1,-6)
  dot(gem,2,"B") dot(gem,1,ghost and "R" or "F") put(gem,"T")
  for side=-1,1,2 do
   line(at(side*4,-1),at(side*7+q.lag*2,13),"1")
   line(at(side*4+1,-1),at(side*7+1+q.lag*2,13),ghost and "Q" or "4")
  end
 end
 save(5)
 local head=add(q.head,drowned and 3 or 0,drowned and 2 or -1)
 local tilt=q.lean*.6+q.look*13+q.down*29
 q.head=head
 if pole then
  K.grid(head,{"......E......",".....#F#.....","....#354#....","...#58653#...","..#5743432#..",".#574353334#.","#46323512321#","#1DEFFEEDDDDB","#01xHMMMMHxx#","#11C23454332#",".#011224C4D#.",".#101223132#.","..#0010212#..","...##1011#..."},tilt,1.06)
 elseif drowned then
  K.grid(head,{"..#NNPPQ#...","..#OQSRRQ#..",".#OQRSTRRQ#.",".#NPQSSQRQ#.","#NOQP1130T#.","#NOPQ0HMH##.","#NOOQPROPP#.","#NP1ONQPP#..","#O.##NO1R#..","N#..#PQPP#..","....#NORQ#.."},tilt,1.04)
  for i=0,2 do
   local a=add(head,-4-i,-3)
   line(a,add(a,-3+q.lag,10+i*2),"N")
   put(add(a,-3+q.lag,9+i*2),"P")
  end
 elseif ghost then
  K.grid(head,{".....#C#.....","...#CDED#....","..#EFEEEDB#..",".#FDCEEDCBB#.","#EDDCBDCCBDC#","#CB##BED##BC#","#D#xx#E#xx#C#","#B0H0BECH01C#",".#DCCDFECCB#.",".#B#B#D#C#B#.","..#0#xBx#0#..","..#CxxxxxB#..",".#CD#####CB#.","#BCEDDDDDDCB#"},tilt,1.08)
 else
  K.grid(head,{".....##.......","....#54##.....","...#54223#....","..#4231234#...",".#342110124#..",".#23110xxx3#..","#33210xx#x02#.","#2120#xx#xx1#.","#1220xHxxHx0#.","#01310xxxxx0#.","#11320xxxxx1#.","#11221xx#x01#.","#CD1B32xxx0DC#","##DDEDDEEDCB##","#11x22112100##"},tilt,1.1)
  for i=-1,1 do
   local a=add(head,i*5,-5)
   line(a,add(a,i*3,-5+2*math.abs(i)),"C")
   put(add(a,i*3,-6+2*math.abs(i)),"F")
  end
 end
 save(6)
 if pole then
  local polearm=axis(g,angle)
  stroke(polearm(-30,0),blade,2.07,2.07,"#abde")
  K.grid(blade,{"..7#...............","..#64#.............",".#543221#..........",".#355444332########","#DEDED3434568787654","#1BA1023333322111##","..#4###223###......",".......#342#.......","........#563#.....","........#564#.....",".......#673#......","......#65#........",".....#7#.........."},angle,1)
  K.hand(h,false,"#012345",1.1)
  q.a=mid(g,blade,.68) q.b=blade
  if q.score then q.b=axis(blade,angle)(8,-2) end
 elseif drowned then
  stroke(g,blade,2.3,2,"#abde")
  local v=axis(blade,angle)
  stroke(blade,v(4,-5),2.6,2.3,"#ABCD5")
  stroke(v(4,-5),v(-4,-10),2.2,1.1,"#ACD6")
  q.a=mid(g,blade,.5) q.b=blade
  if m=="grab" then q.a=h q.b=g end
 else
  local orb=add(g,3,-3)
  local energy=math.floor(1+4*amplitude)
  dot(orb,energy+1,"O") dot(orb,energy,"Q") dot(orb,math.max(0,energy-1),"R") put(orb,"T")
  K.chain(g,add(g,4+q.lag*3,12),2,7,"C")
  q.a=q.heart q.b=orb
 end
 save(7)
 K.arm(q.arm,g,true,ramp)
 if pole then K.plate(q.arm,7,true,"E")
 elseif caster then
  K.cape(add(q.arm,-1,2),4,16,-5+q.lag*2,mantle)
  K.chain(q.arm,g,7+q.breath,11,"C")
  K.hand(g,true,ghost and "#OPQRS" or "#hijklm",.84)
 elseif drowned then K.chain(q.arm,g,7,11,"C") end
 save(8)
 if drowned or caster then
  if q.score and m=="grab" then
   for j=-1,1 do
    local v=add(h,6-math.abs(j),j*4)
    line(add(h,1,j),v,"S")
    line(v,add(v,1,1),"T")
   end
  end
  for i=0,4 do
   local a=add(q.hip,math.sin(i*3+q.lag)*(caster and 24 or 12),((i*13+q.i*(caster and -2 or 2))%39)-20)
   put(a,i%2==1 and "Q" or "R")
   if drowned then put(add(a,0,-1),"P") end
  end
  save(10)
 end
end
