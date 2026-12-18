extends RefCounted
# A choice belongs to one disposable tree, never to project or user settings.
const LABELS := ["A   Original", "B   Art only", "C   400 ms", "C   367 ms"]
const FLAGS := ["--original", "--poses", "--long-roll", "--candidate"]

static func production(node: Node) -> bool:
	var ancestor := node
	while ancestor:
		if ancestor.has_meta(&"trial_variant"): return false
		if ancestor.has_meta(&"intake_campaign"): return true
		ancestor = ancestor.get_parent()
	var args := OS.get_cmdline_user_args()
	# Keep the original standalone laboratory and its recorded inputs reproducible.
	return "--trial" not in args or "--intake" in args

static func version(node: Node) -> int:
	var ancestor := node
	while ancestor:
		if ancestor.has_meta(&"trial_variant"):
			return clampi(int(ancestor.get_meta(&"trial_variant")),0,3)
		ancestor = ancestor.get_parent()
	var args := OS.get_cmdline_user_args()
	if production(node): return 3
	if "--trial" in args:
		for i in FLAGS.size():
			if FLAGS[i] in args: return i
	return 0

static func revised(node: Node) -> bool:
	return version(node)>0

static func tuned(node: Node) -> bool:
	return version(node)>=2
