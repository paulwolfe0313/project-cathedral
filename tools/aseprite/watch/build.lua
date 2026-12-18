-- Pixel workshop. A single saved cel carries the anatomy and the points used
-- to resolve contact. All measurements are foot-relative, right-facing.
local root=assert(app.params.root)
local dir=root.."/tools/aseprite/watch/"
local D=dofile(root.."/tools/aseprite/hero/pixel.lua")
local I=app.params.kind
local out=assert(app.params.dest).."/"..I..".aseprite"
assert(not app.fs.isFile(out),"Refusing to replace "..out)
local cfg=dofile(dir.."roster.lua")[I]
assert(cfg,I)
local boss=cfg.boss
local height=cfg.height
local function limit(x) return math.min(1,math.max(0,x)) end
local function ease(x) x=limit(x) return x*x*(3-2*x) end
local function wave(t) return math.sin(math.pi*2*t) end
local p,add,mid,axis=D.p,D.add,D.lerp,D.axis
local ink=app.pixelColor
local ids={"Train","Far leg","Near leg","Far arm","Cuirass","Mask","Weapon","Sword arm","Trim","Sparks","Heart","Crown","Hilt","Tip"}
local old=I=="sentinel" and app.open(root.."/art_source/characters/enemies/fallen_sentinel.aseprite")
local study=app.params.trial=="1" and dofile(dir.."timing.lua")
local source=study and assert(app.open(root.."/art_source/characters/enemies/watch/"..I..".aseprite"))
local s=study and Sprite(source) or Sprite(cfg.w,cfg.h,ColorMode.RGB)
D.paper(cfg.w,cfg.h,cfg.x,cfg.y)
local put=D.put
D.put=function(a,color) if a[2]<0 then put(a,color) end end
local layers={}
for i,k in ipairs(ids) do
 local l=study and assert(s.layers[i]) or (i==1 and s.layers[1] or s:newLayer())
 assert(not study or l.name==k,"Layer mismatch")
 l.name=k
 l.isVisible=i<=10
 layers[i]=l
end
local tags={}
local f=0
local q
local function save(i)
 D.im:clear(Rectangle(0,D.y,D.w,D.h-D.y))
 if D.im:shrinkBounds().width>0 then D.save(s,layers[i],f) end
 D.clear()
end
local function socket(index,a,live)
 D.clear()
 put({a[1],math.min(-1,a[2])},ink.rgba(live and 255 or 15,160,index,255))
 D.save(s,layers[index],f)
end
local function frame(name,idx,count,ms,attack)
 f=f+1
 if study then
  -- Reuse saved locomotion and ambient cels verbatim. Repose combat on the
  -- duplicate only, preserving timing, tag order and visibility conventions.
  if not (attack or name=="hurt" or name=="stagger" or name=="death" or name=="corpse") then return end
  for _,l in ipairs(layers) do
   local cel=l:cel(f)
   if cel then s:deleteCel(cel) end
  end
 else
  if f>1 then s:newEmptyFrame() end
  s.frames[f].duration=ms/1000
 end
 local cycle=(idx-1)/count
 local t=(idx-1)/math.max(1,count-1)
 local travel=name=="march" or name=="run"
 local falling=name=="death" or name=="corpse"
 local death=name=="corpse" and 1 or (falling and ease(t) or 0)
 local wind=attack and ease((idx-1)/5) or 0
 local cut=attack and ease((idx-6)/5) or 0
 local follow=attack and ease((idx-10)/3) or 0
 local recover=attack and ease((idx-12)/4) or 0
 local snap=(name=="hurt" or name=="stagger") and math.sin(math.pi*t^.63) or 0
 local turn=name=="turn" and ease(t) or 0
 local watch=name=="look" and math.sin(t*math.pi) or 0
 local notice=name=="alert" and math.sin(t*math.pi*.86) or 0
 local brace=(name=="guard" or name=="land") and math.sin(t*math.pi) or 0
 local stride=travel and math.cos(cycle*math.pi*2) or 0
 local breathe=wave(cycle)
 local recoil=(wind-2*cut+.34*follow)*(1-recover)
 local drive=(wind*.45-cut*1.5+follow*.25)*(1-recover)
 local sink=travel and (1+wave(cycle*2)*.96)*(name=="run" and 1.8 or 1) or .55*breathe
 local size=height/56
 local hip=p((-drive*6-snap*4)*size,-height*.45+size*(sink+brace*4+wind*2*(1-recover)+snap*2))
 local lean=6+stride*2+watch*6+brace*9-notice*7-26*snap-recoil*15
 if name=="run" then lean=18+stride*2 end
 if name=="fall" then lean=16 end
 local rise=name=="emerge" and ease(t) or 1
 local down=math.max(death,1-rise,name=="dormant" and .91 or 0)
 local score=study and study(I,name,idx)
 if score then
  hip=add(hip,score.x*size,score.y*size)
  lean=lean+score.pitch
 end
 if down>0 then
  hip=mid(hip,p(-5*size,-7*size),down)
  lean=lean*(1-down)+88*down^1.4
 end
 local yaw=math.max(-1,math.min(.91,-.56-.44*stride-recoil*.93+turn*1.46+notice*.32))
 if not travel and not attack then lean=lean+breathe*1.4 end
 local torso=axis(hip,lean)
 local function at(x,y) return torso(x*size,y*size) end
 q={id=I,score=score,h=height,k=size,i=idx,n=count,t=t,cycle=cycle,tag=name,attack=attack,
    cut=cut,wind=wind,follow=follow,back=recover,snap=snap,death=death,down=down,
    alert=notice,look=watch,brace=brace,stride=stride,move=travel,turn=turn,yaw=yaw,
    lag=wave(cycle-.2),breath=breathe,hip=hip,lean=lean,at=at,arm=at(6*yaw,-15),far=at(-6*yaw,-15),
    heart=at(0,-11),head=at(2+watch,-20),reach=cfg.reach,hot=attack and idx>=8 and idx<=11}
 if name=="transform" then q.brace=math.sin(math.pi*t) end
 function q.key(rest,prep,impact,finish)
  if not attack then
   local tension=notice*.26+brace*.37+watch*.08+turn*.07-snap*.11
   if travel then tension=tension+stride*(name=="run" and .17 or .09) end
   return rest+(prep-rest)*tension
  end
  local a=rest+(prep-rest)*wind
  a=a+(impact-a)*ease((idx-6)/3)
  a=a+(finish-a)*ease((idx-9)/3)
  return a+(rest-a)*recover
 end
 D.clear()
 if old and (name=="idle" or name=="march") then
  local source=name=="idle" and idx or idx+6
  for i=1,8 do
   local c=old.layers[i]:cel(source)
   D.im:drawImage(c.image,Point(c.position.x+D.x-72,c.position.y+D.y-80))
   save(i)
  end
  local helm=old.layers[6]:cel(source)
  q.head=p(helm.position.x-72+helm.image.width*.52,helm.position.y-80+8)
  q.heart=add(q.head,-3,10)
  -- Split the lip of the helmet and pick out the exposed mail links.
  D.put(add(q.head,1,-4),"#") D.put(add(q.head,0,-3),"1")
  for j=0,2 do D.put(add(q.heart,-2+j*2,3+j%2),"4") end
  save(9)
 else
  dofile(dir..cfg.artist..".lua")(D,q,save)
 end
 socket(11,q.heart) socket(12,q.head)
 socket(13,q.a or q.heart,q.hot) socket(14,q.b or q.head,q.hot)
end
local function clip(name,n,ms,loop,attack)
 local start=f+1
 for i=1,n do
  local duration=type(ms)=="table" and ms[i] or ms
  frame(name,i,n,duration,attack)
 end
 tags[#tags+1]={name,start,f,loop}
end
app.transaction(function()
 clip("idle",old and 6 or 10,old and 220 or 132,true)
 clip("look",8,125,true)
 clip("march",16,53,true)
 clip("run",12,40,true)
 clip("turn",5,53)
 clip("alert",6,56)
 clip("guard",8,80,true)
 clip("fall",4,63)
 clip("land",4,57)
 for _,name in ipairs(cfg.moves) do
  clip(name,16,{65,65,75,100,118,130,65,53,49,54,64,92,110,128,110,90},false,true)
 end
 clip("hurt",6,42)
 clip("stagger",10,58)
 if cfg.dormant then clip("dormant",8,200,true) end
 if cfg.dormant or boss then clip("emerge",16,78) end
 if boss then clip("transform",16,78) clip("crown",10,88,true) end
 clip("death",16,boss and 85 or 45)
 clip("corpse",1,500)
 for _,row in ipairs(tags) do
  if study then
   local found=false
   for _,tag in ipairs(s.tags) do
    if tag.name==row[1] then
     assert(tag.fromFrame.frameNumber==row[2] and tag.toFrame.frameNumber==row[3],row[1])
     found=true
    end
   end
   assert(found,row[1])
  else
   local tag=s:newTag(row[2],row[3])
   tag.name=row[1]
   tag.repeats=row[4] and 0 or 1
  end
 end
end)
app.frame=1
s:saveAs(out)
print("MASTER",I,f,#tags)
