-- 16 courses x 7 ranks. Every 64×64 cell has two pixels of margin.
-- Origin at (32,60) except decks, whose actual walking lip is (32,44).
dofile(app.params.root.."/tools/aseprite/veyr/print_bed.lua")
start("carving",1024,448,{"Mortar and cuts","Vaults and circulation","Forged fittings","Carpentry","Load train","Casting line","Beyond the wall","Surface memory"})
local function cell(j,id)
 origin((id-1)*64,(j-1)*64)
 bed(j)
 guides(32,j==2 and id>=10 and 44 or 60,0,-48)
end
local function crack(x,y)
 trail(k,{x,y,x+5,y+6,x+2,y+12,x+6,y+16,x+3,y+23,x+6,y+31,x+8,y+32,x+7,y+40})
 trail(s[7],{x+4,y+14,x+7,y+17,x+5,y+23})
 trail(s[2],{x+5,y+16,x+15,y+19,x+16,y+22,x+21,y+22})
end
local function course(x,y,dx,dy,n)
 for j=0,3 do
  local w=j%2==1 and math.floor(dx*.33) or math.floor(dx*.64)
  local m=y+j*dy
  rock(x,m,w,dy,3+(n+j)%2,n+j)
  rock(x+w,m,dx-w,dy,4+(n+2*j)%2,n+j*3)
 end
end
local function plaster(x,y,dx,dy)
 for i=0,dx-1 do
  local d=dy-i+math.floor(math.sin(i*.7)*4)
  if d>=2 then
   box(x+i,y,1,d,s[6]);p(x+i,y+d-1,s[8]);p(x+i,y+d,s[3]);p(x+i,y+d-2,s[7])
   if i>4 and i<dx/2 then p(x+i,y+math.floor(d*.6),s[5]) end
  end
 end
end
for id=1,16 do
 cell(1,id)
 if id==1 then course(4,4,56,14,3)
 elseif id==2 then
  course(4,8,56,10,4)
  rock(4,47,56,13,4,3)
  box(4,48,55,3,s[6]);box(4,52,55,2,s[3])
 elseif id==3 then
  course(4,4,56,14,1)
  for j=1,6 do
   local y=4+j*7
   rock(22+j%2*4,y,14,7,5,j)
   rock(36+j%2*4,y,10,7,4,j)
  end
 elseif id==4 or id==5 then
  for j=0,3 do
   rock(5,j*14+4,34,14,id==4 and 5 or 3,j)
   rock(39,j*14+4,20,14,id==4 and 3 or 5,j)
   line(39,4+j*14,59,6+j*14,s[3])
   line(40,6+j*14,58,8+j*14,s[5])
  end
  box(38,4,1,56,id==4 and s[7] or k)
 elseif id==6 then
  for j=0,3 do
   local w=21+j%2*10
   rock(44-w,j*14+4,w,14,6,j);rock(44,j*14+4,10,14,4,j)
  end
 elseif id==7 or id==8 then
  course(4,4,56,14,id)
  if id==8 then
   arch(32,30,15,16,8,s)
   for _,x in ipairs{12,46} do metal(x,30,7,29);rock(x-2,30,11,7,4,id) end
  else
   course(16,13,32,11,9);box(16,13,32,44,shade)
   line(15,12,15,55,k);line(14,13,14,56,s[6]);line(49,12,49,56,s[7])
   rock(13,54,38,6,5,id)
  end
 elseif id==9 or id==10 then
  for j=0,3 do
   local d=id==10 and 15 or 13+j*4
   rock(32-d,4+j*14,2*d,14,5,j)
   box(32+d-7,5+j*14,6,13,s[3]);box(32+d-9,5+j*14,1,12,s[6])
   box(32-d+2,5+j*14,2,11,s[6])
  end
  if id==9 then
   rock(5,45,54,7,6,3)
   for j=1,10 do p(6+j*4,58-j%3,s[8]) end
  end
 elseif id==11 then
  course(4,4,56,14,4)
  for y=14,52 do
   local t=math.floor(3*math.sin(.46*y))
   local d=18-math.floor(math.abs(33-y)*.6)
   box(33-d+t,y,d*2,1,k);box(36-d+t,y,d+2,1,s[6]);p(32-d+t,y,s[7])
  end
  for j=1,9 do rock(14+j*4,45+j%3*3,8,6,3+j%3,j) end
 elseif id==12 then
  course(4,4,56,14,3);bez(15,17,33,29,s,3);box(21,22,25,22,k)
  trail(w[6],{19,40,23,33,24,36,31,31,22,42});line(23,41,35,37,w[5])
 elseif id==13 then course(4,4,56,14,1);bed(8);crack(22,6)
 elseif id==14 then course(4,4,56,14,2);bed(8);plaster(5,5,44,46);crack(13,7)
 elseif id==15 then
  course(4,4,56,14,1)
  for j=0,28 do
   local t=math.floor(4*math.sin(j*.6))
   box(27-j//3+t,8+j,10+2*(j//3),1,mist)
  end
  rock(13,36,37,17,3,4)
  for x=16,47,5 do metal(x,39,4,11) end
 else
  course(4,4,56,14,7)
  bed(8)
  box(31,5,1,49,s[7]);box(32,5,1,49,s[1]);ring(32,55,2,2,k)
  for y=12,46,9 do box(29,y,7,1,s[5]) end
 end
end
for id=1,16 do
 cell(2,id)
 if id==1 then
  for j=1,5 do rock(11+j*3,5+j*8,42-j*6,10,6-j%2,j) end
  metal(11,10,42,5)
 elseif id==2 then
  for j=0,18 do
   local c=j==0 and k or j==3 and s[7] or j==8 and s[2] or j==17 and s[6] or s[4]
   oval_arc(56,58,52-j,50-j,math.pi,4.65,c)
  end
  for j=0,4 do
   local z=math.pi+j*.34
   line(56+52*math.cos(z),58+50*math.sin(z),56+34*math.cos(z),58+32*math.sin(z),s[2])
  end
 elseif id==3 then arch(32,42,17,24,10,s);diamond(32,12,7,s)
 elseif id==4 then
  arch(32,43,17,26,10,s)
  for j=0,22 do box(23+j//4,9+j,18-j//2,1,j==1 and s[7] or j==20 and k or s[5]) end
  diamond(32,20,5,b)
 elseif id==5 then
  for j=0,2 do
   oval_arc(32,44,26-j*6,30-j*6,math.pi,math.pi*2,s[7-j])
   oval_arc(32,44,25-j*6,29-j*6,math.pi,math.pi*2,k)
   box(6+j*6,44,2,15,s[5-j]);box(57-j*6,44,2,15,s[5-j])
  end
 elseif id==6 then
  for _,v in ipairs{-1,1} do
   for j=-3,3 do line(7,32+j-v*24,57,32+j+v*24,s[j==0 and 7 or 4]) end
  end
  oval(32,32,14,14,s[3]);ring(32,32,12,12,s[6]);diamond(32,32,10,s);diamond(32,32,6,b)
 elseif id==7 or id==8 then
  for j=-2,2 do
   local x=28+j*6
   metal(x,4,8,56)
   if id==8 then
    oval_arc(x+2,25+math.abs(j)*4,4,14,2,5.9,s[7]);pin(x+1,29+math.abs(j)*4,b)
   end
  end
  if id==8 then rock(9,5,46,11,5,id);metal(11,14,42,5);metal(15,42,34,6) end
 elseif id==9 then
  for j=0,3 do rock(7,4+j*14,21,14,5,j);rock(28,4+j*14,12,14,3,j) end
  box(40,6,3,54,k);box(43,7,2,53,warm)
 elseif id==11 then
  for j=0,11 do
   box(4,32+j,56,1,s[j<5 and 4 or 5]);p(19-j//2,32+j,k);p(43+j//2,32+j,k)
  end
 else
  local n=id==13 and 53 or 56
  if id==15 then rock(5,18,15,25,5,id);metal(3,16,19,6) end
  rock(4,44,n,8,5,id);box(4,44,n-1,1,s[8]);box(14,44,21,1,s[6]);box(22,45,10,1,s[7])
  for x=8,49,14 do box(x+id%3,46,5,1,s[6]) end
  if id==12 then rock(9,52,44,5,4,4);box(14,57,26,3,k)
  elseif id==13 then
   for x=13,45,11 do box(x,48,4,2,s[4]) end
   box(21,44,14,1,s[8])
  elseif id==14 then metal(42,43,16,7,s);pin(47,46,b)
  elseif id==16 then stud(4,36,56,7)
  else box(4,51,n-1,1,k) end
 end
end
for id=1,16 do
 cell(3,id)
 if id==1 or id==2 or id==10 then
  for x=8,55,9 do
   metal(x,id==2 and 31 or 5,4+x%2,id==2 and 23 or 48)
   metal(x-1,45,7,8,b)
   if id==10 then trail(s[6],{x,50,x+2,58,x+5,50}) end
  end
  stud(6,46,52,7)
  if id==1 then stud(6,12,52,6) end
 elseif id==3 then stud(5,26,54,8);pin(23,29,b);pin(40,30,b)
 elseif id==4 then
  for y=9,54 do for x=9,54 do if (x+y)%7==0 or (x-y)%7==0 then p(x,y,s[5]) end end end
  for j=0,3 do box(7+j*15,7,3,49,k);box(7,7+j*15,49,3,k) end
 elseif id==5 then
  metal(26,6,9,52);metal(32,6,5,52);strap(28,15,12,1);strap(28,45,12,1);lock(33,32,false)
 elseif id==6 then metal(19,17,8,32,b);strap(23,28,28,1)
 elseif id==7 then
  metal(9,26,42,10,b);metal(18,22,6,18);metal(40,22,6,18);pin(30,28,b)
 elseif id==8 then
  diamond(32,32,13,s);tooth(32,19);lock(32,32,true)
 elseif id==9 then
  bez(10,18,44,26,s,4);box(13,22,38,18,k)
  for x=14,50,6 do metal(x,22,3,18) end
  stud(14,23,34,12);pin(32,32,b)
 elseif id==11 then
  metal(24,4,15,56);box(28,6,5,54,k);box(33,11,1,37,b[5]);box(35,21,1,14,s[8])
 elseif id==12 then
  metal(43,28,6,13);metal(38,37,16,5)
  for j=0,5 do line(14,23+j,44,30+j,j==0 and s[7] or s[4]) end
  oval(15,25,7,7,b[5]);ring(15,25,7,7,b[7]);pin(32,30,b)
 elseif id==13 then
  metal(22,25,18,12);oval(30,31,4,4,k);metal(37,21,6,17,b);ring(40,17,4,4,b[7])
 elseif id==14 then
  metal(23,24,19,5);metal(23,39,19,5)
  for j=0,3 do oval_arc(24,34,7+j,6+j,math.pi/2,math.pi*1.5,s[4+j]) end
 else
  metal(6,12,38,6)
  metal(20,15,6,42);stud(16,50,14,8)
  if id==15 then
   metal(42,13,6,43);stud(38,50,14,8);metal(6,29,38,5)
  else
   for j=0,3 do line(42,12+j,52,7+j,s[4+j]) end
   trail(s[5],{26,29,38,29,44,34,52,31})
  end
 end
end
local function brace(x,y,u,v,d)
 for j=0,d do line(x,y+j,u,v+j,j==0 and w[7] or j==2 and w[5] or j==d and k or w[4]) end
 pin(x,y+d//2,b);pin(u,v+d//2,b)
end
for id=1,16 do
 cell(4,id)
 if id==1 then beam(4,22,56,15)
 elseif id==2 then beam(23,4,17,56)
 elseif id==3 then
  beam(24,5,15,54);beam(5,12,52,14);bez(26,14,11,9,w,3);pin(30,19,b)
 elseif id==4 then
  beam(5,4,10,56);beam(5,5,54,11);brace(13,44,47,11,10)
 elseif id==5 then
  beam(4,23,56,14);trail(k,{19,23,25,30,37,30,43,36});pin(23,33,b);pin(41,26,b)
 elseif id==6 or id==8 then
  for j=0,2 do
   local y=32+j*5
   beam(4,y,56,7);p(10,y+2,s[7]);p(54,y+2,s[7])
  end
  if id==6 then metal(6,32,6,17);metal(52,32,6,17);pin(9,42,b);pin(55,42,b) end
 elseif id==7 then
  brace(11,14,31,45,7);brace(31,45,53,14,7)
  beam(4,10,56,9);metal(7,15,51,5);metal(28,20,7,36);pin(31,49,b)
 elseif id==9 then beam(26,4,9,56);metal(24,16,13,6);metal(24,48,13,6)
 elseif id==10 or id==11 then
  for _,x in ipairs{17,40} do
   beam(x,6,7,52);if id==11 then metal(x-2,4,11,12,b);pin(x+3,10,s) end
  end
  for y=id==11 and 25 or 11,55,10 do beam(19,y,26,5) end
 elseif id==12 then
  brace(8,49,54,5,8)
  for j=0,5 do beam(4+j*9,46-j*8,11,5) end
 elseif id==13 then
  for _,x in ipairs{7,49} do beam(x,16,7,42);metal(x-1,17,9,5) end
  for j=0,2 do for x=10,52 do p(x,20+j+7*math.sin((x-10)*math.pi/42),a[4+(j+x)%3]) end end
 elseif id==14 then
  brace(8,39,55,18,11)
  for j=0,4 do metal(12+j*9,36-j*4,6,8) end
  sheave(11,46,7,b,6)
 elseif id==15 then
  beam(18,21,27,24);metal(27,20,8,18,b);stud(15,16,33,7)
  for y=27,34,3 do line(22,y,40,y-2,a[6]) end
 else
  for j=0,8 do line(20+j,18,7+j,55,w[4+j%3]);line(35+j,18,48+j,55,w[3+j%3]) end
  beam(4,11,56,11);beam(15,39,34,7);pin(22,18,b);pin(39,18,b)
 end
end
for id=1,16 do
 cell(5,id)
 if id==1 then chain(32,7,9,b)
 elseif id==2 then
  for j=0,10 do
   local x=7+j*5;local y=22+12*math.sin(math.pi*j/10)
   ring(x,y,3,2,b[5]);line(x-1,y-2,x+2,y-2,b[7])
  end
 elseif id==3 then
  for y=4,59 do
   for j=0,4 do p(30+j,y,a[3+(j+y)%4]) end
   p(34,y,a[3])
  end
 elseif id==4 then sheave(32,32,23,b,8)
 elseif id==5 then
  metal(24,6,16,52);sheave(32,18,12,b,6);sheave(32,45,12,s,6)
 elseif id==6 then
  beam(12,17,40,28);metal(8,10,10,44);metal(46,10,10,44)
  for x=19,44,3 do line(x,16,x-2,46,a[5]);line(x+1,16,x-1,46,a[3]) end
 elseif id==7 then
  stud(15,20,34,25);oval(32,32,10,10,s[3]);ring(32,32,9,9,s[6]);diamond(32,32,7,b)
 elseif id==8 then
  for j=1,18 do
   local n=j*math.pi/9
   line(32+20*math.cos(n),32+20*math.sin(n),32+25*math.cos(n+.08),32+25*math.sin(n+.08),b[7])
   line(32+25*math.cos(n+.08),32+25*math.sin(n+.08),32+20*math.cos(n+.26),32+20*math.sin(n+.26),b[5])
  end
  sheave(32,32,21,b,12)
 elseif id==9 then
  brace(14,32,44,16,7)
  diamond(16,34,8,s);trail(s[7],{42,18,48,18,47,31,44,24,40,21});pin(43,22,b)
 elseif id==10 then
  sheave(32,32,16,s,10)
  for j=17,21 do oval_arc(32,32,j,j,.1,5.9,b[3+j%4]) end
  stud(46,22,13,7,b)
 elseif id==11 then
  oval_arc(16,48,36,36,-1.6,0,b[6])
  for j=0,7 do
   local q=-j*.22
   line(16+34*math.cos(q),48+34*math.sin(q),16+39*math.cos(q),48+39*math.sin(q),b[7])
  end
  brace(16,44,42,13,5);diamond(16,48,6,s);oval(42,15,5,5,b[6])
 elseif id==12 then
  ring(32,9,5,5,b[6]);bez(16,13,32,44,s,4);stud(13,15,38,7);stud(13,48,38,7)
  for j=1,3 do box(20+j*5,26,2,17,b[5]);box(21+j*5,26,1,17,b[7]) end
 elseif id==13 then
  metal(20,4,24,56);box(26,5,11,55,k);box(30,6,4,54,s[3])
  for y=9,57,6 do box(21,y,y%4==1 and 5 or 3,1,b[7]) end
 elseif id==14 then
  ring(32,12,6,6,b[7]);metal(27,16,10,19,b)
  for j=0,5 do oval_arc(36,39,10+j,11+j,-.45,4.45,b[3+j%4]) end
  line(44,33,46,27,b[8]);pin(32,19,b)
 elseif id==15 then
  brace(9,29,32,11,7);brace(32,11,55,29,7);stud(6,27,53,9)
  for _,x in ipairs{10,49} do metal(x,33,5,18,b);pin(x+2,43,b) end
 else
  stud(8,37,48,15);metal(21,17,22,23);stud(15,14,34,9,b);pin(32,29,s)
 end
end
for id=1,16 do
 cell(6,id)
 if id==1 or id==7 or id==15 then
  bez(4,36,56,19,s,3)
  for j=0,24 do
   local x=9+((j*17)%45);local y=41-j%5*3
   local t=id==7 and s or f
   oval(x,y,4,3,t[2]);line(x-3,y-2,x,y-3,t[3+j%3]);p(x,y-2,t[4+j%3])
  end
  if id~=1 then
   beam(4,38,56,14)
   for x=7,48,20 do metal(x,35,7,19) end
  end
 elseif id==2 then
  for j=0,13 do
   oval_arc(46,41,15+j,15+j,math.pi,math.pi*1.5,s[3+j%4]);box(18+j,40,1,16,s[3+j%4])
  end
  metal(44,10,8,20,b);metal(14,44,22,8,b)
 elseif id==3 then
  for y=15,46 do box(15,y,36-(y%6),1,w[2+y%6]) end
  beam(10,11,45,7);beam(10,45,45,7);metal(5,26,12,10,b)
 elseif id==4 then
  brace(9,36,53,16,6);metal(18,18,7,28);pin(21,34,b);pin(48,21,b);chain(53,24,5)
 elseif id==5 or id==6 or id==11 or id==16 then
  bez(7,11,50,42,s,3);box(11,15,42,34,k)
  for j=0,7 do
   if id==16 then metal(11,16+j*4,42,3)
   else metal(12+j*5,15,3,34) end
  end
  if id==5 then
   for j=0,4 do beam(11,16+j*6,42,6) end
  elseif id==6 then
   for y=16,46,4 do box(11,y,42,1,s[5]);p(19+y%9,y+1,f[6]) end
  elseif id==11 then stud(7,22,50,7);stud(7,43,50,7) end
 elseif id==8 then
  brace(8,11,55,39,14);brace(8,23,55,52,5)
  for j=0,5 do line(13+j*7,15+j*4,11+j*7,24+j*4,s[5]) end
 elseif id==9 then
  rock(4,27,56,15,5,1)
  for x=5,58 do box(x,34+x%4,1,6-x%4,s[2]);p(x,41,f[2+(x%4)]) end
  stud(9,19,46,9)
 elseif id==10 then
  oval(32,42,25,6,s[3]);oval(32,33,18,8,b[3]);box(19,17,27,17,w[4]);oval(32,17,13,5,s[6]);oval(32,17,9,4,s[2])
  for j=0,2 do oval_arc(32,20+j*8,15+j*3,4,0,3.14,b[6]) end
 elseif id==12 then
  metal(5,21,54,22)
  for x=8,52,7 do metal(x,17,6,30,b) end
 elseif id==13 then
  metal(21,4,18,56);box(25,7,4,48,k);box(25,8,2,25,b[6])
  for y=8,55,5 do box(31,y,y%2==0 and 7 or 4,1,s[8]) end
  diamond(27,34,5,b)
 else
  for j=0,48 do
   local w=math.floor(8+j*.27)
   local q=32+math.floor(math.sin(j*.3)*3)
   box(q-w,7+j,w*2,1,color("100d18",50+j*3))
   box(q-w//2,j+6,w,1,color("0d0b18",90+j*3))
  end
 end
end
for id=1,16 do
 cell(7,id)
 if id==1 then
  box(4,23,56,37,s[3])
  for x=4,54,12 do box(x,16,7,10,s[3]);box(x,16,7,1,s[7]);box(x,33,3,14,s[2]) end
  box(4,28,56,1,s[6]);box(4,31,56,1,s[2]);box(22,10,13,49,s[4]);box(22,10,13,2,s[6]);box(26,16,2,10,k)
 elseif id==2 then
  for j=0,38 do
   local n=j//2;box(32-n,9+j,2*n+1,1,s[3]);p(32-n,9+j,s[6]);p(32+n,9+j,k)
  end
  box(14,47,37,13,s[4]);box(32,4,1,11,b[5]);box(29,7,7,1,b[5])
  for x=18,45,8 do box(x,51,2,8,b[4]);p(x,52,b[6]) end
 elseif id==3 or id==5 then
  box(4,4,56,56,s[3])
  local d=id==3 and 14 or 28
  for x=4,59,d do
   for y=4,59,28 do
    local u=x+d//2
    arch(u,y+11,d//2-4,6,3,s);box(x+2,y+11,d-4,14,s[2])
    for j=x+3,x+d-5,4 do box(j,y+13,2,11,s[4]) end
    if id==5 then box(u-4,y+10,8,13,s[6]);box(u-1,y+8,2,15,s[3]) end
    box(x,y+25,d,2,s[6])
   end
  end
 elseif id==4 then
  box(4,43,56,6,s[3]);box(4,41,56,2,s[6])
  box(4,23,56,1,s[5]);box(4,28,56,1,s[3])
  for x=7,57,14 do box(x,23,2,19,s[3]);line(x,49,x+7,58,s[3]) end
 elseif id==6 then
  for j=0,10 do oval_arc(31,50,27-j,31-j,math.pi,2*math.pi,shade) end
 elseif id==7 then
  for x=4,59 do
   local y=math.floor(17+12*math.sin(math.pi*(x-4)/55))
   p(x,y,k);p(x,y+1,s[6]);p(x,y+9,s[3]);if x%9==0 then box(x,y,1,10,s[3]) end
  end
 elseif id==8 then
  chain(32,7,3);box(16,21,32,32,s[3])
  for x=19,45,5 do box(x,25,2,23,s[5]) end
  box(16,21,32,2,s[5]);box(18,52,29,2,s[6])
 elseif id==9 then
  box(18,9,28,51,k);box(21,13,22,45,s[5])
  for x=23,41,6 do box(x,14,3,41,s[8]);box(x,15,1,40,s[10]) end
  metal(19,34,26,5)
 elseif id==10 then
  metal(9,14,5,32);stud(12,15,34,6,b)
  oval_arc(41,43,27,22,math.pi,math.pi*1.5,b[5])
  chain(41,23,3);lamp(41,46)
 elseif id==11 then
  arch(32,34,12,18,6,s);box(20,33,24,16,k)
  for j=0,2 do
   local x=25+j*6;local y=32+j%2*6
   box(x,y,4,50-y,a[6]);oval(x+2,y-5,1,4,f[6]);p(x+2,y-6,f[8])
  end
  rock(15,49,34,8,5,4)
 elseif id==12 then
  for j=-2,2 do metal(26+j*8,4,12,56) end
  box(9,4,45,56,shade);box(9,4,45,56,ink)
 elseif id==13 then
  chain(29,6,8);chain(38,8,5,b);sheave(33,40,12,s,8)
 elseif id==14 then oval(32,44,27,4,shade);oval(32,44,16,2,ink)
 elseif id==15 then
  for j=0,13 do box(19-j,32+j,26+j*2,1,color("f7b86c",55-j*3)) end
 else
  for x=9,53,8 do box(x-3,8,5,49,color("e3ca9f",38));box(x,11,1,38,mist) end
 end
end
-- Last carving pass. Lead the eye to contact wear rather than to the seam.
cell(1,2);bed(8);trail(s[3],{18,14,22,16,21,21,27,23,30,28});box(24,21,4,1,s[6])
cell(1,6);bed(8);trail(s[3],{39,34,39,42,42,44,41,50});p(41,43,s[6])
cell(1,8);bed(8);diamond(32,12,3,s);box(24,35,14,1,s[3]);box(24,36,5,1,s[6])
cell(1,9);bed(8);line(12,51,31,51,s[7]);box(32,51,6,1,s[3]);box(32,52,3,1,s[4])
cell(1,11);bed(8)
for _,xy in ipairs{{31,17},{38,26},{24,25},{34,42},{43,36}} do
 local x,y=xy[1],xy[2];trail(s[7],{x-3,y,x,y-2,x+3,y});p(x-1,y+1,s[4])
end
cell(2,1);bed(8);diamond(32,30,6,s);diamond(32,30,3,b)
cell(2,6);bed(8);line(25,32,29,32,s[8]);p(27,33,s[7])
cell(2,12);bed(8);pin(17,48,b);pin(44,48,b)
cell(3,2);bed(8);box(26,47,11,1,s[8]);p(29,48,s[7]);p(44,48,s[6])
cell(3,4);bed(8);diamond(30,30,5,s)
cell(3,9);bed(8);box(22,24,7,1,s[8]);p(32,29,b[9])
cell(4,2);bed(8);trail(w[2],{31,45,31,38,30,35,31,30,33,27});line(30,38,30,45,w[6])
cell(4,3);bed(8);box(20,15,3,1,w[7]);pin(13,19,b);pin(43,19,b)
cell(4,16);bed(8);line(15,45,32,45,w[6]);pin(21,42,s);pin(41,42,s)
cell(5,4);bed(8)
for j=0,7 do local t=j*math.pi*.25;pin(32+19*math.cos(t),32+19*math.sin(t),b) end
cell(5,10);bed(8);box(25,11,13,1,b[7]);diamond(32,51,3,b)
cell(6,3);bed(8);stud(29,13,19,5);stud(29,45,19,5)
cell(6,9);bed(8);trail(k,{21,29,23,34,29,35,31,39});box(36,33,7,1,s[3])
cell(6,10);bed(8);ring(32,32,5,5,b[5]);pin(32,32,b);box(20,19,4,1,b[8])
cell(6,11);bed(8);lock(41,29,true)
cell(7,2);bed(8);line(16,45,48,45,b[5]);box(26,30,13,4,s[4]);p(32,28,b[6])
cell(7,3);bed(8);box(25,19,1,7,b[6]);p(25,21,b[8]);box(12,50,1,3,b[5])
cell(7,9);bed(8);box(36,19,1,10,b[9]);box(42,29,1,5,b[7]);box(19,51,1,7,s[6])
save("carving")
