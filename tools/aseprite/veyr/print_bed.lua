-- Veyr | modular print bed. Nearest single-pixel cuts in native coordinates.
-- No sprite scaling, random texture field or mutation of saved sources.
local root=app.params.root or "."
local dir=root.."/"..(app.params.staging=="1" and "reviews/held_sea/4d4/doors/bench/" or "art_source/environment/veyr/")
local path,layer,ox,oy,cels
local function file_exists(p) local f=io.open(p,"rb"); if f then f:close(); return true end end
local rgba=app.pixelColor.rgba
function color(rgb,a)
 return rgba(tonumber(rgb:sub(1,2),16),tonumber(rgb:sub(3,4),16),tonumber(rgb:sub(5,6),16),a or 255)
end
local function list(values)
 local t={}
 for rgb in values:gmatch("%x+") do table.insert(t,color(rgb)) end
 return t
end
s=list("080b15 101524 171e30 20283b 2a354b 34445a 445369 586879 71808a 919b9d b0b2ac") -- chalk
b=list("100d17 251922 3d2530 62362e 844834 aa693f d18e4d edb964 fbe1a0 fff0c7") -- bronze
w=list("120e1a 221823 35232b 482e32 5a3833 6f4639 89573f a86e48 c59265") -- oak
r=list("170e20 33172a 512032 732938 963c38 b95a42 df8856") -- kiln
a=list("1a1521 352b31 51403b 75604a 9c805c c6a472 e1c88f efe0b3") -- vellum
f=list("3e1c24 772a23 ae3b24 dd5826 fc862c fcbc54 fbe495 fff4c3") -- heat
k=s[1]
shade=color("070913",137)
ink=color("070913",210)
warm=color("f9b466",64)
mist=color("93a7b8",68)
glint=color("f4d4a4",93)
function start(name,x,y,names)
 path=dir..name..".aseprite"
 assert(not file_exists(path),"Never replace an existing drawing. Change the output name or bench path: "..path)
 spr=Sprite(x,y,ColorMode.RGB)
 local pal=Palette(1+#s+#b+#w+#r+#a+#f)
 pal:setColor(0,Color{r=0,g=0,b=0,a=0})
 local n=0
 for _,t in ipairs{s,b,w,r,a,f} do
  for _,c in ipairs(t) do
   n=n+1
   pal:setColor(n,Color{r=app.pixelColor.rgbaR(c),g=app.pixelColor.rgbaG(c),b=app.pixelColor.rgbaB(c)})
  end
 end
 spr:setPalette(pal)
 cels={}
 table.insert(names,"Registration (hidden)")
 for j,name in ipairs(names) do
  local lay=j==1 and spr.layers[1] or spr:newLayer()
  lay.name=name
  if j==#names then lay.isVisible=false; lay.isEditable=false end
  cels[j]=Image(x,y,ColorMode.RGB)
 end
 layer=cels[1]
 ox=0;oy=0
end
function bed(j) layer=cels[j] end
function origin(x,y) ox=x;oy=y end
function save(tag)
 local t=spr:newTag(1,1)
 t.name=tag
 for j,im in ipairs(cels) do
  local lay=spr.layers[j]
  if j==1 then spr:deleteCel(lay:cel(1)) end
  spr:newCel(lay,1,im,Point(0,0))
 end
 spr:saveAs(path)
 print("Saved: "..path)
end
function rnd(n) return math.floor(n+0.5) end
function p(x,y,c)
 layer:drawPixel(ox+rnd(x),oy+rnd(y),c)
end
function line(x,y,u,v,c)
 local n=math.max(1,math.abs(u-x),math.abs(v-y))
 for j=0,n do p(x+(u-x)*j/n,y+(v-y)*j/n,c) end
end
function trail(c,t)
 for j=3,#t,2 do line(t[j-2],t[j-1],t[j],t[j+1],c) end
end
function box(x,y,dx,dy,c)
 if dx>0 and dy>0 then local u,v=ox+rnd(x),oy+rnd(y)
 for h=v,v+rnd(dy)-1 do for j=u,u+rnd(dx)-1 do layer:drawPixel(j,h,c) end end end
end
function oval(x,y,rx,ry,c)
 for j=-ry,ry do local d=rnd(rx*(1-(j/ry)^2)^0.5); box(x-d,y+j,d*2+1,1,c) end
end
function oval_arc(x,y,rx,ry,theta1,theta2,c)
 local n=math.ceil(math.max(rx,ry)*(theta2-theta1)*1.4)
 for j=0,n do
  local u=theta1+(theta2-theta1)*j/n
  p(x+rx*math.cos(u),y+ry*math.sin(u),c)
 end
end
function ring(x,y,rx,ry,c)
 oval_arc(x,y,rx,ry,0,math.pi*2,c)
end
function guides(x,y,dx,dy)
 local old=layer; bed(#cels)
 line(x-3,y,x+3,y,b[8]);line(x,y-4,x,y,b[8])
 if dx then line(x,y+dy,x+dx,y+dy,r[6]);line(x+dx,y+dy-1,x+dx,y+dy+2,r[6]) end
 layer=old
end
function bez(x,y,dx,dy,t,j)
 box(x,y,dx,dy,t[1]);box(x+1,y+1,dx-2,dy-2,t[j]);box(x+1,y+1,dx-2,1,t[j+2])
 box(x+1,y+2,1,dy-3,t[j+1]); box(x+2,y+dy-2,dx-3,1,t[j-1])
end
function pin(x,y,t)
 local m=t or b
 box(x-1,y-1,3,3,k);box(x,y-1,1,2,m[6]);p(x,y-1,m[8]);p(x+1,y,m[4])
end
function metal(x,y,dx,dy,t)
 local m=t or s
 bez(x,y,dx,dy,m,4)
 if dy>dx then
  box(x+1,y+2,1,dy-4,m[6]);box(x+dx-2,y+2,1,dy-4,m[2]);box(x+1,y+math.floor(dy*.35),1,math.max(2,math.floor(dy/5)),m[7])
 else
  box(x+1,y+1,dx-2,1,m[6]);box(x+dx/4,y+1,math.floor(dx/4),1,m[8])
 end
end
function stud(x,y,dx,dy,t)
 metal(x,y,dx,dy,t)
 pin(x+3,y+math.floor(dy/2),t);pin(x+dx-4,y+math.floor(dy/2),t)
end
function beam(x,y,dx,dy,grain)
 if math.min(dx,dy)<3 then box(x,y,dx,dy,w[3]);return end
 local h=grain or dx>dy
 local m=h and dy or dx
 local d=h and dx or dy
 local function l(u,v,l,c)
  if h then box(x+u,y+v,l,1,c) else box(x+v,y+u,1,l,c) end
 end
 bez(x,y,dx,dy,w,4)
 l(2,1,math.floor(d*0.54),w[7])
 for j=2,m-3 do
  local u=1+(j*7)%math.max(1,math.floor(d*0.4))
  local len=math.floor((d-u-1)*0.57)
  l(u,j,len,w[3+(j*13)%4])
  if len>6 then l(u+4,j+1,len-5,w[3+j%2]) end
 end
 if m>=9 then
  local u,v=math.floor(d*.61),math.floor(m*.41)
  l(u,v,3,w[2]);l(u-2,v+1,5,w[5]);l(u-1,v-1,5,w[6])
 end
end
function chain(x,y,n,t)
 local m=t or s
 for j=0,n-1 do
  ring(x,y,2,3,k);ring(x,y,1,2,m[5]);box(x-1,y-2,1,2,m[8]);box(x,y+1,1,4,m[6]);y=y+6
 end
end
function sheave(x,y,d,t,teeth)
 local m=t or b
 oval(x,y+1,d+1,d+1,k)
 oval(x,y,d,d,m[3]);ring(x,y,d,d,m[6]);ring(x,y,d-1,d-1,m[4])
 oval(x,y,d-3,d-3,k)
 oval_arc(x,y,d,d,3.2,5.1,m[8])
 for j=1,teeth do
  local q=math.pi*2*j/teeth; local u=math.cos(q);local v=math.sin(q)
  line(x,y+1,x+(d-2)*u,y+1+(d-2)*v,m[3]);line(x,y,x+(d-2)*u,y+(d-2)*v,m[6])
  if j%2==0 then p(x+(d-1)*u,y+(d-1)*v,m[8]) end
 end
 oval(x,y,4,4,m[2]);ring(x,y,4,4,m[5]);ring(x,y,3,3,m[7]);pin(x,y,m)
end
function rock(x,y,dx,dy,h,n)
 local z=n%4
 box(x,y,dx,dy,s[2]);box(x,y,dx-1,dy-1,s[h]);box(x,y,dx-1,1,s[h+1]);box(x,y+1,1,dy-2,s[h-1])
 box(x+1,y+dy-2,dx-2,1,s[h-1]);box(x+1,y+1,math.floor(dx*(.18+.1*z)),1,s[h+1])
 box(x+dx-2,y+1,1,dy-2,s[h-1])
 if dx>9 and dy>6 then
  box(x+dx-z-4,y,2+z,1,s[h]);box(x+dx-3,y+1,2,1,s[h+1]);p(x+dx-2,y,k)
  local j=x+2+(n*5+3)%(dx-6)
  box(j,y+dy-3,2,1,s[h-1]);p(j+2,y+dy-4,s[h-1]);p(j+1,y+dy-4,s[h+1])
 end
end
function paper(x,y,dx,dy,tilt)
 for j=0,dx-1 do box(x+j,y+math.floor(j*tilt),1,dy,a[j==0 and 7 or j==dx-1 and 4 or 6]) end
 for j=1,dx-2 do
  local u=y+math.floor(j*tilt)
  p(x+j,u,a[8]);p(x+j,u+dy-1,a[5])
  if j>1 and j<=dx-4 then
   for v=3,dy-3,2 do if (j*v+j)%9>1 then p(x+j,u+v,a[3+v%3]) end end
  end
 end
end

-- Paired elliptical ribs share the spring line. The voussoirs turn through
-- the tangent of each side of the pointed profile, including the end joint.
function arch(x,y,dx,dy,width,t)
 local m=t or s
 for _,side in ipairs{-1,1} do
  for u=width,0,-1 do
   local d=math.min(u,math.floor(4*u/5+0.5))
   local c=u==0 and m[2] or u==1 and m[3] or u==width-1 and m[7] or u==width and k or u==3 and m[6] or u==4 and m[2] or m[5]
   local a=x+side*(dx+u)
   local b=y
   for j=1,42 do
    local z=j/42
    local h=x+side*rnd((1-z*z)*(dx+u)); local v=y-rnd((1-(1-z)^1.33)*(dy+d))
    line(a,b,h,v,c);a=h;b=v
   end
  end
  for _,t in ipairs{.19,.42,.66,.87} do
   local a=x+side*(1-t*t)*dx;local v=y-(1-(1-t)^1.33)*dy
   line(a,v,a+side*(1-t*t)*(width-1),v-(1-(1-t)^1.33)*(width-1),m[2])
  end
 end
end
function diamond(x,y,d,t)
 local m=t or b
 for j=-d,d do line(x,y+j,x+d-math.abs(j),y+j,m[4]);line(x,y+j,x-d+math.abs(j),y+j,m[6]) end
 trail(m[7],{x-d,y,x,y-d,x+d,y});trail(m[3],{x-d,y,x,y+d,x+d,y});pin(x,y,m)
end
function lock(x,y,closed)
 oval(x,y+1,6,7,k);oval(x,y,5,6,b[4]);ring(x,y,5,5,b[6]);oval_arc(x,y,5,5,3,5,b[8])
 if closed then
  oval(x,y-1,2,2,k);box(x-1,y,3,4,k);p(x+2,y+3,b[8])
 else
  pin(x,y,b);ring(x,y+2,3,3,b[7])
 end
end
function strap(x,y,len,dir)
 local j=x+len*dir
 for u=1,len do
  local d=u==len and 0 or u>len-3 and 1 or u<5 and 3 or 2
  local v=x+u*dir
  box(v,y-d,1,d*2+1,k);box(v,y-d+1,1,d*2-1,s[4]);p(v,y-d,s[7])
 end
 metal(x-2,y-4,5,9,b);pin(x+dir*5,y,b);pin(j-dir*3,y,b)
end
function tooth(x,y)
 for l=-1,1 do
  local u=x+4*l
  box(u-1,y-math.abs(l),3,4,b[6]);p(u,y-math.abs(l),b[9]);box(u-1,y+3,3,2,b[5])
 end
 box(x-5,y+4,11,1,b[7])
end
function groove(x,y)
 bez(x-8,y-5,17,10,b,5)
 for _,u in ipairs{x-4,x+1} do box(u,y-3,3,6,k);p(u+1,y+3,b[9]);p(u+2,y+2,b[7]) end
end
function rag(x,y,dx,dy,m,fold)
 for j=0,dx-1 do
  local n=fold and j+fold or j
  local d=dy+math.floor(2*math.cos(n*.68))+n%3
  local value=1+({2,3,4,3,2,1,2,2,3})[n%9+1]
  box(x+j,y,1,d,m[value]);p(x+j,y+d-4,m[math.min(6,value+1)]);p(x+j,y+d,m[3])
 end
end
function book(x,y,dx,dy)
 box(x,y,dx,dy,s[1]);box(x+1,y+1,dx-1,dy-2,a[5]);box(x+1,y,dx-2,1,r[4]);box(x+1,y+dy-1,dx-1,1,r[3]);box(x+1,y+1,2,dy-2,b[6])
end
function lamp(x,y)
 local d=3
 line(x,y-9,x,y-7,b[7]);oval(x,y-5,3,2,b[5]);box(x-4,y-4,9,10,k);box(x-3,y-3,7,8,b[5]);box(x-2,y-3,5,8,f[4]);box(x-1,y-2,3,6,f[6]);box(x,y,1,4,b[10]);box(x-5,y-5,11,1,b[7]);box(x-4,y+5,9,1,b[6])
end
