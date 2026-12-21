-- Shared short ash baton. The tip anchor is the last solid ash sample,
-- one pixel inside the ink. Coordinates are individual grip and end markers.
local function rgb(hex)
 local c=tonumber(hex,16)
 return app.pixelColor.rgba(c>>16,c>>8&255,c&255,255)
end
local edge,shade,wood,light,nick,leather,worn,brown=rgb("21161d"),rgb("603325"),
 rgb("af6741"),rgb("e2a462"),rgb("ffde9d"),rgb("3b2022"),rgb("864733"),rgb("50262a")
return function(D,grip,tip,swing)
 local dx,dy=tip[1]-grip[1],tip[2]-grip[2]
 local len=math.sqrt(dx*dx+dy*dy)
 if len<1 then return end
 local ux,uy=dx/len,dy/len
 local function at(x,y)
  return D.add(grip,x*ux-y*uy,x*uy+y*ux)
 end
 local side=(uy-.63*ux>0) and 1 or -1
 local r=math.min(1,len/15)
 local function stroke(x,y,a,b,k) D.line(at(x,y),at(a,b),k) end
 local endpt=at(len-1,0)
 local butt=at(-4*r,0)
 local tie=at(-4*r,-1)
 local mid=D.add(butt,-4+(swing or 0),5)
 D.line(tie,mid,edge)
 D.line(mid,D.add(butt,swing or 0,3),brown)
 D.line(D.add(butt,swing or 0,3),butt,edge)
 for i=-4,math.floor(len-.5) do
  D.dot(at(i,0),2,edge)
 end
 D.dot(endpt,2,edge)
 D.dot(endpt,1,wood)
 stroke(-4,-side,len-1,-side,shade)
 D.line(butt,endpt,wood)
 stroke(-4,side,len-1,side,light)
 stroke(-3,0,6*r,0,leather)
 for _,t in ipairs({-3,4}) do
  stroke(t,-1,t+1,1,leather)
  stroke(t+1,-1,t+2,1,leather)
  D.put(at(t+1,side),worn)
 end
 if len>9 then
  stroke(len-6,side,len-4,-side,shade)
  stroke(len-5,side,len-4,0,nick)
  D.put(at(len-1,side),nick)
 end
 D.put(tip,light)
end
