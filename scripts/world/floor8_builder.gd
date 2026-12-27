class_name Floor8Builder
extends RefCounted
## Andar 8 — Reino Esquecido (v0.15.0): capital em ruinas sob nevoa
## fantasma e cinzas — praca da fonte (acampamento seguro), ruas
## assombradas de casas partidas, biblioteca esquecida e arquivos
## secretos a oeste, cemiterio memorial e castelo partido a leste e
## as ruinas do trono ao norte, onde o Rei Esquecido guarda o portal
## selado do Andar 9. Estandartes fantasma, lanternas de alma e
## tabuas de memoria legiveis contam a historia do reino. Arte
## original, organizado, Compatibility/OpenGL. Deslocado em +3500
## no X; construido sob demanda (boot leve, so o Andar 1 no titulo).

const OFFSET := Vector3(3500, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const PORTAL9_POS := Vector3(0, 0, -86)
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 100.0
const ZONES := {
	"praca_fonte": Vector3(0, 0, 56), "ruas_assombradas": Vector3(0, 0, 16),
	"biblioteca": Vector3(-50, 0, 18), "cemiterio": Vector3(50, 0, 18),
	"arquivos_secretos": Vector3(-50, 0, -30),
	"castelo_partido": Vector3(50, 0, -30),
	"trono": Vector3(0, 0, -58), "portal8": PORTAL_POS,
	"portal9": PORTAL9_POS,
}
const NPCS := {
	"lysandra": NPC_POS, "aldric": Vector3(-8, 0, 50),
	"morgana": Vector3(8.5, 0, 62), "elias": Vector3(-46, 0, 26),
}
## Tabuas de Memoria: colecionaveis legiveis (lore do reino).
const TABLETS := [
	["tabua_praca", Vector3(-6, 0, 48), "Tábua I — A Fundação",
		"\"Aqui o Rei sem Nome ergueu a fonte e jurou: enquanto a água correr, ninguém neste reino será esquecido.\" A fonte ainda corre. O nome, não."],
	["tabua_biblioteca", Vector3(-57, 0, 9), "Tábua II — A Biblioteca",
		"\"Elias guardou cada nome em um livro. Quando a névoa veio, os livros ficaram — e ele ficou com eles.\""],
	["tabua_cemiterio", Vector3(57, 0, 9), "Tábua III — O Memorial",
		"\"Para os que caíram defendendo as ruas: a guarda não dorme, apenas espera ser lembrada.\""],
	["tabua_arquivos", Vector3(-57, 0, -39), "Tábua IV — Os Arquivos Secretos",
		"\"O nome do rei foi apagado de propósito, para que a torre não o encontrasse. Só quem lê todas as tábuas pode devolvê-lo.\""],
	["tabua_castelo", Vector3(57, 0, -39), "Tábua V — O Castelo Partido",
		"\"As gárgulas viram a coroa rachar. Desde então, vigiam o castelo sem piscar — nem depois de virarem pedra.\""],
	["tabua_trono", Vector3(-11, 0, -49), "Tábua VI — O Trono Vazio",
		"\"Ele senta no trono há cem anos, esperando alguém que se lembre dele. Cuidado: ele defende o esquecimento como um tesouro.\""],
]
## Ruas principais (minimapa + caminhos do mundo).
const STREETS := [
	[Vector3(0, 0, 78), Vector3(0, 0, -84)],
	[Vector3(-64, 0, 16), Vector3(64, 0, 16)],
	[Vector3(-50, 0, 16), Vector3(-50, 0, -30)],
	[Vector3(50, 0, 16), Vector3(50, 0, -30)],
	[Vector3(-50, 0, -30), Vector3(0, 0, -56)],
	[Vector3(50, 0, -30), Vector3(0, 0, -56)],
]

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "ReinoEsquecido"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_perimeter(world)
	_plaza(world)
	_haunted_streets(world)
	_library(world)
	_archives(world)
	_cemetery(world)
	_castle(world)
	_throne_ruins(world)
	_portal(world, PORTAL_POS, "Portal — Arquipélago Celeste\n(Andar 7)",
		Color(0.55, 0.88, 1), "PortalRing8Retorno")
	_portal(world, PORTAL9_POS, "Portal — Andar 9",
		Color(0.72, 0.58, 1), "PortalRing9")
	_sign(world, PORTAL9_POS + Vector3(5.2, 0, 5.2),
		"Selado: o Rei Esquecido guarda a passagem")
	_tablets(world)
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	var tablets: Array = []
	for spec in TABLETS:
		tablets.append({"id": str(spec[0]),
			"pos": (spec[1] as Vector3) + OFFSET,
			"titulo": str(spec[2]), "texto": str(spec[3])})
	var streets: Array = []
	for spec in STREETS:
		streets.append({"a": (spec[0] as Vector3) + OFFSET,
			"b": (spec[1] as Vector3) + OFFSET})
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"portal9_pos": PORTAL9_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"tablets": tablets, "streets": streets,
		"portals": [
			{"id": "portal_f8_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Celeste"},
			{"id": "portal_f8_f9", "pos": PORTAL9_POS + OFFSET,
				"rotulo": "Portal — Andar 9"}],
		"root": world}

# ------------------------------------------------------------ materiais
static func _stone_mat(tint := Color(0.62, 0.66, 0.78)) -> Material:
	return Prim.tex_mat("stone", tint, Vector2(3, 2.4))

static func _cobble_mat(tint := Color(0.58, 0.62, 0.76)) -> Material:
	return Prim.tex_mat("cobble", tint, Vector2(14, 14), 0.0, 1.0, 0.5)

static func _plaster_mat(tint := Color(0.82, 0.8, 0.86)) -> Material:
	return Prim.tex_mat("plaster", tint, Vector2(2.4, 1.8))

static func _wood_mat(tint := Color(0.52, 0.44, 0.42)) -> Material:
	return Prim.tex_mat("wood_planks", tint, Vector2(2.2, 1.2))

static func _gold_mat() -> Material:
	return Prim.gloss_mat(Color(0.92, 0.74, 0.3), 0.3, 0.65, 0.45)

static func _ghost_mat(color := Color(0.62, 0.9, 1)) -> Material:
	return Prim.gloss_mat(color, 0.2, 0.0, 1.05, 0.62)

static func _crystal_mat(color := Color(0.72, 0.58, 1)) -> Material:
	return Prim.gloss_mat(color, 0.15, 0.0, 1.1, 0.94)

# ------------------------------------------------------------ base
static func _ground(world: Node3D) -> void:
	# Chao de pedra da capital + ruas claras + praca + relva morta.
	var ground := Prim.box_m(world, Vector3(178, 0.5, 198),
		Vector3(0, -0.26, -5), _cobble_mat())
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.static_box(world, Vector3(178, 0.5, 198), Vector3(0, -0.26, -5),
		Color(0, 0, 0, 0))
	for spec in STREETS:
		_street(world, spec[0], spec[1])
	var plaza := Prim.cylinder_m(world, 13.5, 14.2, 0.22,
		Vector3(0, 0.11, 55), _cobble_mat(Color(0.72, 0.74, 0.86)))
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus_m(world, 10.6, 11.0, Vector3(0, 0.26, 55),
		_gold_mat())
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.22)
	# Manchas de relva morta e musgo frio entre as pedras.
	var rng := RandomNumberGenerator.new()
	rng.seed = 81515
	for i in range(42):
		var pos := Vector3(rng.randf_range(-80, 80), 0.04,
			rng.randf_range(-90, 80))
		if absf(pos.x) < 5.0 or absf(pos.z - 16.0) < 5.0:
			continue
		var patch := Prim.cylinder_m(world, rng.randf_range(2.2, 4.6),
			rng.randf_range(2.6, 5.2), 0.08, pos,
			Prim.tex_mat("grass",
				Color(0.42, 0.55, 0.5) if i % 3 else Color(0.52, 0.56, 0.44),
				Vector2(3, 3)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Pocoes de nevoa baixa translucidas (visual, sem colisao).
	for i in range(26):
		var fog := Prim.sphere(world, rng.randf_range(2.6, 5.2),
			Vector3(rng.randf_range(-76, 76), 0.55,
				rng.randf_range(-88, 78)),
			Color(0.78, 0.84, 0.98), 0.25, 0.16)
		fog.scale = Vector3(1.5, 0.28, 1.1)
		fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _street(world: Node3D, from: Vector3, to: Vector3,
		width := 7.0) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.12, width),
		mid + Vector3(0, 0.06, 0), _cobble_mat(Color(0.76, 0.78, 0.9)))
	deck.rotation.y = yaw
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var steps := int(length / 5.2)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		for side in [-1.0, 1.0]:
			var perp: Vector3 = Vector3(-dir.normalized().z, 0,
				dir.normalized().x) * float(side) * (width / 2.0 - 0.35)
			var dot := Prim.sphere(world, 0.11, pos + perp + Vector3(0, 0.16, 0),
				Color(0.62, 0.9, 1), 1.15)
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _perimeter(world: Node3D) -> void:
	# Muralha partida ao redor da capital + torres de canto quebradas.
	for spec in [[Vector3(-84, 0, -5), Vector3(2.2, 5.2, 190)],
			[Vector3(84, 0, -5), Vector3(2.2, 5.2, 190)],
			[Vector3(0, 0, 86), Vector3(170, 5.2, 2.2)],
			[Vector3(0, 0, -96), Vector3(170, 5.2, 2.2)]]:
		var wall := Prim.box_m(world, spec[1],
			spec[0] + Vector3(0, spec[1].y / 2.0 - 0.4, 0), _stone_mat())
		wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Prim.static_box(world, spec[1],
			spec[0] + Vector3(0, spec[1].y / 2.0, 0), Color(0, 0, 0, 0))
	# Ameias e trechos desabados (silhueta de ruina organizada).
	var rng := RandomNumberGenerator.new()
	rng.seed = 808
	for i in range(34):
		var t := -80.0 + i * 4.9
		if i % 5 != 3:
			Prim.box_m(world, Vector3(1.5, 1.1, 1.6), Vector3(t, 5.3, 86),
				_stone_mat(Color(0.56, 0.6, 0.74)))
			Prim.box_m(world, Vector3(1.5, 1.1, 1.6), Vector3(t, 5.3, -96),
				_stone_mat(Color(0.56, 0.6, 0.74)))
		if i % 4 != 2:
			Prim.box_m(world, Vector3(1.6, 1.1, 1.5), Vector3(-84, 5.3, t - 5),
				_stone_mat(Color(0.56, 0.6, 0.74)))
			Prim.box_m(world, Vector3(1.6, 1.1, 1.5), Vector3(84, 5.3, t - 5),
				_stone_mat(Color(0.56, 0.6, 0.74)))
	for corner in [Vector3(-84, 0, 86), Vector3(84, 0, 86),
			Vector3(-84, 0, -96), Vector3(84, 0, -96)]:
		_tower(world, corner, 1.15, true)
	# Colinas mortas e torres distantes alem da muralha (profundidade).
	for spec in [[Vector3(-108, 0, 40), 15.0], [Vector3(110, 0, 24), 17.0],
			[Vector3(-104, 0, -70), 14.0], [Vector3(106, 0, -84), 16.0],
			[Vector3(0, 0, -122), 19.0]]:
		var hill := Prim.cone_m(world, spec[1], spec[1] * 0.85,
			spec[0] + Vector3(0, spec[1] * 0.32, 0),
			Prim.tex_mat("mountain", Color(0.52, 0.56, 0.72), Vector2(3, 2)))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_dead_tree(world, spec[0] + Vector3(3, spec[1] * 0.62, 2), 1.3)

static func _tower(world: Node3D, pos: Vector3, scale_f: float,
		broken := false) -> void:
	var tower := Node3D.new()
	tower.position = pos
	tower.scale = Vector3.ONE * scale_f
	world.add_child(tower)
	Prim.cylinder_m(tower, 2.5, 3.1, 9.5, Vector3(0, 4.75, 0), _stone_mat())
	Prim.torus_m(tower, 2.45, 2.85, Vector3(0, 9.55, 0),
		_stone_mat(Color(0.54, 0.58, 0.72))).rotation.x = deg_to_rad(90)
	if broken:
		for i in range(5):
			var angle := TAU * float(i) / 5.0
			if i == 2:
				continue  # trecho desabado
			Prim.box_m(tower, Vector3(1.0, 1.3, 0.7),
				Vector3(sin(angle) * 2.45, 10.25, cos(angle) * 2.45),
				_stone_mat(Color(0.56, 0.6, 0.74))).rotation.y = angle
		var rubble := Prim.sphere_m(tower, 1.1, Vector3(2.8, 0.4, 1.6),
			_stone_mat(Color(0.58, 0.62, 0.76)))
		rubble.scale = Vector3(1.3, 0.55, 1.0)
	else:
		var roof := Prim.cone_m(tower, 3.3, 3.4, Vector3(0, 11.4, 0),
			Prim.tex_mat("roof_tiles", Color(0.34, 0.4, 0.68), Vector2(3, 1.8)))
		roof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Prim.sphere(tower, 0.22, Vector3(0, 13.35, 0),
			Color(0.72, 0.9, 1), 1.3)
	for wy in [3.4, 6.2]:
		Prim.box_m(tower, Vector3(0.62, 1.0, 0.14), Vector3(0, wy, 2.86),
			Prim.gloss_mat(Color(0.66, 0.92, 1), 0.2, 0.0, 1.25, 0.9))
	_banner(tower, Vector3(0, 7.6, 3.05), Color(0.36, 0.62, 0.9))
	Prim.static_box(tower, Vector3(5.6, 9.5, 5.6), Vector3(0, 4.75, 0),
		Color(0, 0, 0, 0))

static func _banner(parent: Node3D, pos: Vector3, color: Color) -> void:
	# Estandarte fantasma: pano translucido com emblema luminoso.
	Prim.cylinder_m(parent, 0.05, 0.05, 2.5, pos + Vector3(0, 0.6, 0),
		_wood_mat(Color(0.42, 0.38, 0.4))).rotation.z = deg_to_rad(90)
	var cloth := Prim.box_m(parent, Vector3(1.35, 2.3, 0.08), pos,
		Prim.gloss_mat(color, 0.4, 0.0, 0.55, 0.78))
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tip := Prim.cone_m(parent, 0.68, 0.85, pos + Vector3(0, -1.55, 0),
		Prim.gloss_mat(color.darkened(0.1), 0.4, 0.0, 0.5, 0.78))
	tip.rotation.x = deg_to_rad(180)
	tip.scale.z = 0.12
	Prim.sphere(parent, 0.3, pos + Vector3(0, 0.45, 0.09),
		Color(0.95, 0.86, 0.52), 1.15).scale = Vector3(1, 1.25, 0.3)
	Prim.sphere(parent, 0.13, pos + Vector3(0, 0.45, 0.14),
		Color(0.62, 0.92, 1), 1.3).scale = Vector3(1, 1, 0.35)

static func _banner_pole(world: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder_m(world, 0.07, 0.1, 5.6, pos + Vector3(0, 2.8, 0),
		_stone_mat(Color(0.56, 0.6, 0.74)))
	Prim.sphere(world, 0.17, pos + Vector3(0, 5.85, 0),
		Color(0.72, 0.92, 1), 1.35)
	_banner(world, pos + Vector3(0, 4.15, 0.12), color)

static func _soul_lantern(world: Node3D, pos: Vector3,
		color := Color(0.62, 0.92, 1)) -> void:
	Prim.cylinder_m(world, 0.06, 0.09, 2.7, pos + Vector3(0, 1.35, 0),
		_stone_mat(Color(0.52, 0.56, 0.7)))
	Prim.sphere(world, 0.26, pos + Vector3(0, 2.9, 0), color, 1.65, 0.92)
	Prim.cone_m(world, 0.48, 0.42, pos + Vector3(0, 3.3, 0),
		Prim.tex_mat("roof_tiles", Color(0.36, 0.42, 0.7), Vector2(2, 1)))
	Prim.sphere(world, 0.1, pos + Vector3(0, 3.6, 0),
		Color(0.95, 0.84, 0.5), 1.0)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.44, 0.4, 0.42))
	Prim.box_m(world, Vector3(3.9, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		_wood_mat(Color(0.78, 0.76, 0.82)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.16, 0.2, 0.36), 32)

static func _dead_tree(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	world.add_child(tree)
	var bark := Prim.tex_mat("bark", Color(0.44, 0.42, 0.5), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(tree, 0.22, 0.46, 3.2, Vector3(0, 1.6, 0), bark)
	trunk.rotation.z = deg_to_rad(4)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + 0.45
		var branch := Prim.cylinder_m(tree, 0.045, 0.13, 1.9,
			Vector3(sin(angle) * 0.78, 3.35, cos(angle) * 0.78), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 54.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 54.0)
		Prim.sphere(tree, 0.09,
			Vector3(sin(angle) * 1.5, 3.95, cos(angle) * 1.5),
			Color(0.66, 0.92, 1), 1.15)
	Prim.soft_disc(tree, 1.15, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(tree, Vector3(0.9, 2.6, 0.9), Vector3(0, 1.3, 0),
		Color(0, 0, 0, 0))

static func _crystal(world: Node3D, pos: Vector3, scale_f: float,
		color := Color(0.72, 0.58, 1)) -> void:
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
		Color(0.85, 0.92, 1), 1.5)
	Prim.soft_disc(crystal, 0.85, Vector3(0, 0.04, 0), 0.18)

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.7)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.12, 1.05, 0.12), pos + Vector3(0, 0.52, 0),
			_stone_mat(Color(0.5, 0.54, 0.68)))
		Prim.cone_m(world, 0.13, 0.34, pos + Vector3(0, 1.2, 0),
			_stone_mat(Color(0.44, 0.48, 0.62)))
	for hy in [0.82, 0.42]:
		var rail := Prim.box_m(world, Vector3(length, 0.09, 0.07),
			(from + to) / 2.0 + Vector3(0, hy, 0),
			_stone_mat(Color(0.48, 0.52, 0.66)))
		rail.rotation.y = -atan2(dir.z, dir.x)

# ------------------------------------------------------------ zonas
static func _ruined_house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color, roof: Color, broken := true) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	Prim.box_m(house, Vector3(5.8, 0.32, 5.0), Vector3(0, 0.16, 0),
		_stone_mat())
	Prim.box_m(house, Vector3(5.0, 2.9, 4.2), Vector3(0, 1.75, 0),
		_plaster_mat())
	Prim.box_m(house, Vector3(5.2, 0.34, 4.4), Vector3(0, 3.18, 0),
		Prim.tex_mat("cloth", accent, Vector2(3, 0.8)))
	var roof_mesh := Prim.prism_m(house, Vector3(5.7, 1.9, 4.9),
		Vector3(0.35 if broken else 0.0, 4.25, 0),
		Prim.tex_mat("roof_tiles", roof, Vector2(3, 1.8)))
	roof_mesh.rotation.y = deg_to_rad(90)
	if broken:
		roof_mesh.rotation.z = deg_to_rad(7)
		# Buraco no telhado: viga exposta + entulho ao lado.
		Prim.box_m(house, Vector3(0.18, 0.18, 4.6), Vector3(-1.4, 4.7, 0),
			_wood_mat(Color(0.4, 0.36, 0.38)))
		var rubble := Prim.sphere_m(house, 0.85, Vector3(3.1, 0.34, 1.8),
			_stone_mat(Color(0.6, 0.64, 0.78)))
		rubble.scale = Vector3(1.3, 0.55, 1.0)
	Prim.box_m(house, Vector3(1.0, 2.0, 0.14), Vector3(-0.9, 1.3, 2.14),
		_wood_mat(Color(0.42, 0.44, 0.58)))
	Prim.sphere(house, 0.07, Vector3(-0.55, 1.3, 2.24),
		Color(0.95, 0.8, 0.4), 0.8)
	for wx in [1.0, -1.95]:
		Prim.box_m(house, Vector3(0.82, 0.95, 0.12), Vector3(wx, 2.05, 2.14),
			Prim.gloss_mat(Color(0.66, 0.92, 1), 0.2, 0.0, 1.3, 0.92))
		Prim.box(house, Vector3(0.96, 0.12, 0.18), Vector3(wx, 2.6, 2.16),
			accent)
	Prim.cylinder_m(house, 0.27, 0.36, 1.5, Vector3(1.6, 4.9, -0.8),
		_stone_mat())
	if not broken:
		Prim.ambient_particles(house, "FumacaReino", Vector3(1.6, 6.0, -0.8),
			Vector3(0.3, 0.35, 0.3), Color(0.85, 0.88, 0.98, 0.6),
			12, 2.6, Vector3(0.4, 0.75, 0), Vector3.ZERO, 0.12, true, 22.0)
	_banner(house, Vector3(2.05, 2.5, 2.2), accent)
	Prim.soft_disc(house, 3.5, Vector3(0, 0.04, 0), 0.18)
	Prim.static_box(house, Vector3(5.2, 3.6, 4.4), Vector3(0, 1.8, 0),
		Color(0, 0, 0, 0))

static func _plaza(world: Node3D) -> void:
	# Praca da Fonte: acampamento seguro dos fantasmas gentis.
	_ruined_house(world, Vector3(15, 0, 47), deg_to_rad(-16),
		Color(0.36, 0.62, 0.9), Color(0.34, 0.42, 0.72), false)
	_ruined_house(world, Vector3(-15, 0, 47), deg_to_rad(14),
		Color(0.55, 0.45, 0.85), Color(0.42, 0.38, 0.7), false)
	_ruined_house(world, Vector3(16, 0, 67), deg_to_rad(168),
		Color(0.4, 0.78, 0.78), Color(0.32, 0.52, 0.66))
	# Forja do Aldric: pedra escura, fogo espectral azul e bigorna.
	var forge := Node3D.new()
	forge.position = Vector3(-8, 0.2, 45.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.4, 1.9, 1.8), Vector3(0, 0.95, 0),
		_stone_mat(Color(0.5, 0.54, 0.68)))
	Prim.box(forge, Vector3(1.2, 0.95, 0.2), Vector3(0, 0.76, 0.92),
		Color(0.55, 0.85, 1), 1.6)
	Prim.cone_m(forge, 0.44, 1.0, Vector3(0, 0.82, 0.98),
		Prim.gloss_mat(Color(0.82, 0.94, 1), 0.3, 0.0, 1.8, 0.9))
	Prim.cylinder_m(forge, 0.32, 0.4, 2.0, Vector3(0.75, 2.6, -0.3),
		_stone_mat())
	Prim.ambient_particles(forge, "FagulhasForjaReino",
		Vector3(0, 1.5, 0.9), Vector3(0.4, 0.4, 0.3),
		Color(0.72, 0.92, 1, 0.95), 16, 1.1,
		Vector3(0.2, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.8, 1.8)
	forge_light.light_color = Color(0.6, 0.86, 1)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.0
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-6.1, 0.45, 48.6),
		Color(0.4, 0.44, 0.56))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-6.1, 0.82, 48.6),
		Color(0.72, 0.78, 0.9))
	# Banca de reliquias da Morgana.
	Prim.box_m(world, Vector3(2.7, 0.95, 1.0), Vector3(8.5, 0.68, 64.4),
		_wood_mat())
	for i in range(5):
		Prim.box(world, Vector3(0.6, 0.1, 1.8),
			Vector3(7.3 + i * 0.6, 2.66, 64.4),
			Color(0.42, 0.36, 0.72) if i % 2 == 0
				else Color(0.88, 0.86, 0.92))
	for sx in [-1.25, 1.25]:
		Prim.cylinder(world, 0.05, 0.05, 2.45, Vector3(8.5 + sx, 1.42, 64.4),
			Color(0.44, 0.4, 0.44))
	for spec in [[Vector3(7.9, 1.2, 64.3), Color(0.72, 0.58, 1)],
			[Vector3(8.5, 1.2, 64.4), Color(0.62, 0.92, 1)],
			[Vector3(9.1, 1.2, 64.3), Color(0.95, 0.82, 0.45)]]:
		_crystal(world, spec[0], 0.5, spec[1])
	# Fonte fantasma no centro: agua luminosa e estatua da memoria.
	var fountain := Node3D.new()
	fountain.position = Vector3(0, 0.2, 52)
	world.add_child(fountain)
	Prim.cylinder_m(fountain, 2.0, 2.25, 0.65, Vector3(0, 0.32, 0),
		_stone_mat(Color(0.7, 0.74, 0.86)))
	Prim.cylinder_m(fountain, 1.72, 1.72, 0.16, Vector3(0, 0.66, 0),
		Prim.tex_mat("water", Color(0.45, 0.78, 0.98), Vector2(2.4, 2.4),
			0.15, 0.92, 0.15))
	Prim.cylinder_m(fountain, 0.24, 0.38, 1.7, Vector3(0, 1.4, 0),
		_stone_mat(Color(0.74, 0.78, 0.9)))
	_crystal(fountain, Vector3(0, 2.15, 0), 0.95, Color(0.62, 0.9, 1))
	Prim.ambient_particles(fountain, "FonteReino", Vector3(0, 2.6, 0),
		Vector3(0.55, 0.4, 0.55), Color(0.72, 0.92, 1, 0.92),
		22, 1.3, Vector3(0, 1.1, 0), Vector3(0, -1.6, 0), 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.0, 0)
	light.light_color = Color(0.62, 0.86, 1)
	light.omni_range = 15.0
	light.light_energy = 1.05
	fountain.add_child(light)
	Prim.static_box(fountain, Vector3(4.0, 1.3, 4.0), Vector3(0, 0.65, 0),
		Color(0, 0, 0, 0))
	_banner_pole(world, Vector3(-6, 0, 62), Color(0.36, 0.62, 0.9))
	_banner_pole(world, Vector3(6, 0, 62), Color(0.55, 0.45, 0.85))
	_banner_pole(world, Vector3(-6, 0, 44), Color(0.4, 0.78, 0.78))
	_banner_pole(world, Vector3(6, 0, 44), Color(0.36, 0.62, 0.9))
	_dead_tree(world, Vector3(-13, 0, 60), 1.25)
	_dead_tree(world, Vector3(13.5, 0, 56), 1.1)
	for pos in [Vector3(-4, 0.2, 48), Vector3(4, 0.2, 48),
			Vector3(-4, 0.2, 68), Vector3(4, 0.2, 68),
			Vector3(12, 0.2, 52), Vector3(-12, 0.2, 52)]:
		_soul_lantern(world, pos)
	_sign(world, Vector3(3.4, 0.2, 60), "Praça da Fonte")
	_sign(world, Vector3(-3.6, 0, 40), "Ruas Assombradas ↓")
	_sign(world, Vector3(3.6, 0, 72), "Portal — Celeste")

static func _haunted_streets(world: Node3D) -> void:
	# Encruzilhada central com casas partidas e estandartes.
	var accents := [Color(0.36, 0.62, 0.9), Color(0.55, 0.45, 0.85),
		Color(0.4, 0.78, 0.78), Color(0.72, 0.5, 0.62)]
	var houses := [
		[Vector3(-13, 0, 30), deg_to_rad(88)], [Vector3(13, 0, 30), deg_to_rad(-88)],
		[Vector3(-13, 0, 2), deg_to_rad(92)], [Vector3(13, 0, 2), deg_to_rad(-92)],
		[Vector3(-24, 0, 27), deg_to_rad(180)], [Vector3(24, 0, 27), deg_to_rad(180)],
		[Vector3(-24, 0, 5), 0.0], [Vector3(24, 0, 5), 0.0],
		[Vector3(-36, 0, 27), deg_to_rad(178)], [Vector3(36, 0, 27), deg_to_rad(182)],
		[Vector3(-36, 0, 5), deg_to_rad(2)], [Vector3(36, 0, 5), deg_to_rad(-2)],
		[Vector3(-13, 0, -16), deg_to_rad(90)], [Vector3(13, 0, -16), deg_to_rad(-90)],
		[Vector3(-13, 0, -34), deg_to_rad(88)], [Vector3(13, 0, -34), deg_to_rad(-88)],
	]
	for i in range(houses.size()):
		_ruined_house(world, houses[i][0], houses[i][1],
			accents[i % 4], Color(0.34, 0.4, 0.68), i % 3 != 0)
	# Rosa dos ventos de pedra no cruzamento + cristal da guarda.
	Prim.cylinder_m(world, 3.6, 3.9, 0.24, Vector3(0, 0.12, 16),
		_stone_mat(Color(0.72, 0.76, 0.88)))
	for i in range(4):
		var angle := TAU * float(i) / 4.0
		var point := Prim.cone_m(world, 0.55, 2.7,
			Vector3(sin(angle) * 2.1, 0.32, 16 + cos(angle) * 2.1),
			_gold_mat())
		point.rotation.x = deg_to_rad(90)
		point.rotation.y = angle
		point.scale.y = 0.35
	_crystal(world, Vector3(0, 0.24, 16), 1.2, Color(0.62, 0.9, 1))
	for spec in [[Vector3(-7, 0, 23), Color(0.36, 0.62, 0.9)],
			[Vector3(7, 0, 23), Color(0.55, 0.45, 0.85)],
			[Vector3(-7, 0, 9), Color(0.4, 0.78, 0.78)],
			[Vector3(7, 0, 9), Color(0.36, 0.62, 0.9)],
			[Vector3(-7, 0, -24), Color(0.55, 0.45, 0.85)],
			[Vector3(7, 0, -24), Color(0.4, 0.78, 0.78)]]:
		_banner_pole(world, spec[0], spec[1])
	for pos in [Vector3(-4.5, 0, 34), Vector3(4.5, 0, 34),
			Vector3(-20, 0, 20.5), Vector3(20, 0, 20.5),
			Vector3(-20, 0, 11.5), Vector3(20, 0, 11.5),
			Vector3(-4.5, 0, -8), Vector3(4.5, 0, -8),
			Vector3(-4.5, 0, -42), Vector3(4.5, 0, -42)]:
		_soul_lantern(world, pos)
	_sign(world, Vector3(-11, 0, 20), "← Biblioteca Esquecida")
	_sign(world, Vector3(11, 0, 20), "Cemitério Memorial →")
	_sign(world, Vector3(4.2, 0, 24), "Praça da Fonte ↑")
	_sign(world, Vector3(4.2, 0, -44), "Ruínas do Trono ↓")
	_dead_tree(world, Vector3(-20, 0, 36), 1.15)
	_dead_tree(world, Vector3(20, 0, -6), 1.2)
	_dead_tree(world, Vector3(-20, 0, -42), 1.05)

static func _bookshelf(parent: Node3D, pos: Vector3, rot_y: float) -> void:
	var shelf := Node3D.new()
	shelf.position = pos
	shelf.rotation.y = rot_y
	parent.add_child(shelf)
	Prim.box_m(shelf, Vector3(2.6, 3.4, 0.5), Vector3(0, 1.7, 0),
		_wood_mat(Color(0.46, 0.4, 0.46)))
	var book_colors := [Color(0.72, 0.36, 0.4), Color(0.34, 0.58, 0.86),
		Color(0.42, 0.78, 0.58), Color(0.92, 0.74, 0.36),
		Color(0.6, 0.48, 0.88), Color(0.88, 0.86, 0.8)]
	for row in range(4):
		Prim.box_m(shelf, Vector3(2.4, 0.1, 0.56),
			Vector3(0, 0.55 + row * 0.78, 0.06), _wood_mat(Color(0.56, 0.48, 0.5)))
		for i in range(7):
			if (row * 7 + i) % 9 == 4:
				continue  # livro faltando (pagina perdida)
			Prim.box(shelf, Vector3(0.24, 0.58, 0.34),
				Vector3(-0.95 + i * 0.32, 0.9 + row * 0.78, 0.12),
				book_colors[(row + i) % 6])
	Prim.static_box(shelf, Vector3(2.7, 3.4, 0.7), Vector3(0, 1.7, 0),
		Color(0, 0, 0, 0))

static func _library(world: Node3D) -> void:
	var center := Vector3(-50, 0, 18)
	var disc := Prim.cylinder_m(world, 15.5, 16.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.66, 0.7, 0.84)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Fachada com colunas, frontao partido e cupula de vidro fantasma.
	var lib := Node3D.new()
	lib.position = center + Vector3(-4, 0, -2)
	world.add_child(lib)
	Prim.box_m(lib, Vector3(15, 0.5, 11), Vector3(0, 0.25, 0), _stone_mat())
	Prim.box_m(lib, Vector3(13.5, 6.2, 9.5), Vector3(0, 3.6, -0.6),
		_plaster_mat(Color(0.8, 0.79, 0.88)))
	for cx in [-6.0, -3.6, -1.2, 1.2, 3.6, 6.0]:
		Prim.cylinder_m(lib, 0.42, 0.52, 6.4, Vector3(cx, 3.7, 4.6),
			_stone_mat(Color(0.74, 0.78, 0.9)))
		Prim.box_m(lib, Vector3(1.15, 0.4, 1.15), Vector3(cx, 7.05, 4.6),
			_stone_mat())
	var pediment := Prim.prism_m(lib, Vector3(15.5, 2.6, 1.4),
		Vector3(0, 8.4, 4.4), _stone_mat(Color(0.7, 0.74, 0.88)))
	pediment.rotation.z = deg_to_rad(2.5)
	Prim.sphere(lib, 0.85, Vector3(0, 8.35, 5.2), Color(0.62, 0.9, 1), 1.1) \
		.scale = Vector3(1, 1.2, 0.3)
	var dome := Prim.sphere_m(lib, 4.6, Vector3(0, 7.2, -1.2),
		Prim.gloss_mat(Color(0.55, 0.82, 0.98), 0.18, 0.0, 0.8, 0.55))
	dome.scale.y = 0.72
	Prim.cone_m(lib, 0.5, 1.6, Vector3(0, 11.2, -1.2), _gold_mat())
	for wx in [-4.8, -2.4, 2.4, 4.8]:
		Prim.box_m(lib, Vector3(1.15, 2.4, 0.14), Vector3(wx, 3.6, 4.22),
			Prim.gloss_mat(Color(0.7, 0.92, 1), 0.2, 0.0, 1.35, 0.92))
	Prim.box_m(lib, Vector3(1.9, 3.4, 0.18), Vector3(0, 2.2, 4.24),
		_wood_mat(Color(0.4, 0.42, 0.6)))
	_banner(lib, Vector3(-6.9, 4.6, 4.5), Color(0.36, 0.62, 0.9))
	_banner(lib, Vector3(6.9, 4.6, 4.5), Color(0.55, 0.45, 0.85))
	Prim.static_box(lib, Vector3(14.2, 7.2, 10.4), Vector3(0, 3.6, 0),
		Color(0, 0, 0, 0))
	# Estantes ao ar livre (a biblioteca transborda para a praca).
	_bookshelf(world, center + Vector3(8.5, 0, 6), deg_to_rad(-24))
	_bookshelf(world, center + Vector3(11, 0, -2), deg_to_rad(-78))
	_bookshelf(world, center + Vector3(-11.5, 0, 7), deg_to_rad(18))
	# Mesa de leitura com livro aberto luminoso.
	Prim.box_m(world, Vector3(2.4, 0.16, 1.3), center + Vector3(6, 0.95, 9),
		_wood_mat())
	for lx in [-1.0, 1.0]:
		Prim.box_m(world, Vector3(0.16, 0.9, 1.1),
			center + Vector3(6 + lx, 0.45, 9), _wood_mat())
	Prim.box(world, Vector3(0.85, 0.08, 0.62), center + Vector3(5.62, 1.08, 9),
		Color(0.94, 0.92, 0.84)).rotation.z = deg_to_rad(7)
	Prim.box(world, Vector3(0.85, 0.08, 0.62), center + Vector3(6.4, 1.08, 9),
		Color(0.9, 0.9, 0.96)).rotation.z = deg_to_rad(-7)
	Prim.sphere(world, 0.16, center + Vector3(6, 1.35, 9),
		Color(0.72, 0.92, 1), 1.4)
	_dead_tree(world, center + Vector3(12, 0, 10), 1.2)
	_dead_tree(world, center + Vector3(-13, 0, -8), 1.1)
	_soul_lantern(world, center + Vector3(9, 0, 11))
	_soul_lantern(world, center + Vector3(-9, 0, 11))
	_sign(world, center + Vector3(10, 0, 3.4), "Biblioteca Esquecida")
	Prim.ambient_particles(world, "PaginasBiblioteca",
		center + Vector3(0, 2.4, 4), Vector3(10, 2.0, 8),
		Color(0.92, 0.92, 0.98, 0.9), 26, 3.4,
		Vector3(0.7, -0.3, 0.15), Vector3.ZERO, 0.07, false, 30.0)

static func _archives(world: Node3D) -> void:
	var center := Vector3(-50, 0, -30)
	var disc := Prim.cylinder_m(world, 14.5, 15.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.6, 0.64, 0.8)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Cofre de arquivos: parede de pedra, porta secreta com runas e
	# estantes em circulo guardando o nome apagado.
	var vault := Node3D.new()
	vault.position = center + Vector3(-3, 0, -3)
	world.add_child(vault)
	Prim.box_m(vault, Vector3(13, 0.5, 10), Vector3(0, 0.25, 0), _stone_mat())
	Prim.box_m(vault, Vector3(11.5, 5.4, 8.5), Vector3(0, 3.2, -0.5),
		_stone_mat(Color(0.56, 0.6, 0.76)))
	var roof := Prim.prism_m(vault, Vector3(12.6, 2.4, 9.6),
		Vector3(0, 7.1, -0.5),
		Prim.tex_mat("roof_tiles", Color(0.36, 0.38, 0.64), Vector2(3, 1.8)))
	roof.rotation.y = deg_to_rad(90)
	roof.rotation.z = deg_to_rad(-4)
	# Porta secreta: arco de runas violetas no centro da fachada.
	Prim.box_m(vault, Vector3(2.2, 3.8, 0.2), Vector3(0, 2.3, 3.82),
		_wood_mat(Color(0.36, 0.34, 0.52)))
	var arch := Prim.torus_m(vault, 1.25, 1.6, Vector3(0, 4.1, 3.9),
		_crystal_mat(Color(0.72, 0.58, 1)))
	arch.scale = Vector3(1, 0.62, 0.4)
	for i in range(7):
		var angle := PI * float(i) / 6.0
		Prim.sphere(vault, 0.11,
			Vector3(cos(angle) * 1.45, 4.1 + sin(angle) * 0.95, 4.02),
			Color(0.82, 0.7, 1), 1.5)
	Prim.sphere(vault, 0.3, Vector3(0, 2.6, 4.0), Color(0.72, 0.58, 1), 1.4) \
		.scale = Vector3(1, 1.3, 0.35)
	for wx in [-4.2, 4.2]:
		Prim.box_m(vault, Vector3(1.0, 1.9, 0.14), Vector3(wx, 3.4, 3.82),
			Prim.gloss_mat(Color(0.72, 0.62, 1), 0.2, 0.0, 1.3, 0.92))
	_banner(vault, Vector3(-6.1, 4.2, 3.9), Color(0.55, 0.45, 0.85))
	_banner(vault, Vector3(6.1, 4.2, 3.9), Color(0.36, 0.62, 0.9))
	Prim.static_box(vault, Vector3(12.2, 6.4, 9.2), Vector3(0, 3.2, -0.3),
		Color(0, 0, 0, 0))
	for spec in [[center + Vector3(9, 0, 5), -30.0],
			[center + Vector3(11, 0, -4), -82.0],
			[center + Vector3(-11, 0, 6), 22.0],
			[center + Vector3(4, 0, 10), 168.0]]:
		_bookshelf(world, spec[0], deg_to_rad(spec[1]))
	_crystal(world, center + Vector3(8, 0, -9), 1.15)
	_crystal(world, center + Vector3(-12, 0, -7), 0.9, Color(0.62, 0.9, 1))
	_dead_tree(world, center + Vector3(12, 0, 8), 1.25)
	_dead_tree(world, center + Vector3(-13, 0, 2), 1.05)
	_soul_lantern(world, center + Vector3(7, 0, 8), Color(0.82, 0.7, 1))
	_soul_lantern(world, center + Vector3(-8, 0, 8), Color(0.82, 0.7, 1))
	_sign(world, center + Vector3(9, 0, 2), "Arquivos Secretos")
	Prim.ambient_particles(world, "RunasArquivos",
		center + Vector3(-3, 2.6, 2), Vector3(8, 2.2, 7),
		Color(0.82, 0.7, 1, 0.92), 26, 3.0,
		Vector3(0.4, 0.5, 0.1), Vector3.ZERO, 0.055, true, 30.0)

static func _cemetery(world: Node3D) -> void:
	var center := Vector3(50, 0, 18)
	var disc := Prim.cylinder_m(world, 15.5, 16.2, 0.2,
		center + Vector3(0, 0.1, 0),
		Prim.tex_mat("grass", Color(0.44, 0.56, 0.52), Vector2(8, 8)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fence(world, center + Vector3(-14, 0, 12), center + Vector3(-4, 0, 12))
	_fence(world, center + Vector3(4, 0, 12), center + Vector3(14, 0, 12))
	_fence(world, center + Vector3(-14, 0, -12), center + Vector3(14, 0, -12))
	# Lapides organizadas em fileiras com flores fantasma.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1818
	for row in range(4):
		for i in range(6):
			var pos := center + Vector3(-11.5 + i * 4.6, 0, 7.5 - row * 4.6)
			if absf(pos.x - center.x) < 3.4 and row < 2:
				continue  # caminho do memorial
			var stone := Prim.box_m(world, Vector3(0.95, 1.35, 0.22),
				pos + Vector3(0, 0.68, 0),
				_stone_mat(Color(0.72, 0.76, 0.88)))
			stone.rotation.z = deg_to_rad(rng.randf_range(-5, 5))
			Prim.sphere(world, 0.16, pos + Vector3(0, 1.48, 0),
				Color(0.72, 0.92, 1), 0.9).scale = Vector3(1.4, 0.55, 0.5)
			for f in range(3):
				Prim.sphere(world, 0.09,
					pos + Vector3(-0.4 + f * 0.4, 0.22, 0.55),
					Color(0.82, 0.72, 1) if f % 2 == 0
						else Color(0.66, 0.92, 1), 0.85)
	# Memorial central: obelisco com chama da memoria e estatua da guarda.
	var memorial := Node3D.new()
	memorial.position = center + Vector3(0, 0, -2)
	world.add_child(memorial)
	Prim.cylinder_m(memorial, 3.4, 3.9, 0.45, Vector3(0, 0.22, 0),
		_stone_mat(Color(0.7, 0.74, 0.88)))
	Prim.box_m(memorial, Vector3(1.7, 1.1, 1.7), Vector3(0, 0.95, 0),
		_stone_mat())
	var obelisk := Prim.cone_m(memorial, 0.95, 5.6, Vector3(0, 4.25, 0),
		_stone_mat(Color(0.76, 0.8, 0.92)))
	obelisk.scale = Vector3(1, 1, 0.72)
	Prim.sphere(memorial, 0.42, Vector3(0, 7.35, 0),
		Color(0.72, 0.92, 1), 1.7)
	Prim.ambient_particles(memorial, "ChamaMemoria", Vector3(0, 7.3, 0),
		Vector3(0.5, 0.6, 0.5), Color(0.72, 0.92, 1, 0.95),
		18, 1.6, Vector3(0.2, 0.8, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 7.2, 1.5)
	light.light_color = Color(0.62, 0.86, 1)
	light.omni_range = 16.0
	light.light_energy = 1.05
	memorial.add_child(light)
	Prim.static_box(memorial, Vector3(2.2, 5.5, 2.2), Vector3(0, 2.75, 0),
		Color(0, 0, 0, 0))
	_knight_statue(world, center + Vector3(-5.5, 0, 9), 1.0)
	_knight_statue(world, center + Vector3(5.5, 0, 9), 1.0)
	_dead_tree(world, center + Vector3(-13, 0, -9), 1.3)
	_dead_tree(world, center + Vector3(13, 0, -8), 1.15)
	_banner_pole(world, center + Vector3(-4, 0, 12), Color(0.36, 0.62, 0.9))
	_banner_pole(world, center + Vector3(4, 0, 12), Color(0.55, 0.45, 0.85))
	_soul_lantern(world, center + Vector3(-9, 0, 11))
	_soul_lantern(world, center + Vector3(9, 0, 11))
	_sign(world, center + Vector3(-10, 0, 13.5), "Cemitério Memorial")

static func _knight_statue(world: Node3D, pos: Vector3,
		scale_f: float) -> void:
	var statue := Node3D.new()
	statue.position = pos
	statue.scale = Vector3.ONE * scale_f
	statue.rotation.y = deg_to_rad(180)
	world.add_child(statue)
	var stone := _stone_mat(Color(0.74, 0.78, 0.9))
	Prim.box_m(statue, Vector3(1.6, 0.7, 1.6), Vector3(0, 0.35, 0), stone)
	Prim.capsule_m(statue, 0.44, 1.95, Vector3(0, 1.8, 0), stone)
	Prim.sphere_m(statue, 0.37, Vector3(0, 3.0, 0), stone)
	Prim.cone_m(statue, 0.42, 0.75, Vector3(0, 3.5, 0), stone)
	Prim.box(statue, Vector3(0.5, 0.1, 0.08), Vector3(0, 3.02, 0.34),
		Color(0.62, 0.92, 1), 1.1)
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(statue, 0.34, Vector3(sx * 0.58, 2.45, 0), stone)
		var arm := Prim.capsule_m(statue, 0.16, 1.0,
			Vector3(sx * 0.62, 1.85, 0.18), stone)
		arm.rotation.z = deg_to_rad(sx * 18)
	# Espada fincada e escudo com emblema.
	Prim.box_m(statue, Vector3(0.12, 1.7, 0.05), Vector3(0, 1.35, 0.55),
		Prim.gloss_mat(Color(0.82, 0.88, 0.98), 0.22, 0.7, 0.55))
	Prim.box_m(statue, Vector3(0.62, 0.12, 0.1), Vector3(0, 2.24, 0.55),
		_gold_mat())
	Prim.cylinder_m(statue, 0.045, 0.045, 0.42, Vector3(0, 2.5, 0.55),
		_wood_mat())
	var shield := Prim.box_m(statue, Vector3(0.85, 1.15, 0.12),
		Vector3(-0.72, 1.55, 0.42), stone)
	shield.rotation.y = deg_to_rad(18)
	Prim.sphere(statue, 0.2, Vector3(-0.78, 1.7, 0.52),
		Color(0.62, 0.92, 1), 1.1).scale = Vector3(1, 1.25, 0.35)
	Prim.static_box(statue, Vector3(1.5, 3.4, 1.5), Vector3(0, 1.7, 0),
		Color(0, 0, 0, 0))

static func _castle(world: Node3D) -> void:
	var center := Vector3(50, 0, -30)
	var disc := Prim.cylinder_m(world, 16.5, 17.2, 0.2,
		center + Vector3(0, 0.1, 0), _cobble_mat(Color(0.62, 0.66, 0.82)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Castelo partido: torreao central rachado, duas torres (uma sem
	# telhado), portao em arco e gargulas de pedra vigiando.
	var keep := Node3D.new()
	keep.position = center + Vector3(2, 0, -4)
	world.add_child(keep)
	Prim.box_m(keep, Vector3(14, 0.5, 11), Vector3(0, 0.25, 0), _stone_mat())
	Prim.box_m(keep, Vector3(12, 8.2, 9.5), Vector3(0, 4.6, -0.5),
		_stone_mat(Color(0.6, 0.64, 0.8)))
	for i in range(7):
		if i == 4:
			continue  # ameia desabada
		Prim.box_m(keep, Vector3(1.3, 1.2, 0.9),
			Vector3(-5.4 + i * 1.8, 9.3, 4.0),
			_stone_mat(Color(0.56, 0.6, 0.76)))
	# Rachadura luminosa descendo a fachada.
	for i in range(5):
		Prim.box(keep, Vector3(0.16, 1.5, 0.08),
			Vector3(2.6 - i * 0.34, 7.6 - i * 1.45, 4.32),
			Color(0.72, 0.62, 1), 1.25).rotation.z = deg_to_rad(14 - i * 6)
	for wx in [-4.4, -2.2, 2.2, 4.4]:
		Prim.box_m(keep, Vector3(0.95, 1.9, 0.14), Vector3(wx, 5.6, 4.32),
			Prim.gloss_mat(Color(0.7, 0.92, 1), 0.2, 0.0, 1.3, 0.92))
	Prim.box_m(keep, Vector3(2.6, 4.2, 0.22), Vector3(0, 2.5, 4.34),
		_wood_mat(Color(0.38, 0.38, 0.54)))
	var arch := Prim.torus_m(keep, 1.5, 1.9, Vector3(0, 4.55, 4.42),
		_stone_mat(Color(0.72, 0.76, 0.9)))
	arch.scale = Vector3(1, 0.6, 0.42)
	Prim.sphere(keep, 0.34, Vector3(0, 4.7, 4.55), Color(0.95, 0.82, 0.45),
		1.2).scale = Vector3(1, 1.25, 0.35)
	_banner(keep, Vector3(-5.6, 6.2, 4.45), Color(0.36, 0.62, 0.9))
	_banner(keep, Vector3(5.6, 6.2, 4.45), Color(0.55, 0.45, 0.85))
	Prim.static_box(keep, Vector3(12.6, 8.6, 10.2), Vector3(0, 4.3, -0.3),
		Color(0, 0, 0, 0))
	_tower(world, center + Vector3(-9, 0, -8), 1.05, false)
	_tower(world, center + Vector3(12, 0, -8), 1.05, true)
	# Gargulas de pedra sobre pilares no patio.
	for gx in [-7.0, 7.0]:
		Prim.cylinder_m(world, 0.55, 0.72, 2.2,
			center + Vector3(gx, 1.1, 8), _stone_mat())
		_gargoyle_statue(world, center + Vector3(gx, 2.2, 8), 0.95)
		Prim.static_box(world, Vector3(1.4, 2.2, 1.4),
			center + Vector3(gx, 1.1, 8), Color(0, 0, 0, 0))
	_knight_statue(world, center + Vector3(-4.5, 0, 11), 1.05)
	_knight_statue(world, center + Vector3(4.5, 0, 11), 1.05)
	var rubble := Prim.sphere_m(world, 1.5, center + Vector3(11, 0.5, 4),
		_stone_mat(Color(0.6, 0.64, 0.78)))
	rubble.scale = Vector3(1.4, 0.55, 1.1)
	_crystal(world, center + Vector3(-12, 0, 6), 1.0)
	_dead_tree(world, center + Vector3(-13, 0, -2), 1.2)
	_banner_pole(world, center + Vector3(-9, 0, 12), Color(0.36, 0.62, 0.9))
	_banner_pole(world, center + Vector3(9, 0, 12), Color(0.55, 0.45, 0.85))
	_soul_lantern(world, center + Vector3(-6, 0, 13))
	_soul_lantern(world, center + Vector3(6, 0, 13))
	_sign(world, center + Vector3(-11, 0, 13.5), "Castelo Partido")

static func _gargoyle_statue(world: Node3D, pos: Vector3,
		scale_f: float) -> void:
	var statue := Node3D.new()
	statue.position = pos
	statue.scale = Vector3.ONE * scale_f
	statue.rotation.y = deg_to_rad(180)
	world.add_child(statue)
	var stone := _stone_mat(Color(0.58, 0.62, 0.78))
	var body := Prim.sphere_m(statue, 0.55, Vector3(0, 0.62, 0), stone)
	body.scale = Vector3(0.95, 1.05, 0.9)
	Prim.sphere_m(statue, 0.38, Vector3(0, 1.42, 0.12), stone)
	for sx in [-1.0, 1.0]:
		var horn := Prim.cone_m(statue, 0.11, 0.55,
			Vector3(sx * 0.3, 1.85, 0.02), stone)
		horn.rotation.z = deg_to_rad(-sx * 26)
		Prim.sphere(statue, 0.07, Vector3(sx * 0.14, 1.46, 0.46),
			Color(0.72, 0.62, 1), 1.3)
		var wing := Prim.sphere_m(statue, 0.62,
			Vector3(sx * 0.78, 1.05, -0.3), stone)
		wing.scale = Vector3(1.25, 0.42, 0.55)
		wing.rotation.z = deg_to_rad(sx * 34)
		Prim.capsule_m(statue, 0.15, 0.85, Vector3(sx * 0.52, 0.55, 0.3),
			stone).rotation.x = deg_to_rad(24)
		for cx in [-0.1, 0.02, 0.14]:
			Prim.cone_m(statue, 0.04, 0.24,
				Vector3(sx * 0.52 + cx, 0.12, 0.62), stone) \
				.rotation.x = deg_to_rad(96)

static func _throne_ruins(world: Node3D) -> void:
	var center := Vector3(0, 0, -58)
	# Plataforma em degraus, colunas partidas e o trono vazio.
	Prim.cylinder_m(world, 16.5, 17.4, 0.4, center + Vector3(0, 0.2, 0),
		_stone_mat(Color(0.64, 0.68, 0.84)))
	Prim.cylinder_m(world, 13.5, 14.2, 0.4, center + Vector3(0, 0.55, -2),
		_cobble_mat(Color(0.72, 0.75, 0.88)))
	var ring := Prim.torus_m(world, 10.4, 10.9, center + Vector3(0, 0.82, -1),
		_crystal_mat(Color(0.72, 0.58, 1)))
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	var inner := Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.8, -1),
		_gold_mat())
	inner.rotation.x = deg_to_rad(90)
	inner.scale = Vector3(1, 1, 0.2)
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 14.6, 0, -1 + cos(angle) * 13.4)
		var height := 3.2 + (i % 3) * 1.5
		Prim.cylinder_m(world, 0.55, 0.72, height,
			pos + Vector3(0, height / 2.0, 0),
			_stone_mat(Color(0.72, 0.76, 0.9)))
		Prim.box_m(world, Vector3(1.6, 0.42, 1.6), pos + Vector3(0, 0.21, 0),
			_stone_mat())
		if i % 2 == 0:
			_crystal(world, pos + Vector3(0, height + 0.1, 0), 0.7,
				Color(0.72, 0.58, 1) if i % 4 == 0 else Color(0.62, 0.9, 1))
		Prim.static_box(world, Vector3(1.4, height, 1.4),
			pos + Vector3(0, height / 2.0, 0), Color(0, 0, 0, 0))
	# Trono monumental partido atras da arena.
	var throne := Node3D.new()
	throne.position = center + Vector3(0, 0.75, -13)
	world.add_child(throne)
	Prim.box_m(throne, Vector3(4.6, 0.6, 3.6), Vector3(0, 0.3, 0),
		_stone_mat())
	Prim.box_m(throne, Vector3(3.2, 1.1, 2.6), Vector3(0, 1.1, 0.2),
		Prim.tex_mat("cloth", Color(0.42, 0.36, 0.72), Vector2(2, 1.4)))
	var back := Prim.box_m(throne, Vector3(3.6, 6.4, 0.7),
		Vector3(-0.25, 4.4, -1.35), _stone_mat(Color(0.66, 0.7, 0.86)))
	back.rotation.z = deg_to_rad(3)
	for sx in [-1.0, 1.0]:
		Prim.box_m(throne, Vector3(0.75, 2.2, 2.6),
			Vector3(sx * 1.95, 1.7, 0.2), _stone_mat())
		Prim.sphere(throne, 0.34, Vector3(sx * 1.95, 3.0, 1.35),
			Color(0.72, 0.62, 1), 1.2)
		var spike := Prim.cone_m(throne, 0.34, 2.6,
			Vector3(sx * 1.55, 8.2, -1.35), _gold_mat())
		spike.rotation.z = deg_to_rad(-sx * 9)
	Prim.cone_m(throne, 0.42, 3.2, Vector3(-0.25, 8.9, -1.35), _gold_mat())
	Prim.sphere(throne, 0.55, Vector3(-0.25, 5.9, -0.92),
		Color(0.72, 0.58, 1), 1.35).scale = Vector3(1, 1.3, 0.35)
	_banner(throne, Vector3(-3.1, 5.2, -0.8), Color(0.36, 0.62, 0.9))
	_banner(throne, Vector3(2.7, 5.2, -0.8), Color(0.55, 0.45, 0.85))
	var light := OmniLight3D.new()
	light.position = Vector3(0, 5.5, 3)
	light.light_color = Color(0.72, 0.62, 1)
	light.omni_range = 17.0
	light.light_energy = 1.1
	throne.add_child(light)
	Prim.static_box(throne, Vector3(5.2, 5.5, 3.6), Vector3(0, 2.75, -0.4),
		Color(0, 0, 0, 0))
	_knight_statue(world, center + Vector3(-8.5, 0.4, 10), 1.15)
	_knight_statue(world, center + Vector3(8.5, 0.4, 10), 1.15)
	_banner_pole(world, center + Vector3(-6, 0, 13), Color(0.36, 0.62, 0.9))
	_banner_pole(world, center + Vector3(6, 0, 13), Color(0.55, 0.45, 0.85))
	_sign(world, center + Vector3(-9.5, 0, 15), "Ruínas do Trono")
	_soul_lantern(world, center + Vector3(9.5, 0, 14), Color(0.82, 0.7, 1))

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	# Portal do reino: pilares de pedra, arco partido e anel de almas.
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 4.1, 4.7, 0.42, Vector3(0, 0.21, 0),
		_stone_mat(Color(0.68, 0.72, 0.86)))
	for sx in [-2.1, 2.1]:
		Prim.cylinder_m(portal, 0.44, 0.6, 6.4, Vector3(sx, 3.2, 0),
			_stone_mat(Color(0.7, 0.74, 0.88)))
		Prim.box(portal, Vector3(0.16, 3.9, 0.07), Vector3(sx, 3.0, 0.55),
			color, 1.2)
		_crystal(portal, Vector3(sx, 6.35, 0), 0.62, color)
	var arch := Prim.torus_m(portal, 1.95, 2.32, Vector3(0, 6.05, 0),
		_stone_mat(Color(0.72, 0.76, 0.9)))
	arch.scale = Vector3(1, 0.55, 0.5)
	arch.rotation.z = deg_to_rad(3)
	var ring := Prim.torus(portal, 1.65, 2.08, Vector3(0, 3.15, 0), color, 1.4)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.6, Vector3(0, 3.15, 0), color, 1.1, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalReino", Vector3(0, 3.15, 0),
		Vector3(1.4, 1.85, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.55, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.5, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 1.0
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 8.15, 0),
		Color(0.94, 0.96, 1), 46)

static func _tablets(world: Node3D) -> void:
	# Tabuas de Memoria: pedra lavrada com runas e brilho de alma.
	for spec in TABLETS:
		var pos: Vector3 = spec[1]
		var tablet := Node3D.new()
		tablet.position = pos
		tablet.name = "Tabua_" + str(spec[0])
		world.add_child(tablet)
		Prim.box_m(tablet, Vector3(1.5, 0.4, 1.1), Vector3(0, 0.2, 0),
			_stone_mat())
		var slab := Prim.box_m(tablet, Vector3(1.25, 1.9, 0.24),
			Vector3(0, 1.3, 0), _stone_mat(Color(0.76, 0.8, 0.92)))
		slab.rotation.x = deg_to_rad(-8)
		for row in range(4):
			Prim.box(tablet, Vector3(0.85 - row * 0.09, 0.09, 0.05),
				Vector3(0, 1.85 - row * 0.34, 0.16),
				Color(0.62, 0.92, 1), 1.25)
		Prim.sphere(tablet, 0.17, Vector3(0, 2.42, 0.1),
			Color(0.82, 0.72, 1), 1.45)
		Prim.ambient_particles(tablet, "AlmasTabua", Vector3(0, 1.5, 0),
			Vector3(0.55, 0.8, 0.55), Color(0.72, 0.9, 1, 0.92),
			12, 1.9, Vector3(0.15, 0.55, 0), Vector3.ZERO, 0.05)
		Prim.soft_disc(tablet, 0.95, Vector3(0, 0.04, 0), 0.2)
		Prim.label3d(tablet, "📜 " + str(spec[2]).split(" — ")[0],
			Vector3(0, 3.0, 0), Color(0.85, 0.92, 1), 40)
		Prim.static_box(tablet, Vector3(1.4, 2.0, 0.9), Vector3(0, 1.0, 0),
			Color(0, 0, 0, 0))

static func _chibi(world: Node3D, pos: Vector3, npc_name: String,
		cloth: Color, hair_color: Color, icon: String,
		style: String) -> void:
	# Fantasma gentil chibi: corpo translucido, cauda de nevoa e
	# acessorio do oficio. Arte original, leitura clara no celular.
	var npc := Node3D.new()
	npc.position = pos
	npc.rotation.y = deg_to_rad(165)
	npc.name = "NPC" + npc_name.split(",")[0]
	world.add_child(npc)
	var body := Prim.capsule_m(npc, 0.4, 1.3, Vector3(0, 1.02, 0),
		Prim.gloss_mat(cloth, 0.35, 0.0, 0.55, 0.82))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tail := Prim.cone_m(npc, 0.34, 0.8, Vector3(0, 0.38, -0.04),
		_ghost_mat(cloth.lightened(0.25)))
	tail.rotation.x = deg_to_rad(180)
	Prim.torus_m(npc, 0.26, 0.38, Vector3(0, 1.1, 0), _gold_mat()) \
		.rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.2)
	Prim.sphere(npc, 0.34, Vector3(0, 1.96, 0), Color(0.9, 0.94, 1), 0.35, 0.92)
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.1, -0.05),
		hair_color, 0.25, 0.95)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.96, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.95, 0.345),
			Color(0.3, 0.5, 0.95), 0.7)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 2.0, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.84, 0.27),
			Color(0.72, 0.82, 1), 0.3, 0.65)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		var arm := Prim.capsule_m(npc, 0.13, 0.8,
			Vector3(sx * 0.5, 1.25, 0.12),
			Prim.gloss_mat(cloth, 0.35, 0.0, 0.5, 0.82))
		arm.rotation.z = deg_to_rad(sx * 26)
	match style:
		"historiadora":
			var hood := Prim.cone_m(npc, 0.48, 0.9, Vector3(0, 2.38, -0.06),
				Prim.tex_mat("cloth", Color(0.36, 0.5, 0.86), Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-7)
			Prim.sphere(npc, 0.1, Vector3(0, 2.32, 0.38),
				Color(0.82, 0.72, 1), 1.3)
			# Livro da memoria aberto nas maos.
			Prim.box(npc, Vector3(0.42, 0.07, 0.55), Vector3(-0.24, 1.12, 0.42),
				Color(0.94, 0.92, 0.84)).rotation.z = deg_to_rad(10)
			Prim.box(npc, Vector3(0.42, 0.07, 0.55), Vector3(0.24, 1.12, 0.42),
				Color(0.9, 0.9, 0.96)).rotation.z = deg_to_rad(-10)
			Prim.box(npc, Vector3(0.9, 0.05, 0.6), Vector3(0, 1.05, 0.4),
				Color(0.42, 0.36, 0.72))
		"ferreiro":
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.7, 0.16),
				hair_color, 0.2, 0.95)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.12, 0.34),
				Prim.tex_mat("leather", Color(0.44, 0.46, 0.6),
					Vector2(1.4, 1.6)))
			var band := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.24, 0),
				Prim.tex_mat("cloth", Color(0.36, 0.5, 0.86),
					Vector2(3, 0.8)))
			band.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.52, 1.05, 0.2),
				Color(0.5, 0.44, 0.42)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.64, 1.5, 0.2),
				Color(0.72, 0.78, 0.92))
		"mercadora":
			var veil := Prim.cone_m(npc, 0.47, 0.88, Vector3(0, 2.36, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.32, 0.36),
				Color(0.95, 0.82, 0.45), 1.3)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.52, 1.0, 0.14),
				Prim.tex_mat("leather", Color(0.5, 0.44, 0.58),
					Vector2(1.4, 1.4)))
			_crystal(npc, Vector3(-0.52, 1.32, 0.14), 0.42,
				Color(0.72, 0.58, 1))
		"bibliotecario":
			var hat := Prim.cone_m(npc, 0.5, 1.05, Vector3(0, 2.58, -0.04),
				Prim.tex_mat("cloth", Color(0.32, 0.4, 0.78),
					Vector2(2, 1.6)))
			hat.rotation.z = deg_to_rad(-9)
			Prim.torus_m(npc, 0.4, 0.55, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.4, 0.5, 0.9),
					Vector2(3, 0.7))).rotation.x = deg_to_rad(90)
			for sx in [-0.22, 0.05, 0.28]:
				Prim.sphere(npc, 0.055, Vector3(sx, 2.5 + sx * 0.4, 0.34),
					Color(0.9, 0.92, 1), 1.2)
			# Pergaminho enrolado com selo dourado.
			var scroll := Prim.cylinder_m(npc, 0.11, 0.11, 0.78,
				Vector3(0.54, 1.12, 0.22),
				Prim.tex_mat("cloth", Color(0.92, 0.88, 0.76), Vector2(1.4, 1)))
			scroll.rotation.z = deg_to_rad(72)
			Prim.sphere(npc, 0.09, Vector3(0.54, 1.12, 0.34),
				Color(0.95, 0.8, 0.4), 0.9)
	Prim.ambient_particles(npc, "AlmasNPC", Vector3(0, 1.4, 0),
		Vector3(0.55, 0.8, 0.55), Color(0.78, 0.92, 1, 0.9),
		12, 1.9, Vector3(0.2, 0.55, 0), Vector3.ZERO, 0.05)
	Prim.label3d(npc, npc_name, Vector3(0, 3.15, 0), Color(0.94, 0.96, 1), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.68, 0), Color(0.78, 0.92, 1), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["lysandra"], "Lysandra, Historiadora Fantasma",
		Color(0.42, 0.62, 0.95), Color(0.88, 0.9, 0.98), "📜", "historiadora")
	_chibi(world, NPCS["aldric"], "Aldric, Ferreiro da Corte",
		Color(0.5, 0.56, 0.74), Color(0.78, 0.8, 0.9), "🔨", "ferreiro")
	_chibi(world, NPCS["morgana"], "Morgana, Mercadora das Relíquias",
		Color(0.62, 0.5, 0.9), Color(0.4, 0.34, 0.62), "🪙", "mercadora")
	_chibi(world, NPCS["elias"], "Elias, o Bibliotecário",
		Color(0.38, 0.52, 0.88), Color(0.84, 0.86, 0.96), "📚", "bibliotecario")

static func _ambience(world: Node3D) -> void:
	# Almas errantes e cinzas por zona (modesto) + cristais nas ruas.
	for center in [Vector3(0, 2.2, 56), Vector3(0, 2.2, 16),
			Vector3(-50, 2.2, 18), Vector3(50, 2.2, 18),
			Vector3(-50, 2.4, -30), Vector3(50, 2.4, -30),
			Vector3(0, 2.6, -58)]:
		Prim.ambient_particles(world, "AlmasReino", center,
			Vector3(11, 2.2, 11), Color(0.78, 0.9, 1, 0.9),
			26, 3.4, Vector3(0.5, 0.4, 0.12), Vector3.ZERO, 0.055,
			true, 32.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1508
	for i in range(16):
		var pos := Vector3(rng.randf_range(-72, 72), 0,
			rng.randf_range(-82, 74))
		if absf(pos.x) < 6.0 or absf(pos.z - 16.0) < 6.0:
			continue
		if i % 3 == 0:
			_crystal(world, pos, rng.randf_range(0.6, 1.05),
				Color(0.72, 0.58, 1) if i % 2 == 0 else Color(0.62, 0.9, 1))
		elif i % 3 == 1:
			_dead_tree(world, pos, rng.randf_range(0.9, 1.25))
		else:
			var rubble := Prim.sphere_m(world, rng.randf_range(0.5, 0.95),
				pos + Vector3(0, 0.28, 0), _stone_mat(Color(0.6, 0.64, 0.78)))
			rubble.scale = Vector3(1.25, 0.55, 1.0)
