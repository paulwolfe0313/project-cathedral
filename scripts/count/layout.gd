extends RefCounted
# Feet positions in native room pixels. A named peer is also its arrival point.
const ROOMS := {
	"office":{
		"name":"Receiving Office", "size":Vector2(890,380), "tint":"beaf9c",
		"ledges":[], "ladders":[], "gaps":[],
		"marks":{"intake":Vector2(66,300),"rubbing":Vector2(320,300),
			"archive":Vector2(501,300),"ropewalk":Vector2(824,300)}
	},
	"ropewalk":{
		"name":"The Ropewalk", "size":Vector2(1360,900), "tint":"99b0bd",
		"ledges":[[193,218,205],[692,218,668],[193,344,665],
			[220,466,732],[220,592,732],[220,714,732]],
		"ladders":[[344,218,344],[763,218,344],[337,344,820]],
		"gaps":[],
		"marks":{"office":Vector2(300,218),"intake":Vector2(1120,218),"yard":Vector2(1300,218)}
	},
	"yard":{
		"name":"Weigh Yard", "size":Vector2(640,360), "tint":"c6afa0",
		"ledges":[], "ladders":[], "gaps":[],
		"marks":{"ropewalk":Vector2(78,300),"lift":Vector2(586,300)}
	},
	"cistern":{
		"name":"Bell Foundry", "size":Vector2(1240,572), "tint":"80b4b9",
		"ledges":[[0,344,1030]], "ladders":[[245,344,492],[990,344,492]], "gaps":[],
		"marks":{"intake":Vector2(66,344),"shortcut":Vector2(190,492),
			"sluice":Vector2(900,344),"lift":Vector2(1184,492)}
	},
	"lift":{
		"name":"Lift Pit", "size":Vector2(806,680), "tint":"99a6b8",
		"ledges":[[0,300,430],[150,445,280]],
		"ladders":[[226,300,600]], "gaps":[],
		"marks":{"yard":Vector2(65,300),"strips":Vector2(191,300),
			"call_top":Vector2(385,300),"call_low":Vector2(476,600),"cistern":Vector2(746,600)}
	},
	"archive":{
		"name":"Count Room", "size":Vector2(725,380), "tint":"b4a394",
		"ledges":[], "ladders":[], "gaps":[],
		"marks":{"intake":Vector2(65,300),"manifest":Vector2(293,300),
			"pipe":Vector2(459,300),"office":Vector2(660,300)}
	}
}
