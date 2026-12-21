-- Every layer at native resolution. Strands, key teeth, the cuff device
-- and the lens catchlight have their own light budget.
return function(D,baton)
 local p,add,mid,put,line,dot,stroke,grid,band=D.p,D.add,D.lerp,D.put,D.line,D.dot,D.stroke,D.grid,D.band
 local sin,cos,pi=math.sin,math.cos,math.pi
 local function pixel(h) local c=tonumber(h,16) return app.pixelColor.rgba(c>>16,c>>8&255,c&255,255) end
 local function ramp(row)
  local colors={}
  for s in row:gmatch("%x%x%x%x%x%x") do colors[#colors+1]=pixel(s) end
  return colors
 end
 local grape=ramp("130f20 20162e 312141 442951 58355f 714470 90668b b289a1 dbaeb1")
 local sable=ramp("100f18 191824 272335 383246 574458 806175")
 local ochre=ramp("22141d 39212a 572e28 83402d b05835 d78349 fabd73")
 local blue=ramp("100f18 161a28 202536 2b354b 394962 526582 758399 aeb0b4")
 local linen=ramp("281927 584048 7c5a55 997369 ab8d74 cbaa84 e5cca2 f5e3bb fff4ce")
 local gold=ramp("261521 56312c 91552e ba7634 e1a450 f5d184 ffe9ba")
 local maskInks={["#"]=grape[1],a=grape[2],b=grape[3],c=grape[4],d=grape[5],e=grape[6],f=grape[7],g=grape[8],h=grape[9],
  z=linen[2],i=linen[3],j=linen[4],k=linen[5],l=linen[6],m=linen[7],n=linen[8],o=linen[9],
  u=gold[3],v=gold[4],w=gold[5],x=gold[6],s=blue[2],t=blue[4],p=blue[8],r=blue[7]}
 local function glyph(origin,rows,palette,mirror)
  for y,row in ipairs(rows) do
   for x=1,#row do
    local k=row:sub(x,x)
    if k~="." then D.put(add(origin,mirror and #row-x or x-1,y-1),assert(palette[k],k)) end
   end
  end
 end
 D.list={}
 for _,set in ipairs({grape,sable,ochre,blue,linen,gold}) do
  for _,ink in ipairs(set) do D.list[#D.list+1]=ink end
 end
 local colors=dofile(app.params.root.."/tools/aseprite/hero/palette.lua")
 for c in ("#0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"):gmatch(".") do
  if colors[c] then D.list[#D.list+1]=pixel(colors[c]) end
 end
 local function leg(q,near)
  local side=near and 1 or -1
  local hip=add(q.h,-2*side,0)
  local base=near and q.near or q.far
  local ankle=add(base,0,-4)
  local k=q.flop
  local dx,dy=ankle[1]-hip[1],ankle[2]-hip[2]
  local length=math.max(1,math.sqrt(dx*dx+dy*dy))
  local bend=math.sqrt(math.max(1,(q.mask and 12.3 or 11.7)^2-(length/2)^2))
  local joint=add(mid(hip,ankle,.49),dy*bend/length,-dx*bend/length)
  if k>0 then
   joint=mid(joint,add(q.h,near and 8 or 10,near and -6 or 0),k)
   ankle=add(ankle,-k,0)
  end
  if near then q.knee=joint else q.fk=joint end
  local cloth=near and "#0012234" or "#x01123"
  local boot=near and "#vabcdd" or "#xvabbc"
  stroke(hip,joint,4.4,3.2,cloth,true)
  stroke(joint,ankle,3,2.6,boot,true)
  band(joint,ankle,.25,3.3,"#")
  band(joint,ankle,.33,3,near and "e" or "c")
  band(joint,ankle,.62,2.4,"a")
  band(joint,ankle,.69,2.4,near and "d" or "b")
  local foot=add(base,-3,-6)
  if q.step and base[2]<-2 and base[1]<2 then
   grid(foot,{"#adbcc#..","#bcbbdc#.","#cadaabc#","#bbabddc#","##aabccd##","..##aaabcd#","....###abb#",".......###"})
  elseif k>=.8 then
   grid(add(foot,-1,-2),{"..###....",".#dcb#...",".#ecc#...","#adcc#...","#aabdc#..","#bcaabc#.","#cdbaab#.","##aaba##.","..####..."})
  elseif near then
   grid(foot,{"#cdbbb#....","#ecabc##...","#bbcdadd##.","#dcaabdefd#","#aaabbcccb#","###########"})
  else
   grid(foot,{"#bbbba#....","#bbaba##...","#aabcaac##.","#aaaabbcdc#","#aaaabbbba#","###########"})
  end
 end
 local function tail(q)
  local v=add(q.h,-8,1)
  local lag=q.step and q.lag*2 or q.lag
  local m=mid(v,add(q.h,8,-1),.5)
  for i=-8,7 do
   local top=add(m,i*.67,-4)
   local low=add(m,i*1.2+lag-2,9-math.abs(i)*.25-3*q.flop)
   if q.flop>0 then
    low=mid(low,add(q.h,6,i*.55),q.flop)
    top=mid(top,add(q.h,-2,i*.6),q.flop)
   end
   line(top,low,math.abs(i)>=7 and "#" or i%4==0 and "1" or i%4==1 and "3" or "2")
   D.put(low,"#")
   D.put(add(low,0,-1),i%3==1 and "C" or "b")
  end
 end
 local function mantle(q)
  local z=q.lag
  local bustle=q.step and -6 or -2
  local sway=sin(q.z*2*pi)*2
  local function point(y,t)
   local x=(y-q.c[2])/(0-q.c[2])
   local width=6+7*x+10*x*x
   local left=q.c[1]-width/2-4-10*x*x+bustle*x+z*2*x*x
   local right=q.c[1]+width/2+1+4*x*sin(q.z*2*pi)
   return p(left+(right-left)*t,y)
  end
  local a,b=q.c[2],-2
  for j=0,60 do
   local r=j/60
   local final=-1-math.abs(math.floor(7*r+z)%3-1)-math.floor(r*r*5)
   local fold=({2,3,4,4,3,2,3,4,4,4,5,4,3,2,2,3,3,4,4,5,5,4,3,2,3,4,4,5,6,6,5,4,4,3,2,2,3,3,4,5,6,6,5,4,3,3,2,2,2,3,3,3,4,5,4,3,2,2,3,4,5})[j+1]
   local function sample(y)
    local t=(y+1)/a
    return add(point(y,r),sin(2*pi*r+y*.15+q.z*pi*2)*.7*(1-t),0)
   end
   for y=a,final do
    local m=sample(y)
    local k=math.min(9,math.max(2,fold+((y>a+13 and y<a+17) and 1 or 0)-(y>-12 and 1 or 0)))
    if y==final or j==0 or j==60 then k=1 end
    if y==final-1 then k=3 end
    if y==final-3 and j>2 and j<59 then k=j%5==1 and 4 or 2 end
    if y==final-2 and j%4==0 then k=6 end
    if j==2 or j==59 then k=5 end
    D.put(m,grape[k])
   end
  end
  for i=0,3 do
   local a=point(-22+i*2,.29+i*.08)
   local b=point(-8+i,.22+i*.12)
   line(a,b,grape[i%2==0 and 2 or 5])
  end
  for y=-31,-8 do
   local h=point(y,.78)
   D.put(add(h,-1,0),grape[2])
   D.put(h,y%6==0 and "C" or grape[5])
   D.put(add(h,1,0),grape[1])
   D.put(add(h,2,0),grape[3])
  end
  local endp=point(-8,.78)
  grid(add(endp,-2,-1),{"..B..",".BCB.","BCECB",".BCB.","..B.."})
 end
 local function torso(q)
  local a,b=q.c,q.h
  local f=q.flop
  local function localp(y,x)
   return add(mid(a,b,y/14),x*(1-f),-x*f)
  end
  if q.mask then
   stroke(a,b,7.6,5.8,"#0001123",true)
   for i=-6,6 do
    local s=({2,4,5,4,3,3,4,4,3,2,2,3,5})[7+i]
    line(add(a,i,-3),add(b,.77*i,1),grape[s])
   end
   for j=0,2 do
    local y=j*3
    line(add(a,-4,3+y),add(a,6,2+y),grape[2])
    D.put(add(a,4,2+y),"D")
    D.put(add(a,5,2+y),"B")
   end
   return
  end
  stroke(a,b,7.85,5.4,"#x0011234",true)
  for y=0,13 do
   local w=y<=4 and 7 or y<=8 and 6 or 5
   for x=-w,w do
    local u=math.min(7,math.max(2,5-math.floor(math.abs(x-1)/2.8)+(y%4==1 and 1 or 0)))
    if (x+y)%6==1 or (x-y)%6==4 then u=u-1 end
    if x==w then u=3 end
    if x==w-1 then u=5 end
    if y>9 then u=u-1 end
    D.put(localp(y,x),blue[math.max(1,u)])
   end
  end
  -- A single crossed leather strap, stamped brass studs and narrow knotted scarf.
  for i=0,2 do
   line(localp(0,-3+i),localp(12,3+i),({"a","d","b"})[i+1])
  end
  for i=2,8,3 do D.put(localp(i,math.floor(i/2)-2),"D") end
  line(localp(10,4),localp(11,2),"F")
  line(localp(11,3),localp(10,1),"C")
  if f<.7 then
   grid(add(a,-6,-6),{"..##aaaaaa##..",".#bJJJKLLKJa#.","#aKLLLKKJIHa#.","#bJJJIJKKLKI#.","##IIHHHIJJI##.","..##Haaa###..."})
  else
   stroke(add(a,-2,-4),add(a,-3,4),2.5,2.1,"#HIJK")
  end
 end
 local function belt(q)
  local a=q.h
  local k=q.flop
  local function pt(x,y) return add(a,x*(1-k)+y*k,y*(1-k)-x*k) end
  if q.mask then
   for i=0,3 do line(pt(-6,i-1),pt(6,i-2),({"#","C","a","#"})[i+1]) end
   grid(pt(2,-3),{"..#..",".#D#.","#E#C#",".#B#.","..#.."})
   return
  end
  for i=-3,1 do line(pt(-7,i),pt(7,i),({"#","e","b","a","#"})[i+4]) end
  for x=-6,3,3 do D.put(pt(x,-1),"D") end
  if k<.45 then
   grid(pt(2,-3),{"#####","#FEE#","#C#D#","#CCB#","#####"})
   grid(pt(-6,-2),{"#iB#","#jB#","#bB#","#C##",".###"})
  else
   grid(add(a,-2,-3),{"##Bb#","#Beca#","#Bbba#","#Da##","###.."})
  end
 end
 local profile={
  "....######.....",
  "..##445665##...",
  ".#4454567544#..",
  "#3442312DD34#..",
  "#331111#F#11##.",
  "##bccccdECDee##",
  ".#aaaabbabqpo##",
  ".#apstcpq#tsr#.",
  ".#bpqrbqspqrt#.",
  ".#abbcqrstsqt#.",
  "..#accbqrsba#..",
  "..#abccbooqr#..",
  "...##abccbcq#..",
  ".....##aabb#...",
  ".......####...."
 }
 local face={
  "....######.....",
  "..##445665##...",
  ".#4454567544#..",
  "#344231D43234#.",
  "#33111#F#1122#.",
  "##bcccDECDdee##",
  "##baaabaababq##",
  ".#bpq#rqr#tqp#.",
  ".#bqrrqsstrrp#.",
  "..#bdqptqqdb#..",
  "..#accbabbba#..",
  "...#ccbrrbc#...",
  "...#abccbbq#...",
  "....##abaa#....",
  "......####....."
 }
 local sleeping={
  "....######.....",
  "..##23542i#....",
  ".#443D41cpq#...",
  "#633DE1qtts#...",
  "#321111irrqp#..",
  "#3ccbba#pqscq#.",
  "#2bdeadqrsqabb#",
  "#1abacqtrqpcab#",
  "#1aaccqp#bbca#.",
  ".#1abbcaaabb#..",
  "..##########..."
 }
 local cloak={
  ".......######......",
  ".....##eggfed##....",
  "....#ffdefeddcc#...",
  "...#eddccbcdefed#..",
  "..#fdccbcdefccbbb#.",
  "..#edcbcdecbaaaac#.",
  ".#fdcbccbddccaabb#.",
  ".#dcbddecaaaabba#..",
  ".#ccdecbbabcbaa#...",
  "#edcbbcdddccaaab#..",
  "#ccbcdddcbbbacba#..",
  "#bbccbbcccbbca##...",
  ".#dcbbbbcaaba#.....",
  ".#ecbbabcbcaa#.....",
  "#fddbabcdccbba#....",
  "#cccbaabbbcddb#....",
  ".###babaabcbbc#....",
  "....##########....."
 }
 local maskA={
  "...........####....",
  ".........##kkki#...",
  ".......##lmnnonk#..",
  ".....##vmopss#ml#..",
  "###uvwwlm#sss#nm#..",
  "zzisiiwml#st#klnm#.",
  "adcbbaaikz##iklmmo#",
  "babdcbajiijkkmknnmn#",
  ".aaaab#ziiijkllmlknm#",
  "..#bbb##zzijjkliiokln#",
  "...###..#ziiijkmljklmn#",
  ".........####jijkllkkln#",
  ".............#####jjjjlk#",
  "..................####ink#",
  "......................####"
 }
 local maskB={
  "..........####.....",
  "........##kkki#....",
  "......##lmnnml#....",
  ".....#vmlps#smk#...",
  "###uvwlm#sss#mm#...",
  "zzisivml#st#klm#...",
  "adcbbaijz##iklm#...",
  "babdbajjiijkkmkn#..",
  ".aaaa#iiijklllknm#.",
  "..#bb#ziijjiiikll#.",
  "...###ziijmjlkmnm#.",
  "......##ziijkllkmn#.",
  "........#zzjklknkm#.",
  ".........##zzjjikll#.",
  "...........###ziiikn#.",
  "..............####zik#",
  "..................####"
 }
 local function head(q)
  if q.mask then
   glyph(add(q.head,-11,-10),cloak,maskInks)

   return
  end
  if q.flop>=.73 then
   grid(add(q.head,-7,-5),sleeping)
   return
  end
  grid(add(q.head,-7,-7),q.front and face or profile)
  if q.blink then
   line(add(q.head,1,0),add(q.head,3,1),"a")
  elseif q.name=="listen" and q.f%3==1 then
   D.put(add(q.head,4,4),"#")
  end
 end
 local function bone(q)
  glyph(add(q.head,-7,-6),q.glance and maskB or maskA,maskInks)
  local lens=add(q.head,q.glance and 3 or 4,-2)
  D.put(add(lens,-1,-1),"7")
  D.put(add(lens,0,-1),"3")
  D.put(add(lens,-1,0),"1")
  D.put(lens,"#")
  D.put(add(lens,0,1),"#")
  -- Two dark vents below the worn ridge. Brass-stopped hood seam.
  if not q.glance then
   D.put(add(q.head,8,2),"h") D.put(add(q.head,10,3),"i")
   D.put(add(q.head,15,6),"j")
  else
   D.put(add(q.head,7,3),"h")
  end
  D.put(add(q.head,-5,-2),"E")
 end
 local function keys(q)
  local rest=q.flop>.35
  local place=rest and add(q.h,-3,-5) or add(q.h,4,-1)
  if rest then
   grid(add(place,-2,-2),{"..#####.","##FEED#.","#EB##C#.","#C#..##.","#DB##...","#BDE#...","####...."})
  else
   grid(add(place,-1,-1),{"CD#","B##","E.#","CD#"})
  end
  if q.taken then return end
  local at=q.keyed and add(q.off,-1,2) or add(place,0,3)
  local wave=q.step and q.lag*2 or q.name=="strike" and 3*q.lag or q.lag*.65
  if rest then
   at=add(q.h,-2,-9)
   wave=1
  end
  local ring=add(at,wave,1)
  if not q.keyed then line(place,at,"B") end
  grid(add(ring,-3,-3),{"..###..",".#FGD#.","#F##DD#","#E..#C#","#C#.#B#",".#CCC#.","..###.."})
  for i=-1,1 do
   local start=add(ring,i*2,2-math.abs(i))
   local tip=add(start,i+wave,rest and 3 or 6-math.abs(i))
   tip[2]=math.min(tip[2],-2)
   stroke(start,tip,1,1,"#b")
   line(start,tip,i==0 and "F" or i>0 and "6" or "D")
   D.put(add(tip,i==1 and -1 or 1,-1),i==1 and "5" or "E")
   D.put(add(tip,1,0),i==0 and "E" or "B")
  end
  q.ring=ring
  if q.insert then
   local k=p(20,-28)
   line(add(q.off,1,0),k,"F")
   line(add(k,-1,1),add(k,1,1),"B")
   D.put(add(k,0,q.t<20 and -1 or 2),"E")
   q.bow=k
  end
 end
 local function arm(q,near)
  local side=near and -1 or 1
  local f=q.flop
  local sh=add(q.c,side*3*(1-f),1-(near and 2 or -2)*f)
  local wrist=near and q.hand or q.off
  local dx,dy=wrist[1]-sh[1],wrist[2]-sh[2]
  local length=math.max(1,math.sqrt(dx*dx+dy*dy))
  local bend=math.sqrt(math.max(1,(q.mask and 11 or 10.4)^2-(length/2)^2))
  if not near then bend=bend*.72 end
  local elbow=add(mid(sh,wrist,.53),-dy*bend/length,dx*bend/length)
  if near and q.name=="hurt_high" and q.t<8 then elbow=mid(elbow,add(sh,-9,4),1-q.t/8) end
  if near and q.name=="strike" then
   if q.t>=8 and q.t<=26 then
    local k=math.min(1,(q.t-7)/8,(27-q.t)/3)
    elbow=mid(elbow,add(sh,-9,3),k)
   end
  end
  if q.mask and near then elbow=add(mid(sh,wrist,.5),-4,math.max(2,dx*.25)) end
  if f>0 then elbow=mid(elbow,near and p(-14,-4) or p(-18,-4),f) end
  if near then q.shoulder,q.elbow=sh,elbow else q.fs,q.fe=sh,elbow end
  local lamp=near and "#01233456" or "#x011223"
  if q.mask then
   local colors=near and grape or sable
   local function sleeve(a,b,n,m)
    stroke(a,b,n,m,"#0000")
    for i=1,7 do
     local u=i/8
     local function pt(x,y)
      local aa,bb=b[1]-a[1],b[2]-a[2]
      local l=math.max(1,math.sqrt(aa*aa+bb*bb))
      return add(mid(a,b,x),-bb/l*y,aa/l*y)
     end
     local e=near and ({4,5,4,3,2,3,4})[i] or 2
     line(pt(0,(n-1)*(u*2-1)),pt(1,(m-1)*(u*2-1)),colors[e])
    end
   end
   sleeve(sh,elbow,5.2,4)
   if near then line(add(sh,-3,-1),add(elbow,-3,-2),grape[6]) end
   sleeve(elbow,mid(elbow,wrist,.77),4.3,5.7)
   band(elbow,wrist,.63,4.4,grape[1])
   band(elbow,wrist,.72,4.4,near and "D" or "B")
   band(elbow,wrist,.8,4,grape[1])
   D.put(mid(sh,elbow,.4),grape[6])
   D.put(mid(elbow,wrist,.5),grape[5])
   return
  end
  stroke(sh,elbow,4.8,3.5,lamp,true)
  band(sh,elbow,.69,3.3,near and "2" or "0")
  band(sh,elbow,.79,2.7,near and "4" or "1")
  local sleeve=near and "#abbcde" or "#xvabcd"
  stroke(elbow,wrist,3.8,2.4,sleeve,true)
  band(elbow,wrist,.3,3.25,"a")
  band(elbow,wrist,.42,2.8,near and "e" or "b")
  band(elbow,wrist,.66,2.5,"#")
  band(elbow,wrist,.74,2.45,near and "C" or "b")
  if near then
   -- Small royal circle with three points stitched into the shoulder.
   grid(add(sh,-4,-4),{"..#454#..",".#45543#.","#34BDB33#","#3DADAD2#","#3CEDDC2#","#1#BBB#1#",".#32111#.","..#####.."})
  end
 end
 local function hand(q,near)
  local wrist=near and q.hand or q.off
  local open=q.mask and q.gesture and near or not near and q.name=="reach" and q.t>8 and q.t<28
  if open then
   if q.mask then
    grid(add(wrist,-3,-3),{"..#####....",".#43236####","#321122467#","#32210####.","#1111#.....",".####......"})
   else
    grid(add(wrist,-3,-3),{"...######..","..#abbcde#.",".#bccc####.","#bdcdceee#.","#bccba##...","##baaacc#..","..######..."})
   end
  elseif near and q.dropped then
   grid(add(wrist,-2,-2),{"#####..","#dcbc##","#bbacdd#","#aabbcc#",".######"})
  elseif q.mask then
   grid(add(wrist,-3,-2),{".####..","#4321#.","#1211#.","#12201#",".####.."})
  else
   local raw=near and {".###..","#ddca#","#eacc#","#ceac#",".#bbb#","..###."} or {".###.","#edc#","#dcc#","#bba#",".###."}
   grid(add(wrist,-2,-2),raw)
  end
 end
 local function collar(q)
  local a=q.c
  for i=-5,1 do
   local b=add(a,-8,i+2)
   local u=add(a,-2,i+5)
   local v=add(a,7,i+1)
   local c=grape[({1,6,5,3,2,4,1})[i+6]]
   line(b,u,c)
   line(u,v,c)
  end
  for i=-4,4 do
   D.put(add(a,i-1,5-math.floor(math.abs(i)*.43)),i%2==0 and "D" or "B")
  end
  grid(add(a,3,0),{"..#..",".#E#.","#FnC#",".#D#.","..#.."})
 end
 local function bat(q)
  if q.taken then return end
  baton(D,q.grip,q.tip,q.dropped and 2 or q.lag*2)
 end
 return function(mask)
  local function thigh(q) leg(q,false) end
  local function shin(q) leg(q,true) end
  local function far(q) arm(q,false) hand(q,false) end
  local function near(q) arm(q,true) end
  local function grip(q) hand(q,true) end
  if mask then
   return {{"Far boot",thigh},{"Near boot",shin},{"Far hand",far},{"Velvet train",mantle},
    {"Bodice",torso},{"Girdle",belt},{"Near sleeve",near},{"Mantle and clasp",collar},
    {"Hood",head},{"Lens band and beak",bone},{"Order glove",grip}}
  end
  return {{"Far hose",thigh},{"Far sleeve",far},{"Near hose",shin},{"Split tail",tail},
   {"Quilted tunic",torso},{"Hook belt",belt},{"Face and cap",head},{"Key and ring",keys},
   {"Near sleeve and badge",near},{"Ash baton",bat},{"Grip",grip}}
 end
end
