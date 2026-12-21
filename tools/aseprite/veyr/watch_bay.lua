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
start(192,128)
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

layer("01 • Order of repair / interlocked teeth")
for i=0,6 do
 for j=-1,6 do
  local x=4+14*j+7*(i%2)
  if x>=2 and x<=82 then
   block(x,12+7*i,14,7)
   r(x+1,13+7*i,12,2,chip)
   if x>48 then r(x+1,13+i*7,12,4,"43384b") end
  end
 end
end
for j=0,6 do
 local x=42-(j%3)*5
 l(x,12+7*j,x-5,19+7*j,ink)
 l(x-1,12+7*j,x-6,19+7*j,salt)
 r(x-6,18+7*j,7,2,ink)
end
for j=0,3 do block(24+9*j,24,9,5) end
window(43,21,7,18,ink,red);r(42,40,9,1,lit)
for j=0,5 do
 local x=9+j*14;block(x,4,9,9);r(x+1,6,3,6,mid[2])
end
for j=0,1 do beam(5+j*70,58,21+j*47,35);beam(22+j*44,37,22+j*44,61) end
beam(13,35,78,35)
for j=0,8 do block(96+8*j,54-j*4,10,6) end
pier(163,16,15,45,near)
window(166,23,9,21,void,fire);lamp(170,34)
l(156,46,163,17,gilt);bead(163,17,1,4,lit)
for j=0,7 do
 local x=100+j*8;beam(x,37-4*j,x,56-4*j)
end
beam(98,38,163,6);beam(97,44,161,12)
for j=0,6 do l(161+j,13,172+j,4,dark) end
for j=0,4 do l(164+j*3,11,161+j*3,2,ink) end
r(161,2,13,1,gilt);r(163,9,14,2,ink);r(166,6,7,2,fire);r(167,5,4,3,lit)
done()
layer("02 • Watch bay / foreshortened sides / cantilever")
for i=0,3 do local x=i*29;local dx=4-i*3
 beam(x+3,103,x+22,103);beam(x+5,103,x+13,113);beam(x+20,103,x+14,113)
 for y=0,13 do r(x+3+floor(y*.23),90+y,22-floor(y*.46),1,iron) end
 r(x+4,87,20,14,ink)
 r(x+7+dx,88,13,11,"604047")
 r(x+8+dx,90,11,6,fire);r(x+9+dx,91,9,4,lit)
 for j=0,2 do r(x+8+dx+4*j,88,2,11,ink) end
 for j=0,8 do
  local k=round(j*1.39)
  r(x+13+dx-k,78+j,1+k*2,1,ink);r(x+13+dx-k,78+j,k,1,j%3==2 and mid[2] or near[2])
 end
 l(x+13+dx,73,x+13+dx,80,iron);p(x+13+dx,72,gilt)
end
done()
layer("03 • Counterseal / receiving guard")
local function guard(x,y,sign)
 spire(x,y,5,9,ink,iron,gilt);r(x-4,y+9,9,6,ink);r(x-3,y+11,3,1,lit)
 r(x-4,y+15,9,12,ink);r(x-5,y+16,9,4,mid[2])
 for k=0,5 do r(x+2-k,y+20+k,4+k,1,k%2==0 and iron or dark) end
 r(x-4,y+27,3,5,dark);r(x+1,y+27,3,5,ink)
 ring(x+2,y+19,3)
 stroke=nil
 for k=0,1 do l(x-4,y+17+k,x-9,y+20+k,chip);l(x-9,y+20+k,x-13,y+17+k,gilt) end
 if sign then r(x-16,y+13,7,5,bone);bead(x-13,y+16,1,1,red);p(x-13,y+16,gilt) end
end
guard(142,87,false);guard(175,87,true)
done()
layer("04 • Double impression, lost name and patched tab")
for x=119,151,19 do
 bead(x,72,8,7,"69202a");bead(x-1,71,6,6,red);ring(x,71,4)
 r(x-1,65,2,13,"bd5537");p(x-1,66,lit)
end
for i=0,2 do
 local x=152+i*2;local y=76-i*4
 r(x,y,28,6,ink);r(x+1,y+1,26,4,salt)
 for k=0,9 do r(x+4+2*k,y+2,1,1+rng(2),iron) end
end
done()
save("watch_bay")
