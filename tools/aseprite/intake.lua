-- The Ninth Intake. Original plate engravings and cutout cels.
-- One-time construction only. All publishing reads the saved Aseprite originals.
local out=assert(app.params.dir)
local F,R,M,A=math.floor,math.sqrt,math.max,math.abs
local pi,sin,cos=math.pi,math.sin,math.cos
local PC=app.pixelColor
local function n(x) return F(x+.5) end
local seed=47347
local function r(t) seed=(seed*48271)%2147483647 return F(seed/2147483647*t) end
local inks={}
local function c(h)
 if type(h)=="number" then return h end
 if inks[h] then return inks[h] end
 local t=tonumber(h,16)
 inks[h]=PC.rgba(t>>16,t>>8&255,t&255,255)
 return inks[h]
end
local function alpha(h,t) return (c(h)&0xffffff)|(F(t)<<24) end
local function mix(h,k,t)
 local a,b=c(h),c(k)
 return PC.rgba(n(PC.rgbaR(a)*(1-t)+PC.rgbaR(b)*t),n(PC.rgbaG(a)*(1-t)+PC.rgbaG(b)*t),n(PC.rgbaB(a)*(1-t)+PC.rgbaB(b)*t),255)
end
local N,V,D,Q,L,B,G,I,H="070b16","101523","191f30","243044","34475b","4a6777","72929d","99bcbc","cddee0"
local U,W,J,K,T,O="261e2b","523039","976142","de9b55","ffeead","9a3940"
local s,i,l,w,h
local function start(a,b) w,h=a,b s=Sprite(a,b,ColorMode.RGB) l=nil end
local function layer(name,hidden)
 l=l and s:newLayer() or s.layers[1]
 l.name=name
 i=l:cel(1) and l:cel(1).image or s:newCel(l,1,Image(s.spec)).image
 if hidden then l.isVisible=false end
end
local function tag(a,b,name) s:newTag(a,b).name=name end
local function save(name)
 if app.params.id and app.params.id~=name then s:close() return end
 local dest=out.."/"..name..".aseprite"
 assert(not app.fs.isFile(dest),"Refusing existing artwork: "..dest)
 if #s.tags==0 then tag(1,1,name) end
 s:saveAs(dest)
 print(dest,w,h)
 s:close()
end
local function p(x,y,k)
 x,y=n(x),n(y)
 if x>=0 and x<w and y>=0 and y<h then i:drawPixel(x,y,c(k)) end
end
local function b(x,y,a,d,k)
 x,y=n(x),n(y)
 a,d=n(a),n(d)
 if a<1 or d<1 then return end
 k=c(k)
 local left,right=M(0,x),math.min(w-1,x+a-1)
 for yy=M(y,0),math.min(y+d-1,h-1) do for xx=left,right do i:drawPixel(xx,yy,k) end end
end
local function line(x,y,a,d,k)
 local m=M(1,n(M(A(a-x),A(d-y))))
 for j=0,m do p(x+(a-x)*j/m,y+(d-y)*j/m,k) end
end
local function poly(x,y,v,k)
 local y0,y1=4000,-4000
 for j=2,#v,2 do y0=math.min(y0,v[j]) y1=M(y1,v[j]) end
 for Y=y0,y1 do
  local t={}
  for a=1,#v,2 do
   local z=a+2 if z>#v then z=1 end
   if (v[a+1]>Y)~=(v[z+1]>Y) then t[#t+1]=v[a]+(Y-v[a+1])*(v[z]-v[a])/(v[z+1]-v[a+1]) end
  end
  table.sort(t)
  for a=1,#t,2 do b(x+t[a],y+Y,1+n(t[a+1])-n(t[a]),1,k) end
 end
end
local function ring(x,y,d,k,ys,from,to)
 for j=0,d*8 do local t=(from or 0)+((to or 2*pi)-(from or 0))*j/(d*8) p(x+d*cos(t),y+(ys or d)*sin(t),k) end
end
local function disk(x,y,d,k,ys)
 ys=ys or d
 for j=-ys,ys do local q=F(d*R(1-j*j/(ys*ys))) b(x-q,y+j,q*2+1,1,k) end
end
local function grad(x,y,a,d,k,m)
 for j=0,d-1 do b(x,y+j,a,1,mix(k,m,j/d)) end
end
local function glow(x,y,d,k,power,z)
 z=z or d
 for j=0,40 do disk(x,y,M(1,n(d*(1-j*.024))),alpha(k,power*(j*.025)^1.45),M(1,n(z*(1-j*.024)))) end
end
local function slit(x,y,a,d,k,curve)
 for j=-a,a do local t=F((curve or a)*(1-R(1-((A(j)+a)/(a*2))^2))/.866) b(x+j,y+t,1,d-t,k) end
end
local function chip(x,y,d,k)
 b(x,y,d,1,k)
 b(x+1,y+1,F(d*.45),1,k)
end
local function shard(x,y,a,d,k)
 for j=1,d do b(x+F(j*a/d),y+j,1+r(2),1,k) end
end
local function chain(x,y,len,k,m)
 for t=0,len-5,6 do
 b(x-1,y+t,3,5,k) b(x,y+t+1,1,3,0) b(x,y+t+3,1,4,k)
 b(x-1,y+t,2,1,m) p(x-1,y+t+1,m) p(x,y+t+5,m)
 end
end

-- Beyond the well. Tide striations and two densities of inhabited masonry.
start(960,500)
layer("Suspended sea • caustics")
grad(0,0,960,138,"0f2239","658794")
grad(0,138,960,130,"658794","a8b8ad")
grad(0,268,960,232,"a8b8ad","223648")
for q=1,750 do
 local x,y=r(960),r(171)
 local len,a=r(62)+2,r(7)
 local k=alpha(r(4)==0 and I or "183952",r(37)+9)
 for j=0,a do b(x+j*3,y+j,len,1,k) end
end
for q=1,36 do
 local x,y=r(960),r(113)+35
 line(x,y,x+10+r(32),y,"648995")
 b(x-7,y+1,r(21),1,"7da197")
end
for _,q in ipairs{{136,59},{160,68},{615,75},{810,108}} do
 poly(q[1],q[2],{0,0,7,-2,15,0,18,-2,17,1,19,4,14,2,3,2},"315168")
end
local function spire(x,y,d,k,a,z)
 b(x-d,y,d*2,361-y,k)
 b(x,y,d,361-y,a)
 poly(x,y,{-d-2,0,-3,-2*d,0,-5*d,2,-2*d,d+2,0},k)
 line(x,y-d*5-4,x,y,k)
 for j=-d,d,2*d do
  b(x+j-2,y-d,3,165,k)
  b(x+j-1,y-d*2,1,d,k)
  b(x+j-2,y,1,142,z)
 end
 for j=y,320,18 do
  b(x-d-3,j,d*2+5,2,k) b(x-d-2,j,d+1,1,z)
  for t=-d+2,d-3,4 do b(x+t,j+6,2,10,k) p(x+t,j+5,z) end
 end
end
layer("Veyr • upper city")
for x=0,970,5 do
 local y=174+r(49)
 b(x,y,6,132,"637e83")
 b(x+2,y-8,2,15,"637e83")
 if r(3)==1 then spire(x,y+19,3+r(10),"587585","6e898b","7b999d") end
end
layer("Veyr • wall and buttresses")
b(0,253,960,126,"436272")
for x=0,960,12 do b(x,247,9,9,"436272") b(x+1,247,7,1,G) end
for x=0,960,64 do
 local y=190+r(44)
 spire(x,y,10+r(9),"3b5669","4e6979","799194")
 slit(x+31,263,16,80,"365364")
 slit(x+31,267,15,80,"4b6877")
end
-- A dry transept, irregular flying buttresses and the cold horizon beneath.
for _,pair in ipairs{{146,150},{187,166},{326,177},{363,190},{522,129},{549,170},{731,164},{750,153},{770,168}} do
 local x,y=table.unpack(pair)
 local d=y<168 and 12 or 7
 spire(x,y,d,"334f63","436378","6b8c94")
 for _,z in ipairs{-1,1} do
  for j=0,5 do line(x+z*d,y+19+j,x+z*(d+26),y+50+j,"365165") end
  b(x+z*(d+26),y+39,4,64,"365165")
  b(x+z*(d+26)+1,y+26,1,13,"365165")
 end
 for j=-1,1 do
  slit(x+j*6,y+13,2,38,"5e7985")
 end
end
layer("Broken light • under the surface")
for y=0,138 do b(0,y,960,1,alpha("3e6379",94)) end
for _,x in ipairs{126,352,477,585,727} do
 local y=113+r(27)
 for j=0,7 do
  line(x-70+j*8,y+j,x+j*8,y+j,j<2 and "6f989d" or "4c7585")
 end
end
layer("Pressure • scattered light")
for _,x in ipairs{0,302,526,698,917} do
 poly(x,0,{0,0,93,0,-82,324,-259,324},alpha("cdfbfb",17))
 poly(x,0,{99,0,112,0,-60,324,-73,324},alpha("cdfbfb",11))
end
layer("Arcades • inhabited levels")
for tier=0,2 do
 local y=271+tier*81
 local a=tier==0 and "273f54" or "1e3447"
 local k=tier==0 and "40596b" or "324e62"
 b(0,y+12,960,94,k)
 for x=0,960,48 do
  b(x-19,y+9,38,7,k)
  for v=-21,21,7 do b(x+v,y+4,4,7,k) end
  slit(x,y+19,21,66,G) slit(x,y+20,21,65,a) slit(x+1,y+24,17,59,k) slit(x+2,y+26,16,56,a)
  for u=-10,14,8 do
   local glow=r(7)
   b(x+u,y+39,5,24,k)
   b(x+u+1,y+41,3,21,glow==1 and "bc8860" or a)
   b(x+u+3,y+39,1,24,k)
   if glow==1 then b(x+u+1,y+41,1,10,"ffd274") end
  end
  if r(3)~=1 then
   local u=x-8+r(14)
   disk(u,y+54,2,D) b(u-3,y+57,7,13,D) line(u+3,y+57,u+9,y+62,D)
  end
  b(x+20,y+11,6,74,a) b(x+20,y+11,2,72,k)
  b(x-24,y+64,48,2,B) b(x-24,y+66,48,7,D)
  for v=-24,24,6 do b(x+v,y+64,4,7,a) end
  b(x-24,y+72,48,8,a) b(x-24,y+71,48,1,k)
 end
end
layer("Reserved atmosphere")
for y=0,251 do b(0,y,960,1,alpha("71959e",y*.23)) end
for y=280,499 do b(0,y,960,1,alpha("142133",14+(y-280)*.71)) end
layer("Guide • first horizon 253",true) b(0,253,960,1,O)
save("beyond")

-- Masonry. Rows, aggregate clusters, chips, lime veins and ledge returns.
start(2240,1000)
local function wall(x,y,a,d,unit,base,high,cut)
 base,high,cut=base or D,high or L,cut or V
 b(x,y,a,d,cut)
 for row=0,d-1,unit do
  local top=math.min(unit,d-row)
  local q=x
  while q<x+a do
   local span=math.min(x+a-q,unit+r(unit*2))
   local t=y+row
   local v=r(14)*.036
   local k,m,z=mix(base,high,v),mix(base,high,v+.14),mix(base,cut,.45)
   b(q+1,t+1,span-1,top-1,k)
   b(q+1,t+1,span-2,1,m) b(q+1,t+2,1,r(top),m)
   b(q+2,t+top-1,span-2,1,z)
   chip(q+1,t+1,r(4),z)
   for j=1,F(span/6) do
    local u,e=q+r(span),t+r(top)
    if u<x+a-7 then chip(u,e,r(7),j%2==1 and m or mix(k,z,.4)) end
   end
   if r(6)==1 and span>12 then
    local u=q+7
    for j=0,r(top) do p(u,t+j,cut) p(u+1,t+j,m) u=u+r(3)-1 end
   end
   q=q+span
  end
 end
end
local function band(x,y,len,k)
 b(x,y,len,9,N) b(x,y+1,len,4,k or Q) b(x,y+1,len,1,k and L or B)
 b(x+1,y+5,len-1,1,D) b(x+2,y+7,len-2,1,Q)
 for j=2,len-6,11 do b(x+j,y+6,5,3,D) b(x+j,y+6,3,1,L) b(x+j-1,y+1,r(7),1,D) end
end
local function pillar(x,y,d)
 b(x-21,y,43,d,V)
 for _,j in ipairs{-15,14,-8,7,0} do
  b(x+j-5,y,10,d,N)
  b(x+j-4,y,7,d,D)
  b(x+j-3,y,3,d,j==0 and L or Q)
  b(x+j-3,y,1,d,j==0 and B or L)
  for v=1,d,24 do
   b(x+j-3,y+v,r(5),r(3),Q) b(x+j-1,y+v+r(8),2,r(24),D)
   b(x+j-4,y+v,7,1,V)
  end
 end
 for _,v in ipairs{0,6,d-19,d-9} do band(x-22,y+v,45) end
end
local function curve(j,a) return n(a*(1-R(1-((A(j)+a)/(a*2))^2))/.866) end
local function vault(x,y,a,d,lit)
 slit(x,y,a,d,N)
 slit(x,y+2,a-1,d-2,L)
 slit(x,y+4,a-2,d-4,D)
 slit(x,y+6,a-4,d-6,Q)
 slit(x,y+9,a-6,d-9,B)
 slit(x,y+10,a-7,d-10,V)
 slit(x,y+14,a-10,d-14,L)
 slit(x,y+15,a-11,d-15,lit and L or N)
 for _,j in ipairs{-1,1} do
  for v=1,a-5,10 do
   local X=x+j*v
   local Y=y+curve(v,a)
   line(X,Y,X-j*4,Y+9,N) p(X+j,Y+2,G)
  end
 end
end
local function damp(x,y,a,d)
 for t=1,a,4 do
  local v=r(d)
  b(x+t,y,2+r(4),v,alpha("1a554d",41))
  b(x+t,y,1,v+r(5),alpha("86adaa",35))
 end
end
local function tally(x,y,ink,edge)
 for j=0,3 do
  local u=x+j*4 line(u,y+1,u-1,y+8,edge) line(u+1,y,u,y+7,ink)
 end
 line(x-2,y+7,x+15,y+1,edge) line(x-2,y+6,x+15,y,ink)
end
layer("Deep foundations • wall returns")
for _,x in ipairs{657,1300} do
 wall(x,0,x==657 and 343 or 311,684,17)
 band(x,99,300) band(x,349,300)
 for j=0,2 do
  local u=x+61+94*j
  vault(u,399,44,218) slit(u,416,31,198,"182638")
  for v=-22,25,8 do b(u+v,452,4,157,N) b(u+v,451,1,151,Q) end
  damp(u-37,527,72,81)
 end
end
for _,x in ipairs{0,2167} do wall(x,0,75,1000,14,N,Q,N) end
layer("Pressure tower • weathered collars")
for _,x in ipairs{673,978,1320,1588} do
 pillar(x,0,670) band(x-24,107,48) band(x-23,333,46)
 for _,u in ipairs{x-12,x+13} do chain(u,0,143,N,L) end
end
for _,x in ipairs{700,795,880,1382,1485} do
 vault(x,3,39,120)
 for j=-1,1 do
  local u=x+j*16
  slit(u,40+A(j)*12,6,68-A(j)*12,"465e71")
  slit(u,45+A(j)*12,4,63-A(j)*12,"223347")
 end
end
layer("Cell 47 • uneven brick, iron niches")
for _,x in ipairs{737,816,920} do
 local a=x==920 and 62 or 43
 vault(x,122,a,176,true)
 slit(x,145,a-15,152,V)
 wall(x-a+13,209,(a-13)*2,88,x==920 and 9 or 13,"172032","384858")
 for u=-1,1 do
  local X=x+u*13
  slit(X,157+A(u)*13,6,74-A(u)*13,N) slit(X,160+A(u)*13,5,67-A(u)*13,"547586")
  b(X,161+A(u)*13,1,66-A(u)*13,D) b(X-5,190,11,1,V)
 end
 for u=-23,23,11 do b(x+u,209,3,83,V) b(x+u,209,1,83,Q) end
 b(x-25,226,52,3,D) b(x-25,227,52,1,L)
 b(x-25,279,52,3,D)
 damp(x-22,207,43,47)
end
wall(950,221,44,74,9,"2a2634","715048",V)
for j=1,24 do local x=950+r(35) local y=220+r(68) chip(x,y,r(8),D) end
for _,x in ipairs{694,775,865,978} do
 b(x-8,211,17,84,V) b(x-7,214,6,75,Q)
 b(x-7,213,1,78,B) b(x+5,214,1,75,L)
 band(x-10,204,22) band(x-10,284,22)
end
chain(892,189,71,N,B) ring(892,261,4,N) ring(892,260,3,L)
tally(875,266,V,B)

layer("East landing • cracked XLVII")
vault(1370,115,68,178)
wall(1314,219,111,71,10,D,L,V)
for _,x in ipairs{1336,1370,1404} do
 local y=x==1370 and 151 or 177
 slit(x,y,14,219-y,Q) slit(x,y+3,12,216-y,"32677c")
 for j=-2,2 do
  for u=y+21,214,12 do
   local X=x+j*5
   if (j+u)%3==0 then b(X,u-2,3,5,"7b4646") end
   line(X,u-5,X+5,u,V) line(X,u+6,X+5,u,V)
  end
 end
 b(x,y+6,1,213-y,V)
 band(x-14,215,29)
end
for _,x in ipairs{1431,1510} do pillar(x,145,150) end
vault(1558,144,48,148)
slit(1558,163,34,129,"1f2736")
slit(1558,174,29,118,N)
for j=0,10 do b(1536+j*4,206,2,86,D) end
poly(1370,153,{-33,-23,0,-38,33,-23,28,12,14,14,0,24,-14,14,-28,12},N)
poly(1370,153,{-31,-21,0,-35,31,-21,26,10,12,10,0,21,-12,10,-26,10},B)
poly(1370,153,{-29,-19,0,-32,29,-19,24,8,0,15,-24,8},Q)
line(1343,135,1370,123,G) line(1370,123,1397,135,L)
local function cut(x,y,a,d) line(x,y+1,a,d+1,N) line(x,y,a,d,T) end
cut(1348,140,1355,154) cut(1354,140,1348,154)
cut(1359,140,1359,154) cut(1359,154,1365,154)
cut(1366,140,1370,154) cut(1370,154,1374,140)
for j=1379,1386,7 do cut(j,140,j,154) cut(j-2,140,j+2,140) cut(j-2,154,j+2,154) end
for _,off in ipairs{1,0} do
 local k=off==0 and N or G
 local x=1373+off
 line(x,111,x-8,126,k) line(x-8,126,x-4,131,k) line(x-4,131,x-7,136,k)
 line(x-7,136,x-13,134,k) line(x-7,136,x-10,145,k) line(x-10,145,x-13,157,k)
 line(x-13,157,x-8,160,k) line(x-8,160,x-10,171,k)
end
for _,x in ipairs{1386,1460} do
 wall(x-12,248,24,42,9,"332734","754842")
 b(x-7,253,14,24,N) b(x-6,254,12,21,J) b(x-5,255,10,19,W)
 ring(x,262,4,K) b(x-2,262,4,9,U)
end
layer("Dry dock • chain channel and socket")
for _,x in ipairs{987,1311} do
 b(x-6,101,13,201,N)
 for _,u in ipairs{x-6,x+5} do
  b(u,102,2,198,J) b(u,125,1,174,K)
  for j=106,299,23 do b(u-1,j,4,5,W) p(u,j,K) end
 end
 disk(x,126,13,N) ring(x,126,11,B) ring(x,126,8,J) ring(x,126,5,K)
 for j=1,8 do line(x,126,x+9*cos(j*pi/4),126+9*sin(j*pi/4),J) end
end
for _,x in ipairs{991,1308} do
 b(x-10,293,21,25,N) b(x-10,294,21,2,B)
 b(x-10,313,21,2,B)
 for j=-1,1 do b(x-6,298+j*5,10,2,L) line(x-8,297+j*5,x-4,295+j*5,G) end
end
layer("Lower cloister • recesses and laundry back wall")
wall(0,568,1100,347,15,"111828","324256",N)
wall(1080,558,1160,354,15,N,Q,N)
for x=93,2150,147 do
 if x<790 or x>1120 then
  vault(x,614,72,278)
  slit(x,649,55,240,"1a2b3c")
  slit(x,652,52,222,"122133")
  for v=-2,2 do
   local u=x+v*17
   local y=680+A(v)*12
   slit(u,y,7,151-A(v)*12,"4a6a78")
   slit(u,y+4,6,145-A(v)*12,"293f53")
   b(u,y+8,1,141-A(v)*12,N)
   for z=728,818,18 do b(u-6,z,13,2,D) end
  end
  for j=1,40 do
   local u=x+r(91)-47
   local v=r(9)
   b(u,802-v*3,r(8),v*3+29,"1a2a3b") b(u,801-v*3,1+r(2),r(11),Q)
   if j%6==0 then p(u,803-v*3,"9a6b4e") end
  end
  wall(x-57,830,115,71,12,"1b2736","344353",D)
  band(x-56,829,112)
  pillar(x+72,640,272)
 end
end
band(0,600,2240,D)
layer("Flush pipes • lime and seepage")
for _,x in ipairs{128,182,319,410,610,1056,1181,1711,1829,1900,2117} do
 local y=665+r(57)
 b(x-8,y,17,891-y,V)
 for j=-5,5 do b(x+j,y,1,891-y,mix(U,x>1180 and L or "476064",.17+.6*math.exp(-A(j+3)*.5))) end
 for j=y,891,42 do b(x-8,j,17,7,N) b(x-7,j+1,15,4,Q) b(x-6,j+1,7,2,B) p(x-4,j+2,J) end
end
for x=0,2230,10 do
 local y=880+r(5)
 b(x,y,10,25,alpha("357272",34)) chip(x,y,r(21),alpha("749894",95))
end
layer("Service stairs • channels, buttresses")
local function rail(x,y,u,v,width)
 for j=width,0,-1 do
  line(x,y+j,u,v+j,j==0 and B or (j==3 or j==width-3) and L or j<5 and Q or V)
 end
end
for _,east in ipairs{false,true} do
 for t=0,11 do
  local x=east and 1610+45*t or 660-45*t
  local y=n(302+t*51.5)
  local u=x+(east and 45 or -45)
  local v=n(302+(t+1)*51.5)
  rail(x,y+24,u,v+24,36)
  rail(x,y+1,u,v+1,14)
  for q=0,2 do
   local z=x+(u-x)*q/3
   local top=y+(v-y)*q/3
   local left=east and z or z-15
   b(left,top,16,17,D) b(left,top,16,3,L) b(left,top,16,1,B)
   b(z,top,2,16,V)
   if r(2)==1 then b(z-4,top+3,2,11,"3e5b66") end
  end
  if t%3==1 then
   pillar(x,y+41,915-(y+41))
   band(x-25,y+38,51) band(x-24,y+63,48)
   chain(x-22,y+72,92,N,L)
  end
 end
end
layer("Causeway • cracked lips and undersides")
local function deck(x,y,len)
 local t=x
 wall(x,y,len,27,13,D,L,N)
 while t<x+len do
  local m=math.min(16+r(25),x+len-t)
  local k=mix(L,B,r(10)*.07)
  local s=mix(G,I,r(10)*.09)
  poly(t,y,{-3,-9,m-4,-9,m-1,0,0,0},k)
  line(t-4,y-9,t,y,N)
  line(t-3,y-9,t+m-6,y-9,L)
  chip(t+2,y-6,r(6),B)
  b(t,y,m,9,V) b(t+1,y+1,m-2,4,L)
  b(t,y,m-1,1,s)
  b(t+1,y+6,m-3,1,D)
  b(t+2,y+1,r(9),1,B)
  if m>12 then chip(t+m-6,y,r(4),L) end
  t=t+m
 end
 b(x,y+25,len,12,N)
 b(x,y+26,len,1,L)
 for j=x+3,x+len-7,12 do b(j,y+27,6,5,Q) b(j,y+27,2,4,L) p(j+1,y+28,B) end
 for j=x+16,x+len-8,62 do
  poly(j,y,{-12,29,13,29,4,51,-3,51},N)
  poly(j,y,{-10,29,10,29,3,48,-3,48},D)
  line(j-8,y+31,j-3,y+45,L)
  disk(j,y+36,4,N) ring(j,y+36,3,L) p(j-2,y+35,G)
 end
end
for j=1,11 do
 local y=n(302+j*51.5)
 deck(660-45*j,y,53)
 deck(1610+45*(j-1),y,53)
end
deck(660,302,340) deck(1300,302,310) deck(0,920,2240)
wall(0,958,2240,42,14,N,D,N)
for x=11,2240,93 do
 b(x,937,32,17,N) b(x,937,32,1,L)
 for j=0,32,5 do b(x+j,938,2,14,D) p(x+j,938,B) end
 damp(x,955,31,33)
end

layer("Witness • dry recess and climbing salts")
wall(773,641,164,262,13,D,L)
vault(855,669,80,236)
slit(855,688,67,211,"192133")
for _,x in ipairs{777,933} do pillar(x,726,189) end
for _,x in ipairs{804,905} do
 chain(x,733,95,N,B)
 ring(x,830,6,Q) ring(x,830,5,B)
end
for j=0,44 do
 local y=909
 local x=855+r(110)-55
 for d=1,4+r(24) do
  local t=855+(x-855)*.993+(r(3)-1)*2
  local q=y-1-r(4)
  line(x,y,t,q,mix(Q,"77938a",r(12)*.04))
  x,y=t,q
 end
end
layer("Trapped light • broken rose")
disk(855,808,47,V)
for j=1,10 do
 local t=j*pi/5
 local x,y=855+27*cos(t),808+27*sin(t)
 if j~=7 and j~=4 then
  disk(x,y,10,N) disk(x,y,9,J) disk(x,y,8,U)
  local col=({"476473","a16f50","526791","7c555b","417277"})[j%5+1]
  disk(x,y,7,col)
  for q=1,13 do
   local u,v=x+r(10)-5,y+r(10)-5
   chip(u,v,2,mix(col,H,r(7)*.067))
  end
  ring(x,y,5,D)
  line(x-5,y-3,x+5,y+3,U)
  p(x-4,y-7,I)
 end
end
for j=0,4 do
 local t=j*pi*.5+.2
 local u=t+(j==4 and .25 or 1.17)
 for _,d in ipairs{38,39,42,45} do
  ring(855,808,d,d==39 and "b4996e" or J,nil,t,u)
 end
end
for j=1,15 do
 local t=j*pi*2/15+.3
 if j~=10 and j~=9 then
  local x,y=855+40*cos(t),808+40*sin(t)
  disk(x,y,3,U) ring(x,y,2,J) p(x-1,y-1,K)
 end
end
disk(855,808,19,N) disk(855,808,17,J) ring(855,808,16,"c09968")
disk(855,808,15,U) disk(855,808,14,"3a5464") ring(855,808,11,"567c84")
line(856,789,861,800,U) line(861,800,859,807,U) line(859,807,872,809,U)
layer("Witness • cracked basin worn by hands")
for j=0,4 do
 local u=12+j*2
 b(855-u,882+j*7,u*2,8,N)
 b(856-u,883+j*7,u*2-2,6,j==0 and D or Q)
 b(856-u,883+j*7,u*2-2,1,B) b(861-u,884+j*7,4,4,L)
end
poly(855,894,{-39,-7,-34,0,-18,12,15,12,33,1,38,-7},V)
poly(855,894,{-36,-6,-32,-1,-16,9,15,9,32,0,34,-6},L)
for j=-4,4 do line(855+j*7,890,855+j*4,902,B) line(856+j*7,891,856+j*4,902,D) end
disk(855,890,39,N,7)
disk(855,891,38,B,6) disk(855,889,38,G,6)
disk(855,889,36,"79796b",5) disk(855,889,35,I,5)
disk(855,889,32,"172d43",4)
b(840,889,26,1,"527983") b(841,890,6,1,"7eb3b2")
line(870,894,867,897,N) line(867,897,868,899,N) line(868,899,865,904,N)
line(820,889,828,892,H) b(829,893,7,1,H) b(869,893,8,1,H) b(879,891,4,1,H)
layer("Washhouse • soap, trough and wall hooks")
for _,x in ipairs{257,302} do
 b(x-6,892,12,22,D) b(x-5,891,5,23,L) b(x-5,893,1,19,B)
end
wall(235,881,88,24,10,Q,B)
band(232,876,94)
b(237,875,85,3,N) b(236,877,86,1,G)
for j=1,39 do
 local x=239+r(74) local y=875+r(3)
 chip(x,y,1+r(5),"7e9e9d") p(x,y-1,I)
 if j%6==0 then b(x,879,1,2+r(16),"648483") end
end
for x=224,751,34 do
 b(x-2,796,4,9,N) b(x-1,796,1,6,B)
 ring(x,807,3,B,nil,-.35,pi)
end
for _,q in ipairs{{207,792,335,796},{335,796,531,777},{521,785,757,799}} do
 for j=0,2 do line(q[1],q[2]+j,q[3],q[4]+j,j==0 and B or N) end
end
layer("Counting gallery • cutters' desk and lamp stands")
for _,x in ipairs{1205,1255,1740,1805} do
 b(x-4,872,11,42,N) b(x-3,874,3,39,W) b(x-3,874,1,36,J)
end
for _,x in ipairs{1183,1728} do
 b(x,866,110,25,N) b(x,868,110,14,U)
 b(x,867,110,3,W) b(x,868,110,1,J) b(x,881,110,2,W)
 for j=0,3 do tally(x+6+j*23,871,N,"855742") end
 for j=0,3 do b(x+8+j*3,862-j*4,29,4,W) b(x+9+j*3,863-j*4,26,1,"897461") end
 disk(x+70,862,5,N,4) b(x+68,857,4,4,D)
 line(x+71,862,x+77,846,G) line(x+73,856,x+80,847,B)
end
layer("Protector • shelter carved above gang tallies")
wall(1327,639,287,216,23,"172232","2e4357",V)
band(1326,637,289) band(1326,796,292)
poly(1463,738,{-126,48,-96,5,-40,-29,0,-77,47,-29,93,-4,127,48},D)
for _,side in ipairs{-1,1} do
 local function e(a,d,u,v,k) line(1463+side*a,738+d,1463+side*u,738+v,k) end
 for j=0,7 do
  e(11,-29+j,52,-30+j,j==0 and B or L)
  e(52,-30+j,111,1+j,j==0 and B or Q)
  e(111,1+j,118,14+j,j==0 and B or Q)
 end
 for j=0,4 do
  local x=1463+side*(42+j*15)
  local y=746+j*5
  disk(x,y,6,Q) disk(x-1,y-1,5,L) ring(x,y,6,B,nil,pi,5.7)
  poly(x,y,{-4,6,-10,16,-11,789-y,12,789-y,9,14,3,5},Q)
  line(x-4,y+6,x-8,782,L)
 end
end
ring(1463,690,22,L) ring(1463,690,24,B)
disk(1463,690,11,B,14) disk(1467,690,10,L,14)
poly(1463,705,{-14,-9,0,3,12,-9,14,24,25,80,-28,80,-15,12},L)
for j=-2,2 do line(1463+j*4,715,1463+j*11,784,Q) line(1462+j*4,722,1462+j*11,781,B) end
poly(1463,721,{0,-9,20,-3,16,17,0,31,-16,17,-20,-3},B)
poly(1463,721,{0,-7,17,-1,13,16,0,28,-13,16,-17,-1},Q)
line(1463,716,1463,742,B)
for j=0,12 do tally(1336+j*21,810+r(17),N,"445768") end
layer("Sally port • passage behind the well")
vault(1880,758,49,151)
slit(1880,781,33,129,"101524")
slit(1880,800,21,106,"59403b")
slit(1880,805,18,101,"362635")
slit(1880,831,10,69,"986544")
slit(1881,834,8,67,"503338")
for _,x in ipairs{1857,1898} do
 b(x,827,4,72,V)
 for y=830,900,17 do b(x-3,y,10,3,Q) b(x-3,y,6,1,B) end
end
for j=1,5 do
 local y=883+j*6
 b(1871-j*4,y,18+j*8,6,Q) b(1871-j*4,y,18+j*8,1,j<4 and "8e6b60" or B)
end
b(699,214,68,63,Q)
band(696,211,74)
band(696,270,74)
poly(730,241,{-29,-2,-8,-9,-3,-16,4,-16,9,-9,29,-2,3,-3,11,19,-10,19,-4,-3},L)
disk(730,230,5,B)
for _,x in ipairs{708,717,745,753} do
 disk(x,247,3,B)
 poly(x,251,{-3,-2,3,-2,6,7,-5,7},L)
end
for _,x in ipairs{705,725,745} do tally(x,259,N,B) end
-- Tapered shadow between stair and rear piers.
layer("Overhang and grime")
for _,q in ipairs{{660,345,340},{1300,345,310},{0,610,2240}} do
 for j=1,68 do b(q[1],q[2]+j,q[3],1,alpha(N,141-j*2)) end
end
for _,x in ipairs{825,934,1355,1402,129,430,563,1460,1695} do
 local y=x>700 and x<1450 and 111 or 615
 for j=1,7 do
  local u=x+j*2
  line(u,y,u,y+r(40),alpha("3d6860",84))
 end
end
layer("High water • copper, limescale, collars")
for _,x in ipairs{673,865,1431,1510,1588,777,933,1047,1330,1627,2078} do
 local y=x==865 and 205 or x==673 and 174 or (x==1431 or x==1510 or x==1588) and 181 or 793
 local span=x==865 and 6 or 17
 for j=0,2 do
  b(x-span,y+j*4,span*2,3,V)
  b(x-span,y+j*4,span*2,1,j==0 and "756253" or L)
  p(x-span+3,y+j*4,j==0 and "d59855" or G)
 end
end
for _,x in ipairs{674,928,985,1411,1525,1582} do
 local y=x==928 and 117 or 97
 for j=0,5 do
  local u=x+j*2
  b(u,y,2,14+r(19),alpha("36575e",125))
  for k=0,2 do b(u,y+r(25),3,2,alpha("4c6761",155)) end
 end
end
for _,x in ipairs{676,1410,1521} do
 local y=122
 for j=-11,11 do
  local d=30+r(9)+F((12-A(j))*.7)
  local q=j>4 and "602935" or (j%7<2 and "722f3a" or "4e2332")
  b(x+j,y,1,d,q)
  p(x+j,y+d-5,J)
 end
 b(x-14,y,29,3,W) b(x-13,y,24,1,J)
 line(x-6,y+10,x,y+20,J) line(x,y+20,x+6,y+10,J)
 b(x,y+6,1,22,J)
end
for _,x in ipairs{660,740,815,888,979,1303,1390,1530} do
 local y=302
 for j=0,16 do
  local u=x+r(42)
  local d=r(6)
  chip(u,y-6+d,r(4),d==0 and G or L)
 end
end
for j=0,500 do
 local x=r(2228)
 local y=911+r(8)
 chip(x,y,1+r(7),r(5)==0 and B or L)
 if j%3==0 then p(x+1,y,G) end
end
for _,x in ipairs{727,745,971,1385,1602,1692,435,558,1859} do
 local y=x>=660 and x<=1610 and 282 or 889
 for j=0,7 do
  local u=x+r(12)
  local v=y+r(6)
  chip(u,v,r(4),V)
  p(u+1,v+1,B)
 end
end
-- An east-facing abutment supports the last visible step.
pillar(2113,894,21)
layer("Gloam • pools of cold light")
for _,q in ipairs{{917,239,102,130},{1370,198,102,114},{855,812,88,124},{1480,870,316,122},{285,867,125,125}} do glow(q[1],q[2],q[3],"81c4e2",39,q[4]) end
layer("Guide • landings, hand and bridge bearings",true)
b(0,920,2240,1,K) b(660,302,950,1,K) p(969,290,T) p(855,896,T)
save("ninth")


-- Cutouts. Do not trim. Actor, fixtures and deck all share world pixel units.
start(640,384)
local function plank(x,y,len)
 b(x,y,len,9,N) b(x+1,y+1,len-2,7,"432837")
 b(x+1,y+1,len-3,1,J) b(x+2,y+2,len-4,3,"593541")
 for j=1,n(len/5) do
  local q=r(len-9)+1
  b(x+q,y+1+r(6),2+r(6),1,r(2)==1 and W or U)
  b(x+q,y+3+r(4),2+r(6),1,"67403b")
 end
 p(x+2,y+2,K) p(x+len-3,y+2,K)
end
local function iron(x,y,len)
 b(x,y,5,len,N) b(x+1,y+1,3,len-2,Q)
 b(x+1,y+2,1,len-4,B)
 for j=6,len-5,8 do b(x+1,y+j,1,r(7),D) end
end
local function plate(x,y,a,d)
 b(x,y,a,d,N) b(x+1,y+1,a-2,d-2,D)
 b(x+2,y+1,a-4,1,B) b(x+1,y+1,1,d-2,L) b(x+2,y+d-2,a-4,1,Q)
 for _,j in ipairs{2,a-3} do p(x+j,y+2,G) p(x+j,y+d-3,B) end
end
layer("Lift deck • treads, iron truss and flanges")
for x=0,270,30 do
 poly(x,0,{0,0,28,0,29,8,0,8},Q)
 b(x,1,26,1,J) b(x,3,28,3,"693d3b")
 b(x,5,18,1,W) b(x,6,28,2,B)
 for j=0,4 do b(x+r(24),r(6),4,1,Q) end
end
plank(0,8,300) b(1,8,298,1,I)
for x=0,270,30 do
 for j=0,6 do
  line(x,14+j,x+15,32+j,j==0 and B or D)
  line(x+29,14+j,x+15,32+j,j==0 and L or V)
 end
 plate(x+1,9,7,9)
 plate(x+14,30,8,11)
end
plate(0,35,300,8)
for x=7,299,16 do p(x,37,J) end
layer("Pivots and working irons")
for _,x in ipairs{316,352} do
 disk(x,18,15,N) disk(x,18,14,Q)
 ring(x,18,13,x==316 and L or J)
 disk(x,18,11,V)
 for j=1,8 do
  local t=j*pi/4
  line(x,18,x+12*cos(t),18+12*sin(t),x==316 and B or J)
  p(x+12*cos(t),18+12*sin(t),x==316 and I or K)
 end
 ring(x,18,9,x==316 and D or W)
 disk(x,18,5,D) ring(x,18,5,J) b(x-1,17,3,3,K)
end
chain(373,0,150,N,B) chain(379,0,150,N,J)
for y=0,88,8 do plank(388,y,51) end
iron(391,0,96) iron(432,0,96)
for y=4,94,16 do plate(389,y,9,5) plate(430,y,9,5) end
-- Slatted doors, 32 x 96, hinge at right.
for x=449,477,7 do iron(x-1,0,96) end
for _,y in ipairs{0,6,27,64,89} do plate(447,y,33,6) end
disk(457,68,6,N) ring(457,68,5,J) disk(457,68,4,W) ring(457,68,3,K)
b(456,67,2,4,N)
for x=484,514,6 do iron(x,0,86) poly(x,82,{0,0,5,0,2,12},Q) end
for _,y in ipairs{2,11,29,59,64,78} do plate(484,y,35,6) end
-- Sling counterweight.
for y=9,53,12 do
 b(529,y,29,12,N) b(530,y,27,11,D) b(532,y,20,9,Q)
 b(531,y,23,1,B) chip(534,y+4,5,L)
end
for _,x in ipairs{527,552} do iron(x,8,62) end
plate(525,8,35,8) plate(525,64,35,8)
ring(542,7,6,N) ring(542,7,5,B) ring(542,7,4,Q)
-- Bell and blue verdigris.
poly(595,14,{-23,34,-18,30,-12,7,-6,2,-6,0,6,0,11,6,18,30,23,34,22,39,-22,39},N)
poly(595,14,{-21,34,-16,29,-11,9,-5,3,4,3,10,8,17,30,21,34,21,36,-21,36},W)
poly(595,14,{-18,32,-13,24,-10,9,-5,4,1,4,-5,23,-5,32},"906449")
poly(595,14,{-15,32,-11,19,-9,9,-5,6,-8,19,-9,32},"b48b59")
for j=0,2 do
 local y=23+j*11
 b(595-11-4*j,y,23+8*j,2,"402e36") b(585-j*4,y,10+j*3,1,"b29a60")
end
for j=1,24 do local x=584+r(23) local y=29+r(13) b(x,y,1,2,"43625b") end
plate(578,7,34,8) ring(595,5,4,J)
disk(595,54,5,U) ring(595,54,4,W) p(592,55,J)
layer("Damp cloth • pleats and distressed edges")
for j=0,3 do
 local x=3+j*52 local d=54+j*6
 local colors=({{"282535","3d3646","655554","7e6b65"},{"162136","25304d","344468","536481"},{"2f1d2b","4a2636","713244","965053"},{"293141","384756","536467","879489"}})[j+1]
 local m,q,k,z=table.unpack(colors)
 poly(x,50,{3,0,19,3,39,0,46,11,48,31,37,34,35,d,23,d-4,8,d-2,10,31,1,30,-2,16},m)
 poly(x,50,{4,2,23,6,38,1,42,11,45,29,39,31,30,12,32,d-3,11,d-6,13,18,6,30,1,29},q)
 for t=0,3 do
  local u=x+t*6+11
  poly(u,50,{0,5,5,5,3,21,3+r(2),d-r(7),-1,d-8,1,24},k)
  line(u,55,u+1,65,z)
  b(u+1,67+r(12),1,r(17),z) b(u,d+45,1,1+r(4),q)
 end
 line(x+3,50,x+13,53,z) line(x+28,54,x+39,50,z)
 b(x+7,49,3,7,W) b(x+34,50,2,5,W)
end
for u=0,31 do
 local x=215+u
 local d=66+r(8)-F(sin(u*.65)*3)
 b(x,48,1,d,"5a4851")
 b(x,53,1,d-8,mix("362935","8a7371",.4+.4*sin(u*.85)))
 b(x,52,1,2,"aca396") b(x,105,1,2,"b58a70")
 if r(3)==0 then b(x,48+d-2,1,3,Q) end
end
-- Post, stand and sack.
layer("Worn training timber and locker planks")
plank(252,95,44)
for j=0,3 do plank(257+j,102+j*4,34-j*2) end
b(264,61,20,58,N) b(265,62,17,54,W)
for j=0,12 do b(265+j,63+r(12),1,35+r(6),mix(U,J,r(9)*.11)) end
disk(273,64,9,V,7) disk(273,63,8,J,6) ring(273,63,6,W,4) ring(273,63,3,W,2)
for _,y in ipairs{78,81,84,107} do
 b(263,y,21,3,U) b(264,y,16,1,J) line(265,y+1,267,y,K)
end
line(268,91,274,86,U) line(265,98,277,88,U) line(263,94,268,87,K)
for q=0,1 do
 local x=302+q*34
 for y=63,119,8 do plank(x,y,32) end
 iron(x+1,62,66) iron(x+26,62,66)
 for y=64,126,22 do plate(x,y,32,5) end
 if q==0 then
  b(x+8,68,14,43,N) b(x+10,72,9,22,D) b(x+10,84,6,1,L)
 else
  disk(x+14,93,5,W) ring(x+14,93,4,J)
  b(x+13,93,2,4,K)
 end
end
-- Drain, chain anchors and bolt.
plate(389,101,49,44)
b(394,106,39,34,N)
for x=395,429,8 do iron(x,107,33) end
for y=115,140,9 do b(394,y,38,2,L) end
plate(443,102,35,7) b(446,103,28,3,J) b(447,103,21,1,K)
plate(463,100,8,11)
-- Mark, vial, shackle pass.
local function stamp(x,y,t)
 local map=t[1]
 for j=2,#t do
  for q=1,#t[j] do local key=t[j]:sub(q,q) if map[key] then p(x+q-1,y+j-2,map[key]) end end
 end
end
stamp(450,121,{{["1"]="ceb48c",["2"]="f1e9c1",["3"]="879f92"},
 "......2........",
 "....2.2..2.....",
 "....2.2..2.....",
 ".2..1.21.2.....",
 ".1..1.11.21....",
 ".13.1111.11....",
 "..11111111...2.",
 "..11111211..21.",
 "..21112211.21..",
 "..1122221121...",
 "..1122221113...",
 "...11111113....",
 "....111113.....",
 "....31113......",
 "....31113......"})
stamp(489,105,{{a=N,b=W,c=K,d=T,e="e46421",f="973a22",g="f89528",m=I},
 "...aaaa....","..abbcba...","...abba....","...amma....","..amffma...",".amfeeeaa..",
 ".amdeegba..","amdgeegfba","amdggeeeba","amcggeeeba",".acgeefba..",".abcggcba..","..abbbba...","...aaaa...."})
stamp(509,105,{{a=N,b=J,c=K,d=T,s=B,e=L,f=O},
 "....aaa....","...acbba...","...abaia...","...abaia...","....aaa....","..addccba..",
 ".acbabcbba.","acbccbcfbba","acbcddcfbba","abbccccbbba",".abccccbba.","..abbbbba..","....aba....","...afffa...","...afffaa..","...aa.aaa.."})
-- Cudgel, iron bindings at one end.
for j=0,3 do line(542,128+j,571,119+j,j==0 and N or j==1 and J or W) end
poly(537,130,{-2,-3,12,-7,15,-1,2,5,-2,4},U)
poly(537,130,{-1,-2,12,-6,13,-3,2,3,-1,3},J)
line(536,129,548,125,K)
for j=0,2 do line(538+j*4,127-j,540+j*4,132-j,j==1 and G or D) end

-- Edrin, slumped with his right hand through the bars.
layer("Edrin • blue hauberk, crushed collar")
local ash="835653"
local pale="bc8068"
local gold="e4af82"
local ironcol="728696"
local scarf="893c3c"
poly(4,190,{0,-3,4,-7,18,-8,18,-13,25,-15,27,-25,24,-32,31,-40,42,-39,46,-33,46,-20,51,-12,62,-6,60,0},N)
poly(4,190,{20,-8,23,-16,26,-25,30,-27,42,-34,47,-16,54,-10,60,-5,59,-2,47,-2,35,-7,32,-2,19,-1},D)
poly(4,190,{21,-6,26,-16,27,-24,38,-30,42,-27,42,-14,50,-9,41,-7,32,-11,31,-6},L)
for j=1,3 do line(43+j,164,41+j*2,177,D) end
poly(4,190,{18,-9,17,-16,24,-17,28,-28,38,-26,31,-16,25,-10},V)
poly(4,190,{20,-11,19,-15,26,-16,28,-27,35,-26,32,-19,26,-12},B)
line(33,164,29,175,I) line(28,175,24,175,G)
b(19,175,5,7,W) b(20,175,2,5,J)
poly(4,190,{30,-29,39,-34,46,-30,44,-27,50,-11,42,-17,39,-26},scarf)
line(43,158,49,161,"bf5d42")
b(45,168,5,2,N)
layer("Edrin • downturned face, exposed fingers")
stamp(27,150,{{a=N,b=U,c=W,d=ash,e=pale,f=gold,g=ironcol},
 "....aaaaaaa...","..aggggggbba..",".abbgggbbbbba.","agggbbbbbbbba.","aggbggbbbbbba.",
 ".aeeegbbcgbba.",".afeeebcbcba..","aeebaeddcba...","aeeaccedcca...","..acdeedccba..",
 ".abcccbbcccc..","..abbcbc......","...abbb.......","...aaa........"})
stamp(5,175,{{a=N,b=W,c=ash,d=pale,e=gold,f=K,g=T},
 "...........aaaaa",".........abeeddd","....aaabedddcccc","...beeddddcccbbb",
 ".acdbbeeggbbbb..","acaaabdfgcbbaa..","aa.acdcbbabaa...","...aaa.cba......",".......aa......."})
poly(31,184,{0,-2,2,-6,9,-5,16,-1,21,-2,23,4,-4,4},V)
line(37,180,46,184,L) b(41,185,4,2,W)
layer("Fallen keeper • mantle, broken helm and legs")
poly(82,187,{-7,-2,-5,-12,1,-18,10,-18,15,-13,26,-18,35,-14,44,-6,51,-8,42,-14,49,-22,54,-21,60,-8,65,-5,71,-7,74,-1,66,2,13,2},N)
poly(82,187,{-3,-1,9,-12,20,-16,35,-10,42,-5,59,-4,65,1,12,1},"452a39")
poly(82,187,{-3,-1,16,-13,23,-13,31,-7,42,-2,28,1,18,-2,14,1},scarf)
poly(82,187,{33,-6,41,-10,48,-20,53,-20,60,-7,66,-2,57,-5,51,-14,46,-9,43,-4},L)
line(122,177,130,167,G) line(130,167,135,167,B)
poly(82,187,{12,-8,16,-14,27,-16,36,-11,33,-6,23,-1,14,-2},D)
line(102,172,110,171,G)
for j=0,2 do line(105+j*4,173,101+j*4,182,j==0 and G or B) end
poly(82,187,{14,-11,24,-7,23,-2,12,2,18,-8},B)
line(97,187,108,182,L)
disk(85,177,8,N) disk(84,177,7,Q) disk(82,176,5,B)
ring(84,177,7,G,nil,pi,5.4)
line(78,176,89,173,I) line(84,175,89,180,N)
for j=0,2 do b(79+j*2,179,1,4,D) end
line(87,169,90,164,J) line(90,164,96,167,J)
b(115,179,4,7,W)
for j=0,4 do line(117+j*7,182+j%2,124+j*7,185+j%2,Q) end
layer("Porthole • washhouse shutter return")
wall(175,145,72,135,12,D,L,N)
vault(210,148,33,127)
for j=0,4 do
 local x=188+j*9
 slit(x,179+A(2-j)*6,4,81-A(2-j)*6,"365264")
 b(x,191,1,64,Q)
end
band(177,259,67)
layer("Lantern penumbra • floors and faces")
glow(375,277,99,"f48e36",116,103)
glow(558,237,80,"ffc15a",139,29)
layer("Registry • fixed feet and interactions",true)
b(0,8,300,1,K) b(0,190,160,1,K)
p(13,178,T) p(13,179,I) p(500,120,K)
save("rigging")


-- Mara • feet at (32,60), wet hems break over the knee. Offsets are in pixels.
-- The far arm foreshortens. Shutter tension is kept in the planted rear leg.
start(64,64)
local poses={
 -- brow x y, skirt drag, near knee/ankle xy, far knee/ankle, near and far elbow/palm
 {1,0,-1,   -4,48,-6,59, 4,47,4,59,    -4,36,4,31,  8,35,10,25},
 {1,-1,-1,  -4,48,-6,59, 4,47,4,59,    -4,35,4,30,  8,34,10,24},
 {2,-1,0,   -4,48,-6,59, 4,47,4,59,    -3,35,5,30,  8,34,11,24},
 {2,0,0,    -4,48,-6,59, 4,47,4,59,    -3,36,5,31,  8,35,11,25},
 -- working walk
 {3,0,-4,   7,46,10,59,  -4,48,-10,58, -8,34,-9,42, 11,30,15,34},
 {4,1,-5,   6,47,5,59,   -3,49,-9,54,  -7,35,-8,43, 11,32,14,36},
 {4,0,-5,   1,47,0,59,    3,47,-5,52,  -4,35,0,43,  8,34,10,41},
 {3,-1,-3, -2,46,-5,59,   8,44,6,54,    2,32,9,40,   5,34,4,41},
 {3,0,-4,  -4,48,-10,58,  7,46,10,59,   6,31,14,34,  2,33,-4,39},
 {4,1,-5,  -3,49,-9,54,   6,47,5,59,    6,32,13,36,  0,34,-5,40},
 {4,0,-5,   3,47,-5,52,   1,47,0,59,    1,33,7,40,   5,33,0,42},
 {3,-1,-3,  8,44,6,54,   -2,46,-5,59,  -5,32,-2,41,  9,32,9,39},
 -- reaching, holding, pulling the chain
 {3,1,0,    -4,47,-7,59, 5,48,5,59,    -3,35,6,29,    11,29,14,19},
 {4,0,0,    -4,47,-7,59, 6,48,6,59,     4,29,12,22,   12,23,14,16},
 {4,-1,-1,  -4,48,-7,59, 6,48,7,59,     7,25,14,20,   11,19,14,11},
 {2,0,-1,   -4,48,-7,59, 6,48,7,59,     6,29,14,24,   11,24,14,15},
 {-1,3,-1,  -6,49,-7,59, 6,50,7,59,     5,36,14,32,   10,29,14,23},
 {0,2,-1,   -5,49,-7,59, 6,49,7,59,     1,37,8,34,    10,30,14,28}
}
local portrait={{a=N,b=V,c="403141",d="734135",e="ad6551",f="e18360",g="ffbf85",k="c29f86",m="957569",s="665668"},
 ".....sskkks...","...smkkkmmmks.",".ssmksmmssmbb.","bsmkmmccbbbcba","bmsmcbccdefgga","ccsbcbbdfffgea",
 ".abbdbcegaeeaa","..bcdeceeaafg.",".bbadecdeefffa","abbacdceeeceb.","bbbaacdddefea.","abbaacddddaa.."}
local plum,teal,palecloth="592b3f","36565c","8e9b92"
local function limb(x,y,u,v,d,k,g)
 for j=d+1,0,-1 do
  local q=j>d and N or j==d and k or g
  line(x-j,y,u-j,v,q) line(x+j,y,u+j,v,q)
 end
end
local function paint(lay,f)
 i=lay:cel(f) and lay:cel(f).image or s:newCel(lay,f,Image(s.spec)).image
end
local function arm(u,v,x,y,j,t,z)
 limb(u,v,x,y,3,V,z and teal or L)
 line(u-2,v,x-2,y,z and palecloth or B)
 limb(x,y,j,t,2,z and W or U,z and ash or W)
 line(x+1,y+1,j+1,t,z and pale or ash)
 disk(j,t,2,V,3) b(j-1,t-1,4,3,z and pale or ash) b(j+1,t-2,2,2,z and gold or pale) p(j+2,t+1,W)
end
local function leg(x,y,j,a,u,v,z)
 limb(x,y,j,a,3,N,z and L or D)
 limb(j,a,u,v-2,2,U,z and ash or W)
 line(j+2,a,u+2,v-2,z and pale or ash)
 poly(u,v,{-2,-4,2,-4,6,-1,6,0,-2,0},z and pale or ash)
 b(u-2,v,8,1,W) b(u+3,v-1,2,1,z and gold or pale)
end
for j=2,#poses do s:newEmptyFrame() end
local layers={}
for _,k in ipairs{"Under sleeve and stockings","Near foot • ankle and toes","Apron and torn skirt","Head • braid and brow","Near hand and cuff","Guide • palms soles and origin"} do
 layer(k,k:find("Guide")~=nil) layers[#layers+1]=l
end
for f,m in ipairs(poses) do
 s.frames[f].duration=f<=4 and .25 or (f<=12 and .042 or .12)
 local x=32
 local dx,dy,drag=table.unpack(m)
 local X=x+dx
 local y=24+dy
 paint(layers[1],f)
 leg(x+3,y+12,x+m[8],m[9],x+m[10],m[11],false)
 arm(X+4,y,x+m[16],m[17],x+m[18],m[19],false)
 paint(layers[2],f)
 leg(x-3,y+11,x+m[4],m[5],x+m[6],m[7],true)
 paint(layers[3],f)
 local lft=math.min(m[4],m[8])-6+drag
 local rt=M(m[4],m[8])+3
 poly(x,y,{-6,0,1,-4,6,1,5,11,rt,24,5,25,-2,27,lft,25,-6,11},N)
 poly(x,y,{-5,1,2,-3,5,2,4,11,rt-2,23,0,25,lft+2,24,-5,11},D)
 poly(x,y,{-5,1,2,-3,5,2,4,11,rt-2,21,2,24,-4,20,-5,11},teal)
 poly(x,y,{0,4,6,6,5,12,rt-1,22,4,23,0,19},palecloth)
 line(x+2,y+14,x+5,y+20,B) line(x+4,y+13,x+rt-3,y+20,I)
 line(x-4,y+13,x+lft+3,y+23,B) line(x-2,y+13,x+lft+8,y+23,teal)
 b(x-6,y+11,11,3,W) b(x-5,y+11,9,1,J) p(x+3,y+12,K)
 poly(x,y,{-7,10,-4,11,-5,17,-9+drag,24,-8+drag,26,-13+drag,24,-8,15},plum)
 line(x-6,y+13,x-10+drag,y+23,scarf)
 paint(layers[4],f)
 stamp(X-6,8+dy,portrait)
 if f==3 or f==17 then b(X+4,15+dy,2,1,W) end
 poly(X,y,{-6,-5,1,-3,6,-5,6,0,1,3,-8,1},plum)
 line(X-6,y-4,X+2,y-1,scarf) line(X+3,y-1,X+6,y-4,"dc7951")
 for j=0,4 do
  local a=X-6+drag*.4-j/2
  disk(a,y-7+3*j,2,V) b(a-1,y-8+3*j,2,2,j%2==0 and "705861" or "52455a")
 end
 b(X-9+drag*.4,y+5,3,2,J)
 paint(layers[5],f)
 arm(X-4,y+1,x+m[12],m[13],x+m[14],m[15],true)
 paint(layers[6],f)
 b(x-2,60,5,1,T)
 for _,u in ipairs{6,10} do b(x+m[u]-1,m[u+1],6,1,I) end
 for _,u in ipairs{14,18} do b(x+m[u]-1,m[u+1],3,1,O) end
end
tag(1,4,"listen") tag(5,12,"service_walk") tag(13,18,"haul")
save("mara")


-- Additional carved returns after inspection at gameplay scale. Stored separately
-- so earlier masters are preserved. Left edge is the back face of the cover pier.
start(640,256)
layer("Shelter • the pier")
-- 0..65 x 0..247
wall(5,0,51,225,18,D,L,V)
for _,x in ipairs{10,16,40,46} do
 b(x-2,0,7,220,V) b(x-1,0,5,220,Q) b(x+1,0,2,220,D)
 b(x-1,0,1,220,B)
 for j=9,218,19 do b(x-2,j,7,1,V) b(x-1,j+1,4,1,L) end
end
for _,y in ipairs{1,20,52,102,106,204,218,225,231} do band(2,y,57) end
damp(7,62,49,28)
damp(7,114,35,43)
poly(30,137,{-11,0,0,-21,11,0,0,19},N)
poly(30,137,{-9,0,0,-19,9,0,0,17},J)
poly(30,137,{-8,0,0,-17,8,0,0,16},V)
ring(30,136,6,N,10) ring(30,135,5,W,9) ring(30,135,4,J,8)
p(26,131,K)
chain(30,141,56,N,B)
ring(30,197,4,N) ring(30,197,3,L)
-- 64..351 x 0..170, center aligned at 206,51 over mural face.
layer("Odran • salt-worn profile and armor")
local x,y=206,51
local a,q,e="35475a","476275","617e8d"
for _,s in ipairs{-1,1} do
 local function seam(u,v,m,t,k) line(x+s*u,y+v,x+s*m,y+t,k) end
 for j=3,13,2 do
  seam(12,18+j,54,18+j,j>10 and D or Q)
  seam(54,18+j,110,49+j,j>9 and D or Q)
 end
 seam(14,17,54,17,q) seam(54,17,111,48,q)
 for j=1,13 do
  local u=15+j*3
  seam(u,18,u-3,26,j%2==0 and a or L)
 end
 for j=0,8 do
  local u=59+j*6
  seam(u,21+j*3,u-2,25+j*3,q)
 end
 for j=0,5 do
  local u=39+j*12
  local v=47+j*6
  seam(u,v+6,u-4,v+1,q) seam(u,v+6,u+7,v+3,a)
 end
 for j=0,15 do
  local t=-pi*.5+j*pi/14
  line(x+s*26*cos(t),y+26*sin(t),x+s*30*cos(t),y+30*sin(t),q)
 end
end
ring(x,y,26,a) ring(x,y,27,D)
poly(x,y,{-17,0,-12,-13,0,-21,12,-15,18,3,12,20,-11,23},D)
poly(x,y,{-15,-4,-9,-14,1,-18,11,-11,16,2,10,15,-10,16},L)
poly(x,y,{-13,-5,-3,-16,5,-12,0,-5,-5,5,-14,9},q)
poly(x,y,{-10,-9,-2,-14,7,-8,9,3,4,14,-1,17,-9,12},a)
stamp(x-11,y-12,{{n=D,d=Q,a=a,b=q,c="557082",e=e},
 "....aaaaaa.....","...bbbaabaa....","..bccbbbaaaa...","..babbbbaaad...","..baabbbbaad...",
 ".ceccccaabbdd..",".bbdbaaaabbbb..",".caddndaadbdd..",".cbdnnddabadd..","bccbbbaaabaad..",
 "ccbbaaaaadddd..","ebbaaababddaa..","..bdbbbabddaa..","..ddaabbdadad..","..cbbbdbdaa....",
 "...baadddaa....","..abbaadaaa....","...aaaaaaad....","....aadaad.....",".....dad......."})
for j=-2,2 do
 line(x-2+j*2,y+4,x-5+j*2,y+13,j%2==1 and a or L)
 line(x+5+j*2,y+6,x+j*2,y+12,D)
end
for _,j in ipairs{-1,1} do line(x+10*j,y-10,x+13*j,y+7,q) end
poly(x,y,{-11,18,0,23,11,18,21,31,5,59,-12,52,-20,30},D)
poly(x,y,{-11,20,0,26,11,20,19,31,5,55,-10,50,-18,30},a)
for j=0,4 do
 line(x-12-j,y+23+5*j,x,y+30+5*j,q)
 line(x,y+30+5*j,x+12+j,y+23+5*j,L)
end
poly(x,y,{0,27,20,33,17,54,0,63,-17,54,-20,33},q)
poly(x,y,{0,29,18,34,14,53,0,60,-15,52,-18,34},D)
poly(x,y,{0,30,16,35,13,52,0,58,-14,52,-16,35},a)
for j=-2,2 do
 line(x+j*4,y+35,x+j*4,y+48,Q)
 line(x+j*4,y+35,x+j*4,y+44,q)
end
line(x-11,y+37,x,y+50,q) line(x,y+50,x+11,y+37,B)
for z=1,40 do
 local u=x+r(66)-33 local v=y+27+r(49)
 chip(u,v,r(3),"2a3748")
end
layer("Members of the sheltered company")
for _,s in ipairs{-1,1} do
 for j=0,4 do
  local u=x+s*(42+j*15)
  local v=y+56+j*5
  poly(u,v,{-6,-2,-3,-5,3,-6,7,-1,6,4,2,7,-2,7},L)
  line(u-5*s,v-2,u-3*s,v+4,a)
  line(u-4*s,v-2,u+3*s,v-1,B)
  line(u-4*s,v,u,v,D)
  line(u+4*s,v-3,u+6*s,v+6,D)
  line(u+2*s,v+5,u+6*s,v+10,a)
  line(u+4*s,v+7,u-3*s,v+10,L)
  line(u,v+9,u-s*4,v+18,D)
  if j<3 then
   line(u-s*4,v+15,u-s*12,v+6,L)
   line(u-s*5,v+16,u-s*12,v+8,B)
   line(u-s*12,v+8,u-s*13,v+1,L)
  end
 end
end
-- The arch lamps are protected, diamond-leaded panes. Cool linen and black pearl.
layer("Cells • lights and lead")
for u=0,2 do
 local x=378+u*32
 slit(x,4,13,76,N)
 slit(x,6,12,73,"324c63")
 for v=0,4 do
  local y=26+v*12
  poly(x,y,{0,-11,7,0,0,9,-7,0},u==1 and "705756" or "536581")
  poly(x,y,{0,-7,5,0,0,6,-5,0},u==1 and "9a8061" or "43667c")
  for _,d in ipairs{-1,1} do
   line(x-10,y,x,y+d*7,D) line(x,y+d*7,x+10,y,Q)
  end
  p(x-3,y-2,G) p(x+2,y+4,L)
 end
 for _,j in ipairs{-9,-6,6,9} do b(x+j,21,1,58,j<0 and L or D) end
 line(x-9,17,x,8,B) line(x,8,x+8,17,L)
end
-- A breathing slot with hands in the shadow, the door's brass kickplate.
layer("Gutter chamber and occupied bay")
vault(493,1,23,115)
for j=0,3 do iron(476+j*10,38,70) end
plate(471,42,42,6) plate(471,87,42,7)
stamp(485,54,{{a=N,b=Q,c="634644",d="916356",e="b27b5f",f="e9bf7e"},
 "........ccccc..","...ccccdddddcc.","...bccccbbbaaa.","...dcaaabbbaaa.",
 "..edcabaccabc..",".edcabaaaccbb..",".ddccababccbb..","ddcaaaabbbaab..","cbbaacaaabba...",
 "abaaaaaaaba....","..aaaaa........"})
plate(538,18,41,13)
plate(541,21,35,7)
for j=1,3 do
 ring(541+j*8,24,2,J) p(540+j*8,23,K)
end
stamp(536,41,{{a=V,b=J,c=K,d=T,e=W,f=G},
 "....aaaa....","...abcbaa...","..acdabcba..","..adaaaaca..","..acbaacca..","..aabcdbba..",
 "....abca....","....abca....","..aadcaa....",".abacadbaa..","..abaabba...","....abaa....","....aaaa...."})
-- Jagged half-vault for the exterior framing line.
layer("Hanging ashlar • foreground reveal")
vault(477,101,88,155)
chain(420,147,82,N,B)
ring(420,229,6,N) ring(420,229,5,L)
-- Wet wear in the guiding edge of the service stair.
layer("Step returns • frost and lime")
for j=0,2 do
 local x=80+j*68
 for t=0,11 do
  local u=x+r(45)
  local v=171+r(5)
  chip(u,v,r(6),"688081") p(u,v-1,I)
  if t%3==0 then
   b(u,v+1,1,5+r(8),L)
   b(u-1,v+6,1,4,Q)
  end
 end
 for u=0,2 do
  b(x+6+u*18,180,8,5,V) b(x+7+u*18,180,6,1,L)
  for q=0,2 do b(x+8+u*18+q*2,182,1,3,Q) end
 end
end
layer("Gutter • mouth, spout and rinse")
for x=105,279,70 do
 poly(x,221,{-13,-8,-5,-17,10,-15,15,-1,6,13,-9,12},N)
 poly(x,221,{-11,-7,-5,-15,8,-14,12,-2,6,11,-8,10},Q)
 disk(x,221,9,N,10) ring(x,221,10,B,11) ring(x,221,7,L,8)
 for j=-1,1 do b(x+j*4,215,2,14,D) p(x+j*4,217,B) end
 b(x-12,231,25,5,D) b(x-10,231,20,1,B)
end
-- Stabilized amber guide stones.
layer("Inlaid return glyphs")
for _,q in ipairs{{321,218,-1},{353,218,1}} do
 local x,y,d=table.unpack(q)
 disk(x,y,14,N) disk(x,y,12,D) ring(x,y,11,W) ring(x,y,13,J)
 line(x-d*3,y-6,x+d*5,y,J) line(x-d*3,y+6,x+d*5,y,J)
 line(x-d*2,y-5,x+d*4,y,K) line(x-d*2,y+5,x+d*4,y,K)
 p(x+d*3,y,T)
end
layer("Guide • pier toe, mural nimbus, hand and hinge",true)
p(30,240,K) p(206,51,T) p(495,57,T) p(541,48,T)
save("returns")



