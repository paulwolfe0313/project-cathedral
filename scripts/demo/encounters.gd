extends RefCounted

# Stable encounter ID -> actor, x, patrol limits and optional perch height.
const POPULATION := {
	"nave":{"porch":["sentinel",1152,1053,1207],"west":["sentinel",254,130,302],
		"watch":["archer",233,207,298,427]},
	"market":{"till":["sentinel",523,307,739],"net":["archer",221,97,284],
		"curb":["sentinel",1130,898,1320],"ash":["archer",1450,1380,1590],
		"knife":["halberdier",1236,1154,1286,346],"kennel":["hound",492,460,534,354]},
	"loft":{"rope":["halberdier",878,747,1116],"rafters":["archer",1045,949,1080,476],
		"toll":["wraith",772,725,885,353]},
	"cell":{"reliquary":["guardian",375,190,534],"veil":["sister",133,90,214,245]},
	"sump":{"debt":["penitent",248,116,403],"steps":["penitent",644,570,795],
		"culvert":["sentinel",1060,810,1130],"pool":["hound",1400,1324,1530],
		"choir":["wraith",410,311,527,497],"leash":["hound",348,226,415],
		"lost":["penitent",132,77,212],"muzzle":["hound",1529,1382,1582]},
	"court":{"watch":["sentinel",480,318,620],"garrison":["guardian",961,803,1144],
		"porch":["halberdier",1210,1110,1310],"votive":["sister",576,501,615,298]},
	"weir":{"antler":["antler",381,89,865]},
	"kiln":{"pell":["pell",667,145,927]}
}
