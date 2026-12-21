-- Veyr. Native Aseprite workshop. Run only for a new master. Layer edits are canonical thereafter.
local dst=assert(app.params.dir,'provide empty target directory')
local C=app.pixelColor
local tau=math.pi*2
local S,I,F,L
local P={}
for id,hex in pairs({
 n='0b0c16',o='121522',s='1b2130',r='323a48',v='455366',a='647388',u='96a7b3',z='d5ddcd',
 k='261924',d='432732',m='673a34',b='914a31',c='c37847',g='ebab64',h='ffdc8a',w='fff8d7',
 j='233536',q='3e605f',e='6b9082',i='9fbda3',y='a83324',f='ee5a21',t='a89980',l='6a605b',
 H='585468',I='a696a5',T='d1bda3',M='b35340',W='ebd3bd',G='ffbf5f',R='683947'
}) do P[id]=C.rgba(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16),255) end
local function round(x) return math.floor(x+.5) end
local function p(x,y,c)
 x,y=round(x),round(y)
 if x>=0 and y>=0 and x<I.width and y<I.height then I:drawPixel(x,y,assert(P[c] or c)) end
end
local function rect(x,y,w,h,c)
 for j=0,h-1 do for u=0,w-1 do p(x+u,y+j,c) end end
end
local function line(x,y,x2,y2,c)
 local n=math.max(1,round(math.max(math.abs(x-x2),math.abs(y-y2))))
 for j=0,n do p(x+(x2-x)*j/n,y+(y2-y)*j/n,c) end
end
local function disk(x,y,w,h,c)
 for j=-h,h do local dx=math.floor(w*math.sqrt(math.max(0,1-(j/(h+.35))^2)))
 rect(x-dx,y+j,2*dx+1,1,c) end
end
local function arc(x,y,w,h,c,low,high)
 local prev
 for j=0,math.ceil(math.max(w,h)*8) do
  local a=(low or 0)+(high and (high-low) or tau)*j/math.ceil(math.max(w,h)*8)
  local X,Y=x+math.cos(a)*w,y+math.sin(a)*h
  if prev then line(prev[1],prev[2],X,Y,c) end
  prev={X,Y}
 end
end
local function stamp(x,y,str)
 for j,row in ipairs(str) do for i=1,#row do local k=row:sub(i,i) if k~='.' then p(x+i-1,y+j-1,k) end end end
end
local function start(w,h,n)
 S=Sprite(w,h,ColorMode.RGB)
 for j=2,n do S:newEmptyFrame() end
 L={}
end
local function layer(name,fn,hidden)
 local a=not L[1] and S.layers[1] or S:newLayer()
 a.name=name
 L[#L+1]=a
 for j,f in ipairs(S.frames) do
  F=j-1
  local image=Image(S.spec)
  I=image
  fn(F)
  local old=a:cel(j)
  if old then old.image=I
  elseif not I:isEmpty() then S:newCel(a,j,I,Point(0,0)) end
 end
 a.isVisible=not hidden
end
local function tag(key,a,b,duration)
 local t=S:newTag(a+1,b+1)
 t.name=key
 for j=a,b do S.frames[j+1].duration=(type(duration)=='number' and duration or duration[j-a+1])*.001 end
end
local function save(name)
 local file=app.fs.joinPath(dst,name..'.aseprite')
 assert(not app.fs.isFile(file),'Will not overwrite '..file)
 S:saveAs(file)
 print(name,#S.frames,#L)
end
local function reg(x,y)
 line(x-2,y,x+2,y,'y') line(x,y-2,x,y+2,'G') p(x,y,'w')
end
local function bolt(x,y,brass)
 disk(x,y,2,2,'n')
 rect(x-1,y-1,3,3,brass and 'b' or 'v')
 p(x,y-1,brass and 'g' or 'u') p(x-1,y,brass and 'c' or 'a')
 p(x+1,y+1,brass and 'm' or 'r')
end
local function beam(x1,y1,x2,y2,w1,w2,ink,face,glint)
 local dx,dy=x2-x1,y2-y1
 local n=math.max(1,round(math.max(math.abs(dx),math.abs(dy))))
 local d=math.max(1,math.sqrt(dx*dx+dy*dy))
 for d2=1,0,-1 do
  for j=0,n do
   local t=j/n
   local r=round(w1+(w2-w1)*t)+d2
   local xx,yy=x1+dx*t,y1+dy*t
   line(xx+r*dy/d,yy-r*dx/d,xx-r*dy/d,yy+r*dx/d,d2==1 and ink or face)
   if d2==0 and t>.05 and t<.75 then p(xx+r*dy/d,yy-r*dx/d,glint) end
  end
 end
end


if app.params.set=='seal' then
 start(128,160,10)
 layer('Slabs – relief and bruised steps',function()
  for w=57,53,-1 do disk(64,50,w,w,'s') end
  for j=0,10 do
   local y=50+j*5
   rect(21+j,y,87-j*2,22,'o')
   line(22+j,y,22+j,y+7,'r') line(106-j,y,106-j,y+6,'r')
  end
  for j=0,265 do
   local x,y=j*177%83+22,j*47%42+56
   if j%3>0 then line(x,y,x+j%3,y,j%2==0 and 's' or 'o') end
  end
  for j,v in ipairs({{103,43,9},{111,34,32},{136,42,8},{141,48,8},{147,54,7},{151,59,9}}) do
   local y,w,h=table.unpack(v)
   rect(64-w,y,2*w+1,h,'n')
   rect(65-w,y+1,2*w-1,h-3,'s')
   line(66-w,y+1,61+w,y+1,j%2==0 and 'v' or 'r')
   line(66-w,y+2,56-w+2*w//3,y+2,'r')
   for g=0,w//2 do p(66-w+(g*17)%(2*w-6),y+1+g%(h-3),g%2==0 and 'o' or 'r') end
  end
  for x=34,94,10 do
   rect(x-3,114,7,22,'o') line(x-2,115,x-2,134,'r') line(x-1,115,x-1,130,'v')
  end
 end)
 layer('Knelt brass – staples and verdigris',function()
  for _,d in ipairs({-1,1}) do
   for j=0,3 do
    local x=64+d*(25+j*6)
    line(x,108,x+d*7,90,'j') line(x+1,108,x+d*7+1,90,'s')
    line(x,108,x+d*7,90,'r')
   end
   local x=64+d*36
   rect(x-2,53,5,58,'n') rect(x-1,53,3,58,'d')
   line(x-1,57,x-1,109,'c') line(x,67,x,103,'b')
   for y=65,107,12 do bolt(x,y,true) end
  end
  for j,data in ipairs({{112,49,'d'},{114,51,'m'},{116,50,'b'},{118,50,'d'},{120,49,'k'},{122,43,'m'}}) do
   local y,w,c=table.unpack(data)
   rect(62-w,y,2*w+5,4,'n') rect(64-w,y,2*w+1,2,c)
   line(65-w,y,64+w//2,y,c=='b' and 'g' or 'c')
   for x=21,107,9 do p(x+j%3,y,'q') end
  end
  for j=-4,4 do bolt(64+j*11,120,false) end
 end)
 layer('Cut drum – forty seven teeth',function()
  local x,y=64,48
  for j,c in ipairs({'n','o','r','v','r','n','m','c','d','n','s','n','r','s','s','n','m','c','k','n','s','o','j'}) do disk(x,y,48-j,48-j,c) end
  for j=0,46 do
   local t=tau*j/47
   local xx,yy=math.sin(t),-math.cos(t)
   line(x+xx*33,y+yy*33,x+xx*38,y+yy*38,'n')
   line(x+xx*35+yy,y+yy*35-xx,x+xx*37+yy,y+yy*37-xx,j%3==1 and 'q' or 'v')
   if j%4==0 then bolt(x+xx*34,y+yy*34,true) end
  end
  for _,v in ipairs({{41,'g'},{43,'a'},{30,'c'},{26,'q'}}) do
   local r,c=table.unpack(v)
   arc(x,y,r,r,c,3.51,5.26) arc(x,y,r,r,c,.26,.78)
  end
  for j=1,9 do
   local yy=43+(j-3)*4
   if j>=1 and j<8 then line(48+j%2,yy,79,yy,'o') end
  end
  for j=1,3 do
   local px=j==1 and 64 or (j==2 and 16 or 112)
   local py=j==1 and 96 or 48
   disk(px,py,5,5,'n') arc(px,py,4,4,'b') bolt(px,py,true)
  end
 end)
 layer('Departed hands – overwritten impressions',function()
  for _,v in ipairs({{41,36},{76,50},{45,56},{65,26}}) do
   local x,y=v[1],v[2]
   stamp(x,y,{'...r....','.r.r.r..','.r.r.r.r','.r.r.r.r','.rrrrrr.','r.rrrrr.','rrrrrrr.','.rrrrrr.','..rrrr..','..rrrr..'})
  end
 end)
 layer('Hand – hollow channels',function()
  local function print_hand(extra,key)
   beam(64,66,64,50,6+extra,10+extra,key,key,key)
   for _,v in ipairs({{55,34},{62,29},{69,31},{76,37}}) do
    beam(64+(v[1]-64)*.85,50,v[1],v[2],2+extra,1+extra,key,key,key)
    disk(v[1],v[2],1+extra,1+extra,key)
   end
   beam(59,59,47,46,3+extra,1+extra,key,key,key)
  end
  print_hand(1,'o') print_hand(0,'q')
  for _,v in ipairs({{55,34},{62,29},{69,31},{76,37},{47,46}}) do
   local x,y=v[1],v[2]
   line(x,y-1,x+1,y-1,'i')
   line(x-1,y,x-1,y+3,'e')
   p(x+1,y+5,'j')
  end
  line(54,52,57,63,'e')
 end)
 layer('Impression – heat from the heel',function(f)
  local threshold=68-math.min(8,f)*6
  local function incise(x,y,x2,y2)
   local n=math.max(math.abs(x-x2),math.abs(y-y2))
   for j=0,n do
    local u,v=x+(x2-x)*j/n,y+(y2-y)*j/n
    local c=v>=threshold and (v<threshold+2 and 'w' or (v<threshold+9 and 'h' or 'c')) or 's'
    line(u-1,v,u+1,v,c) if v>=threshold then p(u,v,'g') end
   end
  end
  for _,v in ipairs({{55,34},{62,29},{69,31},{76,37},{47,46}}) do incise(v[1],v[2],64+(v[1]-64)*.82,50) end
  incise(47,46,58,60)
  for j=-8,8 do incise(64+j,49,64+round(j*.66),66) end
  for j=1,3 do
   local y=54+j*4
   line(58,y,61,y+1,y>=threshold and 'm' or 'q')
   line(69,y-2,65,y,y>threshold and 'h' or 'q')
  end
  if f>1 then bolt(64,57,true) p(64,57,'w') p(64,58,'h') end
 end)
 layer('Bearing plate – flat copper palm rest',function(f)
  local c=f>0 and 'c' or 'q'
  local h=f>0 and 'g' or 'e'
  for j=7,0,-1 do
   local w=60-j
   rect(64-w,130+j,2*w+1,3,j==0 and 'c' or j<5 and 'm' or 'o')
   line(5+j,130+j,50,130+j,j<2 and 'g' or 'b')
  end
  for j=0,10 do
   local w=44+j
   rect(64-w,120+j,2*w+1,1,j==0 and 'u' or j==1 and 'q' or 's')
   line(64-w,120+j,68-w,120+j,'v')
   line(62+w,120+j,64+w,120+j,'r')
  end
  for j=0,5 do
   local w=16+j
   rect(64-w,123+j,2*w+1,1,j==0 and 'c' or 'd')
   p(64-w,123+j,'g') p(64+w,123+j,'b')
  end
  for x=56,72,4 do line(x-1,124,x-1,126,c) line(x,124,x,127,h) end
  rect(55,126,15,3,c) line(55,128,69,128,h)
  for _,x in ipairs({10,25,38,90,103,118}) do bolt(x,134,true) end
  rect(50,131,29,12,'n') rect(51,132,27,10,'d')
  rect(51,132,27,1,'b') rect(52,141,26,1,'m')
  stamp(54,134,{'g...g.c.....g..g.g.c','.c.g..c.....g..g.g.c','..g...c.....g..g.g.c','.g.c..b.....b..b.c.b','c...c.c....c.c.c.c.c','b...b.cccc..c..b.b.b'})
 end)
 layer('Palm – sloped bearing edge',function(f)
  local c=f==0 and 'q' or 'c'
  local h=f==0 and 'e' or 'g'
  for j=0,8 do
   local w=13+j//3
   rect(64-w,128+j,2*w+1,1,'k')
   rect(65-w,128+j,2*w-1,1,j%4==2 and 'd' or 'm')
   p(65-w,128+j,'b') p(63+w,128+j,'c')
   if j<6 then for x=55,73,4 do p(x,128+j,c) p(x+1,128+j,h) end end
  end
  rect(55,133,18,3,c) line(56,133,71,133,h) line(55,135,72,135,h)
  line(49,137,79,137,'b') line(49,138,79,138,'k')
  rect(51,139,27,7,'n')
  stamp(54,140,{'g...g.c...g...g.g.g','.c.g..c...g...g.g.g','..g...c...g...g.g.g','.g.c..b....b.b..c.b','c...c.cccc..c...c.c'})
 end)
 layer('Pulse – relief valve',function(f)
  if f<1 then return end
  for j=1,3 do
   local x=64+j*8-16
   rect(x-1,102,3,18,'d') line(x,103,x,119,f==9 and 'm' or 'g')
   local y=117-(f*4+j*2)%13
   if f~=9 then p(x,y,'w') p(x,y-1,'h') end
  end
  if f==9 then line(63,56,65,56,'h') p(64,55,'w') end
 end)
 layer('Registration – contact and imprint',function() reg(64,135) reg(64,48) end,true)
 tag('cold',0,0,1000) tag('bind',1,8,100) tag('set',9,9,1000)
 save('seal')
end


if app.params.set=='seal' then
 local mara=Image{fromFile=assert(app.params.mara)}
 start(88,68,32)
 layer('Mara – original shift costume',function(f)
  if f>=20 then return end
  local x=64*((f//3)%3)
  for y=0,63 do for u=0,63 do
   if u<40 or y<22 or y>=36 then
    local px=mara:getPixel(x+u,y)
    if C.rgbaA(px)>0 then p(u+12,y+4,px) end
   end
  end end
 end)
 layer('Mending – hem and old darn',function(f)
  if f<8 or f>=16 then return end
  local j=({0,0,1,1,0,-1,0,0})[f-7]
  stamp(49,32+j,{'..nnnnnnnnnnn','nnattttuunlnn','.naklltltlln.','.naltvlvvln..','.nvvvlvvvln..','navvvvvvrln..','nnvvvrvvvln..','.nrvrvrvrnn..','.nrrvrrrrn...','.nrvrvrrnn...','nnrvrrrrn....','.nrvrrrrn....','.nrrrvrrnn...','nnrvvrrrnn...','nnannnrn.....'})
  line(54,37+j,54,42+j,'m') line(55,38+j,55,42+j,'c')
 end)
 layer('Visible elbow – wrist and thumb',function(f)
  if f>=20 then return end
  local j=f%8
  local whisper=f<8
  local y=(whisper and ({27,24,22,21,21,22,21,23}) or {34,34,33,32,31,29,31,33})[j+1]
  local x=(whisper and 54 or 55)+((f+1)%3)
  if f>=16 then y=26+(f-16)%2 x=52 end
  local h=whisper and 32 or 35
  beam(45,28,49,h,2,2,'n','r','v')
  beam(49,h,x,y+2,2,1,'n','r','a')
  line(x-2,y+3,x+1,y+4,'M')
  stamp(x-1,y-1,{'nnnn.','ntTtn','nblmn','.nbnn'})
  if whisper then
   line(x-1,y,x-3,y-1,'T') p(48,19,'w')
  elseif f<16 then
   line(56,36,x+2,y+1,'t') p(x+3,y,'z')
   stamp(48,34,{'nTTtn','nlbmn','nnnnn'})
  else
   line(49,19,51,19,'n') p(50,18,'w')
   line(48,27,52,25,'M')
  end
 end)
 layer('Linen – timber bench',function(f)
  if f<20 then return end
  rect(8,38,71,5,'n') rect(10,39,69,2,'d') line(10,38,76,38,'l')
  for _,x in ipairs({12,70}) do
   rect(x,43,5,21,'o') line(x+1,43,x+1,63,'l') line(x+2,44,x+2,63,'d')
  end
  rect(11,57,62,3,'s') line(13,57,70,57,'r')
  for j=0,3 do rect(19+j%2,54-j*3,18,3,'j') line(20,54-j*3,33,54-j*3,'q') end
 end)
 layer('Linen – distant worker',function(f)
  if f<20 then return end
  local j=f-20
  local delta=({-2,-1,-1,0,1,2,3,4,3,2,0,-1})[j+1]
  local x,y=44+delta,13+math.abs(delta)
  beam(39,62,41,40,2,4,'n','s','v') beam(54,62,49,40,2,4,'n','s','r')
  line(35,63,41,63,'n') line(53,63,58,63,'n')
  beam(45,44,x,y+10,7,5,'n','j','q')
  stamp(x-5,y,{'...nnnnnn..','..nallllln.','.nttaaatan.','nnalvvvlaln','nlnvvvralln','nnnrrnmlln.','nnnmlmbln..','nnndmmmn...','nnnsdmnn...','.nnnrrnn...'})
  line(x+1,y+6,x+3,y+6,'n') p(x+1,y+6,'t')
  for _,d in ipairs({-1,1}) do
   local w=({9,8,10,14,17,20,21,21,19,16,14,11})[j+1]
   local h=({36,32,30,30,30,33,35,36,36,36,36,36})[j+1]
   beam(x+d*4,y+11,x+d*10,y+17,2,2,'o','r','v')
   beam(x+d*10,y+17,x+d*w,h,2,1,'o','j','q')
   disk(x+d*w,h,2,1,'l')
  end
 end)
 layer('Linen – cut to a second shirt',function(f)
  if f<20 then return end
  local j=f-19
  local w=({9,8,10,14,17,20,21,21,19,16,14,11})[j]
  local h=({36,32,30,30,30,33,35,36,36,36,36,36})[j]
  local x=44+({-2,-1,-1,0,1,2,3,4,3,2,0,-1})[j]
  rect(25,37,42,4,'v') line(25,38,63,38,'a')
  for u=-w,w do
   local top=h+round(2*(1-math.abs(u)/w))
   local bottom=math.abs(u)<9 and 48+u%2 or 40
   line(x+u,top,x+u,bottom,u%7==3 and 'r' or 'H')
   p(x+u,top,'t') if u%6==2 then p(x+u,top+1,'l') end
   p(x+u,bottom,'r')
  end
  line(x-4,h+2,x-1,h+5,'m') line(x,h+5,x+3,h+2,'d')
  rect(x+2,43,4,3,'R') p(x+3,43,'l')
 end)
 layer('Registration – soles',function() reg(44,64) end,true)
 tag('whisper',0,7,104) tag('mend',8,15,175) tag('listen',16,19,220) tag('compare',20,31,180)
 save('linen')
end


-- Raised at game scale on the promoted body, not a second actor.
local function read_rig()
 local file=assert(io.open(app.params.rig,'rb'))
 local s=file:read('*a') file:close()
 return json.decode(s).frames
end
if app.params.set=='equipment' then
 local poses=read_rig()
 local tags={'locksmith','ropewalk','riveter','foundry','shackle','surveyor','latch','bell'}
 local moves={90,109,193,46,66,90,109,302}
 local limits={101,122,206,65,77,101,122,310}
 local function data(f)
  local a,j=f//24+1,f%24
  local u=({0,2,4,220,221,222,8,10,14,16})[j+1] or math.min(limits[a],moves[a]+j-10)
  local frame=poses[u+1]
  local function pt(key)
   local t=frame.joints[key]
   return 96+t[1],100+t[2]
  end
  return a,j,pt,frame
 end
 start(192,112,192)
 layer('Hinges • cheek and ear',function(f)
  local a,j,pt=data(f) if a~=1 then return end
  local x,y=pt('head')
  stamp(x-5,y-2,{'nr......','nvn.....','rlr...nnn','cunn.nnrv','rmancurvr','nvravrnrn','..nrvnnrn','...nrvrn.','....nnn..'})
  p(x-4,y+1,'g') p(x+1,y+2,j>=14 and j<=18 and 'z' or 'u')
  if j>3 and j<7 then line(x-4,y,x-1,y+1,'c') end
 end)
 layer('Coir • padded loops and hitch',function(f)
  local a,j,pt=data(f) if a~=2 then return end
  local x,y=pt('front_shoulder')
  local ex,ey=pt('front_elbow')
  local q=math.atan(ey-y,ex-x)
  for k=0,3 do
   local t=q-.2+k*.1
   local xx,yy=x+math.cos(t)*k*2,y+math.sin(t)*k*2
   disk(xx,yy,6-k//2,5-k//2,'k')
   disk(xx,yy,5-k//2,4-k//2,'m')
   arc(xx,yy,5-k//2,4-k//2,'c',t+tau*.25,t+tau*.75)
   for r=0,5 do
    local angle=t+tau*(.29+.075*r)
    local u,v=xx+(5-k//2)*math.cos(angle),yy+(4-k//2)*math.sin(angle)
    p(u,v,'g') p(u+math.cos(t),v+math.sin(t),'b')
   end
  end
  local sx,sy=pt('sternum')
  line(x,y+1,sx,sy+2,'d') line(x,y,sx,sy+1,'b')
  line(x-1,y,sx-1,sy+1,'g')
  stamp(sx-2,sy,{'nnnnn','ngccn','nrdgn','nccbn','nmn.n'})
 end)
 layer('Apron • parted panels',function(f)
  local a,j,pt=data(f) if a~=3 then return end
  local x,y=pt('waist')
  for k,d in ipairs({'rear','front'}) do
   local xx,yy=pt(d..'_knee')
   local ax=x+(k==1 and -3 or 3)
   local lag=j>12 and j<22 and (k==2 and 3 or -3) or 0
   local bx,by=xx*.86+ax*.14+lag,yy*.88+y*.12
   beam(ax,y+1,bx,by,4,3,'k',k==1 and 'd' or 'm',k==1 and 'm' or 'c')
   line(ax,y+3,bx,by,k==1 and 'k' or 'b')
   line(bx-1,by,bx+2,by+1,'k')
   p(bx+1,by-1,'c') p(bx-1,by-3,'l')
  end
  local xx,yy=pt('sternum')
  beam(x,y,xx,yy+2,6,4,'k','m','b')
  line(xx-3,yy+3,x-3,y,'b')
  line(x-6,y,x+6,y,'k') line(x-6,y+1,x+6,y+1,'d')
  for i=-4,4,3 do p(x+i,y,'g') end
  p(xx,yy+2,'t') p(xx+1,yy+2,'l')
 end)
 layer('Burnt bindings • open ankles',function(f)
  local a,j,pt=data(f) if a~=4 then return end
  for k,d in ipairs({'rear','front'}) do
   local x,y=pt(d..'_knee') local xx,yy=pt(d..'_ankle')
   beam(x,y,xx,yy,2,1,'n','r',k==1 and 'v' or 'l')
   local dx,dy=xx-x,yy-y
   local n=math.max(1,math.sqrt(dx*dx+dy*dy))
   for b=1,4 do
    local u,v=x+b*.19*dx,y+b*.19*dy
    line(u-dy*2/n,v+dx*2/n,u+dy*2/n,v-dx*2/n-1,k==1 and 'H' or 't')
    p(u+dy/n,v-dx/n+1,'k')
    if b>=3 then p(u,v+1,'b') p(u-1,v,'m') end
   end
  end
 end)
 layer('Steel • needle or climbing hook',function(f)
  local a,j,pt,frame=data(f) if a~=6 and a~=7 then return end
  local x,y=pt('main_grip')
  local tip
  for _,v in ipairs(frame.parts) do if v.slot=='weapon' and v.id==1 then tip=v.tip end end
  assert(tip,'no benchmark tip')
  local dx,dy=96+tip[1]-x,100+tip[2]-y
  local n=math.sqrt(dx*dx+dy*dy)
  local ux,uy=dx/n,dy/n
  local function pos(u,v) return {x+u*ux-v*uy,y+u*uy+v*ux} end
  local function stroke(i,b,e,d,c)
   local s,t=pos(i,b),pos(e,d) line(s[1],s[2],t[1],t[2],c)
  end
  local function slab(i,b,e,d,r,w,c,h)
   local s,t=pos(i,b),pos(e,d) beam(s[1],s[2],t[1],t[2],r,w,'n',c,h)
  end
  if a==6 then
   local l=n*1.25
   slab(-9,0,l-15,0,1,1,'d','c')
   slab(l-20,0,l,0,2,0,'v','u')
   stroke(l-19,0,l-4,0,'r') stroke(l-12,-1,l-2,0,'z')
   stroke(4,-4,4,4,'n') stroke(5,-4,5,4,'g')
   stroke(6,-3,6,3,'b')
   for i=8,round(l-18),3 do stroke(i,0,i+1,1,'t') end
   stroke(-8,-2,-8,2,'g')
  else
   local l=n*.95
   slab(-8,0,l+2,0,1,1,'m','c')
   stroke(-7,1,l,1,'d')
   slab(l-4,-6,l-2,7,2,3,'r','u')
   slab(l-2,5,l-11,10,3,0,'v','a')
   stroke(l+1,7,l-10,11,'z')
   stroke(l+2,6,l+3,3,'u')
   slab(l-5,-4,l-8,-8,2,0,'r','v')
   stroke(l-8,-2,l-8,2,'g') stroke(l-7,-1,l-7,2,'c')
   local pt=pos(l-3,0) bolt(pt[1],pt[2],true)
  end
 end)
 layer('Rings • thumb over shaft',function(f)
  local a,j,pt=data(f)
  if a==5 then
   for _,name in ipairs({'off_grip','main_grip'}) do
    local x,y=pt(name)
    local xx,yy=pt(name=='main_grip' and 'front_wrist' or 'rear_wrist')
    line(xx,yy,x,y,'n')
    stamp(x-4,y-3,{'..nnnnnn.','.ngmuaavn','nrvnlrlrn','nvtvrvrvn','.nvrvrvrn','..nnrvrn.','....nnn..'})
    for l=0,2 do
     local t=l*.4
     local u=x-2+(xx-x)*t local v=y+(yy-y)*t+math.sin(l*1.5)*(2+(j%3))
     arc(u,v,1,1,'n') p(u-1,v,'a') p(u,v-1,'z')
    end
   end
  elseif a==6 or a==7 or a==3 then
   local x,y=pt('main_grip')
   stamp(x-3,y-2,{'nnntlnn','nllTlnn','nldmlmn','nmlmlmn','.nnmnn.'})
  end
 end)
 layer('Bell metal • scallops and boss',function(f)
  local a,j,pt=data(f) if a~=8 then return end
  local x,y=pt('off_grip')
  local kx,ky=pt('front_knee')
  local gx,gy=x,y
  if math.abs(x-kx)<13 and y>ky-11 then x=kx+13 end
  y=math.min(87,y)
  if gx~=x or gy~=y then
   beam(gx,gy,x,y,1,2,'n','d','c')
   line(gx-1,gy-2,gx+1,gy-2,'g')
  end
  local w=j>=3 and j<=5 and 5 or 8
  disk(x,y,w,11,'n') disk(x,y,w-1,10,'m')
  for u=1,10 do
   local t=tau*u/10
   local xx,yy=x+math.cos(t)*(w-1),y+math.sin(t)*10
   disk(xx,yy,2,2,'n') disk(xx,yy,1,1,'c') p(xx,yy-1,'g')
   line(xx,yy,x,y,u%2==1 and 'b' or 'm')
  end
  arc(x,y,w-2,8,'c') arc(x,y,w-2,8,'h',3.2,4.9)
  disk(x,y,4,5,'k') disk(x,y,3,4,'j') bolt(x,y,true)
 end)
 layer('Foot, hinge and hand sockets',function(f)
  local a,j,pt=data(f)
  reg(96,100)
  for _,v in ipairs({'front_foot','rear_foot','main_grip','off_grip','head','waist','front_shoulder'}) do reg(pt(v)) end
 end,true)
 for a,name in ipairs(tags) do
  local durations={175,160,175,70,64,64,68,68,68,115}
  for j=11,24 do durations[j]=j==24 and 320 or (j<15 and 76 or j<=19 and 51 or 82) end
  tag(name,(a-1)*24,a*24-1,durations)
 end
 save('fitting')
end


if app.params.set=='spells' then
 local r=read_rig()
 local tags={'toll','palm','quarry','step','chain','ink','votive','glass'}
 local moves={
  {0,243,244,245,246,246,247,248,250,251,252,253,254,255,256,257,249,1,2,3},
  {0,250,251,252,253,254,255,256,256,256,255,254,253,252,251,250,249,1,2,3},
  {0,90,91,92,92,93,94,95,96,97,98,99,100,101,250,249,1,2,3,4},
  {0,220,221,222,46,48,49,50,51,52,53,54,55,56,220,221,222,1,2,3},
  {0,90,91,92,93,94,95,96,97,97,98,99,100,101,250,249,0,1,2,3},
  {0,66,67,68,69,70,71,72,73,74,75,76,77,250,249,0,1,2,3,4},
  {0,123,124,125,126,127,127,126,125,124,123,250,251,252,253,254,257,249,1,2},
  {0,123,124,125,126,127,128,129,130,131,132,133,251,252,253,254,257,249,1,2}
 }
 local retreat={0,0,0,0,2,5,12,23,36,51,62,70,75,78,80,80,80,80,80,80}
 local function data(f)
  local a,j=f//20+1,f%20
  local u=moves[a][j+1]
  local x=34+(a==4 and retreat[j+1] or 0)
  local t=r[u+1].joints.main_grip
  return a,j,x+t[1],100+t[2],x
 end
 local function shard(x,y,dx,dy,c,h)
  beam(x,y,x+dx,y+dy,1,0,'o',c,h) p(x,y,h)
 end
 local function flare(x,y,w,h,c)
  line(x-w,y,x+w,y,c) line(x,y-h,x,y+h,c)
  if w>=3 then p(x-1,y-1,c) p(x+1,y+1,c) end
  p(x,y,'w')
 end
 start(224,112,160)
 layer('Warning • heel, chalk line, molten mark',function(f)
  local a,j,x,y=data(f)
  if j==0 or j>=16 then return end
  if a==1 then
   local w=math.max(8,36-j*4)
   disk(180,98,w,3,'n')
   arc(180,98,w,4,j<5 and 'M' or 'g')
   for k=0,5 do p(177+k,95,k%2==0 and 'h' or 'y') end
  elseif a==2 then
   if j<6 then flare(x+2,y-1,j%3,2,'i') end
   if j>4 then arc(101,99,10,2,'q') end
  elseif a==3 and j<10 then
   if j>=4 then
    for u=91,180,7 do line(u,66,u+2,66,j==5 and 'z' or 'a') end
   else
    arc(75,96,11,3,'l')
   end
  elseif a==4 then
   local n=math.max(0,j-7)
   for k=0,n//3 do
    local xx=27+k*19-3*(j-7)%3
    line(xx,100,xx+6,100,'r') line(xx,99,xx+3,99,'l') p(xx+6,99,'g')
   end
  elseif a==5 and j>=4 then
   local q=math.min(1,(j-4)/3)
   line(x,y,x+5,y+1,'t') p(x+6,y+1,'w')
   for u=-1,1 do arc(167,99,round(8+q*13)+u*4,3+u,'c') end
   if j<8 then
    for k=1,7 do local t=k/7 line(x*(1-t)+167*t,y*(1-t)+97*t,x*(1-t)+167*t+2,y*(1-t)+98*t,'g') end
   end
  elseif a==6 and j<9 then
   beam(x-3,y+2,x+9,y-8,1,0,'k','m','T')
   if j>=3 then
    for k=1,(j-2)*8 do
     local u=(k-1)/48
     p(65+147*u,33+math.sin(u*2.4)*26+u*31,'n')
     p(65+147*u,32+math.sin(u*2.4)*26+u*31,'I')
    end
   end
  elseif a==7 and j<9 then
   local q=math.sin(j)
   for k=1,8 do
    local t=k/9
    p(63+119*t,48-78*t+95*t*t,k%2==0 and 'c' or 'g')
   end
   line(x-2,y,x+4,y,'T') p(x+5,y-1,'w')
  elseif a==8 and j>=5 and j<=11 then
   arc(156,53,29,31,'q',2.6,3.65)
   for k=-2,2 do p(126,53+k*8,'z') end
  end
 end)
 layer('Commitment • body of the effect',function(f)
  local a,j,x,y,caster=data(f)
  if j==0 or j>=17 then return end
  if a==1 then
   if j<=9 then
    local by=19+round(j*j*.39)
    stamp(168,by,{'........nnnnnnnn........','.......noocggcoon.......','.......nocbnnbcon.......','.......nmccbbccmn.......','......nmbcccccccmn......','.....nbgmmdddkdmcbn.....','....ncgmdkkkkkkdmcbn....','...nccmdknnnnnnkdmcbn...','...ngmdknnnnnnnnkdmbn...','...ncdbnnnnnnnnnnmdbn...','..ncbmbnnnnnnnnnnbmbcn..','..ngbmknnnnnnnnnnkmbgn..','..ngbmknnnnnnnnnnkmbgn..','..ngbmbnnnnnnnnnnbmbgn..','..ngbncnnnnnnnnnncnbgn..','.ncgmncnnnnnnnnnncnmgcn.','.ngbmmccccccccccccmmbgn.','ngcmmbbbmmmmmmmmbbbmmcgn','nggccbbbbbbbbbccccccgggn','nbbbbbbbbbbcccccccccccbn','nnnnnnnnnndcccddnnnnnnnn','..........nmcgmn........','...........nnnn.........'})
    if j>=6 then flare(180,by+20,4,7,'g') end
   end
   if j>=8 then
    for k=-6,6 do
     local h=math.max(1,math.floor((1-math.abs(11-j)*.22)*(74-math.abs(k)*7+8*math.sin(j+k))))
     local xx=180+3*k
     for s=1,4 do local tx,ty=xx+math.sin(s+j*k)*s,98-h-s*4 p(tx,ty,s%2==1 and 'g' or 'c') end
     beam(xx,98,xx+round(math.sin(j+k)*5),98-h,2,0,'m',h>25 and 'f' or 'y','c')
     line(xx,98,xx+1,98-h*.77,h>32 and 'h' or 'c')
    end
   end
  elseif a==2 then
   local xx=math.max(x,math.min(101,x+(j-4)*7))
   local yy=y-math.min(15,math.max(0,j-4)*3)
   local w=math.min(17,j*2)
   if j>=6 then
    for k=0,2 do arc(xx,yy,w-k,31-k*2,k==0 and 'i' or (k==1 and 'n' or 'e'),-1.61,1.61) end
    for k=-3,3 do
     local t=k*.45
     local u,v=xx+math.cos(t)*w,yy+math.sin(t)*31
     if j<14 or k%2==1 then bolt(u,v,false) end
    end
   end
   local hand={'........www..........','....zz..iei..zz......','...ziiz.iei.ziiz.....','...ziez.ieq.ziiz..zi.','...ziez.ieq.ziiz.zii.','....iiz.ieq.ziiz.ieq.','...ziiiiiiiiiiiizieq.','ii..eiiieeeiiiiiiieq.','iiz.eieeeeeqeeeiiieq.','.zieeieeeqjqqeeeieq..','..iieieeqjiiqqeeieq..','...iieeeeqjjqeeeeq...','....iieeeeeeeeeeqq...','.....ieeeqeeeeeeq....','......ieeeqjjeeq.....','.......ieeeeeeqq.....','.......iieeeeq.......'}
   for k,row in ipairs(hand) do
    if k>=16-j*4 and (j<14 or k%4>=j-14) then stamp(xx-8,yy-10+k,{row}) end
   end
  elseif a==3 then
   local xx=75+math.max(0,j-6)*23
   if xx>192 then return end
   local yy=math.max(66,98-j*9)
   local angle=math.max(0,4-j)*-.56
   shard(xx-6,yy,17*math.cos(angle),17*math.sin(angle),'a','z')
   beam(xx-5,yy+1,xx+5*math.cos(angle),yy+5*math.sin(angle),3,1,'n','l','T')
   line(xx-4,yy-3,xx,yy-1,'v') p(xx,yy-2,'w')
   if j>=7 then line(xx-22,yy,xx-10,yy,'u') end
  elseif a==4 then
   local n=math.min(31,j*4,(17-j)*6)
   for k=0,n do
    local xx=caster-9-k
    local h=math.abs(math.sin(k*.19+j*.35))*13+(1-k/(n+1))*26
    if k%3~=1 then
     local trail=math.max(0,8-k*.24)
     local drift=h*.36+math.sin(k+j)*3
     disk(xx-drift,99-h,trail//2,trail//3,k%2==1 and 'H' or 'a')
     beam(xx,99,xx-drift,98-h,2,0,'r',k%3==0 and 'a' or 'v','H')
     disk(xx-drift*.5,99-h*.62,4,5,k%3==1 and 'v' or 'a')
     p(xx,98-h,'I')
    end
   end
  elseif a==5 then
   if j<7 then return end
   local h=math.max(2,math.min(68,(j-7)*16,(17-j)*14))
   for k=-9,9 do
    local t=k*tau/18
    local u,v=168+math.sin(t)*23,99-(math.cos(t)*.5+.5)*h
    local w,k2=math.abs(k)%2==0 and 2 or 3,math.abs(k)%2==0 and 4 or 2
    arc(u,v,w+1,k2+1,'n') arc(u,v,w,k2,'b') if k<9 then local t2=(k+1)*tau/18 line(u,v,168+math.sin(t2)*23,99-(math.cos(t2)*.5+.5)*h,'b') end
    arc(u,v,w,k2,'g',3.4,5.14) p(u,v-k2,'h')
   end
   flare(168,98-h,3,6,'g')
  elseif a==6 then
   if j<6 then return end
   for u=1,185 do
    local q=u/185
    local xx=51+q*162
    local yy=32+math.sin(q*2.4)*26+q*31+(j-10)*4
    local h=math.min(12,(j-5)*3,(17-j)*2)*math.sin(q*math.pi)
    if q<=math.min(1,(j-5)*.2) and q>math.max(0,(j-11)*.15) then
     line(xx,yy,xx+1,yy-h,'n') p(xx,yy-h-1,'T') p(xx,yy+1,'M') if j>8 and u%5==1 then p(xx-1,yy-h-2,'z') end
     if u%4==1 then line(xx,yy-2,xx-4,yy-7,'s') end
    end
   end
  elseif a==7 then
   local xx,yy=x+3,y-4
   if j>=6 then
    local t=(j-6)/9
    xx=49+135*t
    yy=44-76*t+99*t*t
   end
   if j>15 then return end
   disk(xx,yy,5,6,'y') disk(xx,yy,4,5,'f')
   beam(xx,yy,xx-3,yy-10-math.sin(j*2)*3,2,0,'f','g','h')
   disk(xx,yy+1,2,3,'h') p(xx,yy,'w')
   if j>6 then line(xx-8,yy-1,xx-16,yy-4,'c') end
  elseif a==8 then
   local q=math.max(0,math.min(1,(j-5)*.24,(15-j)*.27))
   for k=-3,3 do
    if k==0 or q>0 then
     local t=math.min(1,math.max(0,(j-5)*.2))
     local xx=x+3+(153-x+3)*t-math.abs(k)*q*7+math.max(0,j-12)*10
     local yy=y-10+(63-y)*t+k*12*q
     local angle=k*.22*q
     beam(xx-8,yy,xx+9*math.cos(angle),yy+9*math.sin(angle),3,0,'j','e','z') line(xx-6,yy+2,xx+4,yy+5*math.sin(angle),'u') p(xx-2,yy-2,'w')
     p(xx+2,yy-1,'w') p(xx-5,yy+2,'u')
     if j==9 or j==10 then flare(xx+1,yy-1,2,3,'z') end
    end
   end
  end
 end)
 layer('Contact • displaced fragments',function(f)
  local a,j=data(f)
  local t=j-({10,13,11,12,11,11,15,14})[a]
  if t<0 then return end
  local x=({180,108,191,90,172,183,184,182})[a]
  local y=({96,60,66,96,94,76,67,53})[a]
  local colors={'h','i','T','I','g','R','g','u'}
  local c=colors[a]
  if t==0 then flare(x,y,5,8,c) end
  for k=0,16-t*2 do
   local xx=x+math.cos(k*2.4)*(4+t*3)
   local yy=math.min(100,y-math.abs(math.sin(k*3.8))*(4+t*6)+t*t*.73)
   if a==6 then disk(xx,yy+t*3,math.max(0,4-t),math.max(0,4-t),'n')
   elseif k%4==0 and t<4 then shard(xx,yy,math.cos(k)*4,-math.sin(k)*3,c,'z')
   else p(xx,yy,c) p(xx+1,yy-1,k%2==0 and 'l' or 'r') end
  end
 end)
 layer('Caster and practice rail',function(f)
  local a,j,x,y,caster=data(f)
  reg(x,y) reg(caster,100) reg(184,100)
 end,true)
 for a,name in ipairs(tags) do
  tag(name,(a-1)*20,a*20-1,{150,105,105,132,143,109,63,60,59,59,67,69,72,82,82,94,100,110,112,260})
 end
 save('rites')
end


if app.params.set=='wall' then
 start(288,112,3)
 layer('Ashlar • side light',function(f)
  for j=0,10 do
   for k=-1,11 do
    local x,y=k*28+j%2*14,j*10
    local t=f==0 and {'a','a','a','v','a','a','H'} or f==1 and {'o','s','o','o','s','o','s'} or {'k','d','k','k','d','k','k'}
    rect(x,y,28,10,f==0 and 'v' or 'n')
    rect(x+1,y+1,27,9,t[(j*3+k*13)%7+1])
    line(x+2,y+1,x+20+(j+k)%6,y+1,({'u','r','m'})[f+1])
    for n=0,2 do p(x+1+(k*19+n*7)%24,y+3+(n*j+3)%5,f==0 and 'v' or 'o') end
    if (j+k*3)%9==0 then line(x+1,y+3,x+4,y,'r') end
   end
  end
 end)
 layer('Blind windows • coal grate',function(f)
  local lower=({'v','o','k'})[f+1]
  local upper=({'u','r','m'})[f+1]
  for x=0,288,72 do
   local y=38
   for j=0,6 do
    local c=({lower,upper,lower,lower,lower,upper,lower})[j+1]
    arc(x,y,35-j,45-j,c,math.pi,tau)
    for _,d in ipairs({-1,1}) do line(x+d*(35-j),y,x+d*(35-j),83,c) end
   end
   for _,d in ipairs({-1,1}) do
    local xx=x+d*31
    for _,v in ipairs({34,38,78,81}) do rect(xx-6,v,13,3,lower) line(xx-5,v,xx+5,v,upper) end
   end
   if f==2 then
    disk(x,56,24,39,'k')
    for j=0,5 do
     local w=21-j
     local c=({'d','m','b','c','c','g'})[j+1]
     disk(x,56+j*4,w,31-j,c)
     rect(x-w,54+j*4,2*w+1,24-j*2,c)
    end
    line(x-23,81,x+23,81,'d')
    for n=-4,4 do
     local xx=x+n*5
     local h=31+n*n*.75
     rect(xx-1,h,3,86-round(h),'k') line(xx-1,h+13,xx-1,79,'m')
    end
    rect(x-23,56,47,4,'k') line(x-23,59,x+23,59,'b')
   elseif f==1 then
    arc(x,27,14,14,'r') arc(x,27,12,12,'s')
    for j=0,5 do arc(x+math.cos(j*tau/6)*7,27+math.sin(j*tau/6)*7,4,4,'r') end
   else
    line(x-12,16,x-6,33,'v') line(x-6,33,x-10,38,'v')
    line(x-10,38,x-8,43,'v') line(x-8,28,x-1,27,'v')
   end
  end
 end)
 layer('Course • sole contact',function(f)
  for j=0,6 do rect(0,85+j*2,288,2,f==0 and (j%2==0 and 'a' or 'v') or (j%2==0 and 's' or 'o')) end
  for j=0,12 do
   local x=j*24
   rect(x,98,23,10,'r') rect(x+1,99,22,6,'s')
   line(x,98,x+22,98,f==2 and 'c' or 'a') line(x+1,99,x+17,99,'v')
   p(x+20,99,'r') p(x+19,98,'v')
   rect(x,108,24,4,'n')
  end
 end)
 layer('Planted foot',function() reg(144,100) end,true)
 tag('stone',0,0,1000) tag('gallery',1,1,1000) tag('furnace',2,2,1000)
 save('bench')
end


if app.params.set=='vfx' then
 local names={'grit','lime','clinker','fibers','chip','skim','roll','slide','sip','cancel','tooth','brass','rim','guide','pin','fall'}
 start(64,48,96)
 local function data(f) return f//6+1,f%6 end
 layer('Lime – ridged toe and heel',function(f)
  local a,j=data(f) if a~=2 then return end
  local c=({ 'a','l','l','v','r','s' })[j+1]
  line(26,35,28,35,c) line(30,35,35-j//2,35,c)
  p(26,36,c) p(27,36,c) p(30,36,c) p(32,36,c) p(34,36,c)
  if j<3 then p(29,35,'u') p(36,35,'t') p(36,34,'a') end
 end)
 layer('Ground – loose fragments',function(f)
  local a,j=data(f)
  if a==2 or a==9 or a==10 or a==12 or a==14 then return end
  local wide=a==13 or a==15 or a==16
  local count=wide and 17 or (a==5 and 3 or 7)
  for k=0,count do
   local dir=wide and (k%2==1 and 1 or -1) or -1
   local o=k*7%5
   local h=({.12,.63,1,.78,.27,0})[j+1]*(2+o)
   local x,y=32+dir*(k%4+(j+1)*(.9+.83*o)),35-h*(wide and 2.5 or 1)
   if a==1 or a==7 or a==8 then
    local w=a==1 and 0 or (j<4 and 2 or 1)
    local tint=o==1 and 'l' or 'H'
    if k%2==0 then line(x,y,x+w,y,tint) else p(x,y+1,'r') end
    if a==8 and j<4 then line(x-3,35,x+1,35,'t') end
   elseif a==3 or wide or a==5 then
    if a==5 then y=31-j*(k%3)+.65*j*j end
    if dir<0 and a==5 then x=64-x end
    disk(x,y,1,1,'n')
    p(x,y,a==3 and 'd' or 'l')
    p(x-1,y,a==3 and 'b' or 'v')
    if j<3 then p(x,y-1,a==3 and 'c' or 't') end
   elseif a==4 then
    x=32-(j+1)*(1+o*.79) y=36+((k%4)-2)*(j+1)*1.4
    line(x,y,x-3,y+2-k%4,'m') p(x-1,y,'c') if j<2 then p(x,y,'g') end
   elseif a==6 or a==11 then
    local dx=a==11 and (1+o)*(5-j)*.42 or (4-j)*.63
    local dy=a==11 and o*.63 or (4-j)*1.37
    y=y-(a==6 and j*(k%4) or 0)
    line(x,y,x+dx,y+dy,j<3 and 'c' or 'b') p(x,y,j<2 and 'w' or 'g')
   end
  end
 end)
 layer('Glass and brass – single bright beat',function(f)
  local a,j=data(f)
  if a~=9 and a~=10 and a~=12 then return end
  if a==10 and j>=3 then return end
  local x,y=32+(a==10 and -j or 0),36-j
  local w=({2,4,2,1,0,0})[j+1]
  if a==10 then w=w//2 end
  line(x-w,y,x+w,y,j<3 and 'g' or 'c') line(x,y-w,x,y+w,j<3 and 'h' or 'g')
  if j<3 then p(x,y,'w') end
  if a==9 then
   for k=1,4 do
    p(32+math.sin(k*2)*(4+j),36-k-j*2,k%2==0 and 'c' or 'h')
   end
  end
 end)
 layer('Fine fall • slack overhead',function(f)
  local a,j=data(f)
  if a~=14 then return end
  for k=0,12 do
   local x,y=32+k*17%27-13,33-j*6+k%6
   line(x,y,x,y+1+k%2,k%3==1 and 'v' or 'l')
  end
 end)
 layer('Registration • contact',function() reg(32,36) end,true)
 for j,id in ipairs(names) do tag(id,j*6-6,j*6-1,id=='lime' and 94 or 39) end
 save('bite')

 start(64,64,80)
 layer('Evidence – bracing hand and paper',function(f)
  if f>=8 then return end
  local x,y=31,31
  line(40,35,46,27,'n') line(41,35,46,28,'l')
  stamp(33,21,{'nlltttttttlln','ntTTTTtttttln','nlTTttTTtttln','ntTttttttttln','ntttllllllltn','nltllllltlltn','nlltltltlttln','nltllllttttln','nltllllllllln','nttttttttllln','ntttttttTtln.','nttttllltln..','nlllllllnn...'})
  stamp(42,20,{'nnnn.','nlTln','nlmln','nllmn','.nnnn'})
  for j=1,f+1 do
   line(35,23+j,37+(j*3)%6,23+j,'H')
   p(37+j%3,23+j,'r')
  end
 end)
 layer('Tally • fitting grooves',function(f)
  if f<16 or f>=24 then return end
  local n=f-16
  local x=34+math.min(n,4)*2
  stamp(x,25,{'..nnnnn','..nggcn','nnnhccn','ngccmcn','ncbcnbn','ngcgcbn','nbcbmbn','nnnnnnn'})
  line(x+4,28,x+4,30,'h')
 end)
 layer('Sleeve • resisted pull or knock',function(f)
  if f>=32 then return end
  local a,j=f//8,f%8
  local x,y=32,32
  if a==0 then
   x=32+j%2*5 y=28+j
   line(x+1,y-2,x+7,y-6,'n') p(x+6,y-5,'v')
  elseif a==1 then
   x=41+math.cos(j*tau/8)*7 y=32+math.sin(j*tau/8)*7
   line(x-1,y-4,x+1,y+4,'n')
  elseif a==2 then
   x=34+math.min(j,4)*2
  else
   x=({34,39,48,39,32,33,32,32})[j+1] y=31-math.min(4,j)
   if j==2 then p(51,27,'g') p(52,30,'t') end
  end
  beam(28,35,x,y,2,2,'n','r','a')
  stamp(x-2,y-2,{'nnnnnn','ntTtln','nltlln','nmllmn','.nnnn.'})
 end)
 layer('Returned • trade the leather grip',function(f)
  if f<32 or f>=40 then return end
  local n=f%8
  local x=32+({0,0,1,1,2,3,1,0})[n+1]
  stamp(x-4,29,{'nnnnnnnn','ncttllbn','nbltmlmn','nmtmmmdn','nhmlmmdn','.nddkkn.'})
  if n==2 or n==3 then line(x,30,x+4,28,'t') end
 end)
 layer('Count – mouth and brow',function(f)
  if f<40 or f>=48 then return end
  local j=f-40
  local o=({0,0,1,2,1,0,1,0})[j+1]
  line(32,31,36,31,'k')
  if j~=6 then p(34,32,'T') p(35,32,'n') end
  if j>=1 then
   rect(33,35,4,1+o,'n') line(34,36+o,36,36+o,'m')
   if o>0 then p(34,35,'t') end
  end
 end)
 layer('Grate • inward tooth and ash cord',function(f)
  if f<48 or f>=56 then return end
  local u=f-48
  stamp(31,26,{'......nrvn...','....nnvuan...','...nruurzvn..','...nvvarrvnn.','..nvrrnrvann.','.nuvn.nvvnn..','nzan.nrnvrn..','nnn.nrrnvan..','....nvn..nvn.','....nn...nn..'})
  if u==0 or u>=6 then
   stamp(29,32,{'.lt..','t.ltl','...ll'})
  else
   p(32-u,33+u//2,'a')
  end
 end)
 layer('Hand • belted glass, pass, copper key',function(f)
  if f<56 or f>=64 then return end
  if f<60 then
   stamp(29,26,{'..bcn..','..gm...','..tt...','.nlnn..','nuTttn.','nhcgun.','nggcbn.','nbcbmn.','.nmmn..'})
  else
   stamp(27,28,{'..ngccn...','.ngmnbcn..','.ngnnncn..','..nccbn...','...ncn....','...ngn....','...ngccn..','...nbnn...','...nbbn...'})
  end
  stamp(28,31,{'nlTtn','ntmln','.nmn.'})
 end)
 layer('Weft • articulate cuff and forearm',function(f)
  if f<64 or f>=72 then return end
  local j=f%8
  stamp(29,29,{'.nnnnn.','nvlllan','nltttln','ntlllvn','nvvlvrn','nnvrrnn','.nnnnn.'})
  if j%2==0 then p(31,31,'T') p(33,33,'l') end
 end)
 layer('Duty • cut-glass wick',function(f)
  if f<72 then return end
  local j=f%8
  stamp(29,28,{'nnmcmmn','nbgngbn','nghgghn','nchwhcn','nbghgbn','nmcgcmn','nnmbmnn','..nnn..'})
  p(31+math.floor(j/3),30+j%2,'w')
  line(32,29,32+j%2,28-j%3,'g')
 end)
 layer('Registration – wrist or temple',function() reg(32,32) end,true)
 for j,key in ipairs({'charcoal','spindle','tally','tap','exchange','question','tooth','pickup','cuff','wick'}) do tag(key,(j-1)*8,j*8-1,60) end
 save('acting')
end

-- Separate corrective plate for pivots, the loose snag and an exchange of hands.
if app.params.set=='stances' then
 local folder=app.fs.filePath(app.params.mara)
 local path=folder..'/../../characters/enemies/count/raker'
 local src=Image{fromFile=path..'.png'}
 local file=assert(io.open(path..'.points.json','rb'))
 local row=json.decode(file:read('*a')).frames file:close()
 local function index(f)
  if f<8 then return nil end
  if f<20 then return f-8 end
  return f
 end
 start(144,96,27)
 layer('Lot 47 – head leads, chin follows',function(f)
  if f>=8 then return end
  local styles={
   {'.nnkddkkn.','nkllldddkn','nccbmkkkkn','nbmkbmkddn','nbcmhcbmkn','ncbmcdcbkn','.gbbcbbkn.','.mcbbkkn..','..ndkdkn..'},
   {'.nnkddkkn.','nkllddddkn','nmbcccdkkn','nbddcmbmkn','ncnhbnhmkn','nbcgcbcbkn','.bmdbmbdn.','.mcccbmk..','..nkkdkn..'},
   {'.nnkddkkn.','nkldddlmdn','nmmccccmbn','nbmdgmbmkn','ngnbhbnckn','nbccbcbgkn','.mbmkmbmn.','.mbcccbk..','..ndmkkn..'},
   {'.nnkddkkn.','nkllddddkn','nkkdmcccbn','nkmmbmdmbn','nkbccbncgn','nkbmgcccbn','.ndcbdbgn.','..kmbccm..','..nkdkdn..'},
   {'.nnkddkn..','nklllddkn.','nddkkmccg.','nkkdmdmbn.','.kmbmcgnhn','.kdmbdccbn','..dmccbkgn','..nddbccm.','...ndkmdn.'}
  }
  local ix=({1,2,3,3,4,4,5,5})[f+1]
  stamp(67,44,styles[ix])
  if f==7 then p(74,48,'h') p(73,48,'n') p(75,48,'g') end
 end)
 layer('Grate tender – retained original gesture base',function(f)
  local n=index(f) if not n then return end
  local a=row[n+1]
  local clip=n<12 and a[12]+3 or 101
  for y=0,94 do for x=-41,clip do
   local c=src:getPixel(n%8*176+56+x,n//8*96+y)
   if C.rgbaA(c)>0 then p(42+x,y,c) end
  end end
 end)
 layer('Rake – draw through, turn edge-on, exchange',function(f)
  local n=index(f) if not n then return end
  local a=row[n+1]
  local x,y,u,v=42+a[10],88+a[11],42+a[12],88+a[13]
  local function hand(xx,yy,high)
   stamp(xx-3,yy-2,high and {'nnnnnnn','netttin','nljqqln','nqeqljn','nrjrjn.'} or {'nnnnnnn','nqttttn','nljljln','nqlejjn','.nrrnn.'})
  end
  if n<12 then
   local use=n<8
   local length=({30,21,15,9,8,10,14,26,17,7,9,26})[n+1]
   local lift=({2,1,-2,-3,-3,-2,0,2,-5,-12,-13,-9})[n+1]
   local tx,ty=u+length,v+lift
   beam(x-6,y-2,tx,ty,1,1,'n','d','c')
   line(x-6,y-2,tx,ty,'m')
   for j=1,3 do p(x-j*2,y-2,'c') end
   local span=use and 7 or ({5,2,3,5})[n-7]
   beam(tx,ty-span,tx,ty+span,1,1,'n','r','a')
   for j=-span,span,3 do
    line(tx-1,ty+j,tx-6,ty+j+2,'n') line(tx-1,ty+j-1,tx-5,ty+j+1,'u')
   end
   if use then
    local q=({0,.15,.43,1,1,.72,.25,0})[n+1]
    local hx,hy=u+q*(length-4),v+q*(lift-4)
    beam(u-4,v-2,hx,hy,1,1,'n','q','e')
    hand(hx,hy,n==4)
    local px=n>=4 and hx+1 or tx-5
    local py=n>=4 and hy+1 or ty-4
    if n<=5 then stamp(px,py,{'.tt.', 'tltl','..lt'}) end
   else hand(u,v,false) end
   hand(x,y,true)
  else
   local t=({0,.22,.39,.56,.72,.92,1})[n-19]
   local h=1-math.abs(t*2-1)
   local ux,uy=x+(u-x)*t,y+(v-y)*t-h*5
   local vx,vy=u+(x-u)*t,v+(y-v)*t+h*4
   beam(x,y,ux,uy,2,1,'o','j','q') beam(u,v,vx,vy,2,1,'o','r','v')
   hand(ux,uy,true) hand(vx,vy,false)
   p(ux,uy-2,'g')
   stamp(42+a[7],82+a[8],{'......nrvn...','....nnvuan...','...nruurzvn..','...nvvarrvnn.','..nvrrnrvann.','.nuvn.nvvnn..','nzan.nrnvrn..','nnn.nrrnvan..','....nvn..nvn.','....nn...nn..'})
  end
 end)
 layer('Guide – head, footing and support',function(f)
  if f<8 then reg(72,48) return end
  reg(42,88)
  local a=row[index(f)+1]
  reg(42+a[10],88+a[11]) reg(42+a[12],88+a[13])
 end,true)
 tag('turn',0,5,17) tag('glance',6,7,115) tag('lint',8,15,175) tag('measure',16,19,100) tag('exchange',20,26,115)
 save('stances')
end

-- Ropewalk, secondary plane. One eight-second deck circuit.
if app.params.set=='loader' then
 start(96,108,32)
 local function pose(f)
  local x=({34,34,35,36,37,38,39,39,38,37,35,32,29,26,23,21,21,21,21,21,22,22,22,22,22,22,24,26,29,31,33,34})[f+1]
  local load=({54,55,56,57,59,60,61,61,61,61,61,61,61,61,61,61,61,61,61,61,61,61,61,61,61,61,60,59,58,57,55,54})[f+1]
  local lift=({0,0,0,0,0,0,0,0,0,1,4,9,16,24,33,43,54,61,64,64,64,62,56,48,37,25,14,7,2,0,0,0})[f+1]
  local reach=({0,1,2,3,4,5,5,4,3,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0})[f+1]
  return x,load,90-lift,reach
 end
 layer('Narrow loading recess',function()
  for n=1,6 do
   arc(61,47,34-n,41-n,n%2==1 and 'o' or 's',math.pi,tau)
  end
  for _,x in ipairs({11,84}) do
   rect(x,43,7,52,'o') line(x+2,48,x+2,92,'r')
   rect(x-2,40,11,5,'s') line(x-2,40,x+8,40,'v')
  end
  rect(39,36,45,55,'o')
  for x=41,81,5 do line(x,37,x,90,'s') end
  for j=0,1 do
   rect(9,91+j*4,79,4,'n') line(10,91+j*4,85,91+j*4,'r')
   line(12,92+j*4,85,92+j*4,'s')
  end
  line(10,90,85,90,'v') line(49,90,72,90,'l')
 end)
 layer('Freight • folded uniforms and wagon',function(f)
  local x,w,h=pose(f)
  for u=-8,8,16 do
   line(w+u,0,w+u,h-13,'d') line(w+u+1,0,w+u+1,h-13,'l')
   for k=h-15,0,-6 do p(w+u,k,'c') end
   disk(w+u,h-2,2,2,'n') p(w+u,h-2,'l')
  end
  rect(w-13,h-5,26,3,'k') line(w-12,h-5,w+12,h-5,'b')
  rect(w-10,h-17,21,12,'n')
  for j=1,3 do
   local y=h-5-j*4
   rect(w-9+j%2,y+1,18,3,j==1 and 'j' or j==2 and 'r' or 'd')
   line(w-8,y+1,w+8,y+1,j==1 and 'q' or j==2 and 'H' or 'l')
   line(w-7,y+2,w-4,y+2,'r')
  end
  for u=-7,7,14 do line(w+u,h-18,w+u,h-4,'l') p(w+u,h-17,'t') end
  stamp(w-4,h-13,{'nnnnnnn','nllllln','nlmmmln','nltmtln','nnnnnnn'})
 end)
 layer('Feet • leave under the running hook',function(f)
  local x,w,h,r=pose(f)
  local back=({0,0,1,1,1,1,1,1,1,1,2,4,6,4,2,0,0,0,0,0,0,0,0,0,0,1,3,5,5,4,2,1})[f+1]
  local rear=math.min(32,math.max(15,x-6-back))
  local lead=math.min(44,math.max(26,x+5+back))
  local dy=(f==10 or f==11 or f==29) and 2 or 0
  local dy2=(f==13 or f==14 or f==26 or f==27) and 3 or 0
  beam(x-2,77,rear,88-dy,2,1,'n','s','v')
  beam(x+2,77,lead,88-dy2,2,1,'n','r','a')
  line(rear-1,89-dy,rear+4,89-dy,'n')
  line(lead-1,89-dy2,lead+4,89-dy2,'n')
  p(lead+2,88-dy2,'l') p(rear+1,88-dy,'r')
 end)
 layer('Shoulder yoke • observe the rising load',function(f)
  local x,w,h,r=pose(f)
  local up=(f>=13 and f<=24) and 1 or 0
  local y=64+round(r*.4)-up
  local head=x+2+round(r*.55)
  beam(x,77,head-2,y+1,4,3,'o','j','q')
  line(x-2,76,head+2,y+3,'l') line(x-1,76,head+3,y+3,'d')
  line(x-4,75,x+4,75,'d')
  stamp(head-4,y-9,{'..nnnnnn.','.nrbblbn.','nmdmlmmn.','nmlttllln','njjllnlbn','nrrllmln.','.nrdlln..','..nnrnn..'})
  if up==1 then p(head+2,y-6,'t') p(head+3,y-6,'n') end
  local contact=(f<=8 or f>=30)
  local hand=contact and w-11 or x+6
  local hy=contact and 76 or (f==9 and 72 or 78)
  local elbow=x+4+r
  beam(head-3,y+3,elbow,72,2,1,'o','r','v')
  beam(elbow,72,hand,hy,1,1,'n','j','q')
  rect(hand-1,hy-1,3,2,'l') p(hand+1,hy-1,'t')
 end)
 layer('Fixed lintel • rigging stop',function()
  rect(38,32,52,6,'n') rect(39,33,50,3,'r')
  line(39,33,88,33,'v') line(47,35,77,35,'s')
  for _,x in ipairs({40,80}) do bolt(x,35,false) end
  line(41,40,50,40,'r') line(72,40,81,40,'r')
 end)
 layer('Guide • deck toe and travelling hook',function(f)
  local x,w,h=pose(f)
  reg(x,90) reg(w,h)
 end,true)
 tag('load',0,7,250) tag('clear',8,15,250) tag('observe',16,23,250) tag('return',24,31,250)
 save('sky_load')
end
