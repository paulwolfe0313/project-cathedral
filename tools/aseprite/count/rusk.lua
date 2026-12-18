-- Veyr freight uniform, oath scale, travelling ledger and chalk glove.
-- Save into an unused destination, export only from the saved master.
local root=assert(app.params.root)
local dest=assert(app.params.dest).."/rusk.aseprite"
assert(not app.fs.isFile(dest),"Refusing to overwrite an edited source")
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local p,add,mid,axis,line,put,stroke,grid,band=D.p,D.add,D.lerp,D.axis,D.line,D.put,D.stroke,D.grid,D.band
local w,h,ox,oy=224,176,108,136
local s=Sprite(w,h,ColorMode.RGB)
D.paper(w,h,ox,oy)
local names={"Rear tails","Back boot","Front boot","Porter arm","Quilt","Belt and plumbs","Harness","Face","Collar","Plate","Ledger","Baton","Glove","Powder","Heart","Crown","Hilt","Tip","Knuckle","Hook","Front sole","Rear sole","Tooth","Chalk"}
local L={}
for i,n in ipairs(names) do
 local l=i==1 and s.layers[1] or s:newLayer()
 l.name=n l.isVisible=i<=14 L[i]=l
end
local f=0
local function seal(i)
 D.im:clear(Rectangle(0,oy,w,h-oy))
 if D.im:shrinkBounds().width>0 then D.save(s,L[i],f) end
 D.clear()
end
local function marker(i,o,hot)
 put(p(o[1],math.min(-1,o[2])),app.pixelColor.rgba(hot and 252 or 13,202,i,255))
 seal(i)
end
local function mix(a,b,t) return a+(b-a)*t end
local function sample(keys,t)
 local x=(#keys-1)*math.min(1,t)
 local i=math.floor(x)+1
 return mix(keys[i],keys[math.min(i+1,#keys)],x%1)
end
local function glove(hand,tight)
 local padded={"..0kkmml#..",".0k66mlkk#.","#256774kmj#","#3565mjmmj#","#124kmmmj2#",".#1hijjmj#.",".#0hhiij#..","..##xh##..."}
 local chalk={"...#lmk#..",".#klnnmlk.","#lmml7nmh.","#kkl6mmji.","#0klmknlk#",".#22llmmj#",".#00jkkk#.","..#######."}
 grid(add(hand,-4,-3),tight and padded or chalk)
end
local function bob(o,glint)
 grid(add(o,-6,-6),{"....#DB#.....","...#BFCB#....","..#CFGGED#...",".#DFFGFFED#..","#CFGNEDDDCB#.","#DFFDBBCECB#.","#EEDC##CECBA#","#CEDDBBCDCA#.","#BDEEBBCCA#..",".#BCDDCCB#...", "..##AABB#....","....####....."})
 if glint then line(add(o,-3,-5),add(o,-3,0),"9") line(add(o,-5,-3),add(o,-1,-3),"G") end
end
local function link(a,b,k)
 line(a,b,"#")
 for i=1,k do
  local at=mid(a,b,i/k)
  grid(add(at,-2,-2),i%2==0 and {".35#","50.3","1#42",".10."} or {"..3.",".65.",".42.",".#1."})
 end
end
-- Native row-by-row outline of the cast scale. fanned contact edge,
-- cracked dovetail, a stamped I, two beams and screw heads.
local function slab(lip,compressed,pitch,thin,dent)
 local rise=compressed
 local width=thin and 11 or 23
 local function at(a,b)
  local x=math.floor(width*(a/22)+.5)
  return add(lip,x-width+5+pitch*b/42,-b)
 end
 local function strip(x,x2,y,k) line(at(x,y),at(x2,y),k) end
 for j=0,rise do
  local corner=math.max(0,4-j,(j-rise+5)*2)
  local left=math.max(1,corner)
  local right=22-math.max(0,math.floor(corner*.43))
  strip(left,right,j,"#")
  if j>0 and j<rise then
   strip(left+1,right-1,j,"1")
   strip(left+2,left+5,j,j%11==0 and "7" or "4")
   strip(left+4,left+6,j,"0")
   strip(left+7,17,j,j%8==0 and "3" or "2")
   strip(17,20,j,"4")
   put(at(19,j),j%13<8 and "5" or "3")
   put(at(21,j),j%15<7 and "6" or "4")
  end
 end
 for _,a in ipairs({3,7,rise-7,rise-3}) do
  strip(2,21,a-1,"0") strip(2,21,a,"C") strip(4,20,a+1,"F")
  put(at(6,a),"0") put(at(14,a),"8")
 end
 for j=12,rise-10,9 do
  put(at(3,j),"8") put(at(3,j+1),"2")
  line(at(6,j),at(6,j+3),"1")
 end
 local m=math.floor(rise*.55)
 if not thin then
  grid(add(at(10,m),-6,-10),{"......C.......","....#EFD#.....",".....BGA......","..#DBEGFBD....","BDEFGGGFEEDC..",".C..#EA...D...","D.B.#DB..C.C..","D.C.#EC..B.D..","EDD.#FB..CED..","CCB.#EC..DCB..","....CEC.......","....AEB.......","..#BCEC#......","..#DEFGD#....."})
 end
 for _,j in ipairs({5,7,11,14}) do line(at(22,j+3),at(18-j%3,j),"6") put(at(20,j+1),"8") end
 if dent then line(at(6,m-5),at(11,m-8),"8") line(at(11,m-8),at(17,m-7),"0") end
 line(at(1,rise-3),at(20,rise-3),"7")
 line(at(4,rise-1),at(16,rise-1),"5")
 grid(add(lip,-6,-4),{".1#24CA54#...","0146787654#..","123454446#...","#012377771#..","...#000##...."})
end
-- Each row drives an independent native silhouette.
-- hip, sink, shoulder, shield tooth x and y, hand x and y, baton,
-- front foot offset, heel lift, rear elbow, opposing mantle swing.
local rootpose={0,0,2,32,-7,-14,-36,-118,0,0,-3,0}
local poses={
 check={rootpose,
 {-1,1,2,31,-8,-13,-38,-115,0,0,-1,0},{-3,3,1,28,-9,-10,-40,-110,0,0,0,1},
 {-5,5,-2,24,-8,-6,-42,-119,1,1,1,3},{-6,6,-3,22,-6,-3,-43,-137,3,2,1,4},
 {-6,7,-3,22,-4,-2,-44,-142,6,1,0,4},{-4,6,2,24,-8,-5,-43,-135,8,0,-1,1},
 {0,4,5,31,-10,-11,-42,-122,9,0,-3,-2},{3,3,9,43,-11,-13,-40,-114,9,0,-5,-4},
 {5,4,11,46,-12,-16,-38,-104,9,0,-5,-5},{6,6,12,44,-10,-18,-34,-107,9,0,-5,-6},
 {5,6,12,41,-9,-16,-32,-115,9,0,-4,-5},{4,5,10,38,-8,-15,-32,-122,8,0,-2,-4},
 {3,3,7,36,-8,-14,-33,-123,5,2,-2,-3},{1,1,4,34,-7,-14,-35,-120,2,1,-3,0},rootpose},
 drive={rootpose,
 {-2,0,1,34,-10,-13,-39,-116,0,0,-2,1},{-3,0,1,35,-14,-9,-42,-120,2,3,-1,2},
 {-4,1,0,36,-15,-5,-43,-123,4,7,-2,3},{-4,3,0,37,-13,-3,-44,-132,6,8,-2,2},
 {-3,6,2,35,-10,-1,-43,-136,5,0,-2,1},{-2,9,5,33,-9,1,-41,-139,5,0,-3,-2},
 {0,7,12,33,-12,-4,-43,-144,5,0,-4,-7},{4,5,16,36,-14,-8,-41,-147,6,3,-7,-12},
 {5,6,17,35,-10,-9,-40,-146,8,4,-7,-14},{5,13,16,30,-1,-2,-30,-141,9,0,-6,-10},
 {5,14,16,30,-1,-2,-30,-141,9,0,-3,-5},{5,14,15,30,-1,-3,-30,-138,9,0,-1,-1},
 {3,11,13,31,-2,-6,-31,-130,8,1,-1,3},{2,6,9,32,-4,-10,-34,-124,4,3,-2,2},rootpose},
 throw={rootpose,
 {0,1,1,31,-6,-10,-35,-125,0,0,-1,0},{-1,1,0,30,-5,-6,-37,-130,0,0,1,1},
 {-2,2,-1,28,-3,-3,-42,-133,1,1,1,2},{-3,2,-3,26,-2,3,-53,-137,2,2,-1,3},
 {-3,1,-4,23,-2,14,-64,-129,4,2,-1,4},{-4,0,-5,22,-2,21,-68,-123,5,1,-2,4},
 {0,1,3,21,-2,30,-50,-106,7,0,-6,2},{3,3,7,21,-2,35,-44,-106,7,0,-7,-2},
 {5,5,10,22,-2,36,-41,-106,7,0,-7,-4},{5,6,12,23,-2,34,-38,-106,7,0,-7,-5},
 {4,5,10,26,-2,27,-38,-108,7,0,-5,-3},{3,3,8,29,-2,16,-39,-113,6,0,-3,-2},
 {2,2,6,32,-4,3,-40,-119,4,1,-2,-1},{1,1,3,32,-6,-9,-39,-124,1,1,-2,1},rootpose},
 hoist={rootpose,
 {0,1,1,30,-7,-12,-40,-131,0,0,-4,0},{-1,2,0,28,-8,-13,-48,-137,0,0,-3,1},
 {-1,2,0,29,-11,-11,-62,-136,1,2,-2,1},{0,1,1,30,-14,-6,-74,-135,2,3,-2,2},
 {0,0,1,32,-15,-2,-82,-130,2,1,-1,3},{1,0,2,32,-16,1,-87,-129,2,0,0,1},
 {-3,2,2,31,-6,13,-30,42,0,4,-2,-3},{-4,2,0,33,-6,21,-29,37,1,5,-2,-5},
 {-1,1,1,35,-7,23,-28,28,2,5,-3,-6},{1,0,3,32,-8,18,-33,26,3,3,-4,-4},
 {2,9,8,33,-3,4,-28,13,3,0,-2,-2},{1,7,5,34,-3,-5,-30,-39,3,0,-1,2},
 {0,4,3,33,-4,-10,-34,-74,2,1,-1,3},{0,2,1,31,-5,-13,-36,-104,0,0,-2,1},rootpose}
}

local function leg(pelvis,ankle,back,flex)
 local knee=add(mid(pelvis,ankle,.55),flex,1)
 local ramp=back and "#x01N22" or "#x0112334"
 stroke(pelvis,knee,8,6,ramp,true)
 band(pelvis,knee,.68,6,"0")
 band(pelvis,knee,.75,5,"3")
 stroke(knee,add(ankle,1,-1),6,4,"#xvhij",true)
 for _,d in ipairs({.4,.7}) do
  band(knee,ankle,d,4,back and "x" or "0")
  band(knee,ankle,d+.06,4,back and "1" or "j")
 end
 grid(add(knee,-5,-5),back and {"....120122#",".0011221001","#1011101001","#0111222411","..00000211#","..#v0001###"} or
 {"...#014321#","..#14576643#",".#3456x4642#","#334x334562#","#01543x3341#",".#223223341#","..#0012330#","...##000##"})
 grid(add(ankle,-6,-3),back and {"..#0xxhx0.........","..00hiijx#.......",".#0000hix1###....","..xiiihi0x11210#.",".#01xx0xx0000x1x#","..#x00x#xxx0x#xx#","...###...#######."}
 or {".#0110hh0#........","..x0CEDjix##.....",".#01000ii10x#####",".12321kji01235552#","#0100000x0001123##","#00xxx##10x0x001x#","..###....##x#0#0#"})
end
local function face(head,turn,blink,mouth,cap)
 local rows={
 "....#1jjklmmlk#....",
 "...#jjjklmnmmmji#..",
 "..#jjjkkllmmlkkkj..",
 ".#hjkiijlmkkkjkkk..",
 ".#2j1hjijklllkkkl#.",
 "#1jk22ihiknnmmljj#.",
 "#224311hijklliihh#.",
 "#11jji1hi0ihjiihi..",
 "#0xkjihhhhijik#m#..",
 ".#1ikjihhjkkljjmk..",
 "..#jhjiijjlllkkknk.",
 "..#1hijiijjlihijkkh",
 ".#12ihihhilkjIhji..",
 ".#011h1jhh13212h#..",
 "..#00h12jhi1233ki..",
 "....#020h0124341#..",
 ".....#010h20231#...",
 ".....#000132321#...",
 "......##0001001#...",
 "........######....."}
 if turn then
  rows[7]=".#jjiihhkklkjihh#.."
  rows[8]=".#221hjihllihhij#.."
  rows[9]=".#ihi#mjjmkj#m#i#.."
  rows[10]=".#ikiijjlmlkjiki#.."
  rows[11]="..ijjkkilmkjllji#.."
  rows[12]="..ihijiijhijjkji..."
  rows[13]="..hhilkjIhjiilh#..."
  rows[14]="..12hi1234321hi#..."
 end
 local a=add(head,-9,-9)
 grid(a,rows)
 if mouth then line(add(a,12,14),add(a,16,14),"#") put(add(a,14,15),"K") end
 if blink then line(add(a,13,8),add(a,16,8),"h") end
 grid(add(a,4,9),{".jk","jig","ij.",".F#",".#."})
 if cap then line(add(a,7,4),add(a,12,7),"J") end
end
local function book(at,t)
 local n=math.floor(13*math.max(0,math.min(t,1)))
 local a=axis(at,-10)
 for i=-n,14 do
  local dy=math.floor(math.abs(i)*.24)
  line(a(i,-dy-15),a(i,1-dy),"#")
  line(a(i,0-dy),a(i,-dy-14),"d")
  line(a(i,-dy-2),a(i,-dy-13),i>0 and "n" or "k")
  if i%3<2 then line(a(i,-dy-10),a(i,-dy-6),i>0 and "l" or "i") end
  line(a(i,-dy-3),a(i,-dy-4),"b")
 end
 line(a(1,-14),a(1,1),"B")
 line(a(2,-14),a(2,1),"E")
 if n>5 then
  grid(a(3,-15),{"c.c.c.c.ccc",".c..c.c.c.c","c.c.ccc.c.c"})
  grid(a(4,-6),{".IJL..","IJKLJ.",".KLLJ.","..J.I."})
 end
end
local function baton(o,deg)
 local a=axis(o,deg)
 stroke(a(-5,0),a(33,0),2,3,"#01235")
 stroke(a(22,0),a(35,0),4,5,"#012346")
 for _,d in ipairs({-5,7,11,21,23,32}) do
  local h=d>19 and 3 or 2
  line(a(d,-h),a(d,h),"A") line(a(d+1,-h),a(d+1,h),"D")
 end
 line(a(24,-2),a(32,-2),"6")
 line(a(26,1),a(34,1),"0")
 line(a(36,-2),a(36,2),"7")
 return a(35,0)
end
local tags={{"idle",10},{"march",16},{"ledger",12},{"listen",12},{"recognize",12},{"order",12},{"brake",10},{"turn",10},
 {"check",16},{"drive",16},{"throw",16},{"hoist",16},{"lift",10},{"lower",10},{"strain",12},{"free",12},{"phase",12},{"whistle",12},{"hurt",8},{"stagger",12},{"death",18},{"corpse",1}}
local proof=Image(18*138,124*#tags,ColorMode.RGB)
local function paint(name,i,N)
 f=f+1
 if f>1 then s:newEmptyFrame() end
 s.frames[f].duration=.083
 local key=poses[name] and poses[name][i] or rootpose
 local hip,sink,lean,bx,by,hx,hy,angle,step,high,elbow,tail=table.unpack(key)
 local t=(i-1)/(N-1)
 local function V(...) return sample({...},t) end
 local function A(...) return select(i,...) end
 local open=name=="ledger" or name=="listen" or name=="recognize" or name=="order"
 local pin=name=="strain" or name=="free"
 local pull=name=="phase" or name=="brake"
 local suspend=name=="lift" or name=="lower"
 local fall=name=="death" or name=="corpse"
 local turn=name=="turn" or name=="listen"
 local whistle=name=="whistle"
 local weight=name=="throw" and (i>1 and i<15)
 local exposed=name=="hurt" or name=="stagger"
 local head_up,look,front,back,drag=0,0,false,-14,0
 local drop,tilt,book_width=0,0,1
 if name=="idle" then
  sink=A(0,1,1,2,1,1,0,0,-1,-1)
  lean=2+V(0,1,1,0,-1,0)
  by=by+V(0,1,1,0,0,-1,0)
  hy=hy+V(0,0,2,3,2,1,0,-1,-1,0)
  angle=angle+V(0,0,2,4,4,3,1,0)
  head_up=V(0,0,0,1,1,0,0,0)
 elseif name=="march" then
  sink=A(2,3,3,2,1,0,0,1,2,3,3,2,1,0,0,1)
  lean=6+V(0,1,0,-2,0,2,0)
  step=A(7,4,1,-2,-5,-8,-11,-14,-17,-19,-18,-13,-7,-1,4,8)
  high=A(0,0,0,0,0,0,0,0,0,2,5,8,9,6,4,2)
  back=V(-21,-21,-11,2,3,-4,-10,-17,-21)
  drag=V(1,4,9,5,0,0,0,0,0)
  hx=hx+V(0,3,6,8,7,5,0,-2,-3,0)
  hy=hy+V(-3,0,1,0,-1,-2,-4,-5,-5,-3)
  bx=bx+V(3,2,-2,-4,-3,0,4) by=by+V(0,2,0,-1,1,2,0)
  tail=V(-3,1,-2,-6,-7,-3)
 elseif open then
  lean=3 sink=1
  hx=14 hy=-49 bx=37 by=-2
  if name=="ledger" then
   head_up=V(3,4,4,3,4)
   look=V(0,2,1,1,2)
   hx=V(14,12,11,14) hy=V(-49,-50,-48,-49)
  elseif name=="listen" then
   front=t>=.42 and t<=.75
   head_up=V(4,3,-1,-2,-2,-1,0)
   look=V(3,1,-1,-5,-8,-5,-2)
   lean=V(5,4,1,0,2,3)
   hx=V(15,15,12,9,10,12)
   hy=V(-49,-48,-47,-43,-43,-45)
   step=V(0,0,1,-5,-9,-7,-1) high=V(0,0,2,4,3,0)
   bx=V(37,37,35,30,24,28,33)
  elseif name=="recognize" then
   lean=V(2,0,-1,2,3) head_up=V(0,1,3,3,0,-1)
   look=V(-2,0,1,3,2) hx=V(12,15,17,15)
   hy=V(-45,-48,-49,-53,-51,-49)
   bx=V(33,34,37)
  else
   head_up=V(0,2,3,1,-1,0) look=V(2,1,0,-1,2)
   book_width=V(1,1,1,.7,.4,0,0,0)
   hx=V(15,12,14,3,-5,-13,-14)
   hy=V(-49,-51,-53,-47,-37,-34,-36)
   bx=V(37,37,34,32)
  end
 elseif name=="turn" then
  front=t>.24 and t<.84
  look=V(0,-1,-5,-8,-10,-11)
  lean=V(2,0,-2,-3,-2,0)
  bx=V(32,28,23,14,4,-8,-15)
  by=V(-7,-8,-12,-10,-8,-7)
  hx=V(-14,-15,-16,-11,-2,11,14)
  angle=V(-118,-99,-75,-39,-4)
  step=V(0,-3,-12,-18,-17)
  high=V(0,3,7,4,0)
  head_up=V(0,-1,1,2,1)
 elseif pull then
  hx=V(-14,-11,-8,-4,-4,-14,-12,-14)
  hy=V(-36,-47,-75,-89,-89,-56,-38,-36)
  sink=V(0,0,-3,-3,0,8,6,0)
  head_up=V(0,-2,-2,0,1,0)
  bx=V(32,33,30,28,26,30,32)
  by=V(-7,-5,-4,-3,-3,-1,-7)
  elbow=V(-3,-5,-2,-2,-6,-9,-2)
 elseif suspend then
  local a=name=="lift" and t or (1-t)
  sink=V(0,2,1,0) high=4*a drag=5*a step=4*a back=back-6*a
  bx=30+4*a by=-7-10*a hx=-3-2*a hy=-83-10*a
  head_up=-1 tail=-7*a
 elseif whistle then
  hx=V(-14,-3,4,13,13,11,10,3,-14)
  hy=V(-36,-41,-58,-68,-70,-69,-64,-46,-36)
  head_up=V(0,-1,-1,-3,0)
  lean=V(2,0,0,1,2)
  bx=V(32,34,34,35,33,32)
 elseif pin then
  local u=name=="strain" and 1 or V(1,1,1,.9,.5,.05,0,0)
  sink=14*u+V(0,2,-1,-2,0)
  lean=2+13*u+V(0,3,-1,-2,0)
  hip=4*u+V(0,2,-2,-1,0)
  hx=-14+25*u+V(0,2,2,0)
  hy=-36+13*u+V(0,2,-4,-5,0)
  head_up=6*u+V(0,1,-1,-2,0)
  bx=32-2*u by=-7+6*u
  step=9*u back=back-3*u
  tail=V(0,-1,2,1,0)
  tilt=V(0,-1,1,1,0)
 elseif exposed then
  local u=name=="hurt" and .72 or 1
  hip=V(0,-6,-5,-4,0)
  lean=u*V(2,-8,-11,-5,0,4,2)
  sink=u*V(0,2,0,5,14,13,4,0)
  bx=V(32,27,27,29,32) by=V(-7,-3,-1,-1,-7)
  hx=V(-14,-20,-25,-26,-21,-14)
  hy=V(-36,-32,-26,-21,-31,-36)
  head_up=V(0,-4,-4,5,6,3,1)
  angle=V(-118,-131,-152,-179,-178,-143,-118)
  tail=V(0,3,6,3,-5,-2,0)
 elseif fall then
  if name=="corpse" then t=1 end
  hip=V(0,-6,-7,-3,-2,-4,-10)
  sink=V(0,3,9,16,22,27,28)
  lean=V(2,-4,-7,1,1,-18,-27,-31)
  bx=V(32,33,37,42,47,49)
  by=V(-7,-5,-1,-1,-1,-1)
  hx=V(-14,-18,-19,-22,-33,-25)
  hy=V(-36,-28,-20,-5,-3,-4)
  angle=V(-118,-140,-161,-182,-180,-180)
  drop=V(0,0,0,2,5,13,21,24)
  back=V(-14,-19,-14,-5,8,15)
  step=V(0,2,8,14,19,24)
  look=V(0,0,2,3,-8,-18)
  head_up=V(0,1,0,6,11,15,11)
  tilt=V(0,0,0,8,10,14)
  if t>.78 then hy=-7 end
 end
 local hand=p(hx,hy)
 local lip=p(bx,by)
 local hook=p(lean-7,-66+sink+drop)
 if suspend or pull or (name=="hoist" and i<8) then hook=hand end
 local ankle=p(11+step,-4-high)
 local heel=p(back,-4-drag)
 local pelvis=p(hip,-35+sink)
 local top=p(lean,-59+sink+drop)
 local chest=mid(pelvis,top,.57)
 local shoulder=add(top,-8,1)
 local arm=add(top,10,0)
 local head=add(top,3+look,-15+head_up)
 local elbow_far=add(mid(arm,lip,.54),-6,-5)
 local elbow_near=add(mid(shoulder,hand,.5),elbow-(weight and 4 or 7),7)
 local drape=add(pelvis,-17+tail,17)
 local on_floor=fall and t>.8
 local crumple=math.max(0,drop-7)
 stroke(shoulder,add(drape,4,0),9,9,"#xHHIJIJ",true)
 for j=0,3 do
  local hem=add(drape,-10+j*6,-3+j%3*3-crumple)
  local a=add(shoulder,-5+j*3,4)
  stroke(a,hem,5,3,"#xHIJKK",true)
  band(a,hem,.94,2,"C")
  band(a,hem,.89,2,"B")
 end
 seal(1)
 leg(add(pelvis,6,2),ankle,true,2+sink*.36)
 seal(2)
 leg(add(pelvis,-7,3),heel,false,1+sink*.33)
 seal(3)
 stroke(arm,elbow_far,9,7,"#x0011234",true)
 local fp=add(lip,-9,-22)
 stroke(elbow_far,fp,7,6,"#x001234")
 band(elbow_far,fp,.4,6,"D")
 band(elbow_far,fp,.71,6,"1")
 glove(fp,true)
 seal(4)
 stroke(add(pelvis,0,2),add(pelvis,2,7),14,16,"#x001NNOOP",true)
 stroke(add(pelvis,0,3),top,15,19,"#xNOOPPQR",true)
 for j=-2,4 do
  local a=add(chest,-10+j*3,-8)
  local b=add(pelvis,-10+j*3,-2)
  line(a,b,"N")
  for k=1,4 do put(mid(a,b,k*.22),k%2==0 and "P" or "Q") end
 end
 for j=1,2 do
  local a=add(top,-9,-4+j*5)
  local b=add(pelvis,10,7+j*4)
  stroke(a,b,4,3,"#xHIJKK",true)
  band(a,b,.9,2,"C")
 end
 seal(5)
 local belt=add(pelvis,0,-2)
 grid(add(belt,-15,-2),{"..0000110000000x0x0x0x0x0x#...","#hjkjiiiiijjjkjkkkkiiiiiiji#.","#x1111110hiiiiijjjkjijihihii#","#hjjhhijhi0h00hhhhhhhxhxxx0#.","#0xx010x01xhhxxxxxxx000000#.."})
 for k=0,4 do
  grid(add(belt,-12+k*6,-2),{".BDB","0FF#",".CB#",".CB#","xED."})
 end
 grid(add(belt,5,-4),{"..#BBDB##..",".#DFGGFDD#.","#DEB0DDCAD#","#EDx0EF#0E#","#EFDFGFGGE#","#EC#0DD#AC#","#CD0xCE#AD#",".#DEFFDED#.","..#AAAA##.."})
 for n=0,2 do
  local a=add(belt,-14+n*6,2)
  local q=add(a,tail*.4,7+((i+n)%4==2 and 2 or 0))
  link(a,q,2)
  if n<2 or not weight then
   grid(add(q,-4,-4),{"..#DE#...","..CEFB#..",".DEFEDB#.","CFGEDECB.","DEBACECA.","CEA#DECA.","BDCEEDB#.","#ABBBA#.."})
  end
 end
 seal(6)
 stroke(add(top,8,-6),add(pelvis,-13,-6),5,4,"#xvhhij")
 for q=0,3 do
  local a=add(top,8,-6)
  local b=add(pelvis,-13,-6)
  band(a,b,.24*q+.11,3,"0")
  put(mid(a,b,.24*q+.14),"E")
 end
 local loop=add(chest,1,-3)
 grid(add(loop,-5,-5),{"..#DDEFEC#..",".#EGBBBDEC#.","#CFB#x0ADEB#","#DF#BCE#CFD#","#DE#EGD#DFD#","#DD#DEB#DEB#","#BC#BC##DCA#",".#CBAACCCB#.","..#BCDECB#..","....#HB#....","....#JH#...."})
 if suspend or name=="hoist" or pull then
  link(loop,hook,math.max(4,math.floor((loop[2]-hook[2])/5)))
 else link(loop,add(belt,-3,-2),3) end
 seal(7)
 face(head,front,(name=="idle" and i==8) or (fall and t>.64) or (pin and i<5),
  (open and name=="order" and i%3==1) or (pin and i%4==2),exposed or fall)
 seal(8)
 local neck=add(top,-11,-6)
 grid(neck,{"#1211243#..................","012444231100.............#.","01CDEEEDCB2100........##10.","0x022211233456650000002443#","..###12222123455DDDEEDD210#","....###1101232022BCDDCB0xx#",".......##0000x0x00000x##..."})
 if not on_floor then
  for j=1,3 do
   local scarf=add(neck,3,-1+j*2)
   line(scarf,add(scarf,-10+tail-j*2,-3+j),"J")
   line(add(scarf,0,1),add(scarf,-10+tail-j*2,-2+j),"H")
  end
 end
 seal(9)
 local rise=pin and 37 or (name=="drive" and i>=10 and i<=14 and 37 or 44)
 if fall then rise=math.floor(V(44,40,39,38,36,29,21,19)) end
 slab(lip,rise,tilt,open or suspend or (turn and front) or weight,exposed or fall or pin)
 seal(10)
 if open then book(add(hand,0,0),book_width) end
 if whistle then
  link(add(chest,6,-4),hand,5)
  grid(add(hand,-2,-4),{"..#EEDCB#...","#FFGEEEFED#.","..#DEBACEB#.","...#BADECB#."})
 end
 seal(11)
 local point
 local rod=weight or pull or whistle or suspend or (name=="hoist" and i>1 and i<8) or pin or open
 if rod then
  point=baton(add(belt,-13,3),on_floor and 180 or 150)
 else point=baton(hand,angle) end
 if weight and i<=7 then bob(add(hand,3,-5),i==7) end
 seal(12)
 stroke(shoulder,elbow_near,10,7,"#xNOOPPQ",true)
 stroke(elbow_near,hand,7,4,"#0hijji",true)
 for j=1,3 do band(elbow_near,hand,j*.23,4,"h") end
 band(elbow_near,hand,.76,5,"E")
 band(elbow_near,hand,.81,4,"C")
 local pad=add(shoulder,-12,-10)
 grid(pad,{".........#1665643#........","......#124567666433#......",".....0256666555555431#....","...#155634545533345442#...","..#24663544521122344432#..","..#25545532312012343222#..",".#144343231BDBB12222110#..",".#13442021BFFEFB1200000#..","#02332201BFGAAEFBA00xh0#..","#01223001DDCA#BFEC0hhi0#..","#0122100xDEACCCECD01hh0#..","#0121100xBDEEEDBA121h0#...","#00100100xABBCA0221h00#...","#023341000xxxx0022100#....","#DFGFGFEECDDBBDCCDEDB#....",".#BDEDEEEEFFFFEDDCCB#.....","...#10011111111000#.......",".....#000xxx000#.........."})
 grid(add(elbow_near,-6,-4),{"..#4554321#...",".#546453321#..","#34222334310#.","#222CDDC2320#.","#101BECB1220#.",".#001AB0011#..","..#0111001#...","....#####....."})
 glove(hand,open or weight or whistle)
 seal(13)
 local dust=add(lip,6,-6)
 if (name=="drive" and i>9 and i<=13) or (name=="death" and i==12) then
  for q=1,6 do
   local c=add(dust,(q%2==0 and 1 or -1)*(q*2+i%3*4),-q-i%4*3)
   line(c,add(c,1,-1),q%2==0 and "F" or "6")
  end
 end
 if (pin and i%3==2) or pull then
  for q=1,4 do put(add(hand,-7+q*3,5+(i+q)%7),"m") end
 end
 seal(14)
 local hot=poses[name]~=nil and i>=8 and i<=11 and name~="throw"
 local from=hand
 if name=="check" or name=="drive" or pin then from=add(lip,0,-rise+5) point=lip end
 marker(15,chest)
 marker(16,head)
 marker(17,from,hot)
 marker(18,point,hot)
 marker(19,hand)
 marker(20,hook)
 marker(21,add(ankle,2,3))
 marker(22,add(heel,2,3))
 marker(23,lip)
 marker(24,dust)
end
local map={}
D.clear()
for j,tag in ipairs(tags) do
 local first=f+1
 for i=1,tag[2] do
  paint(tag[1],i,tag[2])
  local img=Image(w,h,ColorMode.RGB)
  img:drawSprite(s,f)
  proof:drawImage(Image(img,Rectangle(39,13,138,124)),Point((i-1)*138,(j-1)*124))
 end
 table.insert(map,{first,f,tag[1]})
end
for _,t in ipairs(map) do
 local tag=s:newTag(t[1],t[2])
 tag.name=t[3]
end
s:saveAs(dest)
if app.params.proof then proof:saveAs(app.params.proof) end
print("Rusk",f,#s.layers,#s.tags,dest)