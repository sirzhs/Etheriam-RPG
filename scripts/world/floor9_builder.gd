class_name Floor9Builder
extends RefCounted
## Andar 9 — Dominio Abissal (v0.16.0): abismo escuro mas legivel —
## vila das sombras iluminada por lanternas quentes (zona segura),
## fendas do vazio, jardim de cristais violeta, cachoeiras invertidas,
## santuario umbral, pontes de obsidiana sobre o abismo e a arena do
## Senhor Abissal ao norte, onde o portal selado do Andar 10 espera.
## A mecanica de luz e leve: a lanterna do jogador ilumina ao redor e
## as zonas iluminadas (lit_zones) regeneram devagar; fora delas o
## andar continua legivel (nunca breu total). Arte original,
## organizado, Compatibility/OpenGL. Deslocado em +4000 no X;
## construido sob demanda (boot leve, so o Andar 1 no titulo).

const OFFSET := Vector3(4000, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const PORTAL10_POS := Vector3(0, 0, -86)
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 100.0
const ZONES := {
	"vila_sombras": Vector3(0, 0, 56), "fendas_vazio": Vector3(0, 0, 16),
	"cristais_violeta": Vector3(-50, 0, 18),
	"cachoeiras_invertidas": Vector3(50, 0, 18),
	"santuario_umbral": Vector3(-50, 0, -30),
	"pontes_obsidiana": Vector3(50, 0, -30),
	"arena_abissal": Vector3(0, 0, -58), "portal9": PORTAL_POS,
	"portal10": PORTAL10_POS,
}
const NPCS := {
	"vesper": NPC_POS, "morvain": Vector3(-8, 0, 50),
	"umbra": Vector3(8.5, 0, 62), "noctis": Vector3(-46, 0, 26),
}
## Zonas iluminadas seguras: regeneracao leve + leitura clara.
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
	world.name = "DominioAbissal"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_perimeter(world)
	_village(world)
	_rifts(world)
	_crystal_garden(world)
	_waterfalls(world)
	_shrine(world)
	_bridges(world)
	_arena(world)
	_portal(world, PORTAL_POS, "Portal — Reino Esquecido\n(Andar 8)",
		Color(0.62, 0.9, 1), "PortalRing9Retorno")
	_portal(world, PORTAL10_POS, "Portal — Andar 10",
		Color(0.85, 0.45, 1), "PortalRing10")
	_sign(world, PORTAL10_POS + Vector3(5.2, 0, 5.2),
		"Selado: o Senhor Abissal guarda a passagem")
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
		"portal10_pos": PORTAL10_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"lit_zones": lit, "paths": paths,
		"portals": [
			{"id": "portal_f9_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Reino"},
			{"id": "portal_f9_f10", "pos": PORTAL10_POS + OFFSET,
				"rotulo": "Portal — Andar 10"}],
		"root": world}

# ------------------------------------------------------------ materiais
static func _obsidian_mat(tint := Color(0.3, 0.27, 0.44)) -> Material:
	return Prim.tex_mat("stone", tint, Vector2(3, 2.4))

static func _cobble_mat(tint := Color(0.4, 0.36, 0.58)) -> Material:
	return Prim.tex_mat("cobble", tint, Vector2(14, 14), 0.0, 1.0, 0.5)

static func _plaster_mat(tint := Color(0.52, 0.47, 0.68)) -> Material:
	return Prim.tex_mat("plaster", tint, Vector2(2.4, 1.8))

static func _wood_mat(tint := Color(0.4, 0.32, 0.44)) -> Material:
	return Prim.tex_mat("wood_planks", tint, Vector2(2.2, 1.2))

static func _gold_mat() -> Material:
	return Prim.gloss_mat(Color(0.95, 0.76, 0.34), 0.3, 0.65, 0.5)

static func _crystal_mat(color := Color(0.72, 0.42, 1)) -> Material:
	return Prim.gloss_mat(color, 0.15, 0.0, 1.25, 0.95)

static func _warm_mat() -> Material:
	return Prim.gloss_mat(Color(1, 0.78, 0.42), 0.25, 0.0, 1.7, 0.95)

# ------------------------------------------------------------ base
static func _ground(world: Node3D) -> void:
	# Chao de obsidiana indigo (escuro, mas legivel) + trilhas claras.
	var ground := Prim.box_m(world, Vector3(178, 0.5, 198),
		Vector3(0, -0.26, -5), _cobble_mat())
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.static_box(world, Vector3(178, 0.5, 198), Vector3(0, -0.26, -5),
		Color(0, 0, 0, 0))
	for spec in PATHS:
		_path(world, spec[0], spec[1])
	var plaza := Prim.cylinder_m(world, 13.5, 14.2, 0.22,
		Vector3(0, 0.11, 55), _cobble_mat(Color(0.52, 0.46, 0.72)))
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus_m(world, 10.6, 11.0, Vector3(0, 0.26, 55),
		_warm_mat())
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.22)
	# Manchas de musgo umbral e poças do vazio entre as pedras.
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
				Color(0.3, 0.42, 0.52) if i % 3 else Color(0.42, 0.34, 0.6),
				Vector2(3, 3)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Bruma violeta baixa translucida (visual, sem colisao).
	for i in range(24):
		var fog := Prim.sphere(world, rng.randf_range(2.6, 5.2),
			Vector3(rng.randf_range(-76, 76), 0.55,
				rng.randf_range(-88, 78)),
			Color(0.55, 0.42, 0.85), 0.3, 0.15)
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
		mid + Vector3(0, 0.06, 0), _cobble_mat(Color(0.58, 0.5, 0.8)))
	deck.rotation.y = yaw
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Pontos de luz quente guiando a trilha na escuridao.
	var steps := int(length / 5.2)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		for side in [-1.0, 1.0]:
			var perp: Vector3 = Vector3(-dir.normalized().z, 0,
				dir.normalized().x) * float(side) * (width / 2.0 - 0.35)
			var dot := Prim.sphere(world, 0.12, pos + perp + Vector3(0, 0.16, 0),
				Color(1, 0.8, 0.45), 1.5)
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _perimeter(world: Node3D) -> void:
	# Parede de obsidiana com cristais ao redor do dominio.
	for spec in [[Vector3(-84, 0, -5), Vector3(2.2, 5.2, 190)],
			[Vector3(84, 0, -5), Vector3(2.2, 5.2, 190)],
			[Vector3(0, 0, 86), Vector3(170, 5.2, 2.2)],
			[Vector3(0, 0, -96), Vector3(170, 5.2, 2.2)]]:
		var wall := Prim.box_m(world, spec[1],
			spec[0] + Vector3(0, spec[1].y / 2.0 - 0.4, 0), _obsidian_mat())
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Prim.static_box(world, spec[1],
			spec[0] + Vector3(0, spec[1].y / 2.0, 0), Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	for i in range(34):
		var t := -80.0 + i * 4.9
		if i % 5 != 3:
			_crystal(world, Vector3(t, 4.4, 86), 0.55,
				Color(0.72, 0.42, 1) if i % 2 else Color(0.45, 0.85, 1))
			_crystal(world, Vector3(t, 4.4, -96), 0.55,
				Color(0.85, 0.45, 1) if i % 2 else Color(0.72, 0.42, 1))
		if i % 4 != 2:
			_crystal(world, Vector3(-84, 4.4, t - 5), 0.5)
			_crystal(world, Vector3(84, 4.4, t - 5), 0.5,
				Color(0.45, 0.85, 1))
	for corner in [Vector3(-84, 0, 86), Vector3(84, 0, 86),
			Vector3(-84, 0, -96), Vector3(84, 0, -96)]:
		_spire(world, corner, 1.2)
	# Agulhas e ilhas flutuantes distantes alem da parede.
	for spec in [[Vector3(-108, 0, 40), 15.0], [Vector3(110, 0, 24), 17.0],
			[Vector3(-104, 0, -70), 14.0], [Vector3(106, 0, -84), 16.0],
			[Vector3(0, 0, -122), 19.0]]:
		var hill := Prim.cone_m(world, spec[1], spec[1] * 0.95,
			spec[0] + Vector3(0, spec[1] * 0.34, 0),
			Prim.tex_mat("mountain", Color(0.34, 0.3, 0.52), Vector2(3, 2)))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_crystal(world, spec[0] + Vector3(2, spec[1] * 0.72, 1), 1.5)
	for spec in [[Vector3(-70, 17, -70), 5.0], [Vector3(72, 20, -58), 6.0],
			[Vector3(-76, 15, 52), 4.4], [Vector3(68, 18, 66), 5.2],
			[Vector3(0, 24, -108), 7.0]]:
		var isle := Prim.cone_m(world, spec[1], spec[1] * 1.1, spec[0],
			_obsidian_mat(Color(0.36, 0.32, 0.55)))
		isle.rotation.x = deg_to_rad(180)
		isle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_crystal(world, spec[0] + Vector3(0, spec[1] * 0.45, 0), 0.9,
			Color(0.85, 0.5, 1))

static func _spire(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var spire := Node3D.new()
	spire.position = pos
	spire.scale = Vector3.ONE * scale_f
	world.add_child(spire)
	Prim.cylinder_m(spire, 2.2, 3.1, 9.5, Vector3(0, 4.75, 0),
		_obsidian_mat())
	Prim.torus_m(spire, 2.1, 2.55, Vector3(0, 9.55, 0),
		_crystal_mat()).rotation.x = deg_to_rad(90)
	_crystal(spire, Vector3(0, 9.7, 0), 1.15, Color(0.85, 0.5, 1))
	for wy in [3.4, 6.2]:
		Prim.box_m(spire, Vector3(0.62, 1.0, 0.14), Vector3(0, wy, 2.6),
			_warm_mat())
	_banner(spire, Vector3(0, 7.4, 2.8), Color(0.5, 0.3, 0.85))
	Prim.static_box(spire, Vector3(5.6, 9.5, 5.6), Vector3(0, 4.75, 0),
		Color(0, 0, 0, 0))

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
		Color(1, 0.82, 0.45), 1.3).scale = Vector3(1, 1.25, 0.3)
	Prim.sphere(parent, 0.13, pos + Vector3(0, 0.45, 0.14),
		Color(0.85, 0.5, 1), 1.5).scale = Vector3(1, 1, 0.35)

static func _banner_pole(world: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder_m(world, 0.07, 0.1, 5.6, pos + Vector3(0, 2.8, 0),
		_obsidian_mat(Color(0.38, 0.34, 0.56)))
	Prim.sphere(world, 0.17, pos + Vector3(0, 5.85, 0),
		Color(1, 0.82, 0.45), 1.6)
	_banner(world, pos + Vector3(0, 4.15, 0.12), color)

## Lanterna quente: a luz segura da vila e das trilhas.
static func _lantern(world: Node3D, pos: Vector3,
		with_light := false) -> void:
	Prim.cylinder_m(world, 0.06, 0.09, 2.7, pos + Vector3(0, 1.35, 0),
		_obsidian_mat(Color(0.36, 0.32, 0.54)))
	Prim.box_m(world, Vector3(0.52, 0.62, 0.52), pos + Vector3(0, 2.95, 0),
		_wood_mat(Color(0.34, 0.28, 0.42)))
	Prim.sphere(world, 0.24, pos + Vector3(0, 2.95, 0),
		Color(1, 0.8, 0.44), 1.9, 0.95)
	Prim.cone_m(world, 0.52, 0.46, pos + Vector3(0, 3.48, 0),
		Prim.tex_mat("roof_tiles", Color(0.42, 0.3, 0.72), Vector2(2, 1)))
	Prim.sphere(world, 0.1, pos + Vector3(0, 3.8, 0),
		Color(0.85, 0.55, 1), 1.4)
	Prim.soft_disc(world, 1.5, pos + Vector3(0, 0.05, 0), 0.16)
	if with_light:
		var light := OmniLight3D.new()
		light.position = pos + Vector3(0, 3.1, 0)
		light.light_color = Color(1, 0.78, 0.46)
		light.omni_range = 13.0
		light.light_energy = 1.15
		world.add_child(light)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.36, 0.3, 0.46))
	Prim.box_m(world, Vector3(3.9, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		_wood_mat(Color(0.62, 0.55, 0.78)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.16, 0.1, 0.3), 32)

static func _shadow_tree(world: Node3D, pos: Vector3,
		scale_f: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	world.add_child(tree)
	var bark := Prim.tex_mat("bark", Color(0.3, 0.26, 0.44), Vector2(1.2, 2.2))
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
			Color(0.85, 0.55, 1), 1.5)
	# Copa de folhas umbrais translucidas.
	var canopy := Prim.sphere_m(tree, 1.5, Vector3(0, 4.1, 0),
		Prim.gloss_mat(Color(0.42, 0.3, 0.78), 0.4, 0.0, 0.55, 0.72))
	canopy.scale = Vector3(1.25, 0.72, 1.25)
	canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.soft_disc(tree, 1.15, Vector3(0, 0.04, 0), 0.22)
	Prim.static_box(tree, Vector3(0.9, 2.6, 0.9), Vector3(0, 1.3, 0),
		Color(0, 0, 0, 0))

static func _crystal(world: Node3D, pos: Vector3, scale_f: float,
		color := Color(0.72, 0.42, 1)) -> void:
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
		Color(0.95, 0.85, 1), 1.8)
	Prim.soft_disc(crystal, 0.85, Vector3(0, 0.04, 0), 0.2)

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.7)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.12, 1.05, 0.12), pos + Vector3(0, 0.52, 0),
			_obsidian_mat(Color(0.38, 0.34, 0.56)))
		Prim.cone_m(world, 0.13, 0.34, pos + Vector3(0, 1.2, 0),
			_crystal_mat())
	for hy in [0.82, 0.42]:
		var rail := Prim.box_m(world, Vector3(length, 0.09, 0.07),
			(from + to) / 2.0 + Vector3(0, hy, 0),
			_obsidian_mat(Color(0.36, 0.32, 0.54)))
		rail.rotation.y = -atan2(dir.z, dir.x)

# ------------------------------------------------------------ zonas
static func _shadow_house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color, roof: Color) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	Prim.box_m(house, Vector3(5.8, 0.32, 5.0), Vector3(0, 0.16, 0),
		_obsidian_mat())
	Prim.box_m(house, Vector3(5.0, 2.9, 4.2), Vector3(0, 1.75, 0),
		_plaster_mat())
	Prim.box_m(house, Vector3(5.2, 0.34, 4.4), Vector3(0, 3.18, 0),
		Prim.tex_mat("cloth", accent, Vector2(3, 0.8)))
	var roof_mesh := Prim.prism_m(house, Vector3(5.7, 1.9, 4.9),
		Vector3(0, 4.25, 0),
		Prim.tex_mat("roof_tiles", roof, Vector2(3, 1.8)))
	roof_mesh.rotation.y = deg_to_rad(90)
	Prim.box_m(house, Vector3(1.0, 2.0, 0.14), Vector3(-0.9, 1.3, 2.14),
		_wood_mat(Color(0.32, 0.26, 0.46)))
	Prim.sphere(house, 0.07, Vector3(-0.55, 1.3, 2.24),
		Color(1, 0.82, 0.45), 1.0)
	for wx in [1.0, -1.95]:
		Prim.box_m(house, Vector3(0.82, 0.95, 0.12), Vector3(wx, 2.05, 2.14),
			_warm_mat())
		Prim.box(house, Vector3(0.96, 0.12, 0.18), Vector3(wx, 2.6, 2.16),
			accent)
	Prim.cylinder_m(house, 0.27, 0.36, 1.5, Vector3(1.6, 4.9, -0.8),
		_obsidian_mat())
	Prim.ambient_particles(house, "FumacaAbissal", Vector3(1.6, 6.0, -0.8),
		Vector3(0.3, 0.35, 0.3), Color(0.72, 0.58, 0.98, 0.6),
		12, 2.6, Vector3(0.4, 0.75, 0), Vector3.ZERO, 0.12, true, 22.0)
	_banner(house, Vector3(2.05, 2.5, 2.2), accent)
	_lantern(house, Vector3(-2.4, 0, 2.6))
	Prim.soft_disc(house, 3.5, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(house, Vector3(5.2, 3.6, 4.4), Vector3(0, 1.8, 0),
		Color(0, 0, 0, 0))

static func _village(world: Node3D) -> void:
	# Vila das Sombras: acampamento seguro e bem iluminado.
	_shadow_house(world, Vector3(15, 0, 47), deg_to_rad(-16),
		Color(0.5, 0.32, 0.88), Color(0.4, 0.28, 0.74))
	_shadow_house(world, Vector3(-15, 0, 47), deg_to_rad(14),
		Color(0.78, 0.42, 0.9), Color(0.48, 0.3, 0.8))
	_shadow_house(world, Vector3(16, 0, 67), deg_to_rad(168),
		Color(0.36, 0.72, 0.85), Color(0.34, 0.44, 0.78))
	_shadow_house(world, Vector3(-16, 0, 67), deg_to_rad(192),
		Color(0.92, 0.62, 0.34), Color(0.44, 0.3, 0.7))
	# Forja do Morvain: obsidiana, fogo violeta e bigorna.
	var forge := Node3D.new()
	forge.position = Vector3(-8, 0.2, 45.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.4, 1.9, 1.8), Vector3(0, 0.95, 0),
		_obsidian_mat(Color(0.34, 0.3, 0.5)))
	Prim.box(forge, Vector3(1.2, 0.95, 0.2), Vector3(0, 0.76, 0.92),
		Color(0.85, 0.5, 1), 1.9)
	Prim.cone_m(forge, 0.44, 1.0, Vector3(0, 0.82, 0.98),
		Prim.gloss_mat(Color(0.95, 0.72, 1), 0.3, 0.0, 2.0, 0.9))
	Prim.cylinder_m(forge, 0.32, 0.4, 2.0, Vector3(0.75, 2.6, -0.3),
		_obsidian_mat())
	Prim.ambient_particles(forge, "FagulhasForjaAbissal",
		Vector3(0, 1.5, 0.9), Vector3(0.4, 0.4, 0.3),
		Color(0.9, 0.62, 1, 0.95), 16, 1.1,
		Vector3(0.2, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.8, 1.8)
	forge_light.light_color = Color(0.85, 0.55, 1)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.1
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-6.1, 0.45, 48.6),
		Color(0.3, 0.27, 0.44))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-6.1, 0.82, 48.6),
		Color(0.62, 0.58, 0.85))
	# Banca da Umbra com cristais do vazio.
	Prim.box_m(world, Vector3(2.7, 0.95, 1.0), Vector3(8.5, 0.68, 64.4),
		_wood_mat())
	for i in range(5):
		Prim.box(world, Vector3(0.6, 0.1, 1.8),
			Vector3(7.3 + i * 0.6, 2.66, 64.4),
			Color(0.48, 0.3, 0.82) if i % 2 == 0
				else Color(0.9, 0.82, 0.98))
	for sx in [-1.25, 1.25]:
		Prim.cylinder(world, 0.05, 0.05, 2.45, Vector3(8.5 + sx, 1.42, 64.4),
			Color(0.36, 0.3, 0.5))
	for spec in [[Vector3(7.9, 1.2, 64.3), Color(0.85, 0.45, 1)],
			[Vector3(8.5, 1.2, 64.4), Color(0.45, 0.85, 1)],
			[Vector3(9.1, 1.2, 64.3), Color(1, 0.82, 0.45)]]:
		_crystal(world, spec[0], 0.5, spec[1])
	# Fonte da lanterna-mor no centro da vila (luz segura).
	var fountain := Node3D.new()
	fountain.position = Vector3(0, 0.2, 52)
	world.add_child(fountain)
	Prim.cylinder_m(fountain, 2.0, 2.25, 0.65, Vector3(0, 0.32, 0),
		_obsidian_mat(Color(0.44, 0.4, 0.64)))
	Prim.cylinder_m(fountain, 1.72, 1.72, 0.16, Vector3(0, 0.66, 0),
		Prim.tex_mat("water", Color(0.5, 0.42, 0.95), Vector2(2.4, 2.4),
			0.4, 0.92, 0.15))
	Prim.cylinder_m(fountain, 0.24, 0.38, 1.7, Vector3(0, 1.4, 0),
		_obsidian_mat(Color(0.48, 0.44, 0.7)))
	Prim.sphere(fountain, 0.55, Vector3(0, 2.75, 0),
		Color(1, 0.82, 0.45), 2.0, 0.95)
	Prim.torus_m(fountain, 0.55, 0.72, Vector3(0, 2.75, 0),
		_gold_mat()).rotation.x = deg_to_rad(90)
	Prim.ambient_particles(fountain, "FonteAbissal", Vector3(0, 2.9, 0),
		Vector3(0.7, 0.5, 0.7), Color(1, 0.85, 0.55, 0.92),
		22, 1.6, Vector3(0, 0.9, 0), Vector3(0, -0.8, 0), 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 0)
	light.light_color = Color(1, 0.8, 0.48)
	light.omni_range = 18.0
	light.light_energy = 1.3
	fountain.add_child(light)
	Prim.static_box(fountain, Vector3(4.0, 1.3, 4.0), Vector3(0, 0.65, 0),
		Color(0, 0, 0, 0))
	_banner_pole(world, Vector3(-6, 0, 62), Color(0.5, 0.32, 0.88))
	_banner_pole(world, Vector3(6, 0, 62), Color(0.78, 0.42, 0.9))
	_banner_pole(world, Vector3(-6, 0, 44), Color(0.36, 0.72, 0.85))
	_banner_pole(world, Vector3(6, 0, 44), Color(0.5, 0.32, 0.88))
	_shadow_tree(world, Vector3(-13, 0, 60), 1.25)
	_shadow_tree(world, Vector3(13.5, 0, 56), 1.1)
	for pos in [Vector3(-4, 0.2, 48), Vector3(4, 0.2, 48),
			Vector3(-4, 0.2, 68), Vector3(4, 0.2, 68),
			Vector3(12, 0.2, 52), Vector3(-12, 0.2, 52)]:
		_lantern(world, pos, pos.x == 4.0)
	_sign(world, Vector3(3.4, 0.2, 60), "Vila das Sombras")
	_sign(world, Vector3(-3.6, 0, 40), "Fendas do Vazio ↓")
	_sign(world, Vector3(3.6, 0, 72), "Portal — Reino")

static func _rift(world: Node3D, pos: Vector3, radius: float) -> void:
	# Fenda do vazio: disco escuro com anel violeta pulsante e
	# fragmentos flutuando (visual; o dano vem das zonas do chefe).
	var rift := Node3D.new()
	rift.position = pos
	world.add_child(rift)
	var disc := Prim.cylinder(rift, radius, radius + 0.4, 0.14,
		Vector3(0, 0.08, 0), Color(0.1, 0.06, 0.24))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(rift, radius + 0.1, radius + 0.5,
		Vector3(0, 0.16, 0), Color(0.85, 0.45, 1), 1.5)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	var inner := Prim.torus(rift, radius * 0.55, radius * 0.55 + 0.3,
		Vector3(0, 0.2, 0), Color(0.55, 0.35, 0.95), 1.2)
	inner.rotation.x = deg_to_rad(90)
	inner.scale = Vector3(1, 1, 0.24)
	for i in range(5):
		var angle := TAU * float(i) / 5.0 + radius
		var shard := Prim.cone_m(rift, 0.22, 0.9,
			Vector3(sin(angle) * radius * 0.8, 1.1 + (i % 3) * 0.45,
				cos(angle) * radius * 0.8), _crystal_mat())
		shard.rotation.z = deg_to_rad(sin(angle) * 38.0)
		shard.rotation.x = deg_to_rad(180)
	Prim.ambient_particles(rift, "MotasFenda", Vector3(0, 0.7, 0),
		Vector3(radius * 0.8, 0.8, radius * 0.8),
		Color(0.85, 0.55, 1, 0.92), 20, 1.8,
		Vector3(0.2, 0.85, 0), Vector3.ZERO, 0.055, true, 26.0)
	Prim.label3d(rift, "🌀", Vector3(0, 2.6, 0), Color(0.9, 0.65, 1), 64)

static func _rifts(world: Node3D) -> void:
	# Encruzilhada das fendas com casas de sombra e estandartes.
	var accents := [Color(0.5, 0.32, 0.88), Color(0.78, 0.42, 0.9),
		Color(0.36, 0.72, 0.85), Color(0.92, 0.62, 0.34)]
	var houses := [
		[Vector3(-14, 0, 31), deg_to_rad(88)], [Vector3(14, 0, 31), deg_to_rad(-88)],
		[Vector3(-14, 0, 1), deg_to_rad(92)], [Vector3(14, 0, 1), deg_to_rad(-92)],
		[Vector3(-25, 0, 28), deg_to_rad(180)], [Vector3(25, 0, 28), deg_to_rad(180)],
		[Vector3(-25, 0, 4), 0.0], [Vector3(25, 0, 4), 0.0],
		[Vector3(-14, 0, -17), deg_to_rad(90)], [Vector3(14, 0, -17), deg_to_rad(-90)],
		[Vector3(-14, 0, -35), deg_to_rad(88)], [Vector3(14, 0, -35), deg_to_rad(-88)],
	]
	for i in range(houses.size()):
		_shadow_house(world, houses[i][0], houses[i][1],
			accents[i % 4], Color(0.4, 0.3, 0.74))
	_rift(world, Vector3(-19, 0, 16), 3.4)
	_rift(world, Vector3(19, 0, 16), 3.4)
	_rift(world, Vector3(0, 0, -14), 3.8)
	_rift(world, Vector3(-9, 0, 34), 2.6)
	_rift(world, Vector3(9, 0, -30), 2.8)
	# Rosa do abismo no cruzamento com cristal violeta.
	Prim.cylinder_m(world, 3.6, 3.9, 0.24, Vector3(0, 0.12, 16),
		_obsidian_mat(Color(0.46, 0.4, 0.68)))
	for i in range(4):
		var angle := TAU * float(i) / 4.0
		var point := Prim.cone_m(world, 0.55, 2.7,
			Vector3(sin(angle) * 2.1, 0.32, 16 + cos(angle) * 2.1),
			_gold_mat())
		point.rotation.x = deg_to_rad(90)
		point.rotation.y = angle
		point.scale.y = 0.35
	_crystal(world, Vector3(0, 0.24, 16), 1.35, Color(0.85, 0.45, 1))
	for spec in [[Vector3(-7, 0, 23), Color(0.5, 0.32, 0.88)],
			[Vector3(7, 0, 23), Color(0.78, 0.42, 0.9)],
			[Vector3(-7, 0, 9), Color(0.36, 0.72, 0.85)],
			[Vector3(7, 0, 9), Color(0.5, 0.32, 0.88)],
			[Vector3(-7, 0, -24), Color(0.78, 0.42, 0.9)],
			[Vector3(7, 0, -24), Color(0.36, 0.72, 0.85)]]:
		_banner_pole(world, spec[0], spec[1])
	for pos in [Vector3(-4.5, 0, 34), Vector3(4.5, 0, 34),
			Vector3(-30, 0, 20.5), Vector3(30, 0, 20.5),
			Vector3(-30, 0, 11.5), Vector3(30, 0, 11.5),
			Vector3(-4.5, 0, -8), Vector3(4.5, 0, -8),
			Vector3(-4.5, 0, -42), Vector3(4.5, 0, -42)]:
		_lantern(world, pos)
	_sign(world, Vector3(-11, 0, 20), "← Cristais Violeta")
	_sign(world, Vector3(11, 0, 20), "Cachoeiras Invertidas →")
	_sign(world, Vector3(4.2, 0, 24), "Vila das Sombras ↑")
	_sign(world, Vector3(4.2, 0, -44), "Arena Abissal ↓")
	_shadow_tree(world, Vector3(-20, 0, 37), 1.15)
	_shadow_tree(world, Vector3(20, 0, -6), 1.2)
	_shadow_tree(world, Vector3(-20, 0, -43), 1.05)

static func _crystal_garden(world: Node3D) -> void:
	var center := Vector3(-50, 0, 18)
	var disc := Prim.cylinder_m(world, 15.5, 16.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.46, 0.38, 0.68)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Cristal-mae violeta com satelites e luz propria (zona iluminada).
	_crystal(world, center + Vector3(-3, 0, -3), 3.2, Color(0.85, 0.45, 1))
	_crystal(world, center + Vector3(3.5, 0, 2), 2.0, Color(0.72, 0.42, 1))
	_crystal(world, center + Vector3(-8, 0, 5), 1.6, Color(0.45, 0.85, 1))
	_crystal(world, center + Vector3(7, 0, -7), 1.5, Color(0.95, 0.5, 0.9))
	_crystal(world, center + Vector3(-11, 0, -8), 1.2)
	_crystal(world, center + Vector3(11, 0, 8), 1.15, Color(0.45, 0.85, 1))
	var light := OmniLight3D.new()
	light.position = center + Vector3(-3, 6.5, -3)
	light.light_color = Color(0.85, 0.55, 1)
	light.omni_range = 17.0
	light.light_energy = 1.2
	world.add_child(light)
	# Arco de cristais e cercas do jardim.
	for i in range(7):
		var angle := PI * float(i) / 6.0
		_crystal(world, center + Vector3(cos(angle) * 6.5,
			3.4 + sin(angle) * 3.4, 9.5), 0.55,
			Color(0.85, 0.5, 1) if i % 2 else Color(0.45, 0.85, 1))
	_fence(world, center + Vector3(-14, 0, 12), center + Vector3(-4, 0, 12))
	_fence(world, center + Vector3(4, 0, 12), center + Vector3(14, 0, 12))
	_shadow_tree(world, center + Vector3(12, 0, 10), 1.2)
	_shadow_tree(world, center + Vector3(-13, 0, -9), 1.1)
	_lantern(world, center + Vector3(9, 0, 11), true)
	_lantern(world, center + Vector3(-9, 0, 11))
	_sign(world, center + Vector3(10, 0, 3.4), "Cristais Violeta")
	Prim.ambient_particles(world, "MotasCristais", center + Vector3(0, 2.6, 0),
		Vector3(11, 2.4, 11), Color(0.9, 0.65, 1, 0.92),
		30, 3.4, Vector3(0.5, 0.45, 0.15), Vector3.ZERO, 0.055, true, 32.0)

static func _waterfall(world: Node3D, pos: Vector3, scale_f: float) -> void:
	# Cachoeira invertida: a agua sobe da bacia para a rocha flutuante.
	var fall := Node3D.new()
	fall.position = pos
	fall.scale = Vector3.ONE * scale_f
	world.add_child(fall)
	Prim.cylinder_m(fall, 2.6, 3.1, 0.55, Vector3(0, 0.28, 0),
		_obsidian_mat(Color(0.44, 0.4, 0.64)))
	Prim.cylinder_m(fall, 2.25, 2.25, 0.18, Vector3(0, 0.6, 0),
		Prim.tex_mat("water", Color(0.5, 0.72, 1), Vector2(2.6, 2.6),
			0.5, 0.92, 0.15))
	var column := Prim.cylinder_m(fall, 0.85, 1.15, 7.2,
		Vector3(0, 4.2, 0),
		Prim.gloss_mat(Color(0.5, 0.78, 1), 0.12, 0.0, 0.85, 0.5))
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var core := Prim.cylinder_m(fall, 0.42, 0.6, 7.2, Vector3(0, 4.2, 0),
		Prim.gloss_mat(Color(0.85, 0.95, 1), 0.12, 0.0, 1.2, 0.62))
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rock := Prim.cone_m(fall, 2.5, 2.8, Vector3(0, 9.2, 0),
		_obsidian_mat(Color(0.4, 0.36, 0.6)))
	rock.rotation.x = deg_to_rad(180)
	_crystal(fall, Vector3(0, 10.2, 0), 0.95, Color(0.45, 0.85, 1))
	Prim.ambient_particles(fall, "AguaInvertida", Vector3(0, 1.2, 0),
		Vector3(0.9, 0.8, 0.9), Color(0.72, 0.9, 1, 0.95),
		30, 2.6, Vector3(0.1, 2.6, 0.1), Vector3.ZERO, 0.055, true, 30.0)
	Prim.static_box(fall, Vector3(5.4, 1.1, 5.4), Vector3(0, 0.55, 0),
		Color(0, 0, 0, 0))

static func _waterfalls(world: Node3D) -> void:
	var center := Vector3(50, 0, 18)
	var disc := Prim.cylinder_m(world, 15.5, 16.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.42, 0.42, 0.66)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_waterfall(world, center + Vector3(-4, 0, -4), 1.25)
	_waterfall(world, center + Vector3(7, 0, 4), 0.95)
	_waterfall(world, center + Vector3(-10, 0, 7), 0.8)
	# Lago invertido raso com nenufares umbrais.
	var lake := Prim.cylinder_m(world, 5.2, 5.6, 0.16,
		center + Vector3(4, 0.14, -9),
		Prim.tex_mat("water", Color(0.45, 0.62, 0.98), Vector2(3, 3),
			0.45, 0.92, 0.15))
	lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(6):
		var angle := TAU * float(i) / 6.0 + 0.4
		Prim.cylinder_m(world, 0.55, 0.6, 0.08,
			center + Vector3(4 + sin(angle) * 3.4, 0.26,
				-9 + cos(angle) * 3.4),
			Prim.tex_mat("grass", Color(0.36, 0.55, 0.6), Vector2(1.4, 1.4)))
		Prim.sphere(world, 0.14,
			center + Vector3(4 + sin(angle) * 3.4, 0.42,
				-9 + cos(angle) * 3.4), Color(0.9, 0.6, 1), 1.1)
	var light := OmniLight3D.new()
	light.position = center + Vector3(-4, 6.0, -4)
	light.light_color = Color(0.55, 0.78, 1)
	light.omni_range = 16.0
	light.light_energy = 1.1
	world.add_child(light)
	_shadow_tree(world, center + Vector3(12, 0, -10), 1.2)
	_shadow_tree(world, center + Vector3(-13, 0, -6), 1.05)
	_lantern(world, center + Vector3(-9, 0, 11), true)
	_lantern(world, center + Vector3(10, 0, 11))
	_sign(world, center + Vector3(-11, 0, 13.5), "Cachoeiras Invertidas")
	Prim.ambient_particles(world, "MotasCachoeira", center + Vector3(0, 3.0, 0),
		Vector3(11, 2.6, 11), Color(0.72, 0.88, 1, 0.9),
		28, 3.2, Vector3(0.4, 0.6, 0.12), Vector3.ZERO, 0.05, true, 32.0)

static func _shrine(world: Node3D) -> void:
	var center := Vector3(-50, 0, -30)
	var disc := Prim.cylinder_m(world, 14.5, 15.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.48, 0.4, 0.7)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Santuario umbral: altar da lanterna eterna entre pilares.
	var shrine := Node3D.new()
	shrine.position = center + Vector3(-3, 0, -3)
	world.add_child(shrine)
	Prim.box_m(shrine, Vector3(13, 0.5, 10), Vector3(0, 0.25, 0),
		_obsidian_mat())
	Prim.box_m(shrine, Vector3(11.5, 5.4, 8.5), Vector3(0, 3.2, -0.5),
		_plaster_mat(Color(0.48, 0.42, 0.66)))
	var roof := Prim.prism_m(shrine, Vector3(12.6, 2.4, 9.6),
		Vector3(0, 7.1, -0.5),
		Prim.tex_mat("roof_tiles", Color(0.42, 0.3, 0.76), Vector2(3, 1.8)))
	roof.rotation.y = deg_to_rad(90)
	# Porta com arco de cristais e olho do abismo.
	Prim.box_m(shrine, Vector3(2.2, 3.8, 0.2), Vector3(0, 2.3, 3.82),
		_wood_mat(Color(0.3, 0.24, 0.46)))
	var arch := Prim.torus_m(shrine, 1.25, 1.6, Vector3(0, 4.1, 3.9),
		_crystal_mat(Color(0.85, 0.45, 1)))
	arch.scale = Vector3(1, 0.62, 0.4)
	for i in range(7):
		var angle := PI * float(i) / 6.0
		Prim.sphere(shrine, 0.11,
			Vector3(cos(angle) * 1.45, 4.1 + sin(angle) * 0.95, 4.02),
			Color(1, 0.82, 0.45), 1.6)
	Prim.sphere(shrine, 0.34, Vector3(0, 2.7, 4.0),
		Color(0.85, 0.45, 1), 1.6).scale = Vector3(1.25, 0.8, 0.35)
	Prim.sphere(shrine, 0.15, Vector3(0, 2.7, 4.12),
		Color(0.12, 0.06, 0.24), 0.4).scale = Vector3(0.6, 1.1, 0.3)
	for wx in [-4.2, 4.2]:
		Prim.box_m(shrine, Vector3(1.0, 1.9, 0.14), Vector3(wx, 3.4, 3.82),
			_warm_mat())
	_banner(shrine, Vector3(-6.1, 4.2, 3.9), Color(0.78, 0.42, 0.9))
	_banner(shrine, Vector3(6.1, 4.2, 3.9), Color(0.5, 0.32, 0.88))
	Prim.static_box(shrine, Vector3(12.2, 6.4, 9.2), Vector3(0, 3.2, -0.3),
		Color(0, 0, 0, 0))
	# Altar externo com braseros quentes (zona iluminada).
	var altar := Node3D.new()
	altar.position = center + Vector3(6, 0, 6)
	world.add_child(altar)
	Prim.cylinder_m(altar, 2.6, 3.0, 0.4, Vector3(0, 0.2, 0),
		_obsidian_mat(Color(0.46, 0.4, 0.68)))
	Prim.box_m(altar, Vector3(2.2, 1.0, 1.2), Vector3(0, 0.9, 0),
		_obsidian_mat(Color(0.5, 0.44, 0.72)))
	Prim.sphere(altar, 0.42, Vector3(0, 1.95, 0),
		Color(1, 0.82, 0.45), 2.0, 0.95)
	Prim.torus_m(altar, 0.42, 0.58, Vector3(0, 1.95, 0),
		_gold_mat()).rotation.x = deg_to_rad(90)
	for bx in [-2.2, 2.2]:
		Prim.cylinder_m(altar, 0.34, 0.22, 0.8, Vector3(bx, 0.8, 0.8),
			_obsidian_mat())
		Prim.cone_m(altar, 0.34, 0.85, Vector3(bx, 1.55, 0.8),
			Prim.gloss_mat(Color(1, 0.72, 0.36), 0.3, 0.0, 1.9, 0.9))
	Prim.ambient_particles(altar, "BrasasSantuario", Vector3(0, 2.0, 0),
		Vector3(1.6, 0.8, 1.2), Color(1, 0.82, 0.5, 0.92),
		20, 1.8, Vector3(0.2, 0.8, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.2, 1.5)
	light.light_color = Color(1, 0.8, 0.48)
	light.omni_range = 15.0
	light.light_energy = 1.25
	altar.add_child(light)
	Prim.static_box(altar, Vector3(3.0, 1.6, 2.0), Vector3(0, 0.8, 0),
		Color(0, 0, 0, 0))
	_crystal(world, center + Vector3(10, 0, -8), 1.15)
	_crystal(world, center + Vector3(-12, 0, -7), 0.9, Color(0.45, 0.85, 1))
	_rift(world, center + Vector3(11, 0, 2), 2.4)
	_shadow_tree(world, center + Vector3(12, 0, 9), 1.25)
	_shadow_tree(world, center + Vector3(-13, 0, 3), 1.05)
	_lantern(world, center + Vector3(8, 0, 10), true)
	_lantern(world, center + Vector3(-8, 0, 9))
	_sign(world, center + Vector3(9, 0, 2), "Santuário Umbral")
	Prim.ambient_particles(world, "MotasSantuario",
		center + Vector3(0, 2.6, 2), Vector3(10, 2.2, 9),
		Color(0.95, 0.78, 0.55, 0.9), 26, 3.0,
		Vector3(0.4, 0.5, 0.1), Vector3.ZERO, 0.05, true, 30.0)

static func _bridge(world: Node3D, from: Vector3, to: Vector3) -> void:
	# Ponte de obsidiana com parapeitos de cristal sobre o abismo.
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.35, 3.4),
		mid + Vector3(0, 0.55, 0), _obsidian_mat(Color(0.42, 0.37, 0.62)))
	deck.rotation.y = yaw
	var trim := Prim.box_m(world, Vector3(length, 0.12, 3.7),
		mid + Vector3(0, 0.78, 0),
		Prim.gloss_mat(Color(0.5, 0.34, 0.88), 0.25, 0.1, 0.65, 0.96))
	trim.rotation.y = yaw
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side in [-1.0, 1.0]:
		var perp: Vector3 = Vector3(-dir.normalized().z, 0,
			dir.normalized().x) * float(side) * 1.62
		var rail := Prim.box_m(world, Vector3(length, 0.14, 0.14),
			mid + perp + Vector3(0, 1.55, 0), _wood_mat(Color(0.36, 0.3, 0.5)))
		rail.rotation.y = yaw
		var steps := int(length / 2.6)
		for i in range(steps + 1):
			var pos := from + dir * (float(i) / maxf(float(steps), 1.0)) + perp
			Prim.box_m(world, Vector3(0.14, 0.85, 0.14),
				pos + Vector3(0, 1.12, 0), _obsidian_mat())
			if i % 2 == 0:
				Prim.sphere(world, 0.11, pos + Vector3(0, 1.72, 0),
					Color(1, 0.82, 0.45), 1.6)

static func _bridges(world: Node3D) -> void:
	var center := Vector3(50, 0, -30)
	# Abismo sob as pontes: disco do vazio bem abaixo do deck.
	var chasm := Prim.cylinder(world, 16.5, 17.2, 0.2,
		center + Vector3(0, 0.02, 0), Color(0.12, 0.07, 0.28))
	chasm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(world, 15.6, 16.2, center + Vector3(0, 0.18, 0),
		Color(0.85, 0.45, 1), 1.3)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	_bridge(world, center + Vector3(-15, 0, 0), center + Vector3(15, 0, 0))
	_bridge(world, center + Vector3(0, 0, 15), center + Vector3(0, 0, -15))
	# Ilha central da ponte com lanterna-mor e cristal.
	Prim.cylinder_m(world, 4.2, 4.8, 0.9, center + Vector3(0, 0.45, 0),
		_obsidian_mat(Color(0.46, 0.4, 0.68)))
	_crystal(world, center + Vector3(0, 0.9, 0), 1.5, Color(0.85, 0.5, 1))
	var light := OmniLight3D.new()
	light.position = center + Vector3(0, 4.2, 0)
	light.light_color = Color(0.9, 0.65, 1)
	light.omni_range = 15.0
	light.light_energy = 1.15
	world.add_child(light)
	for spec in [center + Vector3(-13, 0, 9), center + Vector3(13, 0, 9),
			center + Vector3(-13, 0, -10), center + Vector3(13, 0, -10)]:
		_rift(world, spec, 2.2)
		_crystal(world, spec + Vector3(2.5, 0, 2), 0.85)
	_shadow_tree(world, center + Vector3(-14, 0, 13), 1.15)
	_shadow_tree(world, center + Vector3(14, 0, -13), 1.1)
	_lantern(world, center + Vector3(-8, 0, 13), true)
	_lantern(world, center + Vector3(8, 0, 13))
	_sign(world, center + Vector3(-11, 0, 14.5), "Pontes de Obsidiana")
	Prim.ambient_particles(world, "MotasPontes", center + Vector3(0, 2.4, 0),
		Vector3(13, 2.2, 13), Color(0.88, 0.62, 1, 0.9),
		28, 3.2, Vector3(0.5, 0.5, 0.12), Vector3.ZERO, 0.055, true, 32.0)

static func _arena(world: Node3D) -> void:
	var center := Vector3(0, 0, -58)
	# Plataforma circular, pilares partidos e o trono do abismo.
	Prim.cylinder_m(world, 16.5, 17.4, 0.4, center + Vector3(0, 0.2, 0),
		_obsidian_mat(Color(0.42, 0.37, 0.62)))
	Prim.cylinder_m(world, 13.5, 14.2, 0.4, center + Vector3(0, 0.55, -2),
		_cobble_mat(Color(0.52, 0.44, 0.74)))
	var ring := Prim.torus_m(world, 10.4, 10.9, center + Vector3(0, 0.82, -1),
		_crystal_mat(Color(0.85, 0.45, 1)))
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	var inner := Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.8, -1),
		_warm_mat())
	inner.rotation.x = deg_to_rad(90)
	inner.scale = Vector3(1, 1, 0.2)
	_rift(world, center + Vector3(-11, 0, 6), 2.5)
	_rift(world, center + Vector3(11, 0, 6), 2.5)
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 14.6, 0, -1 + cos(angle) * 13.4)
		var height := 3.2 + (i % 3) * 1.5
		Prim.cylinder_m(world, 0.55, 0.72, height,
			pos + Vector3(0, height / 2.0, 0),
			_obsidian_mat(Color(0.48, 0.42, 0.7)))
		Prim.box_m(world, Vector3(1.6, 0.42, 1.6), pos + Vector3(0, 0.21, 0),
			_obsidian_mat())
		if i % 2 == 0:
			_crystal(world, pos + Vector3(0, height + 0.1, 0), 0.7,
				Color(0.85, 0.45, 1) if i % 4 == 0 else Color(0.45, 0.85, 1))
		Prim.static_box(world, Vector3(1.4, height, 1.4),
			pos + Vector3(0, height / 2.0, 0), Color(0, 0, 0, 0))
	# Trono do abismo atras da arena: olho violeta e espinhos.
	var throne := Node3D.new()
	throne.position = center + Vector3(0, 0.75, -13)
	world.add_child(throne)
	Prim.box_m(throne, Vector3(4.6, 0.6, 3.6), Vector3(0, 0.3, 0),
		_obsidian_mat())
	Prim.box_m(throne, Vector3(3.2, 1.1, 2.6), Vector3(0, 1.1, 0.2),
		Prim.tex_mat("cloth", Color(0.42, 0.28, 0.78), Vector2(2, 1.4)))
	var back := Prim.box_m(throne, Vector3(3.6, 6.4, 0.7),
		Vector3(0, 4.4, -1.35), _obsidian_mat(Color(0.4, 0.35, 0.6)))
	back.rotation.z = deg_to_rad(-2)
	for sx in [-1.0, 1.0]:
		Prim.box_m(throne, Vector3(0.75, 2.2, 2.6),
			Vector3(sx * 1.95, 1.7, 0.2), _obsidian_mat())
		Prim.sphere(throne, 0.34, Vector3(sx * 1.95, 3.0, 1.35),
			Color(0.85, 0.5, 1), 1.5)
		var spike := Prim.cone_m(throne, 0.34, 2.9,
			Vector3(sx * 1.55, 8.4, -1.35), _crystal_mat(Color(0.85, 0.45, 1)))
		spike.rotation.z = deg_to_rad(-sx * 12)
	Prim.cone_m(throne, 0.42, 3.4, Vector3(0, 9.1, -1.35),
		_crystal_mat(Color(0.95, 0.55, 1)))
	Prim.sphere(throne, 0.62, Vector3(0, 5.9, -0.92),
		Color(0.85, 0.45, 1), 1.7).scale = Vector3(1.3, 0.85, 0.35)
	Prim.sphere(throne, 0.26, Vector3(0, 5.9, -0.78),
		Color(0.12, 0.06, 0.24), 0.4).scale = Vector3(0.55, 1.15, 0.3)
	_banner(throne, Vector3(-3.1, 5.2, -0.8), Color(0.5, 0.32, 0.88))
	_banner(throne, Vector3(3.1, 5.2, -0.8), Color(0.78, 0.42, 0.9))
	var light := OmniLight3D.new()
	light.position = Vector3(0, 5.5, 3)
	light.light_color = Color(0.85, 0.55, 1)
	light.omni_range = 17.0
	light.light_energy = 1.2
	throne.add_child(light)
	Prim.static_box(throne, Vector3(5.2, 5.5, 3.6), Vector3(0, 2.75, -0.4),
		Color(0, 0, 0, 0))
	_banner_pole(world, center + Vector3(-6, 0, 13), Color(0.5, 0.32, 0.88))
	_banner_pole(world, center + Vector3(6, 0, 13), Color(0.78, 0.42, 0.9))
	_sign(world, center + Vector3(-9.5, 0, 15), "Arena Abissal")
	_lantern(world, center + Vector3(9.5, 0, 14), true)
	_lantern(world, center + Vector3(-9.5, 0, 14))

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	# Portal do abismo: pilares de obsidiana e anel do vazio.
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 4.1, 4.7, 0.42, Vector3(0, 0.21, 0),
		_obsidian_mat(Color(0.46, 0.4, 0.68)))
	for sx in [-2.1, 2.1]:
		Prim.cylinder_m(portal, 0.44, 0.6, 6.4, Vector3(sx, 3.2, 0),
			_obsidian_mat(Color(0.48, 0.42, 0.7)))
		Prim.box(portal, Vector3(0.16, 3.9, 0.07), Vector3(sx, 3.0, 0.55),
			color, 1.5)
		_crystal(portal, Vector3(sx, 6.35, 0), 0.62, color)
	var arch := Prim.torus_m(portal, 1.95, 2.32, Vector3(0, 6.05, 0),
		_obsidian_mat(Color(0.5, 0.44, 0.72)))
	arch.scale = Vector3(1, 0.55, 0.5)
	arch.rotation.z = deg_to_rad(-3)
	var ring := Prim.torus(portal, 1.65, 2.08, Vector3(0, 3.15, 0), color, 1.6)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.6, Vector3(0, 3.15, 0), color, 1.25, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalAbissal", Vector3(0, 3.15, 0),
		Vector3(1.4, 1.85, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.55, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.5, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 1.1
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 8.15, 0),
		Color(0.96, 0.92, 1), 46)

static func _chibi(world: Node3D, pos: Vector3, npc_name: String,
		cloth: Color, hair_color: Color, icon: String,
		style: String) -> void:
	# Povo das sombras chibi: manto escuro, pele palida, olhos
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
	Prim.sphere(npc, 0.34, Vector3(0, 1.96, 0), Color(0.93, 0.88, 0.98))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.1, -0.05), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.96, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.95, 0.345),
			Color(0.85, 0.45, 1), 1.0)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 2.0, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.84, 0.27),
			Color(0.85, 0.6, 0.95), 0.35, 0.65)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		var arm := Prim.capsule_m(npc, 0.13, 0.8,
			Vector3(sx * 0.5, 1.25, 0.12),
			Prim.tex_mat("cloth", cloth, Vector2(1.4, 1.2)))
		arm.rotation.z = deg_to_rad(sx * 26)
	match style:
		"guia":
			var hood := Prim.cone_m(npc, 0.48, 0.9, Vector3(0, 2.38, -0.06),
				Prim.tex_mat("cloth", Color(0.42, 0.28, 0.78), Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-7)
			Prim.sphere(npc, 0.1, Vector3(0, 2.32, 0.38),
				Color(1, 0.82, 0.45), 1.5)
			# Lanterna guia na mao.
			Prim.box_m(npc, Vector3(0.3, 0.38, 0.3), Vector3(0.58, 0.95, 0.3),
				_wood_mat(Color(0.32, 0.26, 0.44)))
			Prim.sphere(npc, 0.13, Vector3(0.58, 0.95, 0.3),
				Color(1, 0.82, 0.45), 1.9)
			Prim.cylinder(npc, 0.03, 0.03, 0.4, Vector3(0.58, 1.3, 0.3),
				Color(0.5, 0.44, 0.6))
		"ferreiro":
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.7, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.12, 0.34),
				Prim.tex_mat("leather", Color(0.36, 0.3, 0.5),
					Vector2(1.4, 1.6)))
			var band := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.24, 0),
				Prim.tex_mat("cloth", Color(0.78, 0.42, 0.9),
					Vector2(3, 0.8)))
			band.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.52, 1.05, 0.2),
				Color(0.42, 0.36, 0.5)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.64, 1.5, 0.2),
				Color(0.62, 0.58, 0.88))
		"mercadora":
			var veil := Prim.cone_m(npc, 0.47, 0.88, Vector3(0, 2.36, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.32, 0.36),
				Color(1, 0.82, 0.45), 1.5)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.52, 1.0, 0.14),
				Prim.tex_mat("leather", Color(0.42, 0.34, 0.58),
					Vector2(1.4, 1.4)))
			_crystal(npc, Vector3(-0.52, 1.32, 0.14), 0.42,
				Color(0.85, 0.45, 1))
		"guardiao":
			var hat := Prim.cone_m(npc, 0.5, 1.05, Vector3(0, 2.58, -0.04),
				Prim.tex_mat("cloth", Color(0.3, 0.24, 0.62),
					Vector2(2, 1.6)))
			hat.rotation.z = deg_to_rad(-9)
			Prim.torus_m(npc, 0.4, 0.55, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.42, 0.32, 0.8),
					Vector2(3, 0.7))).rotation.x = deg_to_rad(90)
			for sx in [-0.22, 0.05, 0.28]:
				Prim.sphere(npc, 0.055, Vector3(sx, 2.5 + sx * 0.4, 0.34),
					Color(1, 0.85, 0.5), 1.4)
			# Cajado com cristal violeta.
			Prim.cylinder(npc, 0.035, 0.045, 1.9, Vector3(0.56, 1.15, 0.22),
				Color(0.36, 0.3, 0.5))
			_crystal(npc, Vector3(0.56, 2.05, 0.22), 0.45,
				Color(0.85, 0.5, 1))
	Prim.ambient_particles(npc, "MotasNPCAbissal", Vector3(0, 1.4, 0),
		Vector3(0.55, 0.8, 0.55), Color(0.9, 0.68, 1, 0.9),
		12, 1.9, Vector3(0.2, 0.55, 0), Vector3.ZERO, 0.05)
	Prim.label3d(npc, npc_name, Vector3(0, 3.15, 0), Color(0.96, 0.92, 1), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.68, 0), Color(1, 0.85, 0.5), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["vesper"], "Vesper, Guia do Abismo",
		Color(0.48, 0.34, 0.85), Color(0.24, 0.18, 0.44), "🏮", "guia")
	_chibi(world, NPCS["morvain"], "Morvain, Ferreiro de Obsidiana",
		Color(0.4, 0.36, 0.62), Color(0.72, 0.68, 0.9), "🔨", "ferreiro")
	_chibi(world, NPCS["umbra"], "Umbra, Mercadora do Vazio",
		Color(0.62, 0.36, 0.85), Color(0.3, 0.2, 0.52), "🪙", "mercadora")
	_chibi(world, NPCS["noctis"], "Noctis, Guardião da Lanterna",
		Color(0.36, 0.44, 0.82), Color(0.82, 0.8, 0.96), "🔮", "guardiao")

static func _ambience(world: Node3D) -> void:
	# Motas do vazio por zona (modesto) + cristais nas trilhas.
	for center in [Vector3(0, 2.2, 56), Vector3(0, 2.2, 16),
			Vector3(-50, 2.2, 18), Vector3(50, 2.2, 18),
			Vector3(-50, 2.4, -30), Vector3(50, 2.4, -30),
			Vector3(0, 2.6, -58)]:
		Prim.ambient_particles(world, "MotasVazio", center,
			Vector3(11, 2.2, 11), Color(0.88, 0.62, 1, 0.9),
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
			Color(0.85, 0.45, 1) if i % 3 == 0 else
			Color(0.72, 0.42, 1) if i % 3 == 1 else Color(0.45, 0.85, 1))
	for i in range(14):
		var pos := Vector3(rng.randf_range(-76, 76), 0,
			rng.randf_range(-88, 78))
		if absf(pos.x) < 7.0:
			continue
		_shadow_tree(world, pos, rng.randf_range(0.9, 1.3))
