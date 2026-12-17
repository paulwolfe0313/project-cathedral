-- Native-grid ink tools shared by the two motion masters. All strokes land
-- on whole pixels. A segment's taper, ridge and shadow are independent.
local D={}
local ink={}
for k,hex in pairs(dofile(app.params.root.."/tools/aseprite/hero/palette.lua")) do
 local c=tonumber(hex,16)
 ink[k]=app.pixelColor.rgba(c>>16,(c>>8)&255,c&255,255)
end
local round=function(x) return math.floor(x+0.5) end
function D.p(x,y) return {round(x),round(y)} end
function D.add(a,x,y) return D.p(a[1]+x,a[2]+y) end
function D.lerp(a,b,t) return D.p(a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t) end
function D.axis(o,deg)
 local c,s=math.cos(math.rad(deg)),math.sin(math.rad(deg))
 return function(x,y) return D.add(o,c*x-s*y,s*x+c*y) end
end
function D.paper(w,h,ox,oy)
 D.w,D.h,D.x,D.y=w,h,ox,oy
end
function D.clear()
 D.im=Image(D.w,D.h,ColorMode.RGB)
end
function D.put(p,k)
 local x,y=D.x+p[1],D.y+p[2]
 assert(x>=0 and x<D.w and y>=0 and y<D.h,"off canvas "..x..","..y)
 D.im:drawPixel(x,y,ink[k] or k)
end
function D.line(a,b,k)
 local n=math.max(1,math.abs(b[1]-a[1]),math.abs(b[2]-a[2]))
 for i=0,n do D.put(D.lerp(a,b,i/n),k) end
end
function D.dot(p,r,k)
 for y=-r,r do
  for x=-r,r do
   if x*x+y*y<=r*r+0.3*r then D.put(D.add(p,x,y),k) end
  end
 end
end
function D.grid(o,rows)
 for y,row in ipairs(rows) do
  for x=1,#row do
   local c=row:sub(x,x)
   if ink[c] then D.put(D.add(o,x-1,y-1),c) end
  end
 end
end
-- Local cylindrical cross-section. Bright edge follows upper-left light,
-- with a second reflected edge on the shaded side of plate.
function D.stroke(a,b,r,s,ramp,fold)
 local dx,dy=b[1]-a[1],b[2]-a[2]
 local len=math.max(0.1,math.sqrt(dx*dx+dy*dy))
 local radius=math.ceil(math.max(r,s))
 for y=math.min(a[2],b[2])-radius,math.max(a[2],b[2])+radius do
  for x=math.min(a[1],b[1])-radius,math.max(a[1],b[1])+radius do
   local u,v=x-a[1],y-a[2]
   local t=math.min(1,math.max(0,(dx*u+dy*v)/(len*len)))
   local w=r+(s-r)*t
   local h,k=u-dx*t,v-dy*t
   local d=math.sqrt(h*h+k*k)
   if d<=w then
    local light=0.63-(h*0.47+k*0.65)/w-0.28*(d/w)^2
    if fold and (round(t*len+0.6*h)%5==1) then light=light-0.19 end
    local i=math.max(2,math.min(#ramp,round(2+(#ramp-2)*light)))
    if d>w-0.96 then i=1 end
    D.put({x,y},ramp:sub(i,i))
   end
  end
 end
end
function D.band(a,b,t,r,k)
 local m=D.lerp(a,b,t)
 local dx,dy=b[1]-a[1],b[2]-a[2]
 local scale=r/math.max(1,math.sqrt(dx*dx+dy*dy))
 D.line(D.add(m,-dy*scale,dx*scale),D.add(m,dy*scale,-dx*scale),k)
end
-- Inverse map only the saved material panel, keeping details on the native grid.
function D.panel(cel,src,dst,angle,sx,sy,shift)
 local c,s=math.cos(math.rad(angle)),math.sin(math.rad(angle))
 local im=cel.image
 local cx,cy=src[1]+96-cel.position.x,src[2]+48-cel.position.y
 local n=math.ceil(math.max(math.abs(cx),math.abs(im.width-cx))*math.abs(sx)+
                   math.max(math.abs(cy),math.abs(im.height-cy))*sy+2)
 for y=-n,n do
  for x=-n,n do
   local row=round((c*y-s*x)/sy)
   local u=round((c*x+s*y-(shift and shift(row) or 0))/sx)+cx
   local v=cy+row
   if u>=0 and u<im.width and v>=0 and v<im.height then
    local color=im:getPixel(u,v)
    if app.pixelColor.rgbaA(color)>0 then D.put(D.add(dst,x,y),color) end
   end
  end
 end
end
function D.save(sprite,layer,f)
 local rect=D.im:shrinkBounds()
 assert(rect.width>0 and rect.height>0,layer.name.." empty on "..f)
 sprite:newCel(layer,f,Image(D.im,rect),Point(rect.x,rect.y))
end
return D
