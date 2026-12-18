extends RefCounted
const LINES := {
	"barred":["Behind the wire","I can see a bolt. It slides from the other side."],
	"seal":["Royal freight","The grooves spell XLVII. A brass tally fits here."],
	"flood":["Iron screen","The handwheel above lifts this screen."],
	"latch":["Lot 47","The latch is up under the Linen Hall."],
	"sluice":["Lot 47","That pale cloth. I saw it through the press screen."],
	"rubbing":["The rubbed impression","First bell   ·   XLVII   ·   Lower cage","A pressed scale. Rusk signed for the load."],
	"strips":["The catch","Names from the cage. Faces down.","The torn strip has a single thread of blue."],
	"manifest":["Dawn count","XLVII twice. One print is split across the pad.","Mine has a scar at the nail. This is another hand."],
	"aligned":["The edges fit","My torn corner completes the dawn transfer.","Two entries for XLVII. Only one print matches mine."],
	"edrin":["Edrin’s hand","I saw him go down. I came back to strike the number off the door.","You were still asleep.","Two turns through the drawer eye. A short tail."]
}
var g
var speech := ""
var sequence := 1
var last := ""
var note := ""
var note_time := 0.
var left := 0.
var source := Vector2.ZERO

func caption(text: String,secs: float) -> void:
	note = text
	note_time = secs

func dismiss() -> void:
	speech = ""
	left = 0.
	note_time = 0.

func read(key: String) -> void:
	if not LINES.has(key): return
	speech = key
	last = key
	sequence = 1
	source = g.hero.position
	left = 8. if g.second.slow else 5.
	g.second.remember("heard."+speech+".1")
	g.sound.duck = .25

func unsafe() -> bool:
	var room = g.second.place
	return room and room.worker and room.worker.hp>0 and room.worker.state in ["alert","chase","tell","strike"] and absf(room.worker.position.y-g.hero.position.y)<65

func handle() -> bool:
	if unsafe(): return false
	if Input.is_action_just_pressed("recall") and last!="":
		read(last)
		return true
	if speech=="": return false
	if Input.is_action_just_pressed("hush"):
		dismiss()
		return true
	if Input.is_action_just_pressed("accept"):
		g.hero.block_input_tick()
		advance()
		return true
	return false

func advance() -> void:
	sequence += 1
	if sequence>=LINES[speech].size():
		if speech in ["manifest","aligned"]: read("edrin")
		else: dismiss()
	else:
		left = 8. if g.second.slow else 5.
		g.second.remember("heard."+speech+"."+str(sequence))

func update(dt: float) -> void:
	note_time -= dt
	if speech=="" : return
	left -= dt
	if unsafe() or source.distance_to(g.hero.position)>126 or (g.current=="yard" and not g.second.has("dead")): dismiss()
	elif left<=0: advance()
