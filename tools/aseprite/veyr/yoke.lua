-- Veyr, watch above the south gate. New masters only; edits live in Aseprite.
local dir=app.params.dir.."/"
local S,I,L
local f=1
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
 if L:cel(f) then L:cel(f).image=I else S:newCel(L,f,I,Point(0,0)) end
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
start(112,64)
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

local function shape(x,y,map,tab)
 for j,v in ipairs(map) do for k=1,#v do local q=tab[v:sub(k,k)];if q then p(x+k-1,y+j-1,q) end end end
end
local tex={X=void,h=ink,H=clay,t=salt,v="8e5142",d=dark,A=gilt,b=bone,K=chip,R=red}
local function stroke(x,y,a,b,c)
 l(x-1,y,a-1,b,void);l(x+1,y,a+1,b,ink);l(x,y,a,b,c)
end
local function nest(name)
 L=nil
 for _,q in ipairs(S.layers) do if q.name==name then L=q end end
 if not L then L=f==1 and S.layers[1].name=="Layer 1" and S.layers[1] or S:newLayer();L.name=name end
 I=Image(S.spec)
end
local timer={220,140,180,160,300,120,220,230,180,170,240,240}
local shift={0,0,0,0,1,2,2,1,0,0,0,0}
local cuff={0,-5,-8,-8,-5,-2,0,-5,-8,-8,-5,-2}
local ribs={0,0,-1,-3,-3,-1,0,0,-1,-3,-3,-1}
local nod={0,0,0,-1,-1,0,0,1,0,0,0,0}
for j=1,12 do
 f=j;if f>1 then S:newEmptyFrame() end
 S.frames[f].duration=timer[f]/1000
 local a,b=shift[f],ribs[f]
 nest("01 • Senn / settled feet and shin binding")
 for _,x in ipairs({27,76}) do
  shape(x-12,50,{".....XXXXX.XXXX","....XdddhXXhhX","....XKKX..XdhX","...XddhX..XkhX","...XdhX...XddhX","...XdhX....XdhX","...XkhX....XdhX","...XhhX....XKhX","..XddhX....XddhX",".XvttvX....XvvvX","XhhhhXX...XttvvXX","XXXXXXX..XXXXXXXX"},tex)
 end
 done()
 nest("02 • Rib cages / puppet follows the stirrup")
 for _,x in ipairs({27,76}) do
  local corpse=x==76;local y=37+(corpse and b or a)
  if corpse then
   shape(x-10,y,{"...XXXXX","..XKKKKKhhXXX",".XKtKhhKKKKKhX",".XKhdhKhddddX","..XXddhhtKdhX","...XhhKhdkddX","....XhKhhddhX","....XdhhdKhdhX","....XddhKhdhhX","....XdhKhhdhX","....XhhddKddX","...XKhdhhdddhX","...XhKKdddhXX","...XXhhddhhX","....XXddddhX","....XhddhhddhX","...XKddhhhdddhX","...XdhXXhhXhhXX","...XXX..XX.XX"},tex)
   shape(x-11,y-8,{"..XXXXX",".XKKKKX","XddtKKKX","XKtttKKX","XXXtKKKX","XKhtKXhX","..XddX","..XKKhX","...XKKX"},tex)
  else
   shape(x-10,y,{"...XXXXXXX","..XtttvvhhXXX",".XtAvvvvHHHHhX",".XtHhvHttvHHX","..XvvHhvHvtHX","...XhvhhvHhHX","...XhhHvHHhHX","....XXvvvhhHX","....XhhvHHhHX","....XhHvHhhhX","....XvHHhhhdX","...XHHhhvHHhhX","...XvHHHHhhddX","...XhhhhhhhdhX","...XHvhvHHdhXX","..XHvHddhhhdhX","..XhhhdXhXhXX","..XXXhX.XX"},tex)
   shape(x-10-a,y-9+nod[f],{"...XXXX","..XHvhhXX",".XhhhhhhdX",".XttvvhhhX",".XhvttvhhX","XttthtvhX",".XvvvvhX",".XhhhvvX","..XhhvhhX"},tex)
  end
  shape(x-1,y+3,{"XXXX","XtAX","XhhX","XthX","XAXX"},tex)
 end
 done()
 nest("03 • Timber and frayed pads")
 local y,z=35+a,34+b
 for i=0,4 do l(5,y+i,91,z+i,({gilt,"664033","55313a","402836",void})[i+1]) end
 for i=0,4 do l(40+i,y+1,44+i,z+5,i%2==0 and chip or ink) end
 for _,x in ipairs({23,70}) do
  local e=x==23 and y or z
  r(x-5,e+5,14,3,ink);r(x-4,e+5,12,1,salt);r(x-1,e,2,6,iron)
 end
 done()
 nest("04 • Regrip / linen / bread")
 local hand=34+({0,-1,-3,-4,-6,-9,-12,-13,-8,-4,-1,0})[f]
 local high=33+({0,0,1,3,6,7,8,7,5,2,0,0})[f]
 stroke(29,41+a,36-a,47+a,"a1513b");stroke(36-a,47+a,hand,high,skin)
 r(hand-2,high,4,4,skin);r(hand-2,high,3,1,bone)
 stroke(23,42+a,14,48+a,clay)
 local pass=({0,0,0,1,2,4,6,6,4,2,0,0})[f]
 stroke(14,48+a,7-pass,48-a,skin)
 if f<7 or f==12 then bead(6-pass,46-a,4,2,gilt);p(5-pass,45-a,bone) end
 if f>2 and f<10 then r(0,47-a,min(6,pass+1),2,skin) end
 done()
 nest("05 • Sharp wrist / hold / slack")
 local h=36+cuff[f]
 stroke(79,40+b,86,45+b,chip);stroke(86,45+b,81,h,dead)
 stroke(72,42+b,67,48+b,chip);stroke(67,48+b,61,34+b,dead)
 r(79,h-2,4,5,chip);r(79,h-2,3,1,salt);r(79,h+2,5,2,ink);r(79,h+2,4,1,gilt)
 if cuff[f]<-1 then l(83,h+2,91,3,"bd805f");p(83,h+2,bone)
 else l(83,h+2,90,22,chip);l(90,22,91,4,near[2]) end
 done()
 nest("06 • Courier / brass pin and split wax")
 local x=100;local t=min(3,floor(j/3))
 shape(x-5,39,{"....AAA","...XvhhX","..XhhhhhX",".XAAttAAhX","..XttthhX","..XhtvhhX","...XvvhX","..XAhAhhX",".XHvRAhhdX",".XHhRRhdhX",".XvhRRhhhX","XHhhvHhhhdX","XHhvHHhddhX","XhhHHHhdhhX","XhHHhdhdhhX","XXXXhhhXXX","..XdhX.hdX","..XdhX.hdX","..XhhX.hdX",".XhhhXXhhhX"},tex)
 if f<10 then r(94-t,48-t,7,5,bone);r(97-t,50-t,2,2,red);p(97-t,50-t,gilt) end
 done()
end
local tag=S:newTag(1,12);tag.name="carry_and_regrip"
local path=dir.."yoke.aseprite";assert(not app.fs.isFile(path));S:saveAs(path);S:close()
