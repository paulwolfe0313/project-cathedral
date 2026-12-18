-- Shared native-grid workshop. All timings below refer to 1-based Aseprite cels.
return function(D)
 local p,add,line,mid,put,stroke=D.p,D.add,D.line,D.lerp,D.put,D.stroke
 local rgba=app.pixelColor.rgba
 local clamp=function(x) return math.max(0,math.min(1,x)) end
 function D.ease(f,a,b)
  local t=clamp((f-a)/(b-a))
  return t*t*(3-2*t)
 end
 -- Midway cels between authored landmarks. Numbers after the frame can be
 -- translations, compression, tip angles or cloth lags. Preserve exact stops.
 function D.track(f,keys)
  local a=keys[1]
  local t=0
  local result={}
  for i=2,#keys do
   local b=keys[i]
   if f<=b[1] or i==#keys then
    t=clamp((f-a[1])/(b[1]-a[1]))
    for j=2,#b do result[j-1]=a[j]+(b[j]-a[j])*t end
    break
   end
   a=b
  end
  return table.unpack(result)
 end
 function D.profile(f)
  -- The sharp release has two short exposures. Delayed drives for the
  -- work crews are keyed separately from their wrist and rope channels.
  local e=D.ease
  local q={i=f,k=1,cycle=(f-1)/8,tag="work",move=false,attack=true,down=0,
           wake=e(f,8,12)-e(f,28,32),set=e(f,12,18)-e(f,19,21),
           thrust=e(f,19,22)-e(f,25,31),lag=math.sin(f*.77),
           exhale=math.sin((f-1)*math.pi/4)*(1-e(f,8,12)),
           key=function() return 0 end,score={step=0,lift=0,brace=0}}
  q.K=D.kit(D,q)
  return q
 end
 function D.arc(v,color)
  for i=2,#v do line(v[i-1],v[i],color) end
 end
 function D.oval(at,rx,ry,color)
  for j=-ry,ry do
   local d=math.sqrt(1-(j/math.max(1,ry))^2)*rx
   line(add(at,-d,j),add(at,d,j),color)
  end
 end
 function D.ring(at,r,color)
  for i=0,6.29,1/(r*1.5) do put(add(at,math.cos(i)*r,math.sin(i)*r),color) end
 end
 function D.rope(a,b,sag,rim)
  local span=math.max(math.abs(a[1]-b[1]),math.abs(a[2]-b[2]))+math.abs(sag)
  local last=a
  for j=1,span do
   local t=j/span
   local v=add(mid(a,b,t),0,math.sin(math.pi*t)*sag)
   line(add(last,0,1),add(v,0,1),"a") line(last,v,j%4==0 and "c" or rim)
   last=v
  end
 end
 function D.shade(x,width)
  D.oval(p(x,0),width,2,rgba(12,10,19,98))
  D.oval(p(x,0),math.floor(width*.7),1,rgba(11,9,14,160))
 end
 function D.sparks(f,x,y,width,count)
  local n=math.floor(f)
  for j=1,count do
   local age=n-j%3
   if age>=0 and age<6 then
    local v=add(p(x,y),age*(j%2==0 and -1 or 1)*(1+j%5)*.56,-math.sin(age/5*math.pi)*(2+j%width))
    line(v,add(v,j%2,0),j%2==0 and "l" or "5")
   end
  end
 end
 function D.plank(a,b,r)
  stroke(a,b,r,r,"#zacde",true)
  line(add(a,0,-r+1),add(b,0,-r+1),"d")
  for _,t in ipairs({.07,.11,.76,.91}) do
   D.band(a,b,t,r,"1")
   local v=mid(a,b,t)
   D.dot(v,1,"x") put(add(v,0,-1),"6")
  end
 end
 function D.wheel(v,r)
  for j=0,4 do local a=D.axis(v,j*36) line(a(-r+1,0),a(r-1,0),"a") line(a(-r+1,1),a(r-1,1),"d") end
  for j,k in ipairs({"#","4","b","c","a"}) do D.ring(v,r+1-j,k) end
  D.dot(v,4,"#") D.dot(v,3,"2") D.dot(v,2,"d") put(add(v,-1,-1),"F")
 end
 function D.cart(x,y,sacks)
  D.shade(x,40)
  D.plank(p(x-32,y-25),p(x+42,y-24),3)
  D.plank(p(x-35,y-32),p(x+29,y-32),4)
  for _,dx in ipairs({-28,21}) do stroke(p(x+dx,y-24),p(x+dx-1,y-43),2,2,"#acde") end
  if sacks then
   for i=-1,1 do D.sack(p(x+i*14,y-33),i*17) end
  end
  D.wheel(p(x-18,y-14),14)
  D.wheel(p(x+19,y-13),13)
 end
 function D.sack(a,tilt)
  local m=D.axis(a,tilt)
  stroke(m(-2,-7),m(0,-15),8,5,"#hijklm",true)
  stroke(m(-1,-18),m(2,-21),2,4,"#hijklm")
  for i=0,2 do line(m(-4,-15-i),m(4,-16-i),i%2==0 and "b" or "f") end
  line(m(-6,-10),m(-1,-2),"h") line(m(-5,-10),m(0,-2),"l")
  for i=0,3 do put(m(3,-6-i*2),"i") end
 end
end
