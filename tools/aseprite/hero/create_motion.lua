-- Construct a NEW editable set from the approved idle. Never called by export.
local root=assert(app.params.root)
local path=root.."/tools/aseprite/hero/"
local arts=app.params.arts=="1"
local vial=app.params.vial=="1" and dofile(path.."amber.lua")
local out=assert(app.params.dest)..(arts and "/blade_forms.aseprite" or vial and "/amber_vial.aseprite" or "/motion_56.aseprite")
assert(not app.fs.isFile(out),"Refusing to overwrite "..out)
local D=dofile(path.."pixel.lua")
local P=dofile(path.."layout.lua")
local trial=app.params.trial=="1" and dofile(path.."trial_motion.lua")
local lot=app.params.intake=="1" and dofile(path.."lot_47.lua")
local count=app.params.count=="1" and dofile(path.."second_count.lua")
assert(not count or lot,"Count uses the Intake stack")
assert(not lot or trial,"The Intake uses the 367 ms campaign rig")
local base=count and "intake/"..app.fs.fileName(out) or "wanderer_56.aseprite"
local s=assert(app.open(root.."/art_source/characters/soldier/"..base))
assert((count or #s.frames==6) and s.width==192 and s.height==160)
local p,add,mid,axis,put,grid,line,dot=D.p,D.add,D.lerp,D.axis,D.put,D.grid,D.line,D.dot
local stroke,band=D.stroke,D.band
D.paper(192,160,96,48)
local layers={}
local function scan(group)
 for _,l in ipairs(group.layers) do
  layers[l.name]=l
  if l.isGroup then scan(l) end
 end
end
scan(s)
local function extra(key,peer,visible)
 if count and layers[key] then return end
 local l=s:newLayer()
 l.name=key
 l.parent=layers[peer].parent
 l.isVisible=visible or false
 layers[key]=l
end
for i=1,(trial and 5 or 4) do
 extra("weapon_"..i.."_far","cloak_0_back",i==1)
 extra("Tip"..i,"Sockets",true)
end
extra("weapon_4_knife","weapon_1_levy_sword")
if trial then extra("weapon_5_tine","weapon_1_levy_sword") end
extra("Sockets2","Sockets",true)
extra("Sockets3","Sockets",true)
extra("body_0_flask","off_1_buckler",true)
for i=1,2 do extra("off_"..i.."_far","cloak_0_back") end
if count then count.layers(extra) elseif lot then lot.layers(extra,layers) end
-- Keep the back plane enabled even if the empty cloak itself is hidden.
layers.cloak_0_back.parent.isVisible=true
local weapon={"weapon_1_levy_sword","weapon_2_sentinels_edge","weapon_3_vesper","weapon_4_knife","weapon_5_tine"}
local head={"head_0_head","head_1_sallet","head_2_vault"}
local off={"off_1_buckler","off_2_votive_shield"}
local grip={"arms_0_front_hand","arms_1_gauntlet","arms_2_gauntlet"}
local f=1
local clipFloor=false
local function save(key)
 if clipFloor and not key:match("Sockets") and key~="Anatomy_reference" then
  D.im:clear(Rectangle(0,104,192,56))
 end
 D.save(s,assert(layers[key],key),f)
end
local function panel(key,src,dest,angle,sx,sy,shift,other)
 D.clear()
 D.panel(layers[key]:cel(1),src,dest,angle,sx,sy,shift)
 save(other or key)
end
local function guide(q)
 local j=q.j
 local depths={}
 local used={}
 for i,a in ipairs(j) do
  local id=a[1]+a[2]*192
  local plane=(used[id] or 0)+1
  used[id]=plane
  depths[plane]=depths[plane] or {}
  depths[plane][i]=a
 end
 for i,group in ipairs(depths) do
  D.clear()
  for k,a in pairs(group) do put(a,P.marker(k)) end
  save(i==1 and "Sockets" or "Sockets"..i)
 end
 D.clear()
 for _,pair in ipairs{{1,2},{2,3},{3,4},{4,5},{5,6},{2,7},{7,8},{8,9},{9,10},
  {2,11},{11,12},{12,13},{13,15},{15,17},{16,18},{14,16},{12,14}} do
  line(j[pair[1]],j[pair[2]],"T")
 end
 save("Anatomy_reference")
end
local function badge(a,tier,near)
 local tiles={
  {"..####.",".#mnlk#","#lmlkj#","#jlkij#",".#hhih#","..####"},
  {"..####.",".#6874#","#67354#","#53423#",".#4352#","..####"},
  {"..####.",".#FGE3#","#D8564#","#C534D#",".#D3E2#","..####"}}
 if near then grid(add(a,-3,-3),tiles[tier+1])
 else
  dot(a,3,"#") dot(a,2,tier==0 and "i" or "2")
  line(add(a,-1,-2),add(a,1,-2),tier==0 and "k" or "5")
  put(add(a,1,-1),tier==2 and "D" or "3")
 end
end
local function leg(q,near)
 local foot=near and q.front or q.rear
 local ankle={foot[1],foot[2]}
 local hip=axis(q.hip,q.tuck and q.lean or 0)(near and q.twist or -q.twist,0)
 local dx,dy=ankle[1]-hip[1],ankle[2]-hip[2]
 local len=math.max(1,math.sqrt(dx*dx+dy*dy))
 local bend=math.sqrt(math.max(1,12.1^2-len^2/4))
 local knee=(near and q.frontK or (not near and q.rearK))
 if not knee then
  if q.name=="death" and q.hip[2]>=42 then
   knee=p(near and q.hip[1]+(q.lean>65 and -9 or 9) or q.hip[1]-6,near and 43 or 51)
  else
   knee=add(mid(hip,ankle,.5),dy*bend/len,-dx*bend/len)
  end
 end
 local shoe=axis(ankle,foot[3])
 local toe=shoe(2,4)
 if clipFloor then toe[2]=math.min(toe[2],55) end
 local marker=near and 14 or 13
 q.j[marker],q.j[marker+2],q.j[marker+4]=knee,ankle,toe
 local side=near and "_front_" or "_rear_"
 for tier=0,2 do
  local steel=tier>0
  local rim=tier==2 and (near and "E" or "C") or (near and "6" or "3")
  local dark=near and "#012234" or "#x0112"
  local mail=near and "#0123457" or "#x01234"
  D.clear()
  stroke(hip,knee,near and 5.5 or 4.5,3.48,steel and mail or dark,true)
  if steel then
   band(hip,knee,.37,3.5,"1")
   band(hip,knee,.46,3.3,rim)
   line(add(mid(hip,knee,.55),-1,0),add(mid(hip,knee,.84),-1,0),near and "6" or "3")
  end
  stroke(knee,mid(knee,ankle,.63),3.45,2.9,dark,true)
  if steel then badge(knee,tier,near)
  else
   line(add(knee,-2,-1),add(knee,1,-2),near and "4" or "2")
   line(add(knee,-2,1),add(knee,1,0),near and "2" or "0")
  end
  save("legs_"..tier..side.."leg")
  D.clear()
  local boot=steel and mail or (near and "#abcdde" or "#aabbcd")
  stroke(mid(knee,ankle,.31),ankle,3.93,2.94,boot,true)
  band(knee,ankle,.34,3.48,"#")
  band(knee,ankle,.42,3.25,steel and rim or (near and "e" or "c"))
  band(knee,ankle,.68,2.45,steel and "2" or "b")
  stroke(shoe(-1,1),shoe(6,2),3.27,2.21,boot)
  line(shoe(-3,4),shoe(7,4),"#")
  line(shoe(-2,3),shoe(6,3),steel and "1" or "a")
  line(shoe(3,0),shoe(6,1),steel and rim or (near and "e" or "c"))
  if steel then line(shoe(1,-1),shoe(3,2),tier==2 and "C" or "3") end
  save("boots_"..tier..side.."boot")
 end
end
local function arm(q,near)
 local j=q.j
 local shoulder,elbow,hand=table.unpack(near and {j[7],j[8],j[10]} or {j[3],j[4],j[6]})
 local wrist=mid(elbow,hand,.74)
 j[near and 9 or 5]=wrist
 local side=near and "_front_" or "_rear_"
 for tier=0,2 do
  local rim=tier==2 and (near and "F" or "D") or (near and "7" or "4")
  local mail=near and "#01234568" or "#x01234"
  local ramp=tier>0 and mail or (near and "#hijklm" or "#hhijk")
  D.clear()
  stroke(shoulder,elbow,4.25,3.5,ramp,true)
  band(shoulder,elbow,.7,3,"a")
  band(shoulder,elbow,.79,2.9,tier==0 and (near and "e" or "c") or rim)
  stroke(elbow,hand,3.6,2.5,ramp,true)
  band(elbow,hand,.67,2.4,tier==0 and "i" or "1")
  band(elbow,hand,.56,2.4,tier==0 and (near and "m" or "j") or rim)
  if tier>0 then
   local a=add(shoulder,0,-1)
   stroke(add(a,-1,0),add(a,1,0),tier==2 and 5.6 or 5,4.86,mail)
   line(add(a,-4,0),add(a,0,2),"1")
   line(add(a,0,2),add(a,4,0),"1")
   line(add(a,-4,1),add(a,0,3),rim)
   line(add(a,0,3),add(a,4,1),near and "4" or "2")
   line(add(a,-2,-3),add(a,2,-3),rim)
   put(add(a,-3,-2),near and "9" or "4")
   if tier==2 then
    line(add(a,-4,-2),add(a,-4,1),"D")
    put(add(a,0,2),"G") put(add(a,0,-4),"E")
    line(add(a,0,-2),add(a,0,0),"4")
   end
  else
   line(add(shoulder,-2,-2),add(shoulder,1,-3),near and "n" or "k")
  end
  if tier==0 and near then
   band(shoulder,elbow,.42,2.78,"i")
   band(shoulder,elbow,.51,2.81,"k")
   band(elbow,hand,.28,2.6,"h")
   band(elbow,hand,.38,2.7,"l")
  end
  if trial and near then trial.rim(D,q,tier,shoulder) end
  save("arms_"..tier..side.."arm")
  D.clear()
  if near then
   local a=add(hand,-3,-3)
   grid(a,({
    {"..###.","##klka#","#ikmls#","#hjqor#",".#bap#.","..###."},
    {"..###.",".#5684#","#46324#","#14232#",".#123#","..###."},
    {"..#C##",".#E785#","#5633D#","#14342#",".#D1C#","..###."}})[tier+1])
  else
   dot(hand,3,"#") dot(hand,2,tier==0 and "p" or "2")
   line(add(hand,-1,-1),add(hand,1,-2),tier==0 and "s" or rim)
   put(add(hand,1,0),tier==0 and "r" or "4")
  end
  save(near and grip[tier+1] or "arms_"..tier.."_rear_hand")
 end
end
local function trunk(q)
 local j=q.j
 local torso=axis(q.hip,q.lean)
 local fold=q.tuck and .72 or 1
 local turn=q.turn
 local rear=turn>.46 or q.back
 local function at(x,y) return torso(x,(y-29)*fold) end
 j[12]=at(0,24)
 j[11]=at(-turn*3,15)
 j[3],j[7]=at(-turn*5,12),at(turn*5,12)
 j[2]=at(1,8)
 j[1]=add(at(q.back and 0 or 3,4),0,q.head_y or 0)
 if q.head then j[1]=q.head end
 if q.nape then j[2]=q.nape end
 if q.shoulder then j[7]=q.shoulder end
 j[8],j[10]=q.elbow,q.hand
 j[6]=q.off or add(j[3],8,7)
 local m=mid(j[3],j[6],.5)
 local arc=math.min(7,math.max(1,10-math.sqrt((m[1]-j[3][1])^2+(m[2]-j[3][2])^2)))
 j[4]=q.offElbow or add(m,j[6][1]>j[3][1] and -2 or -arc,arc)
 j[19]={0,56}
 local wide=.82+.2*math.abs(turn)
 local pitch=q.pitch or q.lean*.53
 D.clear()
 stroke(j[1],at(0,13),3.1,3.85,"#opqr")
 save("body_0_neck")
 for tier=0,2 do
  local key=head[tier+1]
  if q.crown then
   trial.crown(D,q,tier)
   save(key)
  elseif q.back then
   D.clear()
   local color=tier==0 and "#vwwwy" or "#01234567"
   stroke(add(j[1],-1,0),add(j[1],1,0),tier==2 and 6 or 4.3,4.6,color,true)
   if tier>0 then
    line(add(j[1],-4,2),add(j[1],4,2),tier==2 and "E" or "4")
    line(add(j[1],0,-4),add(j[1],0,1),tier==2 and "D" or "3")
   end
   save(key)
  else
   local sx=turn>.55 and .89 or 1
   panel(key,{4,4},j[1],pitch,sx,1)
   if tier==0 then panel("head_0_hair",{4,4},j[1],pitch,sx,1) end
  end
 end
 -- The sternum and strap travel across the ribs. When the shoulder crosses
 -- centre, replace the breastplate entirely with its scapular panel.
 local function drape(row)
  if row>19 then return q.lag*(row-19)/22 end
  return 0
 end
 local function seam(row) return -(turn+1)*(2.1-row*.09) end
 local function cloth(key,w,warp)
  panel(key,{0,15},at(0,15),q.lean,w,fold,warp)
 end
 if q.shell then
  trial.shell(D,q,save)
 elseif rear then
  for tier,key in ipairs{"chest_0_clothing","chest_1_mail","chest_2_underplate"} do
   D.clear()
   local mat=tier==1 and "#hijkkl" or "#0123456"
   stroke(at(0,13),at(0,25),7.6,6.9,mat,true)
   stroke(at(-4,12),at(4,12),4.8,4.8,mat)
   line(at(-5,13),at(-1,17),tier==1 and "i" or "1")
   line(at(5,13),at(1,17),tier==1 and "h" or "1")
   line(at(-6,10),at(4,23),"a")
   line(at(-5,10),at(5,23),tier==3 and "E" or "d")
   line(at(-4,10),at(6,23),"b")
   put(at(-1,15),"F")
   line(at(0,10),at(0,14),tier==1 and "j" or "4")
   line(at(-5,10),at(4,10),tier==1 and "J" or "6")
   save(key)
  end
 else
  for _,key in ipairs{"chest_0_clothing","chest_1_mail","chest_2_underplate"} do cloth(key,wide,drape) end
  for _,key in ipairs{"chest_0_leather_harness","chest_1_breastplate","chest_1_harness",
   "chest_2_basilica","chest_2_equipment_shadows","chest_2_equipment_highlights"} do
   cloth(key,wide,seam)
  end
 end
 if not q.shell then cloth("chest_0_cowl",wide) end
 local tilt=q.tuck and q.lean or q.lean*.4
 if q.name=="death" then tilt=q.lean end
 panel("body_0_belt",{0,24},j[12],tilt,.94,fold,function(r) return math.max(0,r-3)*q.lag/24 end)
 if trial then
  trial.ribbon(D,q,at)
  save("body_0_tithe_ribbon")
 else
  panel("body_0_tithe_ribbon",{-6,26},at(-6,26),tilt-q.lag*4,1,q.tuck and .65 or 1)
 end
 for _,key in ipairs{"amulet_1_copper_vow","amulet_2_reliquary"} do
  if not rear then panel(key,{5,14},at(-turn*4,14),q.lean,.95,fold) end
 end
 for i,key in ipairs(off) do
  local away=q.back or q.flask or j[6][1]<j[2][1]+1
  panel(key,{15,18},vial and at(-8,18) or j[6],q.tuck and q.lean or -turn*12,away and .62 or .94,1,nil,away and "off_"..i.."_far" or key)
 end
 if vial then
  vial.paint(D,q)
  if trial then trial.vial(D,q) end
  save("body_0_flask")
 elseif q.flask then
  D.clear()
  grid(add(j[6],-2,-6),{"..#E#","..#C#",".#FGD#","#EMLJB#","#DLKIC#",".#CBA#","..###"})
  save("body_0_flask")
 end
end
local function blade(q,i)
 if trial then
  local tip=trial.blade(D,q,i)
  save(q.behind and "weapon_"..i.."_far" or weapon[i])
  D.clear()
  put(tip,P.marker(i))
  save("Tip"..i)
  return
 end
 local origin=q.hand
 local v=axis(origin,q.deg)
 local len=({36,49,57,23})[i]*q.depth
 local extended=q.name=="heavy" and 14 or 0
 if q.name=="rise" or q.name=="plunge" then
  len=(q.name=="rise" and (origin[2]+24) or (101-origin[2]))*q.depth
 elseif q.name=="thrust" or q.name=="return" or q.name=="cross" or q.name=="heavy" or q.name=="air_cut" then
  local reach=({60,73,81,47})[i]+extended
  if q.deg>-40 and q.deg<40 and q.depth>=.9 then
   len=math.min(len+(q.name=="heavy" and 3 or 0),(reach-origin[1])/math.cos(math.rad(q.deg)))
  end
 end
 if not q.tuck and q.name~="plunge" and q.deg>0 and q.deg<180 then
  len=math.min(len,(54-origin[2])/math.sin(math.rad(q.deg)))
 end
 len=math.max(9,math.min(68,len))
 if v(len,0)[1]>94 then len=(94-origin[1])/math.cos(math.rad(q.deg)) end
 local tip=v(len,0)
 D.clear()
 local gilt=i==3
 local r=i==4 and 1.9 or (gilt and 3.35 or (i==2 and 2.96 or 2.25))
 local guard=i==3 and 8 or (i==4 and 3 or 5)
 local a,b=v(4,0),v(len-3,0)
 local bevel=(q.deg>95 or q.deg< -95) and 1 or -1
 stroke(a,b,r,math.max(1.23,r-1),"#123568")
 line(v(4,r*.43*bevel),v(len-2,.83*bevel),gilt and "8" or "7")
 line(a,tip,i==4 and "6" or "4")
 line(v(5,-1*bevel),v(len-3,-.89*bevel),"2")
 line(v(len-5,bevel),tip,"8")
 if len>19 then line(v(8,bevel),v(13,bevel),"9") end
 stroke(v(-6,0),a,1.8,2.02,"#abcde")
 dot(v(-6,0),2,"#") dot(v(-6,0),1,gilt and "E" or "5")
 local metal=gilt and "E" or "6"
 line(v(3,-guard),v(3,guard),"#")
 line(v(4,-guard),v(4,guard),metal)
 line(v(5,-guard+1),v(5,guard-1),gilt and "B" or "3")
 if gilt then
  for _,sign in ipairs{-1,1} do
   line(v(4,guard*sign),v(7,(guard-2)*sign),"D")
   put(v(5,5*sign),"G")
  end
  line(v(5,0),v(10,0),"D")
 end
 dot(v(4,0),1,"C") put(v(4,-1),"G")
 save(q.behind and "weapon_"..i.."_far" or weapon[i])
 D.clear()
 put(tip,P.marker(i))
 save("Tip"..i)
end
local tags={{"idle",1,6}}
local function emit(name,ms,q)
 f=f+1
 s:newEmptyFrame()
 s.frames[f].duration=ms/1000
 if tags[#tags][1]~=name then tags[#tags+1]={name,f,f} end
 tags[#tags][3]=f
 clipFloor=not (name=="plunge" or name=="air_cut" or name=="ladder" or name=="jump" or name=="apex" or name=="fall" or name=="plummet")
 q.name=name
 if trial then q=trial.adjust(D,q,f-tags[#tags][2]+1) end
 q.j={}
 trunk(q)
 leg(q,true)
 leg(q,false)
 arm(q,true)
 arm(q,false)
 if not q.empty_hands then
  for i=1,(trial and 5 or 4) do blade(q,i) end
 end
 if lot then lot.paint(D,P,q,save) end
 if count then count.dress(D,q.j,name,q.idx,save) end
 guide(q)
end
app.transaction(function()
 if count then
  -- Read every previous anchor from the saved masters. Existing pixels,
  -- tags, artist revisions and hidden variants stay intact.
  for _,tag in ipairs(s.tags) do
   local start=tag.fromFrame.frameNumber
   for index=start,tag.toFrame.frameNumber do
    f=index
    count.dress(D,count.read(layers,f),tag.name,f-start+1,save)
   end
  end
  if not arts and not vial then
   f=#s.frames
   local last=s.tags[#s.tags]
   local lastIndex=f
   count.extra(D,emit)
   last.toFrame=s.frames[lastIndex]
   for i=2,#tags do
    local row=tags[i]
    local tag=s:newTag(row[2],row[3])
    tag.name=row[1]
    tag.repeats=1
   end
  end
  return
 end
 for i=1,6 do
  f=i
  local x,y=P.point(56,10,i)
  if trial then
   -- Keep the approved breathing cycle and ease the resting point by
   -- the same pixels as the wrist. Do not touch the original idle.
   for j=1,3 do
    s:deleteCel(layers[weapon[j]]:cel(i))
   end
   for j=1,5 do blade({name="idle",hand={x-96,y-48},deg=17,depth=1,idx=i},j) end
   if lot and not arts and not vial then
    lot.idle(D,P,i,save)
   end
  else
   blade({hand={x-96,y-48},deg=17,depth=1},4)
  end
 end
 if arts then dofile(path.."forms.lua")(D,emit) elseif vial then vial.draw(D,emit) else dofile(path.."poses.lua")(D,emit) end
 if trial and not vial and not arts then trial.extra(D,emit) end
 if lot and not vial and not arts then lot.extra(D,emit) end
 s:deleteTag(s.tags[1])
 if vial or arts then
  for i=1,6 do s:deleteFrame(1) end
  table.remove(tags,1)
  for _,row in ipairs(tags) do row[2]=row[2]-6 row[3]=row[3]-6 end
 end
 local loops={idle=true,step=true,walk=true,run=true,ladder=true}
 for _,row in ipairs(tags) do
  local tag=s:newTag(row[2],row[3])
  tag.name=row[1]
  tag.repeats=loops[row[1]] and 0 or 1
 end
end)
app.frame=1
s:saveAs(out)
print("MOTION",out,#s.tags,#s.frames)
