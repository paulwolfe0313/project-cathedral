-- Common material tools. Coordinates are native pixels with the ground at zero.
return function(D,q)
 local K={}
 local p,add,mid,axis,put,line,dot=D.p,D.add,D.lerp,D.axis,D.put,D.line,D.dot
 local stroke,band=D.stroke,D.band
 local z=q.k
 function K.grid(at,rows,tilt,scale)
  local w,h=#rows[1],#rows
  for i=2,h do w=math.max(w,#rows[i]) end
  local c,s=math.cos(math.rad(tilt)),math.sin(math.rad(tilt))
  local span=math.ceil(math.max(w,h)*scale*.77)
  for y=-span,span do for x=-span,span do
   local u,v=math.floor((c*x+s*y)/scale+w*.5)+1,math.floor((-s*x+c*y)/scale+h*.5)+1
   if rows[v] and u>=1 and u<=#rows[v] then
    local k=rows[v]:sub(u,u)
    if k~="." then put(add(at,x,y),k) end
   end
  end end
 end
 function K.chain(a,b,bow,count,rim)
  local last=a
  for i=1,count do
   local t=i/count
   local at=add(mid(a,b,t),0,bow*math.sin(t*math.pi))
   line(last,at,"1")
   dot(at,1,"#")
   put(at,i%2==0 and rim or "3")
   put(add(at,0,-1),i%2==0 and "4" or "2")
   last=at
  end
 end
 function K.fire(a,i)
  local dx=math.floor(1.7*math.sin(q.i*.95+i))
  local high=6+math.floor(2*math.cos(q.i*1.4+i*3))
  stroke(a,add(a,dx,-high),2.1,1,"JMLF")
  line(a,add(a,0,-3),"F") put(a,"G")
  put(add(a,-dx,-high-2),"M")
 end
 function K.leg(near,metal,scale)
  local k=scale or z
  local side=near and 1 or -1
  local t=(q.cycle+(near and 0 or .5))%1
  local dist=q.tag=="run" and 15 or 11
  local x=side*8
  local lift=0
  local angle=0
  if q.move then
   if t<=.5 then x=dist*(1-4*t)
   else
    local a=(t-.5)*math.pi*2
    x=-dist*math.cos(a)-2*math.sin(a)
    lift=(q.tag=="run" and 12 or 6)*math.sin(a)
    angle=math.sin(a+.6)*41
   end
  elseif q.attack then
   if near then
    x=x+q.key(0,1,6,6)
    lift=math.max(0,1-math.abs(q.i-6)/2)*3
   else x=x-q.key(0,2,4,4) end
   if q.score then
    if near then
     x=8+q.score.step
     lift=q.score.lift
     angle=-3*lift
    else
     x=-8-q.score.brace
    end
   end
  elseif q.tag=="fall" then lift=near and 2 or 9 angle=near and 7 or 48 end
  local hip=add(q.hip,side*2*k,0)
  local ankle=mid(p(x*k,-(5+lift)*k),p((near and -13 or -19)*k,-4*k),q.down)
  local a=axis(ankle,angle)
  local dx,dy=ankle[1]-hip[1],ankle[2]-hip[2]
  local length=math.max(1,math.sqrt(dx*dx+dy*dy))
  local bend=math.sqrt(math.max(k*k,(11.5*k)^2-length^2/4))
  local knee=add(mid(hip,ankle,.5),dy*bend/length,-dx*bend/length)
  if q.down>.4 then knee=mid(knee,add(q.hip,-4*k,1),q.down) end
  local steel=near and "#0123457" or "#x01234"
  local leather=near and "#abcde" or "#aabbc"
  local mat=metal and steel or leather
  stroke(hip,knee,5*k,3.4*k,metal and steel or "#011234",true)
  band(hip,knee,.6,3*k,"a") band(hip,knee,.69,3*k,metal and "C" or "3")
  stroke(knee,ankle,3.9*k,2.95*k,mat,true)
  band(knee,ankle,.3,3.16*k,"1") band(knee,ankle,.38,3.16*k,near and (metal and "6" or "e") or "2")
  band(knee,ankle,.71,2.5*k,metal and "2" or "b")
  stroke(a(-k,k),a(5*k,k*2),3.8*k,2.6*k,mat)
  line(a(-3*k,4*k),a(6*k,4*k),"#")
  line(a(k,-k),a(5*k,0),near and (metal and "6" or "d") or "2")
  if metal then
   stroke(add(knee,-k,0),add(knee,k,0),3.6*k,3*k,steel)
   line(add(knee,-k,-2*k),add(knee,2*k,-k),near and "7" or "4")
   put(knee,"D")
  end
 end
 function K.arm(a,g,near,ramp,reverse,k)
  k=k or z
  local dx,dy=g[1]-a[1],g[2]-a[2]
  local len=math.max(1,math.sqrt(dx*dx+dy*dy))
  local curve=math.sqrt(math.max(k*k,(10.5*k)^2-len^2*.25))
  local elbow=add(mid(a,g,.49),-dy*curve/len,dx*curve/len*(reverse and -1 or 1))
  stroke(a,elbow,4.7*k,3.05*k,ramp,true)
  band(a,elbow,.65,3*k,"1")
  stroke(elbow,g,3.6*k,2.6*k,ramp,true)
  band(elbow,g,.39,2.8*k,near and "C" or "2")
  band(elbow,g,.64,2.5*k,"1")
  K.hand(g,near,ramp,k)
 end
 function K.hand(g,near,ramp,k)
  k=k or z
  stroke(add(g,-1,0),add(g,1,0),3*k,2.8*k,ramp)
  line(add(g,-1,-1),add(g,1,-2),near and "6" or "3")
  put(add(g,0,1),"1")
 end
 function K.cape(a,width,len,lag,ramp)
  local endx=lag+q.lag*2
  for i=0,6 do
   local x=width*(i/3-1)
   local dist=len-math.abs(i-3)*1.3+math.sin(i*4+1)*2
   local b=add(a,x*.72,0)
   local c=add(a,x*1.3+endx,dist)
   stroke(b,c,width*.33+1,width*.27,ramp,true)
   line(add(b,0,3),add(c,0,-2),i%2==0 and ramp:sub(3,3) or ramp:sub(2,2))
   line(c,add(c,-1,2+i%3),ramp:sub(2,2))
  end
 end
 function K.plate(a,r,near,brass)
  local base=near and "#01234568" or "#x01234"
  stroke(add(a,-r*.35,0),add(a,r*.34,0),r,r*.86,base)
  for j=0,2 do
   local u,v,w=add(a,-r,j*r*.37-r*.28),add(a,0,j*r*.37+r*.12),add(a,r*.8,j*r*.37-r*.2)
   line(u,v,"1") line(v,w,"#")
   line(add(u,0,-1),add(v,0,-1),j==1 and brass or (near and "6" or "3"))
   line(add(v,0,-1),add(w,0,-1),j==1 and "C" or "3")
  end
  put(add(a,-r*.7,-r*.4),"8")
  put(add(a,r*.5,-r*.55),brass)
 end
 return K
end
