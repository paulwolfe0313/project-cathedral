-- The Ninth Intake's living officer. Native, layered pixels on the hero grid.
-- A new file only. Use export_watch.ps1 -Trial -Actors watchman on saved art.
local root=app.params.root
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local out=assert(app.params.dest).."/watchman.aseprite"
assert(not app.fs.isFile(out),"Refusing to replace "..out)
local s=Sprite(192,160,ColorMode.RGB)
D.paper(192,160,96,104)
local p,add,mid,axis,line,put,stroke,grid,band=D.p,D.add,D.lerp,D.axis,D.line,D.put,D.stroke,D.grid,D.band
local names={"Rain train","Far boot","Front boot","Lantern arm","Tunic","Key ring","Cowl","Iron crown","Lamp","Truncheon","Gauntlet","Weather","Heart","Crown","Hilt","Tip","Light","Grip","Near sole","Far sole"}
local L={}
for n,name in ipairs(names) do
 local l=n==1 and s.layers[1] or s:newLayer()
 l.name=name l.isVisible=n<=12 L[n]=l
end
local f=0
local function save(i)
 D.im:clear(Rectangle(0,D.y,D.w,D.h-D.y))
 if D.im:shrinkBounds().width>0 then D.save(s,L[i],f) end
 D.clear()
end
local function guide(i,pt,live)
 put(p(pt[1],math.min(-1,pt[2])),app.pixelColor.rgba(live and 250 or 21,188,i,255))
 save(i)
end
-- Pelvis x, compression, collar reach, grip x/y, truncheon angle,
-- lantern x/y, lead boot offset, heel lift, key drag and wet cape drag.
local base={0,0,2,9,-25,-67,25,-25,0,0,0,0}
local focus={
 check={
 base,{0,1,2,7,-27,-64,25,-26,0,0,1,0},{-1,2,1,3,-28,-54,24,-28,0,0,2,1},
 {-2,3,0,0,-30,-37,22,-31,1,2,2,3},{-3,4,-1,-3,-31,-21,19,-33,3,3,3,4},
 {-3,4,0,-4,-31,-15,17,-34,5,2,2,4},{-1,3,3,3,-32,-13,15,-34,6,0,0,3},
 {1,2,6,13,-33,-9,13,-33,6,0,-3,0},{3,3,8,23,-33,-3,9,-33,6,0,-5,-4},
 {4,4,9,25,-31,5,8,-31,6,0,-4,-6},{4,4,9,25,-29,14,9,-30,6,0,-2,-6},
 {3,4,8,22,-28,17,11,-29,6,0,1,-5},{3,4,7,19,-27,8,13,-29,5,0,3,-3},
 {2,3,6,15,-27,-20,17,-29,3,1,2,-1},{1,1,4,10,-26,-46,22,-28,1,1,1,1},base},
 overhead={
 base,{0,0,2,7,-29,-75,24,-26,0,0,-1,-1},{-1,1,1,4,-35,-84,22,-27,0,0,1,-2},
 {-2,1,0,1,-43,-109,19,-28,2,3,2,-1},{-2,-1,-2,-4,-50,-134,15,-29,5,4,3,2},
 {-3,-2,-4,-8,-54,-148,12,-29,7,1,1,4},{-2,-2,-3,-5,-58,-117,12,-31,7,0,-2,4},
 {0,0,2,11,-59,-58,11,-31,7,0,-3,1},{4,3,8,17,-42,-8,9,-29,7,0,-6,-5},
 {6,7,13,24,-28,31,8,-25,7,0,-4,-8},{6,10,17,20,-20,44,9,-19,7,0,-2,-8},
 {6,10,17,19,-19,46,9,-18,7,0,2,-7},{5,10,16,18,-19,46,10,-19,7,0,4,-5},
 {4,8,12,14,-22,12,15,-21,6,1,3,-2},{2,3,6,8,-24,-32,22,-24,2,2,-1,1},base},
 wrench={
 {6,10,17,19,-19,46,9,-18,7,0,2,-7},{6,11,18,18,-18,47,8,-18,7,0,4,-5},
 {6,11,18,17,-17,43,8,-17,7,0,4,-2},{6,11,17,17,-17,43,8,-17,7,0,2,0},
 {5,10,16,15,-18,44,10,-18,7,0,-1,1},{4,9,14,12,-20,42,12,-19,7,0,-3,3},
 {4,8,12,10,-21,29,13,-22,5,0,-3,2},{3,6,9,8,-22,7,15,-23,4,1,-2,1},
 {2,3,6,6,-23,-24,19,-24,3,2,1,0},{1,1,4,8,-24,-46,23,-25,2,2,2,-2},base},
 shield={
 base,{0,1,2,9,-26,-67,24,-27,0,0,0,0},{0,1,3,8,-27,-59,22,-29,0,0,1,-1},
 {0,2,4,6,-28,-48,20,-31,0,0,1,-2},{0,2,5,5,-28,-38,19,-32,0,0,0,-1},
 {-1,2,3,5,-28,-35,17,-32,0,0,1,0},{-2,2,1,6,-29,-41,16,-32,0,0,2,2},
 {-3,2,-1,7,-29,-48,14,-31,0,0,3,3},{-2,2,-1,9,-29,-55,13,-30,0,0,2,3},
 {-1,1,0,10,-28,-58,14,-30,1,1,1,2}},
 stagger={
 base,{-1,0,-6,7,-28,-82,19,-23,0,0,2,3},{-4,1,-9,1,-28,-104,18,-19,0,0,4,4},
 {-5,5,-8,-1,-22,-112,17,-16,-1,0,5,4},{-5,10,-1,1,-16,-91,19,-14,-1,0,2,3},
 {-4,13,7,8,-10,-55,21,-12,-1,0,-1,1},{-3,14,10,12,-9,-22,23,-10,-1,0,-3,-1},
 {-2,13,10,14,-10,-10,23,-11,0,0,-4,-3},{-1,10,8,13,-13,-22,21,-13,0,0,-2,-1},
 {0,6,5,10,-18,-42,21,-18,0,0,1,0},{0,3,3,9,-22,-51,23,-22,0,0,1,0},base},
 hurt={base,{-1,0,-4,7,-26,-78,23,-22,0,0,1,2},{-2,1,-6,4,-25,-93,22,-21,0,0,3,3},
 {-1,2,-2,6,-24,-82,22,-23,0,0,2,2},{0,1,1,8,-24,-73,23,-25,0,0,-1,1},base},
 death={}
}
local function field(tbl,i) return tbl[math.min(i,#tbl)] end
local function track(tag,i)
 if tag=="death" or tag=="corpse" then
  if tag=="corpse" then i=16 end
  return {field({0,-2,-3,-4,-4,-3,-2,-1,-1,0},i),field({0,1,3,6,10,13,15,16,17,18,19,20,21,21,21,21},i),
   field({2,-4,-6,-4,1,6,10,13,16,18,19,20,21},i),field({9,5,2,-1,3,9,13,16,18,21,24,26,29,30},i),
   field({-25,-25,-22,-18,-12,-10,-9,-7,-5,-4,-4,-4,-4},i),
   field({-67,-82,-94,-83,-56,-39,-23,-14,-3,1,-5,-2,0},i),
   field({25,20,19,19,21,23,24,25,26,28,31,33,36,38,39,40},i),
   field({-25,-23,-21,-20,-16,-12,-11,-9,-8,-8,-8,-8},i),0,0,-2,-i*.3}
 end
 if focus[tag] then return focus[tag][i] end
 local k=(i-1)*math.pi*2/(tag=="march" and 16 or tag=="run" and 12 or 10)
 local c,h=math.cos(k),math.sin(k)
 if tag=="march" or tag=="run" or tag=="stairs" then
  local fast=tag=="run"
  local stair=tag=="stairs"
  local swing=fast and 6 or 4
  return {0,math.abs(h)*(fast and 4 or 2),fast and 7 or 3,
    9-c*swing,-25-math.abs(h)*2-c*2,-68-c*(fast and 19 or 13),
    25+c*3,-25+h*2,0,0,-4*math.cos(k-.85),-math.abs(h)*4-(fast and 9 or 2)}
 end
 if tag=="lock" or tag=="tally" then
  local a=tag=="lock" and ({0,1,3,6,9,11,12,10,9,11,13,10,6,2,0,0})[i]
   or ({0,1,4,8,11,12,11,13,12,14,12,13,10,6,2,0})[i]
  local y=tag=="lock" and ({0,0,1,2,2,3,4,4,7,6,5,4,2,1,0,0})[i]
   or ({0,-1,-4,-8,-13,-13,-6,-13,-6,-13,-6,-12,-6,-3,-1,0})[i]
  return {a*.16,a*.18,2+a*.43,9+a*1.7,-25+y,65+a*.42,25-a*.84,-25-a*.43,0,0,-a*.24,-a*.18}
 end
 local turn=tag=="turn" and 1-math.abs(5-i)*.2 or 0
 local searching=tag=="search" and math.sin(k) or 0
 return {0,h*.68+turn*2,2+searching*2,9+turn*3,-25+.72*h,-67+turn*12+2*h,
 25+searching*3-turn*14,-25+h*1.5-searching*6,0,0,h*.63,turn*6}
end
local function paint(name,i)
 local t=track(name,i)
 local busy=name=="lock" or name=="tally"
 local endpose=name=="death" or name=="corpse"
 local fall=endpose and math.max(0,math.min(1,(i-6)/7)) or 0
 if name=="corpse" then fall=1 i=16 end
 local hip=p(t[1],-27+t[2])
 local shoulder=p(t[3],hip[2]-17+15*fall)
 local look=(name=="shield" and i>4) or (name=="turn" and i>=3 and i<=7)
 local skull=add(shoulder,look and -1 or (fall>.6 and 8 or 3),-9+fall*13)
 local hilt=p(t[4],t[5])
 local baton=busy and add(hip,-6,-5) or hilt
 local edge=axis(baton,t[6])
 local a=edge(10,0)
 local b=edge(24,0)
 a[2]=math.min(-3,a[2]) b[2]=math.min(-3,b[2])
 local lamp=p(t[7],t[8])
 local palm=add(lamp,0,-9)
 local near,far
 local function boot(front)
  local x=(front and 8+t[9] or -9)
  local h=front and t[10] or 0
  local lead=0
  if name=="march" or name=="run" or name=="stairs" then
   local fast=name=="run"
   local count=fast and 12 or (name=="stairs" and 10 or 16)
   local k=(i-1+(front and 0 or count/2))%count+1
   if fast then
    x=({15,10,5,0,-5,-10,-15,-13,-10,-4,5,12})[k]
    h=({0,0,0,0,0,0,1,5,9,12,8,4})[k]
    lead=({0,0,1,1,1,2,1,1,3,5,6,3})[k]
   elseif name=="stairs" then
    x=({11,7,3,-1,-5,-9,-10,-6,0,8})[k]
    h=({0,0,0,0,0,0,3,5,4,1})[k]
    lead=({1,0,0,0,0,0,0,2,4,1})[k]
   else
    x=({11,8,5,2,-1,-4,-7,-10,-12,-11,-8,-4,1,6,10,12})[k]
    h=({0,0,0,0,0,0,0,0,0,2,4,5,5,4,3,1})[k]
    lead=h*.7
   end
  end
  local foot=mid(p(x,-4-h),p(front and -18 or -27,-5),fall)
  local socket=add(hip,front and 2 or -3,-1)
  local knee=add(mid(socket,foot,.52),2+lead+t[2]*.25,0)
  knee=mid(knee,p(front and -10 or -17,-6),fall)
  stroke(socket,knee,4.8,3.7,front and "#01234" or "#x012",true)
  stroke(knee,foot,3.6,2.8,front and "#xwij" or "#xa01")
  band(knee,foot,.28,2,front and "C" or "2")
  grid(add(knee,-3,-2),front and {"..24...","135652.","124331#","01110.#",".#C12#."} or {"..01...","012221#","00110.#","#000#.."})
  if front then
   grid(add(foot,-4,-2),{"..01CB#....","..wyyw#....",".#ijhhb#...",".#wwyijyh#.",".#hhhhwwwh#",".#########."})
  else
   grid(add(foot,-4,-2),{"..0hb#....","..1xh#....",".#10xh#...",".#x01102#.",".#0xxxxx#.",".########."})
  end
  return add(foot,1,3)
 end
 local tail=add(hip,-16+t[12]-5*fall,18-18*fall)
 local neck=add(shoulder,-4,-1)
 -- Triangular train. Keyed trailing rain gathers in three broken pleats.
 for k=0,20 do
  local target=add(tail,k,-math.abs((k%8)-4)*.7-(k==1 and 4 or 0))
  local tone=(k==0 or k==20) and "#" or ({"N","O","N","P","O","N","x","N"})[(k-1)%8+1]
  line(add(neck,k*.46-5,1),target,tone)
  line(add(neck,k*.46-4,1),target,tone)
  put(target,k%2==0 and "1" or "Q")
 end
 line(add(neck,-5,1),add(tail,1,-4),"Q")
 line(add(neck,-4,4),add(tail,3,-9),"P")
 save(1)
 far=boot(false) save(2)
 near=boot(true) save(3)
 local back=add(shoulder,4,2)
 local elbow=add(mid(back,palm,.48),-2,6+3*fall)
 stroke(back,elbow,4.9,3.6,"#NOPQ",true)
 stroke(elbow,palm,3.5,2.4,"#wbcD")
 band(elbow,palm,.74,2,"E")
 grid(add(palm,-2,-2),{"..iCE#",".iCff#",".ydee#",".#cyb#","..###."})
 save(4)
 -- Quilted leather over narrow brigandine scales.
 local ribs=mid(shoulder,hip,.5)
 stroke(hip,shoulder,9.7,10.5,"#x0123")
 local function torso(x,y) return add(mid(shoulder,hip,y/16),x,0) end
 for k=1,6 do
  local a=torso(k*3-12,1)
  local b=torso(k*3-12,15)
  line(a,b,k>4 and "y" or "1")
  for n=1,4 do
   local nail=mid(a,b,n*.22)
   put(nail,k==5 and "F" or (n%2==0 and "3" or "B"))
   put(add(nail,1,1),"0")
  end
 end
 stroke(add(hip,-8,0),add(hip,8,-2),2.7,2.9,"#abiy")
 grid(add(hip,1,-3),{"#CDEED#","AEayCA#","ACyyyD#","BDECCC#","..a##.."})
 save(5)
 local hook=add(hip,-4,-1)
 local keys=add(hook,t[11],6-4*fall)
 line(hook,keys,"C")
 put(add(hook,0,1),"G")
 grid(add(keys,-4,-3),{"..GEF#...","..F#1D#..",".C#..EB..",".BA.DEF#.","..DEB#..."})
 for k=1,3 do
  local start=add(keys,k*2-6,1)
  local tip=add(start,k-2+t[11]*.52,(k==2 and 9 or 6)*(1-fall))
  line(start,tip,({"C","E","D"})[k])
  line(add(start,1,0),add(tip,1,0),"A")
  line(add(tip,0,-1),add(tip,2,-1),"F")
  put(tip,"E")
 end
 save(6)
 -- Gabled mantle, gilded catch, worn border and crown embroidery.
 local cowl={
 ".....##NOPPPOOOOONNN#....","....#NQSRRQRQQPPONOOON#..","...#PRSQRQPPPOQPPQRRQPN#.",
 "..#RRQPPONOOOPQRSRQPPPO#.","..PRQONNONNOOPQPNNOBDEDC#",".#QPOONNNOOONNONNCFECDCA#",
 ".#ROPNNONPNNNNBCDEEBANN#.","#PRPOPOOQOOADECBAANNNO#..","#PQQOOQPCDECCNNNONNO#....",
 "#NOQQDCECANNNOPOOON#.....","#NDDCBBNONPONPNNN#.......","##AANNNOOQPN#NO#.........",
 ".##NONOPOPN#.##..........","..#NOPQPN#...............","...##ONN#................"}
 if fall>.6 then cowl={"..#NOQRRQPPQQRSNN#..","#OQRSRQPNNNDDREQPOO#","#NOPQOOCCEEEQPNOOON#","...#NOQQONNOONN##.."} end
 grid(add(shoulder,-13,-5),cowl)
 grid(add(shoulder,5,-2),{"..F..",".DGE.","CDgFC",".BEA.","..B.."})
 save(7)
 -- Broad rain brim. A three-pointed crown is punched through the ridge.
 local profile={".....#E..F....",".....BBDFD#...","....#4ABCB4#..","...#4987654i#.","..#48124325Dy#",
 ".#363022124CD#",".#353113445FE#","#AFECDDEFGEDC##","#24356776554321#",".#23N##x#1#####.",".#1QN0rqqfo##..",
 ".#0RP0qpsso#...",".#0QP1oqqrro...",".#NPONx1iih#...",".#NNOO1102#....","..#NOON0x#....."}
 if look then profile={".......F.E....",".....#DDED#...","....#56BCC3#..","...#48765543#.","..#4822311433#",
 "..#4624521132#",".#35422112321#","#BCDEFGFFEDCCB#","#3657876534221#",".####01#0110#..",
 "...#qfqqsNQ0#..","..#qsrps0PP0#..","...#qorq0RR0#..","...#h21xNPPO#..","....#21OOPON#..","....##0NOON#..."} end
 if fall>.72 then profile={"...#244551###..","..#4883553EDCA#", ".#47321225EBC#.","#352132212ACD##","#22434456677EFE#","#QPNNNNNxxoqi#..","..#QPOPONNwpo#..","...#######xx#..."} end
 grid(add(skull,-6,fall>.72 and -4 or -8),profile)
 save(8)
 local flame=add(lamp,0,1)
 local dark=(name=="shield" and i>=4) or (name=="overhead" and i>=4 and i<=11)
 grid(add(lamp,-5,-8),{"....CFC....","...C#.#E...","..#D###C#..","..#2AFA2#..",".#3DEDED1#.","#12345400##",
  ".CEDDEEDC#.",".2BpFsfEB#.",".1BfGstEC#.",".2EsGGtDB#.",".1CsGtuDC#.",".2CrfseCB#.",".1CDGFEBA#.",
  ".#AABDCCB#.","..#12221#..","...##E##..."})
 put(add(flame,i%3-1,(i%2==0 and 0 or -1)),"9")
 if fall>.38 then grid(add(lamp,-5,-4),{"..#1011#...","##1A0B111#.","#Cyhh1201#.",".B1Nh3h0B#.",".0h1y1i1A#.",".2112hN0B#.",".#1x1h20A#.","#0121B1A2#.",".#AABCCC##."}) end
 if dark then grid(add(lamp,-5,-2),{"#011220#","#012210#","#03210A#","#04321A#","#01210A#","#01211B#","#BCEEED#"}) end
 save(9)
 stroke(edge(-4,0),a,2.15,2.24,"#abce")
 stroke(a,b,3.1,3.2,"#01256")
 for _,v in ipairs({.1,.4,.91}) do band(a,b,v,2,v==.91 and "7" or "2") end
 band(baton,a,.44,2,"D")
 put(add(b,-1,0),"7")
 save(10)
 local top=add(shoulder,-6+fall*4,2)
 local arm=add(mid(top,hilt,.47),-5,6)
 if name=="overhead" then
  local bend=({0,-1,-2,-4,-8,-10,-10,-8,-5,-2,0,0,0,0,0,0})[i]
  arm=add(arm,bend*.4,bend)
 elseif name=="check" then
  arm=add(arm,({0,-1,-1,-3,-4,-5,-3,0,1,2,2,2,1,1,0,0})[i],-t[2]*.42)
 end
 stroke(top,arm,5.3,4,"#NOPQR",true)
 stroke(arm,hilt,4.15,2.9,"#ahyij")
 band(arm,hilt,.64,2.8,"C")
 band(arm,hilt,.79,2.7,"E")
 grid(add(top,-6,-5),{"..#134453#..",".#56765432#.","#350233114D#","#A3533321DE#","#CA13221DCA#",".AEDDCDECB#.","..#AABBA##.."})
 grid(add(hilt,-3,-2),{".#ikhj#.","#klyij#.","#ijoif#.","#hijijf#",".#yhyj#.","..####.."})
 if busy then
  if name=="lock" then
   grid(add(hilt,2,-2),{"..E...","EDFGFD","..E.F."})
  else
   line(add(hilt,1,1),add(hilt,6,-6),"6")
  end
 end
 save(11)
 if not endpose then
  local strip=add(shoulder,-12,0)
  put(add(strip,2,i%4),"R") put(add(strip,2,i%4+1),"Q")
  put(add(top,3,0),"F")
  put(add(arm,2,-1),"D")
  if not dark then
   put(add(arm,2,0),"C")
   put(add(skull,4,5),"s")
  end
 end
 save(12)
 local live=(name=="check" or name=="overhead") and i>=8 and i<=11
 guide(13,ribs) guide(14,skull) guide(15,a,live) guide(16,b,live)
 guide(17,lamp) guide(18,hilt) guide(19,near) guide(20,far)
end
local clips={{"idle",10,135},{"march",16,66},{"stairs",10,61},{"run",12,50},{"turn",10,31},{"search",10,126},
 {"shield",10,42},{"lock",16,38},{"tally",16,90},{"check",16,66},{"overhead",16,100},{"wrench",11,127},
 {"hurt",6,32},{"stagger",12,76},{"death",16,57},{"corpse",1,1000}}
D.clear()
app.transaction(function()
 for _,clip in ipairs(clips) do
  for i=1,clip[2] do
   f=f+1
   if f>1 then s:newEmptyFrame() end
   s.frames[f].duration=clip[3]/1000
   paint(clip[1],i)
  end
 end
 -- Adding a frame directly after a tag extends that tag in Aseprite.
 -- Set the ranges only after the timeline is complete.
 local start=1
 for _,clip in ipairs(clips) do
  local tag=s:newTag(start,start+clip[2]-1)
  tag.name=clip[1]
  tag.repeats=(start<=60 and clip[1]~="turn") and 0 or 1
  start=start+clip[2]
 end
end)
s:saveAs(out)
print("MASTER watchman",f,#s.tags)
if app.params.proof then
 local page=Image(16*100,94*#clips,ColorMode.RGB)
 page:clear(app.pixelColor.rgba(50,61,72,255))
 f=0
 for j,clip in ipairs(clips) do
  for i=1,clip[2] do
   f=f+1
   local img=Image(192,160,ColorMode.RGB)
   img:drawSprite(s,f)
   page:drawImage(img,Point((i-1)*100+38-96,(j-1)*94+87-104))
  end
  page:clear(Rectangle(0,j*94-7,1600,1),app.pixelColor.rgba(87,100,117,255))
 end
 page:saveAs(app.params.proof)
end
