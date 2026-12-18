-- The Second Count • new plates. Shared pixel vocabulary from intake.lua.
-- Use --script-param dir=<empty staging dir> [--script-param id=office].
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

local function stamp(x,y,t)
 local map=t[1]
 for j=2,#t do
  for q=1,#t[j] do local key=t[j]:sub(q,q) if map[key] then p(x+q-1,y+j-2,map[key]) end end
 end
end


-- A family resemblance across the three offices. Different local wear, metal and light.
local bronze,verdigris,ember,opal,ink,paper,pine,umber="86543f","49706b","ef8c45","a6ada0","161721","b38a5e","2d3231","4f3b35"
local id=app.params.id or "all"
local function init(name,a,d,number)
 if name~=id and id~="all" then return false end
 start(a,d) seed=number
 local palette=Palette(20)
 for j,k in ipairs{N,V,D,Q,L,B,G,I,H,U,W,J,K,T,O,bronze,verdigris,ember,opal,paper} do
  local h=c(k)
  palette:setColor(j-1,Color{r=PC.rgbaR(h),g=PC.rgbaG(h),b=PC.rgbaB(h)})
 end
 s:setPalette(palette)
 return true
end
local function finish(name,ground,marks)
 layer("Guide • feet and action anchors",true)
 b(0,ground,w,1,"00c0ff")
 for j=1,#marks,2 do
  local x,y=marks[j],marks[j+1] b(x-4,y,9,1,T) b(x,y-4,1,9,T)
 end
 save(name)
end
local function casing(x,y,width,d)
 b(x-4,y-4,width+8,d+8,N)
 for j,k in ipairs{Q,L,N} do
  b(x-j,y-j,width+j*2,1,k) b(x-j,y,1,d,k) b(x+width+j,y,1,d,k) b(x-j,y+d+j,width+j*2,1,k)
 end
end
local function gear(x,y,d,count,metal,light)
 ring(x,y,d+3,N) ring(x,y,d+2,U)
 for j=1,count do
  local t=j*pi*2/count
  local function polar(a,z,m) return x+a*cos(t)-z*sin(t),y+a*sin(t)+z*cos(t) end
  for k=-2,2 do
   local u,v=polar(d+4,k)
   local jx,jy=polar(d-1,k)
   line(jx,jy,u,v,k==-2 and N or k<1 and light or metal)
  end
  if j%2==0 then
   for k=-2,2 do
    local u,v=polar(d,k)
    line(x,y,u,v,k==-2 and N or k<1 and metal or U)
   end
  end
 end
 for j=-4,1 do ring(x,y,d+j,({N,metal,light,metal,U,metal})[j+5]) end
 for j=1,count/2 do
  local t=4*pi*j/count
  local u,v=x+(d-2)*cos(t),y+(d-2)*sin(t)
  disk(u,v,1,U) p(u,v-1,light)
 end
 disk(x,y,n(d*.26)+1,N) disk(x,y,n(d*.26),metal)
 ring(x,y,n(d*.21),light) disk(x,y,M(1,n(d*.13)),U)
 p(x-1,y-1,light)
end
local function lantern(x,y,dim)
 chain(x,0,y,N,dim and L or J)
 poly(x,y,{0,-3,8,5,6,21,0,25,-6,21,-8,5},N)
 b(x-5,y+6,11,13,dim and "935b3e" or "d4763a")
 b(x-4,y+7,5,10,dim and "bb7a50" or K)
 b(x-3,y+8,2,6,dim and K or T)
 b(x+2,y+5,1,14,U)
 line(x-7,y+4,x,y-2,J) line(x,y-2,x+7,y+5,W)
 b(x-6,y+18,13,2,W) b(x-6,y+18,8,1,J)
 b(x-1,y+22,2,2,J)
end
local function lancet(x,y,d,height,hue)
 slit(x,y,d,height,N)
 slit(x,y+2,d-1,height-4,L)
 slit(x,y+3,d-2,height-6,ink)
 slit(x,y+6,d-4,height-10,hue)
 local count=F((height-19)/13)
 for j=1,count do
  local v=y+3+j*13
  local m=mix(hue,r(4)==1 and K or G,.06+.1*r(5))
  poly(x,v,{0,-8,d-5,0,0,8,5-d,0},m)
  for _,a in ipairs{-1,1} do line(x,v-8,x+a*(d-5),v,D) line(x+a*(d-5),v,x,v+8,D) end
  p(x-2,v-2,mix(m,H,.36)) p(x+2,v+2,N)
  b(x-1,v-1,3,3,hue) p(x,v-1,mix(hue,T,.34))
 end
end
local function wineglass(x,y,d,stems)
 disk(x,y,d+4,N) ring(x,y,d+2,L) ring(x,y,d,D)
 for j=0,stems-1 do
  local t=2*pi*j/stems+pi/stems
  local u,v=x+d*.63*cos(t),y+d*.63*sin(t)
  local a=n(d*.2)
  disk(u,v,a+2,Q)
  disk(u,v,a,j%2==0 and "395773" or "804741")
  ring(u,v,a-1,j%2==0 and G or "ad7450")
  ring(u,v,a-3,D)
  for k=0,3 do
   local f=t+pi*.5*k
   disk(u+a*.55*cos(f),v+a*.55*sin(f),M(1,n(a*.21)),j%2==1 and "b78661" or "4f7f8a")
  end
  line(x,y,x+d*cos(t+pi/stems),y+d*sin(t+pi/stems),L)
  p(u-1,v,G)
 end
 ring(x,y,d-3,J) ring(x,y,d-1,B)
 disk(x,y,n(d*.32),"745047") ring(x,y,n(d*.31),Q)
 ring(x,y,n(d*.23),J) disk(x,y,n(d*.18),"385564")
 for j=1,4 do
  local t=2*pi*j/4
  line(x+2*cos(t),y+2*sin(t),x+d*.27*cos(t),y+d*.27*sin(t),I)
 end
 disk(x,y,2,"e1ae68")
end
local function drape(x,y,a,d,red)
 local k=red and "7b3038" or "305059"
 for j=-a,a do
  local c=mix(k,N,.34+.29*cos(j*.53))
  local len=d+r(6)-A(j)+n(sin(j*.25)*5)
  if r(11)==1 then len=len-r(11) end
  b(x+j,y,1,len,c)
  if j%7==0 then b(x+j,y+5,1,len-29,mix(k,Q,.4)) end
  p(x+j,y+d-A(j)-22,mix(k,J,.5))
 end
 for j=-1,1 do
  line(x+j*11,y+17,x,y+43,J) line(x,y+43,x+j*11,y+34,W)
 end
 b(x-1,y+15,2,42,bronze) line(x-3,y+18,x+3,y+18,J)
 plate(x-a-4,y-4,a*2+9,7)
end
local function gate(x,y,a)
 a=a or 36
 vault(x,y-117,a+10,113)
 slit(x,y-99,a-4,95,N)
 for j=-a+6,a-4,8 do
  local top=n(curve(j,a))+y-98
  b(x+j,top,2,y-top-6,D) b(x+j+1,top,1,y-top-6,Q)
 end
 for j=1,3 do
  local u=a-9+j*4
  b(x-u,y-19+5*j,u*2,5,V) b(x-u,y-19+5*j,u*2,1,L)
 end
end
local function gallery(x,y,a,mat)
 local t=0
 while t<a do
  local len=math.min(a-t,16+r(13))
  local m=mat=="wood" and "6f4b3c" or L
  b(x+t,y-6,len,6,V)
  b(x+t,y-6,len-2,5,m) line(x+t,y-6,x+t+3,y,L)
  b(x+t,y,len,6,N) b(x+t,y,len-1,1,mat=="wood" and "c69b6f" or I)
  b(x+t,y+1,len-1,3,m) b(x+t+2,y+2,len-5,1,mat=="wood" and W or Q)
  chip(x+t+3,y-5,4,mat=="wood" and J or B)
  t=t+len
 end
 b(x,y+6,a,6,N) b(x,y+8,a,2,Q)
 for j=8,a-12,16 do
  b(x+j,y+5,5,8,V) b(x+j,y+5,4,1,B) p(x+j+2,y+8,G)
 end
 for j=24,a-18,71 do
  poly(x+j,y,{-15,12,15,12,0,29},V)
  poly(x+j,y,{-10,12,11,12,0,23},Q)
  line(x+j-10,y+12,x+j,y+24,L)
  disk(x+j,y+17,3,N) ring(x+j,y+17,2,B)
 end
end
local function grate(x,y,a,d)
 casing(x,y,a,d)
 for j=0,a,8 do b(x+j,y,3,d,V) b(x+j,y,1,d,L) end
 for j=6,d,15 do b(x,y+j,a,2,Q) b(x,y+j,a,1,L) end
end
local function salt(x,y,a,d)
 for j=1,math.ceil(a/3) do
  local u=x+r(a)
  local f=r(d)
  b(u,y,1,f,alpha(verdigris,41+r(84)))
  if f>12 and r(3)==1 then b(u,y+f-10,1,9,alpha("75a6a6",93)) end
 end
end
local function trim(x,y,a)
 for j=1,F(a*.19) do
  local u=x+r(a-9)
  local v=y-6+r(7)
  b(u,v,1+r(8),1,r(5)==1 and G or L)
  p(u,v-1,r(3)==1 and I or B)
 end
end
local function desk(x,y,a)
 for _,u in ipairs{x-a+7,x+a-7} do
  b(u-6,y-41,13,35,N) b(u-5,y-41,8,32,W) b(u-5,y-41,1,32,J)
  plate(u-8,y-14,16,9)
 end
 plank(x-a-5,y-53,a*2+10)
 plank(x-a,y-45,a*2)
 for j=-a+10,a,24 do
  plate(x+j-8,y-38,21,10) b(x+j-6,y-36,16,6,"3d2430")
  b(x+j-1,y-35,6,2,bronze) p(x+j,y-35,K)
 end
 for j=0,6 do
  local z=x-a+5+r(5)
  b(z,y-55-j*3,27,3,U) b(z+2,y-54-j*3,22+r(3),1,j%3==0 and "c5a67b" or "73534a")
 end
 b(x+19,y-60,9,7,N) b(x+20,y-61,7,2,L) p(x+20,y-58,G)
 line(x+23,y-58,x+36,y-83,paper)
 poly(x+23,y-58,{4,-13,13,-27,12,-17,3,-9},"927961")
 line(x+26,y-65,x+34,y-81,"d6bc84")
 for j=1,3 do
  local z=x-10+j*3
  b(z,y-60+j,24,5,"aa7a54") b(z+2,y-60+j,17,1,paper)
  b(z+6,y-59+j,5,1,W)
 end
end
local function books(x,y,a,d)
 casing(x,y,a,d)
 for j=0,d-24,27 do
  local u=x
  while u<x+a-6 do
   local hgt=9+r(15)
   local k=({Q,L,"4b3840","674338","3f4546","764b46"})[1+r(6)]
   b(u,y+j+23-hgt,5,hgt,k)
   b(u,y+j+24-hgt,4,1,mix(k,K,.3)) b(u,y+j+19,4,1,mix(k,J,.4))
   if r(4)==1 then b(u+1,y+j+8,1,9,mix(k,N,.4)) end
   u=u+5+r(3)
  end
  plank(x-3,y+j+23,a+6)
 end
end
local function glowing(q)
 layer("Held light • soot and vapor")
 for _,a in ipairs(q) do glow(a[1],a[2],a[3],a[4],a[5],a[6]) end
end

-- The same cell block seen from above and from a hand's breadth beyond its wall.
local function slitback(x,y,d)
 wall(x,y,149,d,9,D,L,N)
 for j=0,2 do
  local u=x+25+48*j
  vault(u,y+3,24,d-7)
  for z=-1,1 do slit(u+z*7,y+22+A(z)*5,3,33,"46717e") end
  for z=-17,17,7 do b(u+z,y+41,3,d-46,Q) b(u+z,y+41,1,d-46,B) end
  b(u-18,y+54,36,2,Q)
 end
 b(x,y+d-10,149,6,L) b(x,y+d-5,149,5,N)
 b(x+51,y+d-7,18,1,bronze) b(x+63,y+d-8,4,1,K)
end
local function mesh(x,y,a,d)
 for t=-d,a,12 do
  for j=0,d do
   local u=x+t+j
   if u>=x and u<=x+a then p(u,y+j,V) p(u,y+d-j,U) end
  end
 end
 for j=0,a,47 do iron(x+j,y,d) end
end
local function numeral(x,y,k)
 stamp(x,y,{{a=k},
 "a...a.a.....a...a.aaa.aaa",
 ".a.a..a.....a...a..a...a.",
 "..a...a.....a...a..a...a.",
 "..a...a.....a...a..a...a.",
 "..a...a......a.a...a...a.",
 ".a.a..a......a.a...a...a.",
 "a...a.aaaa...a.a..aaa.aaa"})
end
if init("office",890,380,71) then
 layer("Rain behind the office")
 wall(0,0,890,380,14,"211e2c","4c4853",V)
 for _,x in ipairs{108,305,500,730} do vault(x,11,104,277) end
 for _,x in ipairs{14,202,413,608,850} do pillar(x,0,300) end
 band(0,21,890)
 layer("Wire mesh • the occupied block")
 casing(23,82,148,105)
 slitback(23,82,105)
 band(20,180,156)
 mesh(26,83,142,99)
 for _,x in ipairs{246,292,339,379} do lancet(x,71+A(310-x)*.53,19,66,"62484b") end
 wineglass(319,81,43,10)
 for j=-2,2 do lancet(510+j*28,66+A(j)*14,12,70,"365768") end
 for _,x in ipairs{703,756} do lancet(x,74,21,77,"345168") end
 band(207,158,202)
 layer("Folded stair • glimpsed through the gantry")
 wall(637,155,114,124,11,D,Q,V)
 for j=0,7 do
  local x=652+j*11 local y=183+j*11
  b(x,y,16,5,L) b(x,y,16,1,G)
  line(x,y+5,x+11,y+15,Q)
  b(x,y-16,2,16,L)
 end
 line(652,167,740,255,Q) chain(685,156,51,N,B)
 mesh(632,153,121,128)
 layer("Office of measures • old volumes")
 books(203,180,63,110)
 books(377,175,44,114)
 books(566,168,55,119)
 grate(762,148,72,124)
 gate(66,300,31) gate(501,300) gate(824,300,39)
 drape(191,55,15,109,true) drape(600,55,16,113,true)
 layer("Receiving desk • pen and paper")
 desk(321,300,53)
 b(293,190,49,42,"35282c") b(294,190,47,2,"463439")
 poly(290,184,{5,3,31,1,50,3,48,33,41,38,39,41,1,39},"776055")
 poly(290,184,{6,3,30,1,47,4,43,31,39,35,4,34},"ad835b")
 numeral(303,191,W)
 for j=0,3 do b(301,202+j*4,9+r(20),1,"7a4e3d") end
 disk(326,210,6,"904238") ring(326,210,4,"ba6941")
 line(332,187,330,218,"c5a279")
 layer("Reversed name tags • balance")
 plank(575,208,97)
 for j=0,9 do
  local x=579+j*9 local y=215+r(7)
  b(x+3,207,1,y-204,B) b(x,y,7,9,J) b(x+1,y+1,4,6,W) p(x+3,y,K)
 end
 for j=-1,1 do
  local u=361+16*j
  line(u,222,u-6,239,J) line(u,222,u+6,239,J)
  b(u-6,239,13,2,bronze) b(u-4,241,9,1,K)
 end
 b(359,211,3,36,W) line(345,222,377,222,K) ring(360,222,5,J)
 layer("Lower storeroom and metal return")
 deck(0,300,890) trim(0,300,890)
 for _,x in ipairs{121,291,396,545,786} do lantern(x,124+r(36),x~=291) end
 glowing({{292,174,107,"ef793b",92,132},{548,166,57,"d7854b",55,85},{121,160,72,"bb6846",59,95},{319,91,73,"71acc0",48,104},{792,151,42,"e49e49",74,75}})
 finish("office",300,{66,300,320,247,501,300,824,300})
end

if init("archive",725,380,99) then
 layer("Inside the patched cell wall")
 wall(0,0,725,380,12,"282332","65483e",N)
 for x=12,721,102 do
  vault(x,20,54,183)
  lancet(x,61,12,78,"544247")
 end
 band(0,84,725)
 for _,x in ipairs{16,138,231,380,526,598,712} do pillar(x,0,300) end
 layer("Two faces of the same brick")
 wall(95,86,146,207,9,"392c35","765343",V)
 for j=0,34 do
  local y=95+r(175) local x=105+r(111)
  chip(x,y,r(12),r(4)==1 and J or W)
 end
 slitback(100,143,96)
 wall(94,140,153,41,9,"392c35","765343",V)
 wall(94,223,155,72,8,"392c35","765343",V)
 band(91,219,163)
 b(95,180,151,5,N)
 b(98,185,144,2,D)
 for u=109,226,24 do iron(u,184,37) end
 gate(65,300,30) gate(660,300)
 layer("Ledger loft • books and speaking tube")
 books(245,104,118,115) books(513,90,90,199)
 for x=389,509,21 do
  b(x,39,12,190,U) b(x+2,38,8,192,"553738") b(x+3,39,3,187,bronze)
  for y=50,189,51 do plate(x-1,y,14,6) end
 end
 for j=0,1 do
  local top=42+j*55
  for d=0,9 do ring(417+j*41,top,27-d,d==3 and bronze or W,nil,pi,2*pi) end
 end
 b(449,143,17,107,bronze) b(456,144,9,104,W) b(451,148,3,94,"bd7c4c")
 for j=0,2 do plate(446,146+j*34,23,11) end
 disk(459,243,24,N) disk(459,243,22,bronze) disk(459,243,19,"b77d50") disk(459,243,17,U)
 ring(459,243,21,"d5995a") ring(459,243,14,W) ring(459,243,10,W)
 for y=236,251,4 do b(452,y,14,1,bronze) end
 layer("Edrin's hiding place")
 desk(299,300,73)
 poly(265,227,{-1,1,13,-2,26,1,44,-3,52,-1,60,19,5,19},"704944")
 poly(265,227,{0,0,12,-2,26,1,45,-2,51,0,56,17,5,17},"c49a63")
 line(290,229,293,243,W)
 for j=0,4 do b(272,230+j*3,6+r(12),1,"866142") end
 disk(306,234,6,"965141") ring(306,234,4,"d0784b")
 chain(327,21,145,N,J) gear(327,164,16,12,bronze,B)
 layer("Threshold and smoke")
 deck(0,300,725) trim(0,300,725)
 lantern(263,112,false) lantern(608,128,true)
 glowing({{264,169,99,"e58c46",94,165},{604,148,75,"c9854b",63,116},{159,199,66,"6d97bb",48,46}})
 finish("archive",300,{65,300,293,239,459,243,660,300})
end

local function rack(x,y)
 plank(x,y,83)
 for j=0,7 do
  local u=x+3+j*10
  local d=r(11)+5
  b(u+3,y+5,1,d,B) b(u,y+d+3,7,16,"896147")
  b(u+1,y+d+3,5,11,"bf915f")
  b(u+3,y+d+7,2,3,"70483b")
  b(u+1,y+d+12,4,1,W)
  p(u+2,y+d+4,K)
 end
end
local function cage(x,y,a,d)
 local m=x+F(a/2)
 for _,j in ipairs{-1,1} do
  line(m,y-17,m+j*(a*.5-3),y+3,N)
  line(m,y-16,m+j*(a*.5-3),y+4,L)
 end
 ring(m,y-18,5,U) ring(m,y-18,4,J) ring(m,y-18,3,D)
 for j=4,a-6,10 do iron(x+j,y,d) end
 for _,j in ipairs{0,8,35,d-20,d-10} do plate(x,y+j,a,8) end
 for _,j in ipairs{x+3,x+a-7} do
  b(j,y+1,5,d-7,N) b(j,y+3,2,d-9,L)
  for v=12,d-4,19 do p(j,y+v,G) end
 end
 b(m-2,y+38,10,16,W) b(m,y+40,5,10,J) ring(m+3,y+47,4,U)
end
local function bracing(x,y,a,d)
 for j=1,8 do
  line(x,y+j,x+a,y+d+j,j==1 and L or (j==2 and Q or V))
  line(x+a,y+j,x,y+d+j,j==1 and L or (j==2 and Q or V))
 end
 plate(x+a*.5-6,y+d*.5-2,13,11)
end
if init("ropewalk",1360,900,39) then
 layer("Winch pier • shaft")
 wall(0,0,85,900,16,D,L,V)
 wall(856,0,504,900,18,D,L,V)
 wall(0,391,871,509,15,N,Q,N)
 band(0,388,871,D)
 for x=126,819,149 do
  vault(x,401,65,424)
  for j=-1,1 do lancet(x+j*31,452+A(j)*27,12,183,"284359") end
  grate(x-36,649,72,127)
  pillar(x+73,387,439)
 end
 wall(169,0,220,316,20,V,L,V)
 wall(676,0,190,223,18,D,Q,V)
 vault(282,3,108,206)
 gate(300,218,40)
 for x=888,1360,96 do
  vault(x,9,47,204)
  lancet(x,46,15,109,"324b5c")
  b(x-35,127,72,9,N)
 end
 for _,x in ipairs{198,365,862,1002,1234} do pillar(x,0,213) end
 gate(1300,218,41)
 layer("Service viaduct • shelter above the drop")
 for j=0,2 do
  local x=286+181*j
  bracing(x,350,180,104)
 end
 for _,x in ipairs{300,644,810} do
  pillar(x,340,477) band(x-24,355,49)
 end
 gallery(193,218,205,"wood")
 gallery(692,218,168,"wood")
 gallery(193,344,665,"iron")
 for _,y in ipairs{466,592,714} do
  gallery(220,y,639,"iron")
  salt(232,y+12,554,25)
 end
 deck(858,218,502) trim(858,218,502)
 deck(0,820,1360) trim(0,820,859)
 layer("The chain well • broken rail and teeth")
 -- Ashlar separation and pressure doors above the rescue walk.
 for _,x in ipairs{201,843} do
  iron(x,310,39) iron(x+13,312,37) b(x-4,310,24,3,Q)
 end
 for _,u in ipairs{219,777} do
  for j=-1,1 do
   b(u+j*26,180,7,34,V)
   chain(u+j*26+3,175,34,N,B)
  end
 end
 for j=1,3 do
  line(190,180+j,211,188+j,L)
  line(211,188+j,221,184+j,Q)
  line(195,190+j,185,198+j,W)
 end
 b(192,171,5,42,N) b(192,175,2,37,B)
 chip(199,208,12,I) chip(200,212,6,B)
 for y=0,755,83 do
  plate(67,y+6,28,15)
  b(72,y,8,82,N) b(72,y,2,85,L)
  b(83,y+12,1,64,B)
  for j=0,3 do p(74,y+13+j*19,J) end
 end
 chain(144,0,737,N,L) chain(159,0,547,N,B)
 ring(159,548,6,L) ring(144,740,5,B)
 for y=449,729,119 do
  b(195,y-5,7,44,D)
  chain(200,y-5,49,N,J)
  gear(198,y+9,11,10,Q,B)
 end
 layer("High cable walk • suspended tackle")
 for x=388,715,151 do
  for j=1,4 do
   line(x,-5+j,x+149,58+j,V)
   line(x+150,j,x,56+j,Q)
  end
  plate(x-3,8,9,50)
  b(x+11,0,3,62,B)
 end
 for j=0,2 do
  b(370,46+j*7,395,10,N) b(370,48+j*7,395,4,Q) b(370,48+j*7,395,1,B)
 end
 for _,q in ipairs{{409,80,18},{614,51,23},{698,75,16}} do gear(q[1],q[2],q[3],14,Q,B) end
 for _,q in ipairs{{36,214,62,103},{171,469,53,89},{605,563,81,125},{447,676,62,121}} do
  chain(q[1]+q[3]*.5,0,q[2]-17,N,L) cage(table.unpack(q))
 end
 layer("Transfer deck • worn loading shed")
for _,x in ipairs{689,835,1029,1159} do
 chain(x,11,111,N,B)
 ring(x,126,8,B) ring(x,126,7,Q)
end
rack(965,273) rack(1064,273)
for x=885,1335,125 do
 vault(x,316,56,310) grate(x-43,399,86,139)
end
band(861,352,499)
for _,q in ipairs{{276,533,88,42},{508,664,122,42},{565,773,76,39}} do
 local x,y,a,d=table.unpack(q)
 wall(x,y,a,d,10,U,W,N)
 plank(x-2,y,a+4) plank(x-2,y+d-3,a+4)
 for j=6,a-3,17 do iron(x+j,y,d+4) end
end
layer("Capstan platform • winding drum")
 for _,u in ipairs{862,887} do
  b(u-4,122,83,72,N)
  for j=2,82,5 do
   b(u+j-4,128,4,60,"694a3e")
   b(u+j-4,129,2,58,"332735")
   b(u+j-2,130,1,6,"b48250")
   b(u+j-2,168,1,11,W)
  end
 end
 for j=0,7 do
  line(908,118+j,693,85+j,j==0 and J or U)
  line(768,100+j,642,95+j,j==0 and J or U)
 end
 disk(916,153,49,N) disk(916,153,45,D)
 gear(916,153,41,22,bronze,"ac8662")
 for j=0,1 do
  line(874+j,151,900+j,200,Q) line(954+j,138,936+j,202,W)
 end
 bracing(874,175,77,32) plate(867,199,91,12)
 drape(1267,29,21,98,true)
 layer("Vestibule • glimpse of the trap and brake")
vault(1117,71,37,138)
 chain(1181,0,69,N,B)
 plate(1162,69,41,33)
 plate(1164,75,37,3)
 b(1172,81,23,17,U)
 b(1174,82,18,5,bronze)
 b(1176,87,2,8,J)
 gear(1208,171,22,15,W,J)
 plate(1174,192,69,10)
 salt(883,259,368,95)
 lantern(1028,92,true) lantern(1274,118,false)
 glowing({{1087,158,126,"d9834d",45,110},{1282,157,98,"ffc75a",73,111},{931,125,99,"bd8158",34,62}})
 finish("ropewalk",218,{193,218,193,344,338,820,1120,218,1300,218})
end
local function rim(x,y,d,k)
 ring(x,y,d,k,n(d*.165))
end
local function brass_bell(x,y,d)
 -- Bell silhouette defined by a stitched rib profile, verdigris seams at the lip.
 local rib={{0,24},{6,37},{12,43},{20,46},{27,53},{37,59},{56,63},{88,65},{110,73},{125,82},{130,89},{136,90},{141,95},{145,94}}
 for q=1,#rib-1 do
  local a,v=table.unpack(rib[q])
  local l,u=table.unpack(rib[q+1])
  for j=a,l-1 do
   local r0=n((v+(u-v)*(j-a)/(l-a))*d)
   local Y=y+n(d*j)
   for t=-r0,r0 do
    local z=t/r0
    local beam=.5*math.exp(-A(z+.61)*9)+.3*(1-z)*.46
    local k=mix("1e2430","917354",beam)
    if A(z)>.91 then k=V elseif z>.45 then k=mix(k,"48695d",.24) end
    if q==3 or q==6 or q==10 or q==12 then k=mix(k,J,.28) end
    b(x+t,Y,1,math.ceil(d),k)
   end
  end
 end
 for j=1,n(230*d) do
  local u=x+r(92*d)-46*d local v=y+31*d+r(81*d)
  chip(u,v,1+r(7),"34433f")
  if j%7==1 then b(u,v,1,r(18),"4a695f") b(u+1,v,1,r(9),"617665") end
 end
 for _,q in ipairs{{22,41},{27,51},{43,58},{51,59},{92,65},{97,66},{118,76},{131,85},{137,90}} do
  local v=y+q[1]*d local z=n(q[2]*d)
  for _,side in ipairs{-1,1} do
   local a=side==-1 and pi or 0
   ring(x,v,z,side==-1 and V or U,n(z*.14),0,pi)
   ring(x,v-1,z,side==-1 and J or "77603f",n(z*.14),0,pi)
  end
 end
 disk(x,y+142*d,n(d*93),U,n(d*14)) disk(x,y+142*d,n(d*91),N,n(d*11))
 rim(x,y+142*d,n(d*90),J)
 disk(x,y+151*d,n(d*16),U) ring(x,y+151*d,n(d*16),bronze)
 ring(x,y+75*d,n(d*17),bronze) ring(x,y+75*d,n(d*14),"78503c")
 for j=-2,2 do line(x+j*4*d,y+70*d,x,y+84*d,"966443") end
end
if init("cistern",1240,572,29) then
 layer("Bellhouse • recessed wall")
 wall(0,0,1240,572,17,"131d2a","29505a")
 for x=91,1200,175 do
  vault(x,5,92,333)
  for j=-1,1 do
   lancet(x+j*40,51+A(j)*38,19,167,"284658")
  end
  b(x-62,251,124,4,"294652") b(x-59,255,118,72,"1c3240")
  for j=0,5 do b(x-62,255+j*12,124,1,"2b414c") end
  pillar(x+87,29,315)
 end
 gate(66,344)
 for _,x in ipairs{32,163,352,872,1040} do salt(x,33,62,109) end
 layer("The oil works • lower race")
 wall(0,356,1240,139,12,"13212e","31434b")
 for x=37,1199,156 do
  vault(x,369,68,121)
  grate(x-44,405,86,72)
  salt(x-45,402,74,65)
 end
 for _,x in ipairs{36,301,837,1014} do pillar(x,324,163) end
 gate(190,492) gate(1184,492)
 for j=1,6 do
  local y=378+j*15
  b(0,y,1171,1,alpha("5f8982",55))
  for v=0,40 do chip(r(1200),y,2+r(18),alpha("6f9d96",81)) end
 end
 layer("High water bell • spent and sealed")
 for _,u in ipairs{512,545,608,631} do chain(u,0,145,N,B) end
 plate(497,118,160,16)
 for _,x in ipairs{553,570,587} do ring(x,142,10,bronze) ring(x,142,9,J) ring(x,142,8,U) end
 brass_bell(572,143,1)
 iron(447,257,82) iron(703,257,82)
 chain(448,0,262,N,L) chain(704,0,262,N,L)
 layer("Bell collar • pitting, crown and chalk measure")
disk(571,296,14,W) disk(575,296,12,"583b33")
ring(571,296,13,bronze,nil,pi*.65,pi*1.32)
chip(565,291,5,"b47c4d") b(564,294,3,5,J)
ring(572,284,92,bronze,14,0,pi) ring(572,283,92,"a47347",14,0,pi)
for x=0,29 do
 local u=536+r(80) local v=157+r(104)
 chip(u,v,1+r(6),r(3)==0 and "787050" or "3d4340")
end
layer("Spillway • wall steps and pressure pipes")
 for _,x in ipairs{133,771,844,915,958} do
  b(x,85,19,253,N) b(x+1,85,15,253,"2f393d") b(x+3,85,4,251,"4c645d")
  for y=89,311,36 do plate(x-3,y,24,8) end
 end
 for j=0,5 do
  local x=1029+j*19
  local y=344+j*24
  b(x,y,21,18,D) b(x,y,21,4,L) b(x,y,19,1,G) b(x+1,y+7,16,2,Q)
  line(x,y+17,x+19,y+41,N)
 end
 for _,x in ipairs{161,957} do
  plate(x-9,198,20,126)
  for j=0,24 do b(x-3,204+j*5,j%3==0 and 9 or 3,1,j%3==0 and opal or B) end
 end
 layer("Mouth of a covered race")
 gallery(0,344,1030,"iron")
 deck(0,492,1240)
 trim(0,492,1240)
 for x=46,1200,163 do
  grate(x,517,93,32)
  salt(x,539,88,34)
 end
 for _,x in ipairs{126,239,901,1151} do lantern(x,161+r(63),true) end
 glowing({{181,227,88,"528d97",53,102},{588,192,160,"5ec1c7",35,171},{540,443,263,"5ca9ae",31,73},{913,241,83,"dd954a",52,98},{1152,237,66,"ce8851",49,112}})
 finish("cistern",492,{66,344,190,492,571,492,900,315,1184,492})
end

if init("lift",806,680,22) then
 layer("Freight tower • cladding")
 wall(0,0,806,680,18,"18192b","3e3842")
 for x=53,420,118 do
  vault(x,18,60,252)
  for j=-1,1 do lancet(x+j*25,61+A(j)*26,11,85,"584451") end
  grate(x-31,174,65,75)
 end
 gate(65,300)
 for _,x in ipairs{96,212,351} do
  vault(x,341,71,250)
  lancet(x,386,24,120,"354858")
  grate(x-47,487,93,83)
 end
 for _,x in ipairs{130,362,760} do pillar(x,17,582) end
 band(0,127,806)
 layer("Freight aperture • the sheared line")
 wall(424,0,292,599,18,V,D,N)
 for x=432,742,74 do
  pillar(x,0,600)
  for j=0,3 do bracing(x,j*149,73,145) end
 end
 for x=450,703,68 do
  slit(x,81,17,504,V)
  b(x,131,1,367,L)
  b(x-5,177,1,368,Q)
  chain(x+14,0,580,N,L)
 end
 gate(746,600)
 for j=-3,3 do
  b(606+j,0,1,140+r(22),j%2==1 and bronze or U)
  line(606+j,136,606+j*3,158+r(17),j<0 and L or W)
 end
 for _,x in ipairs{574,690} do chain(x,0,239,N,B) end
 chain(628,0,211,N,J)
 cage(564,226,133,175)
 numeral(610,265,"b39165")
 plate(605,277,43,18)
 ring(626,285,6,bronze)
 chain(625,293,39,N,J)
 -- A second length of the rope stays in the hoist eye, below the broken end.
 for j=-2,2 do line(628+j,217,614+j*3,186-r(14),j<0 and bronze or W) end
 layer("Rack • eight tags, a chute and a count")
 rack(157,166)
 rack(241,166)
 for j=0,1 do
  local x=131+j*94
  for u=0,3 do b(x+5+20*u,200,4,63,Q) end
  for u=0,2 do
   local y=216+u*18
   plank(x,y,93)
   for t=0,5 do chip(x+3+r(82),y-3,3+r(8),t%2==0 and J or paper) end
  end
 end
 for _,x in ipairs{105,321,423,756} do lantern(x,108+r(55),true) end
 layer("Landing and pit • the lower channels")
 -- Service guide rails, reachable from the interior ladder.
 gallery(0,300,430,"iron")
 gallery(150,445,280,"iron")
 deck(0,600,806)
 trim(0,600,806)
 for x=470,682,83 do grate(x,618,78,60) end
 for x=435,696,84 do chain(x,395,202,N,B) chain(x,614,69,N,B) end
 plate(367,240,39,54)
 plate(501,539,33,55)
 for j=0,2 do
  local x=178+j*139
  b(x-17,545,57,42,N) plank(x-18,544,59) plank(x-18,581,59)
  for u=0,4 do iron(x-16+u*13,548,39) end
 end
 glowing({{184,199,122,"dc9b63",57,96},{610,287,167,"8d7290",45,230},{465,557,97,"647891",61,88}})
 finish("lift",600,{65,300,191,300,385,300,497,599,746,600})
end

if init("yard",640,360,49) then
 layer("Ash • rain behind the scales")
 grad(0,0,640,160,"192237","4a6774")
 grad(0,160,640,169,"4a6774","1c2231")
 for x=0,640,17 do
  local y=109+r(39)
  b(x,y,13,57,"354959")
  poly(x,y,{-2,0,4,-9,7,-25,16,0},"354959")
  for v=0,2 do b(x+3+v*3,y+3,1,11,"58717b") end
 end
 layer("Weighhouse • receding load bays")
 wall(0,182,640,178,14,"141b29","384150",V)
 for _,x in ipairs{75,190,320,450,565} do
  local a=x==320 and 76 or 64
  vault(x,-12,a,207)
  slit(x,15,a-18,166,"24364a")
  for j=-1,1 do lancet(x+27*j,34+20*A(j),11,98,"334c61") end
 end
 for _,x in ipairs{14,128,245,395,512,623} do
  pillar(x,0,255)
  band(x-26,108,51)
  salt(x-11,125,25,68)
 end
 for x=0,632,48 do
  vault(x,193,27,104)
  b(x-13,222,25,66,"1a2534")
  b(x-10,222,1,61,"27384a")
 end
 for x=0,600,155 do
  b(x+56,218,13,76,Q) b(x+57,220,3,70,L)
 end
 layer("The brass sun • clerestory and standard")
 wineglass(320,79,61,12)
 for _,x in ipairs{72,213,429,568} do drape(x,0,18,118,true) end
 layer("Far platform • servants of the count")
 band(160,172,320)
 b(160,181,320,9,V)
 b(160,186,320,1,B)
 for j=1,21 do
  local x=165+j*14
  b(x,179,5,9,Q) p(x+1,180,B)
 end
 for _,x in ipairs{232,408} do
  iron(x-2,18,161)
  gear(x,145,17,10,W,"986846")
 end
 for _,x in ipairs{22,50,590,618} do
  chain(x,0,131,N,B)
  gear(x,131,11,12,Q,B)
 end
 for _,x in ipairs{81,559} do
  b(x-13,144,28,19,V)
  for j=0,4 do chip(x-8+r(14),146+r(13),6,W) end
  lantern(x,159,true)
 end
 layer("Cable shadows • old waterline")
for x=27,607,48 do
 b(x-10,229,20,34,alpha("31435a",51))
 for j=0,3 do b(x-11+6*j,230,2,38,alpha(N,103)) end
 b(x-11,246,23,2,alpha(N,84))
end
for _,x in ipairs{94,261,381,547} do
 salt(x,194,38,36)
end
layer("The doors • cut off returns")
 gate(38,300,32) gate(597,300,32)
 for _,x in ipairs{1,635} do iron(x,0,302) end
 layer("Scale bed • neutral seam and heel catches")
 wall(0,301,640,59,14,D,L,V)
 for j=0,5 do
  local y=269+j*5
  b(0,y,640,5,mix(D,L,j*.14))
  b(0,y,640,1,D)
  for x=0,640,32 do
   local u=x+(x-320)*j*.013
   line(u,y,u+(x-320)*.013,y+5,D)
   for q=1,2 do chip(u+r(25),y+2,r(7),mix(Q,L,j*.2)) end
  end
 end
 deck(0,300,640)
 for _,x in ipairs{120,445,483,523} do
  for j=0,16 do
   local u=x+r(28)
   local v=291+r(8)
   chip(u,v,2+r(5),r(3)==0 and "676359" or L)
  end
 end
 b(319,278,3,39,N) b(319,278,1,35,G) b(320,278,1,36,Q)
 for j=1,7 do b(319-j,319-j,j*2,1,j<4 and B or Q) end
 plate(0,319,99,15) plate(541,319,99,15)
 for _,x in ipairs{107,188,454,532} do
  gear(x,334,14,12,Q,"736454")
  for j=0,4 do chip(x+r(8),351+r(7),r(7),L) end
 end
 glowing({{317,71,171,"90afcb",38,123},{77,167,67,"dc8547",48,75},{560,169,67,"dc8547",48,75}})
 finish("yard",300,{78,300,146,300,320,300,464,300,494,300})
end

-- A cutout page. A full-height entrance pier is the near plane during the reveal.
if init("rig",1024,512,193) then
 layer("Foreground • iron reveal")
 wall(0,0,152,360,21,N,Q,N)
 for x=5,146,23 do
  iron(x,0,360)
  for t=3,350,35 do plate(x-3,t,13,6) end
 end
 for j=0,4 do
  local y=j*91
  band(0,y,152,D)
  plate(0,y+16,152,12)
  for x=20,148,23 do disk(x,y+21,3,U) ring(x,y+21,2,W) p(x-1,y+20,J) end
 end
 pillar(124,0,360)
 b(148,0,6,360,V) b(150,0,2,360,L)
 layer("Interior return • shadow")
 b(0,0,154,360,alpha("030510",71))
 chain(165,0,341,N,L)
 layer("Doors • freight grille, pressure return")
 for x=183,258,10 do iron(x,3,120) end
 for _,y in ipairs{4,11,63,107} do plate(181,y,78,10) end
 for j=0,7 do poly(185+j*10,114,{-3,0,4,0,0,10},Q) end
 plate(200,53,40,29) numeral(207,61,"ae835c")
 b(206,72,26,2,W)
 layer("Ladders • travelling rail and guide drum")
 for y=0,154,11 do
  b(279,y,28,6,N) b(280,y,25,4,W) b(282,y,25,1,"bc8853") b(283,y+1,14,1,J)
 end
 for _,u in ipairs{278,302} do
  iron(u,0,154)
  for j=0,13 do b(u-1,11*j,6,4,W) b(u,11*j,4,1,J) p(u+1,11*j+1,K) end
 end
 for j=0,1 do
  local y=j*58+8 local d=110+24*j
  gallery(333,y,d,j==0 and "wood" or "iron")
  plate(333,y+8,d,14)
  b(334,y+1,d-2,2,bronze)
  b(334,y,d-2,1,"f0bf72")
  for x=340,333+d-4,18 do b(x,y+10,8,9,Q) b(x+1,y+10,4,1,B) p(x+3,y+12,J) end
  for _,x in ipairs{338,321+d} do b(x,y+1,8,16,U) b(x+1,y+1,4,16,J) p(x+3,y+4,K) end
 end
 chain(323,0,358,N,B) chain(315,0,358,N,J)
 layer("Counterweight • release and brake")
 cage(480,21,90,132)
 for _,x in ipairs{579,612} do iron(x,3,112) end
 for j=0,4 do
  b(583,19+j*16,29,15,V) b(584,19+j*16,28,10,Q)
  b(584,19+j*16,26,3,L) b(585,19+j*16,15,1,B)
  b(587,21+j*16,2,13,D)
 end
 plate(577,9,42,11) plate(578,96,41,11)
 ring(598,6,5,J) ring(598,6,4,N)
 for j=1,3 do b(590+j*5,35,3,22,"967154") end
 -- Handwheel with polished grips.
 for j=1,8 do
  local t=j*pi*.25
  local x=675+34*cos(t) local y=110+34*sin(t)
  line(675,110,x,y,N)
  line(675,109,x,y-1,J)
  disk(x,y,4,V) disk(x,y,3,J) b(x-1,y-2,3,1,K)
 end
 ring(675,110,31,N) ring(675,110,30,J) ring(675,110,29,K) ring(675,110,28,U)
 disk(675,110,9,V) disk(675,110,8,W) ring(675,110,7,J) ring(675,110,4,K)
 b(671,110,8,2,N)
 for j=0,2 do
  local x=738+j*36
  plate(x,76,31,45)
  b(x+3,79,24,39,W) b(x+4,81,21,36,U)
  ring(x+14,98,11,bronze)
  if j==0 then
   line(x+7,102,x+14,93,K) line(x+14,93,x+21,102,K) line(x+14,93,x+14,111,K)
  elseif j==1 then
   line(x+7,94,x+14,103,K) line(x+14,103,x+21,94,K) line(x+14,88,x+14,103,K)
  else
   b(x+6,96,18,4,K) b(x+11,94,8,8,"906544") b(x+13,95,4,3,T)
  end
 end
 -- The brass key has one long groove and a slashed bottom right corner.
 layer("Registry • XLVII keyway and stamp")
 plate(862,77,49,50)
 b(865,80,42,44,W)
 poly(886,102,{-18,-16,18,-16,18,10,10,19,-18,19},J)
 poly(886,102,{-17,-14,16,-14,16,8,8,17,-17,17},U)
 numeral(873,98,paper)
 for j=0,2 do b(877+j*8,110,4,6+j,K) b(877+j*8,86,4,6,W) end
 poly(941,99,{-14,-10,14,-10,14,6,9,11,-14,11},N)
 poly(941,99,{-13,-9,13,-9,13,5,8,10,-13,10},J)
 poly(941,99,{-12,-8,12,-8,12,4,7,9,-12,9},K)
 for j=0,2 do b(933+j*6,92,3,7+j,W) b(934+j*6,92,1,6,T) end
 b(932,102,18,1,J) b(931,104,14,1,T)
 ring(941,87,5,N) ring(941,87,4,K)
 -- The worn edge of the short rope and the broken balustrade.
 layer("Wayfinding • broken rail and landings")
 for j=0,4 do
  local x=638+j*56
  plate(x,0,41,48)
  b(x+4,5,33,37,"2d2531")
  b(x+5,6,31,35,V)
  if j<2 then
   local d=j==0 and -1 or 1
   for z=0,1 do
    local y=20+z*9
    line(x+11,y-3*d,x+20,y+4*d,j==0 and I or K)
    line(x+20,y+4*d,x+29,y-3*d,j==0 and I or K)
   end
   for k=-2,2 do p(x+20+k*3,37,J) end
  elseif j==2 then
   chain(x+20,6,11,N,B) b(x+12,17,17,11,J)
   b(x+13,19,15,2,K) b(x+9,32,23,2,"ffce7c")
   b(x+18,26,5,3,W)
  elseif j==3 then
   ring(x+21,19,6,"d88f64") b(x+12,19,18,1,bronze)
   b(x+14,27,15,2,J)
   for z=0,2 do b(x+11,31+z*3,19,1,"7b9f9a") end
  else
   for z=-1,1 do
    line(x+19+z*11,15,x+21,32,K)
    b(x+19+z*8,17,4,1,J)
   end
   b(x+20,11,2,12,"f2a049") b(x+20,25,2,2,"fed98a")
  end
 end
 for j=0,10 do
  local x=354+j*11 local y=152+j*11
  plate(x,y,16,6) b(x,y,16,1,B) p(x+1,y+1,G)
  line(x,y-17,x,y,V)
  line(x,y-18,x+11,y-7,L)
 end
 -- A scuffed recess, an open record, and hidden work slots.
 for _,x in ipairs{510,556} do
  b(x,189,32,22,U) b(x,187,31,19,paper)
  b(x+1,188,30,17,"cca675")
  line(x+4,188,x+4,202,"d5bb80")
  for j=1,4 do b(x+6,188+j*3,11+r(10),1,W) end
 end
 disk(581,199,5,O) ring(581,199,4,"b86b4d")
 for _,q in ipairs{{670,229,18},{723,232,25},{792,233,34}} do gear(q[1],q[2],q[3],12,"5c3b39",J) end
 -- Tide gauge needle, scrape progress, pebbles, marks and dirt.
 layer("Spindrift • froth and rim")
 for j=0,4 do
  local x=874+j*23
  chip(x,196,9,bronze) chip(x+4,194,5,paper) chip(x+1,198,5,W)
  b(x+2,195,4,1,j==0 and K or B)
 end
 for j=0,2 do
  local x=862+j*44
  for u=0,35 do
   local y=233+n(sin(u*.34+j)*2)
   b(x+u,y,1,3,"3b7277")
   p(x+u,y+1,j==1 and I or G)
  end
 end
 for j=1,28 do
  local x=865+r(82) local y=258+r(12)
  chip(x,y,2+r(5),"597673")
 end
 layer("Warm penumbra and cold aperture")
 glow(655,393,105,"ffbc64",155,104)
 glow(865,393,97,"94dded",132,94)
 layer("Guide • deck, axle, lock and seal",true)
 b(333,8,110,1,T) b(333,66,134,1,T) p(675,110,K) p(886,102,T) p(941,99,I)
 save("rig")
end

local function cel(layer,frame)
 i=layer:cel(frame) and layer:cel(frame).image or s:newCel(layer,frame,Image(s.spec)).image
end
if init("crew",192,64,7) then
 -- Each column is a 64 px wide worker with independent pause and return.
 local rows={
 -- brow at x,y from feet x and absolute y, first glove, second glove, left and right foot
 {6,26,14,29,15,35,-5,6},{5,25,13,30,14,36,-5,6},{3,24,11,31,12,37,-5,6},
 {1,23,9,32,10,38,-5,6},{-2,22,7,35,8,41,-5,6},{-3,21,7,36,8,42,-5,6},
 {0,22,9,33,10,39,-5,6},{4,24,13,29,14,35,-5,6},
 {2,22,10,32,11,38,-6,6},{-1,21,7,33,9,40,-6,5},{-3,20,6,33,8,40,-6,5},
 {-5,22,0,36,4,40,-8,3},{-9,22,-7,36,-1,41,-13,0},{-14,21,-12,36,-6,40,-18,-8},
 {-9,20,-4,36,-1,40,-13,-6},{-3,22,4,32,8,37,-9,4},{2,21,6,27,12,30,-6,5},{3,21,9,24,14,27,-6,5}
 }
 for z=2,#rows do s:newEmptyFrame() end
 local layers={}
 for _,key in ipairs{"Far legs and hands","Shirts and tied cuffs","Profile and ear","Foreground gloves","Reversed card","Guide • feet and wrists"} do
  layer(key,key:find("Guide")~=nil) layers[#layers+1]=l
 end
 for f,t in ipairs(rows) do
  s.frames[f].duration=f<9 and .15 or .12
  for who=0,2 do
   local anchor=32+64*who
   local x=anchor+t[1] local y=t[2]+({0,2,-1})[who+1]
   local hip=anchor+(f<11 and 0 or n((t[7]+t[8])*.5))
   local dark,fabric,rim,skin=table.unpack(({
    {D,"534a51","786452","aa7859"},
    {Q,"405463","557584","8d674f"},
    {"2e2834","66433d","835441","a7785d"}})[who+1])
   local function limb(x,y,u,v,k,j)
    for a=-2,2 do line(x+a,y,u+a,v,A(a)==2 and V or (a==-1 and j or k)) end
   end
   cel(layers[1],f)
   for _,off in ipairs{t[7],t[8]} do
    limb(hip,39,anchor+off,54,V,dark)
    b(anchor+off-2,54,6,2,V)
   end
   limb(x,y+7,anchor+t[5],t[6],dark,fabric)
   b(anchor+t[5],t[6],3,2,skin)
   cel(layers[2],f)
   local z=x-hip
   poly(hip,y,{z-5,5,z,3,z+5,8,4,41-y,5,44-y,-6,44-y,-6,40-y},V)
   poly(hip,y,{z-4,5,z,4,z+4,8,3,41-y,-4,41-y},fabric)
   line(hip-3,40,x-3,y+5,rim)
   b(hip-5,38,9,3,U) b(hip-4,38,6,1,bronze)
   cel(layers[3],f)
   stamp(x-4,y-3,{{a=V,b=dark,c=fabric,d=rim,e=skin,f="d9a374"},
    "..ccdba.","abddddba","acbbbeea","abbaebf.","..bbecef","..abbee.","...aae.."})
   if who==2 then b(x-6,y,5,3,dark) b(x-6,y,3,1,fabric) end
   if who==0 then b(x-3,y-3,5,1,I) end
   cel(layers[4],f)
   local u,v=anchor+t[3],t[4]
   limb(x-3,y+6,x-3,y+13,fabric,rim) limb(x-3,y+13,u,v,dark,fabric)
   b(u,v-1,4,3,skin) p(u+1,v-1,"d7976e")
   if who==1 and f>=16 then
    cel(layers[5],f)
    b(u+3,v-5,8,12,f==16 and U or paper) b(u+5,v-2,5,1,W) b(u+5,v+1,4,1,W)
   end
   cel(layers[6],f) p(u,v,T) p(hip,55,I) p(anchor+t[5],t[6],K)
  end
 end
 tag(1,8,"haul") tag(9,11,"listen") tag(12,14,"withdraw") tag(15,18,"show_card")
 save("crew")
end

-- Narrative and wear pass. These cuts are separate from the room paintings:
-- doorway backing is behind the bars, and the exposure of a spillway changes.
if init("signatures",640,384,199) then
 layer("Thresholds • beyond raised portcullises")
 for variant=0,1 do
  local x=40+80*variant
  local a=variant==0 and "71624f" or "445e68"
  local c1=variant==0 and "a78254" or "74a79d"
  slit(x,3,34,100,N)
  slit(x,6,31,97,D)
  slit(x,8,29,94,V)
  slit(x,22,23,79,a)
  slit(x,23,22,80,V)
  slit(x,36,13,64,D)
  slit(x,39,11,63,mix(a,V,.49))
  for j=-1,1 do slit(x+j*6,48+A(j)*5,2,30-A(j)*5,a) end
  for j=0,5 do
   local u=j*4+11 local y=75+j*5
   b(x-u,y,u*2+1,5,N) b(x-u,y+1,2*u,3,mix(a,V,.42+j*.05))
   b(x-u,y,u*2,1,mix(c1,Q,.09+j*.12))
   b(x+3-j*3,y,5+j*2,1,mix(c1,a,.2))
   chip(x-j*3-8,y+2,4,a)
  end
  for _,side in ipairs{-1,1} do
   local u=x+side*26
   line(u,31,u,89,Q) line(u+side,30,u+side,94,L)
   for j=1,7 do
    local y=24+8*j
    b(u-3,y,7,3,D)
    b(u-3,y,6,1,B) p(u,y+2,N)
   end
  end
 end
 layer("Haze in the arch")
 glow(40,56,23,"a78254",45,33)
 glow(120,56,23,"74a79d",45,33)
 layer("Fallen • shaft and torn handhold")
 local pal={a=N,b=D,c=W,d=J,e=K,f=paper,h="f9da98",j=Q,k=G,l=I,m="795652",t="b0bfa8",x="bc5237"}
 chain(185,0,22,V,L)
 stamp(174,21,{pal,
 "...aaddaaa..aaaac....","..adfffhffffffdcdc...","..cffhhhffffffftfc...","..cfffffffffffdfec...",
 ".adfffdddeeeeddffd...","..dddcbaaaddccaacc...","..ccaaaabddaaaabbc...","..ccbaaadddbbaabbc...",
 "..dcdddecbcdeddfca...","...dffffaabdtfffc....","...aacddccdcddea.....",".....cfcfcfdfca......",
 ".....acffdfddba......",".......acccba........"})
 for j=0,2 do
  line(179,40+j*6,185,45+j*6,j==0 and K or "bd6d43")
  line(185,45+j*6,191,40+j*6,j==0 and K or "bd6d43")
 end
 for j=0,3 do
  line(169+j,60,171+j,73,j<2 and W or O)
  line(170+j,73,167+j,92,j==1 and "833b31" or W)
  line(169+j,82,174+j,97,j==1 and "833b31" or W)
 end
 for j=0,13 do
  local x=175+r(24) local y=72+r(33)
  chip(x,y,r(6)+1,j%3==0 and "9e7351" or "4d3435")
 end
 layer("The brass seam • inlaid shoe, scuffed toes")
 for j=0,3 do
  local x=212+j*17
  poly(x,8,{0,0,14,0,16,6,15,16,2,15},N)
  poly(x,8,{1,1,13,1,15,6,14,12,2,12},bronze)
  b(x+1,9,11,2,K) b(x+3,13,12,1,"b9945e")
  b(x+4,14,4,1,J) p(x+4,10,T) p(x+12,14,N)
  for k=0,8 do p(x+r(10)+3,9+r(6),k%2==0 and N or J) end
 end
 for j=0,4 do
  local x=217+j*9
  stamp(x,36+j%2*9,{pal,".kkk..",".lttt.","..mkk.","..kjt.","......","..kt.."})
 end
 -- Worn buckle and blue thread caught by the weir.
 stamp(216,62,{pal,".....abcdefc.........","....cdfeeeddc........","...cddeaaabcd........",
  "...ddaa.....dd.......","...cead.....cd.......","....cdddddddc........",
  "...dajkttlkdaa.......","..ajkllltlttkka......","...jkkllttlkkkjka....",
  "...ajjkklltkkkkjjjk..","....ajklltlkjklljj...",
  "....abjkltttkjjjjkj..","....abjkltttkj..jkj..","....bjkkltttkj...j...",
  "....bjkllttklkj......","....ajkllttlkkjj.....","...akjklktlktljkja...",
  "..ajkllkktklkj..kj...","..ajktaklklk....j....","...jk..kkj..k........",
  "....k..j.k..j........","....j....k..........."})
 stamp(249,61,{pal,".....aaccdddda......",".....acffhfdccaa....","....aachhefdfffcda..","....acfffddefhffcc..",
  "....acfffddddddcdc..","....acehfddfddcdcd..","...adfffdddfdfdecc..","..adddeedddcddddcc..",
  ".acdddfffffddcdddca.","...cddddddxxxxxxxca.","..acdeecdddddxxxdca.","...cffffddcfddxxdda.",".....ddccccd.....ca."})
 layer("Spent bell • tide markers, foam and weir")
 -- 3 exposed drain mouth variations. Waterline is animated independently.
 for j=0,2 do
  local x=6+126*j local y=132
  casing(x,y,108,54)
  wall(x,y,108,54,8,"1d2c3a","2b454e",N)
  for f=0,3 do
   local u=x+15+f*26
   slit(u,y+5,12,48,L)
   slit(u,y+6,11,47,D)
   slit(u,y+8,9,45,N)
   for z=-1,1 do
    local v=y+16-A(z)*4
    b(u+5*z-1,v,3,51+y-v,Q)
    b(u+5*z-1,v,1,51+y-v,L)
    p(u+5*z,v+4,G)
   end
   b(u-10,y+35,20,2,Q)
   b(u-10,y+35,19,1,L)
   for z=0,2 do
    local t=u-6+r(10)
    b(t,y+32,2,4,verdigris) p(t+2,y+36,G)
   end
  end
  salt(x,y,108,54)
  for f=0,25 do chip(x+r(100),y+38+r(10),2+r(7),alpha(I,48+r(52))) end
 end
 -- 116 x 42 surface strip, behind and in front of the bell elevation.
 for j=0,41 do
  b(0,200+j,116,1,alpha(mix("306770","142736",j/42),180))
  for f=1,3 do
   local u=r(113)
   b(u,200+j,math.min(116-u,r(15)+2),1,alpha(j%2==0 and "86bfb7" or "162e39",100))
  end
 end
 b(0,200,116,1,"709e9b")
 for j=1,28 do chip(r(105),201+r(6),r(10),alpha(I,152)) end
 for a=0,2 do
  local u=126+a*82
  salt(u,201,77,40)
  for j=1,18 do
   local x=u+r(65)
   local y=201+r(12)
   chip(x,y,2+r(8),"537276") p(x,y+1,I)
  end
 end
 layer("Shaft traces and scoring")
 for j=0,2 do
  local x=8+112*j
  for m=0,57 do
   local u=x+r(92) local y=268+r(6)
   chip(u,y,r(7)+1,alpha(m%2==0 and H or N,r(146)+40))
   p(u,y+1,B)
   if m%7==0 then line(u,y,u+4,y+3,L) end
  end
  for m=0,22 do
   local u=x+r(96)
   b(u,279,1,1+r(19),alpha(B,64))
  end
  for m=1,3 do
   local u=x+16+m*19+r(13) local y=261+r(6)
   for v=0,3 do line(u+v*3,y,u+v*3-1,y+6,"775544") end
   line(u-3,y+6,u+11,y-1,J)
  end
 end
 for a=0,4 do
  local x=2+a*62 local y=318
  b(x,y,48,10,N)
  b(x+1,y,45,7,"172331")
  for z=0,9 do
   line(x+2+4*z,y+1,x+4+4*z,y+7,L)
   p(x+3+4*z,y+1,G)
   p(x+1+4*z,y+6,D)
  end
  for j=0,13 do
   local u=x+5+r(33)
   chip(u,y+r(7),1+r(7),alpha(H,85))
  end
 end
 for j=1,18 do
  local u=4+r(34)
  chip(u,342+r(8),1+r(9),j%2==0 and "587174" or "739092")
 end
 layer("Cell • sightlines through revised angle")
 -- This is our 4D.2 cell. Reframe the original source's painted arch,
 -- not the interactive characters or any screenshot, into two smaller slits.
 assert(app.params.ninth,"Pass the original intake master with --script-param ninth=...")
 do
  local source=assert(app.open(app.params.ninth))
  local original=Image(source.spec)
  original:drawSprite(source,1)
  source:close()
  for _,window in ipairs{{289,6,136,94,760,138,17},{428,6,142,34,819,252,9}} do
   local u,v,a,d,x,y,dist=table.unpack(window)
   for j=0,d-1 do for k=0,a-1 do
    local sx=x+k*(dist*.1)+j*.2
    local sy=y+j*(dist*.1)-k*.05
    p(u+k,v+j,mix(original:getPixel(n(sx),n(sy)),"47657c",.14))
   end end
  end
  for j=0,1 do
   local u=425+j*136
   chain(u,5,29,V,L)
  end
  mesh(290,6,132,93)
  for j=0,6 do
   local x=434+20*j
   b(x,7,3,33,V) b(x+1,7,1,33,L)
   p(x+1,15,G)
  end
 end
 layer("Ticket, floor grit and reedpen")
 -- Goose quill, bent nib. Empty ticket hook on the transfer wall.
 poly(450,64,{0,21,3,7,11,0,9,11,6,14},paper)
 line(448,88,460,64,"d8c090")
 line(457,81,458,79,J)
 for j=0,2 do line(454,74+j*3,460,70+j*3,J) end
 disk(449,89,5,N,3) b(445,86,8,4,D) b(446,85,6,1,B)
 p(446,87,G)
 ring(484,65,5,W)
 line(484,69,484,77,J)
 b(482,76,5,3,K)
 stamp(477,80,{{a=N,b=W,c=J,d=K},".aaaadcaa..",".acbddddc..",".bccdcbab..","acddcbaba..","acdddcbca..",".bdddbcba..",".abcccbba..","..aaaaaa..."})
 layer("Ragged line • split purchase and splinters")
 for j=0,3 do
  local u=395+j*59
  local y=133
  for n=0,16 do
   local x=u+r(32)
   local z=y+r(27)
   line(x,z,x+r(8),z-r(4),r(3)==0 and J or L)
  end
  for t=0,5 do
   local m=u+4+r(29)
   local z=y+17+r(11)
   ring(m,z,2+r(3),V,1) p(m,z-2,G)
  end
 end
 layer("Guide • apertures, pool and hinge",true)
 for _,xy in ipairs{{40,103},{120,103},{185,0},{245,19},{0,200},{54,132},{296,6},{428,6},{0,318}} do
  b(xy[1]-3,xy[2],7,1,T)
  b(xy[1],xy[2]-3,1,7,T)
 end
 save("signatures")
end
