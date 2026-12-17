extends "res://assets/paint.gd"
## Small bitmap lettering, kept on the same integer grid as the sprites.
const GOLD := Color("e3af66")
const IVORY := Color("eedab0")
const SOFT := Color("aba6a6")
const SMALL := {
	"A":[14,17,17,31,17,17,17], "B":[30,17,17,30,17,17,30],
	"C":[15,16,16,16,16,16,15], "D":[30,17,17,17,17,17,30],
	"E":[31,16,16,30,16,16,31], "F":[31,16,16,30,16,16,16],
	"G":[15,16,16,19,17,17,15], "H":[17,17,17,31,17,17,17],
	"I":[14,4,4,4,4,4,14], "L":[16,16,16,16,16,16,31],
	"M":[17,27,21,21,17,17,17], "N":[17,25,25,21,19,19,17],
	"O":[14,17,17,17,17,17,14], "P":[30,17,17,30,16,16,16],
	"R":[30,17,17,30,20,18,17], "S":[15,16,16,14,1,1,30],
	"T":[31,4,4,4,4,4,4], "U":[17,17,17,17,17,17,14],
	"V":[17,17,17,17,17,10,4], "X":[17,17,10,4,10,17,17],
	"Y":[17,17,10,4,4,4,4], "1":[4,12,4,4,4,4,14],
	"4":[2,6,10,18,31,2,2], "<":[2,4,8,16,8,4,2], ">":[8,4,2,1,2,4,8]
}
# Engraved capitals, nine pixels wide.
const LARGE := {
	"G":[126,195,385,384,384,399,387,387,387,195,126],
	"O":[124,198,387,387,387,387,387,387,387,198,124],
	"T":[511,313,49,48,48,48,48,48,48,48,120],
	"H":[455,387,387,387,387,511,387,387,387,387,455],
	"I":[120,48,48,48,48,48,48,48,48,48,120],
	"C":[125,199,385,384,384,384,384,384,385,199,125],
	"R":[508,198,195,195,198,252,216,204,198,195,483]
}


func _word(cx: int, y: int, word: String, ink: Color, spacing := 7, large := false) -> void:
	var glyphs := LARGE if large else SMALL
	var width := 9 if large else 5
	var start := cx - floori(((word.length()-1)*spacing+width)*0.5)
	for i in word.length():
		if word[i] == " ":
			continue
		var letter: Array = glyphs[word[i]]
		for row in letter.size():
			var shade := IVORY.lerp(GOLD,row/10.0) if large else ink
			for col in width:
				if int(letter[row]) & (1 << (width-1-col)):
					box(start+i*spacing+col,y+row,1,1,shade)


func _key(x: int, key: String) -> void:
	var w := key.length()*7 + 9
	box(x,331,w,17,Color("876343"))
	box(x+1,332,w-2,15,Color("191926"))
	box(x+2,333,w-4,1,Color("403642"))
	_word(x+floori(w*0.5),336,key,GOLD)


func _draw() -> void:
	var preview := get_parent()
	_word(320,11,"GOTHIC TORCH",GOLD,13,true)
	_word(174,293,"1X  NATIVE",IVORY,9)
	_word(466,293,"4X  DETAIL",IVORY,9)
	_key(35,"L")
	_word(87,336,"UNLIT" if preview.lit else "RELIGHT",SOFT)
	_key(143,"SPACE")
	_word(218,336,"PAUSE" if preview.native.is_playing() else "PLAY",SOFT)
	_key(410,"<")
	_key(430,">")
	_word(476,336,"FRAME",SOFT)
	_key(533,"ESC")
	_word(591,336,"EXIT",SOFT)
	for i in 8:
		var x := 271+i*14
		var ink := GOLD if preview.native.frame == i else Color("58403a")
		poly([x-4,339,x,335,x+4,339,x,343],ink)
		if preview.native.frame != i:
			box(x-1,338,2,2,Color("090915"))
