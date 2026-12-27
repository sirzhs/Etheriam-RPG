class_name Floor10Builder
extends RefCounted
## Andar 10 — Trono Celestial (v0.17.0): o topo da torre, palacio
## radiante do amanhecer eterno — vila/acampamento do amanhecer
## (zona segura), pontes douradas, jardim das estrelas, observatorio
## celestial, salao do coro, palacio celestial sobre mar de nuvens e
## a arena do trono ao norte, com a Coroa Celestial alem dela.
## Zonas do amanhecer (dawn_zones, alias lit_zones p/ minimapa)
## regeneram HP/MP devagar; o clima alterna amanhecer estrelado e
## aurora dourada. Arte original, organizado, Compatibility/OpenGL.
## Deslocado em +4500 no X; construido sob demanda (boot leve, so o
## Andar 1 no titulo). Torre completa: 10/10 andares jogaveis.

const OFFSET := Vector3(4500, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const COROA_POS := Vector3(0, 0, -86)
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 100.0
const ZONES := {
	"vila_amanhecer": Vector3(0, 0, 56), "pontes_douradas": Vector3(0, 0, 16),
	"jardim_estrelas": Vector3(-50, 0, 18),
	"observatorio": Vector3(50, 0, 18),
	"salao_coro": Vector3(-50, 0, -30),
	"palacio_celestial": Vector3(50, 0, -30),
	"arena_trono": Vector3(0, 0, -58), "portal10": PORTAL_POS,
	"coroa_celestial": COROA_POS,
}
const NPCS := {
	"serena": NPC_POS, "aurelio": Vector3(-8, 0, 50),
	"celina": Vector3(8.5, 0, 62), "orion": Vector3(46, 0, 26),
}
## Zonas do amanhecer seguras: regeneracao leve + leitura clara.
const LIT_ZONES := [
	[Vector3(0, 0, 56), 16.0], [Vector3(-50, 0, -30), 13.0],
	[Vector3(0, 0, 76), 10.0], [Vector3(0, 0, -86), 10.0],
	[Vector3(-50, 0, 18), 12.0], [Vector3(50, 0, 18), 12.0],
	[Vector3(50, 0, -30), 11.0], [Vector3(0, 0, -42), 8.0],
]
## Caminhos principais (minimapa + trilhas do mundo).
const PATHS := [
	[Vector3(0, 0, 78), Vector3(0, 0, -84)],
	[Vector3(-64, 0, 16), Vector3(64, 0, 16)],
	[Vector3(-50, 0, 16), Vector3(-50, 0, -30)],
	[Vector3(50, 0, 16), Vector3(50, 0, -30)],
	[Vector3(-50, 0, -30), Vector3(0, 0, -56)],
	[Vector3(50, 0, -30), Vector3(0, 0, -56)],
]

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "TronoCelestial"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_perimeter(world)
	_village(world)
	_crossroads(world)
	_star_garden(world)
	_observatory(world)
	_choir_hall(world)
	_palace(world)
	_arena(world)
	_dawn_camp(world)
	_golden_arches(world)
	_star_flowers(world)
	_telescope(world)
	_choir_organ(world)
	_palace_facade(world)
	_throne_crown(world)
	_portal(world, PORTAL_POS, "Portal — Domínio Abissal\n(Andar 9)",
		Color(0.78, 0.94, 0.94), "PortalRing10Retorno")
	_crown_shrine(world)
	_sign(world, COROA_POS + Vector3(5.2, 0, 5.2),
		"Coroa Celestial — o topo da torre")
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	var lit: Array = []
	for spec in LIT_ZONES:
		lit.append({"pos": (spec[0] as Vector3) + OFFSET,
			"raio": float(spec[1])})
	var paths: Array = []
	for spec in PATHS:
		paths.append({"a": (spec[0] as Vector3) + OFFSET,
			"b": (spec[1] as Vector3) + OFFSET})
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"coroa_pos": COROA_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"dawn_zones": lit, "lit_zones": lit, "paths": paths,
		"portals": [
			{"id": "portal_f10_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Abismo"}],
		"root": world}

# ------------------------------------------------------------ materiais
static func _marble_mat(tint := Color(0.63, 0.54, 0.63)) -> Material:
	return Prim.tex_mat("stone", tint, Vector2(3, 2.4))

static func _cobble_mat(tint := Color(0.68, 0.59, 0.71)) -> Material:
	return Prim.tex_mat("cobble", tint, Vector2(14, 14), 0.0, 1.0, 0.5)

static func _plaster_mat(tint := Color(0.75, 0.66, 0.76)) -> Material:
	return Prim.tex_mat("plaster", tint, Vector2(2.4, 1.8))

static func _wood_mat(tint := Color(0.69, 0.57, 0.62)) -> Material:
	return Prim.tex_mat("wood_planks", tint, Vector2(2.2, 1.2))

static func _gold_mat() -> Material:
	return Prim.gloss_mat(Color(1.00, 0.86, 0.51), 0.3, 0.65, 0.5)

static func _crystal_mat(color := Color(0.88, 0.59, 0.96)) -> Material:
	return Prim.gloss_mat(color, 0.15, 0.0, 1.25, 0.95)

static func _warm_mat() -> Material:
	return Prim.gloss_mat(Color(1.00, 0.86, 0.56), 0.25, 0.0, 1.7, 0.95)

# ------------------------------------------------------------ base
static func _ground(world: Node3D) -> void:
	# Chao de marmore claro do amanhecer + trilhas douradas.
	var ground := Prim.box_m(world, Vector3(178, 0.5, 198),
		Vector3(0, -0.26, -5), _cobble_mat())
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.static_box(world, Vector3(178, 0.5, 198), Vector3(0, -0.26, -5),
		Color(0.46, 0.40, 0.38, 0))
	for spec in PATHS:
		_path(world, spec[0], spec[1])
	var plaza := Prim.cylinder_m(world, 13.5, 14.2, 0.22,
		Vector3(0, 0.11, 55), _cobble_mat(Color(0.75, 0.65, 0.79)))
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus_m(world, 10.6, 11.0, Vector3(0, 0.26, 55),
		_warm_mat())
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.22)
	# Manchas de jardim e poças de luz entre as pedras.
	var rng := RandomNumberGenerator.new()
	rng.seed = 91616
	for i in range(42):
		var pos := Vector3(rng.randf_range(-80, 80), 0.04,
			rng.randf_range(-90, 80))
		if absf(pos.x) < 5.0 or absf(pos.z - 16.0) < 5.0:
			continue
		var patch := Prim.cylinder_m(world, rng.randf_range(2.2, 4.6),
			rng.randf_range(2.6, 5.2), 0.08, pos,
			Prim.tex_mat("grass",
				Color(0.61, 0.65, 0.67) if i % 3 else Color(0.70, 0.58, 0.72),
				Vector2(3, 3)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Nuvens baixas translucidas (visual, sem colisao).
	for i in range(24):
		var fog := Prim.sphere(world, rng.randf_range(2.6, 5.2),
			Vector3(rng.randf_range(-76, 76), 0.55,
				rng.randf_range(-88, 78)),
			Color(0.77, 0.61, 0.87), 0.3, 0.15)
		fog.scale = Vector3(1.5, 0.28, 1.1)
		fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _path(world: Node3D, from: Vector3, to: Vector3,
		width := 7.0) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.12, width),
		mid + Vector3(0, 0.06, 0), _cobble_mat(Color(0.79, 0.67, 0.84)))
	deck.rotation.y = yaw
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Pontos de luz dourada guiando a trilha do amanhecer.
	var steps := int(length / 5.2)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		for side in [-1.0, 1.0]:
			var perp: Vector3 = Vector3(-dir.normalized().z, 0,
				dir.normalized().x) * float(side) * (width / 2.0 - 0.35)
			var dot := Prim.sphere(world, 0.12, pos + perp + Vector3(0, 0.16, 0),
				Color(1.00, 0.88, 0.58), 1.5)
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _perimeter(world: Node3D) -> void:
	# Muralha de marmore com cristais ao redor do palacio.
	for spec in [[Vector3(-84, 0, -5), Vector3(2.2, 5.2, 190)],
			[Vector3(84, 0, -5), Vector3(2.2, 5.2, 190)],
			[Vector3(0, 0, 86), Vector3(170, 5.2, 2.2)],
			[Vector3(0, 0, -96), Vector3(170, 5.2, 2.2)]]:
		var wall := Prim.box_m(world, spec[1],
			spec[0] + Vector3(0, spec[1].y / 2.0 - 0.4, 0), _marble_mat())
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Prim.static_box(world, spec[1],
			spec[0] + Vector3(0, spec[1].y / 2.0, 0), Color(0.46, 0.40, 0.38, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	for i in range(34):
		var t := -80.0 + i * 4.9
		if i % 5 != 3:
			_crystal(world, Vector3(t, 4.4, 86), 0.55,
				Color(0.88, 0.59, 0.96) if i % 2 else Color(0.66, 0.91, 0.95))
			_crystal(world, Vector3(t, 4.4, -96), 0.55,
				Color(0.97, 0.60, 0.95) if i % 2 else Color(0.88, 0.59, 0.96))
		if i % 4 != 2:
			_crystal(world, Vector3(-84, 4.4, t - 5), 0.5)
			_crystal(world, Vector3(84, 4.4, t - 5), 0.5,
				Color(0.66, 0.91, 0.95))
	for corner in [Vector3(-84, 0, 86), Vector3(84, 0, 86),
			Vector3(-84, 0, -96), Vector3(84, 0, -96)]:
		_spire(world, corner, 1.2)
	# Torres e ilhas flutuantes distantes alem da muralha.
	for spec in [[Vector3(-108, 0, 40), 15.0], [Vector3(110, 0, 24), 17.0],
			[Vector3(-104, 0, -70), 14.0], [Vector3(106, 0, -84), 16.0],
			[Vector3(0, 0, -122), 19.0]]:
		var hill := Prim.cone_m(world, spec[1], spec[1] * 0.95,
			spec[0] + Vector3(0, spec[1] * 0.34, 0),
			Prim.tex_mat("mountain", Color(0.65, 0.56, 0.68), Vector2(3, 2)))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_crystal(world, spec[0] + Vector3(2, spec[1] * 0.72, 1), 1.5)
	for spec in [[Vector3(-70, 17, -70), 5.0], [Vector3(72, 20, -58), 6.0],
			[Vector3(-76, 15, 52), 4.4], [Vector3(68, 18, 66), 5.2],
			[Vector3(0, 24, -108), 7.0]]:
		var isle := Prim.cone_m(world, spec[1], spec[1] * 1.1, spec[0],
			_marble_mat(Color(0.66, 0.57, 0.70)))
		isle.rotation.x = deg_to_rad(180)
		isle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_crystal(world, spec[0] + Vector3(0, spec[1] * 0.45, 0), 0.9,
			Color(0.97, 0.64, 0.95))

static func _spire(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var spire := Node3D.new()
	spire.position = pos
	spire.scale = Vector3.ONE * scale_f
	world.add_child(spire)
	Prim.cylinder_m(spire, 2.2, 3.1, 9.5, Vector3(0, 4.75, 0),
		_marble_mat())
	Prim.torus_m(spire, 2.1, 2.55, Vector3(0, 9.55, 0),
		_crystal_mat()).rotation.x = deg_to_rad(90)
	_crystal(spire, Vector3(0, 9.7, 0), 1.15, Color(0.97, 0.64, 0.95))
	for wy in [3.4, 6.2]:
		Prim.box_m(spire, Vector3(0.62, 1.0, 0.14), Vector3(0, wy, 2.6),
			_warm_mat())
	_banner(spire, Vector3(0, 7.4, 2.8), Color(0.74, 0.53, 0.88))
	Prim.static_box(spire, Vector3(5.6, 9.5, 5.6), Vector3(0, 4.75, 0),
		Color(0.46, 0.40, 0.38, 0))

static func _banner(parent: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder_m(parent, 0.05, 0.05, 2.5, pos + Vector3(0, 0.6, 0),
		_wood_mat()).rotation.z = deg_to_rad(90)
	var cloth := Prim.box_m(parent, Vector3(1.35, 2.3, 0.08), pos,
		Prim.gloss_mat(color, 0.4, 0.0, 0.6, 0.9))
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tip := Prim.cone_m(parent, 0.68, 0.85, pos + Vector3(0, -1.55, 0),
		Prim.gloss_mat(color.darkened(0.1), 0.4, 0.0, 0.55, 0.9))
	tip.rotation.x = deg_to_rad(180)
	tip.scale.z = 0.12
	Prim.sphere(parent, 0.3, pos + Vector3(0, 0.45, 0.09),
		Color(1.00, 0.89, 0.58), 1.3).scale = Vector3(1, 1.25, 0.3)
	Prim.sphere(parent, 0.13, pos + Vector3(0, 0.45, 0.14),
		Color(0.97, 0.64, 0.95), 1.5).scale = Vector3(1, 1, 0.35)

static func _banner_pole(world: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder_m(world, 0.07, 0.1, 5.6, pos + Vector3(0, 2.8, 0),
		_marble_mat(Color(0.67, 0.58, 0.70)))
	Prim.sphere(world, 0.17, pos + Vector3(0, 5.85, 0),
		Color(1.00, 0.89, 0.58), 1.6)
	_banner(world, pos + Vector3(0, 4.15, 0.12), color)

## Lamparina do amanhecer: a luz segura da vila e das trilhas.
static func _lantern(world: Node3D, pos: Vector3,
		with_light := false) -> void:
	Prim.cylinder_m(world, 0.06, 0.09, 2.7, pos + Vector3(0, 1.35, 0),
		_marble_mat(Color(0.66, 0.57, 0.69)))
	Prim.box_m(world, Vector3(0.52, 0.62, 0.52), pos + Vector3(0, 2.95, 0),
		_wood_mat(Color(0.65, 0.55, 0.61)))
	Prim.sphere(world, 0.24, pos + Vector3(0, 2.95, 0),
		Color(1.00, 0.88, 0.57), 1.9, 0.95)
	Prim.cone_m(world, 0.52, 0.46, pos + Vector3(0, 3.48, 0),
		Prim.tex_mat("roof_tiles", Color(0.69, 0.54, 0.80), Vector2(2, 1)))
	Prim.sphere(world, 0.1, pos + Vector3(0, 3.8, 0),
		Color(0.96, 0.67, 0.95), 1.4)
	Prim.soft_disc(world, 1.5, pos + Vector3(0, 0.05, 0), 0.16)
	if with_light:
		var light := OmniLight3D.new()
		light.position = pos + Vector3(0, 3.1, 0)
		light.light_color = Color(1.00, 0.86, 0.58)
		light.omni_range = 13.0
		light.light_energy = 1.15
		world.add_child(light)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.66, 0.56, 0.64))
	Prim.box_m(world, Vector3(3.9, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		_wood_mat(Color(0.81, 0.70, 0.82)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.55, 0.44, 0.55), 32)

static func _dawn_tree(world: Node3D, pos: Vector3,
		scale_f: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	world.add_child(tree)
	var bark := Prim.tex_mat("bark", Color(0.63, 0.54, 0.63), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(tree, 0.22, 0.46, 3.2, Vector3(0, 1.6, 0), bark)
	trunk.rotation.z = deg_to_rad(4)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + 0.45
		var branch := Prim.cylinder_m(tree, 0.045, 0.13, 1.9,
			Vector3(sin(angle) * 0.78, 3.35, cos(angle) * 0.78), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 54.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 54.0)
		Prim.sphere(tree, 0.11,
			Vector3(sin(angle) * 1.5, 3.95, cos(angle) * 1.5),
			Color(0.96, 0.67, 0.95), 1.5)
	# Copa de folhas do amanhecer translucidas.
	var canopy := Prim.sphere_m(tree, 1.5, Vector3(0, 4.1, 0),
		Prim.gloss_mat(Color(0.69, 0.54, 0.84), 0.4, 0.0, 0.55, 0.72))
	canopy.scale = Vector3(1.25, 0.72, 1.25)
	canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.soft_disc(tree, 1.15, Vector3(0, 0.04, 0), 0.22)
	Prim.static_box(tree, Vector3(0.9, 2.6, 0.9), Vector3(0, 1.3, 0),
		Color(0.46, 0.40, 0.38, 0))

static func _crystal(world: Node3D, pos: Vector3, scale_f: float,
		color := Color(0.88, 0.59, 0.96)) -> void:
	var crystal := Node3D.new()
	crystal.position = pos
	crystal.scale = Vector3.ONE * scale_f
	world.add_child(crystal)
	for spec in [[Vector3(0, 0.95, 0), 0.38, 1.9, 0.0],
			[Vector3(0.5, 0.64, 0.24), 0.26, 1.25, -17.0],
			[Vector3(-0.46, 0.55, -0.2), 0.22, 1.05, 15.0]]:
		var shard := Prim.cone_m(crystal, spec[1], spec[2], spec[0],
			_crystal_mat(color))
		shard.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(crystal, 0.12, Vector3(0, 2.0, 0),
		Color(1.00, 0.88, 0.93), 1.8)
	Prim.soft_disc(crystal, 0.85, Vector3(0, 0.04, 0), 0.2)

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.7)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.12, 1.05, 0.12), pos + Vector3(0, 0.52, 0),
			_marble_mat(Color(0.67, 0.58, 0.70)))
		Prim.cone_m(world, 0.13, 0.34, pos + Vector3(0, 1.2, 0),
			_crystal_mat())
	for hy in [0.82, 0.42]:
		var rail := Prim.box_m(world, Vector3(length, 0.09, 0.07),
			(from + to) / 2.0 + Vector3(0, hy, 0),
			_marble_mat(Color(0.66, 0.57, 0.69)))
		rail.rotation.y = -atan2(dir.z, dir.x)

# ------------------------------------------------------------ zonas
static func _dawn_house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color, roof: Color) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	Prim.box_m(house, Vector3(5.8, 0.32, 5.0), Vector3(0, 0.16, 0),
		_marble_mat())
	Prim.box_m(house, Vector3(5.0, 2.9, 4.2), Vector3(0, 1.75, 0),
		_plaster_mat())
	Prim.box_m(house, Vector3(5.2, 0.34, 4.4), Vector3(0, 3.18, 0),
		Prim.tex_mat("cloth", accent, Vector2(3, 0.8)))
	var roof_mesh := Prim.prism_m(house, Vector3(5.7, 1.9, 4.9),
		Vector3(0, 4.25, 0),
		Prim.tex_mat("roof_tiles", roof, Vector2(3, 1.8)))
	roof_mesh.rotation.y = deg_to_rad(90)
	Prim.box_m(house, Vector3(1.0, 2.0, 0.14), Vector3(-0.9, 1.3, 2.14),
		_wood_mat(Color(0.64, 0.53, 0.64)))
	Prim.sphere(house, 0.07, Vector3(-0.55, 1.3, 2.24),
		Color(1.00, 0.89, 0.58), 1.0)
	for wx in [1.0, -1.95]:
		Prim.box_m(house, Vector3(0.82, 0.95, 0.12), Vector3(wx, 2.05, 2.14),
			_warm_mat())
		Prim.box(house, Vector3(0.96, 0.12, 0.18), Vector3(wx, 2.6, 2.16),
			accent)
	Prim.cylinder_m(house, 0.27, 0.36, 1.5, Vector3(1.6, 4.9, -0.8),
		_marble_mat())
	Prim.ambient_particles(house, "FumacaAmanhecer", Vector3(1.6, 6.0, -0.8),
		Vector3(0.3, 0.35, 0.3), Color(0.87, 0.70, 0.94, 0.6),
		12, 2.6, Vector3(0.4, 0.75, 0), Vector3.ZERO, 0.12, true, 22.0)
	_banner(house, Vector3(2.05, 2.5, 2.2), accent)
	_lantern(house, Vector3(-2.4, 0, 2.6))
	Prim.soft_disc(house, 3.5, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(house, Vector3(5.2, 3.6, 4.4), Vector3(0, 1.8, 0),
		Color(0.46, 0.40, 0.38, 0))

static func _village(world: Node3D) -> void:
	# Vila do Amanhecer: acampamento seguro e radiante.
	_dawn_house(world, Vector3(15, 0, 47), deg_to_rad(-16),
		Color(0.74, 0.54, 0.90), Color(0.68, 0.53, 0.82))
	_dawn_house(world, Vector3(-15, 0, 47), deg_to_rad(14),
		Color(0.93, 0.59, 0.89), Color(0.73, 0.53, 0.85))
	_dawn_house(world, Vector3(16, 0, 67), deg_to_rad(168),
		Color(0.61, 0.84, 0.87), Color(0.62, 0.64, 0.84))
	_dawn_house(world, Vector3(-16, 0, 67), deg_to_rad(192),
		Color(1.00, 0.76, 0.52), Color(0.71, 0.54, 0.79))
	# Forja do Aurelio: marmore dourado, fogo do amanhecer e bigorna.
	var forge := Node3D.new()
	forge.position = Vector3(-8, 0.2, 45.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.4, 1.9, 1.8), Vector3(0, 0.95, 0),
		_marble_mat(Color(0.65, 0.56, 0.66)))
	Prim.box(forge, Vector3(1.2, 0.95, 0.2), Vector3(0, 0.76, 0.92),
		Color(0.97, 0.64, 0.95), 1.9)
	Prim.cone_m(forge, 0.44, 1.0, Vector3(0, 0.82, 0.98),
		Prim.gloss_mat(Color(1.00, 0.79, 0.94), 0.3, 0.0, 2.0, 0.9))
	Prim.cylinder_m(forge, 0.32, 0.4, 2.0, Vector3(0.75, 2.6, -0.3),
		_marble_mat())
	Prim.ambient_particles(forge, "FagulhasForjaTrono",
		Vector3(0, 1.5, 0.9), Vector3(0.4, 0.4, 0.3),
		Color(0.99, 0.72, 0.94, 0.95), 16, 1.1,
		Vector3(0.2, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.8, 1.8)
	forge_light.light_color = Color(0.96, 0.67, 0.95)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.1
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-6.1, 0.45, 48.6),
		Color(0.63, 0.54, 0.63))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-6.1, 0.82, 48.6),
		Color(0.81, 0.72, 0.86))
	# Banca da Celina com cristais da aurora.
	Prim.box_m(world, Vector3(2.7, 0.95, 1.0), Vector3(8.5, 0.68, 64.4),
		_wood_mat())
	for i in range(5):
		Prim.box(world, Vector3(0.6, 0.1, 1.8),
			Vector3(7.3 + i * 0.6, 2.66, 64.4),
			Color(0.73, 0.53, 0.86) if i % 2 == 0
				else Color(0.98, 0.86, 0.92))
	for sx in [-1.25, 1.25]:
		Prim.cylinder(world, 0.05, 0.05, 2.45, Vector3(8.5 + sx, 1.42, 64.4),
			Color(0.66, 0.56, 0.66))
	for spec in [[Vector3(7.9, 1.2, 64.3), Color(0.97, 0.60, 0.95)],
			[Vector3(8.5, 1.2, 64.4), Color(0.66, 0.91, 0.95)],
			[Vector3(9.1, 1.2, 64.3), Color(1.00, 0.89, 0.58)]]:
		_crystal(world, spec[0], 0.5, spec[1])
	# Fonte do sol nascente no centro da vila (zona do amanhecer).
	var fountain := Node3D.new()
	fountain.position = Vector3(0, 0.2, 52)
	world.add_child(fountain)
	Prim.cylinder_m(fountain, 2.0, 2.25, 0.65, Vector3(0, 0.32, 0),
		_marble_mat(Color(0.70, 0.62, 0.75)))
	Prim.cylinder_m(fountain, 1.72, 1.72, 0.16, Vector3(0, 0.66, 0),
		Prim.tex_mat("water", Color(0.73, 0.61, 0.94), Vector2(2.4, 2.4),
			0.4, 0.92, 0.15))
	Prim.cylinder_m(fountain, 0.24, 0.38, 1.7, Vector3(0, 1.4, 0),
		_marble_mat(Color(0.73, 0.64, 0.78)))
	Prim.sphere(fountain, 0.55, Vector3(0, 2.75, 0),
		Color(1.00, 0.89, 0.58), 2.0, 0.95)
	Prim.torus_m(fountain, 0.55, 0.72, Vector3(0, 2.75, 0),
		_gold_mat()).rotation.x = deg_to_rad(90)
	Prim.ambient_particles(fountain, "FonteAmanhecer", Vector3(0, 2.9, 0),
		Vector3(0.7, 0.5, 0.7), Color(1.00, 0.91, 0.64, 0.92),
		22, 1.6, Vector3(0, 0.9, 0), Vector3(0, -0.8, 0), 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 0)
	light.light_color = Color(1.00, 0.87, 0.60)
	light.omni_range = 18.0
	light.light_energy = 1.3
	fountain.add_child(light)
	Prim.static_box(fountain, Vector3(4.0, 1.3, 4.0), Vector3(0, 0.65, 0),
		Color(0.46, 0.40, 0.38, 0))
	_banner_pole(world, Vector3(-6, 0, 62), Color(0.74, 0.54, 0.90))
	_banner_pole(world, Vector3(6, 0, 62), Color(0.93, 0.59, 0.89))
	_banner_pole(world, Vector3(-6, 0, 44), Color(0.61, 0.84, 0.87))
	_banner_pole(world, Vector3(6, 0, 44), Color(0.74, 0.54, 0.90))
	_dawn_tree(world, Vector3(-13, 0, 60), 1.25)
	_dawn_tree(world, Vector3(13.5, 0, 56), 1.1)
	for pos in [Vector3(-4, 0.2, 48), Vector3(4, 0.2, 48),
			Vector3(-4, 0.2, 68), Vector3(4, 0.2, 68),
			Vector3(12, 0.2, 52), Vector3(-12, 0.2, 52)]:
		_lantern(world, pos, pos.x == 4.0)
	_sign(world, Vector3(3.4, 0.2, 60), "Vila do Amanhecer")
	_sign(world, Vector3(-3.6, 0, 40), "Pontes Douradas ↓")
	_sign(world, Vector3(3.6, 0, 72), "Portal — Domínio Abissal")

static func _star_pool(world: Node3D, pos: Vector3, radius: float) -> void:
	# Espelho de estrelas: disco luminoso com anel dourado pulsante e
	# fragmentos flutuando (visual; o dano vem das zonas do chefe).
	var rift := Node3D.new()
	rift.position = pos
	world.add_child(rift)
	var disc := Prim.cylinder(rift, radius, radius + 0.4, 0.14,
		Vector3(0, 0.08, 0), Color(0.51, 0.42, 0.52))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(rift, radius + 0.1, radius + 0.5,
		Vector3(0, 0.16, 0), Color(0.97, 0.60, 0.95), 1.5)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	var inner := Prim.torus(rift, radius * 0.55, radius * 0.55 + 0.3,
		Vector3(0, 0.2, 0), Color(0.77, 0.55, 0.94), 1.2)
	inner.rotation.x = deg_to_rad(90)
	inner.scale = Vector3(1, 1, 0.24)
	for i in range(5):
		var angle := TAU * float(i) / 5.0 + radius
		var shard := Prim.cone_m(rift, 0.22, 0.9,
			Vector3(sin(angle) * radius * 0.8, 1.1 + (i % 3) * 0.45,
				cos(angle) * radius * 0.8), _crystal_mat())
		shard.rotation.z = deg_to_rad(sin(angle) * 38.0)
		shard.rotation.x = deg_to_rad(180)
	Prim.ambient_particles(rift, "EstrelasEspelho", Vector3(0, 0.7, 0),
		Vector3(radius * 0.8, 0.8, radius * 0.8),
		Color(0.96, 0.67, 0.95, 0.92), 20, 1.8,
		Vector3(0.2, 0.85, 0), Vector3.ZERO, 0.055, true, 26.0)
	Prim.label3d(rift, "🌀", Vector3(0, 2.6, 0), Color(0.99, 0.74, 0.94), 64)

static func _crossroads(world: Node3D) -> void:
	# Encruzilhada das pontes douradas com casas do amanhecer.
	var accents := [Color(0.74, 0.54, 0.90), Color(0.93, 0.59, 0.89),
		Color(0.61, 0.84, 0.87), Color(1.00, 0.76, 0.52)]
	var houses := [
		[Vector3(-14, 0, 31), deg_to_rad(88)], [Vector3(14, 0, 31), deg_to_rad(-88)],
		[Vector3(-14, 0, 1), deg_to_rad(92)], [Vector3(14, 0, 1), deg_to_rad(-92)],
		[Vector3(-25, 0, 28), deg_to_rad(180)], [Vector3(25, 0, 28), deg_to_rad(180)],
		[Vector3(-25, 0, 4), 0.0], [Vector3(25, 0, 4), 0.0],
		[Vector3(-14, 0, -17), deg_to_rad(90)], [Vector3(14, 0, -17), deg_to_rad(-90)],
		[Vector3(-14, 0, -35), deg_to_rad(88)], [Vector3(14, 0, -35), deg_to_rad(-88)],
	]
	for i in range(houses.size()):
		_dawn_house(world, houses[i][0], houses[i][1],
			accents[i % 4], Color(0.68, 0.54, 0.82))
	_star_pool(world, Vector3(-19, 0, 16), 3.4)
	_star_pool(world, Vector3(19, 0, 16), 3.4)
	_star_pool(world, Vector3(0, 0, -14), 3.8)
	_star_pool(world, Vector3(-9, 0, 34), 2.6)
	_star_pool(world, Vector3(9, 0, -30), 2.8)
	# Rosa dos ventos dourada no cruzamento com cristal da aurora.
	Prim.cylinder_m(world, 3.6, 3.9, 0.24, Vector3(0, 0.12, 16),
		_marble_mat(Color(0.72, 0.61, 0.77)))
	for i in range(4):
		var angle := TAU * float(i) / 4.0
		var point := Prim.cone_m(world, 0.55, 2.7,
			Vector3(sin(angle) * 2.1, 0.32, 16 + cos(angle) * 2.1),
			_gold_mat())
		point.rotation.x = deg_to_rad(90)
		point.rotation.y = angle
		point.scale.y = 0.35
	_crystal(world, Vector3(0, 0.24, 16), 1.35, Color(0.97, 0.60, 0.95))
	for spec in [[Vector3(-7, 0, 23), Color(0.74, 0.54, 0.90)],
			[Vector3(7, 0, 23), Color(0.93, 0.59, 0.89)],
			[Vector3(-7, 0, 9), Color(0.61, 0.84, 0.87)],
			[Vector3(7, 0, 9), Color(0.74, 0.54, 0.90)],
			[Vector3(-7, 0, -24), Color(0.93, 0.59, 0.89)],
			[Vector3(7, 0, -24), Color(0.61, 0.84, 0.87)]]:
		_banner_pole(world, spec[0], spec[1])
	for pos in [Vector3(-4.5, 0, 34), Vector3(4.5, 0, 34),
			Vector3(-30, 0, 20.5), Vector3(30, 0, 20.5),
			Vector3(-30, 0, 11.5), Vector3(30, 0, 11.5),
			Vector3(-4.5, 0, -8), Vector3(4.5, 0, -8),
			Vector3(-4.5, 0, -42), Vector3(4.5, 0, -42)]:
		_lantern(world, pos)
	_sign(world, Vector3(-11, 0, 20), "← Jardim das Estrelas")
	_sign(world, Vector3(11, 0, 20), "Observatório →")
	_sign(world, Vector3(4.2, 0, 24), "Vila do Amanhecer ↑")
	_sign(world, Vector3(4.2, 0, -44), "Arena do Trono ↓")
	_dawn_tree(world, Vector3(-20, 0, 37), 1.15)
	_dawn_tree(world, Vector3(20, 0, -6), 1.2)
	_dawn_tree(world, Vector3(-20, 0, -43), 1.05)

static func _star_garden(world: Node3D) -> void:
	var center := Vector3(-50, 0, 18)
	var disc := Prim.cylinder_m(world, 15.5, 16.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.72, 0.60, 0.77)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Cristal-mae da aurora com satelites e luz propria (zona do amanhecer).
	_crystal(world, center + Vector3(-3, 0, -3), 3.2, Color(0.97, 0.60, 0.95))
	_crystal(world, center + Vector3(3.5, 0, 2), 2.0, Color(0.88, 0.59, 0.96))
	_crystal(world, center + Vector3(-8, 0, 5), 1.6, Color(0.66, 0.91, 0.95))
	_crystal(world, center + Vector3(7, 0, -7), 1.5, Color(1.00, 0.64, 0.88))
	_crystal(world, center + Vector3(-11, 0, -8), 1.2)
	_crystal(world, center + Vector3(11, 0, 8), 1.15, Color(0.66, 0.91, 0.95))
	var light := OmniLight3D.new()
	light.position = center + Vector3(-3, 6.5, -3)
	light.light_color = Color(0.96, 0.67, 0.95)
	light.omni_range = 17.0
	light.light_energy = 1.2
	world.add_child(light)
	# Arco de cristais e cercas do jardim das estrelas.
	for i in range(7):
		var angle := PI * float(i) / 6.0
		_crystal(world, center + Vector3(cos(angle) * 6.5,
			3.4 + sin(angle) * 3.4, 9.5), 0.55,
			Color(0.97, 0.64, 0.95) if i % 2 else Color(0.66, 0.91, 0.95))
	_fence(world, center + Vector3(-14, 0, 12), center + Vector3(-4, 0, 12))
	_fence(world, center + Vector3(4, 0, 12), center + Vector3(14, 0, 12))
	_dawn_tree(world, center + Vector3(12, 0, 10), 1.2)
	_dawn_tree(world, center + Vector3(-13, 0, -9), 1.1)
	_lantern(world, center + Vector3(9, 0, 11), true)
	_lantern(world, center + Vector3(-9, 0, 11))
	_sign(world, center + Vector3(10, 0, 3.4), "Jardim das Estrelas")
	Prim.ambient_particles(world, "EstrelasJardim", center + Vector3(0, 2.6, 0),
		Vector3(11, 2.4, 11), Color(0.99, 0.74, 0.94, 0.92),
		30, 3.4, Vector3(0.5, 0.45, 0.15), Vector3.ZERO, 0.055, true, 32.0)

static func _waterfall(world: Node3D, pos: Vector3, scale_f: float) -> void:
	# Feixe de estrelas: a luz sobe da bacia para a rocha flutuante.
	var fall := Node3D.new()
	fall.position = pos
	fall.scale = Vector3.ONE * scale_f
	world.add_child(fall)
	Prim.cylinder_m(fall, 2.6, 3.1, 0.55, Vector3(0, 0.28, 0),
		_marble_mat(Color(0.70, 0.62, 0.75)))
	Prim.cylinder_m(fall, 2.25, 2.25, 0.18, Vector3(0, 0.6, 0),
		Prim.tex_mat("water", Color(0.70, 0.82, 0.96), Vector2(2.6, 2.6),
			0.5, 0.92, 0.15))
	var column := Prim.cylinder_m(fall, 0.85, 1.15, 7.2,
		Vector3(0, 4.2, 0),
		Prim.gloss_mat(Color(0.70, 0.86, 0.95), 0.12, 0.0, 0.85, 0.5))
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var core := Prim.cylinder_m(fall, 0.42, 0.6, 7.2, Vector3(0, 4.2, 0),
		Prim.gloss_mat(Color(0.94, 0.96, 0.93), 0.12, 0.0, 1.2, 0.62))
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rock := Prim.cone_m(fall, 2.5, 2.8, Vector3(0, 9.2, 0),
		_marble_mat(Color(0.68, 0.59, 0.72)))
	rock.rotation.x = deg_to_rad(180)
	_crystal(fall, Vector3(0, 10.2, 0), 0.95, Color(0.66, 0.91, 0.95))
	Prim.ambient_particles(fall, "FeixeEstrelas", Vector3(0, 1.2, 0),
		Vector3(0.9, 0.8, 0.9), Color(0.85, 0.93, 0.94, 0.95),
		30, 2.6, Vector3(0.1, 2.6, 0.1), Vector3.ZERO, 0.055, true, 30.0)
	Prim.static_box(fall, Vector3(5.4, 1.1, 5.4), Vector3(0, 0.55, 0),
		Color(0.46, 0.40, 0.38, 0))

static func _observatory(world: Node3D) -> void:
	var center := Vector3(50, 0, 18)
	var disc := Prim.cylinder_m(world, 15.5, 16.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.69, 0.63, 0.76)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_waterfall(world, center + Vector3(-4, 0, -4), 1.25)
	_waterfall(world, center + Vector3(7, 0, 4), 0.95)
	_waterfall(world, center + Vector3(-10, 0, 7), 0.8)
	# Lago de espelho raso com flores do amanhecer.
	var lake := Prim.cylinder_m(world, 5.2, 5.6, 0.16,
		center + Vector3(4, 0.14, -9),
		Prim.tex_mat("water", Color(0.67, 0.75, 0.95), Vector2(3, 3),
			0.45, 0.92, 0.15))
	lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(6):
		var angle := TAU * float(i) / 6.0 + 0.4
		Prim.cylinder_m(world, 0.55, 0.6, 0.08,
			center + Vector3(4 + sin(angle) * 3.4, 0.26,
				-9 + cos(angle) * 3.4),
			Prim.tex_mat("grass", Color(0.64, 0.73, 0.72), Vector2(1.4, 1.4)))
		Prim.sphere(world, 0.14,
			center + Vector3(4 + sin(angle) * 3.4, 0.42,
				-9 + cos(angle) * 3.4), Color(1.00, 0.70, 0.94), 1.1)
	var light := OmniLight3D.new()
	light.position = center + Vector3(-4, 6.0, -4)
	light.light_color = Color(0.73, 0.86, 0.95)
	light.omni_range = 16.0
	light.light_energy = 1.1
	world.add_child(light)
	_dawn_tree(world, center + Vector3(12, 0, -10), 1.2)
	_dawn_tree(world, center + Vector3(-13, 0, -6), 1.05)
	_lantern(world, center + Vector3(-9, 0, 11), true)
	_lantern(world, center + Vector3(10, 0, 11))
	_sign(world, center + Vector3(-11, 0, 13.5), "Observatório Celestial")
	Prim.ambient_particles(world, "EstrelasObservatorio", center + Vector3(0, 3.0, 0),
		Vector3(11, 2.6, 11), Color(0.85, 0.92, 0.94, 0.9),
		28, 3.2, Vector3(0.4, 0.6, 0.12), Vector3.ZERO, 0.05, true, 32.0)

static func _choir_hall(world: Node3D) -> void:
	var center := Vector3(-50, 0, -30)
	var disc := Prim.cylinder_m(world, 14.5, 15.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.73, 0.61, 0.78)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Salao do coro: orgao e altar do amanhecer entre pilares.
	var shrine := Node3D.new()
	shrine.position = center + Vector3(-3, 0, -3)
	world.add_child(shrine)
	Prim.box_m(shrine, Vector3(13, 0.5, 10), Vector3(0, 0.25, 0),
		_marble_mat())
	Prim.box_m(shrine, Vector3(11.5, 5.4, 8.5), Vector3(0, 3.2, -0.5),
		_plaster_mat(Color(0.73, 0.63, 0.76)))
	var roof := Prim.prism_m(shrine, Vector3(12.6, 2.4, 9.6),
		Vector3(0, 7.1, -0.5),
		Prim.tex_mat("roof_tiles", Color(0.69, 0.54, 0.83), Vector2(3, 1.8)))
	roof.rotation.y = deg_to_rad(90)
	# Porta com arco de cristais e olho do abismo.
	Prim.box_m(shrine, Vector3(2.2, 3.8, 0.2), Vector3(0, 2.3, 3.82),
		_wood_mat(Color(0.63, 0.52, 0.64)))
	var arch := Prim.torus_m(shrine, 1.25, 1.6, Vector3(0, 4.1, 3.9),
		_crystal_mat(Color(0.97, 0.60, 0.95)))
	arch.scale = Vector3(1, 0.62, 0.4)
	for i in range(7):
		var angle := PI * float(i) / 6.0
		Prim.sphere(shrine, 0.11,
			Vector3(cos(angle) * 1.45, 4.1 + sin(angle) * 0.95, 4.02),
			Color(1.00, 0.89, 0.58), 1.6)
	Prim.sphere(shrine, 0.34, Vector3(0, 2.7, 4.0),
		Color(0.97, 0.60, 0.95), 1.6).scale = Vector3(1.25, 0.8, 0.35)
	Prim.sphere(shrine, 0.15, Vector3(0, 2.7, 4.12),
		Color(0.52, 0.42, 0.52), 0.4).scale = Vector3(0.6, 1.1, 0.3)
	for wx in [-4.2, 4.2]:
		Prim.box_m(shrine, Vector3(1.0, 1.9, 0.14), Vector3(wx, 3.4, 3.82),
			_warm_mat())
	_banner(shrine, Vector3(-6.1, 4.2, 3.9), Color(0.93, 0.59, 0.89))
	_banner(shrine, Vector3(6.1, 4.2, 3.9), Color(0.74, 0.54, 0.90))
	Prim.static_box(shrine, Vector3(12.2, 6.4, 9.2), Vector3(0, 3.2, -0.3),
		Color(0.46, 0.40, 0.38, 0))
	# Altar externo com braseros quentes (zona do amanhecer).
	var altar := Node3D.new()
	altar.position = center + Vector3(6, 0, 6)
	world.add_child(altar)
	Prim.cylinder_m(altar, 2.6, 3.0, 0.4, Vector3(0, 0.2, 0),
		_marble_mat(Color(0.72, 0.61, 0.77)))
	Prim.box_m(altar, Vector3(2.2, 1.0, 1.2), Vector3(0, 0.9, 0),
		_marble_mat(Color(0.74, 0.63, 0.79)))
	Prim.sphere(altar, 0.42, Vector3(0, 1.95, 0),
		Color(1.00, 0.89, 0.58), 2.0, 0.95)
	Prim.torus_m(altar, 0.42, 0.58, Vector3(0, 1.95, 0),
		_gold_mat()).rotation.x = deg_to_rad(90)
	for bx in [-2.2, 2.2]:
		Prim.cylinder_m(altar, 0.34, 0.22, 0.8, Vector3(bx, 0.8, 0.8),
			_marble_mat())
		Prim.cone_m(altar, 0.34, 0.85, Vector3(bx, 1.55, 0.8),
			Prim.gloss_mat(Color(1.00, 0.82, 0.52), 0.3, 0.0, 1.9, 0.9))
	Prim.ambient_particles(altar, "BrasasCoro", Vector3(0, 2.0, 0),
		Vector3(1.6, 0.8, 1.2), Color(1.00, 0.89, 0.61, 0.92),
		20, 1.8, Vector3(0.2, 0.8, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.2, 1.5)
	light.light_color = Color(1.00, 0.87, 0.60)
	light.omni_range = 15.0
	light.light_energy = 1.25
	altar.add_child(light)
	Prim.static_box(altar, Vector3(3.0, 1.6, 2.0), Vector3(0, 0.8, 0),
		Color(0.46, 0.40, 0.38, 0))
	_crystal(world, center + Vector3(10, 0, -8), 1.15)
	_crystal(world, center + Vector3(-12, 0, -7), 0.9, Color(0.66, 0.91, 0.95))
	_star_pool(world, center + Vector3(11, 0, 2), 2.4)
	_dawn_tree(world, center + Vector3(12, 0, 9), 1.25)
	_dawn_tree(world, center + Vector3(-13, 0, 3), 1.05)
	_lantern(world, center + Vector3(8, 0, 10), true)
	_lantern(world, center + Vector3(-8, 0, 9))
	_sign(world, center + Vector3(9, 0, 2), "Salão do Coro")
	Prim.ambient_particles(world, "EstrelasCoro",
		center + Vector3(0, 2.6, 2), Vector3(10, 2.2, 9),
		Color(1.00, 0.86, 0.64, 0.9), 26, 3.0,
		Vector3(0.4, 0.5, 0.1), Vector3.ZERO, 0.05, true, 30.0)

static func _bridge(world: Node3D, from: Vector3, to: Vector3) -> void:
	# Ponte dourada com parapeitos de cristal sobre o mar de nuvens.
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.35, 3.4),
		mid + Vector3(0, 0.55, 0), _marble_mat(Color(0.69, 0.60, 0.73)))
	deck.rotation.y = yaw
	var trim := Prim.box_m(world, Vector3(length, 0.12, 3.7),
		mid + Vector3(0, 0.78, 0),
		Prim.gloss_mat(Color(0.74, 0.55, 0.90), 0.25, 0.1, 0.65, 0.96))
	trim.rotation.y = yaw
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1.0, 1.0]:
		var perp: Vector3 = Vector3(-dir.normalized().z, 0,
			dir.normalized().x) * float(side) * 1.62
		var rail := Prim.box_m(world, Vector3(length, 0.14, 0.14),
			mid + perp + Vector3(0, 1.55, 0), _wood_mat(Color(0.66, 0.56, 0.66)))
		rail.rotation.y = yaw
		var steps := int(length / 2.6)
		for i in range(steps + 1):
			var pos := from + dir * (float(i) / maxf(float(steps), 1.0)) + perp
			Prim.box_m(world, Vector3(0.14, 0.85, 0.14),
				pos + Vector3(0, 1.12, 0), _marble_mat())
			if i % 2 == 0:
				Prim.sphere(world, 0.11, pos + Vector3(0, 1.72, 0),
					Color(1.00, 0.89, 0.58), 1.6)

static func _palace(world: Node3D) -> void:
	var center := Vector3(50, 0, -30)
	# Mar de nuvens sob as pontes do palacio.
	var chasm := Prim.cylinder(world, 16.5, 17.2, 0.2,
		center + Vector3(0, 0.02, 0), Color(0.52, 0.42, 0.55))
	chasm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(world, 15.6, 16.2, center + Vector3(0, 0.18, 0),
		Color(0.97, 0.60, 0.95), 1.3)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	_bridge(world, center + Vector3(-15, 0, 0), center + Vector3(15, 0, 0))
	_bridge(world, center + Vector3(0, 0, 15), center + Vector3(0, 0, -15))
	# Terraco central do palacio com cristal da aurora.
	Prim.cylinder_m(world, 4.2, 4.8, 0.9, center + Vector3(0, 0.45, 0),
		_marble_mat(Color(0.72, 0.61, 0.77)))
	_crystal(world, center + Vector3(0, 0.9, 0), 1.5, Color(0.97, 0.64, 0.95))
	var light := OmniLight3D.new()
	light.position = center + Vector3(0, 4.2, 0)
	light.light_color = Color(0.99, 0.74, 0.94)
	light.omni_range = 15.0
	light.light_energy = 1.15
	world.add_child(light)
	for spec in [center + Vector3(-13, 0, 9), center + Vector3(13, 0, 9),
			center + Vector3(-13, 0, -10), center + Vector3(13, 0, -10)]:
		_star_pool(world, spec, 2.2)
		_crystal(world, spec + Vector3(2.5, 0, 2), 0.85)
	_dawn_tree(world, center + Vector3(-14, 0, 13), 1.15)
	_dawn_tree(world, center + Vector3(14, 0, -13), 1.1)
	_lantern(world, center + Vector3(-8, 0, 13), true)
	_lantern(world, center + Vector3(8, 0, 13))
	_sign(world, center + Vector3(-11, 0, 14.5), "Palácio Celestial")
	Prim.ambient_particles(world, "EstrelasPalacio", center + Vector3(0, 2.4, 0),
		Vector3(13, 2.2, 13), Color(0.98, 0.72, 0.94, 0.9),
		28, 3.2, Vector3(0.5, 0.5, 0.12), Vector3.ZERO, 0.055, true, 32.0)

static func _arena(world: Node3D) -> void:
	var center := Vector3(0, 0, -58)
	# Plataforma circular, pilares partidos e o trono do abismo.
	Prim.cylinder_m(world, 16.5, 17.4, 0.4, center + Vector3(0, 0.2, 0),
		_marble_mat(Color(0.69, 0.60, 0.73)))
	Prim.cylinder_m(world, 13.5, 14.2, 0.4, center + Vector3(0, 0.55, -2),
		_cobble_mat(Color(0.75, 0.63, 0.80)))
	var ring := Prim.torus_m(world, 10.4, 10.9, center + Vector3(0, 0.82, -1),
		_crystal_mat(Color(0.97, 0.60, 0.95)))
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	var inner := Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.8, -1),
		_warm_mat())
	inner.rotation.x = deg_to_rad(90)
	inner.scale = Vector3(1, 1, 0.2)
	_star_pool(world, center + Vector3(-11, 0, 6), 2.5)
	_star_pool(world, center + Vector3(11, 0, 6), 2.5)
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 14.6, 0, -1 + cos(angle) * 13.4)
		var height := 3.2 + (i % 3) * 1.5
		Prim.cylinder_m(world, 0.55, 0.72, height,
			pos + Vector3(0, height / 2.0, 0),
			_marble_mat(Color(0.73, 0.62, 0.78)))
		Prim.box_m(world, Vector3(1.6, 0.42, 1.6), pos + Vector3(0, 0.21, 0),
			_marble_mat())
		if i % 2 == 0:
			_crystal(world, pos + Vector3(0, height + 0.1, 0), 0.7,
				Color(0.97, 0.60, 0.95) if i % 4 == 0 else Color(0.66, 0.91, 0.95))
		Prim.static_box(world, Vector3(1.4, height, 1.4),
			pos + Vector3(0, height / 2.0, 0), Color(0.46, 0.40, 0.38, 0))
	# Trono celestial atras da arena: coroa dourada e asas de marmore.
	var throne := Node3D.new()
	throne.position = center + Vector3(0, 0.75, -13)
	world.add_child(throne)
	Prim.box_m(throne, Vector3(4.6, 0.6, 3.6), Vector3(0, 0.3, 0),
		_marble_mat())
	Prim.box_m(throne, Vector3(3.2, 1.1, 2.6), Vector3(0, 1.1, 0.2),
		Prim.tex_mat("cloth", Color(0.69, 0.52, 0.84), Vector2(2, 1.4)))
	var back := Prim.box_m(throne, Vector3(3.6, 6.4, 0.7),
		Vector3(0, 4.4, -1.35), _marble_mat(Color(0.68, 0.58, 0.72)))
	back.rotation.z = deg_to_rad(-2)
	for sx in [-1.0, 1.0]:
		Prim.box_m(throne, Vector3(0.75, 2.2, 2.6),
			Vector3(sx * 1.95, 1.7, 0.2), _marble_mat())
		Prim.sphere(throne, 0.34, Vector3(sx * 1.95, 3.0, 1.35),
			Color(0.97, 0.64, 0.95), 1.5)
		var spike := Prim.cone_m(throne, 0.34, 2.9,
			Vector3(sx * 1.55, 8.4, -1.35), _crystal_mat(Color(0.97, 0.60, 0.95)))
		spike.rotation.z = deg_to_rad(-sx * 12)
	Prim.cone_m(throne, 0.42, 3.4, Vector3(0, 9.1, -1.35),
		_crystal_mat(Color(1.00, 0.66, 0.94)))
	Prim.sphere(throne, 0.62, Vector3(0, 5.9, -0.92),
		Color(0.97, 0.60, 0.95), 1.7).scale = Vector3(1.3, 0.85, 0.35)
	Prim.sphere(throne, 0.26, Vector3(0, 5.9, -0.78),
		Color(0.52, 0.42, 0.52), 0.4).scale = Vector3(0.55, 1.15, 0.3)
	_banner(throne, Vector3(-3.1, 5.2, -0.8), Color(0.74, 0.54, 0.90))
	_banner(throne, Vector3(3.1, 5.2, -0.8), Color(0.93, 0.59, 0.89))
	var light := OmniLight3D.new()
	light.position = Vector3(0, 5.5, 3)
	light.light_color = Color(0.96, 0.67, 0.95)
	light.omni_range = 17.0
	light.light_energy = 1.2
	throne.add_child(light)
	Prim.static_box(throne, Vector3(5.2, 5.5, 3.6), Vector3(0, 2.75, -0.4),
		Color(0.46, 0.40, 0.38, 0))
	_banner_pole(world, center + Vector3(-6, 0, 13), Color(0.74, 0.54, 0.90))
	_banner_pole(world, center + Vector3(6, 0, 13), Color(0.93, 0.59, 0.89))
	_sign(world, center + Vector3(-9.5, 0, 15), "Arena do Trono")
	_lantern(world, center + Vector3(9.5, 0, 14), true)
	_lantern(world, center + Vector3(-9.5, 0, 14))

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	# Portal do amanhecer: pilares de marmore e anel dourado.
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 4.1, 4.7, 0.42, Vector3(0, 0.21, 0),
		_marble_mat(Color(0.72, 0.61, 0.77)))
	for sx in [-2.1, 2.1]:
		Prim.cylinder_m(portal, 0.44, 0.6, 6.4, Vector3(sx, 3.2, 0),
			_marble_mat(Color(0.73, 0.62, 0.78)))
		Prim.box(portal, Vector3(0.16, 3.9, 0.07), Vector3(sx, 3.0, 0.55),
			color, 1.5)
		_crystal(portal, Vector3(sx, 6.35, 0), 0.62, color)
	var arch := Prim.torus_m(portal, 1.95, 2.32, Vector3(0, 6.05, 0),
		_marble_mat(Color(0.74, 0.63, 0.79)))
	arch.scale = Vector3(1, 0.55, 0.5)
	arch.rotation.z = deg_to_rad(-3)
	var ring := Prim.torus(portal, 1.65, 2.08, Vector3(0, 3.15, 0), color, 1.6)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.6, Vector3(0, 3.15, 0), color, 1.25, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalTrono", Vector3(0, 3.15, 0),
		Vector3(1.4, 1.85, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.55, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.5, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 1.1
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 8.15, 0),
		Color(1.00, 0.93, 0.93), 46)

static func _chibi(world: Node3D, pos: Vector3, npc_name: String,
		cloth: Color, hair_color: Color, icon: String,
		style: String) -> void:
	# Povo do amanhecer chibi: manto claro, pele luminosa, olhos
	# brilhantes e acessorio do oficio. Arte original, leitura clara.
	var npc := Node3D.new()
	npc.position = pos
	npc.rotation.y = deg_to_rad(165)
	npc.name = "NPC" + npc_name.split(",")[0]
	world.add_child(npc)
	var body := Prim.capsule_m(npc, 0.4, 1.3, Vector3(0, 1.02, 0),
		Prim.tex_mat("cloth", cloth, Vector2(2, 1.6)))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var skirt := Prim.cylinder_m(npc, 0.34, 0.52, 0.55, Vector3(0, 0.5, 0),
		Prim.tex_mat("cloth", cloth.darkened(0.12), Vector2(2, 1)))
	skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.torus_m(npc, 0.26, 0.38, Vector3(0, 1.1, 0), _gold_mat()) \
		.rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.24)
	Prim.sphere(npc, 0.34, Vector3(0, 1.96, 0), Color(1.00, 0.90, 0.92))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.1, -0.05), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.96, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.95, 0.345),
			Color(0.97, 0.60, 0.95), 1.0)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 2.0, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.84, 0.27),
			Color(0.96, 0.71, 0.91), 0.35, 0.65)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		var arm := Prim.capsule_m(npc, 0.13, 0.8,
			Vector3(sx * 0.5, 1.25, 0.12),
			Prim.tex_mat("cloth", cloth, Vector2(1.4, 1.2)))
		arm.rotation.z = deg_to_rad(sx * 26)
	match style:
		"guia":
			var hood := Prim.cone_m(npc, 0.48, 0.9, Vector3(0, 2.38, -0.06),
				Prim.tex_mat("cloth", Color(0.69, 0.52, 0.84), Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-7)
			Prim.sphere(npc, 0.1, Vector3(0, 2.32, 0.38),
				Color(1.00, 0.89, 0.58), 1.5)
			# Lanterna guia na mao.
			Prim.box_m(npc, Vector3(0.3, 0.38, 0.3), Vector3(0.58, 0.95, 0.3),
				_wood_mat(Color(0.64, 0.54, 0.63)))
			Prim.sphere(npc, 0.13, Vector3(0.58, 0.95, 0.3),
				Color(1.00, 0.89, 0.58), 1.9)
			Prim.cylinder(npc, 0.03, 0.03, 0.4, Vector3(0.58, 1.3, 0.3),
				Color(0.75, 0.64, 0.71))
		"ferreiro":
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.7, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.12, 0.34),
				Prim.tex_mat("leather", Color(0.66, 0.56, 0.66),
					Vector2(1.4, 1.6)))
			var band := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.24, 0),
				Prim.tex_mat("cloth", Color(0.93, 0.59, 0.89),
					Vector2(3, 0.8)))
			band.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.52, 1.05, 0.2),
				Color(0.70, 0.60, 0.66)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.64, 1.5, 0.2),
				Color(0.80, 0.72, 0.88))
		"mercadora":
			var veil := Prim.cone_m(npc, 0.47, 0.88, Vector3(0, 2.36, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.32, 0.36),
				Color(1.00, 0.89, 0.58), 1.5)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.52, 1.0, 0.14),
				Prim.tex_mat("leather", Color(0.70, 0.58, 0.71),
					Vector2(1.4, 1.4)))
			_crystal(npc, Vector3(-0.52, 1.32, 0.14), 0.42,
				Color(0.97, 0.60, 0.95))
		"guardiao":
			var hat := Prim.cone_m(npc, 0.5, 1.05, Vector3(0, 2.58, -0.04),
				Prim.tex_mat("cloth", Color(0.62, 0.51, 0.75),
					Vector2(2, 1.6)))
			hat.rotation.z = deg_to_rad(-9)
			Prim.torus_m(npc, 0.4, 0.55, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.68, 0.55, 0.85),
					Vector2(3, 0.7))).rotation.x = deg_to_rad(90)
			for sx in [-0.22, 0.05, 0.28]:
				Prim.sphere(npc, 0.055, Vector3(sx, 2.5 + sx * 0.4, 0.34),
					Color(1.00, 0.91, 0.61), 1.4)
			# Cajado com cristal da aurora.
			Prim.cylinder(npc, 0.035, 0.045, 1.9, Vector3(0.56, 1.15, 0.22),
				Color(0.66, 0.56, 0.66))
			_crystal(npc, Vector3(0.56, 2.05, 0.22), 0.45,
				Color(0.97, 0.64, 0.95))
	Prim.ambient_particles(npc, "MotasNPCTrono", Vector3(0, 1.4, 0),
		Vector3(0.55, 0.8, 0.55), Color(0.99, 0.76, 0.94, 0.9),
		12, 1.9, Vector3(0.2, 0.55, 0), Vector3.ZERO, 0.05)
	Prim.label3d(npc, npc_name, Vector3(0, 3.15, 0), Color(1.00, 0.93, 0.93), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.68, 0), Color(1.00, 0.91, 0.61), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["serena"], "Serena, Guia do Amanhecer",
		Color(0.98, 0.72, 0.62), Color(0.98, 0.82, 0.45), "🌅", "guia")
	_chibi(world, NPCS["aurelio"], "Aurélio, Ferreiro Celestial",
		Color(0.95, 0.78, 0.42), Color(0.96, 0.92, 0.85), "🔨", "ferreiro")
	_chibi(world, NPCS["celina"], "Celina, Mercadora da Aurora",
		Color(0.98, 0.62, 0.78), Color(0.72, 0.45, 0.85), "🪙", "mercadora")
	_chibi(world, NPCS["orion"], "Orion, Astrônomo do Coro",
		Color(0.55, 0.78, 1.0), Color(0.92, 0.94, 1.0), "🔭", "guardiao")

static func _ambience(world: Node3D) -> void:
	# Estrelas do amanhecer por zona (modesto) + cristais nas trilhas.
	for center in [Vector3(0, 2.2, 56), Vector3(0, 2.2, 16),
			Vector3(-50, 2.2, 18), Vector3(50, 2.2, 18),
			Vector3(-50, 2.4, -30), Vector3(50, 2.4, -30),
			Vector3(0, 2.6, -58)]:
		Prim.ambient_particles(world, "EstrelasAmanhecer", center,
			Vector3(11, 2.2, 11), Color(0.98, 0.72, 0.94, 0.9),
			26, 3.4, Vector3(0.5, 0.4, 0.12), Vector3.ZERO, 0.055,
			true, 32.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1616
	for i in range(26):
		var pos := Vector3(rng.randf_range(-78, 78), 0,
			rng.randf_range(-90, 80))
		if absf(pos.x) < 6.0 or absf(pos.z - 16.0) < 6.0:
			continue
		_crystal(world, pos, rng.randf_range(0.55, 1.05),
			Color(0.97, 0.60, 0.95) if i % 3 == 0 else
			Color(0.88, 0.59, 0.96) if i % 3 == 1 else Color(0.66, 0.91, 0.95))
	for i in range(14):
		var pos := Vector3(rng.randf_range(-76, 76), 0,
			rng.randf_range(-88, 78))
		if absf(pos.x) < 7.0:
			continue
		_dawn_tree(world, pos, rng.randf_range(0.9, 1.3))

# ------------------------------------------------- marcos do Trono
## Acampamento do amanhecer: tendas da celebracao ao redor da vila.
static func _dawn_camp(world: Node3D) -> void:
	for spec in [[Vector3(-23, 0, 56), Color(0.98, 0.62, 0.55)],
			[Vector3(23, 0, 56), Color(0.55, 0.78, 1)],
			[Vector3(-23, 0, 68), Color(0.98, 0.82, 0.45)],
			[Vector3(23, 0, 44), Color(0.85, 0.65, 1)]]:
		var tent := Node3D.new()
		tent.position = spec[0]
		tent.rotation.y = deg_to_rad(90) if spec[0].x < 0 else deg_to_rad(-90)
		world.add_child(tent)
		var roof := Prim.prism_m(tent, Vector3(4.6, 2.6, 4.2),
			Vector3(0, 1.55, 0),
			Prim.tex_mat("cloth", spec[1], Vector2(2.4, 1.4)))
		roof.rotation.y = deg_to_rad(90)
		Prim.box_m(tent, Vector3(1.1, 1.7, 0.12), Vector3(0, 0.95, 2.12),
			Prim.tex_mat("cloth", Color(0.45, 0.32, 0.5), Vector2(1.4, 1.4)))
		Prim.sphere(tent, 0.16, Vector3(0, 3.05, 0),
			Color(1, 0.85, 0.45), 1.6)
		_banner(tent, Vector3(1.9, 2.2, 2.1), spec[1])
		_lantern(tent, Vector3(-2.2, 0, 2.6))
		Prim.soft_disc(tent, 3.0, Vector3(0, 0.04, 0), 0.18)
		Prim.static_box(tent, Vector3(4.4, 2.6, 4.0), Vector3(0, 1.3, 0),
			Color(0, 0, 0, 0))
	_sign(world, Vector3(0, 0.2, 70), "Acampamento do Amanhecer")

## Arcos dourados das pontes da encruzilhada central.
static func _golden_arches(world: Node3D) -> void:
	for spec in [[Vector3(0, 0, 30), 0.0], [Vector3(0, 0, 2), 0.0],
			[Vector3(-30, 0, 16), PI / 2.0], [Vector3(30, 0, 16), PI / 2.0],
			[Vector3(0, 0, -42), 0.0]]:
		var arch := Node3D.new()
		arch.position = spec[0]
		arch.rotation.y = spec[1]
		world.add_child(arch)
		for sx in [-4.2, 4.2]:
			Prim.cylinder_m(arch, 0.34, 0.48, 5.6, Vector3(sx, 2.8, 0),
				_marble_mat(Color(0.96, 0.9, 0.82)))
			Prim.box_m(arch, Vector3(1.15, 0.5, 1.15), Vector3(sx, 0.25, 0),
				_gold_mat())
			_crystal(arch, Vector3(sx, 5.6, 0), 0.55, Color(1, 0.82, 0.45))
			Prim.static_box(arch, Vector3(1.0, 5.6, 1.0),
				Vector3(sx, 2.8, 0), Color(0, 0, 0, 0))
		var ring := Prim.torus_m(arch, 3.9, 4.35, Vector3(0, 5.5, 0),
			_gold_mat())
		ring.scale = Vector3(1, 0.62, 0.35)
		Prim.sphere(arch, 0.34, Vector3(0, 8.15, 0),
			Color(1, 0.88, 0.5), 1.9)
		_banner(arch, Vector3(-4.2, 3.9, 0.55), Color(0.98, 0.62, 0.55))
		_banner(arch, Vector3(4.2, 3.9, 0.55), Color(0.55, 0.78, 1))

## Flores-estrela do jardim: hastes com estrela luminosa.
static func _star_flowers(world: Node3D) -> void:
	var center := Vector3(-50, 0, 18)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1017
	for i in range(26):
		var pos := center + Vector3(rng.randf_range(-13, 13), 0,
			rng.randf_range(-12, 12))
		if pos.distance_to(center + Vector3(-3, 0, -3)) < 4.0:
			continue
		Prim.cylinder_m(world, 0.035, 0.05, 0.85, pos + Vector3(0, 0.42, 0),
			Prim.tex_mat("foliage", Color(0.45, 0.85, 0.6), Vector2(1, 1)))
		var star := Prim.sphere(world, 0.17, pos + Vector3(0, 0.98, 0),
			Color(1, 0.88, 0.45) if i % 3 else Color(1, 0.72, 0.85), 1.7)
		star.scale = Vector3(1, 1.35, 0.45)
		for k in range(4):
			var ang := TAU * float(k) / 4.0
			var petal := Prim.cone_m(world, 0.07, 0.34,
				pos + Vector3(sin(ang) * 0.2, 0.98 + cos(ang) * 0.2, 0),
				Prim.gloss_mat(Color(1, 0.9, 0.55), 0.3, 0.0, 1.2, 0.95))
			petal.rotation.z = deg_to_rad(-sin(ang) * 90.0)

## Telescopio do observatorio + globo de estrelas.
static func _telescope(world: Node3D) -> void:
	var base := Vector3(60, 0, 8)
	Prim.cylinder_m(world, 2.6, 3.1, 0.5, base + Vector3(0, 0.25, 0),
		_marble_mat(Color(0.94, 0.88, 0.8)))
	for i in range(3):
		var ang := TAU * float(i) / 3.0
		var leg := Prim.cylinder_m(world, 0.09, 0.13, 2.6,
			base + Vector3(sin(ang) * 0.85, 1.35, cos(ang) * 0.85),
			_wood_mat(Color(0.55, 0.42, 0.6)))
		leg.rotation.z = deg_to_rad(sin(ang) * 24.0)
		leg.rotation.x = deg_to_rad(-cos(ang) * 24.0)
	var tube := Prim.cylinder_m(world, 0.42, 0.62, 4.6,
		base + Vector3(0, 3.6, 0), _gold_mat())
	tube.rotation.x = deg_to_rad(-52)
	Prim.torus_m(world, 0.55, 0.72, base + Vector3(0, 5.15, -1.75),
		_marble_mat(Color(0.96, 0.9, 0.82))).rotation.x = deg_to_rad(38)
	Prim.sphere(world, 0.3, base + Vector3(0, 5.3, -1.9),
		Color(0.72, 0.9, 1), 1.5, 0.8)
	var globe := Prim.sphere(world, 1.05, base + Vector3(-3.6, 1.9, 1.6),
		Color(0.35, 0.55, 0.95), 0.9, 0.92)
	globe.scale.y = 0.96
	Prim.torus_m(world, 1.08, 1.2, base + Vector3(-3.6, 1.9, 1.6),
		_gold_mat()).rotation.x = deg_to_rad(90)
	Prim.cylinder_m(world, 0.12, 0.2, 1.0, base + Vector3(-3.6, 0.5, 1.6),
		_marble_mat())
	Prim.label3d(world, "🔭", base + Vector3(0, 6.6, 0),
		Color(1, 0.9, 0.55), 72)
	Prim.static_box(world, Vector3(3.4, 2.6, 3.4), base + Vector3(0, 1.3, 0),
		Color(0, 0, 0, 0))

## Orgao do salao do coro: tubos dourados e sinos.
static func _choir_organ(world: Node3D) -> void:
	var base := Vector3(-50, 0, -17)
	Prim.box_m(world, Vector3(7.6, 0.5, 2.2), base + Vector3(0, 0.25, 0),
		_marble_mat(Color(0.94, 0.88, 0.8)))
	for i in range(9):
		var h := 2.6 + (4 - absi(i - 4)) * 0.85
		Prim.cylinder_m(world, 0.3, 0.38, h,
			base + Vector3(-3.2 + i * 0.8, 0.5 + h / 2.0, -0.4),
			_gold_mat())
		Prim.sphere(world, 0.14,
			base + Vector3(-3.2 + i * 0.8, 0.72 + h, -0.4),
			Color(1, 0.88, 0.5), 1.5)
	Prim.box_m(world, Vector3(4.6, 0.85, 1.1), base + Vector3(0, 0.95, 0.75),
		_wood_mat(Color(0.62, 0.48, 0.66)))
	for i in range(12):
		Prim.box(world, Vector3(0.3, 0.09, 0.72),
			base + Vector3(-2.0 + i * 0.37, 1.42, 0.85),
			Color(1, 0.98, 0.94) if i % 2 == 0 else Color(0.35, 0.28, 0.5))
	for sx in [-4.6, 4.6]:
		Prim.cylinder_m(world, 0.3, 0.42, 4.6, base + Vector3(sx, 2.3, 0),
			_marble_mat(Color(0.96, 0.9, 0.82)))
		var bell := Prim.cone_m(world, 0.62, 1.0, base + Vector3(sx, 5.0, 0),
			_gold_mat())
		bell.rotation.x = deg_to_rad(180)
		Prim.sphere(world, 0.16, base + Vector3(sx, 4.42, 0),
			Color(1, 0.88, 0.5), 1.4)
	Prim.label3d(world, "🎵", base + Vector3(0, 7.6, 0),
		Color(1, 0.9, 0.55), 72)
	Prim.static_box(world, Vector3(8.2, 3.4, 2.6), base + Vector3(0, 1.7, 0),
		Color(0, 0, 0, 0))

## Fachada do palacio celestial: colunas, cupula e vitrais do amanhecer.
static func _palace_facade(world: Node3D) -> void:
	var base := Vector3(50, 0, -44)
	Prim.box_m(world, Vector3(24, 1.0, 6), base + Vector3(0, 0.5, 0),
		_marble_mat(Color(0.95, 0.9, 0.83)))
	Prim.box_m(world, Vector3(20, 8.5, 4.2), base + Vector3(0, 5.2, -1.2),
		_plaster_mat(Color(0.98, 0.92, 0.86)))
	for i in range(7):
		var x := -9.0 + i * 3.0
		Prim.cylinder_m(world, 0.42, 0.55, 8.2, base + Vector3(x, 5.1, 1.6),
			_marble_mat(Color(0.97, 0.92, 0.85)))
		Prim.box_m(world, Vector3(1.15, 0.55, 1.15), base + Vector3(x, 9.45, 1.6),
			_gold_mat())
		if i < 6:
			Prim.box_m(world, Vector3(1.5, 3.6, 0.16),
				base + Vector3(x + 1.5, 5.6, 0.95), _warm_mat())
	Prim.box_m(world, Vector3(21.5, 1.1, 5.6), base + Vector3(0, 9.9, -0.4),
		_gold_mat())
	var dome := Prim.sphere_m(world, 5.2, base + Vector3(0, 10.4, -1.2),
		Prim.tex_mat("roof_tiles", Color(0.98, 0.68, 0.62), Vector2(4, 2)))
	dome.scale = Vector3(1.25, 0.72, 0.8)
	Prim.cone_m(world, 0.5, 2.6, base + Vector3(0, 15.2, -1.2), _gold_mat())
	Prim.sphere(world, 0.42, base + Vector3(0, 16.7, -1.2),
		Color(1, 0.88, 0.5), 2.0)
	for sx in [-11.5, 11.5]:
		Prim.cylinder_m(world, 1.7, 2.2, 10.5, base + Vector3(sx, 5.25, -0.6),
			_marble_mat(Color(0.95, 0.9, 0.83)))
		Prim.cone_m(world, 2.3, 3.4, base + Vector3(sx, 12.2, -0.6),
			Prim.tex_mat("roof_tiles", Color(0.72, 0.82, 1), Vector2(3, 1.6)))
		_crystal(world, base + Vector3(sx, 13.9, -0.6), 0.8,
			Color(1, 0.82, 0.45))
	_banner(world, base + Vector3(-6, 7.4, 2.0), Color(0.98, 0.62, 0.55))
	_banner(world, base + Vector3(6, 7.4, 2.0), Color(0.55, 0.78, 1))
	var light := OmniLight3D.new()
	light.position = base + Vector3(0, 7, 5)
	light.light_color = Color(1, 0.85, 0.55)
	light.omni_range = 20.0
	light.light_energy = 1.25
	world.add_child(light)
	Prim.label3d(world, "Palácio Celestial", base + Vector3(0, 12.6, 2.2),
		Color(1, 0.95, 0.85), 52)
	Prim.static_box(world, Vector3(24, 10, 6), base + Vector3(0, 5, 0),
		Color(0, 0, 0, 0))

## Coroa flutuante sobre o trono da arena + asas de marmore.
static func _throne_crown(world: Node3D) -> void:
	var base := Vector3(0, 0, -71)
	var crown := Node3D.new()
	crown.position = base + Vector3(0, 11.6, 0)
	world.add_child(crown)
	Prim.torus_m(crown, 2.3, 2.85, Vector3.ZERO, _gold_mat()) \
		.rotation.x = deg_to_rad(90)
	for i in range(7):
		var ang := TAU * float(i) / 7.0
		var spike := Prim.cone_m(crown, 0.34, 1.9,
			Vector3(sin(ang) * 2.55, 0.95, cos(ang) * 2.55), _gold_mat())
		spike.rotation.z = deg_to_rad(-sin(ang) * 14.0)
		Prim.sphere(crown, 0.24,
			Vector3(sin(ang) * 2.55, 2.05, cos(ang) * 2.55),
			Color(1, 0.72, 0.85) if i % 2 else Color(0.72, 0.9, 1), 1.7)
	Prim.sphere(crown, 0.62, Vector3(0, 0.4, 0), Color(1, 0.9, 0.55), 2.0)
	for sx in [-1.0, 1.0]:
		for i in range(3):
			var wing := Prim.sphere_m(world, 2.6 - i * 0.45,
				base + Vector3(sx * (4.6 + i * 2.1), 7.6 - i * 1.15, -1.2),
				Prim.gloss_mat(Color(0.98, 0.95, 0.92), 0.35, 0.0, 0.55, 0.96))
			wing.scale = Vector3(1.35, 0.34, 0.55)
			wing.rotation.z = deg_to_rad(-sx * (18 + i * 12))
	var light := OmniLight3D.new()
	light.position = base + Vector3(0, 10, 4)
	light.light_color = Color(1, 0.87, 0.55)
	light.omni_range = 22.0
	light.light_energy = 1.35
	world.add_child(light)

## Santuario da Coroa Celestial alem da arena: o topo da torre.
static func _crown_shrine(world: Node3D) -> void:
	var base := COROA_POS
	Prim.cylinder_m(world, 7.5, 8.4, 0.5, base + Vector3(0, 0.25, 0),
		_marble_mat(Color(0.96, 0.91, 0.84)))
	var ring := Prim.torus_m(world, 5.6, 6.1, base + Vector3(0, 0.55, 0),
		_gold_mat())
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	Prim.cylinder_m(world, 1.5, 2.1, 2.2, base + Vector3(0, 1.6, 0),
		_marble_mat(Color(0.97, 0.92, 0.86)))
	var crown := Node3D.new()
	crown.position = base + Vector3(0, 4.6, 0)
	world.add_child(crown)
	Prim.torus_m(crown, 1.7, 2.15, Vector3.ZERO, _gold_mat()) \
		.rotation.x = deg_to_rad(90)
	for i in range(7):
		var ang := TAU * float(i) / 7.0
		Prim.cone_m(crown, 0.3, 1.7,
			Vector3(sin(ang) * 1.9, 0.85, cos(ang) * 1.9), _gold_mat())
		Prim.sphere(crown, 0.22,
			Vector3(sin(ang) * 1.9, 1.85, cos(ang) * 1.9),
			Color(1, 0.72, 0.85) if i % 2 else Color(0.72, 0.9, 1), 1.8)
	Prim.sphere(crown, 0.55, Vector3(0, 0.3, 0), Color(1, 0.9, 0.55), 2.1)
	for sx in [-5.4, 5.4]:
		_banner_pole(world, base + Vector3(sx, 0, 3.4),
			Color(0.98, 0.62, 0.55) if sx < 0 else Color(0.55, 0.78, 1))
		_lantern(world, base + Vector3(sx, 0, -3.4), sx > 0)
	Prim.ambient_particles(world, "EstrelasCoroa", base + Vector3(0, 3.4, 0),
		Vector3(5, 2.4, 5), Color(1, 0.9, 0.58, 0.95), 36, 3.2,
		Vector3(0.3, 0.7, 0.1), Vector3.ZERO, 0.06, true, 34.0)
	var light := OmniLight3D.new()
	light.position = base + Vector3(0, 5.5, 2.5)
	light.light_color = Color(1, 0.87, 0.55)
	light.omni_range = 18.0
	light.light_energy = 1.4
	world.add_child(light)
	Prim.label3d(world, "👑 Coroa Celestial", base + Vector3(0, 8.6, 0),
		Color(1, 0.95, 0.85), 54)
	Prim.static_box(world, Vector3(3.6, 3.2, 3.6), base + Vector3(0, 1.6, 0),
		Color(0, 0, 0, 0))
