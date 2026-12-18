-- Original returned drain worker. From a flat-footed scrape to the dangerous inward hook.
-- First construction only. Angles, fingertips, body lean and toe drags are assigned by cel.
local out=assert(app.params.dir).."/raker.aseprite"
assert(not app.fs.isFile(out),"Never replace edited sources")
local ink=app.pixelColor
local function color(h)
 local i=tonumber(h,16)
 return ink.rgba(i>>16,i>>8&255,i&255,255)
end
local C={}
local function ramp(k,v)
 for j=1,#k do C[k:sub(j,j)]=color(v[j]) end
end
ramp("#0123456789",{"070913","111521","1e2630","2f3540","454555","57636a","777d77","959b8c","bac2a2","e0dab3","fff1b9"})
ramp("abcdef",{"2c1f28","492937","704338","a86e48","dc9949","ffd580"})
ramp("ghijkl",{"162932","1d4248","286161","548581","7fb1a3","c3deb6"})
ramp("mnopqr",{"201829","413040","693144","8f3e52","ba624c","dd8556"})
local sp=Sprite(176,96,ColorMode.RGB)
local pal=Palette(29)
for j,k in ipairs{"#","0","1","2","3","4","5","6","7","8","9","a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r"} do
 local d=C[k] pal:setColor(j-1,Color{r=ink.rgbaR(d),g=ink.rgbaG(d),b=ink.rgbaB(d)})
end
sp:setPalette(pal)
-- All x,y values are heel-relative. Head is the cheekbone. Rake toe is the
-- striking end only. Its locked line never extends back through the handle.
local rows={}
local tags={}
local function sequence(name,duration,t)
 local first=#rows+1
 for idx,v in ipairs(t) do
  v.name=name
  v.ms=duration
  rows[#rows+1]=v
  if #rows>1 then sp:newEmptyFrame() end
  sp.frames[#rows].duration=duration*.001
 end
 tags[#tags+1]={first,#rows,name}
end
-- Cheek xy, hip xy, planted boot x and lift, other x and lift,
-- rear hand xy, tooth xy, leading hand distance along haft, sleeve drag.
sequence("idle",175,{
 {10,-41,0,-23,-8,0,7,0,-8,-24,58,-3,23,-2},
 {14,-38,1,-21,-8,0,8,0,-3,-28,65,-6,24,0},
 {18,-35,3,-20,-8,0,9,0,2,-29,70,-6,25,2},
 {19,-34,3,-19,-8,0,9,0,4,-27,72,-2,27,3},
 {17,-35,3,-20,-8,0,9,0,0,-24,66,-2,25,3},
 {12,-38,1,-22,-8,0,8,0,-7,-23,57,-2,21,2},
 {6,-40,-2,-22,-8,0,6,0,-14,-20,47,-2,20,-2},
 {4,-42,-4,-23,-8,0,6,0,-16,-19,45,-3,19,-3}})
sequence("listen",100,{
 {12,-41,1,-22,-9,0,7,0,-10,-23,53,-2,21,0},
 {9,-46,0,-24,-9,0,7,0,-11,-25,56,-2,20,-2},
 {4,-49,-2,-26,-9,0,7,0,-13,-26,57,-3,21,-3},
 {6,-48,-2,-26,-9,0,7,0,-14,-23,56,-6,25,-2}})
sequence("wade",91,{
 {10,-44,0,-24,11,0,-11,1,-9,-24,56,-9,23,0},
 {8,-43,0,-23,6,0,-12,3,-11,-23,57,-10,21,-1},
 {7,-45,-1,-24,1,0,-7,5,-13,-23,58,-9,20,-2},
 {7,-46,-1,-25,-5,0,5,3,-13,-25,58,-10,20,-2},
 {9,-45,0,-24,-11,1,11,0,-10,-25,58,-10,22,-3},
 {11,-43,1,-23,-12,3,6,0,-8,-24,59,-7,25,-1},
 {12,-43,2,-22,-6,5,0,0,-7,-23,58,-6,26,2},
 {10,-45,0,-24,6,3,-6,0,-8,-25,58,-8,24,1}})
sequence("set",115,{
 {4,-47,-1,-25,-9,0,8,0,-14,-22,55,-11,23,-1},
 {1,-45,-5,-24,-11,0,8,0,-17,-19,54,-17,25,-2},
 {-3,-44,-6,-24,-13,0,8,0,-19,-21,50,-27,22,-5},
 {0,-47,-5,-23,-13,0,8,0,-16,-27,57,-37,24,-5},
 {7,-48,-1,-24,-13,0,11,3,-10,-32,65,-39,27,-3},
 {13,-45,3,-23,-13,0,16,1,-1,-35,77,-34,29,1},
 {17,-40,6,-21,-13,0,19,0,9,-34,86,-28,27,3}})
sequence("reap",46,{
 {21,-39,8,-20,-11,0,19,0,15,-32,93,-23,25,4},
 {21,-38,9,-19,-11,0,19,0,17,-30,96,-14,25,5},
 {17,-40,6,-21,-11,0,19,0,11,-28,88,-13,26,3},
 {10,-42,2,-23,-11,0,16,0,2,-27,76,-14,23,2},
 {4,-44,-4,-24,-12,0,12,0,-10,-23,63,-13,24,-3},
 {-4,-40,-8,-21,-14,0,9,0,-18,-18,50,-12,22,-6}})
sequence("haul",170,{
 {-6,-39,-10,-21,-14,0,8,0,-20,-17,45,-6,21,-6},
 {-5,-37,-9,-20,-13,0,9,0,-18,-18,46,-2,21,-5},
 {0,-36,-6,-20,-12,0,7,0,-15,-19,48,-3,21,-3},
 {5,-39,-3,-21,-9,0,7,0,-13,-20,51,-4,19,-3},
 {8,-41,0,-22,-8,0,6,0,-11,-21,54,-6,21,-1}})
sequence("break",125,{
 {1,-38,-4,-20,-10,0,8,0,-13,-25,51,-22,21,-3},
 {-9,-39,-7,-22,-12,0,9,1,-16,-25,43,-24,19,-5},
 {-7,-36,-6,-19,-11,0,8,0,-17,-17,40,-10,19,-5},
 {4,-35,-2,-19,-9,0,7,0,-12,-18,47,-5,21,-3}})
sequence("collapse",120,{
 {5,-36,-4,-17,-12,0,9,0,-13,-18,39,-4,22,-2},
 {10,-31,-6,-14,-14,0,7,1,-8,-13,40,-3,22,-1},
 {15,-25,-6,-11,-18,0,-3,1,-3,-8,47,-2,23,1},
 {22,-16,-5,-8,-20,1,-11,1,3,-6,52,-3,24,4},
 {25,-8,-4,-5,-22,0,-13,1,6,-3,55,-2,23,6},
 {26,-7,-3,-4,-22,0,-14,0,4,-2,55,-2,22,6}})
for _,span in ipairs(tags) do sp:newTag(span[1],span[2]).name=span[3] end
local ls={}
for j,key in ipairs{"Far trouser and clog","Waterlogged coat","Far sleeve","Bleached face and salt beard","Rake and bound haft","Near shoulder and bracing hand","Lint, tooth glint and droplets","Heart","Crown","Hilt","Tip","Near hand","Far hand","Near sole","Far sole"} do
 local layer=j==1 and sp.layers[1] or sp:newLayer()
 layer.name=key layer.isVisible=j<8 ls[j]=layer
end
local I
local function select(j,f)
 local layer=ls[j]
 I=layer:cel(f) and layer:cel(f).image or sp:newCel(layer,f,Image(sp.spec)).image
end
local function n(z) return math.floor(z+.5) end
local function p(x,y,k)
 x,y=n(x)+56,n(y)+88
 if x>=0 and x<176 and y>=0 and y<88 then I:drawPixel(x,y,C[k] or k) end
end
local function line(x,y,u,v,k)
 local len=math.max(1,n(math.max(math.abs(x-u),math.abs(y-v))))
 for j=0,len do p(x+(u-x)*j/len,y+(v-y)*j/len,k) end
end
local function mark(x,y,data)
 for j,s in ipairs(data) do for t=1,#s do
  local k=s:sub(t,t)
  if C[k] then p(x+t-1,y+j-1,k) end
 end end
end
local function bar(x,y,u,v,amount,tone)
 local d=math.max(1,math.sqrt((u-x)^2+(v-y)^2))
 local lx,ly=(v-y)/d,(x-u)/d
 local w=#tone
 for a=0,amount*3 do
  local q=a/3
  local dx,dy=lx*(q-amount*.5),ly*(q-amount*.5)
  line(x+dx,y+dy,u+dx,v+dy,tone:sub(1+math.floor(q*(w-1)/amount),1+math.floor(q*(w-1)/amount)))
 end
end
local function foot(x,y,u,v,near)
 local k=(x+u)*.5+5
 local h=(y+v)*.5
 if y> -11 then k=(x+u)*.5 h=y-4 end
 bar(x,y,k,h,7,near and "#13421#" or "#0111#")
 bar(k,h,u,v-3,5,near and "#16530#" or "#0341#")
 mark(u-3,v-5,near and {".cbbba...","cdbbbca..","accbbddb.","#ccccaadba","##########"} or {".aaaab...","aabbbba..","#abbabaa.","#baabaaba","#########"})
end
local face={"....#34765#....","...#4778776#...","..#755677886#..","..#6654557776#.","..#4222333455#.",
 ".#5456333g6ll7.",".#43155g42g1ke.","..#a4155j5g3i7.","..#gj4643555i78","...#gj4334651#.",
 "....#g2j55gi3#.",".....#g32j653#.","......#g6665#..",".......#5641...","........#65...."}

for f,row in ipairs(rows) do
 local x,y,u,v,a,b,c,d,j,k,m,z,dist,drag=table.unpack(row)
 local tx,ty=n((x+u)*.5),n((y+v)*.5)
 local length=math.sqrt((m-j)^2+(z-4-k)^2)
 local dx,dy=(m-j)/length,(z-4-k)/length
 local gx,gy=n(j+dist*dx),n(k+dist*dy)
 local ex,ey=x-7,y+10
 local live=row.name=="reap" and m<=88
 select(1,f)
 foot(u,v,c,-d,false)
 foot(u-3,v,a,-b,true)
 select(2,f)
 bar(u,v-1,x-5,y+6,13,"#ghhhi22g0#")
 -- Hem is field-stitched, with a parted side for stepping in the sluice.
 for q=-8,6 do
  local h=5+math.abs(q)%4
  line(u+q,v-5,u+q+drag,v+h,q%4==0 and "h" or "g")
  p(u+q+drag,v+h,q%3==0 and "4" or "i")
 end
 bar(u-7,v-2,u+7,v,4,"#bcdb#")
 mark(u-2,v-3,{"aaaaa","adeda","acaba","accba","aaaaa"})
 bar(x-10,y+4,x-1,y+8,5,"#nopoo#")
 line(x-8,y+3,u-8+drag,v+4,"q")
 line(x-10,y+4,u-9+drag,v+9,"o")
 for q=0,3 do line(u+q,v-7,u+2+q,v-9,"1") end
 if v> -10 then bar(u,v-1,x-4,y+2,8,"#ghijh0#") end
 select(3,f)
 -- Far arm slides out along the wood through the stop and hook.
 local elbow_x,elbow_y=n((x+gx)*.5+1),n((y+6+gy)*.5+5)
 bar(x-2,y+5,elbow_x,elbow_y,6,"#hg11#")
 bar(elbow_x,elbow_y,gx,gy,4,"#5341#")
 mark(gx-1,gy-3,{"3455.","45564","43433","2231.","01..."})
 select(4,f)
 bar(x-8,y+9,x-3,y+1,7,"#012430#")
 line(x-9,y+7,x-3,y+6,"p")
 mark(x-7,y-7,face)
 if row.name=="listen" or row.name=="set" then p(x+5,y-1,"9") end
 if row.name=="collapse" then line(x+1,y-2,x+5,y-1,"1") end
 select(5,f)
 bar(j-8*dx,k-8*dy,m,z-4,4,"#bcde0#")
 for q=3,23,5 do line(m-dx*q,z-6-dy*q,m-dx*q,z-3-dy*q,"a") end
 -- Flat scoop and six staggered tines, with the rusted tooth leading inward.
 mark(m-9,z-8,{"......###....",".....#375#...","...##24675#..","..#4675765#..","#..13j5j5j4#.",
  ".#01g5545j4#.",".#2gj555jgg#.","..#44g3i44#..","...#6.3.3#...","...#..#.1...."})
 line(m-7,z-3,m-10,z-3,"6") p(m-10,z-4,"8")
 select(6,f)
 mark(gx-2,gy-2,{"25.55.","467663","543635","1.245."})
 p(gx+1,gy-1,"7")
 local hu=n((ex+j)*.5-5)
 local hv=n((ey+k)*.5+6)
 bar(ex,ey,hu,hv,7,"#123iiig0#")
 bar(hu,hv,j,k,5,"#35652#")
 mark(ex-5,ey-3,{"...33ii3..","..4555ij4.","#3g4311i3.","#g3ijjhi31","..ghggghg."})
 mark(j-3,k-3,{"..56.6.","1577575","4636555","3564645",".346554","..2311."})
 mark(ex-4,ey,{"..552.","g77664","i4hi52",".2hi1."})
 line(ex-2,ey+5,hu-1,hv,"i")
 if v< -11 then
  line(u+2,v-4,u+4+drag,v+5,"i")
  line(u+4,v-3,u+6+drag,v+7,"h")
  line(u-6,v+1,u-6+drag,v+7,"4")
  p(u-3,v+5,"7")
 end
 select(7,f)
 if row.name=="idle" and m<63 then
  mark(m-16,z-4,{"....h.jjj.","..gi6gghg.","ggighg4133"})
 end
 if row.name=="set" or live then
  line(m-7,z-6,m,z-8,live and "9" or "e")
  p(m-8,z-6,"9")
  if live then line(m+6,z+1,m+14,z-1,"k") end
 end
 for idx,pt in ipairs{{tx,ty},{x,y},{m,z-8},{m-8,z-3},{j,k},{gx,gy},{a,-1-b},{c,-1-d}} do
  select(7+idx,f)
  p(pt[1],pt[2],ink.rgba(idx==4 and live and 255 or 14,160,idx,255))
 end
end
sp:saveAs(out)
print("Saved",out,#rows,"frames",#ls,"layers")
sp:close()
