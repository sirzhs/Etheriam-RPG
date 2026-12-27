class_name Floor3Builder
extends RefCounted
## Andar 3 — Montanhas de Drakmor (v0.10.0): picos nevados, acampamento
## de mineracao, rio gelado com ponte, abismo com ponte, ruinas do
## dragao, entrada da caverna de cristal e Pico do Guardiao. Zonas
## organizadas, placas/cercas/lampioes, arte original, Compatibility.
## Deslocado em +1000 no X; andar inativo fica invisivel e sem processo
## (so o andar atual simula — orcamento de desempenho no celular).

const OFFSET := Vector3(1000, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const PORTAL4_POS := Vector3(34, 0, -78)  # v0.11.0: p/ Deserto de Sahr
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 92.0
const ZONES := {
	"acampamento_mina": Vector3(0, 0, 56), "encosta": Vector3(-34, 0, 16),
	"mina": Vector3(54, 0, 34), "rio_gelado": Vector3(44, 0, -6),
	"caverna_cristal": Vector3(-58, 0, -30),
	"ruinas_dragao": Vector3(-30, 0, -62),
	"pico_guardiao": Vector3(34, 0, -58), "portal3": PORTAL_POS,
	"portal4": PORTAL4_POS,
}
const NPCS := {
	"dalia": NPC_POS, "borin": Vector3(-7.5, 0, 52),
	"sanna": Vector3(8.5, 0, 62),
}

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "MontanhasDeDrakmor"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_peaks_and_pines(world)
	_river_and_chasm(world)
	_camp(world)
	_mine(world)
	_crystal_cave(world)
	_dragon_ruins(world)
	_guardian_peak(world)
	_portal(world)
	_portal4(world)
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 1044.0,
		"portal4_pos": PORTAL4_POS + OFFSET,
		"portals": [{"id": "portal_f3_retorno", "pos": PORTAL_POS + OFFSET,
			"rotulo": "Portal — Floresta"},
			{"id": "portal_f3_f4", "pos": PORTAL4_POS + OFFSET,
			"rotulo": "Portal — Sahr"}],
		"root": world}

static func _snow_mat() -> Material:
	# Reboco claro tingido de azul-gelo (a textura de grama e verde e
	# tingir nao basta — neve precisa de base clara).
	return Prim.tex_mat("plaster", Color(0.94, 0.99, 1.1), Vector2(40, 40))

static func _ground(world: Node3D) -> void:
	var ground := Prim.quad_m(world, Vector2(MAP_HALF * 2, MAP_HALF * 2),
		Vector3(0, 0, 0), _snow_mat())
	ground.rotation.x = deg_to_rad(-90)
	# Manchas de rocha/terra aparecendo na neve (variacao organizada).
	var rng := RandomNumberGenerator.new()
	rng.seed = 3311
	for i in range(26):
		var patch := Prim.cylinder_m(world, rng.randf_range(2.2, 5.0),
			rng.randf_range(2.6, 5.6), 0.05,
			Vector3(rng.randf_range(-84, 84), 0.025, rng.randf_range(-84, 84)),
			Prim.tex_mat("rock", Color(0.62, 0.68, 0.8), Vector2(2.5, 2.5)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Caminhos de pedra ligando as zonas (legivel na neve).
	for spec in [[Vector3(0, 0.03, 18), Vector2(5.5, 112)],
			[Vector3(-24, 0.03, -30), Vector2(52, 5)],
			[Vector3(24, 0.03, -6), Vector2(52, 5)],
			[Vector3(-15, 0.03, -46), Vector2(5, 40)],
			[Vector3(17, 0.03, -34), Vector2(5, 52)],
			[Vector3(28, 0.03, 40), Vector2(58, 5)],
			[Vector3(0, 0.03, 56), Vector2(34, 18)]]:
		var path := Prim.quad_m(world, spec[1], spec[0],
			Prim.tex_mat("cobble", Color(0.98, 1.03, 1.14), Vector2(3, 12)))
		path.rotation.x = deg_to_rad(-90)
	Prim.static_box(world, Vector3(MAP_HALF * 2, 0.4, MAP_HALF * 2),
		Vector3(0, -0.21, 0), Color(0, 0, 0, 0))
	# Cristais de gelo espalhados (guia visual + brilho do inverno).
	for i in range(40):
		var pos := Vector3(rng.randf_range(-86, 86), 0.22,
			rng.randf_range(-86, 86))
		var crystal := Prim.cone_m(world, rng.randf_range(0.16, 0.34),
			rng.randf_range(0.5, 1.1), pos,
			Prim.gloss_mat([Color(0.55, 0.85, 1), Color(0.75, 0.95, 1),
				Color(0.65, 0.75, 1)][i % 3], 0.15, 0.0, 0.8, 0.92))
		crystal.rotation.z = deg_to_rad(rng.randf_range(-15, 15))

static func _peak(world: Node3D, pos: Vector3, radius: float,
		height: float, tint: Color) -> void:
	var mountain := Prim.cone_m(world, radius, height,
		pos + Vector3(0, height / 2 - 1.0, 0),
		Prim.tex_mat("mountain", tint, Vector2(3, 2)))
	mountain.rotation.y = pos.x * 0.37 + pos.z * 0.21
	# Capuz de neve no topo.
	var cap_h := height * 0.34
	Prim.cone_m(world, radius * 0.36, cap_h,
		pos + Vector3(0, height - cap_h / 2 - 0.9, 0),
		Prim.tex_mat("plaster", Color(0.97, 1.01, 1.12), Vector2(2, 1.4)))

static func _pine(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	world.add_child(tree)
	Prim.cylinder_m(tree, 0.16, 0.3, 1.6, Vector3(0, 0.8, 0),
		Prim.tex_mat("bark", Color(0.55, 0.42, 0.32), Vector2(1.2, 2)))
	var leaf := Prim.tex_mat("foliage", Color(0.16, 0.52, 0.5), Vector2(2.4, 1.8))
	var snow := Prim.tex_mat("plaster", Color(0.97, 1.01, 1.12), Vector2(2, 1.2))
	for i in range(3):
		var r := 1.55 - i * 0.42
		var y := 1.7 + i * 1.05
		Prim.cone_m(tree, r, 1.7, Vector3(0, y, 0), leaf)
		var cap := Prim.cone_m(tree, r * 0.82, 0.55,
			Vector3(0, y + 0.52, 0), snow)
		cap.scale.y = 0.7
	Prim.sphere(tree, 0.1, Vector3(0, 4.35, 0), Color(0.75, 0.92, 1), 0.8)
	Prim.soft_disc(tree, 1.5, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(tree, Vector3(0.7, 1.8, 0.7), Vector3(0, 0.9, 0),
		Color(0, 0, 0, 0))

static func _peaks_and_pines(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210
	# Anel de picos nevados = limite natural do mapa.
	for i in range(30):
		var angle := TAU * float(i) / 30.0
		var pos := Vector3(sin(angle) * 106.0, 0, cos(angle) * 106.0)
		_peak(world, pos, rng.randf_range(12.0, 18.0),
			rng.randf_range(20.0, 34.0), Color(0.5, 0.62, 0.85))
	# Picos internos nos cantos (sem fechar os caminhos).
	for spec in [[Vector3(-76, 0, 62), 13.0, 22.0],
			[Vector3(78, 0, 66), 14.0, 24.0], [Vector3(-80, 0, -72), 15.0, 26.0],
			[Vector3(80, 0, -76), 15.0, 28.0], [Vector3(-72, 0, 6), 10.0, 17.0],
			[Vector3(74, 0, -34), 11.0, 19.0]]:
		_peak(world, spec[0], spec[1], spec[2], Color(0.55, 0.66, 0.88))
	# Pinheiros nevados por zona, longe de caminhos/acampamento/arena.
	var placed := 0
	var guard := 0
	while placed < 78 and guard < 700:
		guard += 1
		var pos := Vector3(rng.randf_range(-86, 86), 0,
			rng.randf_range(-86, 86))
		if absf(pos.x) < 6.5 or absf(pos.z + 30.0) < 5.5 \
				or absf(pos.z + 6.0) < 5.5 and pos.x > 0.0 \
				or pos.distance_to(Vector3(0, 0, 56)) < 19.0 \
				or pos.distance_to(Vector3(34, 0, -58)) < 17.0 \
				or pos.distance_to(Vector3(-30, 0, -62)) < 15.0 \
				or pos.distance_to(Vector3(-58, 0, -30)) < 13.0 \
				or pos.distance_to(Vector3(54, 0, 34)) < 13.0 \
				or absf(pos.x - 44.0) < 8.0:
			continue
		_pine(world, pos, rng.randf_range(0.85, 1.5))
		placed += 1
	# Rochas e espinhos de pedra nas encostas.
	for i in range(34):
		var pos := Vector3(rng.randf_range(-86, 86), 0.3,
			rng.randf_range(-86, 86))
		var rock := Prim.sphere_m(world, rng.randf_range(0.5, 1.3), pos,
			Prim.tex_mat("rock", Color(0.66, 0.72, 0.86), Vector2(1.6, 1.6)))
		rock.scale.y = 0.72
		var snow_top := Prim.sphere(world, rng.randf_range(0.35, 0.8),
			pos + Vector3(0, 0.42, 0), Color(0.97, 0.99, 1.05))
		snow_top.scale.y = 0.4

static func _bridge(world: Node3D, center: Vector3, along_x: bool,
		length: float) -> void:
	var bridge := Node3D.new()
	bridge.position = center
	if not along_x:
		bridge.rotation.y = deg_to_rad(90)
	world.add_child(bridge)
	var planks := int(length / 1.7)
	for i in range(planks):
		var x := -length / 2.0 + 0.85 + i * 1.7
		var arc := 0.34 * (1.0 - pow(x / (length / 2.0), 2.0))
		Prim.box_m(bridge, Vector3(1.62, 0.18, 4.4), Vector3(x, 0.24 + arc, 0),
			Prim.tex_mat("wood_planks", Color(0.88, 0.7, 0.5), Vector2(1.4, 2)))
	for sz in [-2.05, 2.05]:
		Prim.box(bridge, Vector3(length, 0.14, 0.14),
			Vector3(0, 1.12, sz), Color(0.5, 0.36, 0.2))
		for i in range(6):
			var x := -length / 2.0 + i * (length / 5.0)
			Prim.cylinder(bridge, 0.06, 0.06, 0.95,
				Vector3(x, 0.66, sz), Color(0.5, 0.36, 0.2))
		# Neve sobre o corrimao.
		Prim.box(bridge, Vector3(length, 0.07, 0.2),
			Vector3(0, 1.22, sz), Color(0.97, 0.99, 1.05))
	for sx in [-length / 2.0 + 0.6, length / 2.0 - 0.6]:
		for sz in [-2.05, 2.05]:
			_lantern(bridge, Vector3(sx, 0, sz), Color(1, 0.78, 0.42))

static func _river_and_chasm(world: Node3D) -> void:
	# Rio gelado a leste (x=44): agua palida + placas de gelo.
	var water := Prim.quad_m(world, Vector2(11, 182), Vector3(44, 0.05, 0),
		Prim.tex_mat("water", Color(0.72, 0.92, 1.05), Vector2(2, 30),
			0.12, 0.92, 0.18))
	water.rotation.x = deg_to_rad(-90)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5150
	for i in range(30):
		var ice := Prim.cylinder_m(world, rng.randf_range(1.0, 2.4),
			rng.randf_range(1.2, 2.7), 0.09,
			Vector3(44 + rng.randf_range(-3.6, 3.6), 0.09,
				rng.randf_range(-86, 86)),
			Prim.gloss_mat(Color(0.88, 0.96, 1.05), 0.16, 0.0, 0.25, 0.94))
		ice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bridge(world, Vector3(44, 0, -6), true, 15.0)
	_sign(world, Vector3(35.5, 0, -1.5), "Ponte do Rio Gelado →")
	# Margens do rio: cerca natural de pedras + parede invisivel fora
	# da ponte (o jogador nao atravessa nadando no gelo).
	for seg in [[Vector3(38.2, 0.8, -50), Vector3(1.2, 1.6, 76)],
			[Vector3(38.2, 0.8, 42), Vector3(1.2, 1.6, 84)],
			[Vector3(49.8, 0.8, -50), Vector3(1.2, 1.6, 76)],
			[Vector3(49.8, 0.8, 42), Vector3(1.2, 1.6, 84)]]:
		Prim.static_box(world, seg[1], seg[0], Color(0, 0, 0, 0))
	# Abismo a oeste da caverna: fenda escura com ponte de madeira.
	var chasm := Prim.quad_m(world, Vector2(9, 74), Vector3(-42, 0.04, -30),
		Prim.tex_mat("rock", Color(0.16, 0.2, 0.34), Vector2(2, 16)))
	chasm.rotation.x = deg_to_rad(-90)
	for i in range(16):
		var spike := Prim.cone_m(world, rng.randf_range(0.3, 0.6),
			rng.randf_range(0.8, 1.8),
			Vector3(-42 + rng.randf_range(-3.4, 3.4), 0.3,
				-30 + rng.randf_range(-34, 34)),
			Prim.gloss_mat(Color(0.5, 0.8, 1), 0.18, 0.0, 0.6, 0.92))
		spike.rotation.z = deg_to_rad(rng.randf_range(-18, 18))
	_bridge(world, Vector3(-42, 0, -30), true, 13.0)
	_sign(world, Vector3(-33.5, 0, -25.5), "← Ponte do Abismo")
	for seg in [[Vector3(-36.8, 0.8, -52), Vector3(1.2, 1.6, 30)],
			[Vector3(-36.8, 0.8, -8), Vector3(1.2, 1.6, 30)],
			[Vector3(-47.2, 0.8, -52), Vector3(1.2, 1.6, 30)],
			[Vector3(-47.2, 0.8, -8), Vector3(1.2, 1.6, 30)]]:
		Prim.static_box(world, seg[1], seg[0], Color(0, 0, 0, 0))

static func _lantern(parent: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder(parent, 0.06, 0.08, 2.6, pos + Vector3(0, 1.3, 0),
		Color(0.32, 0.26, 0.3))
	Prim.sphere(parent, 0.24, pos + Vector3(0, 2.72, 0), color, 1.5)
	Prim.cone(parent, 0.38, 0.32, pos + Vector3(0, 3.02, 0),
		Color(0.4, 0.34, 0.48))
	Prim.sphere(parent, 0.2, pos + Vector3(0, 3.18, 0),
		Color(0.97, 0.99, 1.05)).scale.y = 0.45

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.45, 0.32, 0.18))
	Prim.box_m(world, Vector3(2.7, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		Prim.tex_mat("wood_planks", Color(0.95, 0.8, 0.58), Vector2(2, 1)))
	Prim.box(world, Vector3(2.7, 0.09, 0.18), pos + Vector3(0, 2.07, 0),
		Color(0.97, 0.99, 1.05))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.24, 0.16, 0.08), 38)

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.6)
	var mat := Prim.tex_mat("wood_planks", Color(0.88, 0.76, 0.6), Vector2(2, 0.6))
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.13, 0.95, 0.13), pos + Vector3(0, 0.47, 0), mat)
		Prim.box(world, Vector3(0.2, 0.08, 0.2), pos + Vector3(0, 0.98, 0),
			Color(0.97, 0.99, 1.05))
	for hy in [0.7, 0.36]:
		var rail := Prim.box_m(world, Vector3(length, 0.11, 0.08),
			(from + to) / 2.0 + Vector3(0, hy, 0), mat)
		rail.rotation.y = -atan2(dir.z, dir.x)

static func _cabin(world: Node3D, pos: Vector3, rot_y: float,
		roof_color: Color) -> void:
	var cabin := Node3D.new()
	cabin.position = pos
	cabin.rotation.y = rot_y
	world.add_child(cabin)
	var logs := Prim.tex_mat("wood_planks", Color(0.72, 0.52, 0.36), Vector2(2.4, 1.6))
	Prim.box_m(cabin, Vector3(4.6, 2.5, 3.8), Vector3(0, 1.25, 0), logs)
	for i in range(4):
		Prim.box_m(cabin, Vector3(4.75, 0.16, 3.95),
			Vector3(0, 0.45 + i * 0.6, 0),
			Prim.tex_mat("bark", Color(0.6, 0.45, 0.32), Vector2(3, 0.5)))
	var roof := Prim.prism_m(cabin, Vector3(5.4, 1.7, 4.6),
		Vector3(0, 3.35, 0),
		Prim.tex_mat("roof_tiles", roof_color, Vector2(3.4, 2)))
	roof.rotation.y = deg_to_rad(90)
	var snow_roof := Prim.prism_m(cabin, Vector3(5.5, 0.55, 4.7),
		Vector3(0, 4.22, 0), _snow_mat())
	snow_roof.rotation.y = deg_to_rad(90)
	Prim.box_m(cabin, Vector3(1.0, 1.9, 0.14), Vector3(-0.9, 0.95, 1.95),
		Prim.tex_mat("wood_planks", Color(0.5, 0.36, 0.22), Vector2(0.8, 1.4)))
	Prim.sphere(cabin, 0.07, Vector3(-0.55, 0.95, 2.05),
		Color(0.95, 0.78, 0.3), 0.5)
	for wx in [0.9, -1.9]:
		Prim.box_m(cabin, Vector3(0.78, 0.78, 0.12), Vector3(wx, 1.55, 1.95),
			Prim.gloss_mat(Color(1, 0.82, 0.45), 0.25, 0.0, 1.15))
		Prim.box(cabin, Vector3(0.86, 0.1, 0.16), Vector3(wx, 1.98, 1.95),
			Color(0.97, 0.99, 1.05))
	# Chamine com fumaca leve.
	Prim.box_m(cabin, Vector3(0.55, 1.3, 0.55), Vector3(1.5, 3.9, -0.7),
		Prim.tex_mat("stone", Color(0.8, 0.82, 0.9), Vector2(1, 1.4)))
	Prim.ambient_particles(cabin, "FumacaCabana", Vector3(1.5, 4.8, -0.7),
		Vector3(0.22, 0.3, 0.22), Color(0.92, 0.95, 1, 0.5),
		14, 2.6, Vector3(0.35, 0.85, 0.1), Vector3(0.12, 0.25, 0), 0.14)
	Prim.soft_disc(cabin, 3.1, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(cabin, Vector3(4.8, 2.6, 4.0), Vector3(0, 1.3, 0),
		Color(0, 0, 0, 0))

static func _camp(world: Node3D) -> void:
	_cabin(world, Vector3(-10, 0, 50), deg_to_rad(12), Color(0.55, 0.3, 0.32))
	_cabin(world, Vector3(11, 0, 52), deg_to_rad(-14), Color(0.25, 0.45, 0.6))
	_cabin(world, Vector3(-11, 0, 64), deg_to_rad(160), Color(0.4, 0.35, 0.62))
	# Forja do Borin: fornalha acesa, bigorna, barris e pilha de minerio.
	var forge := Node3D.new()
	forge.position = Vector3(-7.5, 0, 47.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.2, 1.7, 1.6), Vector3(0, 0.85, 0),
		Prim.tex_mat("stone", Color(0.72, 0.72, 0.8), Vector2(1.6, 1.2)))
	Prim.box(forge, Vector3(1.1, 0.85, 0.2), Vector3(0, 0.7, 0.82),
		Color(1, 0.5, 0.16), 1.6)
	Prim.cone_m(forge, 0.4, 0.9, Vector3(0, 0.75, 0.86),
		Prim.gloss_mat(Color(1, 0.78, 0.3), 0.3, 0.0, 1.8))
	Prim.cylinder_m(forge, 0.3, 0.38, 1.8, Vector3(0.7, 2.4, -0.3),
		Prim.tex_mat("stone", Color(0.78, 0.78, 0.86), Vector2(1, 1.6)))
	Prim.ambient_particles(forge, "FagulhasForja", Vector3(0, 1.3, 0.8),
		Vector3(0.4, 0.4, 0.3), Color(1, 0.72, 0.35, 0.95),
		18, 1.1, Vector3(0, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.6, 1.6)
	forge_light.light_color = Color(1, 0.66, 0.36)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.15
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-5.6, 0.25, 50.6),
		Color(0.35, 0.38, 0.48))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-5.6, 0.62, 50.6),
		Color(0.58, 0.64, 0.74))
	# Banca da Sanna: balcao, toldo nevado e mercadorias.
	Prim.box_m(world, Vector3(2.6, 0.95, 0.95), Vector3(8.5, 0.48, 64.2),
		Prim.tex_mat("wood_planks", Color(0.92, 0.74, 0.52), Vector2(2, 1)))
	for i in range(5):
		Prim.box(world, Vector3(0.58, 0.1, 1.6),
			Vector3(7.35 + i * 0.58, 2.42, 64.2),
			Color(0.35, 0.6, 0.85) if i % 2 == 0 else Color(0.96, 0.97, 1.02))
	for sx in [-1.2, 1.2]:
		Prim.cylinder(world, 0.05, 0.05, 2.4, Vector3(8.5 + sx, 1.2, 64.2),
			Color(0.45, 0.3, 0.16))
	for spec in [[Vector3(7.9, 1.12, 64.1), Color(0.55, 0.85, 1)],
			[Vector3(8.5, 1.12, 64.2), Color(1, 0.72, 0.4)],
			[Vector3(9.1, 1.12, 64.1), Color(0.75, 0.65, 1)]]:
		Prim.cone_m(world, 0.17, 0.42, spec[0],
			Prim.gloss_mat(spec[1], 0.2, 0.0, 0.9))
	# Fogueira central do acampamento.
	var fire := Node3D.new()
	fire.position = Vector3(0, 0, 54)
	world.add_child(fire)
	for i in range(7):
		var stone := Prim.sphere(fire, 0.26,
			Vector3(sin(i * TAU / 7.0) * 0.95, 0.16, cos(i * TAU / 7.0) * 0.95),
			Color(0.58, 0.62, 0.72))
		stone.scale.y = 0.7
	for i in range(3):
		var log := Prim.cylinder_m(fire, 0.09, 0.11, 1.2, Vector3(0, 0.2, 0),
			Prim.tex_mat("bark", Color(0.66, 0.48, 0.34), Vector2(1, 2)))
		log.rotation.z = deg_to_rad(90)
		log.rotation.y = i * TAU / 3.0
	Prim.cone_m(fire, 0.46, 1.15, Vector3(0, 0.82, 0),
		Prim.gloss_mat(Color(1, 0.52, 0.18), 0.3, 0.0, 1.7))
	Prim.cone_m(fire, 0.28, 0.82, Vector3(0, 0.78, 0),
		Prim.gloss_mat(Color(1, 0.85, 0.4), 0.3, 0.0, 1.9))
	Prim.ambient_particles(fire, "Fagulhas", Vector3(0, 1.1, 0),
		Vector3(0.35, 0.4, 0.35), Color(1, 0.75, 0.4, 0.95),
		20, 1.1, Vector3(0.25, 0.95, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.9, 0)
	light.light_color = Color(1, 0.72, 0.42)
	light.omni_range = 14.0
	light.light_energy = 1.15
	fire.add_child(light)
	# Caixotes, barris, pilhas de minerio e trenó de carga.
	for spec in [[Vector3(6.4, 0.43, 57.5), 0.85], [Vector3(6.4, 1.2, 57.5), 0.7],
			[Vector3(-6.2, 0.43, 60), 0.85], [Vector3(12.5, 0.43, 58), 0.85]]:
		Prim.box_m(world, Vector3.ONE * spec[1], spec[0],
			Prim.tex_mat("wood_planks", Color(0.86, 0.68, 0.46), Vector2(1.4, 1.4)))
		Prim.box(world, Vector3(spec[1] * 1.02, 0.08, spec[1] * 1.02),
			spec[0] + Vector3(0, spec[1] / 2.0 + 0.03, 0),
			Color(0.97, 0.99, 1.05))
	for pos in [Vector3(-4.6, 0.48, 63.5), Vector3(13.4, 0.48, 59.5)]:
		Prim.cylinder_m(world, 0.42, 0.48, 0.95, pos,
			Prim.tex_mat("wood_planks", Color(0.88, 0.7, 0.5), Vector2(2, 1)))
	for i in range(6):
		Prim.cone_m(world, 0.22, 0.55,
			Vector3(-3.4 + (i % 3) * 0.55, 0.28, 49.6 + int(i / 3) * 0.55),
			Prim.gloss_mat(Color(0.45, 0.65, 1), 0.25, 0.45, 0.7))
	_fence(world, Vector3(-15, 0, 46), Vector3(-4, 0, 46))
	_fence(world, Vector3(4, 0, 46), Vector3(15, 0, 46))
	_fence(world, Vector3(-15, 0, 46), Vector3(-15, 0, 68))
	_fence(world, Vector3(15, 0, 46), Vector3(15, 0, 68))
	for pos in [Vector3(-4, 0, 48), Vector3(4, 0, 48), Vector3(-4, 0, 66),
			Vector3(4, 0, 66), Vector3(-13, 0, 56), Vector3(13, 0, 56)]:
		_lantern(world, pos, Color(1, 0.78, 0.42))
	_sign(world, Vector3(3.2, 0, 63), "Acampamento da Mina")
	_sign(world, Vector3(-3.4, 0, 42), "← Encostas · Caverna")
	_sign(world, Vector3(3.4, 0, 30), "Mina de Drakmor →")
	_sign(world, Vector3(-3.4, 0, -14), "← Ruínas do Dragão")
	_sign(world, Vector3(3.4, 0, -22), "Pico do Guardião →")

static func _mine(world: Node3D) -> void:
	# Boca da mina na encosta leste: moldura de madeira, tunel escuro,
	# trilhos com vagonete e pilhas de minerio.
	var mine := Node3D.new()
	mine.position = Vector3(58, 0, 34)
	mine.rotation.y = deg_to_rad(-90)
	world.add_child(mine)
	_peak(mine, Vector3(0, 0, -7), 10.0, 17.0, Color(0.52, 0.62, 0.84))
	Prim.box(mine, Vector3(4.4, 4.2, 0.5), Vector3(0, 2.1, -1.2),
		Color(0.05, 0.07, 0.14))
	for sx in [-2.3, 2.3]:
		Prim.box_m(mine, Vector3(0.55, 4.6, 0.7), Vector3(sx, 2.3, -0.9),
			Prim.tex_mat("wood_planks", Color(0.66, 0.48, 0.3), Vector2(1, 2.4)))
	Prim.box_m(mine, Vector3(5.6, 0.6, 0.8), Vector3(0, 4.7, -0.9),
		Prim.tex_mat("wood_planks", Color(0.72, 0.54, 0.34), Vector2(2.6, 0.8)))
	Prim.box(mine, Vector3(5.6, 0.14, 0.9), Vector3(0, 5.06, -0.9),
		Color(0.97, 0.99, 1.05))
	Prim.label3d(mine, "⛏ Mina de Drakmor", Vector3(0, 5.7, -0.4),
		Color(0.85, 0.92, 1), 46)
	for sx in [-0.55, 0.55]:
		Prim.box(mine, Vector3(0.1, 0.08, 9.0), Vector3(sx, 0.12, 3.4),
			Color(0.42, 0.46, 0.55))
	for i in range(7):
		Prim.box_m(mine, Vector3(1.7, 0.09, 0.34),
			Vector3(0, 0.06, 0.2 + i * 1.15),
			Prim.tex_mat("wood_planks", Color(0.7, 0.54, 0.36), Vector2(1.4, 0.5)))
	# Vagonete carregado de minerio azulado.
	var cart := Node3D.new()
	cart.position = Vector3(0, 0, 4.6)
	mine.add_child(cart)
	Prim.box_m(cart, Vector3(1.5, 0.85, 2.0), Vector3(0, 0.75, 0),
		Prim.tex_mat("wood_planks", Color(0.6, 0.44, 0.28), Vector2(1.6, 1)))
	for i in range(5):
		Prim.cone_m(cart, 0.24, 0.55,
			Vector3(-0.4 + (i % 3) * 0.4, 1.35, -0.5 + int(i / 3) * 0.8),
			Prim.gloss_mat(Color(0.45, 0.68, 1), 0.22, 0.5, 0.8))
	for wx in [-0.6, 0.6]:
		for wz in [-0.7, 0.7]:
			var wheel := Prim.cylinder(cart, 0.26, 0.26, 0.12,
				Vector3(wx, 0.26, wz), Color(0.3, 0.32, 0.4))
			wheel.rotation.z = deg_to_rad(90)
	_lantern(mine, Vector3(-3.2, 0, 1.5), Color(1, 0.78, 0.42))
	_lantern(mine, Vector3(3.2, 0, 1.5), Color(1, 0.78, 0.42))

static func _crystal_cluster(world: Node3D, pos: Vector3, scale_f: float,
		color: Color) -> void:
	var cluster := Node3D.new()
	cluster.position = pos
	cluster.scale = Vector3.ONE * scale_f
	world.add_child(cluster)
	var mat := Prim.gloss_mat(color, 0.14, 0.0, 1.05, 0.94)
	for spec in [[Vector3(0, 0.9, 0), 0.42, 1.9, 0.0],
			[Vector3(0.55, 0.6, 0.25), 0.3, 1.25, -16.0],
			[Vector3(-0.5, 0.5, -0.2), 0.26, 1.05, 14.0],
			[Vector3(0.15, 0.42, -0.5), 0.22, 0.85, 8.0]]:
		var crystal := Prim.cone_m(cluster, spec[1], spec[2], spec[0], mat)
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(cluster, 0.14, Vector3(0, 1.95, 0), color.lightened(0.3), 1.4)
	Prim.soft_disc(cluster, 0.95, Vector3(0, 0.04, 0), 0.18)

static func _crystal_cave(world: Node3D) -> void:
	# Entrada da caverna de cristal: paredao de rocha, boca escura com
	# brilho interno e cristais ciano/roxo em volta.
	var cave := Node3D.new()
	cave.position = Vector3(-62, 0, -30)
	cave.rotation.y = deg_to_rad(90)
	world.add_child(cave)
	_peak(cave, Vector3(0, 0, -8), 12.0, 21.0, Color(0.48, 0.58, 0.82))
	Prim.sphere_m(cave, 3.4, Vector3(0, 2.4, -2.2),
		Prim.tex_mat("rock", Color(0.5, 0.56, 0.74), Vector2(2.4, 2)))
	var mouth := Prim.sphere(cave, 2.05, Vector3(0, 1.95, -0.55),
		Color(0.03, 0.05, 0.12))
	mouth.scale = Vector3(0.92, 1.12, 0.42)
	Prim.sphere(cave, 0.5, Vector3(0, 1.5, -0.15), Color(0.45, 0.9, 1), 1.5, 0.65)
	for sx in [-2.5, 2.5]:
		Prim.box_m(cave, Vector3(0.5, 4.0, 0.6), Vector3(sx, 2.0, -0.5),
			Prim.tex_mat("wood_planks", Color(0.66, 0.48, 0.3), Vector2(1, 2.2)))
	Prim.box_m(cave, Vector3(5.6, 0.55, 0.7), Vector3(0, 4.15, -0.5),
		Prim.tex_mat("wood_planks", Color(0.72, 0.54, 0.34), Vector2(2.6, 0.8)))
	Prim.label3d(cave, "💎 Caverna de Cristal", Vector3(0, 5.1, 0),
		Color(0.72, 0.95, 1), 46)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 2.0, 1.8)
	glow.light_color = Color(0.45, 0.85, 1)
	glow.omni_range = 13.0
	glow.light_energy = 1.0
	cave.add_child(glow)
	_crystal_cluster(world, Vector3(-55.5, 0, -24.5), 1.15, Color(0.45, 0.9, 1))
	_crystal_cluster(world, Vector3(-55.5, 0, -35.5), 1.0, Color(0.72, 0.6, 1))
	_crystal_cluster(world, Vector3(-51, 0, -30), 0.8, Color(0.55, 1, 0.92))
	_lantern(world, Vector3(-53.5, 0, -26.5), Color(0.65, 0.95, 1))
	_lantern(world, Vector3(-53.5, 0, -33.5), Color(0.65, 0.95, 1))
	_sign(world, Vector3(-50.5, 0, -25.8), "Caverna de Cristal")

static func _dragon_statue(world: Node3D, pos: Vector3, rot_y: float) -> void:
	var statue := Node3D.new()
	statue.position = pos
	statue.rotation.y = rot_y
	world.add_child(statue)
	var stone := Prim.tex_mat("stone", Color(0.62, 0.7, 0.88), Vector2(1.6, 1.6))
	var dark := Prim.tex_mat("rock", Color(0.42, 0.5, 0.7), Vector2(1.6, 1.6))
	Prim.box_m(statue, Vector3(3.6, 0.7, 3.6), Vector3(0, 0.35, 0), stone)
	var body := Prim.sphere_m(statue, 1.15, Vector3(0, 1.55, -0.3), dark)
	body.scale = Vector3(0.95, 0.9, 1.35)
	Prim.cylinder_m(statue, 0.34, 0.52, 1.7, Vector3(0, 2.55, 0.75), dark) \
		.rotation.x = deg_to_rad(24)
	Prim.box_m(statue, Vector3(0.72, 0.62, 1.05), Vector3(0, 3.35, 1.25), dark)
	Prim.cone_m(statue, 0.3, 0.8, Vector3(0, 3.2, 1.95), dark) \
		.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		var horn := Prim.cone_m(statue, 0.13, 0.95,
			Vector3(sx * 0.34, 3.95, 0.95), stone)
		horn.rotation.z = deg_to_rad(-sx * 26)
		horn.rotation.x = deg_to_rad(-24)
		Prim.sphere(statue, 0.1, Vector3(sx * 0.26, 3.45, 1.72),
			Color(0.55, 0.9, 1), 1.3)
		# Asas dobradas da estatua.
		var wing := Prim.box_m(statue, Vector3(0.16, 1.9, 1.25),
			Vector3(sx * 1.05, 2.45, -0.75), dark)
		wing.rotation.z = deg_to_rad(-sx * 24)
		wing.rotation.x = deg_to_rad(-14)
		Prim.box_m(statue, Vector3(0.42, 1.15, 0.42),
			Vector3(sx * 0.72, 0.95, 0.55), dark)
	var tail := Prim.cylinder_m(statue, 0.1, 0.34, 2.2,
		Vector3(0.7, 0.8, -1.9), dark)
	tail.rotation.x = deg_to_rad(68)
	tail.rotation.z = deg_to_rad(-18)
	Prim.sphere(statue, 0.34, Vector3(0, 1.7, 0.72), Color(0.5, 0.9, 1), 1.4)
	Prim.box(statue, Vector3(3.7, 0.12, 3.7), Vector3(0, 0.76, 0),
		Color(0.97, 0.99, 1.05))

static func _dragon_ruins(world: Node3D) -> void:
	var center := Vector3(-30, 0, -62)
	var stone := Prim.tex_mat("stone", Color(0.78, 0.84, 0.98), Vector2(1.4, 1.4))
	Prim.cylinder_m(world, 11.5, 12.3, 0.3, center + Vector3(0, 0.15, 0),
		Prim.tex_mat("cobble", Color(0.72, 0.8, 0.95), Vector2(6, 6)))
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var pos := center + Vector3(sin(angle) * 10.0, 0, cos(angle) * 10.0)
		var height: float = [5.2, 3.0, 6.0, 3.8, 5.5, 2.6, 4.6, 3.4][i]
		Prim.cylinder_m(world, 0.55, 0.7, height,
			pos + Vector3(0, height / 2, 0), stone)
		Prim.box_m(world, Vector3(1.55, 0.4, 1.55),
			pos + Vector3(0, height + 0.2, 0), stone)
		Prim.box(world, Vector3(1.6, 0.12, 1.6),
			pos + Vector3(0, height + 0.46, 0), Color(0.97, 0.99, 1.05))
		Prim.box(world, Vector3(0.15, height * 0.66, 0.07),
			pos + Vector3(0, height * 0.5, 0.68), Color(1, 0.62, 0.3), 1.15)
		Prim.static_box(world, Vector3(1.3, height, 1.3),
			pos + Vector3(0, height / 2, 0), Color(0, 0, 0, 0))
	_dragon_statue(world, center + Vector3(0, 0.3, -2.5), deg_to_rad(180))
	Prim.box_m(world, Vector3(3.0, 0.85, 1.7), center + Vector3(0, 0.62, 3.4), stone)
	_crystal_cluster(world, center + Vector3(0, 1.0, 3.4), 0.62,
		Color(1, 0.66, 0.35))
	_sign(world, center + Vector3(5.5, 0, 10.5), "Ruínas do Dragão")
	_lantern(world, center + Vector3(-6, 0, 9), Color(1, 0.7, 0.4))
	_lantern(world, center + Vector3(6, 0, 9), Color(1, 0.7, 0.4))

static func _guardian_peak(world: Node3D) -> void:
	var center := Vector3(34, 0, -58)
	Prim.cylinder_m(world, 13.5, 14.5, 0.34, center + Vector3(0, 0.17, 0),
		Prim.tex_mat("cobble", Color(0.76, 0.84, 0.98), Vector2(7, 7)))
	Prim.torus_m(world, 10.6, 11.0, center + Vector3(0, 0.42, 0),
		Prim.gloss_mat(Color(0.5, 0.85, 1), 0.25, 0.2, 0.9))
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 13.0, 0, cos(angle) * 13.0)
		_crystal_cluster(world, pos, 0.95 + (i % 3) * 0.22,
			Color(0.5, 0.85, 1) if i % 2 == 0 else Color(0.7, 0.78, 1))
	# Estandartes do dragao + braseiros na entrada da arena.
	for sx in [-5.5, 5.5]:
		var pole_pos := center + Vector3(sx, 0, 13.5)
		Prim.cylinder(world, 0.07, 0.09, 5.2, pole_pos + Vector3(0, 2.6, 0),
			Color(0.4, 0.3, 0.2))
		Prim.box_m(world, Vector3(1.35, 2.3, 0.1),
			pole_pos + Vector3(0, 3.7, 0),
			Prim.tex_mat("cloth", Color(0.2, 0.42, 0.72), Vector2(1.4, 2.2)))
		Prim.sphere(world, 0.3, pole_pos + Vector3(0, 3.95, 0.09),
			Color(0.85, 0.93, 1), 0.7).scale = Vector3(1, 1, 0.3)
		Prim.cone_m(world, 0.2, 0.5, pole_pos + Vector3(0, 5.45, 0),
			Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.3, 0.5, 0.6))
		var brazier := center + Vector3(sx * 0.72, 0, 15.5)
		Prim.cylinder_m(world, 0.34, 0.2, 1.0, brazier + Vector3(0, 0.5, 0),
			Prim.gloss_mat(Color(0.42, 0.46, 0.58), 0.35, 0.65))
		Prim.cone_m(world, 0.34, 0.8, brazier + Vector3(0, 1.32, 0),
			Prim.gloss_mat(Color(1, 0.58, 0.22), 0.3, 0.0, 1.7))
		Prim.ambient_particles(world, "FagulhasBraseiro",
			brazier + Vector3(0, 1.6, 0), Vector3(0.3, 0.35, 0.3),
			Color(1, 0.72, 0.38, 0.95), 14, 1.0,
			Vector3(0.3, 0.9, 0), Vector3.ZERO, 0.05)
	_sign(world, center + Vector3(-7.5, 0, 16.5), "Pico do Guardião")

static func _portal(world: Node3D) -> void:
	# Portal de retorno a Floresta de Lumen (sempre aberto).
	var portal := Node3D.new()
	portal.position = PORTAL_POS
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.9, 4.5, 0.42, Vector3(0, 0.21, 0),
		Prim.tex_mat("stone", Color(0.84, 0.9, 1.02), Vector2(5, 0.7)))
	for sx in [-2.0, 2.0]:
		Prim.box_m(portal, Vector3(0.9, 5.8, 0.9), Vector3(sx, 2.9, 0),
			Prim.tex_mat("stone", Color(0.86, 0.92, 1.03), Vector2(1.2, 2.6)))
		Prim.box(portal, Vector3(1.05, 0.16, 1.05), Vector3(sx, 5.9, 0),
			Color(0.97, 0.99, 1.05))
		var horn := Prim.cone_m(portal, 0.2, 1.15, Vector3(sx, 6.5, 0),
			Prim.gloss_mat(Color(0.55, 0.88, 1), 0.16, 0.0, 1.0, 0.94))
		horn.rotation.z = deg_to_rad(-signf(sx) * 18.0)
	Prim.box_m(portal, Vector3(5.0, 0.85, 1.0), Vector3(0, 6.05, 0),
		Prim.tex_mat("stone", Color(0.86, 0.92, 1.03), Vector2(2.2, 1)))
	Prim.box(portal, Vector3(5.1, 0.14, 1.1), Vector3(0, 6.55, 0),
		Color(0.97, 0.99, 1.05))
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0),
		Color(0.55, 0.88, 1), 1.35)
	ring.name = "PortalRing3"
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0),
		Color(0.62, 0.9, 1), 1.05, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalDrakmor", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(0.7, 0.92, 1, 0.95),
		30, 1.6, Vector3(0.3, 0.45, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = Color(0.55, 0.85, 1)
	light.omni_range = 12.0
	light.light_energy = 0.95
	portal.add_child(light)
	Prim.label3d(portal, "Portal — Floresta de Lúmen\n(Andar 2)",
		Vector3(0, 7.45, 0), Color(0.8, 0.94, 1), 46)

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
	# Gola de pele (roupa de inverno) + cinto.
	Prim.torus_m(npc, 0.24, 0.36, Vector3(0, 1.56, 0),
		Prim.tex_mat("fur", Color(0.96, 0.94, 0.9), Vector2(3, 1))) \
		.rotation.x = deg_to_rad(90)
	Prim.box_m(npc, Vector3(0.6, 0.13, 0.42), Vector3(0, 0.94, 0),
		Prim.tex_mat("leather", Color(0.42, 0.28, 0.16), Vector2(2, 0.6)))
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.26)
	Prim.sphere(npc, 0.34, Vector3(0, 1.88, 0), Color(0.98, 0.8, 0.66))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.02, -0.04), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.88, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.87, 0.345),
			Color(0.22, 0.42, 0.72), 0.45)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.92, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.76, 0.27),
			Color(1, 0.58, 0.6), 0.0, 0.6)
		blush.scale = Vector3(1.15, 0.55, 0.35)
	match style:
		"capita":
			# Capacete de mineira com lampada + picareta nas costas.
			var helmet := Prim.sphere_m(npc, 0.4, Vector3(0, 2.12, 0),
				Prim.gloss_mat(Color(0.95, 0.68, 0.22), 0.32, 0.25))
			helmet.scale.y = 0.72
			Prim.cylinder(npc, 0.44, 0.46, 0.09, Vector3(0, 2.02, 0),
				Color(0.85, 0.56, 0.18))
			Prim.sphere(npc, 0.11, Vector3(0, 2.14, 0.38),
				Color(1, 0.88, 0.5), 1.6)
			Prim.cylinder_m(npc, 0.035, 0.04, 1.15, Vector3(0.42, 1.25, -0.28),
				Prim.tex_mat("bark", Color(0.7, 0.54, 0.38), Vector2(1, 2))) \
				.rotation.z = deg_to_rad(-24)
			var pick := Prim.torus(npc, 0.3, 0.38, Vector3(0.62, 1.82, -0.28),
				Color(0.55, 0.62, 0.74), 0.35)
			pick.scale = Vector3(1, 0.55, 0.4)
		"ferreiro":
			# Barba cheia + avental de couro + martelo.
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.62, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.05, 0.34),
				Prim.tex_mat("leather", Color(0.5, 0.34, 0.2), Vector2(1.4, 1.6)))
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.48, 1.0, 0.18),
				Color(0.55, 0.4, 0.24)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.6, 1.44, 0.18),
				Color(0.5, 0.56, 0.68))
		"mercadora":
			# Capuz com pele + bolsa de cristais.
			var hood := Prim.cone_m(npc, 0.46, 0.72, Vector3(0, 2.3, -0.05),
				Prim.tex_mat("cloth", cloth.darkened(0.12), Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-6)
			Prim.torus_m(npc, 0.3, 0.4, Vector3(0, 2.02, 0.06),
				Prim.tex_mat("fur", Color(0.97, 0.95, 0.92), Vector2(3, 1))) \
				.rotation.x = deg_to_rad(90)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.48, 0.92, 0.12),
				Prim.tex_mat("leather", Color(0.62, 0.42, 0.24), Vector2(1.4, 1.4)))
			Prim.cone_m(npc, 0.13, 0.34, Vector3(-0.48, 1.3, 0.12),
				Prim.gloss_mat(Color(0.55, 0.9, 1), 0.18, 0.0, 1.0))
	Prim.label3d(npc, npc_name, Vector3(0, 2.95, 0), Color(0.88, 0.95, 1), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.45, 0), Color(1, 0.9, 0.5), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["dalia"], "Dalia, Capitã da Mina",
		Color(0.24, 0.46, 0.72), Color(0.3, 0.2, 0.14), "⛏", "capita")
	_chibi(world, NPCS["borin"], "Borin, Ferreiro de Drakmor",
		Color(0.62, 0.34, 0.2), Color(0.85, 0.5, 0.24), "🔨", "ferreiro")
	_chibi(world, NPCS["sanna"], "Sanna, a Mercadora",
		Color(0.42, 0.36, 0.78), Color(0.92, 0.8, 0.55), "🪙", "mercadora")

static func _ambience(world: Node3D) -> void:
	# Vento frio varrendo as zonas (rajadas leves; a neve que segue o
	# jogador vem do WeatherSystem). Poucas particulas por centro.
	for center in [Vector3(0, 2.4, 56), Vector3(-34, 2.6, 16),
			Vector3(34, 2.8, -58), Vector3(-30, 2.6, -62),
			Vector3(-54, 2.4, -30), Vector3(52, 2.4, 30)]:
		Prim.ambient_particles(world, "VentoFrio", center,
			Vector3(15, 2.4, 15), Color(0.94, 0.97, 1, 0.75),
			34, 2.8, Vector3(2.6, -0.5, 0.5), Vector3.ZERO, 0.05,
			true, 22.0)
	# Lampioes ao longo do caminho principal.
	for lz in [38.0, 22.0, 6.0, -10.0, -26.0]:
		for sx in [-3.4, 3.4]:
			_lantern(world, Vector3(sx, 0, lz), Color(1, 0.8, 0.46))

static func _portal4(world: Node3D) -> void:
	# Portal p/ o Andar 4 (v0.11.0), ao norte do Pico do Guardiao.
	# Selado ate concluir a missao do Guardiao de Drakmor — a placa
	# avisa; a volta (Andar 4 -> 3) e sempre livre.
	var portal := Node3D.new()
	portal.position = PORTAL4_POS
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.9, 4.5, 0.42, Vector3(0, 0.21, 0),
		Prim.tex_mat("stone", Color(1.3, 1.08, 0.8), Vector2(5, 0.7)))
	for sx in [-2.0, 2.0]:
		Prim.box_m(portal, Vector3(0.9, 5.8, 0.9), Vector3(sx, 2.9, 0),
			Prim.tex_mat("stone", Color(1.34, 1.1, 0.82), Vector2(1.2, 2.6)))
		Prim.box(portal, Vector3(0.16, 3.6, 0.07), Vector3(sx, 2.9, 0.48),
			Color(1, 0.76, 0.36), 1.15)
		var tip := Prim.cone_m(portal, 0.42, 0.95, Vector3(sx, 6.25, 0),
			Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.26, 0.65, 0.65))
		tip.rotation.y = deg_to_rad(45)
	Prim.box_m(portal, Vector3(5.0, 0.85, 1.0), Vector3(0, 6.05, 0),
		Prim.tex_mat("stone", Color(1.34, 1.1, 0.82), Vector2(2.2, 1)))
	var sun := Prim.cylinder_m(portal, 0.55, 0.55, 0.16, Vector3(0, 6.05, 0.55),
		Prim.gloss_mat(Color(0.97, 0.82, 0.36), 0.25, 0.6, 0.95))
	sun.rotation.x = deg_to_rad(90)
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0),
		Color(1, 0.76, 0.36), 1.35)
	ring.name = "PortalRingF4"
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0),
		Color(1, 0.82, 0.45), 1.05, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalSahrDrakmor", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(1, 0.84, 0.5, 0.95),
		28, 1.6, Vector3(0.3, 0.45, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = Color(1, 0.78, 0.42)
	light.omni_range = 12.0
	light.light_energy = 0.95
	portal.add_child(light)
	Prim.label3d(portal, "Portal — Deserto de Sahr\n(Andar 4)",
		Vector3(0, 7.45, 0), Color(1, 0.9, 0.7), 46)
	_sign(world, PORTAL4_POS + Vector3(5.2, 0, 5.5),
		"Selado: derrote o Guardião de Drakmor")
	for sx in [-4.4, 4.4]:
		_lantern(world, PORTAL4_POS + Vector3(sx, 0, 3.5), Color(1, 0.78, 0.42))
