-- Clean derivatives made from the layered, saved plates, never the generator.
-- Replace the recess and bell on the new copies. Keep the old files intact.
local root=app.params.root
local dest=root.."/"..(app.params.staging=="1" and "reviews/held_sea/4d4/doors/bench/" or "art_source/environment/veyr/")
local function copy(name,tag)
 local output=dest..tag..".aseprite"
 assert(not app.fs.isFile(output),"Already exists: "..output)
 local original=app.open(root.."/art_source/environment/"..name..".aseprite")
 local duplicate=Sprite(original)
 app.sprite=duplicate
 duplicate.tags[1].name=tag
 return duplicate,output
end
local pc=app.pixelColor
local function filter(lay,rect,fn)
 local cel=lay:cel(1)
 if cel==nil then return end
 local im=cel.image:clone()
 local pos=cel.position; local px,py=pos.x,pos.y
 for it in im:pixels() do
  local x=it.x+px; local y=it.y+py
  if x>=rect[1] and x<=rect[3] and y>=rect[2] and y<=rect[4] then
   local c=it()
   if pc.rgbaA(c)~=0 then
    local t=fn(x,y,c,pc.rgbaR(c),pc.rgbaG(c),pc.rgbaB(c),pc.rgbaA(c))
    if t and t~=c then it(t) end
   end
  end
 end
 cel.image=im
end
local function dry(x,y,c,r,g,b,a)
 if g>r*1.2 and g>=b*.85 and g>47 then
  return pc.rgba(g*.83//1,g*.77//1,g*.76//1,a)
 end
end
local function erase() return 0 end
local q,out=copy("intake/ninth","linen")
assert(q.layers[11].name:find("Trapped light") and q.layers[12].name:find("cracked basin"))
for _,l in ipairs(q.layers) do
 filter(l,{0,0,2239,999},dry)
end
for _,j in ipairs{11,12,13} do q.layers[j].isVisible=false end
filter(q.layers[7],{0,880,2239,910},erase)
filter(q.layers[9],{0,955,2239,999},function(x,y,c,r,g,b,a) if r>50 then return pc.rgba(15,19,30,255) end end)
filter(q.layers[1],{650,527,1630,568},function(x,y,c,r,g,b,a) if r>51 then return pc.rgba(24,29,46,255) end end)
filter(q.layers[19],{714,670,973,915},erase)
q.layers[7].name="Flue collars"
q.layers[18].name="Iron banding and kiln-red standards"
q:saveAs(out)
print(out)
local bell,out=copy("count/cistern","foundry")
assert(bell.layers[3].name:find("High water"))
for _,l in ipairs(bell.layers) do
 filter(l,{0,0,1239,571},dry)
end
filter(bell.layers[2],{0,358,1239,491},function(x,y,c,r,g,b,a)
 if a<220 then return 0 end
end)
for j=3,4 do
 filter(bell.layers[j],{556,284,588,314},function(x,y,c,r,g,b,a)
  local t=math.floor(11*math.sqrt(1-((x-572)/92)^2))
  if y<285+t then return pc.rgba(12,11,20,255) end
  if y<=288+t then return pc.rgba(133-(y-285-t)*18,72-(y-285-t)*9,46,255) end
  return 0
 end)
end
for j,v in ipairs{"Bell tower","Fuel bays","Bell shell without tongue","Cast bronze and rim","Flues and access stairs","Low stoke floor","Hanging light"} do bell.layers[j].name=v end
bell.layers[7].isVisible=false
bell:saveAs(out)
print(out)
