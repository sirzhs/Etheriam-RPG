class_name Floor2Builder
extends RefCounted
## Andar 2 — Floresta de Lumen (v0.7.0): floresta luminosa organizada
## em zonas (acampamento, bosque de vaga-lumes, rio, campo de
## cogumelos, ruinas, clareira do Guardiao), arte original, renderer
## Compatibility. O mundo fica deslocado em +500 no X para coexistir
## com o Andar 1; o andar inativo fica invisivel e sem processo
## (orcamento de desempenho no celular).

const OFFSET := Vector3(500, 0, 0)
const SPAWN := Vector3(0, 1.0, 62)
const PORTAL_POS := Vector3(0, 0, 74)
const PORTAL3_POS := Vector3(30, 0, -74)  # v0.10.0: p/ Montanhas de Drakmor
const NPC_POS := Vector3(4.5, 0, 56)
const MAP_HALF := 92.0
const ZONES := {
	"acampamento": Vector3(0, 0, 56), "bosque_lumen": Vector3(-30, 0, 10),
	"rio_lumen": Vector3(48, 0, 6), "cogumelos": Vector3(-52, 0, -34),
	"ruinas_lumen": Vector3(-38, 0, -62), "clareira": Vector3(30, 0, -56),
	"portal2": PORTAL_POS, "portal3": PORTAL3_POS,
}

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "FlorestaDeLumen"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_forest(world)
	_river(world)
	_camp(world)
	_ruins(world)
	_portal(world)
	_portal3(world)
	_npc_lia(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"portal3_pos": PORTAL3_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": {"lia": NPC_POS + OFFSET},
		"rio_x": 548.0,
		"portals": [
			{"id": "portal_f2_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Vale"},
			{"id": "portal_f2_f3", "pos": PORTAL3_POS + OFFSET,
				"rotulo": "Portal — Drakmor"}],
		"root": world}

static func _ground(world: Node3D) -> void:
	# Chao de floresta: grama teal escura com textura, clareiras claras.
	var ground := Prim.quad_m(world, Vector2(MAP_HALF * 2, MAP_HALF * 2),
		Vector3(0, 0, 0), Prim.tex_mat("grass", Color(0.32, 0.72, 0.62),
		Vector2(46, 46)))
	ground.rotation.x = deg_to_rad(-90)
	# Caminhos de terra ligando as zonas (organizado e legivel).
	for spec in [[Vector3(0, 0.02, 30), Vector2(5, 64)],
			[Vector3(-24, 0.02, -8), Vector2(5, 70)],
			[Vector3(26, 0.02, -14), Vector2(5, 78)],
			[Vector3(0, 0.02, -34), Vector2(96, 5)],
			[Vector3(0, 0.02, 56), Vector2(30, 16)],
			[Vector3(30, 0.02, -64), Vector2(5, 24)]]:
		var path := Prim.quad_m(world, spec[1], spec[0],
			Prim.tex_mat("cobble", Color(0.92, 0.88, 0.78), Vector2(3, 14)))
		path.rotation.x = deg_to_rad(-90)
	# Colisao do chao
	Prim.static_box(world, Vector3(MAP_HALF * 2, 0.4, MAP_HALF * 2),
		Vector3(0, -0.21, 0), Color(0, 0, 0, 0))
	# Pedras luminosas espalhadas (guia visual noturna)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in range(46):
		var pos := Vector3(rng.randf_range(-86, 86), 0.16, rng.randf_range(-86, 86))
		var crystal := Prim.cone_m(world, rng.randf_range(0.14, 0.3),
			rng.randf_range(0.4, 0.9), pos,
			Prim.gloss_mat([Color(0.5, 1, 0.9), Color(0.75, 0.65, 1),
				Color(1, 0.8, 0.5)][i % 3], 0.2, 0.0, 1.0))
		crystal.rotation.z = deg_to_rad(rng.randf_range(-16, 16))

static func _glowing_tree(world: Node3D, pos: Vector3, scale_f: float,
		canopy: Color, rng: RandomNumberGenerator) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	world.add_child(tree)
	Prim.cylinder_m(tree, 0.22, 0.38, 3.4, Vector3(0, 1.7, 0),
		Prim.tex_mat("bark", Color(0.62, 0.48, 0.4), Vector2(1.5, 2.5)))
	for i in range(3):
		var branch := Prim.cylinder_m(tree, 0.06, 0.12, 1.5,
			Vector3(sin(i * TAU / 3.0) * 0.55, 3.3, cos(i * TAU / 3.0) * 0.55),
			Prim.tex_mat("bark", Color(0.62, 0.48, 0.4), Vector2(1, 2)))
		branch.rotation.z = deg_to_rad(-38) * cos(i * TAU / 3.0)
		branch.rotation.x = deg_to_rad(38) * sin(i * TAU / 3.0)
	# Copa luminosa em camadas (teal/rosa/dourado)
	var main := Prim.sphere_m(tree, 1.85, Vector3(0, 4.5, 0),
		Prim.tex_mat("foliage", canopy, Vector2(3, 2)))
	main.scale.y = 0.82
	for i in range(4):
		var puff := Prim.sphere_m(tree, rng.randf_range(0.8, 1.15),
			Vector3(sin(i * TAU / 4.0 + 0.4) * 1.35, 4.05 + (i % 2) * 0.55,
				cos(i * TAU / 4.0 + 0.4) * 1.35),
			Prim.tex_mat("foliage", canopy.lightened(0.18), Vector2(2.4, 1.8)))
		puff.scale.y = 0.8
	# Frutinhas de luz penduradas
	for i in range(6):
		Prim.sphere(tree, 0.11, Vector3(sin(i * 1.7) * 1.5,
			3.55 + sin(i * 2.3) * 0.35, cos(i * 1.7) * 1.5),
			Color(1, 0.9, 0.5), 1.4)
	Prim.soft_disc(tree, 1.7, Vector3(0, 0.04, 0), 0.22)
	Prim.static_box(tree, Vector3(0.8, 3.4, 0.8), Vector3(0, 1.7, 0),
		Color(0, 0, 0, 0))

static func _mushroom(world: Node3D, pos: Vector3, scale_f: float,
		cap_color: Color) -> void:
	var shroom := Node3D.new()
	shroom.position = pos
	shroom.scale = Vector3.ONE * scale_f
	world.add_child(shroom)
	Prim.cylinder_m(shroom, 0.22, 0.34, 0.9, Vector3(0, 0.45, 0),
		Prim.tex_mat("cloth", Color(0.96, 0.92, 0.82), Vector2(1.5, 1)))
	var cap := Prim.sphere_m(shroom, 0.78, Vector3(0, 1.02, 0),
		Prim.gloss_mat(cap_color, 0.3, 0.0, 0.7))
	cap.scale.y = 0.58
	for spot in [Vector3(-0.34, 1.3, 0.3), Vector3(0.3, 1.36, 0.18),
			Vector3(0.0, 1.44, -0.28), Vector3(-0.52, 1.12, -0.18)]:
		var dot := Prim.sphere(shroom, 0.12, spot, Color(0.9, 1, 0.96), 1.2)
		dot.scale.y = 0.45
	Prim.soft_disc(shroom, 0.8, Vector3(0, 0.04, 0), 0.2)

static func _forest(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var canopies := [Color(0.25, 0.85, 0.72), Color(0.95, 0.62, 0.82),
		Color(0.45, 0.9, 0.55), Color(0.65, 0.6, 1.0)]
	# Anel de borda + arvores por zona, longe dos caminhos centrais.
	for i in range(64):
		var angle := TAU * float(i) / 64.0
		var pos := Vector3(sin(angle) * 88.0, 0, cos(angle) * 88.0)
		_glowing_tree(world, pos, rng.randf_range(1.15, 1.6),
			canopies[i % 4], rng)
	var placed := 0
	var guard := 0
	while placed < 74 and guard < 600:
		guard += 1
		var pos := Vector3(rng.randf_range(-84, 84), 0, rng.randf_range(-84, 84))
		if absf(pos.x) < 7.0 or absf(pos.z + 34.0) < 6.0 \
				or pos.distance_to(Vector3(0, 0, 56)) < 17.0 \
				or pos.distance_to(Vector3(30, 0, -56)) < 15.0 \
				or pos.distance_to(Vector3(48, 0, 6)) < 9.0:
			continue
		_glowing_tree(world, pos, rng.randf_range(0.85, 1.45),
			canopies[placed % 4], rng)
		placed += 1
	# Campo de cogumelos (oeste) + cogumelos soltos
	for i in range(26):
		var center := Vector3(-52, 0, -34) if i < 16 else \
			Vector3(rng.randf_range(-80, 80), 0, rng.randf_range(-80, 80))
		var pos := center + Vector3(rng.randf_range(-13, 13), 0,
			rng.randf_range(-13, 13))
		_mushroom(world, pos, rng.randf_range(0.7, 1.9),
			[Color(0.75, 0.5, 1), Color(0.4, 0.9, 0.85),
			Color(1, 0.6, 0.75)][i % 3])
	# Flores luminosas no chao
	for i in range(70):
		var pos := Vector3(rng.randf_range(-86, 86), 0.22, rng.randf_range(-86, 86))
		Prim.cylinder(world, 0.02, 0.03, 0.42, pos + Vector3(0, -0.05, 0),
			Color(0.3, 0.75, 0.45))
		Prim.sphere(world, 0.1, pos + Vector3(0, 0.2, 0),
			[Color(1, 0.7, 0.85), Color(0.7, 0.95, 1), Color(1, 0.92, 0.55)][i % 3], 1.0)

static func _river(world: Node3D) -> void:
	# Rio luminoso a leste com ponte de madeira.
	var water := Prim.quad_m(world, Vector2(11, 176), Vector3(48, 0.06, 0),
		Prim.tex_mat("water", Color(0.45, 0.95, 1.0), Vector2(2, 30)))
	water.rotation.x = deg_to_rad(-90)
	for i in range(7):
		Prim.box_m(world, Vector3(1.7, 0.18, 4.6), Vector3(42.5 + i * 1.85, 0.32, -14),
			Prim.tex_mat("wood_planks", Color(0.92, 0.74, 0.52), Vector2(1.5, 2)))
	for sx in [-2.1, 2.1]:
		Prim.box(world, Vector3(13.5, 0.14, 0.14), Vector3(48, 0.95, -14 + sx),
			Color(0.5, 0.36, 0.2))
		for i in range(5):
			Prim.cylinder(world, 0.06, 0.06, 0.85,
				Vector3(42.5 + i * 2.8, 0.55, -14 + sx), Color(0.5, 0.36, 0.2))
	# Juncos brilhantes nas margens
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i in range(34):
		var side := -1.0 if i % 2 == 0 else 1.0
		var pos := Vector3(48 + side * rng.randf_range(5.6, 6.6), 0.5,
			rng.randf_range(-84, 84))
		Prim.cylinder(world, 0.025, 0.04, 1.0, pos, Color(0.35, 0.85, 0.6))
		Prim.sphere(world, 0.09, pos + Vector3(0, 0.55, 0), Color(0.8, 1, 0.9), 1.2)

static func _camp(world: Node3D) -> void:
	# Acampamento: tendas coloridas, fogueira, lampioes, caixotes.
	for spec in [[Vector3(-7, 0, 52), Color(0.9, 0.5, 0.45)],
			[Vector3(8, 0, 50), Color(0.4, 0.75, 0.85)],
			[Vector3(-6, 0, 62), Color(0.65, 0.55, 0.95)]]:
		var tent := Node3D.new()
		tent.position = spec[0]
		world.add_child(tent)
		for sx in [-1.0, 1.0]:
			var roof_side := Prim.box_m(tent, Vector3(2.15, 0.14, 3.9),
				Vector3(sx * 0.82, 1.62, 0),
				Prim.tex_mat("cloth", spec[1], Vector2(2, 2)))
			roof_side.rotation.z = deg_to_rad(-sx * 42)
		Prim.box_m(tent, Vector3(3.1, 1.15, 0.14), Vector3(0, 0.58, -1.88),
			Prim.tex_mat("cloth", (spec[1] as Color).darkened(0.18), Vector2(2, 1)))
		Prim.cylinder(tent, 0.05, 0.05, 2.5, Vector3(0, 1.25, 1.9),
			Color(0.45, 0.32, 0.18))
		Prim.box(tent, Vector3(1.1, 1.5, 0.1), Vector3(0, 0.75, 1.92),
			Color(0.16, 0.14, 0.24))
		Prim.soft_disc(tent, 2.0, Vector3(0, 0.04, 0), 0.24)
		Prim.static_box(tent, Vector3(3.4, 2.2, 3.8), Vector3(0, 1.1, 0),
			Color(0, 0, 0, 0))
	# Fogueira central com troncos e luz
	var fire := Node3D.new()
	fire.position = Vector3(0, 0, 52)
	world.add_child(fire)
	for i in range(6):
		var stone := Prim.sphere(fire, 0.24, Vector3(sin(i * TAU / 6.0) * 0.85,
			0.16, cos(i * TAU / 6.0) * 0.85), Color(0.55, 0.58, 0.65))
		stone.scale.y = 0.7
	for i in range(3):
		var log := Prim.cylinder_m(fire, 0.09, 0.11, 1.1, Vector3(0, 0.18, 0),
			Prim.tex_mat("bark", Color(0.7, 0.5, 0.35), Vector2(1, 2)))
		log.rotation.z = deg_to_rad(90)
		log.rotation.y = i * TAU / 3.0
	Prim.cone_m(fire, 0.42, 1.05, Vector3(0, 0.75, 0), Prim.gloss_mat(Color(1, 0.55, 0.2), 0.3, 0.0, 1.6))
	Prim.cone_m(fire, 0.26, 0.75, Vector3(0, 0.72, 0), Prim.gloss_mat(Color(1, 0.85, 0.4), 0.3, 0.0, 1.8))
	Prim.ambient_particles(fire, "Fagulhas", Vector3(0, 1.0, 0),
		Vector3(0.35, 0.4, 0.35), Color(1, 0.75, 0.4, 0.95),
		20, 1.1, Vector3(0, 0.9, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.8, 0)
	light.light_color = Color(1, 0.72, 0.42)
	light.omni_range = 13.0
	light.light_energy = 1.1
	fire.add_child(light)
	# Lampioes do acampamento + caixotes/barris
	for pos in [Vector3(-4, 0, 48), Vector3(4, 0, 48), Vector3(-4, 0, 64),
			Vector3(4, 0, 64)]:
		Prim.cylinder(world, 0.06, 0.08, 2.6, pos + Vector3(0, 1.3, 0),
			Color(0.3, 0.24, 0.34))
		Prim.sphere(world, 0.24, pos + Vector3(0, 2.75, 0), Color(0.65, 1, 0.92), 1.5)
		Prim.cone(world, 0.36, 0.3, pos + Vector3(0, 3.05, 0), Color(0.4, 0.3, 0.55))
	Prim.box(world, Vector3(0.85, 0.85, 0.85), Vector3(6.2, 0.43, 57), Color(0.74, 0.55, 0.32))
	Prim.box(world, Vector3(0.7, 0.7, 0.7), Vector3(6.2, 1.2, 57), Color(0.82, 0.62, 0.38))
	Prim.cylinder_m(world, 0.42, 0.48, 0.95, Vector3(-6.4, 0.48, 57.5),
		Prim.tex_mat("wood_planks", Color(0.9, 0.72, 0.5), Vector2(2, 1)))
	_sign(world, Vector3(2.8, 0, 60), "Acampamento de Lúmen")
	_sign(world, Vector3(-3.2, 0, 40), "← Bosque Luminoso")
	_sign(world, Vector3(3.2, 0, 24), "Rio de Lúmen →")

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.45, 0.32, 0.18))
	Prim.box_m(world, Vector3(2.3, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		Prim.tex_mat("wood_planks", Color(0.95, 0.8, 0.58), Vector2(2, 1)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.24, 0.16, 0.08), 40)

static func _ruins(world: Node3D) -> void:
	# Ruinas de Lumen: pilares quebrados com runas, arco e altar.
	var center := Vector3(-38, 0, -62)
	var stone := Prim.tex_mat("stone", Color(0.92, 0.98, 0.95), Vector2(1.4, 1.4))
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var pos := center + Vector3(sin(angle) * 10.0, 0, cos(angle) * 10.0)
		var height: float = [4.6, 2.6, 5.4, 3.4, 4.9, 2.2, 4.1][i]
		Prim.cylinder_m(world, 0.55, 0.68, height, pos + Vector3(0, height / 2, 0), stone)
		Prim.box_m(world, Vector3(1.5, 0.4, 1.5), pos + Vector3(0, height + 0.2, 0), stone)
		Prim.box(world, Vector3(0.14, height * 0.7, 0.06),
			pos + Vector3(0, height * 0.5, 0.66), Color(0.5, 1, 0.9), 1.2)
		Prim.static_box(world, Vector3(1.3, height, 1.3),
			pos + Vector3(0, height / 2, 0), Color(0, 0, 0, 0))
	Prim.box_m(world, Vector3(3.2, 0.9, 1.8), center + Vector3(0, 0.45, 0), stone)
	Prim.sphere(world, 0.42, center + Vector3(0, 1.45, 0), Color(0.65, 1, 0.92), 1.5)
	Prim.torus(world, 0.62, 0.74, center + Vector3(0, 1.45, 0),
		Color(0.95, 0.82, 0.4), 1.0).rotation.x = deg_to_rad(72)
	_sign(world, center + Vector3(4.5, 0, 9), "Ruínas de Lúmen")
	# Clareira do Guardiao: circulo de pedras luminosas
	var glade := Vector3(30, 0, -56)
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := glade + Vector3(sin(angle) * 13.0, 0, cos(angle) * 13.0)
		var crystal := Prim.cone_m(world, 0.5, 2.4, pos + Vector3(0, 1.1, 0),
			Prim.gloss_mat(Color(0.5, 1, 0.78), 0.2, 0.0, 1.1))
		crystal.rotation.z = deg_to_rad(sin(angle) * 14)
	_sign(world, glade + Vector3(-5, 0, 12), "Clareira do Guardião")

static func _portal(world: Node3D) -> void:
	# Portal de retorno ao Andar 1 (sul do acampamento).
	var portal := Node3D.new()
	portal.position = PORTAL_POS
	world.add_child(portal)
	for sx in [-1.9, 1.9]:
		Prim.box_m(portal, Vector3(0.85, 5.6, 0.85), Vector3(sx, 2.8, 0),
			Prim.tex_mat("stone", Color(0.9, 0.97, 0.95), Vector2(1.2, 2.4)))
		Prim.sphere(portal, 0.3, Vector3(sx, 5.95, 0), Color(0.65, 1, 0.92), 1.4)
	Prim.box_m(portal, Vector3(4.7, 0.8, 0.95), Vector3(0, 5.85, 0),
		Prim.tex_mat("stone", Color(0.9, 0.97, 0.95), Vector2(2, 1)))
	var ring := Prim.torus(portal, 1.55, 1.95, Vector3(0, 2.9, 0),
		Color(0.5, 0.98, 0.9), 1.3)
	ring.name = "PortalRing2"
	var disc := Prim.sphere(portal, 1.5, Vector3(0, 2.9, 0),
		Color(0.55, 0.95, 1), 1.0, 0.4)
	disc.scale = Vector3(1, 1.25, 0.16)
	Prim.ambient_particles(portal, "PortalLumen", Vector3(0, 2.9, 0),
		Vector3(1.3, 1.7, 0.3), Color(0.65, 1, 0.95, 0.95),
		30, 1.6, Vector3(0, 0.4, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.2, 2)
	light.light_color = Color(0.5, 0.98, 0.9)
	light.omni_range = 12.0
	light.light_energy = 0.9
	portal.add_child(light)
	Prim.label3d(portal, "Portal — Vale do Despertar\n(Andar 1)",
		Vector3(0, 7.0, 0), Color(0.75, 1, 0.95), 46)

static func _npc_lia(world: Node3D) -> void:
	# Lia, a Sabia do acampamento — verde/teal/dourado, chapeu de folha.
	var npc := Node3D.new()
	npc.position = NPC_POS
	npc.rotation.y = deg_to_rad(160)
	npc.name = "NPCLia"
	world.add_child(npc)
	Prim.capsule_m(npc, 0.38, 1.25, Vector3(0, 0.92, 0),
		Prim.tex_mat("cloth", Color(0.2, 0.62, 0.52), Vector2(2, 2)))
	Prim.torus_m(npc, 0.2, 0.3, Vector3(0, 1.52, 0),
		Prim.tex_mat("cloth", Color(0.95, 0.85, 0.55), Vector2(3, 1))).rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.5, Vector3(0, 0.03, 0), 0.26)
	Prim.sphere(npc, 0.33, Vector3(0, 1.84, 0), Color(0.98, 0.8, 0.66))
	var hair := Prim.sphere(npc, 0.36, Vector3(0, 1.98, -0.04), Color(0.3, 0.75, 0.55))
	hair.scale = Vector3(1, 0.85, 1)
	Prim.box(npc, Vector3(0.48, 1.0, 0.12), Vector3(0, 1.4, -0.25), Color(0.3, 0.75, 0.55))
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.84, 0.29), Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var ir := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.83, 0.335),
			Color(0.15, 0.65, 0.5), 0.5)
		ir.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.88, 0.37), Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.065, Vector3(sx * 0.21, 1.72, 0.26),
			Color(1, 0.62, 0.62), 0.0, 0.55)
		blush.scale = Vector3(1.15, 0.55, 0.35)
	var leaf_hat := Prim.cone_m(npc, 0.5, 0.42, Vector3(0, 2.32, 0),
		Prim.tex_mat("foliage", Color(0.4, 0.9, 0.55), Vector2(2, 1)))
	leaf_hat.rotation.z = deg_to_rad(-8)
	Prim.sphere(npc, 0.09, Vector3(0.3, 2.42, 0.1), Color(1, 0.85, 0.45), 1.2)
	Prim.cylinder_m(npc, 0.03, 0.035, 1.4, Vector3(0.45, 1.0, 0.1),
		Prim.tex_mat("bark", Color(0.7, 0.55, 0.4), Vector2(1, 2)))
	Prim.sphere(npc, 0.13, Vector3(0.45, 1.82, 0.1), Color(0.65, 1, 0.9), 1.4)
	Prim.label3d(npc, "Lia, a Sábia", Vector3(0, 2.9, 0), Color(0.85, 1, 0.9), 48)
	Prim.label3d(npc, "!", Vector3(0, 3.4, 0), Color(1, 0.9, 0.45), 96)

static func _ambience(world: Node3D) -> void:
	# Vaga-lumes por toda a floresta (particulas leves, orcamento ok).
	for center in [Vector3(-30, 2.2, 10), Vector3(20, 2.2, -20),
			Vector3(-52, 2.2, -34), Vector3(30, 2.4, -56),
			Vector3(0, 2.2, 52), Vector3(-38, 2.4, -62)]:
		Prim.ambient_particles(world, "Vagalumes", center,
			Vector3(16, 2.2, 16), Color(0.75, 1, 0.85, 0.95),
			36, 3.2, Vector3(0, 0.18, 0), Vector3.ZERO, 0.055)
	# Montanhas de borda suaves com neve luminosa
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in range(26):
		var angle := TAU * float(i) / 26.0
		var pos := Vector3(sin(angle) * 104.0, 0, cos(angle) * 104.0)
		var height := rng.randf_range(15.0, 26.0)
		var mountain := Prim.cone_m(world, rng.randf_range(11.0, 16.0), height,
			pos + Vector3(0, height / 2 - 1.0, 0),
			Prim.tex_mat("mountain", Color(0.42, 0.72, 0.72), Vector2(3, 2)))
		mountain.rotation.y = rng.randf() * TAU

static func _portal3(world: Node3D) -> void:
	# Portal p/ o Andar 3 (v0.10.0), ao norte da Clareira do Guardiao.
	# Selado ate concluir a missao do Guardiao da Floresta — a placa
	# avisa; a volta (Andar 3 -> 2) e sempre livre.
	var portal := Node3D.new()
	portal.position = PORTAL3_POS
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.6, 4.2, 0.42, Vector3(0, 0.21, 0),
		Prim.tex_mat("stone", Color(0.88, 0.94, 1.0), Vector2(5, 0.7)))
	for sx in [-2.0, 2.0]:
		Prim.box_m(portal, Vector3(0.9, 5.8, 0.9), Vector3(sx, 2.9, 0),
			Prim.tex_mat("stone", Color(0.9, 0.95, 1.0), Vector2(1.2, 2.6)))
		var horn := Prim.cone_m(portal, 0.2, 1.15, Vector3(sx, 6.35, 0),
			Prim.gloss_mat(Color(0.6, 0.9, 1), 0.16, 0.0, 1.0, 0.94))
		horn.rotation.z = deg_to_rad(-signf(sx) * 18.0)
		Prim.box(portal, Vector3(0.16, 3.6, 0.07), Vector3(sx, 2.9, 0.48),
			Color(0.55, 0.9, 1), 1.15)
	Prim.box_m(portal, Vector3(5.0, 0.85, 1.0), Vector3(0, 6.05, 0),
		Prim.tex_mat("stone", Color(0.9, 0.95, 1.0), Vector2(2.2, 1)))
	Prim.box(portal, Vector3(5.1, 0.14, 1.1), Vector3(0, 6.55, 0),
		Color(0.97, 0.99, 1.05))
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0),
		Color(0.6, 0.9, 1), 1.35)
	ring.name = "PortalRingF3"
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0),
		Color(0.68, 0.92, 1), 1.05, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalDrakmor", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(0.75, 0.94, 1, 0.95),
		30, 1.6, Vector3(0, 0.45, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = Color(0.6, 0.88, 1)
	light.omni_range = 12.0
	light.light_energy = 0.95
	portal.add_child(light)
	Prim.label3d(portal, "Portal — Montanhas de Drakmor\n(Andar 3)",
		Vector3(0, 7.45, 0), Color(0.82, 0.95, 1), 46)
	_sign(world, PORTAL3_POS + Vector3(4.6, 0, 5.5),
		"Selado: derrote o Guardião da Floresta")
	for sx in [-4.2, 4.2]:
		Prim.cylinder(world, 0.06, 0.08, 2.6,
			PORTAL3_POS + Vector3(sx, 1.3, 3.5), Color(0.3, 0.26, 0.36))
		Prim.sphere(world, 0.24, PORTAL3_POS + Vector3(sx, 2.72, 3.5),
			Color(0.7, 0.94, 1), 1.5)
		Prim.cone(world, 0.38, 0.32, PORTAL3_POS + Vector3(sx, 3.02, 3.5),
			Color(0.42, 0.36, 0.55))
