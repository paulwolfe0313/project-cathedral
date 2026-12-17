-- One-time illuminator. Author at 1:1. The export tool never calls this script.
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
 S:newTag(1,1).name=name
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
local function front()
 start(640,360)
 layer("Firmament")
 grad(640,260,"080e20","698893")
 for j=0,248 do for i=0,639 do
  local d=math.sqrt((i-467)^2+(j-98)^2)
  local f=max(0,1-d/204)^2
  local t=tint("090e1e","63808a",(j+rnd(7))/293)
  if d<48 then t=tint("ffedbc","ce9d74",j/225+(rnd(5)+sin(i*.3+j)*3)*.02)
  else t=tint(t,"f4ce90",f*.72) end
  p(i,j,t)
 end end
 for i=1,390 do
  local x,y=rnd(640),rnd(155)
  if i%47==0 then star(x,y,1,"abd4ce") else p(x,y,"7f9da5") end
 end
 layer("Cold mist")
 for n=1,105 do
  local x,y=rnd(640),30+rnd(211)
  local radius=16+rnd(120)
  for u=-radius,radius do
   local thick=(1-abs(u)/radius)*(4+sin(u/7)*1.7+sin(u/17)*4)+rnd(3)
   local v=y+2*sin(u/36)+u*.04
   box(x+u,v-thick,1,thick,rgb(18,34,54,42+rnd(9)))
   if n%3==0 then p(x+u,v,rgb(255,224,170,23)) end
  end
 end
 layer("Pilgrim roofs")
 for l=1,3 do
  local ink=({"3a5362","26384b","151f34"})[l]
  for i=1,91 do
   local x=rnd(640)
   local y=141+l*26+rnd(35)-floor((abs(x-437)/180)^1.6*36)
   palace(x,y,3+rnd(8),max(20,260-y),ink,ink,ink,false,rnd(38))
  end
 end
 for x=277,600,32 do
  arc(x,246,16,"18273a",pi,pi*2,36)
  box(x-16,232,3,26,"18273a") box(x-18,207,5,27,"18273a")
  line(x-16,207,x+16,207,"1a2736")
 end
 layer("Flying buttresses")
 for x=278,568,29 do
  for j=0,8 do arc(x,238,15,"101729",pi,pi*2,38+j) end
  box(x-17,183,6,70,"101729") box(x-19,190,10,4,"101729")
  line(x-17,184,x-17,254,"476072")
 end
 box(277,184,293,10,"101729")
 for i=1,24 do
  local x=319+rnd(221)
  local y=190-rnd(39)-max(0,54-abs(x-435)*.59)
  palace(x,y,5+rnd(9),248-y,"172237","24334a","46556a",true,16+rnd(35))
 end
 layer("Crown of the drowned city")
 for _,q in ipairs{{452,83,23,67},{393,110,17,55},{490,116,15,50},{365,154,15,40},{511,163,17,35},{344,177,11,37},{535,189,9,23},{413,122,15,51},{468,131,19,61},{439,138,25,49},{382,163,19,33},{486,164,17,40},{405,151,19,41}} do
  palace(q[1],q[2],q[3],250-q[2],"0b1120","192438","4d5968",true,q[4])
 end
 for _,sg in ipairs{-1,1} do
  for j=0,4 do for i=0,85 do
   p(438+sg*i,138+floor(i*.9-i^2/256)+j,j==0 and "746d66" or "101325")
   if i%16==0 then box(438+sg*i,138+floor(i*.9-i^2/256),2,94,"101325") end
  end end
 end
 arch(438,129,24,122,"0b1020")
 arch(438,135,21,115,"1a2538")
 arch(438,141,18,107,"080e1c")
 for i=0,3 do arc(438,171,13+i,i==1 and br or "344155") end
 for i=0,11 do
  local a=i*pi/6
  disc(438+9*cos(a),171+9*sin(a),2,i%2==0 and "ec8939" or "8c3a29")
  line(438,171,438+5*cos(a),171+5*sin(a),au)
 end
 disc(438,171,3,hi)
 for i=0,4 do
  arch(438,193+i*2,17-i*2,56-i*2,i%2==0 and "273447" or dark)
 end
 arch(438,207,5,42,"a94426") arch(438,212,3,37,"ef8f39")
 for i=1,36 do
  local x=305+rnd(254) local y=210+rnd(33)
  if abs(x-438)>15 then palace(x,y,5+rnd(9),252-y,"090d19","131a2c","2e3746",true,6+rnd(15)) end
 end
 for i=1,25 do
  local x=306+rnd(275) local y=27+rnd(116)
  line(x-3,y-1,x,y+1,"1a2435") line(x,y+1,x+2,y-1,"1a2435")
 end
 layer("Broken reflections")
 for j=250,359 do
  for i=0,639 do
   local d=abs(i-438)
   local t=tint("294256","060916",(j-251)/81)
   if d<110+sin(j*3)*10 then t=tint(t,dark,.57) end
   if rnd(24)==1 then t=tint(t,"6a7983",.18) end
   p(i,j,t)
  end
 end
 for i=1,1940 do
  local y=249+rnd(111) local x=rnd(640)
  local d=abs(x-438)
  local k=d<7+(y-249)*.23 and tint(au,sh,rnd(9)/10) or (d<100 and rnd(5)==1 and "89503a" or tint("5a7281","0c1625",rnd(10)/9))
  line(x,y,x+1+rnd(7)+rnd(y-247)*.09,y,k)
 end
 layer("Narthex shadow")
 for i=0,354 do
  local alpha=floor(241*min(1,((355-i)/125)^1.5))
  for j=0,359 do p(i,j,rgb(6,8,19,alpha)) end
 end
 for i=1,640 do
  for j=316,359 do p(i,j,rgb(4,6,13,floor((j-316)*5.5))) end
 end
 save("main_menu")
end

local function tracery()
 start(288,288)
 local function polar(r,t) return 144+r*cos(t),144+r*sin(t) end
 local function ray(r,s,t,k)
  local x,y=polar(r,t) local u,v=polar(s,t) line(x,y,u,v,k)
 end
 layer("Leaded glass")
 for y=-141,141 do for x=-141,141 do
  local r=math.sqrt(x*x+y*y)
  if r<141 then
   local a=math.atan(y,x)+pi/2+2*pi
   local idx=floor((a+pi/3)/(pi*2/3))%3+1
   local w=(a+pi/12)%(pi/6)-pi/12
   local q=abs(w)/(pi/12)
   local d=abs((r-81)/53)^1.6+q
   local tile=floor(r/13+q*.87)+floor(q*4)+floor(a*12/pi+.5)
   local tone=({"c44a45","189ca2","4965c8"})[idx]
   if d>1 then tone=({"732e42","246173","3f366c"})[idx] end
   if tile%4==0 then tone=tint(tone,"fac166",.33) end
   if r>119 then tone="4c747d" end
   local light=(.57+.18*cos(q*8+r*.17)+sin(x*.6+y*.3)*.06+rnd(6)*.018)
   if (r+q*10)%13<1 or (w*r)%12<1 then light=.12 end
   p(x+144,y+144,tint("080e21",tone,light))
  end
 end end
 layer("Ogee ribs")
 for n=0,11 do
  local t=pi/6*n
  for i=-2,2 do
   local k=({dark,"483c3c","b18d5e","57423a",dark})[i+3]
   ray(23,121,t+pi/12+i*.013,k)
   for _,sg in ipairs{-1,1} do
    local px,py
    for r=23,122 do
     local a=t+sg*(.222*(1-abs((r-72)/50)^1.62)+i/r)
     local x,y=polar(r,a)
     if px then line(px,py,x,y,k) end
     px,py=x,y
    end
   end
  end
  local x,y=polar(83,t)
  for i=0,7 do
   local a=pi/4*i
   arc(x+cos(a)*8,y+sin(a)*8,5,dark)
   arc(x+cos(a)*8,y+sin(a)*8,4,"ad8961")
  end
  arc(x,y,6,dark) arc(x,y,5,au) loz(x,y,3,hi)
  x,y=polar(109,t+pi/12)
  for i=9,7,-1 do arc(x,y,i,i==8 and br or dark) end
  star(x,y,4,"d5ad72")
 end
 for r=32,110,32 do arc(144,144,r,"261e29") arc(144,144,r+1,"977245") end
 layer("Carved voussoirs")
 for i=119,142 do
  local k=({dark,"765843","b59565","372f36",dark,"615051","39323b","221c2b","171a25","202132","191721","25202a","1e1c25","302832","12101a","997654","443c41","393340","725d4b","b49568","3c3333",dark,dark,"655349"})[i-118]
  arc(144,144,i,k)
 end
 for i=0,95 do
  local a=i*pi/48
  ray(125,134,a,dark)
  if i%2==0 then ray(135,140,a,dark) end
  local x,y=polar(129,a+pi/96)
  loz(x,y,3,"56433a") loz(x,y,2,i%4==0 and au or "927350") p(x,y,iv)
  if i%8==0 then x,y=polar(136,a) loz(x,y,7,dark) loz(x,y,6,br) loz(x,y,5,sh) loz(x,y,3,au) star(x,y,2,iv) end
 end
 layer("Heart of the sea")
 disc(144,144,25,dark)
 for i=0,11 do
  local a=i*pi/6
  local x,y=polar(14,a)
  arc(x,y,9,br) arc(x,y,7,hi)
  loz(x,y,3,i%2==0 and jade or wine)
 end
 for i=1,4 do arc(144,144,26-i,({sh,au,br,dark})[i]) end
 disc(144,144,11,sh) arc(144,144,11,hi) star(144,144,8,au)
 loz(144,144,5,iv) loz(144,144,3,wine)
 save("rose_window")
end
local function furniture()
 start(192,64)
 layer("Velvet and vellum")
 for n=0,2 do
  ox=n*64
  for y=0,63 do for x=0,63 do
   if min(x,63-x)+min(y,63-y)>5 then
    local k=tint(({"090b15","211420","0b1921"})[n+1],({"18202c","51202a","113440"})[n+1],max(0,.7-(abs(x-32)+abs(y-32))/68)+rnd(9)/100)
    p(x,y,k)
   end
  end end
 end
 layer("Brass filigree")
 for n=0,2 do
  ox=n*64
  local function mirror(x,y,k)
   for j=0,3 do p(x,y,k) x,y=63-y,x end
  end
  for i=7,56 do
   mirror(i,0,dark) mirror(i,1,i%4==0 and "664a36" or n==1 and au or "a57c4e")
   mirror(i,2,"352632") mirror(i,5,"473741")
  end
  for j=0,3 do
   for i=0,7 do mirror(i+j,7-i+j,j==1 and au or sh) end
  end
  for i=6,19 do
   mirror(i,3,br) mirror(3,i,br)
   mirror(i,4,i%3==0 and hi or sh) mirror(4,i,i%3==0 and hi or sh)
  end
  for x=4,10 do for y=4,10 do
   local d=abs(x-7)+abs(y-7)
   if d<=3 then mirror(x,y,({hi,wine,sh,au})[d+1]) end
  end end
  for j=0,4 do mirror(13-j,j+5,au) mirror(6+j,12-j,br) end
 end
 save("panels")
 start(160,32)
 layer("Gilded sockets")
 for n=0,4 do
  ox=n*32
  for y=0,31 do for x=0,31 do
   local d=min(x,31-x)+min(y,31-y)
   local f=min(x,y,31-x,31-y,d-2)
   if f>=0 then p(x,y,f==0 and (n==0 and "584443" or au) or f==1 and sh or tint(dark,({"272532","864325","216564","663348","3e458d"})[n+1],y/39)) end
  end end
  if n>0 then for _,x in ipairs{2,29} do for _,y in ipairs{2,29} do loz(x,y,2,br) loz(x,y,1,hi) end end end
 end
 layer("Corner rivets")
 for n=0,4 do ox=32*n
  for i=0,3 do line(6+i,2,2,6+i,i==1 and au or sh) line(25-i,29,29,25-i,i==1 and br or sh) end
 end
 save("equipment_slots")
 start(32*8,32*3)
 layer("Cameos")
 for j=0,2 do for i=0,7 do
  ox,oy=i*32,j*32
  local r=({9,12,14})[j+1]
  local k=({"4f515a",au,"bd422e","4fcabc","5082d0","908061",hi,iv})[i+1]
  if i<6 then
   disc(16,16,r,dark)
   disc(16,16,r-2,tint(dark,k,.34))
   arc(16,16,r-1,i==0 and "55515a" or br)
   arc(16,16,r-1,i==0 and "686676" or hi,pi,1.8*pi)
   if j>0 then arc(16,16,r-3,k) end
   for l=0,3 do
    local a=l*pi/2
    loz(16+(r-1)*cos(a),16+(r-1)*sin(a),j+1,k)
   end
  else
   for l=0,3 do
    local a=l*pi/2
    arc(16,16,r+1,k,a-.43,a+.43)
    star(16+(r+1)*cos(a),16+(r+1)*sin(a),1,iv)
   end
  end
 end end
 layer("Orders and seals")
 for j=0,2 do for i=0,5 do
  ox,oy=16+i*32,16+j*32
  if i==0 then arc(0,-1,3,"85808a",pi,2*pi) box(-3,-1,7,5,"938078") box(0,0,1,3,dark)
  elseif i==1 then loz(0,0,5,au) loz(0,0,4,sh) star(0,0,2,iv)
  elseif i==2 then for y=-4,5 do local d=min(4,5-y) line(-d,y,d,y,au) end box(-1,-4,2,8,wine) line(-4,-2,4,-2,iv)
  elseif i==3 then for y=-4,4,3 do arc(0,y,4,iv,0,pi) end
  elseif i==4 then line(-4,4,4,-4,iv) line(-4,-1,1,4,au) line(-3,4,4,-3,au)
  else loz(0,0,5,au) star(0,0,4,iv) end
 end end
 save("skill_nodes")
 start(192,64)
 layer("Cartouche and braid")
 for i=0,1 do
  oy=i*32
  for j=0,3 do
   box(7+j,6+j,178-j*2,20-j*2,({dark,br,sh,i==0 and "491c26" or "152232"})[j+1])
  end
  for x=9,182 do if x%7==0 then p(x,7,hi) p(x,24,au) end end
 end
 layer("Wax and leaves")
 for j=0,1 do
  oy=j*32
  for _,x in ipairs{9,182} do
   loz(x,16,9,dark) loz(x,16,8,au) loz(x,16,7,sh) loz(x,16,5,j==0 and wine or "35717b")
   star(x,16,3,hi)
   local f=x==9 and 1 or -1
   for i=0,11 do
    p(x+i*f,6-3*sin(i/4),br) p(x+i*f,25+3*sin(i/4),br)
   end
  end
 end
 save("selection")
end

local function relics()
 start(24*7,48)
 layer("Forged silhouettes")
 for i=0,4 do
  ox,oy=i*24,0
  local colors={"8fa5be","cf9359","8b87a1","d1743b","41b7ba"}
  local function steel(a,b,d)
   for t=a,b do
    local r=min(t-a,b-t,d)
    for j=-r,r do
     local k= j==-r and iv or j==r and "3b354b" or j<=0 and colors[i+1] or "635975"
     p(t+j,23-t,k) p(t+j,22-t,k)
    end
   end
  end
  if i==3 then
   line(4,19,21,1,iv) line(5,20,22,2,br)
   for j=2,6 do line(10,14,16+j,1+j,"9f4229") end
   arc(5,14,3,au) arc(10,19,3,hi)
  elseif i==4 then
   steel(6,21,2)
   for j=0,7 do p(7+j,12-j,jade) p(11+j,17-j,"3a919e") end
   line(16,11,22,7,iv) line(10,6,15,1,jade)
  else
   steel(7,i==1 and 16 or 22,({1,2,4})[i+1])
   if i==2 then line(8,12,17,3,au) line(10,15,20,5,br) end
  end
  line(2,21,8,15,br) line(4,21,9,16,sh)
  line(3,12,11,20,br) line(4,12,12,20,au)
  loz(3,20,2,br) p(3,20,hi) loz(8,16,2,au) p(8,16,wine)
 end
 for i=5,6 do
  ox=24*i
  local a=i==5 and "654131" or "435675"
  for y=4,21 do
   local d=5+floor(abs(14-y)*.29)
   line(12-d,y,12+d,y,tint(a,dark,y/30))
   line(12-d,y,9,y,a)
   if y%3==0 or y==14 then line(7,y,17,y,y==15 and br or "726570") end
  end
  arch(12,2,5,6,br) arch(12,2,4,5,dark)
  for _,x in ipairs{5,19} do
   disc(x,7,4,sh) disc(x,7,3,a) arc(x,7,4,au,pi,2*pi) line(x-3,9,x+3,9,br)
  end
  line(6,5,11,18,br) line(17,5,10,17,au)
  box(5,14,15,2,sh) loz(12,15,2,au)
  if i==6 then loz(12,9,4,"9099a3") star(11,8,2,iv) end
 end
 oy=24 ox=0
 line(12,1,7,7,au) line(13,1,17,7,br)
 disc(12,13,9,sh) disc(12,13,8,"234957") arc(12,13,8,au) arc(12,13,6,"578e8f")
 line(7,15,13,9,"a2d4ca") line(9,17,15,11,"356a76") star(9,10,1,iv)
 ox=24
 for i=0,2 do arc(12,13,7+i,({br,hi,"bb794d"})[i+1],0,2*pi,6+i) end
 loz(12,6,5,br) loz(12,6,4,au) loz(12,6,3,"246e68") p(11,5,iv)
 ox=48
 for i=0,2 do line(7+i,15,19+i,3,({hi,au,br})[i+1]) end
 for i=0,2 do line(14+i*2,10-i*2,17+i*2,13-i*2,au) end
 arc(6,17,4,au) arc(6,17,3,br) star(4,14,1,iv)
 for i=3,5 do
  ox=24*i
  local hue=({"e67a26","33bed0","b4242e"})[i-2]
  local r=i==3 and 8 or 7
  disc(12,14,r,"a19989") disc(12,14,r-1,"273343")
  for y=-2,r-2 do local d=floor(math.sqrt((r-1)^2-y^2))
   line(12-d,14+y,12+d,14+y,tint(hue,sh,(y+2)/11))
  end
  box(9,3,7,6,"514044") box(10,4,4,5,hue)
  box(8,2,9,3,br) box(9,2,6,1,hi) box(8,7,9,2,au)
  line(7,12,7,15,iv) p(9,11,hi) p(8,16,au)
  if i==3 then star(13,15,3,hi)
  elseif i==5 then arc(12,14,7,au,0,pi) loz(13,14,3,"772027") star(13,14,1,au) end
 end
 ox=144
 for i=0,2 do disc(8+4*i,16-4*i,6,sh) disc(8+4*i,16-4*i,5,au) arc(8+4*i,16-4*i,4,br) end
 star(16,8,2,iv)
 layer("Glints")
 for i=0,13 do ox,oy=(i%7)*24,floor(i/7)*24 p(5,6,hi) p(19,17,br) end
 save("inventory_icons")
 start(16*16,32)
 layer("Miniatures")
 local function L(x,y,u,v,k) line(x,y,u,v,k or au) end
 local function cell(i) ox=i*16 end
 for y=4,12 do local w=min(6,13-y) line(8-w,y,8+w,y,wine) end
 disc(5,5,3,wine) disc(11,5,3,wine) L(3,5,5,3,hi) L(8,5,8,10,iv)
 cell(1) for i=0,2 do arc(7,6+i*2,5,jade,0,pi) end L(7,1,7,8,hi)
 cell(2) L(2,13,13,2,hi) L(3,14,14,3,"888895") L(2,7,9,14) L(8,5,11,8,iv)
 cell(3) arc(1,14,12,au,-pi/2,0) L(1,2,13,14,br) L(1,14,13,2,iv) L(9,2,13,2) L(13,2,13,6)
 cell(4) loz(8,8,6,"496088") loz(8,8,4,jade) star(8,8,2,iv)
 cell(5) arc(8,7,5,br) star(8,7,6,hi) L(5,14,11,14)
 cell(6) arch(8,1,5,13,br) arch(8,3,4,11,dark) L(8,4,8,13,hi) L(4,7,11,7)
 cell(7) L(2,4,6,12) L(13,4,9,12) L(4,12,10,12,iv) loz(8,5,3,wine)
 cell(8) for i=0,3 do box(2+i%2*6,2+floor(i/2)*6,5,5,br) loz(4+i%2*6,4+floor(i/2)*6,1,hi) end
 cell(9) disc(8,5,4,au) arch(8,8,6,6,br) L(6,6,10,6,dark) L(8,2,8,12,hi)
 cell(10) for a=0,5 do arc(8+cos(a*pi/3)*3,8+sin(a*pi/3)*3,3,au) end disc(8,8,2,wine)
 cell(11) for x=1,11,5 do box(x,3,4,10,br) L(x,3,x,13,hi) end L(3,10,12,6,iv)
 cell(12) box(2,3,12,10,br) box(3,3,10,8,iv) L(8,3,8,11,sh) L(4,5,6,5,br) L(9,6,11,6,br)
 cell(13) arc(8,7,6,br) star(8,7,3,jade)
 cell(14) L(2,7,8,13,hi) L(8,13,14,2,hi) L(8,12,14,1,iv)
 cell(15) for i=0,2 do L(3,4+3*i,13-i*2,4+3*i,hi) end
 oy=16 cell(0)
 for i=6,1,-1 do for j=-i,i do p(8+j,9+i-abs(j)*2,iv) end end
 loz(8,10,3,"39849b")
 cell(1) box(4,11,9,2,br) box(7,8,3,5,hi) arc(8,5,5,au,0,pi) star(8,4,2,jade)
 cell(2) arc(8,6,4,au,pi,2*pi) box(3,6,11,8,wine) box(7,8,2,4,iv)
 cell(3) L(2,13,12,3,hi) arc(4,10,3,au) L(9,6,12,9)
 for i=4,5 do cell(i)
  disc(8,8,5,i==4 and wine or "477675")
  L(2,1,5,6,hi) L(13,1,10,6,hi) box(5,6,2,2,dark) box(9,6,2,2,dark) L(8,10,8,14,iv)
  if i==5 then L(2,14,13,2,iv) end
 end
 cell(6) L(3,12,13,12) L(3,13,13,13,hi) L(8,10,8,2,iv) L(5,5,8,2) L(8,2,11,5)
 cell(7) arc(6,8,4,jade,pi*.25,1.75*pi) arc(10,8,4,hi,-pi*.75,pi*.75)
 cell(8) arch(8,4,4,6,au) box(2,10,13,2,hi) disc(8,13,1,br) L(8,1,8,4)
 cell(9) L(4,2,4,14,iv) box(5,2,8,5,"c64c39") L(5,7,9,7,au)
 cell(10) L(4,2,4,14) L(11,2,11,14) for y=3,13,3 do L(4,y,11,y,iv) end
 cell(11) arch(8,1,6,13,au) arch(8,3,4,11,dark) L(5,12,11,12,iv)
 cell(12) L(4,3,12,3,iv) L(3,6,8,12,hi) L(8,12,13,6,hi)
 cell(13) loz(8,8,6,br) loz(8,8,5,sh) star(8,8,3,hi)
 cell(14) L(4,4,11,11,iv) L(4,11,11,4,iv)
 cell(15) disc(8,8,6,au) disc(8,8,5,sh) star(8,8,3,iv)
 layer("Points of light")
 for x=0,15 do for y=0,1 do p(x*16+3,y*16+3,hi) end end
 save("illuminations")
end

local function vessels()
 start(256,96)
 layer("Votive metal")
 for j=0,2 do
  oy=j*32
  if j==0 then
   disc(19,16,16,dark) disc(19,16,15,br) disc(19,16,14,sh) arc(19,16,13,au)
   for i=0,11 do loz(19+13*cos(i*pi/6),16+13*sin(i*pi/6),1,hi) end
   disc(19,16,11,"431721") arc(19,16,10,wine)
  end
  for i=0,1 do
   local x=j==0 and 35 or 12
   local y=4+i*13
   local w=j==0 and 137-i*20 or 231
   if j==0 or i==0 then
    box(x,y,w,12,dark) box(x,y+1,w,10,br) box(x,y+2,w,8,sh)
    box(x,y+3,w,6,dark)
    for m=x,x+w,5 do p(m,y+1,au) end
    for _,xx in ipairs{x,x+w} do loz(xx,y+5,7,dark) loz(xx,y+5,6,br) loz(xx,y+5,5,sh) loz(xx,y+5,3,i==0 and wine or jade) p(xx-1,y+4,hi) end
   end
  end
 end
 layer("Belfry")
 ox=190
 arch(20,9,9,16,br) arch(21,10,6,14,sh) arch(22,11,4,12,"221524")
 box(7,25,27,3,br) line(6,27,34,27,au) line(12,23,30,23,au)
 disc(20,29,2,br) arc(20,9,4,br) star(17,16,2,hi)
 for y=48,94 do
  local x=16
  if y>59 then box(x-1,y,7,1,y%9==0 and "a97551" or "4e3230") end
 end
 box(14,58,8,35,"aa7552") box(15,58,3,31,"e8bb7a") box(13,59,2,8,hi)
 line(18,56,18,60,sh)
 save("hud")
 start(192,64)
 layer("Keystones")
 for i=0,5 do
  ox=i*32
  for j=0,2 do
   arc(16,16,13-j,({dark,au,br})[j+1])
  end
  disc(16,16,10,({"275641","732530","264773","79552a","152235","261c27"})[i+1])
 end
 layer("Bronze caps")
 for i=0,5 do ox=i*32 oy=32
  box(1,7,30,20,sh) box(2,6,28,19,br) box(3,7,26,17,"18202d")
  line(4,6,27,6,au)
 end
 save("controller_prompts")
 start(432,268)
 layer("Oiled hide")
 for y=0,267 do for x=0,431 do
  local k=rnd(8)*.016+sin(x/36)*.02+sin(y/22)*.03
  p(x,y,tint("100f17","846445",k+.28*min(1,min(x,y,431-x,267-y)/75)))
 end end
 layer("Chart lines")
 for i=0,20 do
  line(21*i,6,21*i,260,"282124") line(7,21*i,425,21*i,"282124")
 end
 for i=0,15 do
  local a=pi*i/8
  line(216,134,216+248*cos(a),134+240*sin(a),"322725")
 end
 for r=38,208,35 do arc(216,134,r,"372c28") end
 layer("Compass")
 for i=0,15 do
  local a=pi*i/8
  local q=i%4==0 and 26 or 14
  line(36,231,36+q*cos(a),231+q*sin(a),br)
 end
 for _,r in ipairs{12,18,21} do arc(36,231,r,br) end
 loz(36,231,4,au)
 save("cartography")
end
local function atlas()
 seed=711
 start(128,56*8)
 layer("Cut stone")
 local function col(x,y)
  box(x,y,5,55-y,"392c2a")
  box(x,y,1,55-y,"8e6740")
  box(x-2,y,9,2,"86603c")
  box(x-1,y+3,7,1,"211c23")
 end
 local function span(x,y,r,h)
  for j=0,5 do arc(x,y,r+j,j==0 and "947752" or j==4 and "8b6546" or "382823",pi,2*pi,h+j) end
 end
 for i=0,7 do
  oy=i*56
  for j=0,55 do line(0,j,127,j,tint("201c21","3e2d2a",j/56)) end
  for x=0,127 do
   local ht=31+rnd(7)+4*sin(x/5)
   box(x,ht,1,56-ht,"211c22")
   if x%13==0 then palace(x,ht-9,5,20,"241d22","382726","6d4e36",true,10) end
  end
  if i==0 then
   for x=4,124,12 do arch(x,3,4,44,"65462c") arch(x,5,3,41,"261c23") end
   for x=0,128,32 do col(x,23) span(x+18,23,13,16) end
  elseif i==1 then
   for y=0,54,16 do box(0,y,128,3,sh) line(0,y,127,y,"785439") end
   for x=8,120,21 do
    local y=16+rnd(12) arc(x,y,8,"916746") arc(x,y,6,"764732")
    line(x-8,y,x-8,0,"9b6435") line(x+8,y,x+8,51,"8d7047") line(x-6,y-5,x+6,y+5,br)
   end
  elseif i==2 then
   for x=0,128,22 do col(x,22) span(x+13,22,8,9) end
   for x=0,130 do box(x,22+abs(x%44-22)*.37,1,12,x%8<4 and "5d2c29" or "94603a") end
  elseif i==3 then
   for x=2,122,40 do col(x,33) span(x+22,33,17,27) end
   for _,r in ipairs{6,11,13,16} do arc(63,23,r,br) end
   for j=0,11 do arc(63+cos(j*pi/6)*7,23+sin(j*pi/6)*7,5,au) end
  elseif i==4 then
   for x=3,120,23 do palace(x,18+rnd(11),11,33,"190f14","56291c","9b5630",true,17) end
  elseif i==5 then
   for x=0,124,30 do col(x,31) span(x+17,31,12,22) end
   for x=7,125,30 do box(x,2,12,28,"752e2a") line(x,2,x,30,au) star(x+6,15,4,au) end
  else
   for x=0,128,26 do col(x,29) span(x+15,29,10,12) end
   for y=35,55 do for x=0,127 do p(x,y,rnd(13)==0 and "77928c" or "162630") end end
   if i==6 then disc(55,16,11,"906f48") arc(55,16,11,au) end
   if i==7 then for j=0,9 do box(j*11,11+j*4,12,3,br) end end
  end
 end
 layer("Copper stipple")
 for i=0,7 do
  oy=i*56
  for j=0,175 do p(rnd(128),rnd(56),rnd(2)==1 and "936c3f" or "100d12") end
  box(0,51,128,5,"1c161e") line(0,51,127,51,"7d5734")
 end
 save("map_vignettes")
end
do
 if app.params.only=="map" then atlas() return end
 front()
 tracery()
 furniture()
 relics()
 vessels()
 atlas()
end
