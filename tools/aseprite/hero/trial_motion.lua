-- The Held Sea, trial reels. All measurements are in whole pixels relative
-- to the 56 px grid. The roller has a compressed torso and a hand-drawn
-- back instead of bending the standing breastplate past its silhouette.
local T={}
-- hips, pitch, yaw, elbow, sword hand, blade pitch, foreshortening,
-- near boot, far boot, free hand and elbow, knees, trailing cloth.
local roll={
 {{0,33},19,-.75,{-3,26},{7,30},12,.92,{8,51,0},{-12,50,8},{19,24},{15,19},{11,40},{-4,42},{{-13,32},{-19,36}}},
 {{-2,37},49,-.69,{8,33},{18,36},-9,.74,{8,51,0},{-12,48,30},{23,45},{22,35},{10,39},{-2,46},{{-15,32},{-22,30}}},
 {{-5,36},78,-.45,{10,41},{17,44},-45,.59,{4,49,18},{-14,42,53},{16,53},{19,44},{7,42},{-4,46},{{-14,25},{-23,25}}},
 {{-7,34},109,.04,{11,43},{4,41},-76,.60,{-3,45,58},{-17,34,91},{13,53},{18,46},{2,44},{-8,46},{{-11,22},{-21,17}}},
 {{-7,34},135,.41,{9,45},{4,36},-92,.51,{-12,41,95},{-16,27,114},{15,48},{11,53},{-3,45},{-12,41},{{-2,20},{-8,12}}},
 {{-6,36},168,.63,{8,45},{1,37},-114,.58,{-14,29,140},{-8,22,166},{8,39},{7,48},{-16,39},{-14,33},{{6,26},{6,17}}},
 {{-3,40},197,.83,{2,42},{-5,35},-137,.68,{-7,23,178},{4,22,193},{1,33},{5,43},{-12,32},{-7,29},{{11,34},{16,25}}},
 {{1,44},224,.89,{0,42},{-7,34},-159,.78,{4,25,216},{14,29,245},{0,31},{-6,39},{-5,32},{3,32},{{15,42},{23,37}}},
 {{5,48},254,.55,{-6,42},{2,34},-186,.61,{14,33,266},{19,41,298},{-14,37},{-18,45},{4,36},{11,38},{{18,50},{26,47}}},
 {{4,51},294,.13,{-8,37},{2,34},-154,.44,{17,49,-17},{9,51,0},{-14,51},{-18,43},{12,39},{1,39},{{10,54},{19,53}}},
 {{-1,46},340,-.52,{-10,36},{0,31},-95,.44,{13,51,0},{-5,51,0},{-15,53},{-16,42},{8,38},{-1,42},{{-14,51},{-21,49}}},
 {{-3,40},22,-.45,{-2,33},{8,36},-22,.68,{10,51,0},{-10,50,10},{15,38},{18,29},{9,40},{-2,48},{{-15,48},{-23,47}}},
 {{-1,34},20,-.59,{-2,28},{8,32},7,.88,{8,51,0},{-12,49,15},{17,25},{17,19},{10,40},{-4,45},{{-13,42},{-23,39}}},
 {{0,30},7,-.79,{-4,22},{6,27},16,.98,{6,51,0},{-13,51,0},{15,19},{11,21},{9,39},{-8,40},{{-10,40},{-16,39}}}
}
-- Chin turns into the arm. Load progresses palm, deltoid, scapula, back,
-- opposite hip and heel. Each row owns the curve of the outside silhouette.
-- head, neck, leading shoulder, outside rib tangent, lower spine, crown profile
local tuck={
 [3]={{13,35},{9,33},{7,31},{4,27},{-7,28},1},
 [4]={{8,43},{9,40},{8,43},{6,32},{-6,26},1},
 [5]={{0,44},{5,45},{6,52},{10,41},{0,32},2},
 [6]={{-8,45},{-3,47},{2,52},{5,45},{2,36},2},
 [7]={{-15,42},{-10,46},{-5,51},{-1,51},{6,44},3},
 [8]={{-17,39},{-12,44},{-10,49},{-4,51},{3,49},4},
 [9]={{-14,40},{-12,45},{-8,46},{-7,51},{2,51},4},
 [10]={{-9,33},{-10,39},{-7,40},{-6,48},{1,51},5}
}
local profiles={
 -- each row describes a different perspective. Hair hides the jaw as the
 -- chin comes into the chest. Copper edging wraps the Warden plates.
 {"..###ww..",".#wyyvvw.","#vwvwppq#","#vvoprrs#","#wvoqtss#",".vpopqvpo","..#ovorr.","....#ov.."},
 {"...####..","..#vwoop.",".#yvwrrqo","#wywppos.","#vvwooro.","#vvvwpv..",".#vwwv...","..###...."},
 {"..####...",".#oorrqoo",".#vrqsov.","#vwoqopv.","#ywvpwv#.","#vywwv#..",".#vwvv#..","..####..."},
 {"..#####..",".#vwwooo.","#ywvrrrso","#vwvoqto.","#vwoopqv.","#vvwvoo..",".#vvv#...","..###...."},
 {".######..","#vwyywwo.","#vwwvrrq.","#wvoqqvs.","#vvoqrsso",".#wpqrrp.","..#ovvp..","...###..."}
}
function T.crown(D,q,tier)
 local h=q.head
 D.clear()
 if tier==0 then
  D.grid(D.add(h,-4,-4),profiles[q.crown])
 else
  local face=({{2,3},{-1,3},{1,-3},{2,-2},{3,0}})[q.crown]
  D.stroke(D.add(h,-1,0),D.add(h,1,0),4.7,4.9,"#01235678")
  local nose=D.add(h,face[1],face[2])
  D.line(D.add(nose,-2,0),D.add(nose,2,0),"#")
  D.line(D.add(nose,-2,-1),D.add(nose,2,-1),tier==2 and "F" or "6")
  D.put(D.add(nose,1,0),"D")
  D.line(D.add(h,-1,-3),D.add(h,1,-3),tier==2 and "E" or "8")
  if tier==2 then
   D.line(D.add(h,-4,1),D.add(h,-1,3),"D")
   D.line(D.add(h,-1,3),D.add(h,2,3),"C")
  end
 end
end

function T.shell(D,q,save)
 local k=q.shell
 local a,b,n,s=k[4],k[5],k[2],q.j[12]
 local low=D.lerp(q.hip,s,.5)
 for i,key in ipairs({"chest_0_clothing","chest_1_mail","chest_2_underplate"}) do
  local ramp=i==1 and "#hijjklm" or "#01234567"
  D.clear()
  D.stroke(n,low,5.7,6.6,ramp,true)
  D.stroke(a,b,4.7,4.9,ramp,true)
  D.stroke(n,a,5.5,4.9,ramp,true)
  D.stroke(a,low,5.3,5.6,ramp,true)
  D.line(a,s,"a")
  D.line(D.add(a,1,0),D.add(s,1,0),i==3 and "E" or "d")
  D.line(D.add(a,-2,-2),D.add(b,-2,-2),i==1 and "l" or "5")
  D.put(D.lerp(a,s,.6),"F")
  D.band(a,b,.2,3.2,i==1 and "i" or "2")
  D.band(a,b,.29,3.1,i==1 and "k" or i==3 and "D" or "5")
  save(key)
 end
 D.clear()
 D.stroke(D.lerp(q.head,n,.63),a,3.9,2.6,"#HIJKL")
 D.put(D.add(n,-1,-2),"M")
 save("chest_0_cowl")
end
-- Catch light on the leading deltoid as the arm drives forward. Mark
-- at the shoulder cap so it remains registered on any chest choice.
function T.rim(D,q,tier,s)
 local turn=q.turn
 local edge=tier==2 and "F" or tier==1 and "8" or "m"
 local a=D.add(s,math.floor(turn*2),tier==0 and -2 or -4)
 D.line(a,D.add(a,1,0),edge)
 if turn>0 then
  D.put(D.add(a,-1,1),tier==0 and "n" or "9")
  D.put(D.add(a,2,2),tier==0 and "j" or "5")
 end
end
function T.ribbon(D,q,at)
 D.clear()
 local u=at(-6,25)
 local v,w
 if q.tail then v,w=table.unpack(q.tail)
 else
  local lag=q.lag or 0
  local flag=math.min(1,math.abs(lag)/8)
  v=D.add(u,-4+lag,9-6*flag)
  w=D.add(v,-3+lag*.55,6-8*flag+math.sin(q.idx*1.1)*2)
 end
 D.stroke(u,v,3,2.5,"#HIJKL")
 D.stroke(v,w,2.5,1.5,"#HIJK")
 D.line(D.add(u,-1,0),D.add(v,-1,-1),"K")
 D.line(D.add(v,-1,-1),D.add(w,-1,0),"J")
 D.line(D.add(v,1,0),D.add(w,3,1),"I")
 D.put(D.add(u,0,-1),"E")
end

-- One elbow socket shared with shields and the unarmed stance. Alter the
-- wrist angle instead of rescaling the painted blade in the engine.
local frames={cross=12,["return"]=12,thrust=12,heavy=14,rise=11,plunge=10,air_cut=10}
local projection={
 -- angle offsets near windup, centre, release and settled carry.
 [1]={0,0,0,0},
 [2]={-5,-2,4,6},
 [3]={-14,-3,11,-21},
 [4]={13,3,-9,15},
 [5]={6,1,-6,-5}
}
local bonus={cross=0,["return"]=0,thrust=0,heavy=14,rake=4,judgement=13,
 reprise=2,sundering=15,running_cut=6,pierce=18,counter=4,rise=0,plunge=0,air_cut=0,mercy=0}
function T.blade(D,q,i)
 local grip=q.hand
 local x,y=table.unpack(grip)
 local a=q.deg
 local attack=bonus[q.name]
 local off=projection[i]
 if attack and q.name~="rise" and q.name~="plunge" then
  local t=q.idx/(frames[q.name] or 16)
  local bias=t<.34 and off[1] or t<.61 and off[2] or t<.86 and off[3] or off[4]
  a=a+bias
 elseif q.name=="idle" or q.name=="brake" or q.name=="step" or q.name=="walk" or q.name=="run" then
  a=a+off[4]
  if q.name=="idle" then a=a+({0,-1,-2,-1,0,1})[q.idx] end
 elseif q.name=="grip" or q.name=="ladder" then
  a= -129
 end
 local reach=({60,73,81,47,78})[i]+(attack or 0)
 local base=({36,49,57,23,54})[i]
 local len=base*q.depth
 local co,si=math.cos(math.rad(a)),math.sin(math.rad(a))
 if q.name=="rise" or q.name=="plunge" then
  local h=q.name=="rise" and y+24 or 100-y
  len=math.min(h,base+(q.name=="rise" and 0 or 15))*q.depth
  if q.name=="rise" and i~=4 then len=len+math.max(0,base-36)*.44*q.depth end
 elseif attack and co>.45 and q.depth>.75 then
  len=math.min(len+math.max(0,attack-6)*.4,(reach-x)/co)
 end
 if co>0 then len=math.min(len,(93-x)/co) end
 if co<0 then len=math.min(len,(-92-x)/co) end
 if si>0 then
  local low=(q.name=="plunge" or q.name=="air_cut" or q.name=="jump" or q.name=="apex" or q.name=="fall") and 104 or 53
  len=math.min(len,(low-y)/si)
 elseif si<0 then len=math.min(len,(-44-y)/si) end
 len=math.max(7,len)
 local v=D.axis(grip,a)
 local tip=v(len,0)
 local line,stroke,dot,put=D.line,D.stroke,D.dot,D.put
 local light=co<0 and 1 or -1
 D.clear()
 if i==2 then
  -- Riveted twin blades with a channel between the cutting jaws.
  for _,s in ipairs({-1,1}) do
   local endp=s==1 and tip or v(len*.86,-3)
   stroke(v(6,s),v(len*.64,s*2),2.6,2.1,"#123456")
   stroke(v(len*.64,s*2),endp,2.1,1.1,"#123456")
   line(v(6,s),v(len*.65,s*2),s==light and "8" or "4")
   line(v(len*.65,s*2),endp,s==light and "8" or "5")
  end
  dot(v(9,0),3,"#") dot(v(9,0),2,"C") put(v(9,0),"G")
 elseif i==5 then
  -- Hollow tidal fork, very dark spine, open asymmetric tines.
  stroke(v(4,0),v(len*.67,0),3.05,2.22,"#NOPQRS")
  line(v(5,light),v(len*.67,light),"S")
  stroke(v(len*.53,0),v(len*.72,-3),2.3,1.85,"#NOPQR")
  line(v(len*.57,0),v(len*.74,-3),"R")
  line(v(len*.71,-3),v(len*.9,-4),"T")
  line(v(len*.71,-2),v(len*.86,-3),"N")
  stroke(v(len*.65,0),tip,1.9,1.02,"#NPQRT")
  line(v(len*.65,0),tip,"T")
  for j=9,math.floor(len*.50),5 do put(v(j,1),"R") end
 elseif i==3 then
  -- Broadsword, square ricasso, carved flood marks, offset bevel.
  stroke(v(5,0),v(len-4,0),4.5,3.8,"#11234567")
  stroke(v(len-5,0),tip,3.7,1.1,"#1233456")
  line(v(5,light*2),v(len-4,light*2),"7")
  line(v(len-4,light*2),tip,"8")
  line(v(6,0),v(len-5,0),"1")
  line(v(7,-light),v(len*.65,-light),"4")
  for j=10,math.min(26,len-4),4 do line(v(j,-light),v(j+1,light),"D") end
 elseif i==4 then
  stroke(v(3,0),v(len-3,0),2.35,1.8,"#023567")
  line(v(4,light),tip,"8")
  line(v(5,-light),v(len-3,0),"D")
  line(v(len-3,0),tip,"5")
 else
  stroke(v(4,0),v(len-3,0),2.4,1.43,"#123568")
  line(v(5,light),v(len-2,light),"7")
  line(v(5,0),tip,"4")
  line(v(len-5,light),tip,"8")
  if len>17 then line(v(8,light),v(12,light),"9") end
 end
 local hilt=({6,6,10,4,7})[i]
 local guard=({5,6,8,3,5})[i]
 local gold=(i==2 or i==3)
 local metal=gold and "E" or i==5 and "S" or "6"
 stroke(v(-hilt,0),v(4,0),1.8,2.05,"#abcde")
 dot(v(-hilt,0),2,"#") dot(v(-hilt,0),1,metal)
 line(v(3,-guard),v(3,guard),"#")
 line(v(4,-guard),v(4,guard),metal)
 line(v(5,-guard+1),v(5,guard-1),gold and "C" or "3")
 for _,side in ipairs({-1,1}) do
  if i==2 then
   dot(v(-3,side*4),3,"C") dot(v(-3,side*4),2,"#")
   line(v(-3,side*6),v(4,side*4),"D")
  elseif i==3 then
   line(v(4,guard*side),v(8,(guard-2)*side),"D")
   put(v(5,5*side),"G")
  elseif i==5 then
   line(v(4,guard*side),v(12,(guard-2)*side),"R")
   line(v(4,guard*side),v(0,(guard+1)*side),"S")
  end
 end
 dot(v(4,0),1,"C") put(v(4,-1),"G")
 put(tip,i==5 and "T" or "8")
 return tip
end

function T.vial(D,q)
 if q.i<5 or q.i>23 then return end
 local a=D.axis(q.off,q.cue[3])
 -- Two dark fingertips behind the rim. Visible throat beat at the sip.
 D.line(a(-3,2),a(1,2),"o")
 D.line(a(-3,1),a(-1,1),"r")
 D.put(a(-2,0),"s")
 if q.i==15 or q.i==16 then
  D.line(D.add(q.j[2],0,1),D.add(q.j[2],2,0),q.i==15 and "r" or "q")
 end
end

-- Anticipation, release, overtravel and return. A small counter-rotation
-- of the pelvis keeps the lead shoulder separate from the free hand.
local accents={
 cross={-8,0,5,-4},["return"]={11,1,-7,4},thrust={-4,0,1,0},heavy={-8,0,6,3},
 rake={7,-2,-6,3},judgement={-11,-1,5,4},reprise={10,1,-6,4},sundering={-12,1,8,5},
 running_cut={-8,0,7,0},pierce={-4,0,2,6},counter={5,1,-4,-3},rise={7,0,-5,3},
 plunge={-5,0,3,2},air_cut={-9,0,6,-4},mercy={-8,0,1,4}
}
function T.adjust(D,q,i)
 local name=q.name
 q.idx=i
 if name=="roll" then
  local k=roll[i]
  local t=tuck[i]
  q.hip,q.lean,q.turn,q.elbow,q.hand,q.deg,q.depth,q.front,q.rear,q.off,q.offElbow,q.frontK,q.rearK,q.tail=table.unpack(k)
  q.tuck=t~=nil
  q.pitch=({11,39,74,92,144,175,215,253,294,311,-7,8,5,2})[i]
  q.lag=0
  if t then
   q.head,q.nape,q.shoulder=t[1],t[2],t[3]
   q.crown,q.shell=t[6],t
  end
 elseif accents[name] then
  local count=frames[name] or 16
  local t=(i-1)/(count-1)
  local part=t<.25 and 1 or t<.57 and 2 or t<.78 and 3 or 4
  local drive=math.sin(t*math.pi)
  local recoil=math.sin(t*math.pi*2)
  q.deg=q.deg+accents[name][part]
  q.twist=q.twist+.8*recoil
  q.pitch=q.pitch+6*recoil
  q.lag=q.lag-3.8*math.sin((t-.19)*math.pi*2)
  if name=="heavy" or name=="judgement" or name=="sundering" or name=="pierce" then
   q.off=D.axis(q.hand,q.deg)(-5,0)
   q.offElbow=D.lerp(q.off,D.axis(q.hip,q.lean)(-5*q.turn,-17),.5)
   q.offElbow=D.add(q.offElbow,-2,5)
   q.lean=q.lean+(t>.54 and t<.81 and 3 or -1)
  elseif name=="plunge" or name=="air_cut" then
   q.off=D.add(q.hip,-11,-18)
   q.frontK=D.add(q.hip,10,4)
   q.rearK=D.add(q.hip,-5,11)
  else
   q.off=D.add(q.off or q.hip,-6*drive,3*drive)
  end
 elseif name=="run" or name=="step" or name=="walk" then
  local drive=name=="run" and 1 or name=="walk" and .65 or .38
  local t=(i-1)*math.pi/10
  q.turn=q.turn+math.sin(t)*.24*drive
  q.pitch=q.pitch-3*drive+math.sin(2*t-1)
  q.lean=q.lean+drive*math.sin(t*2+.26)*3
  q.offElbow=D.add(q.off,-9,math.cos(t)*6)
  q.lag=q.lag+(math.sin(t*2-1.3)-.8)*drive*3
 elseif name=="drink" and q.cue then
  q.turn=q.turn+math.sin((i-1)/25*math.pi)*.22
  if i>=12 and i<=18 then
   q.offElbow=D.add(q.off,4,({11,10,8,7,7,8,10})[i-11])
  end
 elseif name=="hurt" then
  q.pitch=({-22,-31,-19,-6})[i]
  q.rear={-12,51,0}
  q.lag=({4,6,3,0})[i]
 elseif name=="jump" then
  q.pitch=({4,-2,-7,-9})[i]
  q.lag=({-1,-3,-5,-7})[i]
 elseif name=="apex" then
  q.pitch=i==1 and -8 or 0
  q.lag=-7
 elseif name=="fall" then
  q.pitch=({8,12,18})[i]
  q.tail={{-12,24-i*2},{-17,22-i*4}}
 elseif name=="land" then
  q.pitch=({17,25,16,6})[i]
  q.lag=({-7,-6,-4,-2})[i]
 elseif name=="charge" then
  q.off=D.axis(q.hand,q.deg)(-5,0)
  q.pitch=math.max(-6,q.lean*.28)
  q.lag=-3+math.sin(i)
 elseif name=="death" then
  q.pitch=({-18,-5,23,36,51,71,87,92,97})[i]
  q.lag=({3,1,-2,-4,-5,-8,-9,-8,-8})[i]
 elseif name=="ladder" or name=="grip" then
  q.behind=true
  q.lag=math.sin(i*math.pi/8)*3
 end
 return q
end
function T.extra(D,emit)
 local function pose(name,ms,hip,lean,hand,off,elbow,deg,front,rear,lag)
  local q={hip=hip,lean=lean,turn=-.6,elbow=elbow,hand=hand,off=off,deg=deg,depth=.96,
   twist=2,pitch=lean*.25,lag=lag,front=front,rear=rear}
  if name=="grip" then q.depth=.56 end
  emit(name,ms,q)
 end
 for _,w in ipairs({-2,0,2,0}) do
  pose("grip",100,{w,30},-w*3,{-2,-2},{2,-2},{-8,6},-68,{6-w,48,-7},{-8-w,45,25},0)
 end
 pose("brake",40,{-4,36},-9,{-3,28},{14,16},{-14,24},-4,{13,51,0},{-13,47,27},-11)
 pose("brake",40,{-2,34},-4,{1,27},{14,17},{-9,23},6,{11,51,0},{-13,51,0},-8)
 pose("brake",40,{0,31},3,{5,26},{15,18},{-5,22},13,{7,51,0},{-13,51,0},-3)
 pose("interact",60,{-1,31},9,{2,28},{20,18},{-6,23},27,{7,51,0},{-13,51,0},-3)
 pose("interact",60,{2,32},18,{0,29},{29,13},{-6,24},31,{8,51,0},{-13,51,0},-5)
 pose("interact",60,{0,30},6,{4,27},{18,16},{-5,22},19,{7,51,0},{-13,51,0},-3)
end
return T
