-- Foot and cloth overlays for the production hero. This file only draws into
-- NEW, unsaved masters constructed with the saved 56 px idle as a template.
local L={}
local names={
 arms_3_rear_arm="arms_0_rear_arm", arms_3_rear_hand="arms_0_rear_hand",
 legs_3_rear_leg="legs_0_rear_leg", boots_3_rear_boot="boots_0_rear_boot",
 legs_3_front_leg="legs_0_front_leg", boots_3_front_boot="boots_0_front_boot",
 head_3_lot="head_0_head", chest_3_linen="chest_0_clothing",
 chest_3_frays="chest_0_clothing", weapon_6_cudgel="weapon_1_levy_sword",
 weapon_6_far="cloak_0_back", arms_3_front_arm="arms_0_front_arm",
 arms_3_front_hand="arms_0_front_hand",body_0_key="arms_0_front_hand",
 Tip6="Sockets"
}
function L.layers(extra,layers)
 for _,key in ipairs({"arms_3_rear_arm","arms_3_rear_hand","legs_3_rear_leg","boots_3_rear_boot",
  "legs_3_front_leg","boots_3_front_boot","head_3_lot","chest_3_linen","chest_3_frays",
  "weapon_6_cudgel","weapon_6_far","arms_3_front_arm","arms_3_front_hand","body_0_key","Tip6"}) do
  extra(key,names[key],true)
 end
 for key,l in pairs(layers) do
  if key:match("^arms_0_") or key:match("^legs_0_") or key:match("^boots_0_")
   or key:match("^head_0_") or key:match("^chest_0_") or key:match("^weapon_1_")
   or key=="body_0_belt" or key=="body_0_tithe_ribbon" then l.isVisible=false end
 end
end
local profile={
 ".##vwwv#..",
 "#vyywwwv#.",
 "#wwvvprrs.",
 "#vvopoqr#.",
 ".vpqprspt#",
 ".vopqwrrq#",
 "..oprrqvs.",
 "..#ooqrrp.",
 "...#ovpo#."
}
local bowed={
 ".###ww#..",
 "#vwwyyw#.",
 "#vvwwvwo.",
 "#vvooprr#",
 ".vvopqrrs",
 "..#ooqoro",
 "...#orprs",
 "....#qv#."
}
local back={".#######.","#vwwyywv#","#wvywwvw#","#vwwwvww#","#vvvwvwv#",".ovvvvvp.",".#oppoo#.","..#ppo#.."}
local function head(D,q)
 D.clear()
 local h=q.j[1]
 if q.tuck or q.name=="death" and q.idx>5 then
  -- A sliver of cheek and ear stays visible as weight passes over the back.
  D.stroke(D.add(h,-1,0),D.add(h,1,0),4.4,4.6,"#vwwy")
  local a=D.axis(h,q.pitch)
  D.line(a(1,-2),a(3,-2),"r")
  D.line(a(2,-1),a(4,0),"q")
  D.line(a(3,0),a(1,2),"p")
  D.put(a(1,0),"s")
 else
  local tilt=q.pitch or 0
  if q.back then D.grid(D.add(h,-4,-4),back)
  elseif tilt>=11 then D.grid(D.add(h,-4,-4),bowed)
  else
   local a=D.axis(h,tilt< -10 and -18 or 0)
   for y,row in ipairs(profile) do for x=1,#row do
    local c=row:sub(x,x)
    if c~="." then D.put(a(x-5,y-5),c) end
   end end
  end
 end
end
local function cloth(D,q,save)
 local j=q.j
 local n,w,hip=j[2],j[12],q.hip
 local l,r=j[3],j[7]
 local shoulder=D.lerp(l,r,.5)
 local axis=D.axis(hip,q.lean)
 local a=D.axis(w,q.lean)
 local mid=D.lerp(shoulder,w,.46)
 D.clear()
 -- Coarse flax, gussets spread over the moving shoulders and twisted hem.
 D.stroke(shoulder,w,6.9,6.2,"#hijklm",true)
 D.stroke(l,r,4.8,4.5,"#hijklm",true)
 D.stroke(n,mid,4.6,5.9,"#hijklm",true)
 D.stroke(mid,hip,5.7,6.0,"#hijkklm",true)
 if q.shell then
  D.stroke(q.shell[4],q.shell[5],4.7,4.9,"#hijkll",true)
  D.stroke(n,q.shell[4],4.8,5.1,"#hijkkl",true)
  D.line(q.shell[5],q.shell[4],"h")
 else
  local collar=D.axis(n,q.lean)
  D.line(collar(-4,1),collar(0,5),"k")
  D.line(collar(-3,1),collar(1,5),"h")
  D.line(collar(1,5),collar(3,2),"i")
  D.line(collar(-2,0),collar(1,3),"p")
  D.line(collar(-4,2),collar(-2,4),"n")
  D.line(a(-3,-2),a(3,-5),"k")
  D.line(a(-2,-1),a(3,-4),"i")
  D.line(a(0,-2),a(3,-3),"j")
 end
 D.line(a(-5,0),a(5,1),"i")
 D.line(a(-5,1),a(5,2),"a")
 D.line(a(-5,2),a(5,3),"c")
 D.put(a(-2,1),"f")
 save("chest_3_linen")
 D.clear()
 local hem=D.axis(hip,q.tuck and q.lean or q.lean*.28)
 local tug=math.max(-4,math.min(4,q.lag*.43))
 for k=-6,5 do
  local v=(k+3)%5
  local len=2+(k+1)%3
  D.line(hem(k,-2),hem(k+tug,len),v==1 and "h" or v==3 and "k" or "j")
  D.put(hem(k+tug,len+1),v==2 and "k" or "#")
 end
 D.line(a(-4,1),hem(-4+tug,5),"b")
 D.line(a(-3,1),hem(-3+tug,4),"d")
 -- Mended patch at the ribs, stitching catches cool upper light.
 D.line(a(-4,-8),a(-2,-6),"i")
 D.put(a(-3,-8),"m")
 D.put(a(-2,-7),"l")
 save("chest_3_frays")
end
local function limb(D,q,front,save)
 local j=q.j
 local s,e,h=j[front and 7 or 3],j[front and 8 or 4],j[front and 10 or 6]
 local leg=front and "front" or "rear"
 local skin=front and "#opqrrst" or "#oppqr"
 D.clear()
 D.stroke(s,e,3.91,3.03,skin)
 D.stroke(e,h,3.1,2.12,skin)
 D.stroke(s,D.lerp(s,e,.57),4.2,3.75,front and "#hijklm" or "#hhijk",true)
 D.band(s,e,.49,3,"i")
 D.band(s,e,.57,3,front and "m" or "k")
 D.band(s,e,.68,2.3,"h")
 D.band(s,e,.75,2,front and "k" or "i")
 local seam=D.lerp(s,e,.66)
 D.put(D.add(seam,1,1),"i")
 D.put(D.add(seam,2,1),front and "l" or "j")
 D.put(D.add(seam,-1,2),front and "k" or "i")
 D.put(D.add(e,1,-1),front and "s" or "r")
 D.band(e,h,.71,1.44,"p")
 D.band(e,h,.82,1.58,front and "s" or "q")
 save("arms_3_"..leg.."_arm")
 D.clear()
 if front and q.reach then
  D.grid(D.add(h,-3,-2),q.name=="palm" and
   {"..###....",".#rsssts#","#qrrqqrq#","#pqsrrqp.","#oppppo#."} or
   {".####...","#psstst#","#qsrqp..","#pqqrqs#",".#oop#.."})
 else
  D.grid(D.add(h,-3,-3),front and {"..###..",".#rstt#","#qssrq#","#prqrp#",".#pop#.","..###.."} or
   {"..###..",".#rqs#.",".#qpqr#",".#ppop#","..###.."})
 end
 if q.name=="roll" and (q.idx==3 or q.idx==4) and not front then
  D.line(D.add(h,-2,2),D.add(h,3,2),"o")
  D.line(D.add(h,1,1),D.add(h,4,1),"r")
 end
 save("arms_3_"..leg.."_hand")
 local k,an=j[front and 14 or 13],j[front and 16 or 15]
 local hip=D.axis(q.hip,q.tuck and q.lean or 0)(front and q.twist or -q.twist,0)
 local shoe=D.axis(an,(front and q.front or q.rear)[3])
 D.clear()
 D.stroke(hip,k,4.64,3.1,front and "#x012334" or "#x01122",true)
 D.band(hip,k,.64,2.77,front and "4" or "2")
 D.band(hip,k,.77,2.55,"x")
 D.stroke(D.lerp(hip,k,.94),D.lerp(k,an,.44),3.04,2.63,skin)
 D.put(D.add(k,-1,-2),front and "t" or "r")
 D.line(D.add(k,-2,0),D.add(k,0,1),front and "q" or "p")
 save("legs_3_"..leg.."_leg")
 D.clear()
 D.stroke(D.lerp(k,an,.25),an,2.83,1.92,skin)
 D.stroke(shoe(-1,1),shoe(3,3),2.24,1.69,skin)
 D.line(shoe(-2,4),shoe(6,4),"#")
 D.line(shoe(-2,3),shoe(6,3),front and "p" or "o")
 D.line(shoe(0,1),shoe(5,2),front and "r" or "q")
 D.put(shoe(6,3),front and "s" or "q")
 D.put(shoe(4,2),front and "t" or "r")
 D.put(shoe(5,3),"p")
 D.put(shoe(-1,-1),front and "s" or "q")
 save("boots_3_"..leg.."_boot")
end

-- The ash staff has a weighted knot, wrapped handle, darker bark on
-- the lower side and no sharpened point. These bearings run in cel order.
local bearings={
 cross={30,-36,-108,-71,-25,1,18,33,52,76,47,28},
 ["return"]={38,78,67,23,10,-3,-26,-58,-88,-109,-54,14},
 heavy={-134,-147,-129,-83,-51,-21,3,17,25,36,58,42,35,20},
 counter={41,53,61,52,33,21,11,4,-7,-27,-50,-67,-81,-52,-22,8}
}
local bonuses={heavy=14,rake=4,judgement=13,reprise=2,sundering=15,running_cut=6,pierce=18,counter=4}
local function club(D,P,q,save)
 local h=q.hand
 local a=bearings[q.name] and bearings[q.name][q.idx] or q.deg
 local n=q.name
 if n=="idle" then a=({24,24,23,23,25,25})[q.idx] end
 if n=="grip" or n=="ladder" then a=-135 end
 if q.reach then a=-82 end
 local v=D.axis(h,a)
 local reach=46+(bonuses[n] or 0)
 local len=math.min(24,22*q.depth+(n=="heavy" and 2 or 0))
 local x,y=math.cos(math.rad(a)),math.sin(math.rad(a))
 if x>.25 then len=math.min(len,(reach-h[1])/x) end
 if y>.1 and n~="plunge" and n~="air_cut" then len=math.min(len,(52-h[2])/y) end
 len=math.max(len,6)
 local tip=v(len,0)
 D.clear()
 D.stroke(v(-4,0),v(len-2,0),2.2,2.95,"#abcdde")
 D.stroke(v(len*.51,0),v(len-3,0),2.8,3.76,"#abcdeef")
 local u=x>=0 and -1 or 1
 D.line(v(len*.5,u),v(len-3,u*2),"f")
 D.line(v(len*.56,-u),v(len-3,-u),"b")
 D.line(v(len-3,2*u),v(len-1,u),"e")
 D.put(v(len-4,u),"g")
 D.put(v(len-5,0),"c")
 for j=-3,4,2 do
  D.line(v(j,-1),v(j+1,1),"a")
  D.put(v(j+1,-1),"k")
 end
 D.put(tip,"d")
 save(q.behind and "weapon_6_far" or "weapon_6_cudgel")
 D.clear()
 D.put(tip,P.marker(6))
 save("Tip6")
end
function L.paint(D,P,q,save)
 head(D,q)
 save("head_3_lot")
 cloth(D,q,save)
 limb(D,q,false,save)
 limb(D,q,true,save)
 if not q.empty_hands then club(D,P,q,save) end
 if (q.name=="keys" and q.idx>=5 or q.name=="unlock") then
  local a=D.axis(q.hand,(q.name=="keys" and 75 or ({89,42,17,0,0,0,52,88})[q.idx]))
  D.clear()
  D.dot(a(4,0),2,"C")
  D.dot(a(4,0),1,"#")
  D.put(a(4,-2),"F")
  D.line(a(6,0),a(10,0),"E")
  D.line(a(9,1),a(9,q.idx<5 and 2 or -2),"D")
  save("body_0_key")
 end
end
function L.idle(D,P,i,save)
 local q={name="idle",idx=i,hip={0,29},lean=2,turn=-.91,lag=0,twist=2,
  front={6,51,0},rear={-13,51,0},j={},depth=1}
 for n in ipairs(P.keys) do
  local x,y=P.point(56,n,i)
  q.j[n]={x-96,y-48}
 end
 q.hand=q.j[10]
 L.paint(D,P,q,save)
end
-- Fingers meet Edrin's keys low to the ground, then twist the lock
-- at chest height. The palm spreads against the font for three beats.
local tracks={
 {"keys",100,{
  {-1,31,9,-5,23,7,29},{-2,36,23,-2,31,10,36},{-2,40,37,4,38,16,42},
  {0,42,47,13,40,24,44},{1,42,48,17,40,30,44},{1,41,44,15,39,24,42},
  {-1,38,28,4,34,14,38},{0,32,10,-4,25,7,30}}},
 {"unlock",75,{
  {0,30,5,-5,22,6,24},{0,31,9,1,24,12,23},{1,32,15,6,25,17,25},
  {2,32,17,11,24,21,27},{2,33,18,14,26,26,29},{2,33,16,14,27,25,29},
  {1,31,13,6,23,17,24},{0,30,5,-5,22,6,26}}},
 {"take",62,{
  {0,30,8,-4,23,5,28},{-1,34,19,-2,27,8,32},{-1,38,29,2,34,12,40},
  {0,41,40,8,38,17,46},{0,42,44,11,40,21,48},{0,40,35,5,37,14,43},
  {0,36,24,1,30,10,36},{0,31,10,-4,24,6,28}}},
 {"palm",125,{
  {0,30,7,-5,20,5,25},{1,31,12,0,23,11,22},{2,32,16,6,23,17,24},
  {2,34,18,11,25,22,30},{2,35,20,14,28,25,32},{2,35,21,14,29,25,32},
  {2,34,18,13,28,25,32},{0,31,9,0,24,10,27}}}
}
function L.extra(D,emit)
 for _,track in ipairs(tracks) do
  for i,row in ipairs(track[3]) do
   local x,y,lean,ex,ey,hx,hy=table.unpack(row)
   local low=y>=38
   local q={hip={x,y},lean=lean,turn=math.min(.32,(hx-21)/18),
    elbow={ex,ey},hand={hx,hy},deg=-38,depth=.68,twist=2,pitch=low and 20 or 6,
    lag=-lean*.23,front={low and 11 or 7,51,0},rear={-12,low and 49 or 51,low and 16 or 0},
    off={low and 9 or 8,low and 39 or 24},empty_hands=true,reach=i>=3 and i<=6}
   emit(track[1],track[2]+(track[1]=="take" and i%2 or 0),q)
  end
 end
end
return L
