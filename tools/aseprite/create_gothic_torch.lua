-- Aseprite 1.3+. Run once with -b --script-param output=... --script <this file>.
-- This is a source generator. Export existing work with tools/export_art.ps1.
local output = assert(app.params.output, "Provide output=.../gothic_torch.aseprite")
assert(not app.fs.isFile(output), "Refusing to replace an editable sprite: " .. output)

local W, H, count = 32, 48, 8
local sprite = Sprite(W, H, ColorMode.RGB)
local layers = {}
for i, name in ipairs {
  "Ironwork", "Metal_Highlights", "Flame_Outer", "Flame_Inner",
  "Flame_Core", "Embers", "Smoke"
} do
  local layer = i == 1 and sprite.layers[1] or sprite:newLayer()
  layer.name = name
  layers[name] = layer
end
for i = 2, count do sprite:newEmptyFrame() end
for _, frame in ipairs(sprite.frames) do frame.duration = 0.100 end
local tag = sprite:newTag(1, count)
tag.name = "burn"
tag.aniDir = AniDir.FORWARD
tag.repeats = 0

local function rgba(hex, alpha)
  return app.pixelColor.rgba(hex >> 16, (hex >> 8) & 255, hex & 255, alpha or 255)
end
local function cel(layer, frame, image)
  local old = layers[layer]:cel(frame)
  if old then
    old.image = image
  else
    sprite:newCel(layers[layer], frame, image, Point(0, 0))
  end
end
local function canvas() return Image(W, H, ColorMode.RGB) end

-- The left half of the casting, including its central rib. Dots are air.
-- Spearhead finials, raised lip, lancet vents, scrolls and a garnet boss.
local casting = {
  "....#...........",
  "...#L#..........",
  "...#h#..........",
  "..#mhL#.........",
  "..#sbg#.........",
  "...#h#..........",
  ".##sg#..........",
  ".#Gg#LhLLLLhLLLh",
  "..#m#rbgghhhgghg",
  "..#sg########bb#",
  "...#bgGgbshhhbmg",
  "...#ss#gb#Lr#bs#",
  "..#grg#sb#hR#g#g",
  ".#gm#sg#b#r#gsgh",
  ".#s#.#mgb#sg#g#R",
  ".#mb#.#bb#m#g#RY",
  "..##..#smg#gb#RR",
  "......##smm#g#bR",
  "......#gb#Gs#bg#",
  ".....#mgs##mgb##",
  ".....#s#..#s#hbg",
  "......##..#bg#sm",
  "..........##mg#g",
  "...........#bhhL",
  "............##bs",
  "............#mg#",
  ".............#bh",
  ".............#sg",
  "..............#g",
  "...............#",
}
local iron, highlights = canvas(), canvas()
local metal = {
  ["#"] = 0x0e0c16, s = 0x262330, b = 0x462935, r = 0x9a4626,
  m = 0x52536a, g = 0xaf693a, h = 0xe89a49, L = 0xffda87,
  G = 0x9da6a5, R = 0xc62527, Y = 0xffce4c
}
local shadow = { L = 0xffbe55, h = 0xce7735, m = 0x383847, G = 0x697686, g = 0x81442e }
local function forge(x, y, mark, right)
  if mark == "." then return end
  local color = (right and shadow[mark]) or metal[mark]
  if mark:find("[mghLGRY]") then
    iron:drawPixel(x, y, rgba(mark == "G" and metal.s or metal.b))
    highlights:drawPixel(x, y, rgba(color))
  else
    iron:drawPixel(x, y, rgba(color))
  end
end
for row, glyphs in ipairs(casting) do
  assert(#glyphs == 16)
  for i = 1, 16 do
    local mark = glyphs:sub(i, i)
    forge(i-1, row+16, mark, false)
    if i < 16 then forge(31-i, row+16, mark, true) end
  end
end

-- Each key poses the crest, its two bends, the left and right tongues
-- and the white-hot heart. Offsetting the crests makes the flame roll.
--         tip    neck belly   west    east    core
local keys = {
  {17, 3,   14,  16,   7, 11,  21, 11,  15, 12},
  {15, 2,   14,  17,   8,  9,  22, 12,  16, 11},
  {13, 4,   16,  17,   9,  8,  22, 12,  17, 13},
  {14, 6,   17,  15,   8, 10,  21, 12,  16, 14},
  {17, 5,   16,  14,   7, 13,  22, 10,  14, 12},
  {19, 3,   15,  14,   8, 14,  22, 10,  13, 11},
  {18, 4,   14,  15,   9, 13,  23,  9,  14, 13},
  {16, 5,   13,  16,   8, 12,  23,  8,  15, 14}
}
-- Integer scanlines through a set of {y, left, right} control points.
local function ribbon(image, color, rows)
  for i = 2, #rows do
    local a, b = rows[i-1], rows[i]
    assert(a[1] < b[1])
    for y = a[1], b[1] do
      local t = (y-a[1]) / (b[1]-a[1])
      local function edge(k) return math.floor(a[k] + (b[k]-a[k])*t + 0.5) end
      for x = edge(2), edge(3) do image:drawPixel(x,y,color) end
    end
  end
end

local red, orange = rgba(0xe83814), rgba(0xff6713)
local amber, gold = rgba(0xff9c0b), rgba(0xffd426)
local lemon, white = rgba(0xfff565), rgba(0xfffee0)
local function fire(key)
  local x, y, n, b, l, ly, r, ry, c, cy = table.unpack(key)
  local outer, inner, core = canvas(), canvas(), canvas()
  local lean = n < x and 1 or -1
  local ax = math.floor(0.5*(n+x))
  ribbon(outer,red, {
    {y,x,x},{y+1,ax-1,ax+1},{y+2,n-1,n+1},{9,n-1,n+2},
    {13,b-3,b+2}, {17,10,20}, {21,7,23}, {23,8,22}
  })
  local west = l + 2
  local east = r - 2
  ribbon(outer,red, {{ly,l,l},{ly+2,l-1,l},{ly+4,west-2,west+1},{19,7,12},{21,6,11},{23,7,10}})
  ribbon(outer,red, {{ry,r,r},{ry+3,east-1,east+1},{ry+5,east-2,east+1},{18,18,23},{20,19,24},{23,20,23}})
  ribbon(outer,orange, {
    {y+1,ax,ax},{y+2,n,n},{9,n,n+1},{13,b-2,b+1},
    {17,11,19},{21,8,22},{23,8,22}
  })
  ribbon(outer,orange, {{ly+3,l+1,l+1},{ly+4,west-1,west},{19,8,11},{21,7,12},{23,8,11}})
  ribbon(outer,orange, {{ry+2,east,east},{ry+5,east-1,east},{18,19,22},{21,19,23},{23,18,22}})
  ribbon(inner,amber, {
    {9,n+1,n+1},{13,b-1,b},{17,12,18},{21,9,21},{23,9,21}
  })
  ribbon(inner,amber, {{ly+5,west,west},{20,9,12},{23,8,13}})
  ribbon(inner,amber, {{ry+5,east,east},{19,18,21},{23,18,22}})
  ribbon(inner,gold, {{cy,c,c},{16,c-1,c+1},{20,11,18},{23,10,20}})
  ribbon(inner,gold, {{18,10,10},{21,10,13},{23,9,13}})
  ribbon(inner,gold, {{17,20,20},{21,17,20},{23,17,21}})
  ribbon(core,lemon, {{cy+2,c,c},{18,13,16},{21,12,18},{23,10,20}})
  ribbon(core,white, {{cy+4,c,c},{20,14,16},{23,12,17}})
  core:drawPixel(12,21,white)
  core:drawPixel(18,22,white)
  core:drawPixel(18+lean,20,lemon)
  -- Thin slits between the tongues and fragments lifting away from the tips.
  outer:drawPixel(l,ly+1,0)
  outer:drawPixel(r,ry+1,0)
  outer:drawPixel(x,y,orange)
  outer:drawPixel(8,18,0)
  if n < 15 then
    outer:drawPixel(12,13,0)
    outer:drawPixel(13,12,0)
  end
  if ly >= 13 then outer:drawPixel(7,20,orange) end
  if ry > 10 then outer:drawPixel(23,18,0) end
  return outer, inner, core
end

-- Particle lives wrap at the animation boundary, staggered around the cup.
local function particles(t)
  local sparks, smoke = canvas(), canvas()
  for _, p in ipairs {
    { 8, 20,  0, -1}, {11, 15,  3, -1}, {22, 18,  5, 1},
    {20, 14,  1,  1}, { 6, 16,  6, -1}, {24, 17,  2, 1}
  } do
    local age = (t+p[3]) % count
    local x = p[1] + p[4]*math.floor(age*0.72) + math.floor(math.sin(age*1.2+p[3])+0.5)
    local y = p[2] - 2*age
    if age < 7 then
      sparks:drawPixel(x,y,age < 3 and gold or age < 5 and orange or rgba(0xe95318,166))
      if age == 2 or age == 3 then sparks:drawPixel(x,y+1,red) end
    end
  end
  for _, p in ipairs {{10,0,-1},{20,4,1},{12,5,-1}} do
    local age = (p[2]+t) % count
    local x = p[1] + math.floor(1.7*math.sin(age*0.9)) + p[3]*math.floor(age*0.45)
    local y = 11 - math.floor(age*1.5)
    local ink = rgba(0xb7a9a0, ({18,36,58,61,48,38,26,14})[age+1])
    smoke:drawPixel(x,y,ink)
    smoke:drawPixel(x+1,y,ink)
    smoke:drawPixel(x+p[3],y-1,ink)
    if age > 1 then smoke:drawPixel(x+2*p[3],y-1,ink) end
  end
  return sparks, smoke
end

for i, key in ipairs(keys) do
  local outer, inner, core = fire(key)
  local sparks, smoke = particles(i-1)
  cel("Ironwork", i, iron)
  cel("Metal_Highlights", i, highlights)
  cel("Flame_Outer", i, outer)
  cel("Flame_Inner", i, inner)
  cel("Flame_Core", i, core)
  cel("Embers", i, sparks)
  cel("Smoke", i, smoke)
end
app.layer = layers.Flame_Inner
app.frame = 1
sprite:saveAs(output)
assert(app.fs.isFile(output))
print("Created " .. output)
