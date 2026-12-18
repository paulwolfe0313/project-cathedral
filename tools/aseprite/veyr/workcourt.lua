-- Veyr, watch above the south gate. New masters only; edits live in Aseprite.
local dir=app.params.dir.."/"
local S,I,L
local O,P=0,0
local floor,abs,sin,cos,pi,min,max=math.floor,math.abs,math.sin,math.cos,math.pi,math.min,math.max
local cache={}
local function C(v)
 if type(v)=="number" then return v end
 if not cache[v] then cache[v]=app.pixelColor.rgba(tonumber(v:sub(1,2),16),tonumber(v:sub(3,4),16),tonumber(v:sub(5,6),16),tonumber(v:sub(7,8),16) or 255) end
 return cache[v]
end
local function round(x) return floor(x+.5) end
local function p(x,y,c)
 x,y=round(x+O),round(y+P)
 if x>=0 and y>=0 and x<I.width and y<I.height then I:drawPixel(x,y,C(c)) end
end
local function r(x,y,w,h,c)
 x,y=round(x+O),round(y+P)
 if w<=0 or h<=0 then return end
 local col=C(c)
 for b=max(y,0),min(y+round(h)-1,I.height-1) do for a=max(0,x),min(x+round(w)-1,I.width-1) do I:drawPixel(a,b,col) end end
end
local function l(x,y,a,b,c)
 local n=max(1,round(max(abs(a-x),abs(b-y))))
 for j=0,n do p(x+(a-x)*j/n,y+(b-y)*j/n,c) end
end
local function bead(x,y,a,b,c)
 for j=-b,b do local k=floor(a*math.sqrt(max(0,1-j*j/b/b))+.23);r(x-k,y+j,2*k+1,1,c) end
end
local function orb(x,y,z,c)
 for i=0,round(z*9) do p(x+cos(i*.69813/z)*z,y+sin(i*.69813/z)*z,c) end
end
local function start(w,h) S=Sprite(w,h,ColorMode.RGB);L=nil end
local function layer(name)
 O,P=0,0
 L=L and S:newLayer() or S.layers[1];L.name=name
 I=Image(S.spec)
end
local function done()
 if L:cel(1) then L:cel(1).image=I else S:newCel(L,1,I,Point(0,0)) end
end
local function save(name)
 S:newTag(1,1).name=name
 local path=dir..name..".aseprite";assert(not app.fs.isFile(path),"Existing master protected")
 S:saveAs(path); S:close()
end
local seed=1409
local function rng(n) seed=(seed*16807)%2147483647 return floor(seed*n/2147483647) end
local function pick(t) return t[1+rng(#t)] end
local function blend(a,b,f)
 local v=0
 for j=1,5,2 do local h=tonumber(a:sub(j,j+1),16);v=v*256+round(h+(tonumber(b:sub(j,j+1),16)-h)*f) end
 return ("%06x"):format(v)
end
local ink,void,iron,slate,edge,fire,lit,gilt,bone,red="12101b","090b14","282538","464055","776274","da6138","ffcb75","c59255","ffebba","932f2a"
local function lamp(x,y)
 r(x-1,y-1,3,4,"8c4230");r(x,y-1,1,3,lit);p(x,y,bone)
end
local function cross(x,y,k,c)
 r(x,y-k*2,1,k*4,c);r(x-k,y-k,1+k*2,1,c);p(x,y-2*k,"ffd089")
end
local function window(x,y,w,h,dark,glass)
 for i=0,w-1 do local dy=abs(i-floor(w/2)); r(x+i,y+dy,1,h-dy,dark) end
 l(x,y+h,x+w,y+h,edge)
 for k=1,w-2,2 do r(x+k,y+2+abs(k-floor(w/2)),1,h-3-abs(k-floor(w/2)),glass) end
end
local function spire(x,y,w,h,c,d,e)
 for j=0,h do local b=round(w*(j/h)^1.45)
  r(x-b,y+j,b*2+1,1,c); r(x-b,y+j,b,1,d)
  if j%7==0 and b>1 then r(x-b-1,y+j,2*b+3,1,c);r(x-b,y+j-1,b,1,e) end
  if j%4~=0 then p(x-b,y+j,e) end
 end
 cross(x,y-2,1,c)
end
local function pier(x,y,w,h,pal)
 local A,B,D,F=table.unpack(pal)
 r(x,y,w,h,A);r(x+1,y,w*.58,h-1,B);r(x+1,y,1,h-1,D)
 for b=5,h-4,5 do r(x+1,y+b,w-2,1,A);r(x+1+(b%2)*3,y+b-3,1,3,A) end
 for _,t in ipairs({0,h-4}) do r(x-1,y+t,w+2,3,A); r(x-1,y+t,w,1,F) end
end
local function tower(x,y,w,h,pal,flag)
 local A,B,D,F=table.unpack(pal)
 x,y=round(x+O),round(y+P);local t=y-h
 pier(x-w,t,2*w+1,h,pal)
 for i=-w+2,w-2,4 do r(x+i,t+4,2,5,A); if rng(3)==0 then p(x+i,t+7,lit) end end
 r(x-w-2,t-3,2*w+5,5,A);r(x-w-2,t-3,2*w+2,1,D)
 for i=-w-1,w+1,4 do r(x+i,t-6,2,4,B);r(x+i,t-6,2,1,F);r(x+i,t,2,4,A) end
 if w>5 then r(x-w+2,t-9,2*w-3,6,A);spire(x,t-10-w*2,w-1,w*2,A,B,D) end
 if flag then
  local b=w>5 and t-12-w*2 or t-6
  r(x,b-11,1,14,A); r(x+1,b-9,8,4,red);r(x+1,b-8,5,1,gilt);p(x,b-11,lit)
 end
end

-- Work benches and rooms seen through apertures. 96 by 80, aligned to bottom.
local far={"4f3648","825157","b67560","ffc37c"}
local mid={"282336","594053","8c5d59","e09a69"}
local near={"141525","363248","69515a","bb8164"}
start(384,400)
local dark,chip,salt,clay,warm,coat,hair,skin,dead="211d2c","635469","c29b85","894142","df9461","454255","29202a","d68b65","818590"
local function bay(i)
 O,P=(i%4)*96,floor(i/4)*80
end
local function beam(x,y,a,b)
 for j=0,2 do l(x,y+j,a,b+j,j==0 and "956455" or ink) end
 p(a,b+1,gilt);p(x,y+1,gilt)
end
local function board(x,y,w,h)
 r(x,y,w,h,ink)
 for j=2,h-2,5 do r(x+2,y+j,w-4,4,j%2==1 and "472c32" or "57363a");r(x+2,y+j,w-4,1,"7a4f45") end
 for _,u in ipairs({x+2,x+w-3}) do p(u,y+3,lit);p(u,y+h-4,gilt) end
end
local function ring(x,y,z)
 orb(x,y,z,gilt);r(x-2,y,5,1,lit)
 for j=-2,2,2 do p(x+j,y-1,gilt) end
end
local function wheel(x,y,z)
 bead(x,y,z,z,ink);bead(x,y,z-2,z-2,near[2])
 for j=0,7 do l(x,y,x+(z-2)*cos(j*pi/4),y+(z-2)*sin(j*pi/4),ink) end
 orb(x,y,z-1,chip);bead(x,y,2,2,ink);p(x,y,bone)
end
local function block(x,y,w,h)
 r(x,y,w,h,ink);r(x+1,y+1,w-2,h-2,near[3]);r(x+1,y+1,4,h-2,chip);r(x,y,w-2,2,salt)
 for i=1,w,4 do p(x+i,y+1+rng(h-3),near[2]) end
end
local function sack(x,y)
 bead(x,y,8,8,ink);bead(x-1,y-1,6,7,"966650");bead(x-3,y-4,3,3,salt)
 r(x-2,y-10,4,4,clay);r(x-3,y-8,6,1,gilt);orb(x+2,y+1,3,ink);p(x+2,y+1,gilt)
end
local function home(x,y,w,h)
 pier(x+2,y-h,w-4,h,near)
 board(x-2,y-h-3,w+4,21)
 for side=0,1 do local q=x+side*(w-7);beam(q,y-h+28,x-2+side*w,y-h+14) end
 window(x+4,y-20,9,20,void,mid[2]); window(x+1,y-h,9,14,ink,lit)
 for j=0,2 do r(x+12+j*4,y-h+1,3,13,iron);p(x+13+j*4,y-h+6,warm) end
 beam(x+12,y-h+9,x+24,y-h+5)
 for j=-5,15 do local d=round(w*.5*(j+5)/20)
  r(x+w*.5-d,y-h-18+j,2*d+1,1,j%4==0 and ink or j%2==0 and "773843" or "552e3c")
  p(x+w*.5-d,y-h-18+j,warm)
 end
 r(x-3,y-h-4,w+6,3,ink);r(x-4,y-h-5,w+8,1,salt)
end
layer("01 • Upper town / timber, stair court, oven")
bay(0)
home(39,77,26,48)
for i=0,5 do block(9+i*4,73-4*i,10,6) end
home(5,50,25,24);beam(4,49,41,49)
home(63,79,28,36)
for j=0,2 do r(64+6*j,9,5,27,ink);r(65+6*j,10,2,24,chip);r(63+6*j,8,7,3,mid[2]);p(64+6*j,8,lit) end
l(6,35,48,46,ink)
for j=0,3 do local x=14+j*6;r(x,37+j,5,11-j%2*3,j==0 and red or salt);r(x+1,38+j,1,8,chip) end
window(69,60,15,15,ink,fire);bead(76,72,4,2,lit);beam(57,56,93,56)
bay(1)
for _,x in ipairs({14,79}) do pier(x,33,6,46,mid) end
for j=0,76 do
 local y=26+round(6*sin(pi*j/76))
 r(10+j,y,1,7+round(2*sin(pi*j/6)),floor(j/7)%2==0 and clay or "9e6958")
 p(10+j,y,warm);p(10+j,y+7,ink)
end
for j=0,4 do local x=24+j*11;l(x,39,x,48,ink);r(x,48,4,1,gilt);p(x+3,47,lit) end
board(20,61,56,18)
for j=0,2 do bead(28+13*j,60,6,3,gilt);r(25+13*j,59,5,1,bone) end
board(58,51,21,11);for j=0,4 do r(60+j*4,53,1,7,gilt) end
bay(2)
beam(2,56,88,57);board(20,48,60,17);sack(33,44);sack(51,43);sack(68,46);sack(44,34)
for _,x in ipairs({26,69}) do wheel(x,67,11) end
ring(48,57,6)
bay(3)
for x=7,74,30 do beam(x,75,x+12,51);beam(x+12,51,x+17,75) end
beam(3,49,93,49)
block(8,34,23,15);block(35,29,17,20);block(57,40,27,9)
for i=0,2 do l(19+6*i,34,21+6*i,30,ink);p(21+6*i,30,bone) end
l(60,42,73,33,ink);beam(70,31,77,37);r(4,76,84,2,dark);r(4,76,71,1,gilt)
done()
layer("02 • Horse yard / gates, arrows and signal basket")
bay(4)
for j=0,6 do
 local x=19+j*9;r(x,36,5,38,dark);p(x,36,gilt)
end
for _,x in ipairs({5,40,87}) do pier(x,28,5,50,mid) end
beam(4,28,92,28);beam(1,25,56,15);beam(58,15,94,26)
for j=0,1 do beam(15,54+j*13,85,54+j*13) end
board(7,63,22,13)
for j=0,2 do orb(13+j*10,39,4,edge);l(13+j*10,42,10+j*10,52,ink) end
for j=0,4 do beam(52+j*7,74,51+j*7,51) end
bay(5)
for j=0,4 do
 local x=7+j*19;beam(x,40,x,57)
 if j<4 then beam(x,55,x+19,40);beam(x,40,x+19,55) end
end
for j=0,1 do beam(3,39+j*17,90,39+j*17) end
for _,x in ipairs({8,75}) do pier(x,58,10,22,near);pier(x+1,24,6,20,mid);lamp(x+4,23) end
for i=1,8 do r(15+i*8,59,5,2,near[3]) end
for j=0,2 do r(10+j,34,2,5,salt);r(9+j*3,31,1,4,salt) end
bay(6)
for _,x in ipairs({18,64}) do pier(x,29,11,50,mid) end
beam(15,28,81,28);beam(41,29,42,39);beam(57,29,54,38)
for j=0,16 do local u=round(6+8*(j/16)^2)
 r(46-u,37+j,2*u+1,1,ink);r(47-u,37+j,u+3,1,"80433e");p(49-u,37+j,gilt) end
r(29,53,34,3,ink);r(32,53,28,1,gilt);bead(46,58,3,2,gilt);ring(46,43,4)
for x=26,64,3 do r(x,20,1,7,ink);p(x,19,gilt) end
bead(45,24,4,2,lit)
bay(7)
for s=-1,1,2 do local x=45+s*19
 board(x-9,32,18,46)
 for j=-2,2 do
  l(x+j*3,70,x+j*4+4,24-j*s,gilt)
  bead(x+j*4+4,22-j*s,1,4,ink);p(x+j*4+4,19-j*s,lit)
  l(x+j*3,66,x+j*3+s*3,71,red)
 end
 beam(x-10,47,x+10,47)
end
pier(42,42,7,36,near);lamp(45,39);r(41,33,9,3,ink)
done()
layer("03 • Names under numbers / decree and restricted keys")
bay(8)
board(2,12,92,64)
for i=0,3 do
 local x=15+i*21
 l(x-6,19,x+5,28,lit);l(x+2,20,x-3,27,gilt)
 if i<2 then beam(x-2,19,x-6,22) else orb(x+1,25,4,gilt) end
 for j=0,4 do
  local y=33+j*7
  r(x-8,y,15,6,ink);r(x-7,y+1,12,3,j==4 and chip or gilt)
  for k=1,8 do if rng(3)>0 then p(x-6+k,y+2,ink) end end
 end
end
r(11,30,53,1,gilt)
bay(9)
board(4,18,86,57)
r(9,22,43,49,salt);ring(31,30,7)
for j=0,8 do r(13,40+3*j,12+rng(20),1,mid[2]);p(48,40+3*j,red) end
for j=0,2 do local x=59+11*j
 r(x-2,28,6,3,ink);orb(x,34,4,gilt);r(x,38,2,13+6*j,gilt)
 for i=0,1 do r(x+1,46+i*4+j*6,4,2,salt) end
end
l(55,24,85,24,gilt);r(72,22,2,49,iron);r(77,64,11,4,red)
bay(10)
board(6,9,80,69)
bead(47,30,12,14,ink);bead(48,29,10,12,"976150");bead(48,28,8,10,gilt)
r(41,27,6,2,dark);r(51,27,5,2,dark);r(48,28,2,6,lit);r(46,35,6,1,ink)
for j=-2,2 do r(47+j*4,12-abs(j),2,9,gilt);p(47+j*4,11-abs(j),bone) end
r(35,19,24,4,gilt);r(39,21,15,1,lit)
for j=0,21 do r(36-j,39+j,23+2*j,1,j%5==4 and "794338" or "A57152");p(36-j,39+j,lit) end
ring(48,47,5)
for j=0,2 do for k=0,19 do r(13+k*3,63+j*4,1+rng(3),1,salt) end end
bay(11)
board(3,15,90,61);r(8,19,58,52,"bb9164")
for j=0,10 do l(38,45,38+cos(j*pi/5.5)*20,45+sin(j*pi/5.5)*20,"91563b") end
for j=0,3 do orb(38,45,6+j*5,j==3 and ink or clay) end
r(35,42,7,6,ink);r(38,40,1,8,bone)
board(70,20,18,52);r(75,23,6,45,iron);ring(78,44,6);r(75,46,8,9,red)
done()
layer("04 • Counter, courier and ration line")
bay(12)
board(3,58,91,19)
for j=0,5 do local x=8+5*j;r(x,49,4,9,gilt);p(x+1,50,bone) end
for j=0,4 do r(42,56-j*3,21,2,j%2==1 and gilt or salt);r(45,56-j*3,6,1,ink) end
r(70,42,13,15,dark);bead(76,39,5,6,ink);bead(74,39,2,4,chip);r(67,54,19,3,gilt)
r(22,61,48,12,gilt);for i=0,3 do l(27+i*11,63,33+i*11,71,dark) end
l(32,63,27,71,dark);ring(53,66,5)
bay(13)
board(12,23,71,56);r(17,28,60,46,salt)
for j=0,5 do l(23,38+j*6,40+j,38+j*6,chip);l(54,38+j*6,73,38+j*6,chip) end
ring(46,34,6)
for x=20,60,20 do l(x,56,x+7,62,mid[2]);l(x+7,62,x+14,56,mid[2]);r(x+1,66,14,2,clay) end
bead(71,62,7,7,red);orb(71,62,5,fire);r(70,58,2,9,gilt)
bay(14)
board(6,42,81,22);block(20,25,46,19)
beam(13,42,34,21);beam(73,42,59,24)
for x=12,78,14 do wheel(x,70,8) end
bay(15)
for x=7,87,20 do r(x,6,2,42,ink);r(x+1,6,1,42,chip);beam(x-3,44,x+5,44) end
for j=0,5 do beam(8+j*2,39+j*4,26-j*2,46+j*2) end
block(16,62,58,17);beam(48,61,59,46);beam(55,43,64,50)
for j=0,2 do r(23+5*j,58,2,8,ink);p(23+5*j,57,gilt) end
l(47,26,65,25,gilt);l(56,25,56,16,ink);r(54,12,6,5,iron)
for x=46,65,19 do l(x,26,x-5,35,gilt);l(x,26,x+5,35,gilt);bead(x,36,7,2,gilt) end
done()
layer("05 • Crossbows, pennons, capstans, tally and gold leaf")
bay(16)
for j=0,8 do local x=9+j*9
 r(x,32+rng(6),1,40,ink);bead(x,33,1,4,ink);p(x,30,lit)
 bead(x+3,49,3,4,ink);bead(x+4,54,5,3,iron)
 r(x+2,49,3,1,gilt);r(x+1,53,6,12,ink);r(x+3,56,3,4,red)
end
beam(3,63,92,63);r(4,66,88,12,dark);r(5,69,82,2,chip)
bay(17)
board(6,48,81,29)
for i=0,7 do local x=10+i*10
 l(x,32,x+6,42,gilt);l(x+3,40,x+6,42,gilt);l(x+6,42,x+6,38,gilt)
end
for j=0,2 do ring(25+j*22,61,8) end
bay(18)
for j=0,1 do beam(16,24+j*3,88,24+j*3) end
beam(33,70,34,13);beam(34,52,56,27);wheel(34,25,9)
l(72,26,72,59,gilt);l(83,26,83,59,chip);block(62,59,29,14)
for s=0,2 do r(6,69+s*3,39,3,ink);r(7,69+s*3,37,1,salt) end
bay(19)
board(5,21,84,56)
for j=0,10 do r(12,27+j*4,50+rng(21),1,salt) end
r(19,36,55,30,bone)
l(19,36,46,52,mid[2]);l(46,52,74,36,mid[2]);bead(46,53,6,6,red);orb(46,53,4,fire);r(45,49,2,8,gilt)
done()
layer("Guide • 96x80 lower sill / hidden")
for j=0,19 do bay(j);l(0,78,95,78,lit);p(48,79,red) end
done();L.isVisible=false
save("workcourt")
