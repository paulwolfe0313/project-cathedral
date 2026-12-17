-- Local coordinates for the three native grids. The shoulder, thigh, boot cuff
-- and ankle each have their own seam. Never resample a finished character.
local M={w=192,h=160,ox=96,oy=104}
M.keys={"head","neck","rear_shoulder","rear_elbow","rear_wrist","off_grip",
 "front_shoulder","front_elbow","front_wrist","main_grip","sternum","waist",
 "rear_knee","front_knee","rear_ankle","front_ankle","rear_foot","front_foot","origin"}
M.durations={380,210,280,350,160,310}
M.joints={{4,4},{2,8},{6,12},{9,21},{12,20},{15,18},{-5,12},{-6,21},{2,25},
 {5,26},{1,15},{0,24},{-8,39},{9,39},{-13,51},{6,51},{-12,55},{8,55},{0,56}}
M.study={
 [48]={skip={6,13,17,22,31,36,44,49},seam={-11,-4,1,9,16}},
 [56]={skip={},seam={}},
 [64]={skip={2,12,17,23,31,35,43,48},seam={-11,-5,2,9,15}}
}
-- Redrawn profiles keep chin, nose, ear and brow independent at each density.
M.heads={
 [48]={head_0_head={0,0,[[
..####
.#porss
#opqrsu
#prpvoo
#prqrst#
.voprrp
..wpoop
...#vo#
]]},head_0_hair={0,0,[[
..#vwwv
.vyywvv#
#vwwv
.vv.
.w
.v
]]}},
 [64]={head_0_head={0,0,[[
...####
..#poors#
.#opqrrst
#opprqstt
#opqrovvq
#oqrqpsku#
.#pqorrstq
.#opppqop
..vwoqprr
....vvoo#
]]},head_0_hair={0,0,[[
..#vvwwv#
.vwwyywvvv
#vwywwvv.
#vwvvv
#vv..p
.vw.
.w#
.v
]]}}
}
function M.xy(n,x,y)
 local d=n>56 and 1 or -1
 local tx,ty=x,y
 for _,seam in ipairs(M.study[n].skip) do if y>seam then ty=ty+d end end
 for _,seam in ipairs(M.study[n].seam) do
  if x>seam and seam>=0 then tx=tx+d end
  if x<seam and seam<0 then tx=tx-d end
 end
 return tx,ty
end
function M.breath(y,f,arm)
 if f==1 or f==6 then return 0 end
 if arm then return (f==3 or f==4) and -1 or 0 end
 if f==2 and y<11 then return -1 end
 if f==5 and y<9 then return -1 end
 if (f==3 or f==4) and y<18 then return -1 end
 return 0
end
function M.point(n,i,f)
 local x,y=table.unpack(M.joints[i])
 local a,b=M.xy(n,x,y)
 local arm=i>=3 and i<=10
 return M.ox+a,M.oy-n+b+M.breath(y,f,arm)
end
function M.marker(i)
 return app.pixelColor.rgba(255,178+i*3,i,255)
end
return M
