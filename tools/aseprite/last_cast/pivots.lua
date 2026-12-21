-- One key color per named pin. Where pins coincide, search a tiny local
-- collision-free offset and encode the correction in the alpha channel.
local A={}
local names={"root","chest","head","shoulder","far_shoulder","elbow","far_elbow","grip","free","tip","knee","far_knee","heel","far_heel","keys","bow","hip","fist","heart"}
local function rgb(i,a)
 return app.pixelColor.rgba((i*87)%225+30,(i*49)%225+30,(i*37)%225+30,a)
end
function A.write(D,q)
 local p=D.p
 local data={p(0,0),q.c,q.head,q.shoulder,q.fs,q.elbow,q.fe,q.grip,q.off,q.tip,q.knee,q.fk,q.near,q.far,q.ring or q.h,q.bow or q.h,q.h,q.hand,D.lerp(q.c,q.h,.35)}
 if q.mask then data[8]=q.hand data[10]=D.add(q.head,14,5) end
 for i=1,#names do
  local m=assert(data[i],names[i])
  local r=0
  while D.im:getPixel(D.x+(q.flip and -1 or 1)*(m[1]+r),D.y+m[2])~=0 do r=r+1 end
  assert(r<10)
  D.put(D.add(m,r,0),rgb(i,255-r-(q.flip and 12 or 0)))
 end
end
function A.read(s,cel)
 local im=cel.image
 local colors={}
 for i=1,#names do colors[rgb(i,255)&0xffffff]=names[i] end
 local out,n={},0
 for pixel in im:pixels() do
  local c=pixel()
  if app.pixelColor.rgbaA(c)>0 then
   local name=assert(colors[c&0xffffff],"Unknown registration ink")
   local r=255-app.pixelColor.rgbaA(c)
   local x=pixel.x+cel.position.x-96+(r>=12 and r-12 or -r)
   local y=pixel.y+cel.position.y-104
   out[name]={x,y}
   n=n+1
  end
 end
 assert(n==#names,"Lost registration")
 for _,name in ipairs(names) do assert(out[name],name) end
 return out
end
return A
