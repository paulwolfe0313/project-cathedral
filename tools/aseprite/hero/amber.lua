-- Off-hand target, bottle tilt, head pitch, remaining liquid, reach.
local A={}
local cues={
 {15,18,0,1,4,0},{13,19,0,3,4,1},{10,21,0,6,4,2},{8,24,0,8,4,3},
 {7,26,0,10,4,4},{8,25,-7,9,4,5},{11,22,-13,6,4,6},{14,18,-16,4,4,7},
 {15,14,-21,2,4,8},{14,11,-29,0,4,9},{13,9,-47,-4,4,10},{12,7,-66,-7,4,10},
 {12,5,-87,-12,4,10},{11,3,-106,-18,3,10},{10,1,-123,-24,0,10},
 {10,1,-126,-26,0,10},{11,2,-112,-21,0,10},{12,5,-88,-14,0,10},
 {14,9,-53,-7,0,9},{15,15,-22,-1,0,8},{13,20,-12,4,0,6},{8,25,0,8,0,4},
 {7,26,0,6,0,3},{10,22,0,3,0,2},{13,19,0,2,0,1},{15,18,0,1,0,0}}
function A.draw(D,emit)
 for i,c in ipairs(cues) do
  local u=c[6]/10
  local q={hip=D.p(-u,29+u),lean=2-u*5,turn=-.9,front={6,51,0},rear={-13,51,0},
   elbow=D.p(-6-u*5,21+u*3),hand=D.p(5-u*8,26+u*7),deg=17+u*20,depth=1-u*.19,
   twist=2,lag=math.sin(i*.44),pitch=c[4],off={c[1],c[2]},flask=true,cue=c,i=i}
  if i>=12 and i<=18 then
   local mouth=D.axis(D.axis(q.hip,q.lean)(3,-25),c[4])(4,2)
   q.off=D.axis(mouth,c[3])(0,5)
  end
  q.offElbow=D.p(10+u*5,22-u*8)
  emit("drink",50,q)
 end
end
function A.paint(D,q)
 D.clear()
 local belt=q.i<5 or q.i>23
 local hand=belt and D.add(q.j[12],7,2) or q.off
 local angle=q.cue[3]
 local a=D.axis(hand,angle)
 local rows={"..CEC..","..DFD..","..575..",".C6G5C.","#47534#","D54435D","B43332B","#E423C#",".#DCD#.","..###.."}
 local c,s=math.cos(math.rad(angle)),math.sin(math.rad(angle))
 for y=-7,7 do for x=-7,7 do
  local u,v=math.floor(x*c+y*s+.5)+4,math.floor(y*c-x*s+.5)+6
  if rows[v] and u>=1 and u<=7 then
   local ink=rows[v]:sub(u,u)
   if v>=5 and v<=8 and u>=3 and u<=5 and y>=3-q.cue[5] and q.cue[5]>0 then
    ink=(u==3 and "G" or (u==4 and "F" or "M"))
   end
   if ink~="." then D.put(D.add(hand,x,y),ink) end
  end
 end end
 D.line(a(3,-2),a(4,1),"b")
 D.line(a(4,1),a(2,3),"d")
 D.put(a(-2,-1),"9")
 if not belt then
  D.line(a(1,1),a(3,1),"p")
  D.put(a(2,0),"s")
 end
end
return A
