-- The Second Count. Small metalwork, transfer archive and engraved speaking frame.
local dst=app.params.root.."/art_source/ui/count/records.aseprite"
assert(not app.fs.isFile(dst),"Use the saved master for edits")
local s=Sprite(512,256,ColorMode.RGB)
local P={}
for k,v in pairs({K="080b15",I="141925",D="1d1e27",F="292431",A="303442",J="48495a",B="66402d",R="975b39",M="b98348",T="d5aa66",Y="ffe8aa",L="ffe5c2",W="dfc79d",O="bb926b",S="855d49",G="95c8bb",E="38787a",Q="143941",V="832d38",H="da5e40",N="5d7081",Z="364859",U="232d3d"}) do
 P[k]=app.pixelColor.rgba(tonumber(v:sub(1,2),16),tonumber(v:sub(3,4),16),tonumber(v:sub(5,6),16),255)
end
local img,layer
local function start(name,first)
 layer=first and s.layers[1] or s:newLayer()
 layer.name=name
 img=Image(s.spec)
end
local function finish() s:newCel(layer,1,img,Point(0,0)) end
local function p(x,y,k) img:drawPixel(math.floor(x),math.floor(y),P[k]) end
local function r(x,y,w,h,k) for a=0,w-1 do for b=0,h-1 do p(x+a,y+b,k) end end end
local function line(x,y,u,v,k)
 local n=math.max(math.abs(x-u),math.abs(y-v),1)
 for j=0,n do p(x+(u-x)*j/n+.5,y+(v-y)*j/n+.5,k) end
end
local function stamp(x,y,data)
 for j,t in ipairs(data) do for i=1,#t do local k=t:sub(i,i);if P[k] then p(x+i-1,y+j-1,k) end end end
end
local function jewel(x,y,c)
 for j=-5,5 do for i=-4,4 do local d=math.abs(i)+math.abs(j)
 if d<=5 then p(x+i,y+j,d==5 and 'K' or d==4 and 'M' or d==3 and 'I' or (i+j<0 and 'Y' or c)) end end end
end
start("Black iron • pressed edge",true)
for y=0,67 do local inset=math.max(0,8-math.min(y,67-y))
 r(inset,y,336-2*inset,1,'K')
 for x=inset+1,334-inset do
  local d=math.min(x-inset,335-inset-x,y,67-y)
  local edge=({y<30 and "T" or "R","B","I","J","K"})[d]
  p(x,y,edge or (y<22 and "F" or (x*239+y*59)%119==0 and "D" or "I"))
 end
end
for x=14,321 do p(x,21,x%9==0 and "M" or "B") end
finish()
start("Gilt corners • answer studs")
for _,x in ipairs({9,326}) do
 for _,y in ipairs({9,58}) do
  local dx=x==9 and 1 or -1; local dy=y==9 and 1 or -1
  jewel(x,y,"R")
  for f=1,3 do
   line(x+dx*(5+f*4),y-4*dy,x+dx*(1+f*4),y,'M')
   p(x+dx*(5+f*4),y-3*dy,'T')
  end
 end
end
for k=0,2 do
 local x=341+k*22
 for j=0,9 do for i=j,18-j do
 p(x+i,1+j,(i==j or i==18-j) and "K" or "I") end end
 line(x+1,1,x+9,9,'R');line(x+9,9,x+17,1,'T')
 line(x+5,1,x+9,5,({"T","G","H"})[k+1])
end
for n=0,2 do
 local x=344+n*21
 jewel(x+3,21,({"T","E","V"})[n+1])
 for k=1,2 do line(x+5+3*k,18,x+8+3*k,21,"M");line(x+8+3*k,21,x+5+3*k,24,"M") end
end
-- control glyphs with light bevel and action/direction centers
for n=0,3 do
 local x=342+n*18
 for j=-6,6 do for i=-6,6 do
 local d=i*i+j*j
 if d<=46 then p(x+6+i,39+j,d>36 and "K" or d>26 and (j<1 and "T" or "B") or "I") end end end
end
stamp(345,37,{"...G...","..GGG..",".G...G.",".GGGGG.","G.....G"})
stamp(363,37,{"..T.T..","...T...","...T...","...T...","...T..."})
stamp(381,37,{"..T....",".T.....","TTTTTT.",".T.....","..T...."})
stamp(399,37,{"....T..",".....T.",".TTTTTT",".....T.","....T.."})
finish()
start("Hinged service grille • patched hatch")
for g=0,1 do
 local x=g*52
 for y=0,45 do
  local e=math.max(0,7-y)
  r(x+e,74+y,50-e*2,1,"K")
  if y<2 or y>=43 then r(x+e+1,74+y,48-e*2,1,y==0 and "N" or "Z") end
 end
 for k=0,2 do
  local xx=x+2+k*15
  for j=0,4 do local y=78+j*8
  r(xx,y,14,7,g==0 and "U" or "I")
  r(xx+1,y,11,1,"Z")
  if g==0 then r(xx+3,y+2,4,1,"Z") end end
 end
 for i=0,7 do
  local xx=x+3+i*6
  r(xx,81,3,34,"K");r(xx,82,1,32,g==0 and "N" or "Z")
 end
 for _,y in ipairs({84,106}) do r(x+1,y,48,4,"K");r(x+2,y,46,1,"N");r(x+2,y+1,46,2,"Z")
 for i=0,6 do p(x+6+i*6,y+1,"O") end end
 if g==0 then jewel(x+24,96,"M");r(x+23,97,3,6,"K") end
end
for i=0,3 do
 local pos=110+i*27
 for y=0,44 do local j=y%10
 for x=0,25 do local l=(x+math.floor(y/10)*13)%26
 p(pos+x,y+74,(j==0 or l==0) and "K" or j==1 and "J" or ((l+2*y)%33==4 and "J" or (i%2==0 and "A" or "U"))) end end
end
for i=0,6 do r(115+i*14,114,9,2,"I");p(116+i*14,114,"N") end
-- worn stair bracket and steps
for i=0,8 do
 local x=226+i*6;local y=113-i*4
 r(x,y,10,5,"K");r(x+1,y,9,1,"N");r(x+1,y+1,8,1,"Z")
end
line(225,101,277,67,"B");line(225,100,277,66,"M")
for i=0,4 do r(228+i*12,100-i*8,2,13,"Z") end
finish()
start("Ration lip • wedge • gate bar")
for k=0,10 do
 local x=k*22
 r(x,131,22,8,"K");r(x,132,22,4,"A")
 r(x,132,22,1,"N");r(x,135,22,1,"Z")
 r(x+4,129,7,11,"I");r(x+5,130,4,9,"B");r(x+6,130,1,9,"T");p(x+7,133,"Y")
end
r(0,153,35,11,"K"); r(1,153,33,1,"M");r(2,154,31,6,"B")
for i=0,5 do r(i*5+2,155+i%3,4,1,"R") end
r(0,159,35,1,"S");r(1,161,33,1,"Z");r(22,152,4,11,"K");r(23,153,2,8,"N")
stamp(0,147,{"..NNN","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI","..NZI"})
stamp(31,148,{".KKK.","KTMRK","KM.KK","KMBRK",".KKK."})
stamp(43,149,{"....YTTT","..YTMBB.","TMMBBB..","MBBBB...","SBB.....","BB......"})
stamp(58,148,{"..KTTK...","KTYBMMK..","KMK..TK..","KTRKRMK..",".KMMTK...","...YB....","...TR....","...TKMK..","...MRTK..","...MB....","...YTMK..","...BRBK.."})
stamp(73,148,{"..WLLLWW..","WWWWWLLOLW","WSSSWOWWOO","OOOWWWWSOW","WWSSSWSWWW","..OOWWWWOO","...WOOWW..",".....OS..."})
stamp(89,148,{"R..OT..S.",".STTTOM..","..SBS.Y..",".MOTSOM..","..RBB....","...TT....","...SR...."})
for i=0,10 do r(104+i*3,150+i%3,1+i%4,1,i%3==0 and "M" or "J") end
for k=0,2 do
 local xx=147+k*10
 stamp(xx,147,{".NZZ.","NZKZZ","NK.KZ","NK.KZ","NK.KZ",".NZZ."})
end
stamp(182,145,{"N..GGGGG","ZGGGLLG.","GGLWWEG.","ZZGWLGE.","...WWGE.","...WGEE.","...WGEE.","..GWE...","..GLWE..","..GLE...","..G.E...","....E..."})
finish()
start("XLVII seal • tooth • folded record")
for y=0,25 do
 local off=math.max(0,6-y,4-(25-y))
 r(293+off,79+y,24-2*off,1,"K")
 if y>0 and y<25 then r(294+off,79+y,22-2*off,1,y==1 and "Y" or "M") end
 if y>2 and y<23 then r(296+off,79+y,18-2*off,1,y<15 and "R" or "B") end
end
jewel(305,85,"B")
stamp(296,92,{"Y.Y.Y..Y.Y.Y.Y",".Y..Y..Y.Y.Y.Y",".Y..Y..Y.Y.Y.Y","Y.Y.YT..Y..Y.Y"})
for i=0,4 do p(298+i*3,101,"Y") end
for a=0,1 do
 local x=335+a*82
 for y=0,93 do
 local l=math.floor(math.sin(y*.33)*1.1)+2
 r(x+l,74+y,71+math.floor(math.cos(y*.43)),1,"B")
 r(x+l+1,74+y,68,1,y%17==0 and "O" or "W")
 for j=0,66 do if (j*117+y*93)%173==1 then p(x+l+1+j,74+y,"O") end end
 end
 for j=0,5 do r(x+9,81+j*3,21+(j*29)%34,1,"S") end
 for i=-18,18 do for j=-23,23 do
 local v=math.sqrt((i*.98+math.sin(j*.26)*2)^2+(j*.79)^2)
 if v<=17 and (v+math.sin(i*.35))%2.85<1.53 and not (a==0 and math.abs(j-i*.46)<1.6) and not (a==1 and j< -8 and math.abs(i+j*.55)<2) then p(x+37+i,125+j,"B") end
 end end
 r(x+8,151,51,1,"S");r(x+9,155,19,1,"O")
end
-- ink diagram
for i=0,5 do r(338+i*12,183,2,32,"S") end
r(339,200,59,2,"B");r(344,194,18,5,"O")
for j=0,2 do line(364,192+j*2,384,206-j*2,"B") end
line(384,206,404,197,"S")
finish()
start("Pivots • hidden registration")
for _,at in ipairs({{2,155},{34,150},{305,91},{168,67},{24,117},{371,125}}) do
 r(at[1]-1,at[2],3,1,"G");r(at[1],at[2]-1,1,3,"G")
end
finish()
layer.isVisible=false
s:newTag(1,1).name="records"
s:saveAs(dst)
