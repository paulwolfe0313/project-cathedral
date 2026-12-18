-- Veyr, watch above the south gate. New masters only; edits live in Aseprite.
local dir=app.params.dir.."/"
local S,I,L
local floor,abs,sin,cos,pi,min,max=math.floor,math.abs,math.sin,math.cos,math.pi,math.min,math.max
local cache={}
local function C(v)
 if type(v)=="number" then return v end
 if not cache[v] then cache[v]=app.pixelColor.rgba(tonumber(v:sub(1,2),16),tonumber(v:sub(3,4),16),tonumber(v:sub(5,6),16),tonumber(v:sub(7,8),16) or 255) end
 return cache[v]
end
local function round(x) return floor(x+.5) end
local function p(x,y,c)
 x,y=round(x),round(y)
 if x>=0 and y>=0 and x<I.width and y<I.height then I:drawPixel(x,y,C(c)) end
end
local function r(x,y,w,h,c)
 x,y=round(x),round(y)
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
 x,y=round(x),round(y);local t=y-h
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
start(640,360)
layer("01 • Kiln sky / unknown country concealed")
local sky={{0,"282337"},{35,"62404a"},{73,"c47155"},{109,"ffc383"},{131,"d79571"},{199,"594051"},{359,"211c2c"}}
for i=2,#sky do local a,b=sky[i-1],sky[i];for y=a[1],b[1] do r(0,y,640,1,blend(a[2],b[2],floor(16*(y-a[1])/(b[1]-a[1]))/16)) end end
for j=1,96 do local x,y=rng(680)-10,rng(107);local col=pick({"49304864","2e253e61","ffd09b39","eb7c5332"})
 local w=rng(64)+4;for k=0,rng(3)+2 do r(x+k*4+rng(17),y+k,w+rng(w),1,col:sub(1,6)) end
end
-- A hot, dust-filtered sun above the tall western workyards.
for y=-38,38 do
 local w=round(math.sqrt(38^2-y^2))
 r(364-w,75+y,w*2+1,1,blend("fff7bd","ffa063",(y+38)/76))
end
for _,a in ipairs({{296,64,53,1},{305,65,63,1},{323,68,15,1},{346,87,105,1},{339,89,93,2},{283,94,95,3},{375,79,66,1},{388,77,22,1}}) do r(a[1],a[2],a[3],a[4],"ed9866") end
done()
layer("02 • Bank of lime dust")
for j=1,200 do local x=200+rng(447);local y=102+rng(102);r(x,y,2+rng(63),1+rng(3),"ffc59227") end
done()
local X,Y,A,B=422,177,197,97
local function point(t,u) return round(X+cos(t)*A*u),round(Y+sin(t)*B*u) end
local far={"4f3648","825157","b67560","ffc37c"}
local mid={"282336","594053","8c5d59","e09a69"}
local near={"141525","363248","69515a","bb8164"}
local function wall(z)
 local oldx,oldy
 for i=0,1200 do
  local t=pi*i/1200*z
  local x,y=point(t,1);local k=abs(sin(t));local dep=sin(t)*.5+.5
  local h=round(12+dep*42)
  local band=round(3+dep*7)
  local pal=z<0 and far or near
  local dark,stone,facet,rim=table.unpack(pal)
  if oldx~=x then
   local high=z<0 and y-6 or y-2
   r(x,high,1,h+band,dark)
   for j=band+2,h+band-3 do
    local size=z<0 and 4 or 7
    local joint=(x+floor(j/size)%2*5)%(size*2)
    if j%size~=1 and joint>0 then p(x,high+j, j%size==2 and facet or (joint==1 and facet or stone)) end
   end
   r(x,high,1,band,facet);p(x,high,rim); p(x,high+band-1,rim)
   if x%5==0 then p(x,high+1,dark) end
   oldx=x
  end
 end
 for i=0,116 do
  local t=i/116*pi*z;local x,y=point(t,1)
  local w=round(1+abs(sin(t))*(z<0 and 1 or 3));local h=z<0 and 3 or 6
  local v=z<0 and y-6 or y+7
  r(x-floor(w/2),v-h,w,h+2,z<0 and far[1] or ink);r(x-floor(w/2),v-h,w,1,z<0 and far[4] or near[4])
  if z>0 then r(x-floor(w/2),v-h+1,1,h,near[3]);r(x,v+3,1,4,ink) end
 end
end
layer("03 • Far courtine / merlons and beacons")
wall(-1)
for i=0,22 do local t=-pi*i/22;local x,y=point(t,1)
 tower(x,y+13,i%4==0 and 5 or 3,25+(i%3)*2,far,i%5==0)
 if i%2==1 then lamp(x,y-8) end
end
done()
layer("04 • Radial districts / slate, pale lime and rough tile")
for j=-78,89 do local b=round(191*math.sqrt(1-(j/90)^2));r(X-b,Y+j,2*b,1,"433143") end
local function house(x,y,s,pal)
 local w,h=3+rng(s+2),4+rng(s+3)
 local dark,light,roof,hot=table.unpack(pal)
 local e=y-h
 r(x-w,e,2*w+1,h,dark);r(x-w+1,e,w,h,light)
 local peak=2+rng(w)
 local tile=pick({"83444a","56414d","4a3b47",roof})
 for j=0,peak do local d=round(w*j/peak)
  r(x-d,e-peak+j,d+1,1,tile);r(x+1,e-peak+j,d+1,1,dark)
  if j==peak or w>5 and j%3~=0 then p(x-d,e-peak+j,j==peak and hot or light) end
 end
 if w>4 then r(x+2,e-peak-2,2,peak,dark);p(x+2,e-peak-2,hot) end
 for j=x-w+2,x+w-1,3 do
  r(j,e+2,1,2,dark); if rng(5)==0 then p(j,e+3,pick({lit,"f58a50","ffb56b"})) end
 end
end
for j=-70,91,6 do local b=round(189*math.sqrt(1-((j-4)/89)^2));local x=-b+2
 while x<b-3 do
  local xx=x+rng(4);local yy=Y+j+rng(5)
  local d=abs(abs(xx)-max(0,j)*1.36)
  if j<6 or d>5+j*.066 then house(X+xx,yy,1+floor((j+74)/46),j< -22 and far or j<34 and mid or near) end
  x=x+6+rng(7)
 end
end
for side=-1,1,2 do
 for k=0,87 do local x=X+round(k*1.36*side)
  local y=Y+k;r(x-3-k*.04,y,6+k*.09,1,ink)
  r(x-2-k*.03,y,4+k*.07,1,k%4==0 and "925950" or "695055")
  if k%8==0 then lamp(x+side*(4+k*.05),y-1) end
 end
end
done()
layer("04a • Coal dust caught in the valley")
for i=0,187 do local b=round(188*math.sqrt(1-((i-94)/94)^2));r(422-b,85+i,2*b,1,i<49 and "e79c6a40" or i<86 and "b0645536" or "29213838") end
done()
layer("05 • Smokestacks and quarry cut")
for i=1,9 do local x=287+(i-1)*7;local y=165-((i*17)%27)
 r(x,y,5,173-y,iron);r(x,y,1,173-y,edge);r(x-1,y,7,2,mid[2]);p(x,y+2,lit)
 for b=0,8 do r(x-5*b-rng(3),y-2*b-2,3+2*b,2,"472d4465") end end
for i=0,3 do local x=536+i*11;r(x,175-i*6,2,34+i*5,ink);l(x,183-i*3,x+11,203-i*3,edge) end
r(533,190,44,3,ink); r(533,190,45,1,gilt)
done()

layer("06 • Odran's tower / upper post")
tower(490,157,8,49,mid,false);tower(528,148,6,57,mid,true)
pier(500,60,25,92,mid)
for _,x in ipairs({501,508,516,522}) do pier(x,54,4,101,near) end
for y=68,137,19 do for i=0,2 do window(504+i*7,y,5,13,ink,i==1 and fire or edge) end end
for i=0,4 do l(494+i,55,504+i,66,ink);l(531-i,55,522-i,66,ink) end
r(494,39,38,17,ink); r(495,38,34,2,gilt);r(495,54,35,1,edge)
for i=0,5 do r(496+i*6,41,4,10,mid[2]);r(497+i*6,42,2,8,i==3 and lit or red) end
for i=0,7 do r(494+i*5,33,3,6,ink);p(494+i*5,33,gilt) end
spire(512,11,13,26,ink,iron,mid[3])
r(511,3,2,14,ink);bead(512,6,2,2,red);p(512,6,lit)
for i=0,3 do l(537,26+i,537,37+i,ink);l(537,26+i,544,22+i,ink) end
l(530,40,537,35,ink);r(502,57,20,2,iron)
done()
layer("07 • Cathedral hill / twelve panes")
for j=0,8 do r(370+j*2,177-j*3,104-4*j,3,ink);r(370+j*2,177-j*3,104-4*j,1,mid[3]) end
for j=-1,1,2 do
 for i=3,1,-1 do
  local x=X+j*(15+i*9); local top=69+17*i
  pier(x-5,top,11,164-top,mid);spire(x,top-30,6,32,ink,mid[2],gilt)
  window(x-3,top+5,7,16,ink,fire)
  for k=0,2 do l(x+j,top+22+k,x+j*11,top+36+k,iron) end
 end
end
for i=-21,21 do r(X+i,79+abs(i),1,81-abs(i),i<0 and mid[2] or ink);p(X+i,79+abs(i),gilt) end
spire(X,45,6,40,ink,iron,gilt)
for i=-1,1,2 do local x=X+i*16
 pier(x-7,76,15,90,near);spire(x,32,9,47,ink,mid[2],gilt)
 window(x-4,80,9,23,ink,lit)
 for j=-1,1,2 do pier(x+6*j-1,66,3,97,mid);spire(x+6*j,53,2,13,ink,mid[2],gilt) end
 window(x-4,112,9,27,ink,fire)
 for j=0,2 do r(x-6,107+j*16,14,2,ink);r(x-6,107+j*16,12,1,edge) end
end
bead(X,110,11,11,ink)
for i=0,11 do local t=i*pi/6;bead(X+cos(t)*6,110+sin(t)*6,1,2,i%2==0 and "ed4a52" or "62b1bc") end
orb(X,110,9,gilt);orb(X,110,3,fire);bead(X,110,1,2,bone)
window(X-7,128,15,30,ink,mid[2]);window(X-4,138,9,20,void,red)
for j=0,6 do r(X-11-j,159+j*2,23+2*j,2,iron);r(X-11-j,159+j*2,23+2*j,1,edge) end
for _,x in ipairs({395,412,432,449}) do lamp(x,157) end
done()
layer("08 • Yard crane and unfinished rib")
for j=0,5 do for i=0,90 do p(368+(25+j*.6)*cos(pi*i/90),209-(30-j)*sin(pi*i/90),j==0 and gilt or near[2]) end end
for k=0,7 do local x=340+k*8;r(x,201-(k%3)*6,2,32,ink);l(x,202,x+9,215,ink) end
r(338,211,61,3,ink);r(338,211,61,1,gilt)
for k=0,1 do
 l(557+k,140,557+k,221,ink); l(552+k,145,582+k,189,iron); l(557+k,152,519+k,182,iron)
 l(514,153+k,578,149+k,ink);l(518,152+k,557,140+k,ink)
end
r(554,196,8,24,ink);orb(557,142,6,ink);orb(557,142,5,edge);r(514,152,5,5,ink)
done()
layer("09 • Dressed courses and the south gate")
wall(1)
for i=0,12 do
 local x,y=point(pi*i/12,1)
 local n=round(4+sin(pi*i/12)*6)
 if i~=6 then
  tower(x,y+n*5+8,n,7*n+7,near,i%3==1)
  for s=-1,1,2 do pier(x+s*(n-1)-2,y+9,5,n*5,near) end
  lamp(x,y+1)
 end
end
for i=-27,27 do r(X+i,251+floor(abs(i)*.5),1,90,ink) end
for j=0,5 do for i=-19,19 do p(X+i,260+j+abs(i),j==1 and gilt or near[2]) end end
window(X-17,269,35,62,void,iron)
for k=0,3 do r(407,298+k*8,31,2,ink) end
for i=-1,1,2 do
 local x=X+26*i;tower(x,338,12,81+i*6,near,i==1);pier(x-8,262,16,74,near)
 window(x-5,271,11,30,ink,red);lamp(x,275)
end
orb(X,255,6,gilt);r(X-3,255,7,2,lit)
for j=-1,1 do r(X+3*j,252+abs(j),1,4,gilt) end
for i=1,22 do local x,y=point(pi*(i-.5)/22,1);lamp(x,y+5) end
for k=0,9 do local x=469+k*4; r(x,281+k*3,6,5,ink);r(x,281+k*3,5,1,edge) end
for i=0,4 do local x=289+i*10;r(x,238,2,62,ink);l(x,258,x+11,290,ink);l(x,266,x+11,242,ink) end
for i=0,3 do r(283,249+i*13,64,3,ink);r(284,249+i*13,60,1,near[3]) end
done()
layer("10 • High walk / porters and parapet")
for x=0,639 do local y=309+round((x-411)*.034)
 r(x,y,1,60,void);r(x,y,1,6,iron);p(x,y,gilt);p(x,y+4,near[3])
 for j=0,3 do if ((x+j%2*14)%30)>1 then r(x,y+9+j*10,1,8,ink);p(x,y+9+j*10,iron) end end
end
for j=0,6 do local x=473+j*18;r(x,305,20,4,ink);r(x,305,20,1,gilt);r(x,282,3,33,ink);r(x,282,1,32,edge);r(x-2,281,7,3,ink) end
for i=0,1 do r(473,288+10*i,110,2,ink) end
for j=0,4 do local x=228+j*11;r(x,283+j*4,13,32,void);r(x,283+j*4,13,2,near[2]);r(x,283+j*4,13,1,gilt) end
for _,x in ipairs({276,358,465,591}) do pier(x-4,277,10,39,near);r(x-4,270,10,8,ink);r(x-2,270,5,7,fire);r(x-1,270,3,6,lit);spire(x,261,5,9,ink,iron,edge) end
done()
save("ring")
start(640,360)
layer("Reveal / voussoirs")
local function frame(x,y,w,h,c) r(x,y,w,h,c) end
for y=0,359 do
 local x=199+round(max(0,1-y/145)^2*175)
 r(0,y,x,1,void)
 for i=0,26 do
  local c=(i==1 or i==6 or i==21) and near[2] or (i==0 or i==4 or i>23) and ink or iron
  local joint=floor((y-.28*(x+i))/25)%2
  if (y-floor((x+i)*.28))%25==0 then c=ink end
  p(x+i-8,y,c)
 end
 p(x+18,y,edge);p(x+9,y,near[3])
 local q=636-round(max(0,1-y/111)^2*104)
 r(q,y,640-q,1,ink);p(q,y,gilt);r(q+4,y,2,1,near[2])
end
for j=0,9 do local y=143+j*22;r(189,y,27,4,ink);r(207,y,10,1,near[3]);r(208,y+1,9,1,near[2]) end
for x=0,187 do for y=0,359 do
 local d=abs(105-x)/150+abs(118-y)/360
 if (x+floor(y/22)%2*22)%49>0 and y%22>0 then p(x,y,blend("1d1925",void,min(1,.15+d*.69))) end
end end
for _,x in ipairs({3,187}) do r(x,0,9,360,ink);r(x+2,0,1,360,iron);r(x+6,0,1,360,iron) end
done()
layer("Royal hand / broken lifeline")
local x,y=103,40
for _,z in ipairs({20,17,13}) do orb(x,y,z,z==17 and gilt or "6a4635") end
for k=-1,1,2 do for j=0,4 do
 l(x+k*(22+3*j),y+5-j,x+k*(26+3*j),y-4-j,j<2 and gilt or "835440")
 l(x+k*20,y+5+j,x+k*(39-j*2),y-6+j,iron)
end end
for i=-2,1 do r(x+i*3,y-10+abs(i)*2,2,11,gilt);p(x+i*3,y-10+abs(i)*2,bone) end
r(x-6,y-1,11,7,gilt);r(x-4,y+6,7,4,gilt);l(x+3,y+3,x+9,y-3,gilt);l(x+4,y+4,x+9,y-2,lit);l(x-6,y,x-3,y+2,ink);l(x-1,y+3,x+3,y+1,ink)
for i=-1,1 do r(x+4*i,y-23-abs(i)*2,1,5,gilt);p(x+4*i,y-24-abs(i)*2,bone) end
for _,y0 in ipairs({118,298}) do
 for i=-1,1,2 do l(x+7*i,y0,x+75*i,y0,"805637");l(x+8*i,y0+2,x+36*i,y0+2,"4f3631");bead(x+53*i,y0,2,1,gilt) end
 bead(x,y0,5,3,gilt);bead(x,y0,3,2,ink);p(x,y0,bone)
end
done()
save("lookout")
start(192,64)
layer("Cut velvet / focus")
for y=0,23 do local k=11-abs(y-11);r(k,y,184-2*k,1,blend("531d29","9e3532",k/12)) end
for _,j in ipairs({2,21}) do r(7,j,170,1,gilt);r(72,j,40,1,lit) end
done()
layer("Lock furniture / key and stone")
orb(7,33,4,gilt);orb(7,33,3,bone);r(11,32,14,2,bone);r(19,33,2,4,gilt);r(23,33,2,3,gilt)
r(33,29,14,9,ink);r(34,30,11,6,near[3]);r(34,29,12,1,lit);r(34,30,2,6,gilt)
l(32,31,40,25,ink);l(46,31,40,25,ink)
done()
layer("Porters / brass cuffs / turned watch")
for n=0,3 do local x=10+n*21;local dy=n%2;local dead=n>1;local face=dead and "928486" or "dc9161"
 l(x-3,54,x-6,62,ink);l(x+2,55,x+3,62,ink);r(x-5,61,3,2,ink);r(x+2,61,5,2,ink)
 for j=0,8 do r(x-4+floor((j+1)/4)-dy,48+j,8,1,ink);r(x-3+floor((j+1)/4)-dy,48+j,3,1,dead and "534352" or "915248") end
 r(x-7,41+dy,6,7,ink);r(x-7,44+dy,4,3,face);r(x-5,44+dy,1,1,ink);r(x-6,48+dy,6,2,gilt)
 r(x,51,3,4,bone);r(x+1,52,1,2,ink)
 for k=0,1 do l(x+3,50+k,x+7,53+k,iron);l(x+7,53+k,x+6-dy*3,44+dy*4,face) end
 r(x+4-dy*3,46+dy*4,4,2,gilt)
end
for n=0,1 do local x=104+n*34;local s=1-n*2
 r(x-4,38,9,10,ink);spire(x,31,5,10,ink,iron,edge);r(x-6,40,14,2,iron);r(x,43,s==1 and 5 or 2,1,lit);p(x+s*5,45,gilt)
 for j=0,13 do r(x-5-floor(j*.31),47+j,11+floor(j*.31),1,ink);p(x-5-floor(j*.31),47+j,mid[3]) end
 r(x-5,57,3,7,ink);r(x+3,57,3,7,ink)
 orb(x,51,3,gilt);l(x+4,49,x+12,47,ink);l(x+4,50,x+12,48,gilt)
 l(x+10,35,x+10,60,mid[2]);for j=-11,11 do p(x+15-round((j/5)^2),47+j,ink) end
end
done()
save("livery")
