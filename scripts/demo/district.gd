extends RefCounted
# Coordinates are local. Exits name their peer and also act as its return anchor.
const WING = preload("res://scripts/count/layout.gd").ROOMS
const ROOMS := {
	"office":WING.office, "archive":WING.archive, "yard":WING.yard,
	"ropewalk":WING.ropewalk, "cistern":WING.cistern, "lift":WING.lift,
	"intake": {
		"name":"The Ninth Intake", "size":Vector2(2240,1000), "tint":"b1c8d8",
		"ledges":[[660,302,340],[1300,302,310]],"ladders":[],"gaps":[],
		"marks":{"office":Vector2(1446,302),"archive":Vector2(896,302),"ropewalk":Vector2(751,920),
			"cistern":Vector2(1150,920),"shelf":Vector2(209,920),"lot47":Vector2(923,302),"witness":Vector2(830,920),"nave":Vector2(1590,302)}
	},
	"nave": {
		"name":"Hollow Nave", "size":Vector2(1320,580), "tint":"ffffff",
		"ledges":[[346,302,240],[191,427,127],[270,364,120],[922,434,111],[1033,373,134]],
		"ladders":[[453,302,500]], "gaps":[],
		"marks":{"market":Vector2(56,500),"loft":Vector2(530,302),"court":Vector2(1264,500),
			"sump":Vector2(884,500),"intake":Vector2(550,500),"font":Vector2(652,500),"bell":Vector2(1080,500)}
	},
	"market": {
		"name":"Wax Market", "size":Vector2(1810,560), "tint":"ffbe9d",
		"ledges":[[38,290,348],[438,354,118],[231,414,160],[960,410,193],[1130,346,178],[1406,418,125]],
		"ladders":[[315,290,480],[1068,410,480]], "gaps":[[772,78]],
		"marks":{"nave":Vector2(1754,480),"loft":Vector2(82,290),"bell":Vector2(148,480),
			"key":Vector2(214,290),"knife":Vector2(1260,346),"coat":Vector2(62,480)}
	},
	"loft": {
		"name":"Rope Loft", "size":Vector2(1250,820), "tint":"a6c7ff",
		"ledges":[[43,288,287],[306,350,125],[403,411,154],[537,474,180],[353,539,163],
			[221,602,105],[528,666,188],[739,602,110],[832,538,116],[916,476,260],[739,348,176],[592,284,116]],
		"ladders":[[611,474,666],[466,411,539],[272,602,740],[1002,476,740],[875,348,538]],
		"gaps":[[340,83]],
		"marks":{"nave":Vector2(620,740),"cell":Vector2(93,288),"market":Vector2(78,740),
			"court":Vector2(1122,476),"bell":Vector2(176,740),"band":Vector2(647,284)}
	},
	"cell": {
		"name":"Saintless Cell", "size":Vector2(756,388), "tint":"bd92de",
		"ledges":[[72,245,161],[254,181,117]],"ladders":[],"gaps":[],
		"marks":{"loft":Vector2(700,308),"lens":Vector2(140,245),"draught":Vector2(320,181)}
	},
	"sump": {
		"name":"Sump Stairs", "size":Vector2(1720,740), "tint":"5b9b9e",
		"ledges":[[645,232,225],[974,292,125],[841,351,127],[610,412,192],[526,474,123],
			[727,535,155],[842,598,135],[186,597,126],[283,534,132],[1360,594,177]],
		"ladders":[[726,232,412],[763,412,535],[901,351,598],[945,598,660]],
		"gaps":[[450,86],[1186,83]],
		"marks":{"nave":Vector2(800,232),"weir":Vector2(56,660),"court":Vector2(1664,660),
			"bell":Vector2(1480,660),"great":Vector2(330,534),"tonic":Vector2(1462,594)}
	},
	"court": {
		"name":"Countercourt", "size":Vector2(1670,560), "tint":"ffcb91",
		"ledges":[[204,419,135],[364,357,128],[480,298,163],[810,420,146],[1034,362,142],[1229,419,173]],
		"ladders":[[548,298,480]],"gaps":[],
		"marks":{"nave":Vector2(56,480),"sump":Vector2(259,480),"bell":Vector2(383,480),
			"loft":Vector2(714,480),"font":Vector2(1448,480),"kiln":Vector2(1614,480),"plate":Vector2(595,298)}
	},
	"kiln": {
		"name":"Kiln Chapel", "size":Vector2(996,394), "tint":"ff7a45",
		"ledges":[],"ladders":[],"gaps":[], "marks":{"court":Vector2(56,314)}
	},
	"weir": {
		"name":"Mirror Weir", "size":Vector2(1076,402), "tint":"69cdde",
		"ledges":[],"ladders":[],"gaps":[], "marks":{"sump":Vector2(1020,322)}
	}
}

const LINKS := {"intake:nave":"intake.bridge", "court:nave":"gate", "court:loft":"lift", "court:sump":"high",
	"loft:market":"low", "cell:loft":"seal"}

static func rule(a: String, b: String) -> String:
	return LINKS.get(a+":"+b,LINKS.get(b+":"+a,""))
