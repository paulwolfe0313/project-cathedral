-- Fallen Sentinel. Original iron death mask, ragged wine-coloured mantle,
-- fire in the eye slit and an executioner's heavy, broken-backed falchion.
local root=assert(app.params.root)
local out=assert(app.params.dest).."/fallen_sentinel.aseprite"
assert(not app.fs.isFile(out),"Refusing to overwrite "..out)
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local p,add,mid,axis,put,grid,line,dot=D.p,D.add,D.lerp,D.axis,D.put,D.grid,D.line,D.dot
local stroke,band=D.stroke,D.band
D.paper(144,112,72,33)
local s=Sprite(D.w,D.h,ColorMode.RGB)
local labels={"Torn mantle","Far greave","Near greave","Far sleeve","Hauberk","Funeral mask","Cleaver","Sword arm"}
local layers={}
for i,key in ipairs(labels) do
 layers[i]=i==1 and s.layers[1] or s:newLayer()
 layers[i].name=key
end
local f=0
local tags={}
local function save(index)
 D.im:clear(Rectangle(0,80,144,32))
 D.save(s,layers[index],f)
 D.clear()
end
local function leg(hip,ankle,angle,near,collapse)
 local a=add(hip,near and 2 or -2,0)
 local b=ankle
 local dx,dy=b[1]-a[1],b[2]-a[2]
 local len=math.max(1,math.sqrt(dx*dx+dy*dy))
 local curve=math.sqrt(math.max(1,10.6^2-len^2/4))
 local knee=add(mid(a,b,.5),dy*curve/len,-dx*curve/len)
 if collapse then knee=add(hip,near and 8 or -5,near and 1 or 4) end
 local r=near and "#012345" or "#x0123"
 local rim=near and "6" or "3"
 stroke(a,knee,4.7,3.36,r,true)
 stroke(knee,b,3.61,2.8,r,true)
 band(knee,b,.27,3.05,"#")
 band(knee,b,.39,3.15,rim)
 line(add(mid(knee,b,.42),-1,0),add(b,-1,0),near and "4" or "2")
 band(knee,b,.8,2.6,"B")
 dot(knee,3,"#") dot(knee,2,near and "3" or "2")
 line(add(knee,-1,-2),add(knee,1,-1),rim)
 put(add(knee,1,0),near and "D" or "B")
 local at=axis(b,angle)
 stroke(at(-1,1),at(5,2),3.26,2,r)
 line(at(-3,4),at(6,4),"#")
 line(at(1,0),at(5,1),rim)
 save(near and 3 or 2)
end
local visor={
 "......#......",
 ".....#3#.....",
 "....#562#....",
 "...#57432#...",
 "..#5744342#..",
 ".#67323213#..",
 ".#343121124#.",
 "#1323100113#.",
 "#2BDDEDEEEED#",
 "#1030101x013#",
 "#1HHLMMMGGGM#",
 "#02x11120132#",
 ".#0x2125143#.",
 "..#101132#2#.",
 "...#001222#..",
 "....##010#...",
 "......###...."}
local function mask(at,tilt,tell,dim)
 local loc=axis(at,tilt)
 local c,t=math.cos(math.rad(tilt)),math.sin(math.rad(tilt))
 for y=-12,12 do
  for x=-12,12 do
   local u,v=math.floor(x*c+y*t+.5)+7,math.floor(-x*t+y*c+.5)+10
   if visor[v] and u>=1 and u<=#visor[v] then
    local k=visor[v]:sub(u,u)
    if v==11 and u>3 and u<13 then
     if dim then k="H" elseif tell and u>6 then k="G" end
    end
    if k~="." then put(add(at,x,y),k) end
   end
  end
 end
 save(6)
end
local function frame(name,ms,hx,hy,tilt,yaw,elbow,hand,angle,projection,front,rear,lag)
 f=f+1
 if f>1 then s:newEmptyFrame() end
 s.frames[f].duration=ms/1000
 if not tags[#tags] or tags[#tags][1]~=name then tags[#tags+1]={name,f,f} end
 tags[#tags][3]=f
 D.clear()
 local hip=p(hx,hy)
 local torso=axis(hip,tilt)
 local neck,head=torso(0,-15),torso(2,-18)
 local shoulder,far=torso(5*yaw,-12),torso(-5*yaw,-12)
 local lost=name=="defeat" and hy>=36
 local warning=name=="tell" or name=="strike"
 local cloth=add(torso(-4,-13),-13+lag,22)
 if lost then cloth=add(hip,-16,2) end
 stroke(torso(-4,-13),add(cloth,3,-5),5,4.3,"#HIJJ",true)
 stroke(torso(-2,-10),add(cloth,11,-2),5,3.5,"#HHIJ",true)
 line(add(cloth,1,-6),add(cloth,-2,2),"H")
 line(add(cloth,2,-7),add(cloth,-1,-1),"J")
 line(add(cloth,4,-6),add(cloth,5,1),"I")
 save(1)
 leg(hip,{rear[1],rear[2]},rear[3],false,lost)
 leg(hip,{front[1],front[2]},front[3],true,lost)
 local guard=add(far,8-yaw*5,7+yaw*4)
 if lost then guard=add(head,5,0) end
 stroke(far,add(far,2,10),3.8,3.1,"#x0123")
 stroke(add(far,2,10),guard,3.2,2.9,"#01234")
 dot(guard,3,"#") dot(guard,2,"2") put(add(guard,1,-1),"5")
 save(4)
 stroke(neck,hip,7.2,7.8,"#01234",true)
 for row=-11,0,4 do
  local x=-3*yaw
  local a,b,c=torso(-6,row),torso(x,row+2),torso(6,row)
  line(a,b,"1") line(b,c,"#")
  line(add(a,0,-1),add(b,0,-1),"5")
  line(add(b,0,-1),add(c,0,-1),yaw>.5 and "2" or "4")
  put(add(b,0,-1),yaw>.4 and "2" or "7")
 end
 stroke(torso(-4,1),torso(4,1),2.5,2.5,"#abc")
 line(torso(-5,0),torso(6,0),"C")
 put(torso(2,0),"F")
 stroke(torso(-2,4),torso(-1,8),4.7,2.4,"#HIJK",true)
 line(torso(-1,3),torso(0,8),"C")
 stroke(torso(-5,-14),torso(5,-14),4,3.5,"#HIJKL",true)
 save(5)
 mask(head,tilt*(lost and 1 or .58),warning,lost)
 local edge=axis(hand,angle)
 local span=32*projection
 stroke(edge(-5,0),edge(span-2,0),2.45,2.7,"#123457")
 line(edge(4,-1),edge(span-1,-1),"4")
 line(edge(5,1),edge(span,1),warning and "M" or "7")
 line(edge(span-5,-2),edge(span,1),warning and "G" or "6")
 line(edge(4,0),edge(10,0),warning and "E" or "2")
 line(edge(3,-4),edge(3,5),"#")
 line(edge(4,-4),edge(4,5),"D")
 put(edge(4,-4),"G")
 dot(edge(-5,0),2,"#") put(edge(-5,0),"D")
 save(7)
 stroke(shoulder,elbow,4.25,3.4,"#012345",true)
 stroke(elbow,hand,3.55,2.65,"#0123456",true)
 band(elbow,hand,.45,2.8,"1")
 band(elbow,hand,.53,2.8,"5")
 grid(add(shoulder,-6,-6),{"...#####","..#567643#",".#56233432#","#563122123#","#3454444442#","#1BBDDDDDC1#","#132233321#",".#3344321#","..#12221#","...#####"})
 dot(hand,3,"#") dot(hand,2,"3")
 line(add(hand,-1,-2),add(hand,1,-2),"6")
 put(hand,"C")
 save(8)
end

app.transaction(function()
 for i=0,5 do
  local h=math.cos(i*math.pi/3)
  frame("idle",220,0,25+h,10+h,-.7,p(-6,20+h),p(4,22+h),-32+h*3,1,{6,42,0},{-10,42,0},h)
 end
 local feet={{10,42,-5},{8,42,0},{5,42,0},{3,42,0},{0,42,0},{-3,42,0},{-5,42,0},{-8,41,8},
  {-10,40,17},{-12,38,28},{-11,36,39},{-7,35,33},{-2,35,21},{4,36,9},{9,38,-5},{12,40,-11}}
 for i=0,15 do
  local t=math.pi*i/8
  local a=math.cos(t-.35)
  local h=25+math.sin(2*t)*1.6
  local e=p(-4-6*a,h-4-math.abs(a))
  frame("march",34,0,h,14+math.sin(2*t)*2,-.36-a*.57,e,add(e,9,2+a*3),
    -24+a*12,.88-.12*a,feet[i+1],feet[(i+8)%16+1],-4+math.sin(t)*3)
 end
 -- Telegraph 490, lunge 250, recovery 730, stagger 290, fall 550 ms.
 local function keys(name,rows)
  for i,k in ipairs(rows) do
   local a,b,c,d,e,x,y,u,v,angle,depth,fx,rx=table.unpack(k)
   frame(name,a,b,c,d,e,p(x,y),p(u,v),angle,depth,{fx,42,0},{rx,42,0},-d*.18)
  end
 end
 keys("tell",{
  {65,-1,26,6,-.72,-8,20,1,22,-14,.83,7,-10},
  {65,-3,28,0,-.92,-13,19,-5,16,-38,.53,8,-10},
  {60,-4,28,-6,-1,-15,13,-10,6,-72,.62,9,-10},
  {58,-4,27,-10,-1,-16,10,-10,2,-117,.85,9,-10},
  {62,-5,27,-14,-.94,-16,9,-11,1,-140,.92,9,-10},
  {95,-5,28,-16,-.88,-17,10,-12,1,-151,1,9,-10},
  {55,-5,28,-16,-.84,-17,11,-12,2,-155,1,9,-10},
  {30,-3,27,-6,-.72,-12,8,-5,0,-118,.89,10,-10}})
 keys("strike",{
  {27,0,26,2,-.29,-5,6,4,2,-61,.71,10,-10},
  {26,1,25,12,.1,6,9,14,8,-21,.9,10,-10},
  {33,3,26,21,.52,13,14,21,16,3,.98,10,-11},
  {34,4,27,26,.71,15,18,23,22,14,.94,8,-12},
  {35,4,28,30,.87,15,21,22,27,23,.85,6,-13},
  {40,3,29,32,.95,12,23,16,31,39,.61,4,-11},
  {55,2,30,31,.86,9,24,12,33,59,.41,3,-9}})
 keys("recover",{
  {98,2,30,30,.8,8,24,12,33,64,.38,3,-9},
  {98,2,29,28,.7,8,24,12,32,51,.49,4,-9},
  {92,1,29,23,.42,6,24,11,30,27,.74,5,-9},
  {78,1,28,18,.1,2,24,10,28,12,.86,6,-10},
  {72,0,27,13,-.2,-2,22,7,25,-5,.9,6,-10},
  {85,0,26,11,-.5,-5,21,5,23,-26,.97,6,-10},
  {92,0,25,8,-.72,-6,19,4,21,-34,1,6,-10},
  {115,0,26,10,-.7,-6,21,4,23,-29,1,6,-10}})
 keys("hurt",{
  {48,-1,26,-5,-.68,-11,18,-3,23,10,.84,7,-9},
  {52,-3,26,-16,-.52,-15,15,-9,23,24,.73,8,-9},
  {61,-4,27,-19,-.35,-16,15,-11,23,36,.6,8,-9},
  {66,-2,28,-9,-.55,-12,19,-4,25,28,.71,8,-9},
  {63,-1,27,1,-.68,-9,22,1,25,3,.87,7,-10}})
 keys("defeat",{
  {52,-2,26,-12,-.55,-14,17,-7,24,24,.84,7,-9},
  {63,-3,29,-6,-.62,-13,23,-5,28,30,.79,8,-9},
  {69,-2,33,7,-.54,-8,29,0,35,20,.87,8,-10},
  {60,-1,36,24,-.33,0,33,8,38,12,.91,8,-11},
  {52,-1,37,42,-.17,6,36,12,41,6,.93,7,-11},
  {51,-2,38,67,-.3,8,39,15,43,0,.96,1,-13},
  {70,-3,39,88,-.64,7,41,15,44,0,1,-12,-17},
  {133,-4,40,92,-.75,7,42,15,44,0,1,-17,-19}})
 for _,r in ipairs(tags) do
  local tag=s:newTag(r[2],r[3])
  tag.name=r[1]
  tag.repeats=(r[1]=="idle" or r[1]=="march") and 0 or 1
 end
end)
app.frame=1
s:saveAs(out)
print("SENTINEL",out,#tags,#s.frames)
