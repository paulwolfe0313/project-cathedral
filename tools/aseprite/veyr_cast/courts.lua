-- Eight proposal backdrops at the exact 640 x 360 game view. Distant skyline,
-- fixtures, construction and work-table fragments come from the Veyr library.
-- All perspective, light, supports and obstructions are local to this study.
return function(D)
 local dest=app.params.dest
 local path=D.path("courts")
 local s=Sprite(640,360,ColorMode.RGB)
 local labels={"release","market","staging","ascent","parapet","kennel","casting","records"}
 local names={"Within the ring","Distant trades","Kiln air","Masonry","District","Floor","Lamps","Foreground","Pivots"}
 local layers=D.layers(s,names)
 local tags={}
 local bank={}
 for _,src in ipairs({"ring","workcourt","traces","carving"}) do
  bank[src]=assert(Image{fromFile=app.params.root.."/assets/environment/veyr/"..src..".png"})
 end
 local rgba=app.pixelColor.rgba
 local pi=math.pi
 local sin,cos,abs,floor,max,min=math.sin,math.cos,math.abs,math.floor,math.max,math.min
 local function round(v) return math.floor(v+.5) end
 local tints={}
 local function col(k)
  if type(k)=="number" then return k end
  if not tints[k] then tints[k]=rgba(tonumber(k:sub(1,2),16),tonumber(k:sub(3,4),16),tonumber(k:sub(5,6),16),tonumber(k:sub(7,8),16) or 255) end
  return tints[k]
 end
 local function px(x,y,c)
  x=round(x) y=round(y)
  if x>=0 and x<640 and y>=0 and y<360 then D.im:drawPixel(x,y,col(c)) end
 end
 local function r(x,y,w,h,c)
  local x1,y1=max(0,round(x)),max(0,round(y))
  local ww,hh=min(640,round(x+w))-x1,min(360,round(y+h))-y1
  if ww>0 and hh>0 then D.im:clear(Rectangle(x1,y1,ww,hh),col(c)) end
 end
 local function l(x,y,a,b,c)
  local len=max(1,math.ceil(max(abs(x-a),abs(y-b))))
  for i=0,len do px(x+(a-x)*i/len,y+(b-y)*i/len,c) end
 end
 local function image(im,x,y) D.im:drawImage(im,Point(round(x),round(y))) end
 local function tile(name,index,x,y)
  local w=name=="workcourt" and 96 or name=="traces" and 96 or 64
  local h=name=="workcourt" and 80 or 64
  local count=bank[name].width//w
  image(Image(bank[name],Rectangle((index%count)*w,(index//count)*h,w,h)),x,y)
 end
 local function circle(x,y,k,c)
  for i=0,6.29,.56/k do px(x+sin(i)*k,y+cos(i)*k,c) end
 end
 local stone={"0a0b14","111320","191c2c","22293b","31394e","45526a","657083","929098"}
 local wood={"120e18","211823","37202a","462b32","604039","825443","ac754f","e8a661"}
 local dark="080811"
 local function block(x,y,w,h,b,lit)
  r(x,y,w,h,stone[b])
  r(x+1,y+1,w-3,h-3,stone[b+1])
  r(x+1,y,w-3,1,lit or stone[b+2])
  r(x+1,y+1,1,h-4,stone[b+2])
  r(x+w-2,y+2,1,h-4,stone[b])
  local n=(x+y)%7
  r(x+3+n,y+3,2+n,1,stone[b+2])
  r(x+w-8,y+h-4,3,1,stone[b])
  if n<2 then
   l(x+11,y+1,x+7,y+6,stone[b])
   l(x+7,y+6,x+9,y+9,stone[b])
  end
 end
 local function beam(x,y,a,b,w)
  local u=abs(x-a)<abs(y-b) and 1 or 0
  local v=1-u
  for j=-w,w do
   local color=wood[abs(j)==w and 1 or j==-w+1 and 6 or j==w-1 and 2 or j%3==0 and 3 or 4]
   l(x+u*j,y+v*j,a+u*j,b+v*j,color)
  end
  for _,t in ipairs({.04,.09,.76,.91}) do
   local x0=x+(a-x)*t
   local y0=y+(b-y)*t
   l(x0-u*w,y0-v*w,x0+u*w,y0+v*w,stone[1])
   px(x0-1,y0-1,stone[6])
  end
 end
 local function pillar(x,first,last,b)
  local d=x<320 and 1 or -1
  for y=last-15,first-18,-16 do
   block(x-15,y,30,16,b)
   l(x+d*12,y+2,x+d*12,y+13,stone[b+2])
   r(x-7,y+3,2,11,stone[b])
   r(x-5,y+4,2,9,stone[b+2])
  end
  for _,y in ipairs({first,last-13}) do
   for j=0,2 do block(x-19-j,y+j*4,38+j*2,4,b) end
  end
 end
 local function arch(x,y,w,h,b)
  local function offset(i) return y+h*(1-math.sqrt(max(0,1-i*i))) end
  for i=-w,w do
   local base=offset(i/w)
   r(x+i,base-11,1,11,stone[b])
   px(x+i,base-12,stone[b+2])
   px(x+i,base-9,stone[b+1])
   px(x+i,base-1,stone[b+3])
   px(x+i,base+1,stone[b])
  end
  for t=-1,1,.091 do
   local h0=offset(t)
   l(x+w*t,h0,x+(w+3)*t,h0-11,dark)
  end
  for j=0,11 do r(x-10+j//2,y-14+j,20-j,1,stone[j%3==0 and b+1 or b+2]) end
 end
 local function bay(x,y,w,h)
  for j=-w,w do
   local d=abs(j)
   local dy=d*d/w*.72+d*.52
   r(x+j,y+dy,1,h-dy,"0f101d")
   r(x+j,y+dy,1,3,"3b4052")
  end
  for i=-1,1,2 do
   for j=0,3 do
    l(x+i*(w+j),y+w*1.21,x+i*(w+j),y+h,stone[j==0 and 2 or j==3 and 3 or 5])
   end
  end
 end
 local function pennon(x,y,h)
  l(x-23,y-3,x+23,y-3,"b6824a")
  l(x-21,y-2,x+21,y-2,"231728")
  for j=-15,15 do
   local depth=h-abs(j)*1.3-sin(j*6)*4
   r(x+j,y,1,depth,({"542535","67283a","7a3340","67283a","542535","411e31"})[(j//3)%6+1])
   px(x+j,y+depth-6,"ae734d")
  end
  circle(x,y+25,9,"d29a59") circle(x,y+25,7,"935035") circle(x,y+25,4,"f0c174")
  l(x,y+11,x,y+16,"f5d188")
  l(x-11,y+22,x-15,y+19,"e7b879")
  l(x+11,y+22,x+15,y+19,"e7b879")
 end
 local function lamp(x,y,intensity)
  for i=64,2,-1 do
   local color=rgba(245,133,53,floor((64-i)*intensity))
   for j=-i,i do
    local d=math.sqrt(i*i-j*j)
    r(x-d,y+j,d*2+1,1,color)
   end
  end
  local anchor=x<320 and x-34 or x+34
  l(x,y+9,anchor,y+9,"20141a")
  l(x,y+10,anchor,y+10,"725043")
  l(x,y+10,anchor,y+26,"242131")
  r(anchor-2,y+7,5,23,"2e252f")
  px(anchor,y+12,"b68151")
  r(x-5,y+6,11,2,"191728") r(x-5,y+5,11,1,"b08655")
  r(x-2,y+8,4,7,"211b26")
  l(x,y+1,x-3,y-8,"ce5932")
  l(x+1,y+1,x+2,y-11,"c97d43")
  r(x-3,y-3,6,8,"fa9d49")
  r(x-1,y-4,3,8,"fff2a8")
  r(x-4,y+1,9,1,"703725")
  px(x+2,y-9,"ffe5a0")
 end
 local function city(f)
  local indoor=f==2 or f==6 or f==8
  r(0,0,640,360,"111421")
  if not indoor then
   image(bank.ring,f==1 and -38 or f==5 and -105 or f==4 and 5 or -151,f==5 and -7 or -20)
  end
  if f==7 then
   for j=0,79 do r(0,126+j,640,1,rgba(70+j,37+j//2,41,255)) end
  end
 end
 local function distant(f)
  for j=0,7 do
   local x=j*89+(j%3)*5
   local y=70+((j*33+f*15)%50)
   if f~=1 and f~=5 and f~=4 or j<3 or j>5 then
    tile("workcourt",0,x-15,y)
    for i=0,1 do tile("carving",98,x,y+74+i*48) end
   end
  end
  local y=f==5 and 160 or f==4 and 139 or 127
  for j=0,15 do
   local x=j*44
   r(x,y,44,98,"1a1d2d")
   r(x,y-13,24,14,"1a1d2d")
   r(x,y-13,24,2,"474254")
   r(x,y+1,44,1,"424258")
   tile("carving",98,x,y+8)
  end
 end
 local function stillair(f)
  local inside=f==2 or f==6 or f==8
  local c=f==7 and {116,63,56} or f==6 and {49,55,64} or f==2 and {63,48,53} or f==8 and {50,53,65} or {64,57,73}
  for y=0,236 do
   local alpha=inside and min(229,94+y) or min(205,25+max(0,y-82)*2.3)
   r(0,y,640,1,rgba(c[1],c[2],c[3],floor(alpha)))
  end
 end
 local function hall(f)
  for i=0,9 do
   local x=i*66
   for j=0,3 do
    local y=174+j*13
    local mast=x+((j%2)*30)
    r(mast,y,64,1,"24222f33")
    r(mast,y+1,51,1,"b8ab9f0d")
    r(mast,y,1,13,"1b182628")
    r(mast+4,y+4,9+i%4,1,"958c920d")
   end
  end
  r(0,211,640,2,"11111b32")
  r(0,214,640,1,"dad0c414")
  r(0,223,640,6,"100d1e29")
  for j=1,4 do r(0,229+j,640,1,rgba(21,17,27,73+j*26)) end
  for side=0,1 do
   local x=side*538
   for j=0,14 do
    for i=0,2 do block(x-4+i*36-(j%2)*8,j*16,36,16,2) end
   end
   pillar(x+45,-4,231,3)
   bay(x+46,40,18,145)
   tile("carving",23,x+14,107)
   tile("traces",1,x+47,32)
  end
  if f==1 then
   arch(317,8,208,118,2)
   for _,x in ipairs({112,522}) do pillar(x,105,231,3) end
   for _,x in ipairs({121,498}) do pennon(x,68,87) end
   -- Elevated watcher in the threshold study stands on the gallery at y=155.
   for j=0,3 do block(374+j*40,155,40,12,2) end
   for j=0,2 do block(471,167+j*21,47,21,2) end
   beam(385,168,475,224,5)
   r(374,155,156,1,"907966")
   tile("carving",65,488,111)
   circle(495,133,4,"947143") circle(545,133,4,"947143")
  elseif f==4 then
   for i=0,2 do
    arch(165+i*154,3,77,83,2)
    pillar(88+i*154,77,231,2)
   end
   pillar(550,77,231,2)
   for _,x in ipairs({92,235,550}) do pennon(x,51,96) end
   for i=0,8 do
    local x=435+i*14
    local y=228-i*9
    block(x,y,15,14+i*9,3)
    r(x,y,16,2,"a67a53")
    if i%2==1 then l(x+4,y-3,x+4,y-23,stone[5]) end
   end
   for u=0,4 do l(437+28*u,209-18*u,437+28*u,229-18*u,"937251") end
   l(437,209,553,133,"c19058")
  elseif f==5 then
   for i=0,5 do
    for j=0,3 do block(59+i*37,174+j*15,37,15,2) end
   end
   r(36,174,251,2,"89746c")
   pillar(154,56,173,3)
   pillar(287,62,173,3)
   arch(220,23,65,53,2)
   tile("traces",1,122,81)
   beam(95,128,131,174,6)
   beam(80,126,130,126,3)
  else
   for _,x in ipairs({110,507}) do pillar(x,21,231,2) end
   arch(307,15,195,79,2)
  end
 end
 local function district(f)
  if f==1 then
   tile("workcourt",1,12,153)
   tile("workcourt",2,529,152)
   tile("traces",15,70,177)
   tile("traces",12,481,170)
  elseif f==2 then
   -- Slate-roofed tenement over an arch of stalls.
   for i=0,5 do tile("workcourt",0,70+i*82,20+i%2*6) end
   for _,x in ipairs({85,187,424,527}) do
    beam(x,86,x,228,6) beam(x,132,x+45,88,4)
   end
   beam(58,94,576,94,7)
   for j=0,373 do
    local y=104+12*sin(j*pi/185)^2
    r(116+j,102,1,y-82,({"732d38","513340","ab6c4c","9d5c43","6f3441"})[(j//17)%5+1])
    px(116+j,y+16,"d79962")
    r(116+j,y+20,1,2*sin(j*.18)^2,"dda775")
   end
   tile("workcourt",1,51,153)
   tile("traces",3,441,173)
   beam(462,121,462,194,4)
   tile("workcourt",3,506,154)
  elseif f==3 then
   for _,x in ipairs({68,126,452,541}) do
    beam(x,30,x,236,7)
    beam(x,155,x+48,103,5)
    if x==68 or x==452 then beam(x,100,x+52,145,5) end
   end
   for _,x in ipairs({89,198,316,433,544}) do
    tile("workcourt",5,x-38,36)
   end
   beam(30,102,585,102,7)
   beam(389,230,512,106,5)
   for j=1,3 do tile("carving",58,414,28+j*49) end
   tile("workcourt",3,463,154)
   tile("workcourt",18,477,42)
   tile("carving",68,464,95)
   tile("carving",75,531,106)
   tile("carving",66,537,158)
  elseif f==4 then
   beam(472,40,540,40,3)
   tile("workcourt",6,456,15)
   tile("workcourt",7,14,153)
   pennon(395,57,67)
   tile("traces",15,95,174)
  elseif f==5 then
   tile("workcourt",7,481,152)
   tile("workcourt",3,82,155)
   tile("traces",1,470,100)
   pennon(529,41,94)
  elseif f==6 then
   for j=0,3 do
    local x=41+j*140
    bay(x+48,31,44,117)
    for i=-3,3 do
     r(x+47+i*10,84,3,64,"1d2130")
     r(x+47+i*10,84,1,64,"383948")
    end
    tile("workcourt",4,x,91)
    if j==0 or j==3 then
     tile("workcourt",4,x+7,153)
     tile("traces",6,x,103)
     tile("carving",65,x+41,108)
     px(x+42,211,"d4a867") px(x+47,211,"d4a867")
    end
   end
   beam(23,164,602,164,5)
   for _,x in ipairs({157,448}) do beam(x,157,x,232,5) end
   tile("workcourt",2,523,152)
   tile("traces",20,52,161)
  elseif f==7 then
   for j=0,3 do
    local x=j==0 and 69 or j==1 and 471 or j==2 and 532 or 4
    bay(x+31,58,32,160)
    for k=0,2 do tile("carving",88,x,83+k*37) end
    tile("carving",80,x,175)
    tile("carving",81,x-1,127)
    tile("carving",88,x-9,176)
   end
   tile("workcourt",3,46,153)
   beam(21,86,598,86,7)
   tile("carving",68,342,38)
   tile("carving",75,378,80)
   tile("carving",65,336,79)
   tile("carving",86,411,176)
   tile("workcourt",2,473,155)
   for j=1,7 do
    l(89+j,104,116+j,175,"6a4539")
    l(508+j,106,485+j,171,"6a4539")
   end
  else
   for j=0,5 do
    local x=33+j*92
    for z=0,2 do
     if z==0 or j==0 or j>=4 then
      tile("workcourt",8,x,6+z*69)
      if (j+z)%3==1 then tile("traces",7,x,39+z*69) end
     end
    end
   end
   beam(26,87,590,87,4)
   tile("workcourt",10,253,50)
   tile("traces",6,131,80)
   tile("traces",6,326,80)
   tile("workcourt",9,26,143)
   for _,x in ipairs({124,407}) do beam(x,93,x,232,4) end
   tile("traces",11,380,172)
   tile("traces",3,462,171)
   for _,x in ipairs({72,105,147,299,333,450}) do
    r(x,227,15,4,"947a63")
    r(x+2,226,12,2,"d4b985")
    r(x+3,227,6,1,"735041")
   end
  end
 end
 local function platform(f)
  r(0,233,640,127,"0a0a13")
  for j=0,15 do
   local x=j*42-12
   block(x,232,42,17,3,"a08b73")
   r(x+1,233,38,2,f==7 and "b5835b" or "736b6f")
   r(x+1,236,38,1,"3a3947")
   r(x+11,233,6,1,"987d6b")
   if j%4==2 then l(x+25,233,x+27,237,stone[4]) l(x+27,237,x+25,240,stone[4]) end
  end
  r(0,250,640,2,"594c51")
  for j=0,12 do
   local x=j*56-5
   tile("carving",1+j%3,x-4,250)
   tile("carving",1+j%3,x-31,304)
  end
  for j=0,5 do
   local x=57+j*108
   bay(x,265,31,106)
   tile("carving",21,x-31,304)
   tile("carving",98,x-29,287)
   if j%2==1 then tile("carving",65,x-32,311) end
  end
 end
 local function lights(f)
  local zones={{79,196,551,155},{155,152,429,147},{92,157,473,145},{121,147,500,97},
               {82,112,542,148},{98,127,549,127},{87,193,491,167},{126,147,426,149}}
  local q=zones[f]
  lamp(q[1],q[2],1.4) lamp(q[3],q[4],1.3)
  if f==7 then lamp(511,210,1.9) lamp(49,185,1.5) end
 end
 local function foreground(f)
  for side=0,1 do
   local x=side*640
   local d=1-2*side
   for j=0,23 do
    block(x-16,j*16,32,16,1)
    l(x+d*16,j*16+1,x+d*16,j*16+15,stone[3])
   end
   for j=0,2 do
    local a=x+d*(19+j*28)
    r(a-3,215+j*12,6,191,dark)
    l(a+2,215+j*12,a+2,310,stone[3])
    circle(a,210+j*12,4,"382736")
    l(a,202+j*12,a,207+j*12,"755038")
   end
   for j=0,6 do l(x,220+j,x+d*114,278+j,j==0 and "513440" or dark) end
   for j=1,29 do
    local t=j/30
    local u=x+d*(21+141*t)
    local v=245+sin(pi*t)*28+t*11
    circle(u,v,4,dark) px(u,v-4,"453342")
   end
  end
  for j=0,103 do r(0,256+j,640,1,rgba(9,9,15,61+j)) end
  r(0,347,640,13,"090911")
 end
 D.paper(640,360,0,0)
 for f,label in ipairs(labels) do
  if f>1 then s:newEmptyFrame() end
  s.frames[f].duration=.5
  tags[f]={label,f,f}
  for i,component in ipairs({city,distant,stillair,hall,district,platform,lights,foreground}) do
   D.clear()
   component(f)
   D.save(s,layers[i],f)
  end
  D.clear()
  px(232,233,"e4b883") px(388,233,"e6c87b") px(232,174,"7fd7de")
  D.save(s,layers[9],f)
  local im=Image(640,360,ColorMode.RGB)
  im:drawSprite(s,f)
  im:saveAs(app.fs.joinPath(dest,label..".png"))
 end
 for i,label in ipairs(labels) do s:newTag(i,i).name=label end
 s:saveAs(path)
 s:close()
 D.readback("courts",tags,names,#labels)
end
