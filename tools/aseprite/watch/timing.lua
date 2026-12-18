-- Offsets against the original joint construction, in native 56 px units.
-- The profile sets the pelvis draw, compression, spine, step and heel.
-- The timing arrays are keyed by cel, independent of runtime AI speed.
local profiles={
 guardian={slam={-2,2,-6,6,4},sweep={-4,7,9,8,2},crush={2,-2,11,3,7}},
 sentinel={cut={-1,1,-1,4,3},["return"]={-3,5,8,5,1},delay={-5,6,12,7,4}},
 archer={arrow={-1,0,5,2,1},fire={-2,5,-6,5,3},bash={-4,6,18,4,2}},
 penitent={hook={2,3,9,4,2},lunge={-4,6,20,7,5},grab={3,2,-14,2,1}},
 halberdier={thrust={-4,3,12,6,4},low={-3,7,16,9,1},cleave={2,-2,-5,3,6}},
 sister={star={-1,1,4,3,1},curse={2,5,18,2,0},bless={0,-3,-9,1,0},shift={-3,5,-19,0,4}},
 wraith={chime={1,-2,-11,0,0},dash={-5,4,27,0,0},veil={0,7,17,0,0}},
 pell={shears={-2,6,8,5,3},wax={2,-1,-9,2,1},cut={-3,2,6,4,4}}
}
local load={0,.20,.53,.79,1,1,.72,.18,0,0,0,0,0,0,0,0}
local swing={0,0,0,0,0,0,.02,.12,.48,.81,1,.93,.68,.44,.12,0}
local step={0,0,0,0,.12,.59,1,1,1,1,1,1,.91,.54,.15,0}
local foot={0,0,0,.42,.93,1,.24,0,0,0,0,0,.25,.45,.2,0}
local impact={0,.46,1,.9,.67,.58,.52,.32,.11,0}
local buckle={0,.1,.22,.6,.91,1,.89,.6,.24,0}
return function(id,tag,i)
 local row=profiles[id] and profiles[id][tag]
 local score={x=0,y=0,pitch=0,step=0,brace=0,lift=0,prep=load[i],swing=swing[i]}
 if row then
  score.x=row[1]*load[i]+swing[i]*.6
  score.y=row[2]*load[i]+swing[i]*(id=="guardian" and 4 or 2)
  score.pitch=row[3]*load[i]+swing[i]*(id=="guardian" and 10 or 4)
  score.step=row[4]*step[i]
  score.lift=row[5]*foot[i]
  score.brace=math.min(1,step[i]*2)
 elseif tag=="stagger" then
  score.x=-4*impact[i]
  score.y=9*buckle[i]
  score.pitch=41*buckle[i]
 elseif tag=="hurt" then
  score.pitch=({0,-11,-5,6,4,0})[i]
  score.y=({0,0,1,2,1,0})[i]
 end
 return score
end
