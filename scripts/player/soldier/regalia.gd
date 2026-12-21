extends RefCounted
# IDs are local to each slot. Zero restores the base component or an empty hand.
const SLOTS := ["head","chest","arms","legs","boots","weapon","off","ring_l","ring_r","amulet"]
const LABELS := ["Helmet","Chest","Arms","Legs","Boots","Weapon","Off hand","Ring I","Ring II","Amulet"]
const TIERS := ["The Wanderer","Iron Vigil","Cathedral Warden"]
const ITEMS := [
	["Bare head","Vigil sallet","Vault helm"],["Linen","Mail & iron","Fluted plate"],
	["Linen wraps","Iron gloves","Gold vambrace"],["Trousers","Poleyns","Cuisses"],
	["Hide boots","Riveted","Sabatons"],["Empty","Levy sword","Steel edge","Vesper"],
	["Empty","Buckler","Votive shield"],["Empty","Copper","Signet"],
	["Empty","Copper","Signet"],["Empty","Vow","Reliquary"]
]
const LOOKS := [
	[0,0,0,0,0,1,0,0,0,0],
	[1,1,1,1,1,2,0,0,0,0],
	[2,2,2,2,2,3,0,0,0,0],
	[2,0,0,0,0,1,0,0,0,0],
	[0,2,0,1,0,1,0,0,0,0],
	[1,1,2,1,1,2,0,0,0,0],
	[0,2,2,2,2,3,0,0,0,0],
	[1,0,2,1,2,1,1,1,2,2]
]
const MIXES := ["Vault helm","Plate & leather","Mail & gold","Open watch","Three houses"]
var selected := LOOKS[0].duplicate()
var revised := false
var production := false
const LOT := [3,3,3,3,3,0,0,0,0,0]
const LOT_LABELS := ["Lot 47","Prison robe","Worn cuffs","Cut breeches","Bare feet"]
const CUDGEL := 6
const WEAPONS := ["Empty","Keeper's Blade","Wick Shears","Greatsword of the Gate","Tally Knife","Mirror Tine"]
var memory := [2,2,2,2,2,1,1,1,2,1]

func dress(index: int) -> void:
	selected = LOOKS[index].duplicate()

func prisoner(wood:=false) -> void:
	selected = LOT.duplicate()
	if wood: selected[5] = CUDGEL

func outfit(armor: String,weapon_id: int,barefoot: bool) -> void:
	if barefoot and armor.is_empty():
		prisoner()
	else:
		dress({"coat":1,"plate":2}.get(armor,0))
	selected[5] = weapon_id

func cycle(slot: int,delta: int) -> void:
	var options: Array = WEAPONS if revised and slot==5 else ITEMS[slot]
	var count := options.size()+int(production and slot<=5)
	selected[slot] = posmod(selected[slot]+delta,count)
	if selected[slot]:
		memory[slot] = selected[slot]

func toggle(slot: int) -> void:
	if selected[slot]:
		memory[slot] = selected[slot]
		selected[slot] = 0
	else:
		selected[slot] = memory[slot]

func choice(slot: int) -> String:
	if slot==5 and selected[5]==CUDGEL: return "Wooden Baton"
	if slot<5 and selected[slot]==3: return LOT_LABELS[slot]
	if revised and slot==5: return WEAPONS[selected[slot]]
	return ITEMS[slot][selected[slot]]

func visible_part(part: Dictionary) -> bool:
	if part.slot=="body":
		if selected[1]==3 and part.key in ["body_0_belt","body_0_tithe_ribbon"]: return false
		return true
	var index := SLOTS.find(part.slot)
	return index>=0 and selected[index]==int(part.id)

func modifier(slot: int) -> String:
	if not selected[slot]:
		return "Empty"
	if slot==9:
		return "+2 recovery / sec" if selected[slot]==1 else "+6 flask healing"
	return "+5 vitality HP" if selected[slot]==1 else "+5 stamina"

func bonuses() -> Vector4i:
	var stats := Vector4i.ZERO
	for slot in [7,8]:
		if selected[slot]==1:
			stats.x += 5
		elif selected[slot]==2:
			stats.y += 5
	if selected[9]==1:
		stats.z = 2
	elif selected[9]==2:
		stats.w = 6
	return stats
