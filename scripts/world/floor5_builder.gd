class_name Floor5Builder
extends RefCounted
## Andar 5 — Pantano das Sombras (v0.12.0): vila em palafitas sobre
## agua negra, bosque de cogumelos luminosos, lago negro, cabana da
## bruxa, templo afundado, pocos de veneno borbulhantes e arena da
## Guardia do Pantano. Zonas organizadas, passarelas/placas/lampioes,
## neblina e vagalumes, arte original, Compatibility/OpenGL.
## Deslocado em +2000 no X; andar inativo fica invisivel e sem processo
## (so o andar atual simula — orcamento de desempenho no celular).

const OFFSET := Vector3(2000, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const PORTAL6_POS := Vector3(8, 0, -80)
const NPC_POS := Vector3(4.5, 0.2, 58)
const MAP_HALF := 92.0
const ZONES := {
	"vila_palafitas": Vector3(0, 0, 56), "cogumelos": Vector3(-42, 0, 16),
	"lago_negro": Vector3(44, 0, 26), "cabana_bruxa": Vector3(-48, 0, -28),
	"templo": Vector3(46, 0, -32), "pocos_veneno": Vector3(-12, 0, -48),
	"arena_guardia": Vector3(8, 0, -62), "portal5": PORTAL_POS,
	"portal6": PORTAL6_POS,
}
const NPCS := {
	"lira": NPC_POS, "bento": Vector3(-7.5, 0.2, 52),
	"nina": Vector3(8.5, 0.2, 62), "cica": Vector3(-43.5, 0.2, -22),
}
## Pocos de veneno (posicao local, raio): mecanica leve no main —
## dentro aplica veneno (DoT curto), sair encerra apos poucos segundos.
const POISON_POOLS := [
	[Vector3(-12, 0, -48), 6.0], [Vector3(18, 0, -40), 5.0],
	[Vector3(-34, 0, -14), 5.0], [Vector3(30, 0, 6), 4.5],
	[Vector3(-20, 0, 34), 4.0], [Vector3(52, 0, -52), 4.5],
]

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "PantanoDasSombras"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_boundary(world)
	_boardwalks(world)
	_village(world)
	_mushroom_grove(world)
	_black_lake(world)
	_witch_hut(world)
	_sunken_temple(world)
	_poison_pools(world)
	_guardian_arena(world)
	_portal(world, PORTAL_POS, "Portal — Deserto de Sahr\n(Andar 4)",
		Color(1, 0.78, 0.42), "PortalRing5Retorno")
	_portal(world, PORTAL6_POS, "Portal — Andar 6",
		Color(0.72, 0.5, 1), "PortalRing6")
	_sign(world, PORTAL6_POS + Vector3(5.2, 0, 5.5),
		"Selado: a Guardiã guarda a passagem")
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	var pools: Array = []
	for spec in POISON_POOLS:
		pools.append({"pos": (spec[0] as Vector3) + OFFSET,
			"raio": float(spec[1])})
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"portal6_pos": PORTAL6_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"poison_pools": pools,
		"portals": [
			{"id": "portal_f5_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Sahr"},
			{"id": "portal_f5_f6", "pos": PORTAL6_POS + OFFSET,
				"rotulo": "Portal — Andar 6"}],
		"root": world}

static func _mud_mat() -> Material:
	return Prim.tex_mat("grass", Color(0.24, 0.48, 0.36), Vector2(40, 40))

static func _wood_mat(tint := Color(0.78, 0.6, 0.42)) -> Material:
	return Prim.tex_mat("wood_planks", tint, Vector2(2.4, 1.2))

static func _stone_mat(tint := Color(0.62, 0.72, 0.68)) -> Material:
	return Prim.tex_mat("stone", tint, Vector2(2.2, 1.6))

static func _black_water_mat() -> Material:
	return Prim.tex_mat("water", Color(0.05, 0.17, 0.2), Vector2(3, 3),
		0.12, 0.94, 0.18)

static func _ground(world: Node3D) -> void:
	var ground := Prim.quad_m(world, Vector2(MAP_HALF * 2, MAP_HALF * 2),
		Vector3(0, 0, 0), _mud_mat())
	ground.rotation.x = deg_to_rad(-90)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5511
	# Manchas de lama/agua rasa (variacao organizada, legivel).
	for i in range(34):
		var patch := Prim.cylinder_m(world, rng.randf_range(2.6, 6.0),
			rng.randf_range(3.0, 6.6), 0.05,
			Vector3(rng.randf_range(-84, 84), 0.025, rng.randf_range(-84, 84)),
			Prim.tex_mat("dirt_path",
				Color(0.34, 0.5, 0.36) if i % 2 == 0 else Color(0.24, 0.42, 0.4),
				Vector2(2.5, 2.5)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Lencois de agua negra entre as zonas (o brejo em si).
	for spec in [[Vector3(-30, 0.06, 44), 13.0, 0.72],
			[Vector3(34, 0.06, 48), 12.0, 0.7], [Vector3(-58, 0.06, -2), 12.0, 0.8],
			[Vector3(60, 0.06, -6), 13.0, 0.76], [Vector3(-30, 0.06, -62), 12.0, 0.7],
			[Vector3(58, 0.06, 62), 11.0, 0.72], [Vector3(-64, 0.06, 58), 11.0, 0.7]]:
		var water := Prim.cylinder_m(world, spec[1], spec[1], 0.12,
			spec[0], _black_water_mat())
		water.scale.z = spec[2]
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Canal de agua negra cruzando o mapa (pontes nas passarelas).
	var channel := Prim.box_m(world, Vector3(184, 0.12, 9.0),
		Vector3(0, 0.06, 2), _black_water_mat())
	channel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.static_box(world, Vector3(MAP_HALF * 2, 0.4, MAP_HALF * 2),
		Vector3(0, -0.21, 0), Color(0, 0, 0, 0))
	# Juncos, nenufares e cogumelinhos luminosos espalhados.
	for i in range(46):
		var pos := Vector3(rng.randf_range(-86, 86), 0, rng.randf_range(-86, 86))
		if absf(pos.x) < 5.0 or pos.distance_to(Vector3(0, 0, 56)) < 17.0 \
				or pos.distance_to(Vector3(8, 0, -62)) < 15.0:
			continue
		if i % 3 == 0:
			_glow_mushroom(world, pos, rng.randf_range(0.5, 0.95),
				[Color(0.45, 0.95, 0.85), Color(0.72, 0.55, 1),
					Color(0.55, 1, 0.6)][i % 3])
		elif i % 3 == 1:
			var reed := Prim.cone(world, 0.09, rng.randf_range(0.9, 1.5),
				pos + Vector3(0, 0.6, 0), Color(0.3, 0.72, 0.48))
			reed.rotation.z = deg_to_rad(rng.randf_range(-12, 12))
			Prim.sphere(world, 0.09, pos + Vector3(0.12, 1.28, 0),
				Color(0.85, 0.6, 0.35), 0.4)
		else:
			var lily := Prim.cylinder_m(world, rng.randf_range(0.5, 0.85),
				rng.randf_range(0.55, 0.9), 0.06, pos + Vector3(0, 0.1, 0),
				Prim.tex_mat("foliage", Color(0.3, 0.78, 0.46), Vector2(1.4, 1.4)))
			lily.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			Prim.sphere(world, 0.11, pos + Vector3(0.2, 0.24, 0.1),
				Color(1, 0.66, 0.85), 0.7)

static func _dead_tree(world: Node3D, pos: Vector3, scale_f: float,
		lean := 0.0) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	tree.rotation.z = deg_to_rad(lean)
	world.add_child(tree)
	var bark := Prim.tex_mat("bark", Color(0.42, 0.38, 0.4), Vector2(1.2, 2.4))
	var trunk := Prim.cylinder_m(tree, 0.22, 0.48, 3.6, Vector3(0, 1.8, 0), bark)
	trunk.rotation.z = deg_to_rad(lean * 0.6)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + lean * 0.05
		var branch := Prim.cylinder_m(tree, 0.05, 0.13, 1.9,
			Vector3(sin(angle) * 0.75, 3.6 + (i % 2) * 0.5, cos(angle) * 0.75),
			bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 52.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 52.0)
		# Musgo pendurado brilhando de leve nos galhos.
		var moss := Prim.cone(tree, 0.16, 0.85,
			Vector3(sin(angle) * 1.35, 3.35 + (i % 2) * 0.5, cos(angle) * 1.35),
			Color(0.4, 0.85, 0.6))
		moss.rotation.x = deg_to_rad(180)
	Prim.sphere(tree, 0.16, Vector3(0.3, 2.3, 0.34), Color(0.55, 1, 0.75), 1.1)
	Prim.soft_disc(tree, 1.15, Vector3(0, 0.04, 0), 0.22)
	Prim.static_box(tree, Vector3(0.9, 2.4, 0.9), Vector3(0, 1.2, 0),
		Color(0, 0, 0, 0))

static func _glow_mushroom(world: Node3D, pos: Vector3, scale_f: float,
		color: Color) -> void:
	var shroom := Node3D.new()
	shroom.position = pos
	shroom.scale = Vector3.ONE * scale_f
	world.add_child(shroom)
	Prim.cylinder_m(shroom, 0.2, 0.32, 0.85, Vector3(0, 0.42, 0),
		Prim.tex_mat("cloth", Color(0.92, 0.9, 0.8), Vector2(1.4, 1)))
	var cap := Prim.sphere_m(shroom, 0.72, Vector3(0, 0.98, 0),
		Prim.gloss_mat(color, 0.28, 0.0, 0.85))
	cap.scale.y = 0.6
	for spot in [Vector3(-0.34, 1.28, 0.3), Vector3(0.3, 1.36, 0.2),
			Vector3(0.02, 1.42, -0.26), Vector3(-0.52, 1.08, -0.18)]:
		var dot := Prim.sphere(shroom, 0.11, spot, Color(0.92, 1, 0.96), 1.3)
		dot.scale.y = 0.45
	Prim.soft_disc(shroom, 0.8, Vector3(0, 0.04, 0), 0.2)

static func _boundary(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90255
	# Anel de arvores mortas, colinas escuras e cogumelos gigantes:
	# limite natural do mapa, bonito e sombrio sem esconder o caminho.
	for i in range(34):
		var angle := TAU * float(i) / 34.0
		var pos := Vector3(sin(angle) * 106.0, 0, cos(angle) * 106.0)
		if i % 3 == 0:
			var hill := Prim.sphere_m(world, rng.randf_range(13.0, 19.0),
				pos + Vector3(0, -8.0, 0),
				Prim.tex_mat("foliage", Color(0.16, 0.36, 0.32), Vector2(4, 2)))
			hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif i % 3 == 1:
			_dead_tree(world, pos, rng.randf_range(1.7, 2.4),
				rng.randf_range(-7, 7))
		else:
			_glow_mushroom(world, pos, rng.randf_range(2.6, 3.6),
				[Color(0.45, 0.95, 0.85), Color(0.72, 0.55, 1)][i % 2])
	for spec in [[Vector3(-76, 0, 66), 1.5], [Vector3(78, 0, 64), 1.6],
			[Vector3(-78, 0, -70), 1.7], [Vector3(80, 0, -72), 1.6],
			[Vector3(-66, 0, 30), 1.25], [Vector3(68, 0, -48), 1.3]]:
		_dead_tree(world, spec[0], spec[1], randf_range(-6, 6))
	# Arvores mortas internas longe das passarelas.
	var placed := 0
	var guard := 0
	while placed < 20 and guard < 300:
		guard += 1
		var pos := Vector3(rng.randf_range(-84, 84), 0, rng.randf_range(-84, 84))
		if absf(pos.x) < 7.0 or absf(pos.z - 18.0) < 6.0 \
				or absf(pos.z + 30.0) < 6.0 \
				or pos.distance_to(Vector3(0, 0, 56)) < 20.0 \
				or pos.distance_to(Vector3(8, 0, -62)) < 17.0 \
				or pos.distance_to(Vector3(46, 0, -32)) < 15.0:
			continue
		_dead_tree(world, pos, rng.randf_range(0.9, 1.45),
			rng.randf_range(-8, 8))
		placed += 1

static func _boardwalk(world: Node3D, from: Vector3, to: Vector3,
		width := 4.6) -> void:
	# Passarela de tabuas sobre a agua negra: deck, tabuas cruzadas,
	# postes e corda-guia de um lado. Visual baixo (sem bloquear passo).
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.22, width),
		mid + Vector3(0, 0.11, 0), _wood_mat())
	deck.rotation.y = yaw
	var steps := int(length / 2.2)
	for i in range(steps + 1):
		var t := float(i) / maxf(float(steps), 1.0)
		var pos := from + dir * t
		var plank := Prim.box_m(world, Vector3(0.34, 0.06, width + 0.24),
			pos + Vector3(0, 0.25, 0),
			_wood_mat(Color(0.9, 0.72, 0.5) if i % 2 == 0
				else Color(0.7, 0.54, 0.38)))
		plank.rotation.y = yaw
		if i % 2 == 0:
			for side in [-1.0, 1.0]:
				var perp: Vector3 = Vector3(-dir.normalized().z, 0,
					dir.normalized().x) * float(side) * (width / 2.0 - 0.18)
				Prim.cylinder_m(world, 0.09, 0.11, 1.5,
					pos + perp + Vector3(0, 0.35, 0),
					Prim.tex_mat("bark", Color(0.5, 0.4, 0.3), Vector2(1, 1.6)))

static func _bridge(world: Node3D, center: Vector3) -> void:
	# Ponte arqueada sobre o canal: tabuas subindo e descendo.
	for i in range(9):
		var t := float(i) / 8.0
		var z := center.z - 6.4 + t * 12.8
		var y := 0.24 + sin(t * PI) * 0.85
		var plank := Prim.box_m(world, Vector3(4.8, 0.18, 1.5),
			Vector3(center.x, y, z), _wood_mat(Color(0.88, 0.7, 0.48)))
		plank.rotation.x = deg_to_rad(cos(t * PI) * -16.0)
	for sx in [-2.25, 2.25]:
		for i in range(5):
			var t := float(i) / 4.0
			Prim.cylinder(world, 0.07, 0.08, 1.5,
				Vector3(center.x + sx, 0.75 + sin(t * PI) * 0.85,
					center.z - 6.0 + t * 12.0), Color(0.5, 0.38, 0.26))
		var rail := Prim.box_m(world, Vector3(0.12, 0.12, 12.6),
			Vector3(center.x + sx, 1.72, center.z), _wood_mat())
		rail.rotation.x = deg_to_rad(0)

static func _boardwalks(world: Node3D) -> void:
	_boardwalk(world, Vector3(0, 0, 76), Vector3(0, 0, 8))
	_boardwalk(world, Vector3(0, 0, -4), Vector3(0, 0, -52))
	_boardwalk(world, Vector3(4, 0, -52), Vector3(8, 0, -56), 4.2)
	_boardwalk(world, Vector3(-56, 0, 18), Vector3(56, 0, 18))
	_boardwalk(world, Vector3(-56, 0, -30), Vector3(56, 0, -30))
	_boardwalk(world, Vector3(-42, 0, 18), Vector3(-42, 0, 8), 3.8)
	_boardwalk(world, Vector3(44, 0, 18), Vector3(44, 0, 8), 3.8)
	_boardwalk(world, Vector3(-48, 0, -30), Vector3(-48, 0, -24), 3.8)
	_boardwalk(world, Vector3(46, 0, -30), Vector3(46, 0, -24), 3.8)
	_bridge(world, Vector3(0, 0, 2))
	_bridge(world, Vector3(-42, 0, 2))
	_bridge(world, Vector3(44, 0, 2))

static func _lantern(parent: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder(parent, 0.06, 0.08, 2.6, pos + Vector3(0, 1.3, 0),
		Color(0.36, 0.3, 0.26))
	Prim.sphere(parent, 0.24, pos + Vector3(0, 2.72, 0), color, 1.6)
	Prim.cone(parent, 0.42, 0.36, pos + Vector3(0, 3.06, 0),
		Color(0.3, 0.5, 0.46))
	Prim.sphere(parent, 0.1, pos + Vector3(0, 3.3, 0),
		Color(0.75, 1, 0.85), 0.9)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.44, 0.34, 0.24))
	Prim.box_m(world, Vector3(3.1, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		_wood_mat(Color(0.94, 0.8, 0.58)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.24, 0.18, 0.1), 36)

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

static func _stilt_house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color, roof: Color) -> void:
	# Casa em palafitas: deck alto, paredes de madeira, telhado de
	# folhas, janelas quentes e lampiao pendurado.
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	for sx in [-1.9, 1.9]:
		for sz in [-1.6, 1.6]:
			Prim.cylinder_m(house, 0.14, 0.18, 1.7, Vector3(sx, 0.85, sz),
				Prim.tex_mat("bark", Color(0.48, 0.38, 0.28), Vector2(1, 1.8)))
	Prim.box_m(house, Vector3(5.2, 0.24, 4.5), Vector3(0, 1.72, 0),
		_wood_mat())
	Prim.box_m(house, Vector3(4.4, 2.5, 3.7), Vector3(0, 3.1, 0),
		_wood_mat(Color(0.84, 0.68, 0.48)))
	var roof_mesh := Prim.prism_m(house, Vector3(5.1, 1.7, 4.4),
		Vector3(0, 5.2, 0),
		Prim.tex_mat("foliage", roof, Vector2(3, 1.8)))
	roof_mesh.rotation.y = deg_to_rad(90)
	Prim.box_m(house, Vector3(0.16, 0.16, 4.5), Vector3(0, 6.08, 0),
		_wood_mat(Color(0.6, 0.46, 0.3)))
	Prim.box_m(house, Vector3(0.95, 1.85, 0.14), Vector3(-0.85, 2.78, 1.9),
		_wood_mat(Color(0.52, 0.38, 0.26)))
	Prim.sphere(house, 0.07, Vector3(-0.52, 2.78, 2.0),
		Color(0.95, 0.78, 0.3), 0.6)
	for wx in [0.95, -1.85]:
		Prim.box_m(house, Vector3(0.78, 0.85, 0.12), Vector3(wx, 3.45, 1.9),
			Prim.gloss_mat(Color(1, 0.8, 0.42), 0.25, 0.0, 1.2))
		Prim.box(house, Vector3(0.92, 0.12, 0.18), Vector3(wx, 3.95, 1.92),
			accent)
	# Escadinha ate o deck + lampiao + vasos de cogumelos.
	for i in range(4):
		Prim.box_m(house, Vector3(1.1, 0.14, 0.5),
			Vector3(-0.85, 0.35 + i * 0.42, 3.1 - i * 0.42), _wood_mat())
	Prim.cylinder(house, 0.04, 0.04, 0.7, Vector3(1.9, 4.35, 2.05),
		Color(0.36, 0.3, 0.26))
	Prim.sphere(house, 0.2, Vector3(1.9, 3.92, 2.05), Color(1, 0.76, 0.4), 1.7)
	for vx in [-2.15, 1.95]:
		Prim.cylinder_m(house, 0.28, 0.2, 0.5, Vector3(vx, 2.1, 2.05),
			Prim.tex_mat("plaster", Color(0.72, 0.46, 0.36), Vector2(1.4, 1)))
		Prim.sphere(house, 0.16, Vector3(vx, 2.5, 2.05),
			Color(0.5, 0.95, 0.8), 0.9)
	Prim.soft_disc(house, 3.2, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(house, Vector3(4.6, 3.4, 3.9), Vector3(0, 2.6, 0),
		Color(0, 0, 0, 0))

static func _village(world: Node3D) -> void:
	# Praca em deck sobre a agua negra + casas em palafitas.
	var plaza := Prim.box_m(world, Vector3(17, 0.24, 15), Vector3(0, 0.12, 56),
		_wood_mat(Color(0.82, 0.66, 0.46)))
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(7):
		Prim.box_m(world, Vector3(17.3, 0.06, 0.36),
			Vector3(0, 0.27, 49.5 + i * 2.2),
			_wood_mat(Color(0.92, 0.74, 0.52) if i % 2 == 0
				else Color(0.72, 0.56, 0.4)))
	_stilt_house(world, Vector3(12.5, 0, 47), deg_to_rad(-14),
		Color(0.3, 0.85, 0.72), Color(0.3, 0.72, 0.52))
	_stilt_house(world, Vector3(13.5, 0, 65), deg_to_rad(166),
		Color(0.72, 0.52, 0.95), Color(0.5, 0.42, 0.78))
	_stilt_house(world, Vector3(-12.5, 0, 68), deg_to_rad(160),
		Color(1, 0.66, 0.5), Color(0.36, 0.66, 0.6))
	_stilt_house(world, Vector3(-13, 0, 47), deg_to_rad(12),
		Color(0.55, 0.9, 0.6), Color(0.28, 0.6, 0.5))
	# Forja do Bento: pedra musgosa, fogo vivo e bigorna.
	var forge := Node3D.new()
	forge.position = Vector3(-7.5, 0.24, 47.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.2, 1.7, 1.6), Vector3(0, 0.85, 0),
		_stone_mat())
	Prim.box(forge, Vector3(1.1, 0.85, 0.2), Vector3(0, 0.7, 0.82),
		Color(1, 0.5, 0.16), 1.6)
	Prim.cone_m(forge, 0.4, 0.9, Vector3(0, 0.75, 0.86),
		Prim.gloss_mat(Color(1, 0.78, 0.3), 0.3, 0.0, 1.8))
	Prim.cylinder_m(forge, 0.3, 0.38, 1.8, Vector3(0.7, 2.4, -0.3),
		_stone_mat())
	Prim.ambient_particles(forge, "FagulhasForjaPantano", Vector3(0, 1.3, 0.8),
		Vector3(0.4, 0.4, 0.3), Color(1, 0.72, 0.35, 0.95),
		16, 1.1, Vector3(0, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.6, 1.6)
	forge_light.light_color = Color(1, 0.66, 0.36)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.1
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-5.6, 0.5, 50.6),
		Color(0.38, 0.42, 0.48))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-5.6, 0.87, 50.6),
		Color(0.62, 0.68, 0.76))
	# Banca da Nina: balcao, toldo de folhas e frascos coloridos.
	Prim.box_m(world, Vector3(2.6, 0.95, 0.95), Vector3(8.5, 0.72, 64.2),
		_wood_mat())
	for i in range(5):
		Prim.box(world, Vector3(0.58, 0.1, 1.7),
			Vector3(7.35 + i * 0.58, 2.66, 64.2),
			Color(0.36, 0.78, 0.56) if i % 2 == 0 else Color(0.94, 0.9, 0.76))
	for sx in [-1.2, 1.2]:
		Prim.cylinder(world, 0.05, 0.05, 2.4, Vector3(8.5 + sx, 1.44, 64.2),
			Color(0.46, 0.36, 0.26))
	for spec in [[Vector3(7.9, 1.36, 64.1), Color(0.5, 1, 0.65)],
			[Vector3(8.5, 1.36, 64.2), Color(0.72, 0.55, 1)],
			[Vector3(9.1, 1.36, 64.1), Color(0.45, 0.92, 0.95)]]:
		Prim.cone_m(world, 0.17, 0.42, spec[0],
			Prim.gloss_mat(spec[1], 0.2, 0.0, 1.0))
	# Fogueira central em caldeirao de pedra + tapetes.
	var fire := Node3D.new()
	fire.position = Vector3(0, 0.24, 54)
	world.add_child(fire)
	for i in range(7):
		var stone := Prim.sphere(fire, 0.26,
			Vector3(sin(i * TAU / 7.0) * 0.95, 0.16, cos(i * TAU / 7.0) * 0.95),
			Color(0.5, 0.6, 0.58))
		stone.scale.y = 0.7
	Prim.cone_m(fire, 0.42, 1.0, Vector3(0, 0.72, 0),
		Prim.gloss_mat(Color(1, 0.52, 0.18), 0.3, 0.0, 1.7))
	Prim.cone_m(fire, 0.26, 0.72, Vector3(0, 0.68, 0),
		Prim.gloss_mat(Color(1, 0.85, 0.4), 0.3, 0.0, 1.9))
	Prim.ambient_particles(fire, "FagulhasPantano", Vector3(0, 1.0, 0),
		Vector3(0.35, 0.4, 0.35), Color(1, 0.75, 0.4, 0.95),
		18, 1.1, Vector3(0.25, 0.95, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.9, 0)
	light.light_color = Color(1, 0.72, 0.42)
	light.omni_range = 14.0
	light.light_energy = 1.1
	fire.add_child(light)
	for spec in [[Vector3(-3.4, 0.3, 58), Color(0.5, 0.42, 0.85)],
			[Vector3(3.6, 0.3, 50), Color(0.24, 0.72, 0.64)],
			[Vector3(-3.2, 0.3, 50.5), Color(0.85, 0.5, 0.42)]]:
		var rug := Prim.quad_m(world, Vector2(3.2, 2.2), spec[0],
			Prim.tex_mat("cloth", spec[1], Vector2(2.4, 1.6)))
		rug.rotation.x = deg_to_rad(-90)
	# Caixotes, barris e redes de pesca secando.
	for spec in [[Vector3(6.4, 0.67, 57.5), 0.85], [Vector3(6.4, 1.44, 57.5), 0.7],
			[Vector3(-6.2, 0.67, 60), 0.85], [Vector3(12.5, 0.67, 58), 0.85]]:
		Prim.box_m(world, Vector3.ONE * spec[1], spec[0], _wood_mat())
	for pos in [Vector3(-4.6, 0.8, 63.5), Vector3(13.4, 0.8, 59.5),
			Vector3(-13.5, 0.8, 59)]:
		Prim.cylinder_m(world, 0.42, 0.48, 1.1, pos, _wood_mat(Color(0.66, 0.5, 0.34)))
		Prim.torus_m(world, 0.4, 0.47, pos + Vector3(0, 0.3, 0),
			Prim.tex_mat("cloth", Color(0.4, 0.7, 0.66), Vector2(2, 0.6))) \
			.rotation.x = deg_to_rad(90)
	_fence(world, Vector3(-15, 0, 46), Vector3(-4, 0, 46))
	_fence(world, Vector3(4, 0, 46), Vector3(15, 0, 46))
	_fence(world, Vector3(15, 0, 46), Vector3(15, 0, 68))
	for pos in [Vector3(-4, 0.24, 48), Vector3(4, 0.24, 48),
			Vector3(-4, 0.24, 66), Vector3(4, 0.24, 66),
			Vector3(13, 0.24, 56), Vector3(-8, 0.24, 56)]:
		_lantern(world, pos, Color(1, 0.78, 0.42))
	_sign(world, Vector3(3.2, 0.24, 63), "Vila das Palafitas")
	_sign(world, Vector3(-3.4, 0, 42), "← Cogumelos · Bruxa")
	_sign(world, Vector3(3.4, 0, 30), "Lago Negro →")
	_sign(world, Vector3(-3.4, 0, -14), "← Cabana da Bruxa")
	_sign(world, Vector3(3.4, 0, -22), "Templo Afundado →")
	_sign(world, Vector3(3.4, 0, -46), "Arena da Guardiã ↑")

static func _mushroom_grove(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31455
	var placed := 0
	var guard := 0
	while placed < 26 and guard < 300:
		guard += 1
		var pos := Vector3(rng.randf_range(-72, -16), 0,
			rng.randf_range(-6, 42))
		if absf(pos.z - 18.0) < 5.0 or absf(pos.x + 42.0) < 4.0 \
				or pos.distance_to(Vector3(-42, 0, 16)) < 5.0:
			continue
		_glow_mushroom(world, pos, rng.randf_range(0.9, 2.1),
			[Color(0.45, 0.95, 0.85), Color(0.72, 0.55, 1),
				Color(0.55, 1, 0.6), Color(1, 0.66, 0.85)][placed % 4])
		placed += 1
	# Cogumelo-mestre no centro com luz propria e esporos.
	_glow_mushroom(world, Vector3(-42, 0, 16), 3.4, Color(0.5, 0.98, 0.88))
	var light := OmniLight3D.new()
	light.position = Vector3(-42, 3.6, 16)
	light.light_color = Color(0.55, 1, 0.88)
	light.omni_range = 15.0
	light.light_energy = 1.0
	world.add_child(light)
	Prim.ambient_particles(world, "EsporosBosque", Vector3(-42, 2.2, 16),
		Vector3(10, 1.8, 10), Color(0.65, 1, 0.9, 0.9),
		40, 3.2, Vector3(0.35, 0.4, 0.1), Vector3.ZERO, 0.06, true, 30.0)
	_sign(world, Vector3(-38.5, 0, 20.5), "Bosque de Cogumelos")
	_lantern(world, Vector3(-45.5, 0, 20.5), Color(0.65, 1, 0.88))

static func _black_lake(world: Node3D) -> void:
	var center := Vector3(44, 0, 26)
	var shore := Prim.cylinder_m(world, 13.5, 14.5, 0.14,
		center + Vector3(0, 0.07, 0),
		Prim.tex_mat("dirt_path", Color(0.36, 0.5, 0.4), Vector2(5, 5)))
	shore.scale.z = 0.8
	var water := Prim.cylinder_m(world, 12.2, 12.2, 0.16,
		center + Vector3(0, 0.13, 0), _black_water_mat())
	water.scale.z = 0.8
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rng := RandomNumberGenerator.new()
	rng.seed = 888
	for i in range(18):
		var angle := TAU * float(i) / 18.0
		var pos := center + Vector3(sin(angle) * 12.8, 0, cos(angle) * 10.2)
		var reed := Prim.cone(world, 0.09, rng.randf_range(0.9, 1.5),
			pos + Vector3(0, 0.6, 0), Color(0.32, 0.74, 0.5))
		reed.rotation.z = deg_to_rad(rng.randf_range(-10, 10))
		if i % 3 == 0:
			var lily := Prim.cylinder_m(world, 0.65, 0.72, 0.06,
				center + Vector3(sin(angle) * 8.5, 0.24, cos(angle) * 6.8),
				Prim.tex_mat("foliage", Color(0.32, 0.8, 0.48), Vector2(1.4, 1.4)))
			lily.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			Prim.sphere(world, 0.13, center + Vector3(sin(angle) * 8.5 + 0.2,
				0.4, cos(angle) * 6.8), Color(0.3, 0.16, 0.34), 0.8)
	# Troncos boiando (onde os crocodilos sombrios se escondem).
	for spec in [[Vector3(38, 0.22, 22), 24.0], [Vector3(51, 0.22, 31), -32.0],
			[Vector3(44, 0.22, 18), 8.0]]:
		var log_mesh := Prim.cylinder_m(world, 0.34, 0.42, 4.6, spec[0],
			Prim.tex_mat("bark", Color(0.46, 0.4, 0.34), Vector2(1.4, 2)))
		log_mesh.rotation.z = deg_to_rad(90)
		log_mesh.rotation.y = deg_to_rad(spec[1])
	Prim.ambient_particles(world, "BrilhoLagoNegro", center + Vector3(0, 0.9, 0),
		Vector3(9, 0.7, 7), Color(0.6, 0.95, 0.9, 0.8),
		26, 2.8, Vector3(0.3, 0.35, 0), Vector3.ZERO, 0.05)
	_sign(world, center + Vector3(-9.5, 0, 10.5), "Lago Negro")
	_lantern(world, center + Vector3(-11, 0, 8), Color(0.65, 1, 0.88))
	_dead_tree(world, center + Vector3(12, 0, -8), 1.35, -6)

static func _witch_hut(world: Node3D) -> void:
	var center := Vector3(-48, 0, -28)
	# Cabana torta da Vo Cica: palafitas, telhado roxo pontudo,
	# chamine fumegando e caldeirao verde borbulhante.
	var hut := Node3D.new()
	hut.position = center
	hut.rotation.y = deg_to_rad(18)
	world.add_child(hut)
	for sx in [-1.8, 1.8]:
		for sz in [-1.5, 1.5]:
			Prim.cylinder_m(hut, 0.14, 0.18, 1.9, Vector3(sx, 0.95, sz),
				Prim.tex_mat("bark", Color(0.44, 0.36, 0.3), Vector2(1, 1.8)))
	Prim.box_m(hut, Vector3(5.0, 0.24, 4.3), Vector3(0, 1.92, 0), _wood_mat())
	var walls := Prim.box_m(hut, Vector3(4.2, 2.6, 3.6), Vector3(0, 3.35, 0),
		_wood_mat(Color(0.66, 0.54, 0.44)))
	walls.rotation.z = deg_to_rad(2.5)
	var roof := Prim.cone_m(hut, 3.4, 2.9, Vector3(0.25, 6.05, 0),
		Prim.tex_mat("roof_tiles", Color(0.52, 0.4, 0.82), Vector2(3.4, 1.8)))
	roof.rotation.z = deg_to_rad(-6)
	Prim.sphere(hut, 0.2, Vector3(0.62, 7.6, 0), Color(0.85, 0.7, 1), 1.2)
	Prim.box_m(hut, Vector3(0.95, 1.9, 0.14), Vector3(-0.8, 3.0, 1.86),
		_wood_mat(Color(0.44, 0.34, 0.4)))
	Prim.box_m(hut, Vector3(0.85, 0.95, 0.12), Vector3(1.05, 3.7, 1.86),
		Prim.gloss_mat(Color(0.62, 1, 0.7), 0.25, 0.0, 1.25))
	Prim.cylinder_m(hut, 0.3, 0.38, 1.7, Vector3(-1.5, 5.6, -0.8),
		_stone_mat())
	Prim.ambient_particles(hut, "FumacaBruxa", Vector3(-1.5, 6.7, -0.8),
		Vector3(0.35, 0.4, 0.35), Color(0.78, 0.72, 0.95, 0.7),
		16, 2.4, Vector3(0.4, 0.9, 0), Vector3.ZERO, 0.11, true, 22.0)
	for i in range(4):
		Prim.box_m(hut, Vector3(1.1, 0.14, 0.5),
			Vector3(-0.8, 0.4 + i * 0.45, 3.2 - i * 0.45), _wood_mat())
	Prim.static_box(hut, Vector3(4.4, 3.6, 3.8), Vector3(0, 2.9, 0),
		Color(0, 0, 0, 0))
	# Caldeirao da bruxa ao lado da cabana.
	var cauldron := Node3D.new()
	cauldron.position = center + Vector3(4.6, 0, 3.4)
	world.add_child(cauldron)
	var pot := Prim.sphere_m(cauldron, 0.85, Vector3(0, 0.72, 0),
		Prim.gloss_mat(Color(0.24, 0.26, 0.32), 0.35, 0.55))
	pot.scale.y = 0.82
	Prim.cylinder_m(cauldron, 0.72, 0.72, 0.12, Vector3(0, 1.28, 0),
		Prim.gloss_mat(Color(0.45, 1, 0.55), 0.2, 0.0, 1.15, 0.95))
	for i in range(6):
		Prim.sphere(cauldron, 0.11 + (i % 3) * 0.04,
			Vector3(sin(i * 2.2) * 0.42, 1.42 + (i % 2) * 0.14, cos(i * 2.2) * 0.42),
			Color(0.62, 1, 0.66), 1.2, 0.9)
	Prim.ambient_particles(cauldron, "VaporCaldeirao", Vector3(0, 1.6, 0),
		Vector3(0.55, 0.4, 0.55), Color(0.62, 1, 0.72, 0.85),
		18, 1.7, Vector3(0.25, 0.8, 0), Vector3.ZERO, 0.07)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.9, 0)
	light.light_color = Color(0.55, 1, 0.62)
	light.omni_range = 11.0
	light.light_energy = 1.0
	cauldron.add_child(light)
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		_glow_mushroom(world, center + Vector3(sin(angle) * 7.5, 0,
			cos(angle) * 7.5), 0.75 + (i % 3) * 0.22,
			Color(0.72, 0.55, 1) if i % 2 == 0 else Color(0.55, 1, 0.65))
	_sign(world, center + Vector3(5.5, 0, 7.5), "Cabana da Bruxa")
	_lantern(world, center + Vector3(4, 0, 6), Color(0.8, 0.66, 1))
	_dead_tree(world, center + Vector3(-8, 0, -4), 1.3, 7)

static func _frog_statue(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var frog := Node3D.new()
	frog.position = pos
	frog.scale = Vector3.ONE * scale_f
	world.add_child(frog)
	var stone := _stone_mat(Color(0.56, 0.68, 0.62))
	var body := Prim.sphere_m(frog, 0.85, Vector3(0, 0.75, 0), stone)
	body.scale = Vector3(1.05, 0.85, 1.0)
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(frog, 0.3, Vector3(sx * 0.42, 1.52, 0.42), stone)
		Prim.sphere(frog, 0.15, Vector3(sx * 0.42, 1.58, 0.66),
			Color(0.55, 1, 0.8), 1.2)
		var leg := Prim.sphere_m(frog, 0.42, Vector3(sx * 0.85, 0.42, -0.25),
			stone)
		leg.scale = Vector3(0.7, 0.75, 1.25)
	var mouth := Prim.torus_m(frog, 0.34, 0.44, Vector3(0, 0.92, 0.78),
		Prim.gloss_mat(Color(0.4, 0.95, 0.82), 0.3, 0.0, 0.8))
	mouth.scale = Vector3(1.25, 0.5, 0.4)
	Prim.sphere_m(frog, 0.34, Vector3(0, 1.78, -0.1),
		Prim.tex_mat("foliage", Color(0.34, 0.78, 0.5), Vector2(1.6, 1.2))) \
		.scale.y = 0.5

static func _sunken_temple(world: Node3D) -> void:
	var center := Vector3(46, 0, -32)
	# Plataforma de pedra musgosa meio afundada na agua negra.
	var flood := Prim.cylinder_m(world, 16.5, 17.5, 0.16,
		center + Vector3(0, 0.08, 0), _black_water_mat())
	flood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.cylinder_m(world, 14.5, 15.5, 0.5, center + Vector3(0, 0.25, 0),
		Prim.tex_mat("cobble", Color(0.6, 0.72, 0.66), Vector2(7, 7)))
	Prim.torus_m(world, 9.6, 10.0, center + Vector3(0, 0.56, 0),
		Prim.gloss_mat(Color(0.45, 0.95, 0.85), 0.3, 0.2, 0.85))
	# Degraus afundados com topo dourado-esverdeado e porta escura.
	var steps := 5
	for i in range(steps):
		var size := 14.0 - i * 2.3
		var block := Prim.box_m(world, Vector3(size, 1.4, size),
			center + Vector3(0, 0.85 + i * 1.32, -3.0),
			_stone_mat(Color(0.66, 0.76, 0.68).darkened(i * 0.03)))
		block.rotation.y = deg_to_rad(1.6 if i % 2 == 0 else -1.2)
	Prim.sphere_m(world, 1.25, center + Vector3(0, 7.9, -3.0),
		Prim.gloss_mat(Color(0.55, 0.95, 0.8), 0.22, 0.1, 1.1, 0.95)) \
		.scale.y = 0.85
	Prim.sphere(world, 0.34, center + Vector3(0, 9.15, -3.0),
		Color(0.75, 1, 0.88), 1.5)
	Prim.box(world, Vector3(2.4, 3.1, 0.5), center + Vector3(0, 1.95, 4.35),
		Color(0.06, 0.1, 0.12))
	for sx in [-1.5, 1.5]:
		Prim.box_m(world, Vector3(0.6, 3.7, 0.7),
			center + Vector3(sx, 2.2, 4.35), _stone_mat())
		Prim.box(world, Vector3(0.14, 2.6, 0.07),
			center + Vector3(sx, 2.2, 4.74), Color(0.45, 0.95, 0.85), 1.0)
	Prim.box_m(world, Vector3(3.8, 0.6, 0.75), center + Vector3(0, 4.3, 4.35),
		_stone_mat())
	Prim.static_box(world, Vector3(14.5, 7.5, 14.5),
		center + Vector3(0, 3.6, -3.0), Color(0, 0, 0, 0))
	# Pilares tortos, estatuas de sapo e runas luminosas.
	for spec in [[Vector3(-9.5, 0, 6), 5.2, 5.0], [Vector3(9.5, 0, 6), 4.2, -7.0],
			[Vector3(-11, 0, -6), 3.4, 9.0], [Vector3(11, 0, -7), 5.8, -4.0]]:
		var pos: Vector3 = center + spec[0]
		var h: float = spec[1]
		var pillar := Prim.cylinder_m(world, 0.55, 0.72, h,
			pos + Vector3(0, h / 2, 0), _stone_mat())
		pillar.rotation.z = deg_to_rad(spec[2])
		Prim.box_m(world, Vector3(1.5, 0.4, 1.5), pos + Vector3(0, h + 0.2, 0),
			_stone_mat())
		Prim.box(world, Vector3(0.14, h * 0.6, 0.07),
			pos + Vector3(0, h * 0.5, 0.68), Color(0.45, 0.95, 0.85), 1.0)
		Prim.static_box(world, Vector3(1.3, h, 1.3), pos + Vector3(0, h / 2, 0),
			Color(0, 0, 0, 0))
	_frog_statue(world, center + Vector3(-6.5, 0.4, 9.5), 1.15)
	_frog_statue(world, center + Vector3(6.5, 0.4, 9.5), 1.15)
	Prim.ambient_particles(world, "EspiritosTemplo", center + Vector3(0, 2.4, 2),
		Vector3(9, 1.6, 9), Color(0.62, 0.98, 0.92, 0.85),
		30, 3.0, Vector3(0.3, 0.45, 0), Vector3.ZERO, 0.06, true, 30.0)
	_sign(world, center + Vector3(-7, 0, 13), "Templo Afundado")
	_lantern(world, center + Vector3(-5, 0, 11), Color(0.65, 1, 0.88))
	_lantern(world, center + Vector3(5, 0, 11), Color(0.65, 1, 0.88))

static func _poison_pools(world: Node3D) -> void:
	for spec in POISON_POOLS:
		var pos: Vector3 = spec[0]
		var radius: float = spec[1]
		var pool := Node3D.new()
		pool.position = pos
		world.add_child(pool)
		var disc := Prim.cylinder_m(pool, radius, radius + 0.4, 0.14,
			Vector3(0, 0.07, 0),
			Prim.gloss_mat(Color(0.42, 0.92, 0.34), 0.16, 0.0, 0.75, 0.92))
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var inner := Prim.cylinder_m(pool, radius * 0.62, radius * 0.62, 0.16,
			Vector3(0, 0.1, 0),
			Prim.gloss_mat(Color(0.62, 1, 0.42), 0.14, 0.0, 1.0, 0.9))
		inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Anel de aviso bem visivel: o jogador aprende a evitar.
		var ring := Prim.torus_m(pool, radius + 0.15, radius + 0.5,
			Vector3(0, 0.16, 0),
			Prim.gloss_mat(Color(0.85, 1, 0.4), 0.3, 0.0, 1.1))
		ring.rotation.x = deg_to_rad(90)
		ring.scale = Vector3(1, 1, 0.24)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(pos.x * 10.0 + pos.z)
		for i in range(9):
			var angle := rng.randf_range(0, TAU)
			var dist := rng.randf_range(0.4, radius - 0.7)
			Prim.sphere(pool, rng.randf_range(0.16, 0.42),
				Vector3(sin(angle) * dist, 0.22, cos(angle) * dist),
				Color(0.7, 1, 0.5), 1.1, 0.92)
		Prim.ambient_particles(pool, "BolhasVeneno", Vector3(0, 0.5, 0),
			Vector3(radius * 0.8, 0.5, radius * 0.8),
			Color(0.62, 1, 0.48, 0.9), 20, 1.6,
			Vector3(0.15, 0.85, 0), Vector3.ZERO, 0.07, true, 24.0)
		Prim.label3d(pool, "☠", Vector3(0, 2.1, 0), Color(0.78, 1, 0.5), 72)
	_sign(world, Vector3(-5.5, 0, -42), "☠ Poços de Veneno")
	_sign(world, Vector3(24.5, 0, -34), "☠ Veneno: antídoto ajuda")
	_lantern(world, Vector3(-6, 0, -52), Color(0.72, 1, 0.55))

static func _guardian_arena(world: Node3D) -> void:
	var center := Vector3(8, 0, -62)
	Prim.cylinder_m(world, 13.5, 14.5, 0.34, center + Vector3(0, 0.17, 0),
		Prim.tex_mat("cobble", Color(0.58, 0.72, 0.66), Vector2(7, 7)))
	Prim.torus_m(world, 10.6, 11.0, center + Vector3(0, 0.42, 0),
		Prim.gloss_mat(Color(0.55, 0.95, 0.8), 0.25, 0.3, 0.95))
	Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.4, 0),
		Prim.gloss_mat(Color(0.72, 0.55, 1), 0.25, 0.3, 0.9))
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 13.2, 0, cos(angle) * 13.2)
		if i % 2 == 0:
			_glow_mushroom(world, pos, 1.5 + (i % 3) * 0.3,
				Color(0.72, 0.55, 1) if i % 4 == 0 else Color(0.5, 0.98, 0.85))
		else:
			_frog_statue(world, pos, 0.95)
	for sx in [-5.5, 5.5]:
		var pole_pos := center + Vector3(sx, 0, 13.5)
		Prim.cylinder(world, 0.07, 0.09, 5.2, pole_pos + Vector3(0, 2.6, 0),
			Color(0.4, 0.32, 0.28))
		Prim.box_m(world, Vector3(1.35, 2.3, 0.1),
			pole_pos + Vector3(0, 3.7, 0),
			Prim.tex_mat("cloth", Color(0.42, 0.34, 0.72), Vector2(1.4, 2.2)))
		Prim.sphere(world, 0.34,
			pole_pos + Vector3(0, 4.0, 0.12), Color(0.62, 1, 0.8), 1.1) \
			.scale = Vector3(1, 1, 0.3)
		Prim.sphere(world, 0.2, pole_pos + Vector3(0, 5.45, 0),
			Color(0.85, 0.7, 1), 1.2)
		var brazier := center + Vector3(sx * 0.72, 0, 15.5)
		Prim.cylinder_m(world, 0.34, 0.2, 1.0, brazier + Vector3(0, 0.5, 0),
			Prim.gloss_mat(Color(0.4, 0.44, 0.48), 0.35, 0.6))
		Prim.cone_m(world, 0.34, 0.8, brazier + Vector3(0, 1.32, 0),
			Prim.gloss_mat(Color(0.55, 1, 0.62), 0.3, 0.0, 1.7))
		Prim.ambient_particles(world, "ChamasVerdesArena",
			brazier + Vector3(0, 1.6, 0), Vector3(0.3, 0.35, 0.3),
			Color(0.62, 1, 0.72, 0.95), 12, 1.0,
			Vector3(0.3, 0.9, 0), Vector3.ZERO, 0.05)
	_sign(world, center + Vector3(-7.5, 0, 16.5), "Arena da Guardiã")

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	# Portal do brejo: arco de arvores mortas retorcidas + anel luminoso.
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.9, 4.5, 0.42, Vector3(0, 0.21, 0), _stone_mat())
	for sx in [-2.0, 2.0]:
		var trunk := Prim.cylinder_m(portal, 0.3, 0.52, 5.9,
			Vector3(sx, 2.95, 0),
			Prim.tex_mat("bark", Color(0.44, 0.4, 0.42), Vector2(1.2, 2.4)))
		trunk.rotation.z = deg_to_rad(-sx * 5.0)
		Prim.box(portal, Vector3(0.16, 3.6, 0.07), Vector3(sx, 2.9, 0.5),
			color, 1.15)
		var branch := Prim.cylinder_m(portal, 0.06, 0.14, 2.0,
			Vector3(sx * 1.35, 5.6, 0),
			Prim.tex_mat("bark", Color(0.44, 0.4, 0.42), Vector2(1, 2)))
		branch.rotation.z = deg_to_rad(sx * 48.0)
		Prim.sphere(portal, 0.2, Vector3(sx * 2.05, 6.35, 0), color, 1.3)
	var arch := Prim.torus_m(portal, 1.85, 2.2, Vector3(0, 5.55, 0),
		Prim.tex_mat("bark", Color(0.48, 0.44, 0.46), Vector2(2, 1)))
	arch.scale = Vector3(1, 0.55, 0.5)
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0), color, 1.35)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0), color, 1.05, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalPantano", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.45, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 0.95
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 7.45, 0),
		Color(0.88, 1, 0.9), 46)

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
		Prim.tex_mat("cloth", Color(0.72, 0.58, 0.36), Vector2(3, 0.7))) \
		.rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.24)
	Prim.sphere(npc, 0.34, Vector3(0, 1.88, 0), Color(0.92, 0.72, 0.56))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.02, -0.05), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.88, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.87, 0.345),
			Color(0.24, 0.42, 0.3), 0.45)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.92, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.76, 0.27),
			Color(1, 0.58, 0.55), 0.0, 0.6)
		blush.scale = Vector3(1.1, 0.55, 0.4)
	match style:
		"guia":
			# Capuz verde-musgo + cajado com lampiao de vaga-lumes.
			var hood := Prim.cone_m(npc, 0.48, 0.85, Vector3(0, 2.3, -0.06),
				Prim.tex_mat("cloth", Color(0.3, 0.68, 0.5), Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-7)
			Prim.sphere(npc, 0.1, Vector3(0, 2.24, 0.38),
				Color(0.62, 1, 0.82), 1.2)
			Prim.cylinder_m(npc, 0.032, 0.04, 1.65, Vector3(0.48, 0.95, 0.14),
				Prim.tex_mat("bark", Color(0.52, 0.42, 0.3), Vector2(1, 2)))
			Prim.sphere(npc, 0.17, Vector3(0.48, 1.92, 0.14),
				Color(1, 0.82, 0.45), 1.6, 0.92)
			Prim.cone(npc, 0.22, 0.2, Vector3(0.48, 2.16, 0.14),
				Color(0.3, 0.55, 0.48))
		"ferreiro":
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.62, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.05, 0.34),
				Prim.tex_mat("leather", Color(0.46, 0.38, 0.28), Vector2(1.4, 1.6)))
			var band := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.36, 0.66, 0.52), Vector2(3, 0.8)))
			band.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.48, 1.0, 0.18),
				Color(0.52, 0.4, 0.28)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.6, 1.44, 0.18),
				Color(0.55, 0.6, 0.66))
		"mercadora":
			var veil := Prim.cone_m(npc, 0.47, 0.85, Vector3(0, 2.28, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.24, 0.36),
				Color(0.62, 1, 0.78), 1.2)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.48, 0.92, 0.12),
				Prim.tex_mat("leather", Color(0.56, 0.44, 0.3), Vector2(1.4, 1.4)))
			Prim.cone_m(npc, 0.13, 0.34, Vector3(-0.48, 1.3, 0.12),
				Prim.gloss_mat(Color(0.62, 1, 0.7), 0.18, 0.0, 1.1))
		"bruxa":
			# Chapeu pontudo roxo, cabelo prateado e colher do caldeirao.
			var hat := Prim.cone_m(npc, 0.42, 1.05, Vector3(0.06, 2.62, -0.04),
				Prim.tex_mat("cloth", Color(0.5, 0.38, 0.82), Vector2(2, 1.4)))
			hat.rotation.z = deg_to_rad(-10)
			var brim := Prim.cylinder_m(npc, 0.56, 0.6, 0.08,
				Vector3(0, 2.18, 0),
				Prim.tex_mat("cloth", Color(0.44, 0.33, 0.72), Vector2(2, 0.8)))
			brim.rotation.z = deg_to_rad(-4)
			Prim.sphere(npc, 0.09, Vector3(0.2, 3.12, -0.04),
				Color(0.85, 0.7, 1), 1.2)
			for sx in [-1.0, 1.0]:
				var lock := Prim.capsule_m(npc, 0.13, 0.85,
					Vector3(sx * 0.34, 1.62, 0.08),
					Prim.tex_mat("fur", Color(0.88, 0.88, 0.92), Vector2(1.4, 1.6)))
				lock.rotation.z = deg_to_rad(sx * 8)
			Prim.cylinder_m(npc, 0.032, 0.04, 1.5, Vector3(0.5, 0.95, 0.16),
				Prim.tex_mat("bark", Color(0.5, 0.4, 0.3), Vector2(1, 2)))
			Prim.sphere(npc, 0.14, Vector3(0.5, 1.82, 0.16),
				Color(0.62, 1, 0.7), 1.3).scale = Vector3(1, 0.6, 1)
	Prim.label3d(npc, npc_name, Vector3(0, 2.95, 0), Color(0.9, 1, 0.92), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.45, 0), Color(0.75, 1, 0.85), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["lira"], "Lira, Guia das Palafitas",
		Color(0.28, 0.66, 0.54), Color(0.18, 0.12, 0.1), "🧭", "guia")
	_chibi(world, NPCS["bento"], "Bento, Ferreiro do Brejo",
		Color(0.52, 0.44, 0.34), Color(0.3, 0.22, 0.16), "🔨", "ferreiro")
	_chibi(world, NPCS["nina"], "Nina, a Mercadora",
		Color(0.62, 0.48, 0.88), Color(0.22, 0.14, 0.12), "🪙", "mercadora")
	_chibi(world, NPCS["cica"], "Vó Ciça, a Bruxa do Brejo",
		Color(0.46, 0.36, 0.74), Color(0.88, 0.88, 0.92), "🧪", "bruxa")

static func _ambience(world: Node3D) -> void:
	# Bancos de neblina baixos e translucidos (legivel, nao esconde
	# o caminho) + vagalumes/esporos por zona.
	for center in [Vector3(0, 1.4, 56), Vector3(-42, 1.6, 16),
			Vector3(44, 1.5, 26), Vector3(-48, 1.6, -28),
			Vector3(46, 1.7, -32), Vector3(8, 1.8, -62),
			Vector3(-12, 1.5, -48), Vector3(0, 1.4, 2)]:
		for i in range(3):
			var fog := Prim.sphere(world, 6.5 - i * 1.4,
				center + Vector3((i - 1) * 5.5, i * 0.5, (i % 2) * 4.0 - 2.0),
				Color(0.78, 0.92, 0.9), 0.0, 0.09)
			fog.scale = Vector3(1.5, 0.32, 1.0)
			fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Prim.ambient_particles(world, "VagalumesPantano", center,
			Vector3(11, 1.5, 11), Color(0.72, 1, 0.78, 0.95),
			24, 3.4, Vector3(0.4, 0.3, 0.15), Vector3.ZERO, 0.055,
			true, 32.0)
	# Lampioes ao longo da passarela principal.
	for lz in [38.0, 24.0, 10.0, -10.0, -24.0, -38.0]:
		for sx in [-3.2, 3.2]:
			_lantern(world, Vector3(sx, 0, lz), Color(0.85, 1, 0.72))
