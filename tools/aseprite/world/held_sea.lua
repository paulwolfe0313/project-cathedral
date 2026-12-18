-- One-time landscape workshop. Each master is independent of re-export.
local dir=assert(app.params.dir)
local S,I,ox,oy
local floor,abs,sin,cos,pi,max,min=math.floor,math.abs,math.sin,math.cos,math.pi,math.max,math.min
local seed=187
local function rnd(n) seed=seed*48271%2147483647 return seed%n end
local function round(a) return floor(a+.5) end
local function rgb(r,g,b,a) return app.pixelColor.rgba(floor(r),floor(g),floor(b),a or 255) end
local palette={}
local function c(hex)
 if type(hex)=="number" then return hex end
 if not palette[hex] then
  local n=tonumber(hex,16)
  palette[hex]=rgb(n>>16,n>>8&255,n&255)
 end
 return palette[hex]
end
local function tint(a,b,t)
 local r,g,bl=app.pixelColor.rgbaR,app.pixelColor.rgbaG,app.pixelColor.rgbaB
 a,b=c(a),c(b) t=max(0,min(1,t))
 return rgb(r(a)+(r(b)-r(a))*t,g(a)+(g(b)-g(a))*t,bl(a)+(bl(b)-bl(a))*t)
end
local function start(w,h) S=Sprite(w,h,ColorMode.RGB) I=nil ox,oy=0,0 end
local function layer(name)
 local l
 if I then l=S:newLayer() I=Image(S.spec) S:newCel(l,1,I) I=l:cel(1).image
 else l=S.layers[1] I=l:cel(1).image end
 l.name=name ox,oy=0,0
end
local function save(name)
 local path=dir.."/"..name..".aseprite"
 assert(not app.fs.isFile(path),"Refusing to replace "..path)
 S:newTag(1,1).name=app.fs.fileTitle(name)
 S:saveAs(path)
 print(name,S.width,S.height,#S.layers)
 S:close()
end
local function p(x,y,k)
 x,y=round(x)+ox,round(y)+oy
 if x>=0 and y>=0 and x<I.width and y<I.height then I:drawPixel(x,y,c(k)) end
end
local function box(x,y,w,h,k)
 k=c(k)
 for j=round(y),round(y+h)-1 do for i=round(x),round(x+w)-1 do p(i,j,k) end end
end
local function line(x,y,u,v,k)
 local n=max(1,math.ceil(max(abs(u-x),abs(v-y))))
 for i=0,n do p(x+(u-x)*i/n,y+(v-y)*i/n,k) end
end
local function arc(x,y,r,k,a,b,ys)
 local oldx,oldy
 for i=0,r*8 do
  local t=(a or 0)+((b or 2*pi)-(a or 0))*i/(r*8)
  local u,v=x+r*cos(t),y+(ys or r)*sin(t)
  if oldx then line(oldx,oldy,u,v,k) end
  oldx,oldy=u,v
 end
end
local function disc(x,y,r,k)
 for j=-r,r do local d=floor(math.sqrt(r*r-j*j)) line(x-d,y+j,x+d,y+j,k) end
end
local function loz(x,y,r,k)
 for j=-r,r do local d=r-abs(j) line(x-d,y+j,x+d,y+j,k) end
end
local function grad(w,h,a,b)
 for j=0,h-1 do box(0,j,w,1,tint(a,b,j/h)) end
end
local dark,sh,br,au,hi,iv="080914","38222a","916138","dbab5f","ffdf95","fff2c7"
local jade,wine="65d4c0","b33838"
local function star(x,y,r,k)
 line(x-r,y,x+r,y,k) line(x,y-r-1,x,y+r+1,k) p(x,y,iv)
end
local function arch(x,y,r,h,k)
 for i=-r,r do
  local d=floor(abs(i)^1.55/(max(1,r)^.55))
  box(x+i,y+d,1,h-d,k)
 end
end
local function palace(x,y,w,h,ink,face,edge,lit,spire)
 local r=floor(w/2)
 box(x-r,y,w,h,ink)
 box(x-r,y,r,h,face)
 for k=-r,r,max(2,r) do
  box(x+k,y-2,1,h+2,edge)
  if w>=9 then
   local point=y-r*2-rnd(r)
   line(x+k,point,x+k,y,ink) box(x+k-1,point+r,2,r*2,ink)
   box(x+k-1,y-4,3,2,face) p(x+k-1,y-4,edge)
  end
 end
 if spire then
  for i=0,spire do
   local d=floor((r+1)*(i/spire)^1.6)
   line(x-d,y-spire+i,x+d,y-spire+i,ink)
   p(x-d,y-spire+i,edge)
   if i%8==0 then line(x-d-1,y-spire+i,x+d+1,y-spire+i,face) end
  end
  line(x,y-spire-8,x,y-spire,ink) line(x-2,y-spire-5,x+2,y-spire-5,ink)
 end
 for j=y+1,y+h-4,15 do
  box(x-r-1,j-1,w+2,2,ink)
  line(x-r,j-1,x-1,j-1,edge)
  for i=x-r+1,x+r-2,3 do
   local glow=rnd(9)
   box(i,j+2,2,9,ink) p(i,j+1,ink)
   if lit and glow<4 then
    box(i,j+3,1,6,"995238") box(i,j+4,1,2,glow==0 and hi or "ee924d")
   else box(i,j+3,1,5,face) end
  end
 end
end

local id=app.params.room
local rooms={
 market={1810,560,"111628","929491","403b4b","242435","654039"},
 nave={1320,580,"071127","7096ae","313959","19192d","7e443b"},
 loft={1250,820,"1b223a","c98768","46405b","241d2b","784636"},
 cell={756,388,"100e22","806274","372b49","1a1827","502133"},
 court={1670,560,"0e2231","cad095","384758","152630","655035"},
 sump={1720,740,"081021","389c94","243c51","121c2a","483735"},
 kiln={996,394,"221225","f48042","563042","231826","9a4029"},
 weir={1076,402,"0e1f32","6bb9bd","243e57","131c2d","4e4c65"}}
local W,H,sky,light,stone,shade,timber=table.unpack(rooms[id] or rooms.market)
local G=H-80
local edge,deep,pale=tint(stone,light,.32),"090c18",tint(light,iv,.4)
local function choose(t) return t[1+rnd(#t)] end
local function noise(k,n) return tint(k,rnd(3)==0 and light or dark,rnd(n)*.01) end
local function poly(t,k)
 local low,high=9999,-9999
 for i=2,#t,2 do low=min(low,t[i]) high=max(high,t[i]) end
 for y=round(low),round(high) do
  local xs={} local j=#t-1
  for i=1,#t,2 do
   if (t[i+1]<=y and t[j+1]>y) or (t[i+1]>y and t[j+1]<=y) then
    xs[#xs+1]=round(t[i]+(y-t[i+1])*(t[j]-t[i])/(t[j+1]-t[i+1]))
   end
   j=i
  end
  table.sort(xs)
  for i=1,#xs-1,2 do box(xs[i],y,xs[i+1]-xs[i]+1,1,k) end
 end
end
local function beam(x,y,u,v,w,a,b)
 local dy=abs(u-x)>abs(v-y) and 1 or 0
 local dx=1-dy
 for i=-w//2,w//2 do
  line(x+dx*i,y+dy*i,u+dx*i,v+dy*i,(i==-w//2 or i==w//2) and deep or i==-w//2+1 and b or noise(a,12))
 end
 for i=1,2 do local z=(i==1 and .08 or .92) p(x+(u-x)*z,y+(v-y)*z,b) end
end
local function bricks(x,y,w,h,k,bh)
 local face=tint(k,deep,.64)
 box(x,y,w,h,face)
 for j=y,y+h-1,bh do
  local v=min(bh-1,y+h-j)
  local u=x
  while u<x+w do
   local n=min(w+x-u,(u==x and 2 or bh)+rnd(bh+6))
   local s=noise(k,17)
   box(u,j,n-1,v,s)
   box(u+1,j,n-2,1,tint(s,light,.16))
   box(u,j+v-1,n-1,1,tint(s,deep,.33))
   for i=1,n//3 do
    local a,b=u+rnd(n),j+rnd(v)
    if a<x+w-3 then box(a,b,1+rnd(3),1,noise(s,29)) end
   end
   if rnd(6)==0 then
    local a=u+rnd(n)
    for t=1,v-1 do p(a,j+t,face) p(a-1,j+t,tint(s,light,.15)) a=a+rnd(3)-1 end
   end
   if rnd(7)==1 then box(u+2,j+1,2+rnd(3),rnd(v),tint(s,shade,.49)) end
   u=u+n
  end
 end
end
local function ledge(x,y,w,k)
 box(x,y,w,6,deep) box(x+1,y+1,w-2,3,k) box(x+1,y,w-3,1,tint(k,light,.45))
 for i=2,w-3,7 do box(x+i,y+3,3,2,shade) p(x+i,y+3,edge) end
end
local function cable(x,y,u,v,sag,k)
 local lastx,lasty=x,y
 for i=1,100 do
  local z=i*.01 local t=x+(u-x)*z local h=y+(v-y)*z+sag*4*z*(1-z)
  line(lastx,lasty,t,h,k) lastx,lasty=t,h
 end
end
local function chain(x,y,n)
 for j=y,y+n,6 do
  box(x-2,j,5,5,deep) box(x-1,j+1,2,2,stone)
  box(x,j+2,2,5,dark) box(x-1,j+4,1,2,br) p(x-1,j,au)
 end
end
local function vine(x,y,h,base)
 local a=x
 for j=y,y+h do
  if rnd(3)==0 then a=a+rnd(3)-1 end
  box(a,j,2,1,base)
  if rnd(4)==0 then
   local side=rnd(2)*2-1
   local k=choose({"33464a","263e38","486343","1f3238","5a6941"})
   loz(a+side*2,j+1,1+rnd(2),k) p(a+side*2,j+3,k) p(a+side,j,"798457")
  end
 end
end
local function brush(x,y,r,k)
 for i=1,round(r*1.9) do
  local a=x+rnd(2*r)-r local b=y-rnd(r)
  line(x+rnd(r)-r//2,y,a,b,noise(k,28))
  if rnd(6)==1 then p(a,b,choose({"c39d59","a45448","759385"})) end
 end
end
local function canopy(x,y,r)
 for i=1,r*3 do
  local t=rnd(629)*.01 local d=rnd(r)
  local a,b=x+cos(t)*d,y+sin(t)*d*.65
  local k=choose({"1a3034","273c32","364f3b","243d39","34473a"})
  disc(round(a),round(b),rnd(5)+3,k)
  for n=1,18 do
   local u,v=a+rnd(12)-6,b-rnd(8)
   box(u,v,rnd(4)+1,rnd(2)+1,choose({"354d39","4d633f","1f3533","455b40"}))
   if rnd(3)==1 then p(u,v-1,choose({"81804b","6c7c4a","a68b52"})) end
  end
 end
end
local function branch(x,y,len,a,width,levels,green)
 local u,v=x,y
 local k=choose({"231f29","2b242d","191b27","241d22"})
 for n=1,5 do
  local t=a+rnd(9)*.07-.28
  local q,j=u+cos(t)*len/5,v+sin(t)*len/5
  beam(u,v,q,j,max(1,round(width*(1-n/9))),k,tint(k,light,.28))
  if width>6 then line(u+1,v,q+1,j,tint(k,light,.13)) end
  u,v=q,j
  if green and n==4 and len>50 then vine(round(u),round(v),15+rnd(42),"182629") end
 end
 if levels>0 then
  for _,side in ipairs({-1,1}) do branch(u,v,len*(.55+rnd(20)*.01),a+side*(.2+rnd(54)*.01),width*.57,levels-1,green) end
 elseif green then canopy(u,v,12+rnd(19)) end
end
local function window(x,y,r,h,lit)
 arch(x,y-3,r+3,h+5,deep) arch(x,y-2,r+2,h+3,edge)
 arch(x,y,r,h,dark) arch(x,y+3,r-2,h-5,lit)
 for j=-r+3,r-3,3 do
  local low=abs(j)+4+rnd(4)
  for k=low,h-4,4 do
   box(x+j,y+k,2,3,tint(lit,rnd(5)==0 and hi or deep,rnd(50)*.01))
   p(x+j,y+k,shade)
  end
 end
 box(x-1,y+2,2,h-2,deep) box(x-r,y+h//2,r*2,2,deep)
 ledge(x-r-5,y+h,r*2+10,stone)
end
local function skyplate()
 start(1080,550)
 layer("Firmament")
 local cx,cy=398,204
 if id=="loft" then cy=181 end
 for y=0,549 do
  local k=tint(sky,light,min(1,y/298)^1.42)
  box(0,y,1080,1,k)
  for i=1,45 do box(rnd(1080),y,rnd(24),1,noise(k,6)) end
 end
 layer("The upheld tide")
 for x=0,1079 do
  local h=round(123+sin(x*.018)*11+sin(x*.035)*6+sin(x*.34))
  if id=="nave" or id=="weir" or id=="loft" then
   box(x,0,1,h,"112b47")
   for y=h-45,h do
    local t=(h-y)*.018
    p(x,y,tint("628f9a","142940",min(1,t+.25*sin(y*.48+x*.018)+rnd(13)*.01)))
   end
   if rnd(3)==1 then box(x,h+rnd(3),rnd(8),1,pale) end
   if rnd(26)==1 then box(x,h+4,1,3+rnd(31),tint(light,sky,.18)) end
  end
 end
 for i=1,660 do p(rnd(1080),rnd(185),tint(light,sky,rnd(85)*.01)) end
 local mx=id=="market" and 359 or 444
 local my=id=="loft" and 206 or 210
 for r=78,23,-1 do
  if r%3==0 then disc(mx,my,r,tint(sky,light,.42+(78-r)*.01)) end
 end
 disc(mx,my,25,pale) disc(mx,my,22,tint(pale,iv,.46))
 for i=1,42 do
  local a,b=rnd(38)-19,rnd(38)-19
  if a*a+b*b<400 then box(mx+a,my+b,rnd(5),2,pale) end
 end
 layer("Storm front")
 for i=1,96 do
  local x,y=rnd(1160)-40,125+rnd(140)
  for j=1,17 do
   local d=rnd(14)
   box(x-2*d+rnd(38),y+d,12+rnd(83),1+rnd(3),tint(sky,light,.19+y*.001+rnd(15)*.01))
  end
 end
 layer("Ridgeline")
 for pass=1,3 do
  for x=0,1079 do
   local h=round(241+pass*27+sin(.012*x+pass)*24+cos(.033*x+pass)*11+sin(x*.26)*3+rnd(5))
   box(x,h,1,560-h,tint(light,sky,pass*.17+.12))
  end
 end
 layer("Old city")
 for i=1,98 do
  local x,y=rnd(1080),276+rnd(90)
  local k=tint(sky,light,.22+rnd(11)*.01)
  palace(x,y,7+rnd(22),247,k,tint(k,light,.12),tint(k,light,.26),false,12+rnd(52))
 end
 save("backgrounds/"..id.."_horizon")
end

local function house(x,y,w,h,tilt)
 local plaster=choose({"705557","645257","584852","525161","786056"})
 local beamc="241d2b"
 local r=w//2 local u=x+r+tilt
 bricks(x,y,w,h,tint(plaster,shade,.52),8)
 local n=round(w*1.04)
 poly({x,y,u,y-n,x+w,y},plaster)
 for j=0,n-2,7 do
  local t=j/n
  for k=floor(x+t*(u-x))+4,floor(x+w+t*(u-x-w))-4,9 do
   box(k,y-j,7,2,noise(plaster,20))
  end
 end
 for i=-1,1,2 do
  local a=i==-1 and x or x+w
  local b=a+i*10
  poly({b,y+4,u,y-n-14,u+27,y-n-24,b+27,y-6},shade)
  for j=0,n+12,5 do
   local q=u+(b-u)*j/(n+12)
   line(q,y-n-10+j,q+26,y-n-20+j,edge)
   line(q,y-n-9+j,q+26,y-n-19+j,stone)
   box(q+rnd(15),y-n-9+j-4,2,2,deep)
  end
  beam(b,y+7,u,y-n-13,7,beamc,edge)
  beam(a,y,a,y+h,7,beamc,edge)
  beam(a,y+31,x+r,y+2,4,beamc,edge)
  beam(a,y,x+r,y-(w//3),4,beamc,edge)
 end
 beam(u,y-n-16,x+r,y,5,beamc,edge)
 for i=0,3 do
  local v=y+56*i
  beam(x-3,v,x+w+4,v,6,beamc,timber)
  beam(x+r,v,x+r,v+55,4,beamc,edge)
  for k=1,2 do
   window(x+round(w*(k==1 and .24 or .74)),v+9,8,30,rnd(5)>1 and "271e31" or "c06835")
  end
 end
 window(x+r,y-42,8,32,rnd(2)==0 and "b36c47" or shade)
 for j=1,4 do beam(x+r,y-n-2*j,x+r,y-n-10-j*2,3,beamc,stone) end
 ledge(x-9,y+46,w+18,stone)
 for j=x-7,x+w+7,6 do box(j,y+37,2,9,dark) p(j,y+37,edge) end
 beam(x-8,y+36,x+w+8,y+36,3,timber,br)
 if rnd(3)==1 then vine(x+r+6,y+42,48,shade) end
end
local function street()
 start(1280,H)
 layer("Steeples")
 for i=1,32 do
  local x=rnd(1280) local y=G-170+rnd(98)
  palace(x,y,12+rnd(28),300,shade,stone,edge,true,25+rnd(113))
 end
 layer("Guild houses")
 for _,x in ipairs({-56,3,98,181,270,446,518,632,700,801,990,1081,1165,1253}) do
  local y=G-122-rnd(90)
  house(x,y,rnd(32)+71,H-y,rnd(26)-12)
 end
 layer("Laundry and haze")
 for x=31,1211,135 do
  cable(x,G-199,x+193,G-169,54,deep)
  for i=1,13 do
   local a=i/14 local b=G-199+30*a+216*a*(1-a)
   local k=choose({"773838","4d3945","61504d"})
   poly({x+193*a,b,x+193*a+10,b+3,x+193*a+5,b+15+rnd(8)},k)
  end
 end
 for j=G-310,H do box(0,j,1280,1,rgb(28,31,50,min(174,30+round((j-G+310)*.48)))) end
 save("architecture/market_row")
end
local function barrel(x,y)
 for j=0,26 do
  local r=10-round((j-13)^2/69)
  line(x-r,y-j,x+r,y-j,dark)
  for i=-r+1,r-1 do
   local col=tint("39212a","9d663f",max(.04,.92-abs(i+3)*.09))
   p(x+i,y-j,i%4==0 and "301d26" or noise(col,17))
   if j==4 or j==21 then p(x+i,y-j,i%6==0 and au or edge) end
   if j==3 or j==20 then p(x+i,y-j,shade) end
  end
 end
 box(x-8,y-26,16,1,br)
end
local function crate(x,y,w,h)
 bricks(x,y-h,w,h,"59372d",5)
 for k=0,1 do
  beam(x+k*w,y-h,x+k*w,y,3,timber,br)
  beam(x,y-k*h,x+w,y-k*h,3,timber,br)
 end
 beam(x+2,y-2,x+w-2,y-h+2,3,timber,br)
end
local function wagon(x,y)
 for j=0,4 do beam(x+j*2,y-32+j*5,x+54-j,y-32+j*5,5,timber,br) end
 beam(x+50,y-12,x+90,y-6,4,timber,br)
 for k=0,11 do
  local t=k*pi/6
  line(x+21,y-14,x+21+cos(t)*13,y-14+sin(t)*13,br)
 end
 for i=12,15 do arc(x+21,y-14,i,i==13 and br or deep) end
 disc(x+21,y-14,4,deep) disc(x+21,y-14,2,br)
end
local function candles(x,y,n)
 for i=1,n do
  local a=x+rnd(29)-14 local h=rnd(19)+4
  box(a-2,y-h,5,h,deep) box(a-1,y-h,3,h,"b46d3d")
  box(a-1,y-h,1,h,hi) box(a-1,y-h,3,2,iv)
  box(a+2,y-h+1,1,rnd(h)+2,"dc9853")
  loz(a,y-h-3,2,"ff8435") box(a,y-h-6,1,5,iv)
 end
end
local function lantern(x,y)
 for i=16,2,-1 do disc(x,y,i,rgb(255,121,45,9+round(64/i))) end
 box(x-6,y-8,13,17,deep)
 box(x-4,y-6,9,12,"cb5534") box(x-3,y-5,7,10,"ffa74d") box(x-1,y-4,3,7,iv)
 for i=-4,4,4 do box(x+i,y-7,1,15,"6c352c") end
 poly({x-9,y-8,x,y-15,x+9,y-8},deep)
 box(x-7,y-8,15,2,br) box(x-6,y+7,13,2,br) loz(x,y+10,2,au)
end
local function stall(x,y,w,t)
 local post="513036"
 for _,dx in ipairs({7,w-8}) do
  beam(x+dx,y,x+dx,y-118,6,post,br)
  beam(x+dx,y-50,x+w//2,y-101,5,post,br)
  for j=1,4 do box(x+dx-4,y-42+j*2,9,1,"a16c49") end
 end
 local cloth=choose({"8e3641","354958","965038","624052"})
 for i=1,w-1 do
  local u=i/w local a=i%21
  local r=round(sin(pi*u)*8+sin(i*.12)*2)
  local cut=(a==0 and rnd(14) or 0)+rnd(3)
  if t==2 and i>w*.7 then cut=cut+rnd(10)+round((i-w*.7)*.57) end
  local b=tint((i//21)%2==0 and cloth or tint(cloth,br,.39),deep,abs(a-8)*.031)
  local h=round(40+sin(a*pi/21)*7)-cut
  for j=0,h do
   local k=tint(b,shade,j*.011)
   if j<24 then k=tint(b,light,.22-.008*j) end
   if j==27 or j==h-1 then k=tint(br,hi,.28) end
   p(x+i,y-121+r+j,k)
  end
  if rnd(5)==0 then box(x+i,y-121+r+h,1,rnd(7),b) end
 end
 cable(x,y-122,x+w,y-122,9,deep)
 for i=1,w-14,16 do
  if t==1 then candles(x+i+10,y-37,4)
  elseif t==2 then
   local h=rnd(15)+7
   box(x+i+11,y-h-36,4,h,"9c6b43") box(x+i+12,y-h-41,2,6,br)
   box(x+i+7,y-h-33,9,h-3,"445159") box(x+i+8,y-h-31,1,4,pale)
  else
   for j=1,25 do disc(x+i+rnd(14),y-38-rnd(8),2,choose({"703333","b6623d","835138","774239"})) end
  end
 end
 bricks(x+2,y-32,w-3,32,"482a30",6)
 for i=7,w-8,23 do beam(x+i,y,x+i,y-31,4,post,br) end
 beam(x-1,y-34,x+w+2,y-34,6,timber,br)
 for i=3,7 do line(x+w-22,y-82,x+w-22,y-49,dark) end
 lantern(x+w-22,y-55)
end
local function market()
 start(W,H)
 layer("Apothecary and timber frames")
 for _,x in ipairs({-36,99,838,990,1331,1751}) do
  local y=G-217+rnd(47)
  house(x,y,110+rnd(37),H-y,rnd(18)-9)
  for i=1,14 do vine(x+rnd(115),y+46,9+rnd(70),shade) end
 end
 layer("Canopies")
 for _,b in ipairs({{36,171,3},{407,141,2},{573,158,1},{892,137,1},{1138,170,3},{1499,184,2}}) do
  stall(b[1],G,b[2],b[3])
 end
 layer("Bridges and ropes")
 for _,a in ipairs({{144,459,234},{345,873,225},{900,1390,258},{1290,1782,236}}) do
  cable(a[1],G-a[3],a[2],G-152,64,deep)
  cable(a[1],G-a[3]+10,a[2],G-186,50,shade)
  local x=(a[1]+a[2])//2 local y=G-(a[3]+152)//2+64
  chain(x,y,20) lantern(x,y+33)
 end
 layer("Last wares")
 for _,x in ipairs({215,625,1362}) do wagon(x,G-1) end
 for _,x in ipairs({31,175,403,554,706,851,1116,1327,1522,1684}) do
  barrel(x,G-1) crate(x+13,G-1,22+rnd(11),14+rnd(10))
  if rnd(2)==1 then crate(x+14,G-23,19,14) end
 end
 for i=1,85 do
  local x=rnd(W)
  if x<772 or x>850 then brush(x,G,3+rnd(10),"374d3b") end
 end
 save("architecture/market")
end

local function common()
 start(384,384)
 for j,k in ipairs({"405065","554047","334052","3c4944","603434","21273b"}) do
  layer("Stone variant "..j)
  local v=(j-1)*64
  bricks(0,v+2,384,62,tint(k,deep,.52),10)
  bricks(0,v+1,384,10,k,10)
  for i=0,383 do
   p(i,v,noise(tint(k,pale,.61),19))
   p(i,v+2,noise(tint(k,pale,.18),24))
   if rnd(3)==1 then p(i,v+11,br) end
   if rnd(9)==0 then box(i,v+14,1,8+rnd(24),tint(k,deep,.65)) end
  end
  for i=0,365,24 do
   poly({i,v+13,i+9,v+19,i+17,v+14,i+11,v+36,i+6,v+36},deep)
   box(i+5,v+18,7,38,tint(k,deep,.62))
   loz(i+8,v+21,4,deep) loz(i+8,v+21,2,tint(k,pale,.35))
   box(i+6,v+28,1,18,k) box(i+9,v+27,1,23,deep)
  end
 end
 save("masonry/abutments")
 start(384,128)
 layer("Walkways")
 for i=0,383,24 do
  beam(i,1,i+19,9,4,timber,br)
  beam(i+19,9,i+24,1,3,timber,br)
  box(i,1,22,4,noise("805039",25)) box(i,0,23,1,"ca9963")
  box(i,8,25,3,"271723") box(i,8,25,1,"88513d")
  box(i,17,22,10,"41394a") box(i,16,24,1,"ac8c65")
  for j=i,i+22,6 do box(j,19,3,5,deep) p(j,18,au) end
  for j=0,5 do beam(i+1,34+j*13,i+21,34+j*13,4,timber,br) end
  for _,a in ipairs({i+1,i+21}) do beam(a,29,a,126,4,timber,au) end
 end
 save("architecture/scaffold")
 start(512,256)
 layer("Trade")
 for i=0,7 do
  local x=32+i*64
  if i==0 then barrel(x,62)
  elseif i==1 then crate(x-17,62,34,27)
  elseif i==2 then candles(x,62,9)
  elseif i==3 then lantern(x,32)
  elseif i==4 then
   for j=0,6 do
    box(x-14+rnd(6),57-j*6,23+rnd(7),5,noise("752f38",15))
    box(x-10+rnd(4),58-j*6,17,3,"b49771")
   end
  elseif i==5 then
   for j=-1,1 do
    box(x+j*10-5,32,10,29,br) box(x+j*10-4,33,7,26,"b1895a")
    box(x+j*10-5,45,10,4,wine) arc(x+j*10,32,4,deep,0,2*pi,2)
   end
  elseif i==6 then
   bricks(x-19,41,38,20,"723832",6) arc(x,42,18,au,pi,2*pi,9)
   box(x-20,43,40,3,au) box(x-4,42,9,9,br) loz(x,46,2,iv)
  else
   chain(x-15,2,19) chain(x+15,2,19) box(x-23,21,46,24,deep)
   box(x-21,23,42,20,timber) box(x-20,24,40,1,br)
   for j=-1,1 do box(x+j*8-1,33-abs(j),3,7,au) loz(x+j*8,30-abs(j),2,hi) end
  end
 end
 layer("Relics")
 for i=0,7 do
  local x=32+i*64
  if i<2 then
   loz(x,90,9,edge) box(x-5,92,11,35,stone) box(x-14,96,30,7,stone)
   box(x-13,96,26,1,edge) vine(x+10,97,20,shade)
  elseif i==2 then
   disc(x,117,9,"907668") box(x-6,117,4,4,deep) box(x+2,117,4,4,deep)
   for j=1,5 do line(x-11+rnd(30),125,x-23+rnd(43),116,br) end
  elseif i==3 then
   beam(x-5,124,x+18,80,4,stone,pale) beam(x-14,103,x+12,116,4,br,hi)
  elseif i==4 then
   disc(x,111,13,stone) arc(x,111,13,edge) box(x-12,111,23,6,deep) box(x,100,2,24,br)
  elseif i==5 then
   for j=-2,2 do chain(x+j*7,65,25-abs(j*6)) end
   cable(x-30,80,x+30,80,20,au) candles(x,104,12)
   beam(x-23,104,x+23,104,4,timber,br)
  else
   for _,j in ipairs({-1,1}) do
    beam(x+j*8,100,x-j*10,125,3,stone,br)
   end
   disc(x,98,13,shade) box(x-16,91,33,4,br)
   for j=-9,9,3 do poly({x+j-2,93,x+j+2,93,x+j+rnd(5),73+rnd(13)},choose({au,hi,"f7702b"})) end
  end
 end
 layer("Obstacles")
 for i=0,7 do
  local x=32+i*64
  for j=1,18 do
   local a=x+rnd(48)-24
   loz(a,185-rnd(4),2+rnd(5),noise(stone,26)) box(a-1,182-rnd(5),3,1,edge)
  end
  brush(x,191,7+rnd(11),"41543a")
  for j=-22,22,8 do
   box(x+j,214,2,42,deep) loz(x+j,216,3,br) box(x+j,219,1,32,stone)
  end
  for _,v in ipairs({222,228,249}) do beam(x-32,v,x+31,v,2,shade,br) end
 end
 save("props/reliquary")
 start(512,128)
 layer("Herbs and sedges")
 for i=0,7 do
  local x=32+i*64
  brush(x,63,12+rnd(12),"36533a")
  for j=1,8 do
   local a=x+rnd(44)-22 local y=53-rnd(23)
   line(x,62,a,y,"54724c") loz(a,y,1+rnd(2),choose({"8c5060","b58a4b","776498"})) p(a,y,hi)
   if i%2==0 then arc(a,59,4,"bf7757",pi,2*pi,3) end
  end
  vine(x,65,32+rnd(26),"344332")
  if i>2 then vine(x+6,65,24+rnd(23),"224734") end
 end
 save("vegetation/herbarium")
 start(512,192)
 layer("Blackthorn")
 for i=0,1 do branch(120+256*i,0,60,1.8,9,4,i==0) end
 for i=1,33 do vine(rnd(512),0,30+rnd(110),deep) end
 save("foregrounds/thorns")
 start(128,128)
 layer("Radial lamp")
 for y=0,127 do for x=0,127 do
  local d=math.sqrt((x-64)^2+(y-64)^2)/64
  if d<1 then p(x,y,rgb(255,248,228,round((1-d)^2*252))) end
 end end
 save("lighting/halo")
 start(256,32)
 layer("Splash sequence")
 for i=0,7 do
  for j=1,6 do
   local a=16+i*32+rnd(4)-2 local b=27
   arc(a,b,2+i*2,rgb(160,206,226,154-i*17),0,2*pi,1+i*.35)
   if i<6 then p(a+(rnd(2)*2-1)*i,b-i*(6-i)-rnd(6),pale) end
  end
 end
 save("water/crowns")
 start(192,96)
 layer("Wind vane")
 for i=0,3 do
  for j=1,40 do
   local x=i*48+j local d=round(sin(i*pi/2+j*.16)*2)
   box(x,2+d,1,31-rnd(9),noise("8b3740",22)) box(x,21+d,1,1,br)
  end
  local x=i*48+24
  disc(x,72,18,deep) arc(x,72,17,br) arc(x,72,14,stone)
  for j=1,12 do
   local t=(j+i*.25)*pi/6
   beam(x+cos(t)*13,72+sin(t)*13,x+cos(t)*21,72+sin(t)*21,4,stone,br)
   if j%2==1 then line(x,72,x+cos(t)*14,72+sin(t)*14,br) end
  end
  disc(x,72,5,br) disc(x,72,3,deep)
 end
 save("animated/mill")
 start(192,64)
 layer("Vapour")
 for i=1,160 do
  local x=rnd(192) local a=round(20+sin(x*.11)*7)+rnd(20)
  disc(x,a,2+rnd(11),rgb(177,200,221,9+rnd(14)))
 end
 save("weather/mist")
end

local function pillar(x,y,h,r)
 bricks(x-r,y,2*r,h,shade,13)
 for _,a in ipairs({-r,-r+4,-6,0,8,r-3}) do
  box(x+a,y,5,h,deep)
  box(x+a+1,y,3,h,stone) box(x+a+1,y,1,h,edge)
  for j=y,y+h,19 do p(x+a+1,j,shade) end
 end
 for _,j in ipairs({0,8,h-39,h-32,h-9,h-3}) do ledge(x-r-7,y+j,2*r+16,stone) end
 for j=y+16,y+h-43,36 do
  loz(x,j,6,shade) loz(x,j,4,br) loz(x,j,3,deep) loz(x,j,1,edge)
 end
end
local function span(x,y,r)
 for _,side in ipairs({-1,1}) do
  for j=0,r-1 do
   local u=round(r*1.35*(1-(1-j/r)^.62))
   for q=-12,15 do
    local k=stone
    if q%6==0 or q==-11 then k=deep elseif q%6==1 then k=edge elseif q==14 then k=br end
    local z=q+j
    line(x+side*j,y+u+q,x+side*(j+1),y+round(r*1.35*(1-(1-(j+1)/r)^.62))+q,j%16==0 and shade or k)
   end
  end
 end
 loz(x,y,15,deep) loz(x,y,11,edge) loz(x,y,8,shade) loz(x,y,4,br)
end
local function rose(x,y,r)
 local glass={"7ecbe3","416ba8","ae536d","df914d","36a1ad","bb4e54","ffe9a2"}
 disc(x,y,r+10,deep)
 for i=-r,r do
  for j=-r,r do
   local d=math.sqrt(i*i+j*j)
   if d<r then
    local a=math.atan(j,i)*8
    local t=(a%pi)
    local n=floor((d+5*sin(4*a))*.13)
    local b=glass[(n+floor(a/pi)*2)%#glass+1]
    if d>r*.81 then b=glass[(floor(t*2)+floor(a/pi))%#glass+1] end
    local m=(d%9<1.1 or abs(cos(a))<.083 or abs(sin(a*2))<.077)
    local k=m and shade or tint(b,iv,rnd(16)*.01)
    if d>r*.58 and d<r*.81 then k=tint(k,"5ccfff",.27) end
    if i>r*.4 and j<-r*.25 and sin(i*.11)+cos(j*.14)>1.05 then k="1c3046" end
    p(x+i,y+j,k)
   end
  end
 end
 for a=0,15 do
  local t=(a+.5)*pi/8
  local u,v=round(x+cos(t)*r*.66),round(y+sin(t)*r*.66)
  for j=0,1 do arc(u,v,round(r*.13)+j,j==0 and pale or dark) end
  loz(u,v,6,deep) loz(u,v,4,au) loz(u,v,2,iv)
  for j=0,4 do
   local q=pi*2*j/5
   arc(u+cos(q)*7,v+sin(q)*7,3,iv)
  end
  t=a*pi/8
  for j=-1,1 do
   line(x+cos(t)*18+j,y+sin(t)*18,x+cos(t)*r+j,y+sin(t)*r,j==0 and br or deep)
  end
  local b=round(x+cos(t)*(r+6)) local c1=round(y+sin(t)*(r+6))
  loz(b,c1,6,deep) loz(b,c1,4,edge) loz(b,c1,2,au)
 end
 for _,d in ipairs({16,21,round(r*.49),round(r*.83),r-4,r,r+5,r+10}) do
  arc(x,y,d,deep) arc(x,y,d+1,d%2==0 and au or edge) arc(x,y,d+2,deep)
 end
 disc(x,y,14,shade)
 for j=0,7 do local a=pi*j/4 loz(x+cos(a)*9,y+sin(a)*9,4,j%2==1 and au or pale) end
 star(x,y,9,iv)
 for i=0,360 do
  local a=i*pi/180
  p(x+cos(a)*(r-2),y+sin(a)*(r-2),i%4==0 and hi or edge)
 end
end
local function saint(x,y,ruin)
 local face=tint(edge,pale,.26)
 ledge(x-29,y-8,60,stone) bricks(x-21,y-29,43,21,stone,9)
 ledge(x-25,y-33,50,edge)
 arc(x,y-120,24,br) arc(x,y-120,21,edge)
 for _,side in ipairs({1,-1}) do
  for j=1,9 do
   local a=x+side*(j*2+14)
   poly({x,y-87,a+side*15,y-142+j*8,a,y-62+j*3},noise(stone,18))
   line(a+side*15,y-142+j*8,a,y-66+j*3,edge)
  end
 end
 poly({x-25,y-33,x-11,y-91,x-22,y-105,x,y-118,x+22,y-102,x+13,y-76,x+26,y-33},shade)
 for j=-4,4 do
  local a=x+j*5
  poly({a,y-33,x+j*2,y-95,a+4,y-36},j%2==0 and edge or stone)
  line(a,y-33,x+j*2,y-84,shade)
 end
 poly({x-15,y-105,x-14,y-127,x-4,y-139,x+8,y-134,x+18,y-102},stone)
 poly({x-10,y-116,x-4,y-130,x+7,y-124,x+11,y-108,x,y-102},shade)
 if not ruin then
  poly({x-7,y-119,x+5,y-124,x+8,y-114,x+2,y-108,x-4,y-110},edge)
  line(x-6,y-118,x+5,y-118,shade) line(x,y-119,x-2,y-114,face) p(x+1,y-112,shade)
 else line(x+9,y-133,x-8,y-100,deep) end
 for j=0,5 do
  local k=j==0 and face or j%2==0 and stone or edge
  line(x-18,y-99+j,x+7,y-80+j,k) line(x+17,y-95+j,x-4,y-81+j,k)
 end
 beam(x+16,y-119,x+12,y-45,3,edge,face)
 loz(x+16,y-119,5,br) loz(x+16,y-119,2,pale)
 if ruin then vine(x-16,y-92,45,shade) end
end
local function flag(x,y,h)
 for j=-19,19 do
  local l=h-abs(j)+rnd(7)
  box(x+j,y,1,l,tint("842b39",shade,.25+.23*cos(j*.43)))
  if abs(j)>16 then box(x+j,y,1,l,abs(j)==17 and br or deep) end
  box(x+j,y+l-5,1,1,au)
 end
 arc(x,y+56,13,br) arc(x,y+56,11,au)
 line(x,y+34,x,y+h-32,au) loz(x,y+56,5,au) loz(x,y+56,3,sh)
 beam(x-23,y-2,x+23,y-2,4,br,au)
end
local function nave()
 layer("Deep aisle")
 for _,x in ipairs({104,329,995,1191}) do
  pillar(x-86,0,G,13)
  window(x,G-257,47,192,"384c70")
  span(x,G-277,84)
 end
 layer("Apse")
 for _,x in ipairs({40,408,508,799,916,1280}) do pillar(x,-30,G+30,20) end
 for i=0,3 do span(652,G-300-i*17,137+i*4) end
 rose(652,G-174,93)
 layer("Remembrance")
 for i,x in ipairs({179,390,494,813,1092,1215}) do
  saint(x,G,i==2 or i==6)
  if i%2==0 then chain(x+33,0,G-170) end
 end
 for _,x in ipairs({188,478,841,1143}) do flag(x,G-315,157+rnd(49)) end
 for _,x in ipairs({52,224,322,938,1017,1173}) do
  for _,i in ipairs({3,49}) do beam(x+i,G-20,x+i,G,4,timber,br) end
  beam(x,G-21,x+55,G-21,6,timber,br) beam(x,G-42,x+48,G-37+rnd(8),6,timber,br)
 end
 for _,x in ipairs({98,265,572,603,696,732,937,1187}) do candles(x,G-1,14) end
 for i=1,100 do local x=rnd(W) if abs(x-650)>73 then brush(x,G,3+rnd(9),"34443c") end end
end
local function bell(x,y,r)
 local h=round(r*1.53)
 chain(x,y-160,182)
 disc(x,y+h,round(r*.2),br)
 for i=0,h do
  local a=i/h local b=round(r*(.53+.45*a^5-.27*(1-a)^9))
  for j=-b,b do
   local z=j/b
   local k=tint("2e2128","b48646",max(.03,.73-abs(z+.41)*.78+.08*cos(z*19)))
   if i==h-9 or i==h-5 or i==18 or i==24 then k=tint(k,au,.71) end
   if i==19 or i==h-4 or i==12 or i==h-11 or j==-b then k=deep end
   p(x+j,y+i,noise(k,10))
  end
 end
 arc(x,y+h,r,deep,0,pi*2,5)
 arc(x,y+h-2,r,au,0,pi,4)
 for i=-2,2 do loz(x+i*9,y+round(h*.56),4,br) loz(x+i*9,y+round(h*.56),2,deep) end
end
local function loft()
 layer("Outlying belfries")
 for _,x in ipairs({118,339,910,1146}) do palace(x,361+rnd(195),85,H,shade,stone,edge,true,195) end
 for i=0,6 do
  local x=36+i*198
  beam(x,-10,x,H,16,timber,br)
  for j=0,H,207 do
   beam(x,j,x+199,j+207,10,shade,timber) beam(x,j,x+199,j,11,timber,br)
   if rnd(2)==0 then chain(x+23,j,rnd(182)+44) end
  end
 end
 layer("The broken octave")
 for _,b in ipairs({{180,114,67},{499,257,62},{876,139,101},{1107,277,44},{574,482,86},{1033,528,58}}) do
  bell(b[1],b[2],b[3])
  for j=-1,1,2 do cable(b[1]+j*21,b[2],b[1]+j*108,b[2]-140,39,br) end
 end
 for i=1,58 do
  local x=rnd(W) local y=rnd(H)
  beam(x,y,x+rnd(11)-5,y+72+rnd(186),2,timber,br)
  if rnd(4)==0 then arc(x,y,12,br) arc(x,y,9,deep) end
 end
end
local function cell()
 layer("Black mortar")
 bricks(0,0,W,H,stone,13)
 for j=1,21 do
  local x=rnd(W)
  box(x,0,5+rnd(9),G,tint(shade,stone,.45))
 end
 for x=0,W,145 do
  pillar(x,G-265,265,13)
  span(x+72,G-261,72)
  arch(x+72,G-242,53,241,shade)
  if x~=290 then saint(x+72,G,true) end
 end
 layer("Names erased")
 for i=1,18 do
  local x=323+rnd(74) local y=G-150+rnd(81)
  line(x,y,x+rnd(9)-4,y+7,edge) line(x-2,y+3,x+2,y+3,br)
 end
 for _,x in ipairs({86,210,422,527,659}) do
  chain(x,0,G-54) arc(x,G-50,6,br)
  candles(x+6,G,7)
  for j=1,9 do line(x+rnd(31),G-rnd(8),x+rnd(45),G-rnd(12),"95796e") end
 end
 for j=1,9 do branch(rnd(W),-3,75,1.42,11,3,false) end
 for i=1,80 do vine(rnd(W),0,35+rnd(136),shade) end
end
local function drain()
 layer("The cistern")
 bricks(0,0,W,H,tint(stone,shade,.51),15)
 for x=0,W,182 do
  pillar(x,0,G,19)
  for _,y in ipairs({G-528,G-198}) do
   arch(x+91,y,69,216,deep)
   span(x+91,y-15,68)
   for k=1,10 do beam(x+33+k*11,y+65,x+33+k*11,y+204,4,"153134",edge) end
   for j=1,8 do vine(x+25+rnd(145),y-3,27+rnd(101),"182c2d") end
   for j=1,16 do p(x+43+rnd(95),y+71+rnd(121),"5dc9bd") end
  end
 end
 layer("The drowned descent")
 for i=0,16 do
  for _,side in ipairs({-1,1}) do
   local x=798+side*i*31
   bricks(x,G-416+i*26,53,32,stone,10)
   ledge(x-1,G-416+i*26,58,edge)
  end
 end
 for _,x in ipairs({472,1202,1537}) do
  beam(x,-5,x,G-189,32,"32323b","7d543f")
  for j=48,G-192,88 do ledge(x-20,j,41,"804a38") end
  arc(x+9,G-182,22,br,pi,2*pi,21)
  disc(x+9,G-182,19,deep)
  for j=1,28 do box(x-8+rnd(35),G-180,1,182,noise("305061",20)) end
 end
 branch(1220,0,92,1.46,22,4,false)
 for i=1,86 do brush(rnd(W),G,5+rnd(22),"205142") end
end

local function court()
 layer("The old hospice")
 for x=0,W,99 do
  if x<480 or x>962 then
   local y=G-133-rnd(68)
   pillar(x,y,G-y,18)
   window(x+48,G-131,19,98,"674438")
   span(x+48,G-169,45)
   for i=1,9 do vine(x+rnd(38)-18,y,15+rnd(110),"314436") end
  end
 end
 layer("The summer fountain")
 for _,x in ipairs({441,840,1281}) do saint(x,G,true) end
 for _,x in ipairs({705,1145}) do
  pillar(x,G-108,108,10)
  for j=1,3 do
   local y=G-j*27 local w=74-j*14
   ledge(x-w,y,2*w,edge)
   arc(x,y,w,stone,0,pi,14)
   for k=1,8 do box(x+rnd(w*2)-w,y+2,1,29,noise("528284",34)) end
  end
 end
 layer("The orchard returned")
 for i,x in ipairs({53,281,532,923,1101,1485,1633}) do
  branch(x,G-5,121+rnd(34),-1.54+rnd(8)*.05-.2,34,5,true)
  for j=1,15 do branch(x,G-48,36+rnd(22),.5+rnd(21)*.1,12,2,false) end
 end
 for i=1,525 do brush(rnd(W),G,3+rnd(21),"40573a") end
end
local function kiln()
 layer("Fireboxes")
 bricks(0,0,W,H,shade,13)
 for x=0,W,166 do
  pillar(x,0,G,18)
  arch(x+80,G-243,55,213,"5b2131")
  for i=1,60 do
   local a=x+31+rnd(97) local b=G-rnd(116)-48
   poly({a-10,G-35,a,b,a+10,G-36},choose({"ffad41","9f3233","ff6b23","cf4530"}))
   box(a,b-22,1,4,hi)
  end
  span(x+82,G-254,57)
  for j=1,8 do beam(x+25+j*13,G-184,x+25+j*13,G-25,6,deep,"b5472b") end
  ledge(x+21,G-37,122,stone)
 end
 layer("Votive crucibles")
 for _,x in ipairs({93,229,510,734,922}) do
  saint(x,G,true)
  for i=1,9 do
   local a=x-36+rnd(72) local h=13+rnd(85)
   box(a-5,G-h,12,h,deep) box(a-4,G-h,10,h,"aa6243")
   box(a-3,G-h,6,h,"e39a5e") box(a-3,G-h,9,3,iv)
   for j=1,3 do box(a-4+rnd(10),G-h,2,rnd(h),hi) end
   poly({a-5,G-h-2,a+1,G-h-rnd(18)-8,a+5,G-h-2},au) loz(a,G-h-5,3,iv)
  end
 end
 for _,x in ipairs({153,368,607,875}) do
  chain(x,-5,111)
  poly({x-30,111,x+30,111,x+27,150,x-29,171},deep)
  beam(x-29,171,x+27,150,5,stone,"db7d49")
  arc(x,109,11,br)
 end
end
local function weir()
 layer("Sunken crossing")
 for _,x in ipairs({83,309,751,964}) do
  pillar(x,G-183,198,13)
  span(x+65,G-192,69)
  for j=1,7 do vine(x-20+rnd(67),G-184,rnd(95)+18,"183439") end
 end
 for j=1,9 do
  local x=115*j
  bricks(x,G-38,rnd(52)+35,61,stone,13)
  for i=1,12 do box(x+rnd(75),G-14,4,2,edge) end
 end
 layer("The antler trees")
 for _,x in ipairs({65,227,844,1019}) do
  branch(x,G,112,-1.5,24,5,false)
  for j=1,6 do vine(x+rnd(70)-35,G-162,rnd(77)+34,"20404a") end
 end
 for _,side in ipairs({-1,1}) do
  for j=0,5 do
   local x=515+side*(98+j*25)
   branch(x,G-13,62+j*6,-pi/2-side*.52,14,3,false)
  end
 end
 for j=1,90 do brush(rnd(W),G,7+rnd(17),"2c5354") end
end
if id=="common" then common() return end
assert(rooms[id])
if id~="market" then seed=W*17+H end
skyplate()
if id=="market" then street() market() return end
start(W,H)
local paint={nave=nave,loft=loft,cell=cell,sump=drain,court=court,kiln=kiln,weir=weir}
paint[id]()
save("architecture/"..id)
