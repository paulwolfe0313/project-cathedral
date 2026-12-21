-- Read-only reopen of the Veyr correction, contact, wardrobe and spell plates.
local dir=assert(app.params.dir)
local total=0
local tags=0
for _,row in ipairs({
 {"seal",10,128,160,3,10}, {"linen",32,88,68,4,7}, {"fitting",192,192,112,8,8},
 {"rites",160,224,112,8,4}, {"bench",3,288,112,3,4}, {"bite",96,64,48,16,5},
 {"acting",80,64,64,10,10}, {"stances",27,144,96,5,4}, {"sky_load",32,96,108,4,6}
}) do
 local s=assert(app.open(app.fs.joinPath(dir,row[1]..".aseprite")))
 assert(#s.frames==row[2] and s.width==row[3] and s.height==row[4],row[1].." dimensions")
 assert(#s.tags==row[5] and #s.layers==row[6],row[1].." editability")
 local guides=s.layers[#s.layers]
 assert(not guides.isVisible and #guides.cels==#s.frames,row[1].." registration")
 local span=0
 for _,tag in ipairs(s.tags) do
  assert(tag.name~="" and tag.fromFrame.frameNumber==span+1,row[1].." tag gap")
  span=tag.toFrame.frameNumber
 end
 assert(span==#s.frames,row[1].." tag coverage")
 print(row[1].." | "..#s.frames.." cels | "..#s.tags.." tags | "..#s.layers.." layers")
 total=total+#s.frames tags=tags+#s.tags
 s:close()
end
print("Verified 9 masters / "..total.." cels / "..tags.." tags")
