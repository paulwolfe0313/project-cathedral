-- 12 named rooms × four detail beds. 96 by 64, datum (48,60).
-- Restrict saturation to the working faces of the metal and the two labels.
dofile(app.params.root.."/tools/aseprite/veyr/print_bed.lua")
start("traces",1152,256,{"Bedding and apertures","Trade materials","Furniture and castings","Stories and returns","Fine wear"})
local function part(x,y)
 origin((x-1)*96,(y-1)*64);bed(y);guides(48,60,0,-28)
end
local function tally(x,y,m)
 for j=1,4 do line(x+j*3,y,x+j*3-2,y+7,m) end
 line(x-1,y+5,x+14,y+1,m)
end
local function number(x,y,c)
 -- XLVII
 for j=0,6 do p(x+math.floor(j*.67),y+j,c);p(x+4-math.floor(j*.67),y+j,c) end
 box(x+7,y,1,7,c);box(x+7,y+6,4,1,c)
 line(x+11,y,x+13,y+6,c);line(x+15,y,x+13,y+6,c)
 box(x+18,y,1,7,c);box(x+21,y,1,7,c)
end
local function desk(v)
 for _,x in ipairs{15,68} do beam(x,38,9,22);metal(x-1,52,11,6) end
 beam(8,31,80,12);beam(22,45,46,5);pin(19,39,b);pin(73,39,b)
 if v then
  for j=0,7 do line(13,23+j,83,15+j,w[7-j//2]);line(13,23+j,83,15+j,w[7-j//2]) end
  box(18,29,62,2,w[3]);paper(23,11,32,16,-.1)
  book(59,19,21,5);book(61,14,21,5);book(60,10,18,5)
 else
  book(15,24,22,6);book(18,18,21,6);paper(39,19,21,12,.07)
  oval(70,26,5,4,s[3]);line(70,26,78,12,a[6]);line(71,26,79,13,a[5])
 end
end
local function horn(x,y)
 for j=0,6 do
  local c=b[3+j%4]
  box(x+j,y+16,1,16,c);oval_arc(x+18,y+17,18-j,17-j,math.pi,4.72,c)
 end
 for j=0,8 do box(x+18+j,y+2-j//2,1,4+j,b[5+j%2]) end
 oval(x+27,y+3,4,9,b[6]);oval(x+28,y+3,3,7,k);oval_arc(x+27,y+3,4,9,2.6,4.8,b[8])
 metal(x-2,y+19,11,6,b)
end
local function crest(x,y)
 diamond(x,y,13,s);tooth(x,y-8)
 line(x-10,y,x+10,y,b[7]);box(x,y-4,1,13,b[7])
 for _,j in ipairs{-6,6} do
  line(x+j,y,x+j-3,y+4,b[5]);line(x+j,y,x+j+3,y+4,b[5]);line(x+j-3,y+4,x+j+3,y+4,b[7])
 end
end
-- Lot 47. Pressed straw follows a low curve cut by bare heels.
part(1,1)
oval(45,56,40,3,k)
for j=9,82 do
 local n=math.floor(5*math.sin((j-8)*.045))
 local y=39+n+math.floor(math.sin(j*.36))
 box(j,y,1,55-y,a[3+math.floor(j/14)%2])
 p(j,y,a[5]);p(j,y+2,a[4]);p(j,y+4+j%4,a[3])
end
for j=1,19 do
 local x=11+j*3;local y=50+math.floor(4*math.sin(j*.55))
 line(x,y,x+7,y+j%5-2,a[4+j%2])
end
beam(9,53,71,4);rag(9,37,24,15,s,3);rag(65,43,13,13,a,5)
part(1,2)
beam(24,50,49,7);oval(50,49,11,2,k);ring(51,49,9,2,a[4]);oval(38,46,6,3,s[4])
ring(45,42,4,5,s[6]);metal(32,34,12,14);oval(38,35,6,2,s[8]);oval(38,35,5,1,k)
line(35,39,35,46,s[7]);line(40,39,40,42,s[3]);p(33,44,s[9])
part(1,3)
for j=0,7 do line(10+j,56+j%3,52+j,52+j%3,j%2==0 and a[4] or s[5]) end
oval_arc(37,52,6,3,.1,2.5,a[5]);oval_arc(63,55,8,3,.5,2.95,a[5]);p(72,56,a[6])
part(1,4)
for j=0,4 do line(30,51+j,52,47+j,w[6-j%3]) end
trail(a[6],{50,47,57,46,51,50,56,50,52,53});tally(32,45,b[3])
-- Mara. Cloth tied high at the end, low on the other side. One knot undone.
part(2,1)
for j=0,20 do
 local y=9+j//4;local n=31+math.floor(4*math.sin(.23*j))+j//4
 box(33+j,y,1,n,r[2+math.floor((1+math.sin(j*.87))*1.5)])
 p(33+j,y+n,r[5]);p(33+j,y+n-2,r[4])
end
rag(36,39,6,17,a,2);diamond(40,38,5,b);rag(48,31,6,19,r,6);metal(30,7,28,5)
part(2,2)
for j=0,3 do
 local y=14+j*10
 line(33,y,59,y-5,a[4]);line(36,y+1,55,y-3,a[6]);line(44,y-4,46,y+1,r[5])
 for i=0,2 do line(48+i*3,y-5,50+i*3,y-1,r[5]) end
end
line(38,44,36,55,a[6])
part(2,3)
beam(22,51,56,7);rag(28,42,21,12,a);line(35,46,48,35,s[10]);p(47,37,s[9])
oval(58,48,9,4,w[6]);line(55,45,59,44,a[6]);oval(68,47,4,4,w[7]);line(63,44,63,51,k)
box(36,47,8,2,r[4]);line(41,46,40,49,r[5])
part(2,4);horn(35,23)
-- Linen. Low cradle and a worn, cloth-lined amber seat.
part(3,1);beam(25,54,44,5);for _,x in ipairs{31,60} do
 metal(x,42,6,14,b);box(x+1,42,4,5,k);pin(x+3,52,b)
end
part(3,2);arch(48,36,12,12,6,s);box(36,36,24,20,k);rock(31,52,35,7,6,2)
rag(40,49,16,7,a);line(37,36,37,48,b[5]);line(60,35,60,47,s[6])
part(3,3);desk(false)
for j=0,2 do
 rag(29+j*12,26,15,11+j*3,j==2 and r or a,j)
 pin(34+j*12,28,b)
end
rock(52,48,32,10,5,3);line(55,48,68,48,s[8]);line(77,49,82,52,k)
part(3,4)
beam(13,52,70,7);rag(19,35,19,19,a,5);box(39,44,28,8,k);rock(42,49,20,4,6,3)
for j=0,2 do line(23+j*3,37,22+j*3,48,a[7]) end
-- Gallery and bridge
part(4,1);desk(false);tally(27,33,a[6]);tally(45,33,a[5]);rag(55,37,6,12,r)
part(4,2)
bez(19,7,58,49,w,3);stud(19,5,58,8)
for j=0,2 do
 local x=24+16*j
 metal(x,16,12,12,b);box(x+5,22,2,10,b[7])
 if j~=1 then paper(x+2,30,10,17,.1);pin(x+5,32,b) end
end
part(4,3)
bez(16,9,64,44,s,4);box(20,13,56,35,r[2]);box(47,15,1,32,r[4])
for j=0,2 do tally(23,16+j*10,a[5]);tally(52,16+j*10,a[5]) end
part(4,4)
stud(23,43,53,12);beam(26,36,47,10)
for j=0,4 do
 local x=27+j*9;paper(x,28+j%2*2,9,12,.23);p(x+4,29,s[6])
end
oval(48,40,6,6,r[4]);ring(48,40,5,5,b[6]);pin(48,40,b)
part(5,1)
rock(22,16,53,39,5,4);bez(25,20,46,32,s,4);number(38,32,a[7])
trail(k,{59,54,54,49,57,45,53,40});line(56,49,61,52,s[7]);pin(28,24,b);pin(68,24,b)
part(5,2)
bez(28,30,40,26,s,4);box(32,34,32,12,k)
for j=0,4 do line(33+j*6,40,37+j*6,35,b[5]) end
metal(26,44,43,6);pin(33,47,b);pin(59,47,b)
part(5,3)
oval_arc(48,32,22,19,.4,2.6,b[4]);oval_arc(48,32,22,18,.4,2.6,b[6])
for j=0,4 do line(31+8*j,41,30+8*j,48,s[6]) end
part(5,4);crest(48,36);number(37,49,b[6])
-- Office. Wax press die, sloped desk, torn transfer and stencil pair.
part(6,1);desk(true)
part(6,2)
beam(24,50,51,8);metal(32,12,8,41);stud(23,8,40,9,b);metal(48,16,7,21,b);stud(42,34,19,7,b)
oval(52,46,9,4,r[4]);oval_arc(52,46,7,3,3.5,6.1,b[7]);ring(35,17,7,7,b[7]);pin(35,17,b)
line(36,16,62,7,b[5]);line(36,17,62,8,b[7]);oval(62,7,4,3,w[6])
part(6,3)
paper(19,32,49,22,-.1);number(29,33,a[3]);number(29,34,a[5]);line(24,48,49,45,a[4])
for j=0,4 do box(18+j,32+j%2,1,17-j%3,a[4]) end
line(58,34,65,44,k);line(59,34,66,44,s[4]);line(60,34,67,44,k)
part(6,4)
crest(27,38)
diamond(64,38,14,s);oval(64,38,4,7,b[6]);oval(64,43,7,2,b[7]);box(62,46,5,1,b[5])
-- Ropewalk
part(7,1)
beam(8,12,80,14);stud(8,8,80,6)
for x=19,79,17 do
 metal(x-3,15,7,15,b)
 for j=0,2 do oval_arc(x+2,35,5+j,8+j,-.4,4.5,s[5+j]) end
 pin(x,22,b)
end
part(7,2)
for j=0,25 do
 local x=16+(j*7)%56; local y=44+j%13
 line(x-6,y,x+8,y+j%5-3,a[3+j%3]);p(x+8,y+j%5-3,a[6])
end
part(7,3)
oval(48,51,9,6,w[4]);beam(42,44,13,12);metal(38,43,5,15,b);metal(54,43,5,15,b)
for x=44,51,3 do box(x,45,2,10,a[5]) end
part(7,4)
rag(39,11,18,32,r,2);rag(53,12,6,40,r,4)
for j=0,2 do line(42,21+j*5,48,26+j*5,a[6]);line(48,26+j*5,54,21+j*5,a[6]) end
stud(33,6,30,6)
-- Yard. Raised and spent toothing, hoop closure, and a light for the book.
part(8,1)
metal(10,52,76,7,b);box(14,52,68,3,s[3])
for x=19,76,9 do pin(x,55,b) end
part(8,2)
for j=0,4 do box(45-j,44+j*2,7+j*2,3,b[6+j%2]) end
diamond(48,50,5,b);pin(48,50,s);p(48,44,b[9])
part(8,3)
oval(49,51,34,7,k);ring(49,51,32,6,b[4]);line(23,48,30,46,b[7]);line(67,46,75,48,b[7])
part(8,4)
beam(25,50,46,8);book(29,42,36,8);paper(32,37,33,7,-.1);line(27,41,35,14,b[7]);lamp(37,21)
-- Foundry. The relief is a partial casting with a pitted royal device.
part(9,1)
for j=0,11 do
 local x=8+j*7
 box(x,44,5,11,k);box(x,45,5,1,s[5]);box(x+2,43,2,12,s[3]);p(x+4,49+j%4,f[3])
end
part(9,2)
for j=0,14 do
 local x=9+j*5;local y=44+j%9
 line(x,y,x+6,y+1,s[4]);p(x,y+1,s[6]);box(x+1,y-1,3,1,b[4])
end
part(9,3)
rock(18,13,61,43,4,1)
tooth(48,16)
for j=-2,2 do
 local x=48+j*10;local y=27+math.abs(j)*2
 oval(x,y,4,5,s[2]);oval_arc(x,y,4,5,2.6,4.7,a[5]);p(x-1,y,a[5]);p(x-1,y+3,a[4])
 trail(s[6],{x-4,y+14,x-4,y+8,x-1,y+5,x+4,y+8,x+4,y+14})
 line(x-3,y+7,x+3,y+12,a[4])
end
box(24,46,51,1,s[2]);box(24,47,53,1,s[6])
part(9,4)
rock(25,35,49,21,4,7);metal(31,8,7,37,b);metal(59,8,7,37,b)
stud(22,39,53,8);stud(29,18,39,7);ring(48,27,12,12,b[5]);pin(48,27,b)
-- Lift
part(10,1)
for j=0,4 do line(45+j,7,44+j,27+j%3,a[4+j%2]);line(44+j,39-j%4,43+j,55,a[4+j%2]) end
for j=0,2 do line(42+j*2,24,39+j*4,31+j%2*3,a[6]);line(44+j,41,39+j*4,35,a[4]) end
part(10,2)
beam(11,9,74,11);stud(10,19,76,6)
for j=0,5 do
 local x=16+j*12
 ring(x+3,28,4,6,b[6]);pin(x+4,22,b)
 if j~=2 then
  paper(x,29+j%2*6,9,17,.18);pin(x+4,32+j%2*6,b)
 end
end
part(10,3)
beam(26,47,45,11);metal(29,45,6,13);metal(62,45,6,13)
for j=0,5 do paper(33+j*4,30+j%3*3,10,17,.12*j-.3) end
part(10,4)
stud(23,12,50,29);diamond(48,27,16,b);number(37,24,b[2]);groove(48,43)
-- Count Room
part(11,1)
desk(false);paper(23,14,22,17,-.13);paper(47,11,23,17,.05)
number(22,15,a[4]);pin(26,25,b);pin(66,24,b);oval(49,22,2,3,r[4])
part(11,2)
paper(25,19,43,36,-.09);number(34,20,b[3])
for j=0,1 do ring(39+j*12,36,8,6,b[3]);ring(40+j*12,36,8,6,b[4]) end
line(51,39,57,45,b[4]);line(53,40,58,44,b[4]);pin(29,24,b);pin(61,20,b)
part(11,3);horn(30,21)
part(11,4)
box(16,38,61,17,s[3]);number(26,42,s[6]);line(30,51,56,51,s[6]);oval(67,48,3,4,s[5]);pin(18,41,b);pin(74,41,b)
-- Locker and district threshold
part(12,1)
for j=0,2 do
 beam(31,38+j*5,29,7);box(32,37+j*5,27,4,s[5]);box(33,38+j*5,22-j*3,1,s[8])
end
rag(50,39,11,16,r);box(42,38,2,17,a[5]);line(33,44,57,44,a[6]);pin(43,44,b);paper(39,46,6,8,.2)
part(12,2)
for j=0,4 do line(41+j,13,52+j,52,j==1 and s[5] or k) end
metal(38,20,14,6,b);metal(42,40,15,6,b);pin(40,23,s);pin(44,43,s)
part(12,3)
paper(31,25,32,24,-.12);number(37,30,b[2]);pin(34,29,b);oval(55,41,5,5,r[4]);pin(55,41,b)
part(12,4)
for j=0,5 do
 local x=20+j*8;local y=43-j%3*6
 box(x,y,5,54-y,a[6]);box(x+1,y,2,54-y,a[7]);oval(x+2,y-5,2,4,f[5]);box(x+2,y-7,1,5,f[8]);box(x-1,53,10,2,a[5]);p(x+3,56,a[7])
end
save("traces")
