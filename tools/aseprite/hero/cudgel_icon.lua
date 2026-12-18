-- Create a fresh UI master for the prison weapon. No existing atlas edits.
local out=assert(app.params.dest).."/cudgel.aseprite"
assert(not app.fs.isFile(out),"Refusing to overwrite "..out)
local D=dofile(app.params.root.."/tools/aseprite/hero/pixel.lua")
D.paper(24,24,0,0)
local s=Sprite(24,24,ColorMode.RGB)
local p=D.p
local function panel(layer,name)
 layer.name=name
 D.save(s,layer,1)
end
D.clear()
D.stroke(p(4,20),p(18,6),2.2,3.2,"#abcde")
D.stroke(p(13,11),p(18,6),3.4,3.9,"#abcdeff")
D.line(p(12,10),p(18,4),"g")
D.line(p(14,11),p(18,7),"b")
D.put(p(17,5),"n")
panel(s.layers[1],"Ash")
D.clear()
for i=0,2 do
 D.line(p(3+i*2,18-i*2),p(6+i*2,21-i*2),"a")
 D.line(p(4+i*2,18-i*2),p(6+i*2,20-i*2),"k")
end
D.dot(p(3,21),1,"D")
panel(s:newLayer(),"Bindings")
s:newTag(1,1).name="cudgel"
s:saveAs(out)
