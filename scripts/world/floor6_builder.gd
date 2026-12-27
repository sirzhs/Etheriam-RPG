class_name Floor6Builder
extends RefCounted
## Andar 6 — Terras de Ignis (v0.13.0): cidade de obsidiana, rio de
## lava com pontes de basalto (zonas de dano leve marcadas, nunca
## morte instantanea), campos de cinzas, grande forja, ninho do
## dragao, agulhas de obsidiana e arena do Guardiao de Ignis.
## Zonas organizadas, caminhos/placas/lampioes, brasas no ar, arte
## original, Compatibility/OpenGL. Deslocado em +2500 no X; andar
## inativo fica invisivel e sem processo (so o atual simula).

const OFFSET := Vector3(2500, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const PORTAL7_POS := Vector3(8, 0, -80)
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 92.0
const ZONES := {
	"cidade_obsidiana": Vector3(0, 0, 56), "campos_cinzas": Vector3(-42, 0, 16),
	"grande_forja": Vector3(44, 0, 24), "ninho_dragao": Vector3(-48, 0, -30),
	"agulhas": Vector3(46, 0, -32), "rio_lava": Vector3(0, 0, 2),
	"arena_guardiao": Vector3(8, 0, -62), "portal6": PORTAL_POS,
	"portal7": PORTAL7_POS,
}
const NPCS := {
	"vera": NPC_POS, "torin": Vector3(-7.5, 0, 52),
	"mila": Vector3(8.5, 0, 62), "orun": Vector3(-11.5, 0, 63),
}
## Pocas de lava fixas (posicao local, raio): dano leve no main.
const LAVA_POOLS := [
	[Vector3(-12, 0, -48), 6.0], [Vector3(20, 0, -40), 5.0],
	[Vector3(-58, 0, -52), 5.0], [Vector3(58, 0, -14), 4.5],
	[Vector3(-64, 0, 40), 4.5], [Vector3(30, 0, 44), 4.0],
]
## Pontes sobre o rio de lava (x local): faixa segura do dano.
const BRIDGE_X := [0.0, -42.0, 44.0]

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "TerrasDeIgnis"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_boundary(world)
	_lava_river(world)
	_paths(world)
	_town(world)
	_ash_fields(world)
	_great_forge(world)
	_dragon_nest(world)
	_spires(world)
	_lava_pools(world)
	_guardian_arena(world)
	_portal(world, PORTAL_POS, "Portal — Pântano das Sombras\n(Andar 5)",
		Color(0.55, 0.95, 0.8), "PortalRing6Retorno")
	_portal(world, PORTAL7_POS, "Portal — Andar 7",
		Color(1, 0.55, 0.3), "PortalRing7")
	_sign(world, PORTAL7_POS + Vector3(5.2, 0, 5.5),
		"Selado: o Guardião guarda a passagem")
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	var lava: Array = []
	for spec in LAVA_POOLS:
		lava.append({"pos": (spec[0] as Vector3) + OFFSET,
			"raio": float(spec[1])})
	# Rio de lava: circulos ao longo do canal (pontes isentas no main).
	var river_x := -84.0
	while river_x <= 84.0:
		lava.append({"pos": Vector3(river_x, 0, 2) + OFFSET, "raio": 5.4})
		river_x += 8.0
	var bridges: Array = []
	for bx in BRIDGE_X:
		bridges.append(float(bx) + OFFSET.x)
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"portal7_pos": PORTAL7_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"lava_z": 2.0, "lava_zones": lava, "lava_bridges": bridges,
		"portals": [
			{"id": "portal_f6_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Pântano"},
			{"id": "portal_f6_f7", "pos": PORTAL7_POS + OFFSET,
				"rotulo": "Portal — Andar 7"}],
		"root": world}

static func _ash_mat() -> Material:
	return Prim.tex_mat("rock", Color(0.66, 0.63, 0.66), Vector2(40, 40))

static func _basalt_mat(tint := Color(0.34, 0.32, 0.38)) -> Material:
	return Prim.tex_mat("cobble", tint, Vector2(3, 3))

static func _obsidian_mat(tint := Color(0.3, 0.28, 0.36)) -> Material:
	return Prim.tex_mat("rock", tint, Vector2(2.2, 1.8), 0.0, 1.0, 0.4)

static func _wood_mat(tint := Color(0.72, 0.52, 0.36)) -> Material:
	return Prim.tex_mat("wood_planks", tint, Vector2(2.4, 1.2))

static func _lava_mat() -> Material:
	# Laranja profundo com brilho controlado (sem estourar no branco).
	return Prim.gloss_mat(Color(0.88, 0.3, 0.07), 0.32, 0.0, 0.55, 0.98)

static func _ground(world: Node3D) -> void:
	var ground := Prim.quad_m(world, Vector2(MAP_HALF * 2, MAP_HALF * 2),
		Vector3(0, 0, 0), _ash_mat())
	ground.rotation.x = deg_to_rad(-90)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6613
	# Manchas de cinza clara/escura e basalto (variacao legivel).
	for i in range(36):
		var patch := Prim.cylinder_m(world, rng.randf_range(2.8, 6.4),
			rng.randf_range(3.2, 7.0), 0.05,
			Vector3(rng.randf_range(-84, 84), 0.025, rng.randf_range(-84, 84)),
			Prim.tex_mat("rock",
				Color(0.78, 0.75, 0.76) if i % 2 == 0 else Color(0.5, 0.47, 0.52),
				Vector2(2.5, 2.5)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Rachaduras brilhantes de brasa longe dos caminhos.
	for i in range(22):
		var pos := Vector3(rng.randf_range(-84, 84), 0.06,
			rng.randf_range(-84, 84))
		if absf(pos.x) < 6.0 or pos.distance_to(Vector3(0, 0, 56)) < 17.0 \
				or pos.distance_to(Vector3(8, 0, -62)) < 15.0 \
				or absf(pos.z - 2.0) < 8.0:
			continue
		var crack := Prim.box(world, Vector3(rng.randf_range(1.6, 3.4), 0.05, 0.22),
			pos, Color(1, 0.5, 0.16), 1.1)
		crack.rotation.y = rng.randf_range(0, TAU)
		crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.static_box(world, Vector3(MAP_HALF * 2, 0.4, MAP_HALF * 2),
		Vector3(0, -0.21, 0), Color(0, 0, 0, 0))
	# Pedrinhas de obsidiana e tufos de erva de cinza espalhados.
	for i in range(44):
		var pos := Vector3(rng.randf_range(-86, 86), 0, rng.randf_range(-86, 86))
		if absf(pos.x) < 5.0 or pos.distance_to(Vector3(0, 0, 56)) < 17.0 \
				or pos.distance_to(Vector3(8, 0, -62)) < 15.0 \
				or absf(pos.z - 2.0) < 7.0:
			continue
		if i % 3 == 0:
			_ember_crystal(world, pos, rng.randf_range(0.45, 0.85))
		elif i % 3 == 1:
			var rock := Prim.sphere_m(world, rng.randf_range(0.35, 0.7),
				pos + Vector3(0, 0.25, 0), _obsidian_mat())
			rock.scale.y = 0.75
		else:
			_ash_herb(world, pos, rng.randf_range(0.8, 1.2))

static func _ember_crystal(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var crystal := Node3D.new()
	crystal.position = pos
	crystal.scale = Vector3.ONE * scale_f
	world.add_child(crystal)
	var mat := Prim.gloss_mat(Color(1, 0.55, 0.18), 0.16, 0.0, 1.05, 0.95)
	var mat2 := Prim.gloss_mat(Color(1, 0.78, 0.32), 0.16, 0.0, 1.15, 0.95)
	for spec in [[Vector3(0, 0.85, 0), 0.34, 1.7, 0.0, mat],
			[Vector3(0.45, 0.6, 0.22), 0.24, 1.15, -17.0, mat2],
			[Vector3(-0.42, 0.52, -0.18), 0.2, 0.95, 15.0, mat]]:
		var shard := Prim.cone_m(crystal, spec[1], spec[2], spec[0], spec[4])
		shard.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(crystal, 0.11, Vector3(0, 1.78, 0), Color(1, 0.85, 0.45), 1.5)
	Prim.soft_disc(crystal, 0.75, Vector3(0, 0.04, 0), 0.2)

static func _ash_herb(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var herb := Node3D.new()
	herb.position = pos
	herb.scale = Vector3.ONE * scale_f
	world.add_child(herb)
	var leaf := Prim.tex_mat("foliage", Color(0.62, 0.72, 0.52), Vector2(1.5, 1.5))
	var main := Prim.sphere_m(herb, 0.5, Vector3(0, 0.38, 0), leaf)
	main.scale = Vector3(1.25, 0.75, 1.1)
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		Prim.sphere(herb, 0.08,
			Vector3(sin(angle) * 0.55, 0.62, cos(angle) * 0.5),
			Color(1, 0.66, 0.3), 0.9)
		var sprout := Prim.cone(herb, 0.07, 0.4,
			Vector3(sin(angle) * 0.3, 0.78, cos(angle) * 0.28),
			Color(0.72, 0.82, 0.58))
		sprout.rotation.z = deg_to_rad(sin(angle) * 16.0)

static func _charred_tree(world: Node3D, pos: Vector3, scale_f: float,
		lean := 0.0) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	tree.rotation.z = deg_to_rad(lean)
	world.add_child(tree)
	var bark := Prim.tex_mat("bark", Color(0.3, 0.26, 0.28), Vector2(1.2, 2.4))
	var trunk := Prim.cylinder_m(tree, 0.2, 0.46, 3.6, Vector3(0, 1.8, 0), bark)
	trunk.rotation.z = deg_to_rad(lean * 0.6)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + lean * 0.05
		var branch := Prim.cylinder_m(tree, 0.05, 0.13, 1.9,
			Vector3(sin(angle) * 0.75, 3.6 + (i % 2) * 0.5, cos(angle) * 0.75),
			bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 52.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 52.0)
		Prim.sphere(tree, 0.09,
			Vector3(sin(angle) * 1.35, 4.15 + (i % 2) * 0.5, cos(angle) * 1.35),
			Color(1, 0.6, 0.24), 1.2)
	# Brasas vivas nas rachaduras do tronco.
	for spec in [Vector3(0.3, 1.1, 0.3), Vector3(-0.28, 2.0, 0.26),
			Vector3(0.12, 2.8, 0.34)]:
		Prim.sphere(tree, 0.09, spec, Color(1, 0.55, 0.18), 1.4)
	Prim.soft_disc(tree, 1.15, Vector3(0, 0.04, 0), 0.22)
	Prim.static_box(tree, Vector3(0.9, 2.4, 0.9), Vector3(0, 1.2, 0),
		Color(0, 0, 0, 0))

static func _spire(world: Node3D, pos: Vector3, height: float,
		lean := 0.0) -> void:
	var spire := Node3D.new()
	spire.position = pos
	spire.rotation.z = deg_to_rad(lean)
	world.add_child(spire)
	var main := Prim.cone_m(spire, height * 0.24, height,
		Vector3(0, height / 2.0, 0), _obsidian_mat(Color(0.26, 0.24, 0.32)))
	main.scale.z = 0.78
	var side := Prim.cone_m(spire, height * 0.14, height * 0.62,
		Vector3(height * 0.16, height * 0.31, height * 0.08),
		_obsidian_mat(Color(0.34, 0.3, 0.4)))
	side.rotation.z = deg_to_rad(-9)
	# Veio de brasa subindo a agulha.
	for i in range(4):
		var t := 0.22 + i * 0.2
		Prim.sphere(spire, 0.13 - i * 0.02,
			Vector3(sin(i * 2.1) * height * 0.1, height * t, height * 0.13),
			Color(1, 0.58, 0.2), 1.3)
	Prim.soft_disc(spire, height * 0.3, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(spire, Vector3(height * 0.4, height * 0.8, height * 0.4),
		Vector3(0, height * 0.4, 0), Color(0, 0, 0, 0))

static func _boundary(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90266
	# Anel de agulhas de obsidiana, colinas de cinza e arvores
	# carbonizadas: limite natural, bonito sem esconder o caminho.
	for i in range(34):
		var angle := TAU * float(i) / 34.0
		var pos := Vector3(sin(angle) * 106.0, 0, cos(angle) * 106.0)
		if i % 3 == 0:
			var hill := Prim.sphere_m(world, rng.randf_range(13.0, 19.0),
				pos + Vector3(0, -8.0, 0),
				Prim.tex_mat("rock", Color(0.44, 0.4, 0.42), Vector2(4, 2)))
			hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif i % 3 == 1:
			_spire(world, pos, rng.randf_range(9.0, 15.0),
				rng.randf_range(-6, 6))
		else:
			_charred_tree(world, pos, rng.randf_range(1.8, 2.5),
				rng.randf_range(-7, 7))
	for spec in [[Vector3(-76, 0, 66), 1.5], [Vector3(78, 0, 64), 1.6],
			[Vector3(-78, 0, -70), 1.7], [Vector3(80, 0, -72), 1.6]]:
		_charred_tree(world, spec[0], spec[1], randf_range(-6, 6))
	var placed := 0
	var guard := 0
	while placed < 18 and guard < 300:
		guard += 1
		var pos := Vector3(rng.randf_range(-84, 84), 0, rng.randf_range(-84, 84))
		if absf(pos.x) < 7.0 or absf(pos.z - 18.0) < 6.0 \
				or absf(pos.z + 30.0) < 6.0 or absf(pos.z - 2.0) < 8.0 \
				or pos.distance_to(Vector3(0, 0, 56)) < 20.0 \
				or pos.distance_to(Vector3(8, 0, -62)) < 17.0 \
				or pos.distance_to(Vector3(46, 0, -32)) < 15.0:
			continue
		_charred_tree(world, pos, rng.randf_range(0.9, 1.45),
			rng.randf_range(-8, 8))
		placed += 1

static func _lava_river(world: Node3D) -> void:
	# Rio de lava cruzando o mapa de leste a oeste, com margens de
	# basalto e aviso luminoso: atravessar fora das pontes queima
	# (dano leve), as pontes sao o caminho seguro e organizado.
	var river := Prim.box_m(world, Vector3(184, 0.14, 9.0),
		Vector3(0, 0.07, 2), _lava_mat())
	river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inner := Prim.box_m(world, Vector3(184, 0.16, 5.6),
		Vector3(0, 0.09, 2),
		Prim.gloss_mat(Color(0.98, 0.5, 0.12), 0.28, 0.0, 0.7, 0.98))
	inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for sz in [-4.9, 8.9]:
		var bank := Prim.box_m(world, Vector3(184, 0.34, 1.1),
			Vector3(0, 0.17, sz), _basalt_mat())
		bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var warn := Prim.box(world, Vector3(184, 0.07, 0.3),
			Vector3(0, 0.36, sz - signf(sz - 2.0) * 0.62),
			Color(1, 0.72, 0.2), 1.1)
		warn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Bolhas e ilhotas de basalto boiando na lava.
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in range(26):
		var pos := Vector3(rng.randf_range(-88, 88), 0.2,
			2.0 + rng.randf_range(-3.4, 3.4))
		if i % 3 == 0:
			var islet := Prim.cylinder_m(world, rng.randf_range(0.7, 1.2),
				rng.randf_range(0.9, 1.4), 0.3, pos, _basalt_mat())
			islet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			Prim.sphere(world, rng.randf_range(0.16, 0.4), pos,
				Color(1, 0.78, 0.3), 1.4, 0.95)
	Prim.ambient_particles(world, "BrasasRio", Vector3(0, 1.0, 2),
		Vector3(46, 1.2, 3.6), Color(1, 0.66, 0.3, 0.95),
		42, 2.6, Vector3(0.4, 0.9, 0), Vector3.ZERO, 0.06, true, 40.0)
	for bx in BRIDGE_X:
		_bridge(world, Vector3(float(bx), 0, 2))
		_sign(world, Vector3(float(bx) + 3.6, 0, 10.5), "🔥 Ponte segura")
	_sign(world, Vector3(-20, 0, 11.5), "🔥 Rio de Lava: use as pontes!")
	_sign(world, Vector3(24, 0, -7.5), "🔥 Lava queima: dano leve")

static func _bridge(world: Node3D, center: Vector3) -> void:
	# Ponte arqueada de basalto e madeira sobre o rio de lava.
	for i in range(9):
		var t := float(i) / 8.0
		var z := center.z - 6.4 + t * 12.8
		var y := 0.3 + sin(t * PI) * 0.85
		var plank := Prim.box_m(world, Vector3(5.0, 0.2, 1.55),
			Vector3(center.x, y, z), _basalt_mat(Color(0.42, 0.4, 0.46)))
		plank.rotation.x = deg_to_rad(cos(t * PI) * -16.0)
		var trim := Prim.box(world, Vector3(5.06, 0.07, 0.3),
			Vector3(center.x, y + 0.12, z), Color(1, 0.66, 0.24), 0.9)
		trim.rotation.x = plank.rotation.x
	for sx in [-2.35, 2.35]:
		for i in range(5):
			var t := float(i) / 4.0
			Prim.cylinder_m(world, 0.09, 0.11, 1.6,
				Vector3(center.x + sx, 0.85 + sin(t * PI) * 0.85,
					center.z - 6.0 + t * 12.0), _obsidian_mat())
			Prim.sphere(world, 0.13,
				Vector3(center.x + sx, 1.72 + sin(t * PI) * 0.85,
					center.z - 6.0 + t * 12.0), Color(1, 0.72, 0.32), 1.4)
		var rail := Prim.box_m(world, Vector3(0.13, 0.13, 12.6),
			Vector3(center.x + sx, 1.86, center.z), _wood_mat())
		rail.rotation.x = deg_to_rad(0)

static func _path(world: Node3D, from: Vector3, to: Vector3,
		width := 4.6) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.14, width),
		mid + Vector3(0, 0.07, 0), _basalt_mat(Color(0.46, 0.43, 0.48)))
	deck.rotation.y = yaw
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var steps := int(length / 3.4)
	for i in range(steps + 1):
		var t := float(i) / maxf(float(steps), 1.0)
		var pos := from + dir * t
		for side in [-1.0, 1.0]:
			var perp: Vector3 = Vector3(-dir.normalized().z, 0,
				dir.normalized().x) * float(side) * (width / 2.0 - 0.22)
			var dot := Prim.sphere(world, 0.11, pos + perp + Vector3(0, 0.18, 0),
				Color(1, 0.7, 0.3), 1.2)
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _paths(world: Node3D) -> void:
	_path(world, Vector3(0, 0, 76), Vector3(0, 0, 10))
	_path(world, Vector3(0, 0, -6), Vector3(0, 0, -52))
	_path(world, Vector3(2, 0, -52), Vector3(8, 0, -56), 4.2)
	_path(world, Vector3(-56, 0, 18), Vector3(56, 0, 18))
	_path(world, Vector3(-56, 0, -30), Vector3(56, 0, -30))
	_path(world, Vector3(-42, 0, 18), Vector3(-42, 0, 10), 3.8)
	_path(world, Vector3(44, 0, 18), Vector3(44, 0, 10), 3.8)
	_path(world, Vector3(-48, 0, -30), Vector3(-48, 0, -22), 3.8)
	_path(world, Vector3(46, 0, -30), Vector3(46, 0, -22), 3.8)

static func _lantern(parent: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder_m(parent, 0.06, 0.08, 2.6, pos + Vector3(0, 1.3, 0),
		_obsidian_mat())
	Prim.sphere(parent, 0.24, pos + Vector3(0, 2.72, 0), color, 1.6)
	Prim.cone_m(parent, 0.42, 0.36, pos + Vector3(0, 3.06, 0),
		Prim.tex_mat("roof_tiles", Color(0.62, 0.3, 0.24), Vector2(2, 1)))
	Prim.sphere(parent, 0.1, pos + Vector3(0, 3.3, 0),
		Color(1, 0.82, 0.45), 1.0)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.36, 0.3, 0.3))
	Prim.box_m(world, Vector3(3.3, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		_wood_mat(Color(0.92, 0.76, 0.54)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.26, 0.16, 0.1), 34)

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.6)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.13, 0.95, 0.13), pos + Vector3(0, 0.47, 0),
			_wood_mat())
	for hy in [0.7, 0.36]:
		var rail := Prim.box_m(world, Vector3(length, 0.11, 0.08),
			(from + to) / 2.0 + Vector3(0, hy, 0), _wood_mat())
		rail.rotation.y = -atan2(dir.z, dir.x)

static func _obsidian_house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color, roof: Color) -> void:
	# Casa da cidade de obsidiana: pedra negra, telhado vermelho,
	# janelas quentes e cristal de brasa no beiral.
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	Prim.box_m(house, Vector3(5.4, 0.3, 4.7), Vector3(0, 0.15, 0),
		_basalt_mat())
	Prim.box_m(house, Vector3(4.6, 2.7, 3.9), Vector3(0, 1.65, 0),
		_obsidian_mat(Color(0.38, 0.35, 0.44)))
	Prim.box_m(house, Vector3(4.8, 0.32, 4.1), Vector3(0, 2.95, 0),
		Prim.tex_mat("cloth", accent, Vector2(3, 0.8)))
	var roof_mesh := Prim.prism_m(house, Vector3(5.3, 1.8, 4.6),
		Vector3(0, 4.0, 0),
		Prim.tex_mat("roof_tiles", roof, Vector2(3, 1.8)))
	roof_mesh.rotation.y = deg_to_rad(90)
	Prim.box_m(house, Vector3(0.16, 0.16, 4.7), Vector3(0, 4.92, 0),
		_wood_mat(Color(0.5, 0.36, 0.26)))
	Prim.box_m(house, Vector3(0.98, 1.95, 0.14), Vector3(-0.85, 1.28, 2.0),
		_wood_mat(Color(0.48, 0.34, 0.24)))
	Prim.sphere(house, 0.07, Vector3(-0.5, 1.28, 2.1),
		Color(0.95, 0.78, 0.3), 0.6)
	for wx in [0.95, -1.85]:
		Prim.box_m(house, Vector3(0.8, 0.88, 0.12), Vector3(wx, 1.95, 2.0),
			Prim.gloss_mat(Color(1, 0.76, 0.38), 0.25, 0.0, 1.25))
		Prim.box(house, Vector3(0.94, 0.12, 0.18), Vector3(wx, 2.46, 2.02),
			accent)
	Prim.cylinder_m(house, 0.26, 0.34, 1.5, Vector3(1.5, 4.6, -0.8),
		_obsidian_mat())
	Prim.ambient_particles(house, "FumacaCasaIgnis", Vector3(1.5, 5.6, -0.8),
		Vector3(0.3, 0.35, 0.3), Color(0.82, 0.78, 0.8, 0.65),
		12, 2.2, Vector3(0.4, 0.85, 0), Vector3.ZERO, 0.1, true, 22.0)
	Prim.sphere(house, 0.17, Vector3(1.95, 3.3, 2.05), Color(1, 0.7, 0.3), 1.7)
	for vx in [-2.2, 2.0]:
		Prim.cylinder_m(house, 0.28, 0.2, 0.5, Vector3(vx, 0.55, 2.15),
			Prim.tex_mat("plaster", Color(0.66, 0.42, 0.34), Vector2(1.4, 1)))
		Prim.sphere(house, 0.15, Vector3(vx, 0.92, 2.15),
			Color(1, 0.62, 0.26), 1.0)
	Prim.soft_disc(house, 3.3, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(house, Vector3(4.8, 3.4, 4.1), Vector3(0, 1.7, 0),
		Color(0, 0, 0, 0))

static func _town(world: Node3D) -> void:
	# Praca de basalto + casas de obsidiana + estabulo do Orun.
	var plaza := Prim.box_m(world, Vector3(18, 0.2, 16), Vector3(0, 0.1, 56),
		_basalt_mat(Color(0.5, 0.47, 0.52)))
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(7):
		Prim.box_m(world, Vector3(18.3, 0.05, 0.36),
			Vector3(0, 0.22, 49.5 + i * 2.2),
			_basalt_mat(Color(0.58, 0.54, 0.58) if i % 2 == 0
				else Color(0.44, 0.42, 0.48)))
	_obsidian_house(world, Vector3(13, 0, 46), deg_to_rad(-14),
		Color(1, 0.55, 0.24), Color(0.66, 0.3, 0.24))
	_obsidian_house(world, Vector3(14, 0, 65), deg_to_rad(166),
		Color(0.95, 0.72, 0.3), Color(0.58, 0.28, 0.3))
	_obsidian_house(world, Vector3(-13, 0, 46), deg_to_rad(12),
		Color(0.85, 0.42, 0.3), Color(0.62, 0.32, 0.22))
	# Forja do Torin: pedra negra, fogo vivo e bigorna.
	var forge := Node3D.new()
	forge.position = Vector3(-7.5, 0.2, 47.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.3, 1.8, 1.7), Vector3(0, 0.9, 0),
		_obsidian_mat())
	Prim.box(forge, Vector3(1.15, 0.9, 0.2), Vector3(0, 0.72, 0.87),
		Color(1, 0.48, 0.14), 1.7)
	Prim.cone_m(forge, 0.42, 0.95, Vector3(0, 0.78, 0.92),
		Prim.gloss_mat(Color(1, 0.8, 0.32), 0.3, 0.0, 1.9))
	Prim.cylinder_m(forge, 0.3, 0.38, 1.9, Vector3(0.7, 2.5, -0.3),
		_obsidian_mat())
	Prim.ambient_particles(forge, "FagulhasForjaIgnis", Vector3(0, 1.4, 0.85),
		Vector3(0.4, 0.4, 0.3), Color(1, 0.72, 0.35, 0.95),
		16, 1.1, Vector3(0, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.7, 1.7)
	forge_light.light_color = Color(1, 0.62, 0.32)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.15
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-5.6, 0.45, 50.6),
		Color(0.36, 0.38, 0.44))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-5.6, 0.82, 50.6),
		Color(0.66, 0.7, 0.78))
	# Banca da Mila: balcao, toldo vermelho e cristais de brasa.
	Prim.box_m(world, Vector3(2.6, 0.95, 0.95), Vector3(8.5, 0.68, 64.2),
		_wood_mat())
	for i in range(5):
		Prim.box(world, Vector3(0.58, 0.1, 1.7),
			Vector3(7.35 + i * 0.58, 2.62, 64.2),
			Color(0.78, 0.34, 0.26) if i % 2 == 0 else Color(0.96, 0.88, 0.72))
	for sx in [-1.2, 1.2]:
		Prim.cylinder(world, 0.05, 0.05, 2.4, Vector3(8.5 + sx, 1.4, 64.2),
			Color(0.42, 0.34, 0.28))
	for spec in [[Vector3(7.9, 1.32, 64.1), Color(1, 0.6, 0.22)],
			[Vector3(8.5, 1.32, 64.2), Color(1, 0.8, 0.36)],
			[Vector3(9.1, 1.32, 64.1), Color(0.9, 0.42, 0.3)]]:
		Prim.cone_m(world, 0.17, 0.44, spec[0],
			Prim.gloss_mat(spec[1], 0.18, 0.0, 1.15))
	# Estabulo do Orun: cercado com feno, selas e cocho (montarias!).
	var stable := Node3D.new()
	stable.position = Vector3(-14.5, 0, 62)
	world.add_child(stable)
	_fence(stable, Vector3(-3.4, 0, -2.6), Vector3(3.4, 0, -2.6))
	_fence(stable, Vector3(3.4, 0, -2.6), Vector3(3.4, 0, 2.6))
	_fence(stable, Vector3(-3.4, 0, 2.6), Vector3(0.6, 0, 2.6))
	_fence(stable, Vector3(-3.4, 0, -2.6), Vector3(-3.4, 0, 2.6))
	for sx in [-3.2, 3.2]:
		Prim.cylinder_m(stable, 0.11, 0.13, 3.1, Vector3(sx, 1.55, -2.4),
			_wood_mat(Color(0.58, 0.42, 0.3)))
	var stable_roof := Prim.box_m(stable, Vector3(7.4, 0.16, 3.4),
		Vector3(0, 3.25, -1.6),
		Prim.tex_mat("roof_tiles", Color(0.66, 0.34, 0.26), Vector2(4, 1.6)))
	stable_roof.rotation.x = deg_to_rad(10)
	for spec in [[Vector3(-2.2, 0.42, -1.2), 0.85], [Vector3(-0.9, 0.42, -1.5), 0.7],
			[Vector3(2.4, 0.42, 0.6), 0.8]]:
		var hay := Prim.cylinder_m(stable, spec[1] * 0.62, spec[1] * 0.62,
			spec[1], spec[0],
			Prim.tex_mat("cloth", Color(0.92, 0.78, 0.42), Vector2(2.4, 1.2)))
		hay.rotation.z = deg_to_rad(90)
	# Selas coloridas no cavalete + cocho de agua.
	for i in range(2):
		var saddle := Prim.box_m(stable, Vector3(0.85, 0.24, 0.62),
			Vector3(1.2 + i * 1.1, 1.02, -2.1),
			Prim.tex_mat("leather",
				Color(0.72, 0.36, 0.24) if i == 0 else Color(0.34, 0.5, 0.78),
				Vector2(1.6, 1.2)))
		saddle.rotation.x = deg_to_rad(-8)
		Prim.box(stable, Vector3(0.9, 0.1, 0.68),
			Vector3(1.2 + i * 1.1, 0.86, -2.1),
			Color(0.95, 0.72, 0.3) if i == 0 else Color(0.62, 0.85, 0.95))
	Prim.box_m(stable, Vector3(1.7, 0.42, 0.6), Vector3(-2.4, 0.28, 1.7),
		_wood_mat())
	Prim.box_m(stable, Vector3(1.55, 0.1, 0.46), Vector3(-2.4, 0.5, 1.7),
		Prim.tex_mat("water", Color(0.3, 0.62, 0.85), Vector2(2, 1),
			0.1, 0.92, 0.18))
	Prim.label3d(stable, "🐴 Estábulo do Orun", Vector3(0, 4.1, 0),
		Color(1, 0.88, 0.62), 46)
	# Fogueira central em caldeirao de basalto + tapetes.
	var fire := Node3D.new()
	fire.position = Vector3(0, 0.2, 53)
	world.add_child(fire)
	for i in range(7):
		var stone := Prim.sphere_m(fire, 0.27,
			Vector3(sin(i * TAU / 7.0) * 0.98, 0.16, cos(i * TAU / 7.0) * 0.98),
			_obsidian_mat())
		stone.scale.y = 0.7
	Prim.cone_m(fire, 0.44, 1.05, Vector3(0, 0.74, 0),
		Prim.gloss_mat(Color(1, 0.5, 0.16), 0.3, 0.0, 1.8))
	Prim.cone_m(fire, 0.27, 0.76, Vector3(0, 0.7, 0),
		Prim.gloss_mat(Color(1, 0.86, 0.42), 0.3, 0.0, 2.0))
	Prim.ambient_particles(fire, "FagulhasCidadeIgnis", Vector3(0, 1.05, 0),
		Vector3(0.35, 0.4, 0.35), Color(1, 0.75, 0.4, 0.95),
		18, 1.1, Vector3(0.25, 0.95, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.9, 0)
	light.light_color = Color(1, 0.68, 0.38)
	light.omni_range = 14.0
	light.light_energy = 1.15
	fire.add_child(light)
	for spec in [[Vector3(-3.4, 0.24, 58), Color(0.72, 0.36, 0.28)],
			[Vector3(3.6, 0.24, 50), Color(0.85, 0.58, 0.28)],
			[Vector3(-3.2, 0.24, 50.5), Color(0.5, 0.42, 0.62)]]:
		var rug := Prim.quad_m(world, Vector2(3.2, 2.2), spec[0],
			Prim.tex_mat("cloth", spec[1], Vector2(2.4, 1.6)))
		rug.rotation.x = deg_to_rad(-90)
	for spec in [[Vector3(6.4, 0.62, 57.5), 0.85], [Vector3(6.4, 1.4, 57.5), 0.7],
			[Vector3(-6.2, 0.62, 60), 0.85], [Vector3(12.5, 0.62, 58), 0.85]]:
		Prim.box_m(world, Vector3.ONE * spec[1], spec[0], _wood_mat())
	for pos in [Vector3(-4.6, 0.75, 63.5), Vector3(13.4, 0.75, 59.5)]:
		Prim.cylinder_m(world, 0.42, 0.48, 1.1, pos,
			_wood_mat(Color(0.62, 0.46, 0.32)))
		Prim.torus_m(world, 0.4, 0.47, pos + Vector3(0, 0.3, 0),
			Prim.tex_mat("cloth", Color(0.85, 0.5, 0.28), Vector2(2, 0.6))) \
			.rotation.x = deg_to_rad(90)
	_fence(world, Vector3(-16, 0, 45), Vector3(-4, 0, 45))
	_fence(world, Vector3(4, 0, 45), Vector3(16, 0, 45))
	for pos in [Vector3(-4, 0.2, 48), Vector3(4, 0.2, 48),
			Vector3(-4, 0.2, 66), Vector3(4, 0.2, 66),
			Vector3(13, 0.2, 56), Vector3(-8, 0.2, 56)]:
		_lantern(world, pos, Color(1, 0.72, 0.36))
	_sign(world, Vector3(3.2, 0.2, 63), "Cidade de Obsidiana")
	_sign(world, Vector3(-3.4, 0, 42), "← Campos de Cinzas")
	_sign(world, Vector3(3.4, 0, 32), "Grande Forja →")
	_sign(world, Vector3(-3.4, 0, -14), "← Ninho do Dragão")
	_sign(world, Vector3(3.4, 0, -22), "Agulhas de Obsidiana →")
	_sign(world, Vector3(3.4, 0, -46), "Arena do Guardião ↑")

static func _ash_fields(world: Node3D) -> void:
	var center := Vector3(-42, 0, 16)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31466
	# Dunas de cinza clara com ervas e arvores carbonizadas.
	for i in range(7):
		var dune := Prim.sphere_m(world, rng.randf_range(4.5, 7.5),
			center + Vector3(rng.randf_range(-22, 22), -3.4,
				rng.randf_range(-16, 18)),
			Prim.tex_mat("rock", Color(0.8, 0.77, 0.78), Vector2(4, 3)))
		dune.scale.y = 0.55
		dune.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var placed := 0
	var guard := 0
	while placed < 24 and guard < 300:
		guard += 1
		var pos := Vector3(rng.randf_range(-72, -14), 0,
			rng.randf_range(-6, 42))
		if absf(pos.z - 18.0) < 5.0 or absf(pos.x + 42.0) < 4.0 \
				or absf(pos.z - 2.0) < 8.0:
			continue
		if placed % 3 == 0:
			_charred_tree(world, pos, rng.randf_range(0.85, 1.3),
				rng.randf_range(-7, 7))
		elif placed % 3 == 1:
			_ash_herb(world, pos, rng.randf_range(1.0, 1.5))
		else:
			_ember_crystal(world, pos, rng.randf_range(0.6, 1.0))
		placed += 1
	_charred_tree(world, center, 2.2, -5)
	var light := OmniLight3D.new()
	light.position = center + Vector3(0, 3.4, 0)
	light.light_color = Color(1, 0.66, 0.36)
	light.omni_range = 14.0
	light.light_energy = 0.9
	world.add_child(light)
	Prim.ambient_particles(world, "CinzasCampos", center + Vector3(0, 2.0, 0),
		Vector3(12, 2.0, 12), Color(0.9, 0.86, 0.84, 0.8),
		36, 3.4, Vector3(0.5, -0.3, 0.12), Vector3.ZERO, 0.07, true, 30.0)
	_sign(world, Vector3(-38.5, 0, 21.5), "Campos de Cinzas")
	_lantern(world, Vector3(-45.5, 0, 21.5), Color(1, 0.72, 0.36))

static func _great_forge(world: Node3D) -> void:
	var center := Vector3(44, 0, 24)
	# Grande Forja: fornalha monumental, chamine, canal de lava
	# controlado, pilhas de obsidiana e bigornas.
	var platform := Prim.cylinder_m(world, 12.5, 13.5, 0.4,
		center + Vector3(0, 0.2, 0), _basalt_mat(Color(0.48, 0.45, 0.5)))
	platform.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.torus_m(world, 8.6, 9.0, center + Vector3(0, 0.46, 0),
		Prim.gloss_mat(Color(1, 0.62, 0.24), 0.3, 0.3, 0.95))
	var furnace := Node3D.new()
	furnace.position = center + Vector3(2, 0.4, -3)
	world.add_child(furnace)
	Prim.box_m(furnace, Vector3(6.4, 5.2, 5.4), Vector3(0, 2.6, 0),
		_obsidian_mat(Color(0.36, 0.33, 0.42)))
	Prim.box_m(furnace, Vector3(6.8, 0.5, 5.8), Vector3(0, 5.35, 0),
		_basalt_mat())
	Prim.box(furnace, Vector3(2.6, 2.2, 0.3), Vector3(0, 1.6, 2.78),
		Color(1, 0.46, 0.12), 1.8)
	Prim.cone_m(furnace, 0.85, 1.9, Vector3(0, 1.55, 2.9),
		Prim.gloss_mat(Color(1, 0.8, 0.34), 0.3, 0.0, 2.0))
	for sx in [-2.4, 2.4]:
		Prim.box(furnace, Vector3(0.5, 3.4, 0.16), Vector3(sx, 2.6, 2.78),
			Color(1, 0.58, 0.2), 1.2)
	Prim.cylinder_m(furnace, 0.85, 1.1, 5.6, Vector3(1.8, 8.2, -1.2),
		_obsidian_mat())
	Prim.torus_m(furnace, 0.82, 1.02, Vector3(1.8, 10.9, -1.2),
		Prim.gloss_mat(Color(1, 0.62, 0.26), 0.3, 0.4, 0.9)) \
		.rotation.x = deg_to_rad(90)
	Prim.ambient_particles(furnace, "FumacaGrandeForja",
		Vector3(1.8, 11.4, -1.2), Vector3(0.8, 0.7, 0.8),
		Color(0.8, 0.76, 0.78, 0.7), 22, 3.0,
		Vector3(0.55, 1.1, 0), Vector3.ZERO, 0.16, true, 20.0)
	Prim.ambient_particles(furnace, "FagulhasGrandeForja",
		Vector3(0, 2.2, 3.1), Vector3(1.2, 0.8, 0.4),
		Color(1, 0.72, 0.35, 0.95), 26, 1.4,
		Vector3(0.3, 1.1, 0.4), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.6, 4.6)
	light.light_color = Color(1, 0.6, 0.3)
	light.omni_range = 17.0
	light.light_energy = 1.3
	furnace.add_child(light)
	Prim.static_box(furnace, Vector3(6.6, 5.4, 5.6), Vector3(0, 2.7, 0),
		Color(0, 0, 0, 0))
	# Canal de lava controlado saindo da fornalha (decorativo, cercado).
	var channel := Prim.box_m(world, Vector3(1.5, 0.18, 9.5),
		center + Vector3(2, 0.5, 4.6), _lava_mat())
	channel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for sx in [0.95, 3.05]:
		Prim.box_m(world, Vector3(0.34, 0.55, 9.5),
			center + Vector3(sx, 0.66, 4.6), _basalt_mat())
	# Pilhas de obsidiana, barris e bigornas.
	for spec in [[Vector3(-6.5, 0.4, 3.5), 1.1], [Vector3(-5.4, 0.4, 4.6), 0.85],
			[Vector3(7.5, 0.4, 4.0), 1.0], [Vector3(-7.0, 0.4, -3.0), 0.9]]:
		var pile := Prim.sphere_m(world, spec[1],
			center + spec[0] + Vector3(0, spec[1] * 0.55, 0),
			_obsidian_mat(Color(0.3, 0.28, 0.38)))
		pile.scale.y = 0.72
		_ember_crystal(world, center + spec[0] + Vector3(0.9, 0.4, 0.6), 0.7)
	for pos in [center + Vector3(-4.5, 0.4, 6.5), center + Vector3(6.0, 0.4, 7.0)]:
		Prim.box(world, Vector3(0.95, 0.5, 0.55), pos + Vector3(0, 0.25, 0),
			Color(0.36, 0.38, 0.44))
		Prim.box(world, Vector3(1.2, 0.22, 0.42), pos + Vector3(0, 0.62, 0),
			Color(0.68, 0.72, 0.8))
	_sign(world, center + Vector3(-8.5, 0, 9.5), "Grande Forja")
	_lantern(world, center + Vector3(-6.5, 0.4, 8), Color(1, 0.72, 0.36))
	_lantern(world, center + Vector3(8, 0.4, 8), Color(1, 0.72, 0.36))

static func _dragon_nest(world: Node3D) -> void:
	var center := Vector3(-48, 0, -30)
	# Ninho do dragao: anel de pedras, ovos quentes, costelas
	# gigantes e penas de harpia fincadas na cinza.
	var floor_disc := Prim.cylinder_m(world, 11.5, 12.5, 0.3,
		center + Vector3(0, 0.15, 0),
		Prim.tex_mat("rock", Color(0.68, 0.63, 0.64), Vector2(6, 6)))
	floor_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(14):
		var angle := TAU * float(i) / 14.0
		var pos := center + Vector3(sin(angle) * 10.6, 0, cos(angle) * 10.6)
		var rock := Prim.sphere_m(world, 1.0 + (i % 3) * 0.35,
			pos + Vector3(0, 0.55, 0), _obsidian_mat())
		rock.scale.y = 0.8
		if i % 4 == 0:
			_ember_crystal(world, pos + Vector3(0, 0.7, 0), 0.8)
	# Ovos de dragao quentes no centro.
	for spec in [[Vector3(0, 0, 0), 1.25, Color(0.85, 0.42, 0.3)],
			[Vector3(2.6, 0, 1.4), 1.0, Color(0.92, 0.6, 0.32)],
			[Vector3(-2.5, 0, 1.2), 0.95, Color(0.72, 0.38, 0.42)],
			[Vector3(1.2, 0, -2.6), 0.9, Color(0.88, 0.5, 0.28)],
			[Vector3(-1.6, 0, -2.4), 0.8, Color(0.8, 0.44, 0.36)]]:
		var egg := Prim.sphere_m(world, spec[1],
			center + spec[0] + Vector3(0, spec[1] * 1.05, 0),
			Prim.tex_mat("scales", spec[2], Vector2(2.4, 2.4), 0.25))
		egg.scale.y = 1.3
		Prim.sphere(world, 0.16,
			center + spec[0] + Vector3(0.3, spec[1] * 1.9, 0.3),
			Color(1, 0.78, 0.4), 1.2)
	Prim.ambient_particles(world, "CalorNinho", center + Vector3(0, 1.6, 0),
		Vector3(4.5, 1.2, 4.5), Color(1, 0.7, 0.38, 0.9),
		24, 2.2, Vector3(0.3, 0.7, 0), Vector3.ZERO, 0.06, true, 28.0)
	# Costelas gigantes de um dragao antigo.
	for i in range(5):
		var rib := Prim.torus_m(world, 3.6 - i * 0.35, 3.95 - i * 0.35,
			center + Vector3(-7.5 + i * 1.7, 0.2, -6.5),
			Prim.tex_mat("plaster", Color(0.92, 0.88, 0.78), Vector2(2, 1)))
		rib.scale = Vector3(0.55, 1.0, 1.0)
		rib.rotation.y = deg_to_rad(90)
	# Penas de harpia fincadas + arvores carbonizadas ao redor.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(10):
		var angle := rng.randf_range(0, TAU)
		var pos := center + Vector3(sin(angle) * rng.randf_range(6, 9.5), 0,
			cos(angle) * rng.randf_range(6, 9.5))
		var feather := Prim.sphere_m(world, 0.42, pos + Vector3(0, 0.55, 0),
			Prim.tex_mat("feather", Color(0.62, 0.58, 0.6), Vector2(1.4, 2)))
		feather.scale = Vector3(0.32, 1.5, 0.55)
		feather.rotation.z = deg_to_rad(rng.randf_range(-24, 24))
	_charred_tree(world, center + Vector3(-11, 0, 5), 1.5, 6)
	_charred_tree(world, center + Vector3(11, 0, -4), 1.4, -6)
	_sign(world, center + Vector3(6.5, 0, 10.5), "Ninho do Dragão")
	_lantern(world, center + Vector3(4.5, 0, 9), Color(1, 0.72, 0.36))

static func _spires(world: Node3D) -> void:
	var center := Vector3(46, 0, -32)
	# Agulhas de obsidiana com cristais de brasa entre elas.
	var platform := Prim.cylinder_m(world, 14.5, 15.5, 0.34,
		center + Vector3(0, 0.17, 0), _basalt_mat(Color(0.44, 0.42, 0.48)))
	platform.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.torus_m(world, 10.4, 10.8, center + Vector3(0, 0.4, 0),
		Prim.gloss_mat(Color(1, 0.62, 0.24), 0.3, 0.3, 0.9))
	for spec in [[Vector3(0, 0, -4), 11.0, -4.0], [Vector3(-7, 0, -2), 8.0, 6.0],
			[Vector3(7.5, 0, -3), 9.0, -7.0], [Vector3(-4.5, 0, 5), 6.0, 5.0],
			[Vector3(5.5, 0, 5.5), 6.8, -5.0], [Vector3(-10, 0, -7), 7.2, 8.0],
			[Vector3(11, 0, -8), 8.4, -8.0]]:
		_spire(world, center + spec[0], spec[1], spec[2])
	var rng := RandomNumberGenerator.new()
	rng.seed = 9090
	for i in range(12):
		var angle := rng.randf_range(0, TAU)
		var pos := center + Vector3(sin(angle) * rng.randf_range(4, 12), 0.3,
			cos(angle) * rng.randf_range(4, 12))
		if i % 2 == 0:
			_ember_crystal(world, pos, rng.randf_range(0.8, 1.4))
		else:
			_ash_herb(world, pos, rng.randf_range(0.9, 1.3))
	Prim.ambient_particles(world, "BrasasAgulhas", center + Vector3(0, 2.4, 0),
		Vector3(10, 2.2, 10), Color(1, 0.68, 0.34, 0.9),
		30, 2.8, Vector3(0.4, 0.65, 0), Vector3.ZERO, 0.06, true, 30.0)
	_sign(world, center + Vector3(-8, 0, 11.5), "Agulhas de Obsidiana")
	_lantern(world, center + Vector3(-6, 0.3, 10), Color(1, 0.72, 0.36))
	_lantern(world, center + Vector3(6, 0.3, 10), Color(1, 0.72, 0.36))

static func _lava_pools(world: Node3D) -> void:
	for spec in LAVA_POOLS:
		var pos: Vector3 = spec[0]
		var radius: float = spec[1]
		var pool := Node3D.new()
		pool.position = pos
		world.add_child(pool)
		var disc := Prim.cylinder_m(pool, radius, radius + 0.4, 0.15,
			Vector3(0, 0.075, 0), _lava_mat())
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var inner := Prim.cylinder_m(pool, radius * 0.62, radius * 0.62, 0.17,
			Vector3(0, 0.1, 0),
			Prim.gloss_mat(Color(0.98, 0.54, 0.14), 0.28, 0.0, 0.72, 0.98))
		inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Anel de aviso bem visivel: o jogador aprende a evitar.
		var ring := Prim.torus_m(pool, radius + 0.15, radius + 0.5,
			Vector3(0, 0.17, 0),
			Prim.gloss_mat(Color(1, 0.78, 0.24), 0.3, 0.0, 1.15))
		ring.rotation.x = deg_to_rad(90)
		ring.scale = Vector3(1, 1, 0.24)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(pos.x * 10.0 + pos.z)
		for i in range(9):
			var angle := rng.randf_range(0, TAU)
			var dist := rng.randf_range(0.4, radius - 0.7)
			Prim.sphere(pool, rng.randf_range(0.16, 0.42),
				Vector3(sin(angle) * dist, 0.24, cos(angle) * dist),
				Color(1, 0.8, 0.34), 1.4, 0.95)
		Prim.ambient_particles(pool, "BrasasPoca", Vector3(0, 0.6, 0),
			Vector3(radius * 0.8, 0.6, radius * 0.8),
			Color(1, 0.7, 0.34, 0.92), 18, 1.7,
			Vector3(0.2, 0.9, 0), Vector3.ZERO, 0.06, true, 24.0)
		Prim.label3d(pool, "🔥", Vector3(0, 2.1, 0), Color(1, 0.8, 0.4), 68)
	_sign(world, Vector3(-5.5, 0, -42), "🔥 Poças de Lava")
	_lantern(world, Vector3(-6, 0, -52), Color(1, 0.72, 0.36))

static func _guardian_arena(world: Node3D) -> void:
	var center := Vector3(8, 0, -62)
	Prim.cylinder_m(world, 13.5, 14.5, 0.34, center + Vector3(0, 0.17, 0),
		_basalt_mat(Color(0.48, 0.45, 0.52)))
	Prim.torus_m(world, 10.6, 11.0, center + Vector3(0, 0.42, 0),
		Prim.gloss_mat(Color(1, 0.6, 0.22), 0.25, 0.3, 1.0))
	Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.4, 0),
		Prim.gloss_mat(Color(0.95, 0.42, 0.3), 0.25, 0.3, 0.95))
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 13.2, 0, cos(angle) * 13.2)
		if i % 2 == 0:
			_spire(world, pos, 3.6 + (i % 3) * 0.9, sin(angle) * 6.0)
		else:
			_ember_crystal(world, pos, 1.6 + (i % 3) * 0.35)
	for sx in [-5.5, 5.5]:
		var pole_pos := center + Vector3(sx, 0, 13.5)
		Prim.cylinder_m(world, 0.07, 0.09, 5.2, pole_pos + Vector3(0, 2.6, 0),
			_obsidian_mat())
		Prim.box_m(world, Vector3(1.35, 2.3, 0.1),
			pole_pos + Vector3(0, 3.7, 0),
			Prim.tex_mat("cloth", Color(0.66, 0.3, 0.24), Vector2(1.4, 2.2)))
		Prim.sphere(world, 0.34,
			pole_pos + Vector3(0, 4.0, 0.12), Color(1, 0.7, 0.3), 1.2) \
			.scale = Vector3(1, 1, 0.3)
		Prim.sphere(world, 0.2, pole_pos + Vector3(0, 5.45, 0),
			Color(1, 0.8, 0.42), 1.3)
		var brazier := center + Vector3(sx * 0.72, 0, 15.5)
		Prim.cylinder_m(world, 0.34, 0.2, 1.0, brazier + Vector3(0, 0.5, 0),
			Prim.gloss_mat(Color(0.38, 0.36, 0.42), 0.35, 0.6))
		Prim.cone_m(world, 0.34, 0.85, brazier + Vector3(0, 1.34, 0),
			Prim.gloss_mat(Color(1, 0.56, 0.18), 0.3, 0.0, 1.8))
		Prim.ambient_particles(world, "ChamasArenaIgnis",
			brazier + Vector3(0, 1.65, 0), Vector3(0.3, 0.35, 0.3),
			Color(1, 0.72, 0.36, 0.95), 12, 1.0,
			Vector3(0.3, 0.95, 0), Vector3.ZERO, 0.05)
	_sign(world, center + Vector3(-7.5, 0, 16.5), "Arena do Guardião")

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	# Portal de Ignis: agulhas de obsidiana gemeas + anel de fogo.
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.9, 4.5, 0.42, Vector3(0, 0.21, 0),
		_basalt_mat())
	for sx in [-2.0, 2.0]:
		var spire := Prim.cone_m(portal, 0.62, 6.2, Vector3(sx, 3.1, 0),
			_obsidian_mat(Color(0.28, 0.26, 0.34)))
		spire.rotation.z = deg_to_rad(-sx * 5.0)
		Prim.box(portal, Vector3(0.16, 3.8, 0.07), Vector3(sx, 2.9, 0.48),
			color, 1.2)
		Prim.sphere(portal, 0.2, Vector3(sx * 1.08, 6.45, 0), color, 1.4)
	var arch := Prim.torus_m(portal, 1.85, 2.2, Vector3(0, 5.7, 0),
		_obsidian_mat(Color(0.34, 0.3, 0.4)))
	arch.scale = Vector3(1, 0.55, 0.5)
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0), color, 1.4)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0), color, 1.1, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalIgnis", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 1.0
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 7.6, 0),
		Color(1, 0.92, 0.8), 46)

static func _chibi(world: Node3D, pos: Vector3, npc_name: String,
		cloth: Color, hair_color: Color, icon: String,
		style: String) -> void:
	var npc := Node3D.new()
	npc.position = pos
	npc.rotation.y = deg_to_rad(165)
	npc.name = "NPC" + npc_name.split(",")[0]
	world.add_child(npc)
	Prim.capsule_m(npc, 0.4, 1.3, Vector3(0, 0.94, 0),
		Prim.tex_mat("cloth", cloth, Vector2(2, 2)))
	Prim.torus_m(npc, 0.26, 0.38, Vector3(0, 1.02, 0),
		Prim.tex_mat("cloth", Color(0.78, 0.6, 0.34), Vector2(3, 0.7))) \
		.rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.24)
	Prim.sphere(npc, 0.34, Vector3(0, 1.88, 0), Color(0.94, 0.72, 0.55))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.02, -0.05), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.88, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.87, 0.345),
			Color(0.55, 0.26, 0.12), 0.45)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.92, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.76, 0.27),
			Color(1, 0.56, 0.5), 0.0, 0.6)
		blush.scale = Vector3(1.1, 0.55, 0.4)
	match style:
		"guia":
			# Capuz vermelho-brasa + cajado com cristal de brasa.
			var hood := Prim.cone_m(npc, 0.48, 0.85, Vector3(0, 2.3, -0.06),
				Prim.tex_mat("cloth", Color(0.72, 0.34, 0.26), Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-7)
			Prim.sphere(npc, 0.1, Vector3(0, 2.24, 0.38),
				Color(1, 0.72, 0.32), 1.3)
			Prim.cylinder_m(npc, 0.032, 0.04, 1.65, Vector3(0.48, 0.95, 0.14),
				Prim.tex_mat("bark", Color(0.4, 0.32, 0.3), Vector2(1, 2)))
			Prim.cone_m(npc, 0.15, 0.42, Vector3(0.48, 1.98, 0.14),
				Prim.gloss_mat(Color(1, 0.6, 0.2), 0.18, 0.0, 1.4))
		"ferreiro":
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.62, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.05, 0.34),
				Prim.tex_mat("leather", Color(0.42, 0.34, 0.28), Vector2(1.4, 1.6)))
			var band := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.78, 0.4, 0.26), Vector2(3, 0.8)))
			band.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.48, 1.0, 0.18),
				Color(0.5, 0.38, 0.26)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.6, 1.44, 0.18),
				Color(0.6, 0.64, 0.7))
		"mercadora":
			var veil := Prim.cone_m(npc, 0.47, 0.85, Vector3(0, 2.28, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.24, 0.36),
				Color(1, 0.78, 0.4), 1.3)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.48, 0.92, 0.12),
				Prim.tex_mat("leather", Color(0.56, 0.42, 0.3), Vector2(1.4, 1.4)))
			Prim.cone_m(npc, 0.13, 0.36, Vector3(-0.48, 1.32, 0.12),
				Prim.gloss_mat(Color(1, 0.62, 0.22), 0.18, 0.0, 1.2))
		"domador":
			# Chapeu de domador, laco de corda e apito dourado.
			var brim := Prim.cylinder_m(npc, 0.58, 0.62, 0.09,
				Vector3(0, 2.2, 0),
				Prim.tex_mat("leather", Color(0.58, 0.42, 0.28), Vector2(2, 0.8)))
			brim.rotation.z = deg_to_rad(-4)
			Prim.cylinder_m(npc, 0.34, 0.4, 0.42, Vector3(0.02, 2.42, 0),
				Prim.tex_mat("leather", Color(0.66, 0.48, 0.32), Vector2(2, 1)))
			Prim.torus_m(npc, 0.3, 0.42, Vector3(0.02, 2.28, 0),
				Prim.tex_mat("cloth", Color(0.78, 0.4, 0.26), Vector2(3, 0.7))) \
				.rotation.x = deg_to_rad(90)
			var rope := Prim.torus_m(npc, 0.3, 0.4, Vector3(0.5, 1.15, 0.16),
				Prim.tex_mat("cloth", Color(0.88, 0.76, 0.52), Vector2(3, 0.8)))
			rope.rotation.y = deg_to_rad(24)
			Prim.sphere_m(npc, 0.08, Vector3(0, 1.42, 0.38),
				Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.25, 0.7, 0.5))
			for sx in [-1.0, 1.0]:
				Prim.box_m(npc, Vector3(0.2, 0.5, 0.24),
					Vector3(sx * 0.2, 0.32, 0.05),
					Prim.tex_mat("leather", Color(0.46, 0.34, 0.24),
						Vector2(1.2, 1.2)))
	Prim.label3d(npc, npc_name, Vector3(0, 2.95, 0), Color(1, 0.94, 0.86), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.45, 0), Color(1, 0.82, 0.5), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["vera"], "Vera, Guia das Brasas",
		Color(0.72, 0.36, 0.28), Color(0.2, 0.12, 0.1), "🧭", "guia")
	_chibi(world, NPCS["torin"], "Torin, Ferreiro de Ignis",
		Color(0.5, 0.42, 0.36), Color(0.28, 0.2, 0.16), "🔨", "ferreiro")
	_chibi(world, NPCS["mila"], "Mila, a Mercadora",
		Color(0.85, 0.52, 0.3), Color(0.24, 0.14, 0.12), "🪙", "mercadora")
	_chibi(world, NPCS["orun"], "Orun, Domador de Montarias",
		Color(0.44, 0.58, 0.42), Color(0.32, 0.22, 0.14), "🐴", "domador")

static func _ambience(world: Node3D) -> void:
	# Brasas subindo por zona (modesto) + lampioes no caminho principal.
	for center in [Vector3(0, 1.8, 56), Vector3(-42, 2.0, 16),
			Vector3(44, 2.2, 24), Vector3(-48, 2.0, -30),
			Vector3(46, 2.2, -32), Vector3(8, 2.2, -62)]:
		Prim.ambient_particles(world, "BrasasIgnis", center,
			Vector3(11, 2.0, 11), Color(1, 0.68, 0.34, 0.92),
			26, 3.2, Vector3(0.45, 0.75, 0.12), Vector3.ZERO, 0.055,
			true, 32.0)
	for lz in [38.0, 24.0, 12.0, -10.0, -24.0, -38.0]:
		for sx in [-3.2, 3.2]:
			_lantern(world, Vector3(sx, 0, lz), Color(1, 0.74, 0.38))
