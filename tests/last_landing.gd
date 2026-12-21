extends "res://tests/last_route.gd"
# Rehearsal on the actual collision plane, with the guard's feet staged.
func mark(x: float,other: float,sign_x: int) -> void:
	release()
	p.place(Vector2(x,301.9))
	p.last_roll = 0
	p.invulnerable = 0
	p.facing = sign_x
	p.rest()
	foe.play_at(other,-sign_x,"wait",0)
	await wait_ticks(3)

func go(side: int,ticks: int) -> void:
	set_button("move_right",side>0)
	set_button("move_left",side<0)
	await wait_ticks(ticks)
	release()

func run() -> void:
	flags=OS.get_cmdline_user_args()
	if "--trial" not in flags or "--intake" not in flags:
		quit(2)
		return
	await new_campaign()
	await follow_intro(16)
	foe.set_physics_process(false)
	await mark(843,908,1)
	p.stamina=0
	p.exhausted=true
	await tap("attack")
	await tap("power")
	await tap("roll")
	check(foe.hp==40 and p.swing_time==0 and p.rolling<=0 and p.charge==0 and not g.intake.has("hit_light") and not g.intake.has("attempt_heavy") and not g.intake.has("attempt_light"),"exhaustion denies attacks and roll without credit")
	var limits := []
	for side in [-1,1]:
		var wall := 730 if side<0 else 1002
		await mark(wall-56*side,wall-150*side,side)
		await go(side,45)
		limits.append(p.position.x)
		var stop: float=p.position.x
		check((wall-stop)*side>=11 and (wall-stop)*side<16,"landing wall stops walking "+str(side))
		await tap("roll")
		await wait_ticks(23)
		check(absf(p.position.x-stop)<1 and p.is_on_floor(),"paid roll cannot leave landing")
		await mark(wall-82*side,wall-37*side,side)
		await tap("roll")
		await wait_ticks(23)
		print("BLOCKED ",side," ",p.position.x," ",foe.position.x," ",p.body_stop," ",p.stamina)
		check(p.stamina<90 and not p.crossed and (foe.position.x-p.position.x)*side>=17.9,"far landing obstructed, no cross")
		await mark(wall-13*side,wall-47*side,-side)
		var from: float=p.position.x
		await tap("roll")
		await wait_ticks(22)
		print("ESCAPE ",side," ",p.position.x," distance ",absf(p.position.x-from))
		check(p.crossed and p.is_on_floor() and absf(absf(p.position.x-from)-p.ROLL_DISTANCE)<.1,"corner through-roll to supported landing")
		await mark(866-51*side,866,side)
		await go(side,40)
		check((foe.position.x-p.position.x)*side>=17.9,"living body blocks a walk")
		await mark(866-46*side,866,side)
		set_button("jump",true)
		await go(side,51)
		set_button("jump",false)
		await wait_ticks(12)
		print("JUMP ",side," ",p.position)
		check((p.position.x-866)*side>18 and p.health==100,"legal jump clears guard")
	print("LIMITS ",limits," width ",limits[1]-limits[0])
	check(limits[1]-limits[0]>=224 and limits[1]-limits[0]<=280,"wicket and landing in one grounded duel")
	await heavy_rescue()
	await finish()

# Second, fully live trial. Use only the heavy input, then choose Mara
# before the western grille, without examining the transfer.
func heavy_rescue() -> void:
	g.begin(false)
	await wait_ticks(18)
	await tap("hush")
	await wait_ticks(6)
	foe = g.intake.last.guard
	var count := 0
	var next := -1
	var last: int = foe.hp
	for tick in 1350:
		if p.health<=0 or foe.hp<=0: break
		var dx: float=foe.position.x-p.position.x
		var close: bool=absf(dx)>27 or dx*p.facing<0
		set_button("move_left",dx<0 and close)
		set_button("move_right",dx>=0 and close)
		if tick>next+2 and p.swing_time<=0 and p.hurt<=0 and p.recovering<=0 and p.stamina>=32 and not p.exhausted and absf(dx)<40 and g.playing():
			next=tick+24
		set_button("power",tick<next)
		await physics_frame
		if foe.hp!=last:
			count+=1
			print("HEAVY ",tick," ",p.form," ",last-foe.hp," remain ",foe.hp," player ",p.health)
			last=foe.hp
	release()
	check(foe.hp==0 and p.health>0 and not g.intake.has("attempt_light") and g.intake.has("hit_heavy") and count<5,"fewer hits with heavy input alone")
	if foe.hp!=0: return
	await wait_ticks(70)
	await move_to(foe.position.x+14 if foe.position.x<940 else foe.position.x-14)
	await use("search",70)
	await move_to(829)
	await use("mara",100)
	check(g.intake.has("mara") and not g.intake.has("service") and not g.second.has("slip") and not g.intake.watch,"early rescue independent of service and evidence")
