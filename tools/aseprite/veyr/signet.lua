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
start(192,64)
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

layer("01 • Chased steel / landmarks")
local function badge(i)
 O,P=i*16,0
 bead(8,8,7,7,void);orb(8,8,7,"764131")
end
badge(0)
for j=0,3 do r(4+j*2,3+abs(2-j),1,6,gilt) end
r(4,8,7,3,lit);r(6,9,4,4,gilt);l(9,10,13,6,lit);p(6,8,ink);p(7,9,ink)
badge(1)
r(8,2,1,11,gilt);r(5,12,7,1,lit);l(2,6,14,4,gilt)
for j=-1,1,2 do
 local x=8+j*4;local y=6-j;l(x,y,x-2,y+3,lit);l(x,y,x+2,y+3,lit);r(x-2,y+3,5,1,gilt)
end
badge(2)
for j=0,2 do r(4+j*3,3,2,4,lit) end
r(4,6,9,2,gilt);r(5,8,7,5,chip);r(7,7,2,6,ink);p(8,9,bone)
badge(3)
bead(8,7,3,4,gilt);r(4,9,9,2,lit);r(7,11,3,2,gilt);r(7,4,1,5,bone);p(8,2,lit)
badge(4)
for j=0,7 do r(4,4+j,9-j%3,1,salt);p(5,4+j,bone) end
r(7,5,4,1,ink);r(7,7,3,1,ink);bead(10,10,2,2,red);p(10,10,lit)
badge(5)
r(3,6,10,5,chip);r(5,7,6,4,ink);l(5,11,3,13,lit);l(4,5,6,3,gilt);l(10,3,12,5,gilt);p(8,8,lit)
badge(6)
l(4,9,7,12,bone);l(7,12,13,4,bone);p(10,7,lit)
badge(7)
ring(8,8,5);l(7,6,7,10,lit);p(9,8,bone)
done()
layer("02 • Linework / broken arc and speaker tab")
for j=0,4 do r(5+j*6,19,4,1,gilt);r(6+j*6,21,2,1,chip) end
for j=0,8 do r(44-j,17+j,2,1,salt);r(54+j,17+j,2,1,salt) end
done()
layer("03 • Letterpress / individual counters / AL tuck")
-- Native 20 px cap height. The title is the only fixed wordmark.
local gold="ffdfa7"
local function stem(x,top,btm,w)
 r(x-2,top,w+4,1,bone);r(x-1,top+1,w+2,1,gold);r(x,top+1,w,btm-top,gold)
 r(x-1,btm-1,w+2,1,gilt);r(x-2,btm,w+4,1,lit);r(x+w-1,top+2,1,btm-top-2,gilt)
end
local function roundback(x,y,w,h,side)
 for j=0,h do local d=round(w*math.sqrt(1-(2*j/h-1)^2))
  local b=abs(j-h*.5)>.35*h and 3 or 4
  r(x+d*side-(side>0 and b or 0),y+j,b,1,j>h*.7 and gilt or gold)
 end
end
local function curve(x,edge)
 r(x,32,edge,2,gold);r(x,51,edge,2,lit)
end
local function A(x)
 for j=0,20 do
  r(x+8-floor(j*.4),32+j,2,1,gold);r(x+8+floor(j*.4),32+j,4,1,j>16 and lit or gold)
 end
 r(x+3,45,13,2,gold);r(x-1,52,7,1,lit);r(x+13,52,9,1,lit);r(x+7,32,3,1,bone)
end
roundback(11,32,10,20,-1);curve(10,7)
for i=0,4 do l(16-i,32,17,37,gold);l(17-i,52,17,47,lit) end
A(19)
stem(46,32,52,4);r(39,32,18,2,bone)
for j=0,4 do r(39,32+j,5-j,1,gold);r(52+j,32+j,5-j,1,gold) end
stem(60,32,52,4);stem(73,32,52,4);r(64,41,9,2,gold)
stem(82,32,52,4);curve(86,11);r(86,41,8,2,gold);r(92,39,2,6,gold)
for j=0,4 do r(92+j,32+j,5-j,1,gold);r(92+j,52-j,5-j,1,lit) end
stem(101,32,52,4);curve(104,7);roundback(111,32,9,20,1)
stem(124,32,52,4);r(127,32,8,2,bone);r(127,42,7,2,gold);roundback(134,32,7,11,1)
for j=0,9 do r(131+j,43+j,4,1,j>6 and lit or gold) end
A(143)
stem(166,32,52,4);r(170,51,11,2,lit)
for j=0,5 do r(176+j,52-j,6-j,1,gold) end
done()
save("signet")
