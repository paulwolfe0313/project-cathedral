-- The Last Prisoner. Read the Count cels to preserve every foot plant and
-- sleeve socket. Rework only the exposed cloth and human surfaces. Sibling
-- layers of the editable master carry the shadows, palms and moving hardware.
local root, dest = assert(app.params.root), assert(app.params.dest)
local old = root.."/art_source/characters/soldier/count/"
local hero = root.."/tools/aseprite/hero/"
local D=dofile(hero.."pixel.lua")
local P=dofile(hero.."layout.lua")
local C=dofile(hero.."second_count.lua")
local baton=dofile(root.."/tools/aseprite/last_cast/baton.lua")
local beat=dofile(root.."/tools/aseprite/last_hero/beats.lua")
local source=dofile(hero.."palette.lua")
local p,add,put,mid,line,stroke,band,grid=D.p,D.add,D.put,D.lerp,D.line,D.stroke,D.band,D.grid
local function rgb(hex)
 local c=tonumber(hex,16)
 return app.pixelColor.rgba(c>>16,c>>8&255,c&255,255)
end
local function ramp(s)
 local colors={}
 for c in s:gmatch("%x%x%x%x%x%x") do colors[#colors+1]=rgb(c) end
 return colors
end
-- The ivory is cool in occlusion. There are only two small points of
-- old-ivory specular on the collar, one extra on the forward elbow.
local linen=ramp("292538 464155 6c6470 94898a b9b0a3 d8cdb3 f1e2bf")
local tail=ramp("211f30 383849 525365 767587 969195 b0aa9d c3baa6")
local skin=ramp("39202b 683934 9b5945 c78260 e7a579 f8ca9f ffdfb5")
local grey=ramp("292234 52434a 89747a b6a28d e0cba7")
local dyes={}
for i=1,7 do
 local cloth=rgb(source[string.char(i+103)])
 dyes[cloth]={linen[i],tail[i]}
 local tone=rgb(source[string.char(i+110)])
 dyes[tone]={skin[i],skin[math.max(i-1,1)]}
end
for i,k in ipairs({"v","w","y"}) do dyes[rgb(source[k])]={grey[i],grey[i]} end
local function shade(c,back)
 local colors=dyes[c]
 if colors then return colors[back and 2 or 1] end
 return c
end
local out=dest.."/linen.aseprite"
assert(not app.fs.isFile(out),"Use a fresh folder for the next proof")
local sheets={}
for _,stem in ipairs({"motion_56","blade_forms","amber_vial"}) do
 local s=assert(app.open(old..stem..".aseprite"))
 local layers={}
 local function scan(group)
  for _,l in ipairs(group.layers) do
   if l.isGroup then scan(l) else layers[l.name]=l end
  end
 end
 scan(s)
 sheets[stem]={s=s,l=layers}
end
local s=Sprite(192,160,ColorMode.RGB)
D.paper(192,160,96,104)
local layers={}
local order={
 "cloak_0_back","chest_3_back_skirt","weapon_6_far",
 "arms_3_rear_arm","arms_3_rear_hand","arms_3_fingers",
 "legs_3_rear_leg","boots_3_rear_boot","legs_3_front_leg","boots_3_front_boot",
 "body_0_neck","head_3_lot","chest_3_linen","chest_3_frays","chest_3_apron",
 "chest_3_cord","body_0_flask","weapon_6_cudgel",
 "arms_3_front_arm","arms_3_front_hand","arms_3_cuff","body_0_key","body_0_spray",
 "arms_0_rear_arm","arms_0_rear_hand","arms_1_rear_arm","arms_1_rear_hand",
 "arms_2_rear_arm","arms_2_rear_hand","arms_0_front_arm","arms_0_front_hand",
 "arms_1_front_arm","arms_1_gauntlet","arms_2_front_arm","arms_2_gauntlet",
 "Anatomy_reference","Sockets","Sockets2","Sockets3","Tip6"}
for i,key in ipairs(order) do
 local l=i==1 and s.layers[1] or s:newLayer()
 l.name=key
 layers[key]=l
 if i>23 or i==1 then l.isVisible=false end
end
if layers.cloak_0_back:cel(1) then s:deleteCel(layers.cloak_0_back:cel(1)) end
local frame=0
local function save(key,clip)
 if clip then D.im:clear(Rectangle(0,104,192,56)) end
 if D.im:shrinkBounds().width>0 then D.save(s,assert(layers[key]),frame) end
end
local function copy(base,name,follow)
 local cel=base[name] and base[name]:cel(follow)
 if not cel then return false end
 D.clear()
 D.im:drawImage(cel.image,cel.position)
 return true
end
local function read_guide(base,f)
 local j=C.read(base,f)
 for k,a in ipairs(j) do j[k]=add(a,0,-56) end
 return j
end
local function guide(j)
 local used,planes={},{{},{},{}}
 for n,a in ipairs(j) do
  local xy=a[1]+a[2]*192
  used[xy]=(used[xy] or 0)+1
  planes[used[xy]][n]=a
 end
 for i,v in ipairs(planes) do
  D.clear()
  for k,a in pairs(v) do put(a,P.marker(k)) end
  save(i==1 and "Sockets" or "Sockets"..i)
 end
 D.clear()
 for _,pair in ipairs{{1,2},{2,3},{3,4},{4,5},{5,6},{2,7},{7,8},{8,9},{9,10},{2,11},{11,12},{12,13},{13,15},{15,17},{16,18},{14,16},{12,14}} do
  line(j[pair[1]],j[pair[2]],"T")
 end
 save("Anatomy_reference")
end
local function dye(cel,dim)
 for pt in cel:pixels() do
  local c=pt()
  if app.pixelColor.rgbaA(c)>0 then pt(shade(c,dim)) end
 end
end
-- Temple, bags under the eye, bitten lower lip and a rough beard in
-- profile. Leave an unbroken dark outline where the brow meets the nose.
local profiles={{
  "..#######...",
  ".#cbdbdc##..",
  "#acbcbprrr#.",
  "#bdbpprrsr#.",
  "#bcpqsbaos#.",
  ".#bqrscpttu#",
  ".#acphrqrq#.",
  "..#abpqobq#.",
  "...#abcbar#.",
  "....##bca#..",
  "......###..."
 },{
  "..######....",
  ".#cbddcb##..",
  "#abdcbbcrr#.",
  "#bcbpqrsrs#.",
  ".#bppsraqr#.",
  ".#abprrqpsu#",
  "..#abqqrrp#.",
  "...#acqocr#.",
  "....#bcbpr#.",
  ".....#baa#..",
  "......###..."
 },{
  "...######...",
  "..#bcdcb##..",
  ".#abcbrsrr#.",
  "#acbpqcoqst#",
  "#bbqrrrqrsu#",
  ".#bpqrqoqq#.",
  ".#abpqbpcr#.",
  "..#abcbpr#..",
  "...##baa#...",
  ".....###...."
 }}
local ink={["#"]=rgb("14131c"),h=skin[2]}
for i,k in ipairs({"a","b","c","d","e"}) do ink[k]=grey[i] end
for i,k in ipairs({"o","p","q","r","s","t","u"}) do ink[k]=skin[i] end
local function face(j,tag,i)
 local h=j[1]
 local fallen=(tag=="roll" and i>=3 and i<=12) or (tag=="death" and i>4)
 if fallen or tag=="ladder" or tag=="slide" or tag=="plummet" then return end
 local bow=(tag=="hurt" or tag=="rear_hurt" or tag=="brace" or tag=="land" or tag=="take" and i>2 and i<7 or tag=="heavy" and i>=8 and i<=12)
 local high=tag=="rise" or tag=="jump" or tag=="palm" or tag=="drink" and i>=10 and i<=17
 local frame=profiles[bow and 2 or high and 3 or 1]
 D.clear()
 for y,row in ipairs(frame) do for x=1,#row do
  local k=ink[row:sub(x,x)]
  if k then put(add(h,x-6,y-6),k) end
 end end
 if tag=="idle" and i==5 then line(add(h,2,-1),add(h,3,-1),skin[2]) end
end
-- Fold placement is authored against each animation's center of mass.
-- Thread doubles back at the knot. The free end follows about one cel late.
local function cord(j,tag,i)
 local w=j[12]
 local clothRoll={0,0,5,22,60,103,152,172,210,258,321,359,0,0}
 local angle=tag=="roll" and clothRoll[i] or tag=="slide" and i>2 and i<19 and -73 or tag=="death" and i>4 and -72 or 0
 local axis=D.axis(w,angle)
 local lag=0
 if tag=="run" then lag=-4+math.cos(i*.63)
 elseif tag=="walk" or tag=="step" then lag=-1+math.sin(i*.63)
 elseif tag=="cross" or tag=="heavy" then lag=math.sin(i*.53+1)*2
 elseif tag=="brake" or tag=="hurt" then lag=3-i*.55
 elseif tag=="plummet" or tag=="fall" then lag=-3 end
 D.clear()
 line(axis(-6,0),axis(5,1),linen[2])
 line(axis(-6,1),axis(5,2),"b")
 line(axis(-5,2),axis(5,3),"a")
 for x=-5,4,2 do put(axis(x,x<0 and 1 or 2),"e") end
 local a=axis(-1,2)
 local l,r=axis(-3+lag,10),axis(2+lag,8)
 line(a,l,"b") line(axis(-2,3),axis(-4+lag,9),"d")
 line(a,r,"b") line(axis(0,3),axis(3+lag,8),"e")
 put(l,"f") put(r,"f")
 D.dot(a,1,"c") put(axis(-1,1),"g") put(axis(0,2),"f") put(axis(-2,2),"e")
end
local function collar(j,tag,i)
 if tag=="roll" or tag=="slide" or tag=="death" or tag=="ladder" then return end
 local n,w=j[2],j[12]
 local axis=D.axis(n,math.deg(math.atan(n[1]-w[1],w[2]-n[2])))
 -- Open, turned neckline, caught on the far side. One flax mend at the edge.
 line(axis(-4,1),axis(0,6),linen[3])
 line(axis(-3,1),axis(0,5),linen[7])
 line(axis(-1,1),axis(1,4),skin[2])
 line(axis(1,5),axis(3,2),linen[2])
 line(axis(2,5),axis(4,2),linen[5])
 put(axis(3,6),linen[7])
 line(axis(2,7),axis(3,9),linen[4])
 put(axis(3,8),linen[6])
end
local function shoulder(j,tag,i)
 if tag=="roll" or tag=="slide" or tag=="death" or tag=="ladder" then return end
 local a,e=j[7],j[8]
 local u=mid(a,e,.42)
 line(add(a,-2,-2),add(a,0,-3),linen[7])
 line(add(a,-1,-1),add(a,1,-2),linen[5])
 line(add(a,0,-1),add(u,2,0),linen[4])
 put(add(a,-2,1),linen[3]) put(add(a,-1,2),linen[6])
 put(add(u,0,-1),linen[5]) put(add(u,-2,0),linen[7])
end
local function repaint(base,f,j,tag,i,grounded)
 for _,key in ipairs{"arms_3_rear_arm","arms_3_rear_hand","arms_3_fingers",
   "legs_3_rear_leg","boots_3_rear_boot","legs_3_front_leg","boots_3_front_boot","body_0_neck",
   "head_3_lot","chest_3_linen","chest_3_frays","chest_3_apron","chest_3_cord","chest_3_back_skirt",
   "body_0_flask","arms_3_front_arm","arms_3_front_hand","arms_3_cuff","body_0_key","body_0_spray"} do
  if copy(base,key,f) then
   local dim=key:find("rear") or key:find("skirt")
   if key~="body_0_flask" and key~="body_0_spray" and key~="body_0_key" then dye(D.im,dim) end
   if key=="head_3_lot" then face(j,tag,i)
   elseif key=="chest_3_linen" then collar(j,tag,i)
   elseif key=="arms_3_front_arm" then shoulder(j,tag,i)
   elseif key=="chest_3_cord" then cord(j,tag,i)
   elseif key=="chest_3_apron" and tag~="slide" and tag~="roll" and tag~="death" then
    local w=j[12]
    -- Three broken vertical masses. Preserve the lifted hem and slit exactly.
    local bend=j[14][1]-w[1]
    local salt=math.max(-3, math.min(2,math.floor(bend*.17)))
    for y=3,17 do
     local dx=math.floor(y*salt/15)
     for x=-7,8 do
      local q=add(w,x+dx,y)
      local c=D.im:getPixel(q[1]+96,q[2]+104)
      if app.pixelColor.rgbaA(c)>0 and c~=ink["#"] and c~=rgb(source["#"]) then
       if (x==2 and y<12) or (x==-3 and y<8) then put(q,linen[6])
       elseif (x==1 and y>5) or x==-5 and y>3 then put(q,linen[2])
       elseif y>10 and ((x+5)*3+y)%11==1 then put(q,linen[3]) end
      end
     end
    end
   end
   save(key,grounded)
  end
 end
end
local function arms(j,tag,i)
 for tier=0,3 do
  for _,near in ipairs{true,false} do
   local side=near and "_front_" or "_rear_"
   local a,e,h=j[near and 7 or 3],j[near and 8 or 4],j[near and 10 or 6]
   local plate=tier==1 or tier==2
   local base=plate and (near and "#01234568" or "#x01234") or near and "#hijklm" or "#hhiijk"
   local rim=plate and (tier==2 and "E" or "6") or "l"
   D.clear()
   stroke(a,e,4.1,3.15,base,true)
   local roll=mid(e,h,.22)
   stroke(e,h,3.22,2.26,tier==3 and (near and "#opqrsst" or "#oppqr") or base)
   if plate then
    D.dot(a,5,"#") D.dot(a,4,near and "3" or "2")
    line(add(a,-3,-1),add(a,0,-3),rim)
    line(add(a,0,-3),add(a,3,-2),near and "6" or "4")
    line(add(a,-3,1),add(a,2,3),"1")
    put(add(a,-2,-2),"8")
    band(e,h,.47,2.1,rim)
    band(e,h,.59,2.2,"1")
   else
    stroke(mid(a,e,.55),roll,3.68,3.0,base,true)
    band(a,e,.65,2.95,"i")
    band(a,e,.83,2.42,"k")
    band(e,h,.2,2.55,"h")
    band(e,h,.29,2.29,near and "m" or "j")
    put(add(e,1,-2),near and "n" or "j")
    if tier==3 then dye(D.im,not near) if near then shoulder(j,tag,i) end end
   end
   save("arms_"..tier..side.."arm")
   D.clear()
   local rising=tag=="heavy" and i<5 or tag=="charge"
   local rows=plate and (tier==2 and {"..#CE#.","#34786#","#D323D#","#12312#",".#D11#.","..##..."} or
     {"..####.","#35687#","#65353#","#13223#",".#211#.","..##..."}) or
    not near and {"..###..",".#prs#.",".#qqrr#",".#opqr#",".#opp#.","..###.."} or
    rising and {"..###..",".#rtst#","#qsrrp#","#pqqsp#",".#porp#","..###.."} or
     {"..####.","#rsutt#","#ssqrr#","#rprsq#",".#qpo#.","..###.."}
   grid(add(h,-3,-3),rows)
   if tier==3 then dye(D.im,not near) end
   save(near and plate and ("arms_"..tier.."_gauntlet") or ("arms_"..tier..side.."hand"))
  end
 end
end
local function club(j,base,f,tag,i,extra)
 local x,y=0,0
 local h=j[10]
 local side="weapon_6_cudgel"
 local tip
 if extra then
  tip=add(h,20,9-i*.6)
 elseif tag=="take" then
  if i<4 then return end
  local track={{20,-1},{21,-2},{21,-4},{20,-9},{20,7}}
  tip=add(h,table.unpack(track[i-3]))
  -- The thumb rolls over the baton after the grip closes.
  D.clear()
  grid(add(h,-3,-2),{"..####.",".#tsrt#","#rsrrp#","#qrrqo#",".#pop#.","..###.."})
  dye(D.im,false)
  s:deleteCel(layers.arms_3_front_hand:cel(frame))
  save("arms_3_front_hand")
  if i>=5 then
   local a=j[6]
   D.clear()
   local ring=add(a,-1,3)
   D.dot(ring,2,"A") D.dot(ring,1,"E")
   put(ring,"a") put(add(ring,-1,-1),"G")
   for n=-1,1 do
    local endp=add(ring,2*n+(i<=6 and -1 or 0),5+math.abs(n))
    line(add(ring,n,1),endp,n==1 and "C" or "E")
    put(add(endp,1,-1),"D")
   end
   save("body_0_key",true)
  end
 else
  local c=base.Tip6:cel(f)
  if not c then return end
  tip=p(c.position.x-96,c.position.y-104)
  if base.weapon_6_far:cel(f) then side="weapon_6_far" end
 end
 D.clear()
 baton(D,h,tip,math.floor(2*math.sin((i-2)*.7)))
 if tag=="slide" and i>=3 and i<=18 then D.im:clear(Rectangle(0,0,192,81)) end
 if tag~="plunge" and tag~="air_cut" and tip[2]<0 then D.im:clear(Rectangle(0,104,192,56)) end
 save(side)
 D.clear()
 put(tip,P.marker(6))
 save("Tip6")
end
local ranges={}
local function tag_label(name,offset)
 ranges[#ranges+1]={name,offset,frame}
end
local function expose(sheet,tag,i,orig,ms,extra)
 local base=sheet.l
 frame=frame+1
 if frame>1 then s:newEmptyFrame() end
 s.frames[frame].duration=ms
 local j=read_guide(base,orig)
 local compressed=tag=="hurt" or tag=="rear_hurt"
 if extra then beat(D,j,tag,i) end
 local floor=tag~="plunge" and tag~="air_cut" and tag~="plummet"
 if not extra then
  repaint(base,orig,j,tag,i,floor)
 else
  -- Sparse overprint for hands and elbows. Preview the full linen body
  -- in these cels too. All dressed variants keep their existing torsos.
  local omit={"arms_3_front_hand","arms_3_front_arm","arms_3_rear_hand","arms_3_rear_arm","arms_3_cuff"}
  repaint(base,orig,j,tag,i,floor)
  for _,name in ipairs(omit) do
   local c=layers[name]:cel(frame)
   if c then s:deleteCel(c) end
  end
  arms(j,tag,i)
 end
 if not extra or compressed then club(j,base,orig,tag,i,extra) end
 guide(j)
end
local core=sheets.motion_56
local lookup={}
for _,pair in ipairs{{"motion_56",""},{"blade_forms",""},{"amber_vial","vial_"}} do
 local sheet=sheets[pair[1]]
 for _,tag in ipairs(sheet.s.tags) do
  local first,last=tag.fromFrame.frameNumber,tag.toFrame.frameNumber
  local start=frame+1
  local name=tag.name
  if sheet==core then lookup[name]={first,last} end
  for f=first,last do expose(sheet,name,f-first+1,f,sheet.s.frames[f].duration,false) end
  tag_label(pair[2]..name,start)
 end
end
for _,name in ipairs{"cross","return","thrust","charge","heavy","hurt","rear_hurt"} do
 local rear=name=="rear_hurt"
 local hurt=rear or name=="hurt"
 local first,last=table.unpack(lookup[hurt and "hurt" or name])
 local start=frame+1
 for i=1,hurt and 8 or (last-first+1) do
  local f=first+i-1
  if hurt then f=first+({0,0,1,1,2,2,3,3})[i] end
  expose(core,name,i,f,hurt and (i%2==1 and .05 or .049) or core.s.frames[f].duration,true)
 end
 tag_label("bare_"..name,start)
end
-- Create tags only after appending all frames. Aseprite extends a
-- boundary tag when inserting new cels after its last frame.
for _,r in ipairs(ranges) do
 local t=s:newTag(r[2],r[3])
 t.name=r[1]
end
s:saveAs(out)
print("Hero master saved",frame,#s.tags)
s:close()
for k,q in pairs(sheets) do q.s:close() end
-- The same hand wrap, cord, diagonal scar and blunt tip in inventory.
local token=dest.."/baton.aseprite"
assert(not app.fs.isFile(token),"Use a clean staging folder")
s=Sprite(22,22,ColorMode.RGB)
D.paper(22,22,0,0)
D.clear()
baton(D,{7,13},{18,3},2)
s.layers[1].name="Worn ash and leather"
D.save(s,s.layers[1],1)
local scar=s:newLayer()
scar.name="Diagonal nick"
D.clear()
line({14,5},{16,6},rgb("ffde9d"))
D.save(s,scar,1)
frame=1
s:newTag(1,1).name="equipped"
s:saveAs(token)
s:close()
