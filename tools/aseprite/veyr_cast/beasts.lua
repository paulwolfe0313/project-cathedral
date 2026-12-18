-- Rat and hound studies. Local (zero) ground is one pixel below the paws.
-- Travel, elevation, gather, extension and head height are independent tracks.
return function(D,id,family)
 local p,add,mid,axis,line,put,stroke,grid,band,dot=D.p,D.add,D.lerp,D.axis,D.line,D.put,D.stroke,D.grid,D.band,D.dot
 local e,arc,track,oval=D.ease,D.arc,D.track,D.oval
 local sin,cos,pi=math.sin,math.cos,math.pi
 local props={"Objects","Tail","Far paws","Haunches","Back and shoulders","Near paws","Neck","Head","Marks","Shed grit","Pivots"}
 local dog=family=="DOG"
 local cur,mastiff,tracker,lurcher=id=="cur",id=="mastiff",id=="tracker",id=="lurcher"
 local granary,quarry,rafter,mother=id=="granary",id=="quarry",id=="rafter",id=="mother"
 -- Body x / jump / hind compression / spine length / head relative to shoulder.
 local keys={
 cur={{1,0,0,0,0,12},{4,1,0,0,0,14},{8,0,0,0,0,10},{9,-1,0,0,0,3},{12,1,0,0,0,-8},
      {15,-2,0,3,-1,-5},{18,-6,0,9,-4,1},{19,-6,0,9,-4,2},{20,4,2,3,3,-3},
      {21,27,9,0,8,-1},{22,53,12,0,9,1},{23,82,7,0,9,2},{24,103,1,3,7,2},{25,109,0,5,5,2},
      {27,116,0,7,1,3},{28,116,0,3,0,1},{29,110,0,1,0,-6},{30,89,0,1,0,-5},{31,53,0,0,0,-5},{32,17,0,0,0,1}},
 mastiff={{1,0,0,0,0,-4},{4,0,0,1,0,-3},{8,0,0,0,0,-4},{11,0,0,0,0,-9},{14,-2,0,3,-2,-5},
      {18,-5,0,8,-4,5},{19,-4,0,8,-4,5},{20,6,0,4,4,6},{21,21,2,1,5,6},{22,40,0,3,-2,5},
      {23,62,1,2,5,5},{24,81,1,0,5,6},{25,93,0,1,2,6},{26,102,0,2,0,5},{28,108,0,6,-3,4},
      {29,107,0,4,0,2},{30,96,0,2,0,-3},{31,63,0,0,0,-4},{32,19,0,1,0,-3}},
 tracker={{1,0,0,0,0,13},{4,2,0,0,0,14},{6,0,0,1,0,11},{8,2,0,0,0,14},{10,3,0,0,0,6},
      {12,1,0,0,0,-6},{14,-1,0,2,-3,-2},{17,-3,0,5,-4,-3},{19,0,0,6,-3,-3},{20,7,1,2,3,-4},
      {21,24,4,1,5,-6},{22,45,2,0,7,-4},{23,52,0,3,7,1},{24,55,0,5,5,2},{26,55,0,4,1,3},
      {28,50,0,2,1,-1},{30,36,0,0,-1,-4},{32,7,0,1,0,9}},
 lurcher={{1,0,0,0,0,-8},{5,1,0,1,0,-7},{9,0,0,0,0,-8},{11,0,0,0,0,-11},
      {14,-3,0,3,0,-9},{17,-8,0,12,-4,-7},{19,-5,0,13,-4,-10},{20,6,12,3,4,-9},
      {21,33,27,0,5,-7},{22,61,39,0,7,-4},{23,92,38,0,9,1},{24,117,23,0,6,3},
      {25,139,3,1,2,6},{26,148,0,8,0,5},{27,152,0,10,-1,3},{28,151,0,10,0,2},
      {29,146,0,8,0,-2},{30,129,1,1,0,-7},{31,82,0,0,0,-7},{32,26,1,3,0,-4}},
 granary={{1,0,0,0,0,1},{4,2,0,0,0,2},{8,0,0,1,0,1},{10,-1,0,0,0,-4},{13,0,0,0,0,-3},
      {16,-3,0,2,-3,-2},{19,-6,0,3,-4,-1},{20,2,1,0,1,-2},{21,11,4,0,3,-2},{22,20,0,1,1,1},
      {23,34,5,0,4,-3},{24,44,1,0,5,-1},{25,47,0,1,1,1},{28,47,0,1,0,2},{30,40,0,0,0,-2},{32,12,0,0,0,-1}},
 quarry={{1,-14,0,0,0,0},{7,-12,0,0,0,0},{10,-10,0,0,0,-2},{14,-3,0,0,0,-5},{19,-8,0,3,-4,-2},
      {20,2,0,1,2,0},{21,19,3,0,5,0},{22,38,3,0,6,1},{23,61,0,2,4,1},{24,70,0,3,2,3},{27,70,0,2,1,2},
      {29,65,0,0,0,-2},{31,30,0,0,0,-1},{32,0,0,0,0,0}},
 rafter={{1,77,94,0,0,-2},{8,77,94,0,0,-1},{12,77,93,0,0,1},{18,77,92,1,0,3},{19,77,91,1,0,2},
      {20,77,81,0,3,1},{21,77,57,0,2,1},{22,77,25,0,3,1},{23,77,0,3,2,1},{24,77,0,3,-2,0},
      {25,76,0,1,0,-2},{29,87,1,0,0,0},{31,102,0,1,0,-2},{32,103,0,0,0,-6}},
 mother={{1,0,0,0,0,3},{7,1,0,0,0,3},{10,0,0,1,-1,-3},{13,-1,0,1,-4,-5},{16,-5,0,2,-6,-2},
      {18,-3,0,3,-3,-1},{19,-3,0,3,-3,-1},{21,13,2,1,3,1},{22,35,0,2,4,2},{23,54,2,0,4,0},
      {24,64,0,3,2,3},{26,68,0,2,0,2},{29,67,0,1,0,-2},{31,34,1,0,0,-1},{32,12,0,0,0,0}}
 }
 local furs={cur="#abccdef",mastiff="#x011234",tracker="#zabccde",lurcher="#hijklm",granary="#abccde",quarry="#hijkllm",rafter="#x01234",mother="#ijklmnn"}
 local darks={cur="#zabbc",mastiff="#x0012",tracker="#zabbc",lurcher="#hijk",granary="#zabc",quarry="#xijjk",rafter="#x012",mother="#hijk"}
 local fur,dark=furs[id],darks[id]
 local function objects(f,w)
  if granary or tracker then
   D.cart(-48,0,true)
   if granary then
    for i=1,19 do
     local x=(i*13)%56-21
     local v=p(x+(x>5 and w or 0),-((i*7)%5)+1)
     line(v,add(v,1,i%2),i%2==0 and "E" or "n")
    end
   end
  elseif quarry then
   for j=0,2 do
    line(p(-63,-6-j*11),p(-37+j*6,-6-j*11),"3")
    stroke(p(-54,-7-j*11),p(-39+j*7,-7-j*11),6,6,"#0123456")
   end
   stroke(p(-25,-29),p(5,-23),6,5,"#0123456")
   for j=0,2 do
    arc({p(-55,-11-j*11),p(-51,-10-j*11),p(-48,-5-j*11),p(-50,-2-j*11)},"2")
    arc({p(-56,-9-j*11),p(-55,-5-j*11),p(-40+j*7,-4-j*11)},"3")
   end
   arc({p(-18,-34),p(-15,-30),p(-20,-27),p(-18,-25)},"1")
   for j=1,8 do
    local t=e(f,10+j,19+j)-e(f,27,32)
    stroke(p(j*2-4+j*t,-2),p(j*2-3+j*t,-2),1+j%3,2,"#12356")
   end
  elseif rafter then
   D.plank(p(5,-112),p(126,-112),7)
   stroke(p(11,-77),p(45,-106),4,5,"#abccde")
   D.rope(p(72,-119),p(85,-115),14,"f")
   for j=1,7 do
    local t=(f-10-j)/6
    if t>=0 and t<=1 then put(p(76+(j*7)%11,-98+96*t*t),"m") end
   end
  elseif mother then
   local t=e(f,13,18)-e(f,29,32)
   D.sack(p(-17-26*t,-6*t),-12-72*t)
   for i=1,8 do put(p(-1-i*t*5,i%3),"g") end
  elseif cur then
   local z=p(31+e(f,3,5)*2,-3)
   oval(z,10,2,"#") oval(z,8,2,"3") oval(add(z,0,-2),10,2,"#")
   oval(add(z,0,-2),9,1,"6") oval(add(z,0,-3),7,1,"b")
   put(add(z,-2,-4),"f") put(add(z,6,-2),"9")
  elseif mastiff then
   stroke(p(-55,-2),p(-55,-38),5,5,"#accded",true)
   line(p(-58,-37),p(-58,-9),"e")
   for _,y in ipairs({-35,-33,-7,-5}) do line(p(-60,y),p(-50,y),"2") end
   D.ring(p(-50,-24),4,"6")
   D.rope(p(-50,-21),p(-32,-2),7,"e")
  end
 end
 return props,function(f,save)
  local x,h,c,s,t=track(f,keys[id])
  -- A new demonstration resets on the cut to the next work loop. Animals
  -- replant under their centre of mass instead of sliding back to the origin.
  if f>28 and not rafter then x=track(28,keys[id])+(dog and 2 or 1)*e(f,28,30) t=math.min(t,-2) end
  local q=D.profile(f)
  local jaw=e(f,18,21)-e(f,22,24)
  local resting=e(f,7,12)-e(f,30,32)
  local height=dog and (lurcher and 25 or mastiff and 22 or 18) or (mother and 10 or quarry and 8 or 6)
  local len=dog and (mastiff and 16 or lurcher and 15 or 12) or (mother and 12 or quarry and 9 or 7)
  local wide=dog and (mastiff and 9 or 6) or (mother and 7 or quarry and 5 or 4)
  local press=math.sin(f*.77)
  local anchor=p(x,-h-height)
  local spin=rafter and (1-e(f,20,23)) or 0
  local turn=tracker and (e(f,11,15)-e(f,15,19)) or mother and (e(f,8,15)-e(f,15,19)) or 0
  local a=axis(anchor,spin*62)
  local hip=a(-len-s*.5+turn*5,c)
  local neck
  local lift=math.max(0,t)*.22
  neck=a(len+s*.55-turn*6,c*.55+lift+(dog and press*.6 or 0))
  local rib=mid(hip,neck,.66)
  local waist=add(mid(hip,neck,.32),0,lurcher and -3 or -1)
  local skull=add(neck,(dog and (mastiff and 11 or 10) or 6)-turn*5+jaw*2,t+press*.65)
  skull[2]=math.min(skull[2],dog and (cur and -11 or -9) or -5)
  local headtilt=(dog and t*1.9 or t*.5)+spin*32-jaw*9
  objects(f,q.exhale)
  if not rafter or f>=21 then D.shade(x,len*2+4) end
  save(1)
  -- Balance through propulsion and braking. The climber hooks its tail over the joist.
  local last=hip
  for j=1,24 do
   local u=j/24
   local reach=dog and (mastiff and 21 or 26) or (mother and 31 or 29)
   local sx=-reach*u
   local lift=dog and (7*sin(u*3.2)-10*resting*u+sin(f*.74+u*2)*u*7+4) or (height*u+sin(u*7+f*.35)*2-3)
   if rafter then
    sx=sx+spin*math.sin(u*4.7)*12
    lift=lift-spin*((18+e(f,11,17)*11)*sin(u*3.7)+12*u)
   end
   local v=add(hip,sx,math.min(-hip[2]-1,lift))
   if dog and j<18 then stroke(last,v,3-2*u,3-2*u,dark)
   else line(add(last,0,1),add(v,0,1),"#") line(last,v,dog and "c" or rafter and "3" or "r") end
   last=v
  end
  save(2)
  local function legs(near)
   local sign=near and 1 or -1
   local kick=(mastiff and .15 or 1)*(e(f,19,21)-e(f,23,25))
   local brake=e(f,23,25)-e(f,28,30)
   local displace=math.max(0,x)
   local walk=displace>0 and (f>=29 or mastiff and f>=20 and f<24)
   local stride=walk and sin(displace*.15)*sign or 0
   local tone=near and fur or dark
   for j=1,2 do
    local rear=j==1
    local top=rear and hip or neck
    local side=rear and -1 or 1
    local spread=tracker and turn*8 or 0
    local lead=side*(2+kick*(dog and 13 or 5)+spread+stride*7)+sign*(dog and 4 or 2)+brake*(dog and 6 or 3)
    local ankle=p(top[1]+lead,-h-2-math.max(0,-stride*side)*5-kick*(dog and 8 or 3))
    if spin>0 then ankle=mid(ankle,p(top[1]+(rear and -3 or 5)+sign*3,-105+94-h),spin) end
    if lurcher and near and not rear and f>=13 and f<=16 then ankle=add(ankle,3*(16-f),-2*(16-f)) end
    local knee=add(mid(top,ankle,.46),side*(dog and -4 or -2),rear and -1 or 1)
    local hock=add(mid(knee,ankle,.55),rear and (dog and -5 or -2) or -1,0)
    local r=dog and (mastiff and 4.3 or 3) or 1.7
    stroke(top,knee,rear and wide*.9 or r*1.3,r,tone,true)
    stroke(knee,hock,r,r*.8,tone)
    stroke(hock,ankle,r*.8,r*.62,tone)
    if spin<.5 then
     stroke(ankle,add(ankle,dog and 4 or 2,0),r*.78,r*.65,near and (dog and "#hijklm" or "#bde") or dark)
     put(add(ankle,dog and 3 or 1,-1),near and "l" or "3")
     line(add(ankle,-1,1),add(ankle,dog and 5 or 2,1),"#")
    else line(ankle,add(ankle,2,-3),"k") end
   end
  end
  legs(false) save(3)
  stroke(hip,waist,wide+1,lurcher and 4 or wide,fur,true)
  stroke(waist,rib,lurcher and 4 or wide,wide+1,fur)
  save(4)
  stroke(rib,neck,wide+1,wide+(quarry and 3 or 0),fur,true)
  local crest=add(mid(hip,neck,.42),0,-wide-(mother and 4 or 1)-turn*2)
  stroke(add(hip,0,-wide*.5),crest,wide*.5,2,fur)
  stroke(crest,add(neck,-1,-wide*.55),2,wide*.5,fur)
  for j=1,5 do
   local at=add(mid(hip,neck,.28+.12*j),0,-2)
   line(at,add(at,-1,2+(j%3)),j%2==0 and dark:sub(-1) or fur:sub(-2,-2))
  end
  save(5)
  legs(true) save(6)
  stroke(neck,skull,wide+(mastiff and 2 or 0),wide*.82,fur,true)
  if dog then
   local mane=add(skull,-3,2)
   stroke(mane,add(neck,4,3),wide*.7,wide*.68,mastiff and "#12345" or "#hijklm")
   -- Long muscle groups bridge the near stifle and withers. Break the
   -- continuous highlight with a saddle, ribs and short changes of hair.
   local thigh=add(hip,2,3)
   local withers=add(neck,-2,-2)
   stroke(thigh,waist,wide*.64,wide*.60,fur:sub(2),true)
   stroke(waist,withers,lurcher and 3 or wide*.7,wide*.73,fur:sub(2),true)
   for j=1,8 do
    local v=add(mid(hip,withers,j/9),0,-2)
    line(v,add(v,-1,j%4),j%3==1 and dark:sub(-1) or fur:sub(-2,-2))
    if j%2==0 then line(add(v,0,2),add(v,2,4),dark:sub(-1)) end
   end
  else
   stroke(add(hip,1,-1),crest,wide*.69,1.9,fur:sub(2),true)
   stroke(crest,add(neck,-1,-1),1.9,wide*.7,fur:sub(2),true)
   stroke(hip,neck,wide*.53,wide*.6,fur:sub(2),true)
   if mother then
    for j=1,4 do local z=add(mid(hip,neck,j/5),0,4) line(z,add(z,1,-5),"j") end
   end
  end
  save(7)
  local head=axis(skull,headtilt)
  local nape=not dog and 6 or mastiff and 8 or lurcher and 10 or 11
  local muzzle=head(nape,1)
  if dog then
   local lower=axis(head(0,2),18*jaw+headtilt)
   stroke(lower(0,0),lower(nape,2),3,2,"#hijkll")
   if jaw>.1 then line(head(2,2),lower(nape-1,0),"L") line(lower(nape-2,1),lower(nape-2,-1),"n") end
   if mastiff then
    q.K.grid(skull,{
     "..#######.....",
     ".#3234433#....",
     "#152121124##..",
     "#2520112F#15#.",
     "#131x031#x023#",
     ".#241x2234251#",
     ".#221#0kml0##.",
     "..#2110ikib#..",
     "...#1#xhihi#..",
     "....#..###...."},headtilt,1.32)
    stroke(head(0,-3),head(-6,3),4,2,"#x01234")
   else
    local brown=cur or tracker
    q.K.grid(skull,brown and {
     "..##....##.....",
     "..#d#####e#....",
     "..#feceefe#....",
     ".#edbcdddb##...",
     ".#eecabcg#ac#..",
     ".#eddcb#x#cdd##",
     "..#dgeddclllj0#",
     "..#deecbijlh#x#",
     "...#cdbah###...",
     "....##ab#......"} or {
     "...##..###.....",
     "...#l##lm#.....",
     "..#mnklmn#.....",
     ".#lljiikli##...",
     ".#lkihlF#ilk#..",
     ".#jkih###mkkl##",
     "..#jkkimnnmli0#",
     "..#ijjkkjinm#x#",
     "...#jkihh###...",
     "....####......."},headtilt,1.08)
    if tracker then
     stroke(head(-4,-3),head(-6,6-turn*3),4,3,"#zabccde",true)
     line(head(-6,-4),head(-7,4),"d")
    else
     local ear=head(-7+resting*4,-5-resting*3)
     stroke(head(-3,-2),ear,3,1.1,fur)
     line(head(-4,-3),add(ear,0,2),"i")
    end
   end
   stroke(head(3,1),muzzle,3,2,mastiff and "#1235" or "#ijklm")
   line(head(4,1),muzzle,"k")
   dot(muzzle,2,"#") put(add(muzzle,0,-1),"5")
   if jaw>.3 then line(head(6,2),head(6,4),"9") end
  else
   local h=mother and 1.3 or quarry and 1.16 or 1
   q.K.grid(skull,rafter and {
    ".###......","#321#.....","#4321##...",".#120111#.","#21#L#132#","#121##211#",".#111111#.","..#####..."}
    or mother and {
    ".###......","#mti#.....","#npkj##...",".#nnmmmj#.","#mlkL#llk#","#lkijjlln#",".#kjillj#.","..#####..."}
    or {
    ".###......","#esa#.....","#fodb##...",".#eeddee#.","#dc#G#cdf#","#ddbcdeec#",".#ccbdde#.","..#####..."},headtilt,h)
   line(head(4,-1),muzzle,mother and "n" or quarry and "l" or "c")
   put(muzzle,"s") put(head(4,2),"#")
   if granary then put(head(-2,-4),"#") put(head(-2,-3),"f") end
   if quarry then line(head(-1,-3),head(2,2),"n") end
   if jaw>0 then line(head(2,2),head(5,2+2*jaw),"r") line(head(5,1),head(5,3),"n") end
   line(head(3,1),head(10,-1+press),"l")
  end
  save(8)
  if mastiff or tracker or lurcher then
   local a,b=add(skull,-2,5),add(neck,2,-wide)
   stroke(a,b,mastiff and 3 or 2,mastiff and 3 or 2,lurcher and "#HIJKL" or "#abcde")
   if mastiff then
    for j=0,4 do local z=mid(a,b,j/4) dot(z,2,"1") put(z,"8") put(add(z,1,0),"C") end
    stroke(add(neck,-3,0),add(neck,4,7),6,4,"#abcde")
    line(add(neck,-4,-4),add(neck,4,4),"C") put(add(neck,-4,-4),"G")
   elseif tracker then
    D.ring(a,2,"D") D.rope(a,add(a,-10,math.min(11,-a[2]-2)),2,"d")
   else
    local tip=add(neck,-20,-9+q.lag*3)
    stroke(b,tip,3,2,"#HIJKLM")
    line(b,add(tip,-4,-1),"J")
    D.ring(b,2,"F")
   end
  end
  save(9)
  if f>=23 and f<30 then D.sparks(f-23,x+len,0,5,11) end
  if lurcher and f>=13 and f<=18 then D.sparks(f-13,17,0,2,6) end
  save(10)
  return p(x,-h),skull,muzzle,last,hip,neck
 end
end
