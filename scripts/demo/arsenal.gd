extends RefCounted

const ATTRIBUTES := ["Vitality","Endurance","Strength","Dexterity","Intelligence","Conviction"]
const PERKS := ["+9 maximum health","+7 stamina and +2 recovery / sec","+3 weapon damage",
	"+5% attack speed","+18% heavy attack force","+12 flask healing"]

# Slot, label, lore, damage or defense, speed, attack reach.
const ITEMS := {
	"blade":["weapon","Keeper's Blade","The plain steel of a flood officer. Balanced.",20,1.0,60],
	"knife":["weapon","Tally Knife","One notch for each debt. Swift and close.",14,1.57,47],
	"great":["weapon","Sluice Greatsword","A lock beam sharpened along one edge.",35,0.73,81],
	"shears":["weapon","Wick Shears","Pell's final offering. Heavy cuts sear fiercely.",32,1.09,73],
	"tine":["weapon","Mirror Tine","A blade of black water. Unnaturally quick.",36,1.32,78],
	"coat":["armor","Lamplighter Mail","Dull brass scales under an oilskin coat.",4,0,0],
	"plate":["armor","Court Harness","The old watch stood fast in boiling wax.",8,0,0],
	"lens":["relic","Surveyor's Lens","Reveals the seam in every armor. +6 damage.",6,0,0],
	"band":["relic","Knot of Breath","A ringer's loop. +20 stamina, +8 recovery / sec.",20,0,0],
	"key":["key","Foundry Key","A crown of five teeth. Opens the Nave's east gate.",0,0,0],
	"tonic":["use","Sunwax","Consume to refill all healing flasks.",0,0,0],
	"draught":["use","Brightwater","Drink to restore full health.",0,0,0]
}

# ID -> title, effect, map position, neighboring IDs. The root is always owned.
const CENTER := Vector2(0,0)
const NODES := {
	"B1":["Rivets","+2 defense",Vector2(-41,14),["B2"]],
	"B2":["Deep Breath","+15 max HP",Vector2(-82,33),["B1","B3","BE","PB"]],
	"B3":["Salt Mail","+2 defense",Vector2(-129,33),["B2","B4"]],
	"B4":["Bell Metal","+34 HP. Rolls cost 5 more.",Vector2(-166,65),["B3"]],
	"E1":["Honed Tip","+3 weapon damage",Vector2(0,-32),["E2"]],
	"E2":["Return Cut","+12% attack speed",Vector2(0,-65),["E1","E3","BE","EP"]],
	"E3":["True Line","+25% stagger dealt",Vector2(0,-96),["E2","E4"]],
	"E4":["Last Inch","+35% damage. Lose 12 max HP.",Vector2(0,-129),["E3"]],
	"P1":["Long Breath","+12 max stamina",Vector2(41,14),["P2"]],
	"P2":["Soft Landing","Rolls cost 4 less",Vector2(82,33),["P1","P3","EP","PB"]],
	"P3":["Reed Step","+10% ground speed",Vector2(129,33),["P2","P4"]],
	"P4":["Skipping Stone","-7 roll cost. Lose 50 ms protection.",Vector2(166,65),["P3"]],
	"BE":["Crossguard","+25% heavy attack force",Vector2(-80,-44),["B2","E2"]],
	"EP":["In Passing","+8% speed and +8 reach",Vector2(80,-44),["E2","P2"]],
	"PB":["Low Arch","+10 HP and +6 stamina / sec",Vector2(0,65),["P2","B2"]]
}
const ROOTS := ["B1","E1","P1"]

static func cost(id: String) -> int:
	return 2 if id.ends_with("4") else 1

static func eligible(id: String, owned: Array) -> bool:
	if owned.has(id) or not NODES.has(id):
		return false
	if ROOTS.has(id):
		return true
	if cost(id)==2:
		for key in owned:
			if cost(key)==2:
				return false
	for edge in NODES[id][3]:
		if owned.has(edge):
			return true
	return false

static func apply_build(g) -> void:
	var p = g.hero
	var stats: Array = g.attributes
	var skills: Array = g.skills
	var weapon: Array = ITEMS.get(g.gear.weapon,["weapon","Bare hands","",8,1.14,32])
	var armor: Array = ITEMS.get(g.gear.armor,["","","",0])
	p.max_hp = 100+9*int(stats[0])+15*int(skills.has("B2"))+34*int(skills.has("B4"))+10*int(skills.has("PB"))-12*int(skills.has("E4"))
	p.max_sp = 100.0+7*int(stats[1])+12*int(skills.has("P1"))+20*int(g.gear.relic=="band")
	p.defense = int(armor[3])+2*int(skills.has("B1"))+2*int(skills.has("B3"))
	p.power_base = roundi((int(weapon[3])+3*int(stats[2])+6*int(g.gear.relic=="lens")+3*int(skills.has("E1")))*(1.35 if skills.has("E4") else 1.0))
	p.speed_factor = float(weapon[4])*(1.0+0.05*int(stats[3])+0.12*int(skills.has("E2")))
	p.reach = int(weapon[5])+8*int(skills.has("EP"))
	p.heavy_bonus = 1.0+0.18*int(stats[4])+0.25*int(skills.has("BE"))+0.2*int(g.gear.weapon=="shears")
	p.flask_value = 46+12*int(stats[5])
	p.move_factor = 1.0+0.1*int(skills.has("P3"))+0.08*int(skills.has("EP"))
	p.stamina_rate = 33+2*int(stats[1])+8*int(g.gear.relic=="band")+6*int(skills.has("PB"))
	p.roll_cost = 24+5*int(skills.has("B4"))-4*int(skills.has("P2"))-7*int(skills.has("P4"))
	p.protection = 0.22 if skills.has("P4") else 0.27
	p.stagger_power = 1.25 if skills.has("E3") else 1.0
	p.health = mini(p.health,p.max_hp)
	p.stamina = minf(p.stamina,p.max_sp)
