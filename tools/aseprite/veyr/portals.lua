-- Built-up wicket, tread and arch families. Eight posts per 96×128 bay.
-- Row pairs 1/2 through 9/10 = open surround, face, turned, narrow, edge.
-- Rows 11/12 = fitted hardware in 48×40 boxes and raised locking details.
dofile(app.params.root.."/tools/aseprite/veyr/print_bed.lua")
start("passages",768,1344,{"Pocket and undercut","Destination and light","Lining and bevels","Arch and courses","Leaf members","Rivets and lock","Hardware"})
local half={16,17,23,21,17,17,20,17,21,24,23,24,27,44,25,22}
local high={92,92,94,41,91,91,33,66,81,86,88,88,88,83,88,85}
local function bay(id,row)
 origin(((id-1)%8)*96,128*(math.floor((id-1)/8)+2*row))
 local dx=half[id]
 return dx,high[id],48-dx,48+dx,124-high[id]
end
local function behind(id,l,rgt,y)
 local o=(l+rgt)//2
 local txt=(id==13 or id==16) and b or (id==4 or id==8) and w or s
 local cave=id==7 or id==4 or id==8
 bed(1)
 box(l-2,y-2,rgt-l+4,125-y,k)
 bed(2)
 for j=1,4 do box(l+8-j,y+10+j,(rgt-l)-14+2*j,104-y+j,txt[j+1]) end
 local t=115-math.floor((116-y)*.54)
 if not cave then
  box(l+7,y+17,rgt-l-14,98-y,s[2])
  if id==10 or id==11 or id==12 or id==13 then
   for x=l+8,rgt-14,7 do
    box(x,t-13,6,22,txt[4]);box(x+1,t-15,4,22,txt[4]);box(x+1,t+2,3,15,txt[3])
   end
   chain(o-6,y+10,7);chain(o+7,y+7,8)
   if id==11 or id==12 then
    oval(o,t-5,7,7,s[3]);ring(o,t-5,6,6,b[5])
    diamond(o,t-5,4,b);box(o-10,t+7,20,1,b[6]);box(o-6,t+9,12,3,b[4])
   elseif id==13 then
    oval(o,t,10,16,b[4]);oval(o,t+11,14,4,b[6]);oval(o,t+12,13,3,k);ring(o,t,4,4,b[6])
   end
  else
   local d=math.floor((rgt-l-10)/3)
   arch(o,t,d,13,4,s)
   box(o-d,t,2*d,112-t,txt[4])
   for j=-1,1 do
    local x=o+math.floor(d*.56)*j
    box(x-1,t+1+3*math.abs(j),3,14-3*math.abs(j),txt[6])
    p(x,t+math.abs(j)*3,txt[7])
   end
   if id==9 or id==15 then
    beam(o-11,t+18,22,6)
    paper(o-7,t+10,11,9,.12)
   end
  end
  for v=0,3 do
   local a=l+6-v
   box(a,105+v*3,2*(o-a),3,txt[3+v%2]);box(a,105+v*3,2*(o-a),1,txt[5])
  end
 else
  for j=0,2 do
   local m=rnd((rgt-l-9)/3)
   beam(l+4+j*m,y+8,m,107-y)
  end
  if id==7 then
   box(l+5,y+5,rgt-l-10,116-y,k)
   for j=1,3 do box(o-3,y+6*j,16,2,s[4+j]) end
   chain(o-8,y+1,4)
  end
 end
end
local function surrounds(id)
 local d,h,l,u,y=bay(id,0)
 guides(48,124,l-48,-31)
 local m=(id==16 and a or s)
 local wood=id==4 or id==8 or id==10
 local archway=id==9 or id==11 or id==12 or id==15 or id==16
 behind(id,l,u,y)
 bed(3)
 for j=0,6 do
  local c=m[2+(j//2)]
  box(l+j,y+3+j,1,h-j-8,c);box(u-1-j,y+3+j,1,h-j-8,m[j<5 and 2 or 3])
  line(l+j,118-j,l,123,m[4]);line(u-1-j,118-j,u-1,123,m[3])
 end
 for v=y+11,113,15 do
  line(l,v,l+6,v+2,k);line(u-1,v,u-7,v+2,k)
  line(l,v+1,l+6,v+3,m[5])
 end
 -- Paired tread joints recede to the same service floor.
 for j=0,8 do
  local n=math.floor((8-j)*.8)
  box(l+n-1,115+j,d*2+2-2*n,1,m[j==0 and 2 or j<4 and 4 or 5])
  p(l+8+n,115+j,m[3]);p(u-9-n,115+j,m[3])
 end
 box(l-4,123,2*d+8,4,k);box(l-3,123,2*d+6,1,m[6]);box(l-1,124,2*d+2,2,m[4])
 box(l+3,124,d-3,1,m[7]);box(l+7,123,d-5,1,m[5]);box(u-12,123,6,1,m[7])
 for j=0,2 do line(l+3+j,118+j,u-5-j,118+j,shade) end
 bed(4)
 for _,side in ipairs{-1,1} do
  local x=48+side*(d+5)
  if id==14 then
   metal(x-2,y-5,4,h+6);pin(x,y+3,b);pin(x,119,b)
  else
   local t=y
   while t<124 do
    local height=math.min(13+(t*7+id)%5,124-t)
    rock(x-5,t,11,height,4+(t+id)%2,t+id)
    t=t+height
   end
   if wood then beam(x-3,y,7,h) else
    metal(x-3,y,6,h)
    if archway then
     box(x-4,y+1,1,h-3,m[6])
     box(x+3,y+1,1,h-3,m[2])
     for j=1,4 do box(x-2,y+j*16,4,1,k) end
    end
   end
   rock(x-6,y+10,13,8,5,d);rock(x-6,y+h-10,13,10,4,h)
   for _,v in ipairs{y,y+16,116,120} do
    metal(x-6,v,13,4,v==y and b or m)
   end
   box(x-side*5-1,y+2,2,h-3,k)
   if id<=3 or id==6 or id==7 or id==15 then
    bez(x-4,91,8,9,s,3);box(x-3,94,6,4,k);p(x-2,98,b[7])
   end
  end
 end
 if archway then
  arch(48,y+4,d,18,10,m)
  arch(48,y+4,d-4,14,4,m)
  diamond(48,y-18,7,m)
  diamond(48,y-18,4,b)
  for _,v in ipairs{l-4,u+4} do
   diamond(v,y-5,4,b)
   box(v,y-2,1,7,b[6])
  end
 else
  local v=id==14 and 1 or 9
  if wood then beam(l-v,y-6,2*d+2*v,8) else
   rock(l-v,y-7,d+v,9,4,d);rock(48,y-7,d+v,9,4,h)
   metal(l-v,y-7,2*d+2*v,4)
  end
  box(l,y,2*d,5,k);box(l+2,y+1,2*d-4,1,s[4])
  if id~=14 then
   for _,x in ipairs{l-5,u+5} do
    metal(x-2,y-9,5,12,b);pin(x,y-5,b)
   end
  end
 end
 if id==1 or id==2 then
  stud(l-4,y-17,2*d+8,10)
  for j=0,3 do line(l+6+j*4,y-15,l+5+j*4,y-10,b[6]);line(u-9+j,y-15,u-10+j,y-10,b[6]) end
  line(l+4,y-12,l+20,y-14,b[5])
  if id==1 then lock(u-3,y-10,false) else rag(l-2,y-6,8,13,a,2);pin(l+1,y-6,b) end
 elseif id==3 then
  beam(l-5,y-20,2*d+10,12)
  sheave(u-5,y-12,9,b,7)
  rag(l+5,y-12,9,14,a)
 elseif id==6 or id==5 then
  arch(48,y-5,d-2,15,5,s)
  diamond(48,y-18,6,b)
  for _,x in ipairs{l-4,u+4} do metal(x-2,y-14,5,22);pin(x,y-10,b) end
 elseif id==9 then
  for j=0,3 do box(l+j*4+4,y-8-j,3,7,a[4+j//2]) end
  for j=0,3 do box(u-j*4-6,y-8-j,3,7,a[5-j//2]) end
 elseif id==10 then
  rag(l-5,y-4,12,18,r,0)
  chain(u+4,y-11,6)
 elseif id==11 or id==12 then
  for _,x in ipairs{l-6,u+6} do
   metal(x-3,y+22,7,49,b)
   diamond(x,y+18,6,s)
   diamond(x,y+71,4,b)
   rag(x-5,y-10,10,id==11 and 28 or 18,r)
   pin(x,y-10,b)
  end
  tooth(48,y-30)
 elseif id==13 then
  for j=-1,1 do sheave(48+j*19,y-11,9,b,8) end
  metal(l-7,y-21,2*d+14,5)
 elseif id==14 then
  strap(l+2,y-8,24,1);strap(u-2,y-8,24,-1)
  stud(l+3,y-9,2*d-6,6)
 elseif id==15 then
  stud(l+8,y-9,2*d-16,9)
  for j=0,2 do box(44+j*4,y-7,2,5,b[6]) end
 elseif id==16 then
  for _,x in ipairs{l-6,u+6} do lamp(x,86);diamond(x,71,5,b) end
 elseif id==7 then
  for j=0,2 do rock(l-9,77+6*j,14-j*3,6,4,j) end
  trail(s[2],{38,80,43,85,41,89,45,94})
 elseif id==4 or id==8 then
  beam(l+1,115,2*d-2,5); rag(l+4,110,10,8,id==4 and a or r)
 end
end
local function leaf(id,row)
 local d,h,l,u,y=bay(id,row)
 local wood=id==3 or id==4 or id==8 or id==9 or id==10 or id==15 or id==16
 -- Widths and visible stiles are designed for four perspective cuts.
 local end_x=({l,l+math.floor(d*.4),u-11,u-6})[row]
 local slope=({0,3,8,1})[row]
 local thick=({2,4,5,5})[row]
 local function top(x) return y+2+rnd(slope*(u-x)/math.max(1,u-end_x)) end
 local function bottom(x) return 122-rnd(slope*(u-x)/math.max(1,u-end_x)) end
 guides(u,123,end_x-u,-28)
 bed(5)
 if wood then
  local step=({9,7,4,3})[row]
  for x=end_x,u-1,step do
   beam(x,top(x),math.min(step+1,u-x),bottom(x)-top(x)+1)
  end
  if id==9 and row<3 then
   bez(end_x+4,y+9,u-end_x-9,32,w,3)
   for x=end_x+6,u-10,6 do
    box(x,y+12,4,25,a[5]);line(x,y+19,x+3,y+15,a[7]);line(x,y+21,x+3,y+17,a[6])
    box(x,y+33,4,4,a[4])
   end
   stud(end_x+6,104,u-end_x-13,8);box(end_x+9,107,u-end_x-19,3,k)
  elseif id==3 then
   for j=y+6,113,8 do beam(end_x+3,j,u-end_x-4,8,true) end
  elseif id==16 and row<3 then
   for j=-1,1 do
    local x=math.floor((u+end_x)/2)+j*7
    diamond(x,y+27,6,b);box(x,y+33,1,35,b[5]);pin(x,110,b)
   end
  end
 else
  local space=({8,6,4,6})[row]
  if id==13 or id==14 then space=6 end
  for x=end_x,u-4,space do
   local n=top(x)
   metal(x,n,4,bottom(x)-n)
   if row<3 then
    for _,v in ipairs{n+11,111} do metal(x-1,v,6,4,b) end
    if id>=11 then
     trail(s[7],{x,117,x+2,123,x+4,117});box(x+1,117,3,3,s[5])
    end
   end
  end
  if row<3 and (id==7 or id==13 or id==14) then
   for j=y+8,117,5 do line(end_x,j,u-1,j,s[4]) end
  end
 end
 metal(u-4,y+1,4,h-2);metal(end_x,top(end_x),thick,bottom(end_x)-top(end_x)+1)
 bed(6)
 if row<4 then
  for _,v in ipairs{y+3,115} do
   local start_at=v==115 and -slope or slope
   for j=0,5 do line(end_x,v+j+start_at,u-2,v+j,j==1 and s[7] or j==0 and s[1] or j==5 and k or s[4]) end
   if row<3 then strap(u-2,v+2,math.floor((u-end_x)*.54),-1) end
  end
 end
 if row<3 then
  if id~=14 then
   stud(end_x+1,91,u-end_x-2,8)
   if id==7 or id==12 then groove(end_x+math.floor((u-end_x)/2),96)
   elseif id==5 or id==6 then
    bez(end_x+2,88,12,14,b,5);box(end_x+5,91,6,6,k);box(end_x+6,97,4,1,b[8]);p(end_x+8,91,b[6])
   elseif id==15 then
    stud(end_x+3,87,19,11)
    box(end_x+6,90,13,5,k);box(end_x+7,91,11,2,b[7])
   elseif id~=4 then lock(end_x+6,96,true) end
  end
  if id==11 or id==12 then
   stud(end_x+4,61,u-end_x-8,9,b)
   if row==1 then
    diamond(48,66,16,s);diamond(48,66,12,b)
    if id==11 then tooth(48,62) else groove(48,66) end
   end
  end
  if id==2 then rag(u-10,50,8,30,r);diamond(u-6,48,3,a) end
 elseif row==3 then pin(end_x+2,96,b)
 else
  box(u-6,y+3,1,h-8,s[7])
  for _,v in ipairs{y+7,113} do metal(u-8,v,9,6,b);pin(u-4,v,b) end
  lock(u-5,96,false)
 end
end
for id=1,16 do
 surrounds(id)
 for row=1,4 do leaf(id,row) end
end
local function fit(id)
 origin((id-1)*48,1280);bed(7);guides(24,31,0,-20)
 if id==1 then strap(8,17,29,1);metal(5,9,7,16);strap(8,17,29,1)
 elseif id==2 then
  metal(30,13,6,13);metal(28,20,12,5)
  for j=0,3 do line(10,19+j,33,15+j,b[j==1 and 7 or 4]) end
  pin(23,18,b);oval(10,20,4,3,b[5]);line(8,18,11,18,b[8])
 elseif id==3 then tooth(24,5); lock(24,17,true)
 elseif id==4 then
  beam(2,12,44,10)
  for _,x in ipairs{5,35} do metal(x,9,7,16,s);pin(x+3,12,b);pin(x+3,22,b) end
 elseif id==5 then
  stud(8,11,32,12);metal(3,14,32,6,b);metal(25,10,5,13,b);pin(27,11,b)
 elseif id==6 then
  pin(18,19,b);metal(17,12,14,7);metal(13,9,9,9,b);pin(17,13,b)
  trail(s[7],{26,14,32,9,32,16,28,18});box(29,13,3,4,s[5])
 elseif id==7 then
  bez(16,8,16,19,b,5);box(19,12,10,11,k);metal(21,16,6,8,b);p(18,10,b[9])
 elseif id==8 then groove(24,17)
 elseif id==9 then
  chain(18,5,4); stud(13,7,22,6);metal(28,12,4,14,b);ring(30,27,4,3,b[6])
 elseif id==10 then
  metal(20,6,7,17,b);stud(12,21,24,6);metal(17,18,14,6,b);pin(24,16,b)
 elseif id==11 then
  metal(16,7,7,15);oval_arc(26,18,7,7,-.4,3.5,s[8]);oval_arc(26,18,6,6,-.4,3.5,s[5]);pin(19,10,b)
 elseif id==12 then
  bez(7,8,34,19,s,4);box(10,11,27,12,k)
  for x=11,36,6 do metal(x,11,3,12) end
  beam(10,11,13,12);pin(20,17,b)
 elseif id==13 then
  chain(21,6,2,b);oval_arc(21,18,3,4,.8,5.9,b[7]);p(25,18,b[9]);line(23,26,29,22,b[5])
 elseif id==14 then
  for j=0,3 do line(12,11+j,36,19+j,b[j==1 and 7 or 4]) end
  oval(35,20,6,6,s[4]);ring(35,20,6,6,s[6]);pin(35,20,b);lock(15,13,false)
 elseif id==15 then rag(17,6,14,18,a,2);pin(24,8,b)
 elseif id==16 then
  paper(12,6,23,21,-.12)
  for j=0,2 do line(11+j,6,32+j,25,r[4+j]);line(33+j,4,12+j,26,r[5-j]) end
  oval(24,15,6,6,r[3]);ring(24,15,5,5,r[6]);diamond(24,15,3,b)
 end
end
for id=1,16 do fit(id) end
save("passages")
