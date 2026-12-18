-- Animate the split prison robe from each actual joint, including the
-- hand-keyed tumble. All coordinates use the native 56 px drawing space.
local C={}
function C.layers(add)
 add("chest_3_back_skirt","cloak_0_back",true)
 add("chest_3_apron","chest_3_frays",true)
 add("chest_3_cord","chest_3_frays",true)
 add("arms_3_cuff","arms_3_front_hand",true)
 add("arms_3_fingers","arms_3_rear_hand",true)
 add("body_0_spray","cloak_0_back",true)
end
function C.read(layers,f)
 local joints={}
 for _,plane in ipairs({layers.Sockets,layers.Sockets2,layers.Sockets3}) do
  local cel=plane:cel(f)
  if cel then for pixel in cel.image:pixels() do
   local color=pixel()
   if app.pixelColor.rgbaA(color)>0 then
    local id=app.pixelColor.rgbaB(color)
    joints[id]={cel.position.x+pixel.x-96,cel.position.y+pixel.y-48}
   end
  end end
 end
 assert(#joints==19,"Missing original anchor")
 return joints
end

-- Down the fold, from the drawn waist knot to the damp edge.
-- Ragged ends are transparent for the underlayer to show through.
local face={
 "#ihjikjiljikh#",
 "#ihjlkjikjikh#",
 "#iijlkiikjlji#",
 "#hiiljjikjllih",
 "#hiiljjhkakljh",
 "#hiikjihkibkjh",
 "#hhikjiikjjkjh",
 "#hhikjiijjkkjh",
 "#hhijjihjjlkjh",
 "#hhikjihjijkjh",
 "#hhkkjihhijkjh",
 "#hikkjhhhiijjh",
 "#hiijjhhhiijjh",
 "#hiijkh#hiiijh",
 "#hhijj#.#hiij#",
 "#hhijh#.#hii#.",
 ".#hiih..#hiih.",
 ".#hi#....#hi#.",
 "..#h.....#h#..",
 "..#.......#..."}
local back={
 "#hhijjihiih#",
 "#hhijijhjji#",
 "#hhijjihiji#",
 "#hiijjihiji#",
 "#hijjjihiji#",
 "#hijkjihhji#",
 "#hijjjihiji#",
 "#hiijjihiii#",
 "#hhijjihiji#",
 "#hhijjihiji#",
 "#hhijjihiji#",
 "#hhiijihiii#",
 "#hhiiihhiii#",
 "#hhiihhhiih#",
 ".#hiihh#hih#",
 ".#hihh#.#h#.",
 "..#ih#..#h..",
 "..#h#...##..",
 "...#........"}
local tuck={
 {-3,15,0},{-4,14,0},{-6,12,6},{-10,8,22},{-13,1,60},
 {-9,-6,103},{-6,-10,152},{1,-12,172},{7,-9,210},
 {8,-6,258},{7,7,321},{1,12,359},{-2,14,0},{-2,15,0}}
local pullLag={0,0,-1,-2,-2,0,2,4,5,2,0,-1}
local dropLag={1,1,2,3,6,8,7,7,6,6}
local function fold(D,j,clip,i)
 local w,k,h=j[12],j[14],j[13]
 if clip=="roll" then
  local key=tuck[i]
  return D.add(w,key[1],key[2]),key[3],-2
 end
 if clip=="slide" and i>=3 and i<=18 then
  return D.add(w,13,4),-73,-8
 end
 if clip=="death" and i>=5 then
  return D.lerp(w,k,.91),-72,1
 end
 local lag=0
 local lift=0
 if clip=="idle" then lag=({-1,-1,0,1,1,0})[i]
 elseif clip=="run" then lag=-8+2*math.sin(i*.63-1) lift=4
 elseif clip=="step" or clip=="walk" then lag=-3+1.8*math.sin(i*.63-1)
 elseif clip=="jump" then lag=-3 lift=1
 elseif clip=="fall" or clip=="apex" then lift=3 lag=-4
 elseif clip=="plummet" then lift=dropLag[i] lag=-6
 elseif clip=="ladder" then lag=2.4*math.sin(i*.39-1) lift=1
 elseif clip=="pull" then lag=pullLag[i]
 elseif clip=="hurt" or clip=="brake" then lag=({5,3,1,-1})[i]
 elseif clip=="brace" then lag=({4,6,5,2,-1,-3,-2,-1,0})[i]
 elseif clip=="drink" then lag=math.sin((i-2)*.33)
 elseif clip=="slide" then lag=-5 lift=4
 elseif clip=="land" or clip=="take" or clip=="keys" then lag=-2
 else lag=math.cos(i*.45)*2-1 lift=1 end
 local reach=math.max(8,math.min(17,10+(k[2]-w[2])*.44))-lift
 local dx=math.min(7,math.max(-6,(k[1]-w[1])*.42+(h[1]-w[1])*.14))
 return D.add(w,dx+lag*.22,reach),0,lag
end

local function panel(D,w,endp,angle,rows,crease,wide)
 local add,put=D.add,D.put
 for y,row in ipairs(rows) do
  local t=(y-1)/(#rows-1)
  local pos=D.lerp(w,endp,t)
  local a=D.axis(pos,angle)
  local half=#row*.5
  for x=1,#row do
   local c=row:sub(x,x)
   if c~="." then
    local u=x-half
    local px=u*(.86+wide*t)+crease*t*t
    local here=a(px,0)
    local nextAt=a(px+.42,0)
    if here[2]<=54 then put(here,c) end
    if nextAt[2]<=54 then put(nextAt,c) end
   end
  end
 end
end
function C.dress(D,j,clip,i,save)
 local a,l,put=D.add,D.line,D.put
 local w=j[12]
 local dest,angle,lag=fold(D,j,clip,i)
 local rolled=clip=="roll" or clip=="slide" or (clip=="death" and i>=5)
 local k=D.axis(w,angle)
 local ends=D.axis(dest,angle)
 D.clear()
 local tail=ends(-5+lag,clip=="plummet" and -7 or -1)
 if rolled then tail=ends(-4,-1) end
 panel(D,k(-2,0),tail,angle,back,math.min(-1,lag*.36),.32)
 save("chest_3_back_skirt")
 D.clear()
 panel(D,w,dest,angle,face,math.max(-3,lag*.3),.18)
 -- Three horizontal darning stitches, a broken thread and a salt stain.
 local patch=D.axis(D.lerp(w,dest,.52),angle)
 l(patch(-4,-2),patch(-2,-2),"h")
 l(patch(-4,-1),patch(-1,-1),"i")
 put(patch(-4,-1),"k") put(patch(-2,-1),"l")
 put(patch(-1,0),"j") put(patch(-4,0),"k")
 put(patch(-1,1),"k") put(patch(-3,1),"h")
 if not rolled and dest[2]<52 then
  put(ends(-2,-4),"3") put(ends(-3,-3),"2") put(ends(3,-3),"3")
 end
 save("chest_3_apron")
 D.clear()
 l(k(-5,0),k(5,1),"h") l(k(-5,1),k(5,2),"c")
 l(k(-5,2),k(5,3),"a")
 for x=-4,4,2 do put(k(x,1+(x>0 and 1 or 0)),"f") end
 l(k(-1,1),k(2,2),"e") put(k(1,1),"g")
 l(k(0,2),k(-2+lag*.23,6),"b")
 l(k(1,2),k(3+lag*.28,5),"d")
 put(k(3+lag*.28,6),"f")
 -- A strip of worn brass, not jewelry. Kept clear of the gripping hand.
 local token=k(2+lag*.28,6)
 put(token,"B") put(a(token,0,1),"C") put(a(token,0,-1),"E")
 save("chest_3_cord")
 -- Rolled sleeve and exposed wrist. Do not overwrite the closed fist.
 D.clear()
 local up,e,h=j[7],j[8],j[10]
 if math.abs(e[1]-h[1])+math.abs(e[2]-h[2])>8 then
  D.stroke(D.lerp(up,e,.84),D.lerp(e,h,.32),3.3,3.02,"#hijjkl",true)
  D.band(e,h,.29,2.6,"h")
  D.band(e,h,.36,2.34,"k")
  put(a(e,-1,0),"h") put(a(e,0,1),"l")
 else
  D.band(up,e,.61,2.1,"k")
  put(a(e,-1,0),"i")
 end
 save("arms_3_cuff")
 if clip=="plummet" or clip=="slide" or clip=="brace" then
  D.clear()
  local hand=j[6]
  if clip=="plummet" then
   D.grid(a(hand,-4,-4),{"..q.p...p.","..p.q..r..",".p.pqrq...","..qrsrrq..","...prrqpp."})
  else
   D.grid(a(hand,-4,0),{"..#pqsrr#","..qsrrqp.","#qsrpqo#.","#oo#.#..."})
  end
  save("arms_3_fingers")
 end
 -- Air pockets trailing the skidding palm. The dark contact bands break
 -- apart and settle in three pulses. Heavy landings throw grit instead.
 if clip=="slide" and i>=3 and i<21 then
  local spray={
   {"....R...",".....T..","..P...S.","...R...Q","....QQ.PTQ.",".....OPPRRRQP"},
   {"..S.....","...R....","....P...",".....S..",".....Q.SR.Q..",".......PPRRQP"},
   {".Q......","........","...Q....","..P..R..",".....P..RS..","......OQQPPQP"},
   {"........","........",".Q......","........","...Q..P.S.","....O.PQQRQP"}}
  D.clear()
  D.grid({-37,50},spray[i%4+1])
  D.grid({15,53},{".....Q.","...RS.PQ",".PQRRQO"})
  save("body_0_spray")
 elseif clip=="brace" and i>=2 and i<=7 then
  D.clear()
  local v=({2,4,7,10,13,16})[i-1]
  local rise=({2,4,6,6,4,1})[i-1]
  for _,side in ipairs({-1,1}) do
   D.grid({side*(15+v),54-rise},i<5 and {".k.i.","..ijh","...kh"} or {"....i",".h.j."})
   D.grid({side*(15+v*.5//1),54},{"..3..",".0121"})
  end
  save("body_0_spray")
 end
end

-- Bracing toes meet the post. Both hands follow the same lip, and the
-- elbow folds as the center of mass draws back over the rooted rear heel.
local drawer={
 {0,30,7, 4,25, -4,20, 8,51,0},
 {0,32,19, 12,29, 1,24, 13,49,-14},
 {1,34,27, 21,34, 7,30, 21,46,-28},
 {1,35,28, 27,37, 13,31, 27,45,-72},
 {1,36,25, 27,37, 12,31, 27,45,-72},
 {0,37,20, 25,37, 8,30, 27,45,-72},
 {-2,39,14, 22,37, 4,31, 27,45,-72},
 {-4,39,9, 18,37, 0,31, 27,45,-72},
 {-5,38,6, 14,37, -2,30, 27,45,-72},
 {-5,37,5, 12,37, -3,30, 23,47,-43},
 {-4,35,9, 9,33, -6,28, 14,49,-18},
 {-1,31,6, 5,29, -6,23, 7,51,0}}
-- x, hip y, torso angle, forward ankle, rear ankle, blade hand,
-- back palm, blade angle. Each row corresponds to one actual dodge tick.
local slide={
 {1,36,16,10,-10,7,31,-1,32,18},
 {1,43,-23,16,-4,3,35,-15,47,11},
 {1,49,-69,21,2,3,43,-19,53,2},
 {1,49,-72,22,5,3,43,-22,53,0},
 {1,50,-74,23,7,4,44,-23,53,-1},
 {0,50,-76,23,8,4,45,-24,53,-2},
 {0,50,-77,24,9,4,45,-24,53,-3},
 {0,50,-77,24,10,4,45,-24,53,-2},
 {-1,50,-76,23,10,4,45,-24,53,-1},
 {-1,50,-75,23,10,4,44,-24,53,0},
 {-1,50,-74,23,9,4,44,-23,53,1},
 {-1,50,-73,23,8,4,44,-22,53,2},
 {0,50,-74,23,8,4,43,-22,53,3},
 {0,50,-75,23,7,4,43,-22,53,4},
 {0,50,-73,23,6,4,43,-21,53,4},
 {0,50,-72,22,4,4,43,-20,53,4},
 {0,50,-71,21,3,4,43,-19,53,5},
 {0,50,-69,19,2,4,43,-17,53,5},
 {1,46,-42,16,-1,4,39,-16,53,8},
 {1,42,-11,14,-4,4,36,-13,48,12},
 {0,35,9,11,-8,6,31,1,27,21},
 {0,31,6,8,-12,6,28,11,20,26}}
local plunge={
 {-4,4,-8,13,13,20,4,48,-8,43,-52},
 {-9,8,-10,10,17,16,6,48,-8,44,-49},
 {-12,11,-11,6,20,12,8,49,-8,46,-43},
 {-10,13,-13,3,19,8,9,50,-9,47,-38},
 {-6,15,-14,2,17,6,10,48,-10,48,-32},
 {-3,17,-15,1,14,5,10,46,-10,49,-23},
 {1,20,-16,0,15,7,11,45,-12,48,-18},
 {5,23,-17,2,16,11,12,46,-13,48,-12},
 {8,24,-17,4,16,13,12,47,-12,48,-9},
 {11,26,-16,7,17,15,12,48,-11,48,-6}}
local brace={
 {34,15,7,35,15,29,21}, {38,25,9,42,16,38,15}, {43,35,12,48,19,50,6},
 {44,44,13,48,20,53,4}, {44,46,13,48,21,53,4}, {43,43,12,47,20,53,6},
 {40,33,10,44,18,50,9}, {36,21,7,37,14,40,16}, {32,10,5,31,11,25,22}}
function C.extra(D,emit)
 for i,r in ipairs(drawer) do
  local x,y,a,hx,hy,ex,ey,fx,fy,fa=table.unpack(r)
  emit("pull",100,{hip={x,y},lean=a,turn=-.5,twist=2,pitch=a/2,
   hand={hx,hy},elbow={ex,ey},off={hx-2,hy-2},offElbow={ex+7,ey-5},
   front={fx,fy,fa},rear={-13,51,0},lag=pullLag[i],deg=0,depth=1,
   empty_hands=true,reach=i>=2 and i<=4})
 end
 for i,r in ipairs(slide) do
  local x,y,lean,fx,rx,hx,hy,px,py,deg=table.unpack(r)
  local low=i>=3 and i<=18
  local q={hip={x,y},lean=lean,turn=-.48,twist=2,pitch=low and -9 or lean*.38,
   hand={hx,hy},elbow={hx-9,hy+1},off={px,py},front={fx,51,low and -23 or 0},
   rear={rx,51,0},deg=deg,depth=low and .62 or .79,lag=low and -9 or -5}
  if low then
   q.frontK={math.floor(fx*.52),46}
   q.rearK={rx+3,41}
   q.head={x-19,40+(i>=6 and i<=14 and 2 or 1)}
   q.nape={x-16,43}
   q.shoulder={x-14,44}
   q.offElbow={px-2,47}
   q.tail={{-12,48},{-22,51}}
  end
  emit("slide",i%3==1 and 16 or 17,q)
 end
 for i,r in ipairs(plunge) do
  local a,y,xh,yh,xo,yo,fx,fy,rx,ry,deg=table.unpack(r)
  emit("plummet",50,{hip={0,28},lean=a,turn=-.88,twist=2,pitch=y,
   elbow={xh-2,yh+10},hand={xh,yh},off={xo,yo},offElbow={xo-3,yo+9},
   front={fx,fy,10},rear={rx,ry,26},deg=deg-90,depth=.79,lag=-7})
 end
 for i,r in ipairs(brace) do
  local y,a,hx,hy,xo,yo,deg=table.unpack(r)
  emit("brace",40,{hip={0,y},lean=a,turn=-.69,twist=2,pitch=a*.72,
   elbow={hx-9,hy-5},hand={hx,hy},off={xo,yo},offElbow={xo+2,yo-11},
   front={10,51,0},rear={-10,51,0},lag=2,deg=deg,depth=.68})
 end
end
return C
