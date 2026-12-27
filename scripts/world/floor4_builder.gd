class_name Floor4Builder
extends RefCounted
## Andar 4 — Deserto de Sahr (v0.11.0): vila-oasis com lago e
## palmeiras, dunas, palmeiral, ruinas da piramide, canion de arenito,
## lago de miragem e arena da esfinge guardiao. Zonas organizadas,
## placas/cercas/lampioes, arte original, Compatibility/OpenGL.
## Deslocado em +1500 no X; andar inativo fica invisivel e sem processo
## (so o andar atual simula — orcamento de desempenho no celular).

const OFFSET := Vector3(1500, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 76)
const PORTAL5_POS := Vector3(8, 0, -80)
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 92.0
const ZONES := {
	"oasis": Vector3(0, 0, 56), "dunas": Vector3(-40, 0, 14),
	"palmeiral": Vector3(44, 0, 30), "piramide": Vector3(46, 0, -30),
	"canion": Vector3(-50, 0, -34), "miragem": Vector3(-10, 0, -50),
	"arena_guardiao": Vector3(8, 0, -62), "portal4": PORTAL_POS,
	"portal5": PORTAL5_POS,
}
const NPCS := {
	"amira": NPC_POS, "karim": Vector3(-7.5, 0, 52),
	"yasmin": Vector3(8.5, 0, 62),
}

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "DesertoDeSahr"
	world.position = OFFSET
	root.add_child(world)
	_ground(world)
	_dunes_and_mesas(world)
	_oasis(world)
	_palm_grove(world)
	_pyramid_ruins(world)
	_canyon(world)
	_mirage_lake(world)
	_guardian_arena(world)
	_portal(world, PORTAL_POS, "Portal — Montanhas de Drakmor\n(Andar 3)",
		Color(0.62, 0.88, 1), "PortalRing4")
	_portal(world, PORTAL5_POS, "Portal — Pântano das Sombras\n(Andar 5)",
		Color(0.62, 0.95, 0.72), "PortalRing5")
	_sign(world, PORTAL5_POS + Vector3(5.2, 0, 5.5),
		"Selado: o despertar ainda dorme")
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"portal5_pos": PORTAL5_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"portals": [
			{"id": "portal_f4_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Drakmor"},
			{"id": "portal_f4_f5", "pos": PORTAL5_POS + OFFSET,
				"rotulo": "Portal — Andar 5"}],
		"root": world}

static func _sand_mat() -> Material:
	# Reboco claro tingido de areia dourada (base clara, como a neve).
	return Prim.tex_mat("plaster", Color(1.08, 0.86, 0.58), Vector2(40, 40))

static func _sandstone_mat(tint := Color(1.3, 1.02, 0.7)) -> Material:
	return Prim.tex_mat("stone", tint, Vector2(2.2, 1.6))

static func _ground(world: Node3D) -> void:
	var ground := Prim.quad_m(world, Vector2(MAP_HALF * 2, MAP_HALF * 2),
		Vector3(0, 0, 0), _sand_mat())
	ground.rotation.x = deg_to_rad(-90)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4411
	# Manchas de areia mais escura/clara (variacao organizada).
	for i in range(30):
		var patch := Prim.cylinder_m(world, rng.randf_range(2.4, 5.4),
			rng.randf_range(2.8, 6.0), 0.05,
			Vector3(rng.randf_range(-84, 84), 0.025, rng.randf_range(-84, 84)),
			Prim.tex_mat("dirt_path",
				Color(1.02, 0.78, 0.5) if i % 2 == 0 else Color(1.1, 0.92, 0.66),
				Vector2(2.5, 2.5)))
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Caminhos de pedra arenito ligando as zonas (legivel na areia).
	for spec in [[Vector3(0, 0.03, 8), Vector2(5.5, 136)],
			[Vector3(4, 0.03, -66), Vector2(5, 26)],
			[Vector3(0, 0.03, 18), Vector2(112, 5)],
			[Vector3(0, 0.03, -30), Vector2(112, 5)],
			[Vector3(-20, 0.03, -50), Vector2(64, 5)],
			[Vector3(24, 0.03, 38), Vector2(52, 5)],
			[Vector3(0, 0.03, 56), Vector2(36, 19)]]:
		var path := Prim.quad_m(world, spec[1], spec[0],
			Prim.tex_mat("cobble", Color(1.38, 1.12, 0.8), Vector2(3, 12)))
		path.rotation.x = deg_to_rad(-90)
	Prim.static_box(world, Vector3(MAP_HALF * 2, 0.4, MAP_HALF * 2),
		Vector3(0, -0.21, 0), Color(0, 0, 0, 0))
	# Cristais do deserto espalhados (guia visual + brilho do sol).
	for i in range(36):
		var pos := Vector3(rng.randf_range(-86, 86), 0.22,
			rng.randf_range(-86, 86))
		var crystal := Prim.cone_m(world, rng.randf_range(0.15, 0.32),
			rng.randf_range(0.45, 1.0), pos,
			Prim.gloss_mat([Color(1, 0.72, 0.3), Color(1, 0.85, 0.45),
				Color(0.98, 0.62, 0.35)][i % 3], 0.15, 0.0, 0.85, 0.94))
		crystal.rotation.z = deg_to_rad(rng.randf_range(-15, 15))
	# Cactos decorativos e arbustos secos por zona.
	for i in range(26):
		var pos := Vector3(rng.randf_range(-84, 84), 0, rng.randf_range(-84, 84))
		if absf(pos.x) < 7.0 or pos.distance_to(Vector3(0, 0, 56)) < 20.0 \
				or pos.distance_to(Vector3(8, 0, -62)) < 16.0:
			continue
		if i % 2 == 0:
			_cactus(world, pos, rng.randf_range(0.8, 1.3))
		else:
			var bush := Prim.sphere_m(world, 0.55, pos + Vector3(0, 0.34, 0),
				Prim.tex_mat("foliage", Color(0.72, 0.66, 0.34), Vector2(1.6, 1.2)))
			bush.scale = Vector3(1.2, 0.65, 1.1)

static func _cactus(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var cactus := Node3D.new()
	cactus.position = pos
	cactus.scale = Vector3.ONE * scale_f
	world.add_child(cactus)
	var green := Prim.tex_mat("foliage", Color(0.24, 0.72, 0.42), Vector2(1.4, 2))
	Prim.capsule_m(cactus, 0.34, 1.9, Vector3(0, 0.95, 0), green)
	for sx in [-1.0, 1.0]:
		var arm := Prim.capsule_m(cactus, 0.2, 0.95,
			Vector3(sx * 0.52, 1.12, 0), green)
		arm.rotation.z = deg_to_rad(-sx * 24)
		Prim.sphere(cactus, 0.09, Vector3(sx * 0.68, 1.62, 0.12),
			Color(1, 0.5, 0.62), 0.5)
	Prim.sphere(cactus, 0.13, Vector3(0, 2.0, 0), Color(1, 0.62, 0.4), 0.6)
	Prim.soft_disc(cactus, 0.7, Vector3(0, 0.03, 0), 0.2)
	Prim.static_box(cactus, Vector3(0.8, 1.8, 0.8), Vector3(0, 0.9, 0),
		Color(0, 0, 0, 0))

static func _dune(world: Node3D, pos: Vector3, radius: float,
		height: float, tint: Color) -> void:
	var dune := Prim.sphere_m(world, radius, pos + Vector3(0, -radius + height, 0),
		Prim.tex_mat("plaster", tint, Vector2(4, 2)))
	dune.scale.y = 1.0
	dune.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _mesa(world: Node3D, pos: Vector3, radius: float,
		height: float) -> void:
	# Mesa de arenito com faixas de estrato (limite natural bonito).
	var layers := 4
	for i in range(layers):
		var frac := 1.0 - float(i) * 0.14
		var layer_h := height / float(layers)
		Prim.cylinder_m(world, radius * frac, radius * (frac + 0.06), layer_h,
			pos + Vector3(0, layer_h * (i + 0.5) - 0.6, 0),
			_sandstone_mat([Color(1.24, 0.92, 0.6), Color(1.34, 1.04, 0.72),
				Color(1.16, 0.82, 0.54), Color(1.4, 1.12, 0.8)][i]))

static func _dunes_and_mesas(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90211
	# Anel de dunas/mesas = limite natural do mapa.
	for i in range(30):
		var angle := TAU * float(i) / 30.0
		var pos := Vector3(sin(angle) * 108.0, 0, cos(angle) * 108.0)
		if i % 3 == 0:
			_mesa(world, pos, rng.randf_range(11.0, 16.0),
				rng.randf_range(16.0, 26.0))
		else:
			_dune(world, pos, rng.randf_range(15.0, 21.0),
				rng.randf_range(9.0, 15.0), Color(1.06, 0.84, 0.56))
	# Dunas internas nas zonas de areia (longe dos caminhos).
	for spec in [[Vector3(-58, 0, 26), 13.0, 5.5], [Vector3(-30, 0, 34), 10.0, 4.2],
			[Vector3(-64, 0, -6), 12.0, 5.0], [Vector3(62, 0, 52), 12.0, 4.6],
			[Vector3(66, 0, -58), 13.0, 5.4], [Vector3(-70, 0, -62), 12.0, 5.0],
			[Vector3(28, 0, -14), 8.0, 3.2], [Vector3(-24, 0, -18), 8.5, 3.4]]:
		_dune(world, spec[0], spec[1], spec[2], Color(1.08, 0.87, 0.6))
	# Mesas nos cantos.
	for spec in [[Vector3(-78, 0, 64), 12.0, 19.0], [Vector3(80, 0, 68), 13.0, 21.0],
			[Vector3(-80, 0, -74), 14.0, 23.0], [Vector3(82, 0, -76), 14.0, 24.0]]:
		_mesa(world, spec[0], spec[1], spec[2])
	# Rochas de arenito espalhadas.
	for i in range(30):
		var pos := Vector3(rng.randf_range(-86, 86), 0.3,
			rng.randf_range(-86, 86))
		var rock := Prim.sphere_m(world, rng.randf_range(0.5, 1.25), pos,
			Prim.tex_mat("rock", Color(0.98, 0.76, 0.54), Vector2(1.6, 1.6)))
		rock.scale.y = 0.72

static func _palm(world: Node3D, pos: Vector3, scale_f: float,
		lean := 0.0) -> void:
	var palm := Node3D.new()
	palm.position = pos
	palm.scale = Vector3.ONE * scale_f
	palm.rotation.z = deg_to_rad(lean)
	world.add_child(palm)
	var trunk_mat := Prim.tex_mat("bark", Color(0.82, 0.64, 0.44), Vector2(1.2, 2.4))
	for i in range(4):
		var seg := Prim.cylinder_m(palm, 0.17 - i * 0.02, 0.22 - i * 0.02, 1.15,
			Vector3(i * lean * 0.03, 0.55 + i * 1.05, 0), trunk_mat)
		seg.rotation.z = deg_to_rad(-lean * 0.55)
	var top := Vector3(lean * 0.12, 4.55, 0)
	var leaf_mat := Prim.tex_mat("foliage", Color(0.22, 0.78, 0.42), Vector2(2.2, 1.2))
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var leaf := Prim.sphere_m(palm, 1.05,
			top + Vector3(sin(angle) * 1.05, 0.28, cos(angle) * 1.05), leaf_mat)
		leaf.scale = Vector3(0.34, 0.13, 1.25)
		leaf.rotation.y = angle
		leaf.rotation.x = deg_to_rad(24)
	Prim.sphere(palm, 0.34, top + Vector3(0, 0.12, 0), Color(0.3, 0.72, 0.38))
	for i in range(6):
		var angle := TAU * float(i) / 6.0 + 0.4
		Prim.sphere(palm, 0.13,
			top + Vector3(sin(angle) * 0.42, -0.34, cos(angle) * 0.42),
			Color(1, 0.68, 0.28), 0.45)
	Prim.soft_disc(palm, 1.35, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(palm, Vector3(0.7, 2.2, 0.7), Vector3(0, 1.1, 0),
		Color(0, 0, 0, 0))

static func _lantern(parent: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder(parent, 0.06, 0.08, 2.6, pos + Vector3(0, 1.3, 0),
		Color(0.42, 0.3, 0.2))
	Prim.sphere(parent, 0.24, pos + Vector3(0, 2.72, 0), color, 1.5)
	Prim.cone(parent, 0.4, 0.34, pos + Vector3(0, 3.04, 0),
		Color(0.72, 0.5, 0.28))
	Prim.sphere(parent, 0.1, pos + Vector3(0, 3.28, 0),
		Color(0.95, 0.78, 0.3), 0.7)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.52, 0.38, 0.22))
	Prim.box_m(world, Vector3(2.9, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		Prim.tex_mat("wood_planks", Color(1.0, 0.86, 0.62), Vector2(2, 1)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.3, 0.2, 0.1), 36)

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.6)
	var mat := Prim.tex_mat("wood_planks", Color(0.94, 0.8, 0.58), Vector2(2, 0.6))
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.13, 0.95, 0.13), pos + Vector3(0, 0.47, 0), mat)
	for hy in [0.7, 0.36]:
		var rail := Prim.box_m(world, Vector3(length, 0.11, 0.08),
			(from + to) / 2.0 + Vector3(0, hy, 0), mat)
		rail.rotation.y = -atan2(dir.z, dir.x)

static func _house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color) -> void:
	# Casa do oasis: paredes de adobe, cupula, toldo listrado, janelas
	# quentes e vasos com flores.
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	var adobe := Prim.tex_mat("plaster", Color(1.06, 0.9, 0.72), Vector2(2.4, 1.6))
	Prim.box_m(house, Vector3(4.6, 2.6, 3.9), Vector3(0, 1.3, 0), adobe)
	Prim.box_m(house, Vector3(4.85, 0.32, 4.15), Vector3(0, 2.72, 0),
		_sandstone_mat())
	var dome := Prim.sphere_m(house, 1.85, Vector3(0, 2.85, 0),
		Prim.tex_mat("roof_tiles", accent, Vector2(3, 1.6)))
	dome.scale = Vector3(1.08, 0.72, 0.92)
	Prim.sphere(house, 0.17, Vector3(0, 4.32, 0), Color(0.95, 0.78, 0.3), 0.8)
	Prim.cone(house, 0.09, 0.5, Vector3(0, 4.62, 0), Color(0.95, 0.78, 0.3))
	Prim.box_m(house, Vector3(1.0, 1.9, 0.14), Vector3(-0.9, 0.95, 1.99),
		Prim.tex_mat("wood_planks", Color(0.56, 0.38, 0.24), Vector2(0.8, 1.4)))
	Prim.sphere(house, 0.07, Vector3(-0.55, 0.95, 2.09),
		Color(0.95, 0.78, 0.3), 0.5)
	for wx in [0.95, -1.95]:
		Prim.box_m(house, Vector3(0.78, 0.85, 0.12), Vector3(wx, 1.6, 1.99),
			Prim.gloss_mat(Color(1, 0.82, 0.45), 0.25, 0.0, 1.1))
		Prim.box(house, Vector3(0.9, 0.12, 0.18), Vector3(wx, 2.1, 2.0), accent)
	# Toldo listrado sobre a porta.
	for i in range(4):
		var stripe := Prim.box(house, Vector3(0.52, 0.08, 1.25),
			Vector3(-1.68 + i * 0.52, 2.24, 2.45),
			accent if i % 2 == 0 else Color(0.98, 0.94, 0.84))
		stripe.rotation.x = deg_to_rad(18)
	for vx in [-2.05, 1.75]:
		Prim.cylinder_m(house, 0.3, 0.22, 0.55, Vector3(vx, 0.28, 2.15),
			Prim.tex_mat("plaster", Color(0.88, 0.5, 0.34), Vector2(1.4, 1)))
		Prim.sphere(house, 0.3, Vector3(vx, 0.72, 2.15), Color(0.3, 0.78, 0.42))
		Prim.sphere(house, 0.09, Vector3(vx + 0.16, 0.92, 2.3),
			Color(1, 0.55, 0.65), 0.5)
	Prim.soft_disc(house, 3.1, Vector3(0, 0.04, 0), 0.18)
	Prim.static_box(house, Vector3(4.8, 2.7, 4.1), Vector3(0, 1.35, 0),
		Color(0, 0, 0, 0))

static func _oasis(world: Node3D) -> void:
	# Lago do oasis a oeste da vila: agua turquesa, areia clara, juncos.
	var lake_center := Vector3(-17, 0, 54)
	var shore := Prim.cylinder_m(world, 8.6, 9.4, 0.14,
		lake_center + Vector3(0, 0.07, 0),
		Prim.tex_mat("plaster", Color(1.1, 0.96, 0.74), Vector2(5, 5)))
	shore.scale.z = 0.78
	var water := Prim.cylinder_m(world, 7.4, 7.4, 0.16,
		lake_center + Vector3(0, 0.13, 0),
		Prim.tex_mat("water", Color(0.45, 0.95, 1.02), Vector2(3, 3),
			0.1, 0.9, 0.22))
	water.scale.z = 0.78
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		var pos := lake_center + Vector3(sin(angle) * 8.3, 0, cos(angle) * 6.5)
		var reed := Prim.cone(world, 0.09, rng.randf_range(0.8, 1.3),
			pos + Vector3(0, 0.55, 0), Color(0.3, 0.8, 0.45))
		reed.rotation.z = deg_to_rad(rng.randf_range(-10, 10))
		if i % 4 == 0:
			Prim.sphere(world, 0.11, pos + Vector3(0.14, 1.12, 0),
				Color(1, 0.72, 0.82), 0.6)
	for spec in [[Vector3(-25, 0, 46), 1.15, 7.0], [Vector3(-24, 0, 62), 1.0, -8.0],
			[Vector3(-10, 0, 45), 1.05, 5.0], [Vector3(-9, 0, 64), 0.95, -6.0],
			[Vector3(-18, 0, 43), 0.9, 9.0]]:
		_palm(world, spec[0], spec[1], spec[2])
	Prim.ambient_particles(world, "BrilhoOasis", lake_center + Vector3(0, 1.0, 0),
		Vector3(6.5, 0.7, 5), Color(0.75, 1, 0.98, 0.85),
		26, 2.6, Vector3(0.25, 0.32, 0), Vector3.ZERO, 0.05)
	# Casas de cupula, forja do Karim e banca da Yasmin.
	_house(world, Vector3(12, 0, 47), deg_to_rad(-12), Color(0.18, 0.68, 0.72))
	_house(world, Vector3(13, 0, 65), deg_to_rad(168), Color(0.85, 0.42, 0.32))
	_house(world, Vector3(-12, 0, 68), deg_to_rad(158), Color(0.48, 0.4, 0.82))
	var forge := Node3D.new()
	forge.position = Vector3(-7.5, 0, 47.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.2, 1.7, 1.6), Vector3(0, 0.85, 0),
		_sandstone_mat(Color(1.22, 0.94, 0.66)))
	Prim.box(forge, Vector3(1.1, 0.85, 0.2), Vector3(0, 0.7, 0.82),
		Color(1, 0.5, 0.16), 1.6)
	Prim.cone_m(forge, 0.4, 0.9, Vector3(0, 0.75, 0.86),
		Prim.gloss_mat(Color(1, 0.78, 0.3), 0.3, 0.0, 1.8))
	Prim.cylinder_m(forge, 0.3, 0.38, 1.8, Vector3(0.7, 2.4, -0.3),
		_sandstone_mat())
	Prim.ambient_particles(forge, "FagulhasForjaSahr", Vector3(0, 1.3, 0.8),
		Vector3(0.4, 0.4, 0.3), Color(1, 0.72, 0.35, 0.95),
		16, 1.1, Vector3(0, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.6, 1.6)
	forge_light.light_color = Color(1, 0.66, 0.36)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.1
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-5.6, 0.25, 50.6),
		Color(0.38, 0.4, 0.48))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-5.6, 0.62, 50.6),
		Color(0.62, 0.66, 0.74))
	# Banca da Yasmin: balcao, toldo listrado e mercadorias coloridas.
	Prim.box_m(world, Vector3(2.6, 0.95, 0.95), Vector3(8.5, 0.48, 64.2),
		Prim.tex_mat("wood_planks", Color(0.96, 0.78, 0.54), Vector2(2, 1)))
	for i in range(5):
		Prim.box(world, Vector3(0.58, 0.1, 1.7),
			Vector3(7.35 + i * 0.58, 2.42, 64.2),
			Color(0.9, 0.42, 0.3) if i % 2 == 0 else Color(0.98, 0.94, 0.84))
	for sx in [-1.2, 1.2]:
		Prim.cylinder(world, 0.05, 0.05, 2.4, Vector3(8.5 + sx, 1.2, 64.2),
			Color(0.5, 0.36, 0.2))
	for spec in [[Vector3(7.9, 1.12, 64.1), Color(1, 0.72, 0.3)],
			[Vector3(8.5, 1.12, 64.2), Color(0.45, 0.9, 0.95)],
			[Vector3(9.1, 1.12, 64.1), Color(0.95, 0.5, 0.65)]]:
		Prim.cone_m(world, 0.17, 0.42, spec[0],
			Prim.gloss_mat(spec[1], 0.2, 0.0, 0.9))
	# Fogueira/cha central + tapetes coloridos da praca.
	var fire := Node3D.new()
	fire.position = Vector3(0, 0, 54)
	world.add_child(fire)
	for i in range(7):
		var stone := Prim.sphere(fire, 0.26,
			Vector3(sin(i * TAU / 7.0) * 0.95, 0.16, cos(i * TAU / 7.0) * 0.95),
			Color(0.78, 0.62, 0.46))
		stone.scale.y = 0.7
	Prim.cone_m(fire, 0.42, 1.0, Vector3(0, 0.72, 0),
		Prim.gloss_mat(Color(1, 0.52, 0.18), 0.3, 0.0, 1.7))
	Prim.cone_m(fire, 0.26, 0.72, Vector3(0, 0.68, 0),
		Prim.gloss_mat(Color(1, 0.85, 0.4), 0.3, 0.0, 1.9))
	Prim.ambient_particles(fire, "FagulhasSahr", Vector3(0, 1.0, 0),
		Vector3(0.35, 0.4, 0.35), Color(1, 0.75, 0.4, 0.95),
		18, 1.1, Vector3(0.25, 0.95, 0), Vector3.ZERO, 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.9, 0)
	light.light_color = Color(1, 0.72, 0.42)
	light.omni_range = 14.0
	light.light_energy = 1.1
	fire.add_child(light)
	for spec in [[Vector3(-3.4, 0.06, 58), Color(0.85, 0.36, 0.34)],
			[Vector3(3.6, 0.06, 50), Color(0.2, 0.66, 0.7)],
			[Vector3(-3.2, 0.06, 50.5), Color(0.55, 0.44, 0.86)]]:
		var rug := Prim.quad_m(world, Vector2(3.2, 2.2), spec[0],
			Prim.tex_mat("cloth", spec[1], Vector2(2.4, 1.6)))
		rug.rotation.x = deg_to_rad(-90)
	# Caixotes, jarros e sacos de tamaras.
	for spec in [[Vector3(6.4, 0.43, 57.5), 0.85], [Vector3(6.4, 1.2, 57.5), 0.7],
			[Vector3(-6.2, 0.43, 60), 0.85], [Vector3(12.5, 0.43, 58), 0.85]]:
		Prim.box_m(world, Vector3.ONE * spec[1], spec[0],
			Prim.tex_mat("wood_planks", Color(0.9, 0.72, 0.5), Vector2(1.4, 1.4)))
	for pos in [Vector3(-4.6, 0.55, 63.5), Vector3(13.4, 0.55, 59.5),
			Vector3(-13.5, 0.55, 59)]:
		Prim.cylinder_m(world, 0.34, 0.48, 1.1, pos,
			Prim.tex_mat("plaster", Color(0.9, 0.52, 0.34), Vector2(1.6, 1.2)))
		Prim.torus_m(world, 0.3, 0.4, pos + Vector3(0, 0.52, 0),
			Prim.tex_mat("cloth", Color(0.2, 0.66, 0.7), Vector2(2, 0.6))) \
			.rotation.x = deg_to_rad(90)
	_fence(world, Vector3(-15, 0, 46), Vector3(-4, 0, 46))
	_fence(world, Vector3(4, 0, 46), Vector3(15, 0, 46))
	_fence(world, Vector3(15, 0, 46), Vector3(15, 0, 68))
	for pos in [Vector3(-4, 0, 48), Vector3(4, 0, 48), Vector3(-4, 0, 66),
			Vector3(4, 0, 66), Vector3(13, 0, 56), Vector3(-8, 0, 56)]:
		_lantern(world, pos, Color(1, 0.78, 0.42))
	_sign(world, Vector3(3.2, 0, 63), "Vila do Oásis")
	_sign(world, Vector3(-3.4, 0, 42), "← Dunas · Cânion")
	_sign(world, Vector3(3.4, 0, 30), "Palmeiral →")
	_sign(world, Vector3(-3.4, 0, -14), "← Lago de Miragem")
	_sign(world, Vector3(3.4, 0, -22), "Pirâmide →")
	_sign(world, Vector3(3.4, 0, -46), "Arena do Guardião ↑")

static func _palm_grove(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31415
	var placed := 0
	var guard := 0
	while placed < 22 and guard < 300:
		guard += 1
		var pos := Vector3(rng.randf_range(28, 72), 0, rng.randf_range(8, 52))
		if absf(pos.z - 18.0) < 5.0 or absf(pos.z - 38.0) < 5.0 \
				or pos.distance_to(Vector3(44, 0, 30)) < 6.0:
			continue
		_palm(world, pos, rng.randf_range(0.85, 1.3),
			rng.randf_range(-9, 9))
		placed += 1
	# Poco de pedra e tapete de descanso no centro do palmeiral.
	Prim.cylinder_m(world, 1.05, 1.25, 0.85, Vector3(44, 0.42, 30),
		_sandstone_mat())
	Prim.cylinder(world, 0.85, 0.85, 0.1, Vector3(44, 0.88, 30),
		Color(0.35, 0.8, 0.92))
	for sx in [-1.15, 1.15]:
		Prim.cylinder(world, 0.06, 0.07, 2.1, Vector3(44 + sx, 1.05, 30),
			Color(0.52, 0.38, 0.22))
	Prim.box_m(world, Vector3(2.7, 0.14, 1.7), Vector3(44, 2.2, 30),
		Prim.tex_mat("roof_tiles", Color(0.85, 0.45, 0.3), Vector2(2.4, 1.4)))
	_sign(world, Vector3(40.5, 0, 34.5), "Palmeiral de Sahr")
	_lantern(world, Vector3(47.5, 0, 34.5), Color(1, 0.78, 0.42))

static func _obelisk(world: Node3D, pos: Vector3, height: float,
		broken := false) -> void:
	Prim.box_m(world, Vector3(1.5, 0.6, 1.5), pos + Vector3(0, 0.3, 0),
		_sandstone_mat())
	var shaft := Prim.box_m(world, Vector3(0.85, height, 0.85),
		pos + Vector3(0, 0.6 + height / 2, 0), _sandstone_mat(
			Color(1.04, 0.84, 0.6)))
	if broken:
		shaft.rotation.z = deg_to_rad(4)
	else:
		var tip := Prim.cone_m(world, 0.62, 0.95,
			pos + Vector3(0, 0.6 + height + 0.45, 0),
			Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.28, 0.65, 0.55))
		tip.rotation.y = deg_to_rad(45)
	Prim.box(world, Vector3(0.16, height * 0.62, 0.07),
		pos + Vector3(0, 0.6 + height * 0.48, 0.46), Color(0.2, 0.72, 0.78), 0.9)
	Prim.static_box(world, Vector3(1.1, height, 1.1),
		pos + Vector3(0, height / 2, 0), Color(0, 0, 0, 0))

static func _pyramid_ruins(world: Node3D) -> void:
	var center := Vector3(46, 0, -30)
	Prim.cylinder_m(world, 15.5, 16.5, 0.3, center + Vector3(0, 0.15, 0),
		Prim.tex_mat("cobble", Color(1.34, 1.08, 0.78), Vector2(7, 7)))
	# Piramide escalonada original (degraus de arenito + topo dourado).
	var steps := 6
	for i in range(steps):
		var size := 17.0 - i * 2.45
		Prim.box_m(world, Vector3(size, 1.55, size),
			center + Vector3(0, 0.95 + i * 1.5, -3.0),
			_sandstone_mat(Color(1.36, 1.08, 0.76).darkened(i * 0.022)))
	Prim.cone_m(world, 1.35, 1.7, center + Vector3(0, 10.35, -3.0),
		Prim.gloss_mat(Color(0.97, 0.8, 0.32), 0.25, 0.7, 0.75)) \
		.rotation.y = deg_to_rad(45)
	Prim.sphere(world, 0.42, center + Vector3(0, 11.55, -3.0),
		Color(1, 0.85, 0.4), 1.3)
	# Entrada escura com moldura e disco solar.
	Prim.box(world, Vector3(2.5, 3.3, 0.5), center + Vector3(0, 1.95, 5.65),
		Color(0.1, 0.08, 0.12))
	for sx in [-1.55, 1.55]:
		Prim.box_m(world, Vector3(0.6, 3.9, 0.7),
			center + Vector3(sx, 2.25, 5.65), _sandstone_mat())
	Prim.box_m(world, Vector3(3.9, 0.62, 0.75), center + Vector3(0, 4.45, 5.65),
		_sandstone_mat())
	var sun := Prim.cylinder_m(world, 0.72, 0.72, 0.18,
		center + Vector3(0, 5.35, 5.7),
		Prim.gloss_mat(Color(0.97, 0.8, 0.32), 0.25, 0.65, 0.9))
	sun.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		var wing := Prim.sphere(world, 0.85,
			center + Vector3(sx * 1.35, 5.35, 5.65),
			Color(0.2, 0.72, 0.78), 0.55, 0.92)
		wing.scale = Vector3(1.35, 0.32, 0.18)
		wing.rotation.z = deg_to_rad(-sx * 14)
	Prim.static_box(world, Vector3(17.5, 9.5, 17.5),
		center + Vector3(0, 4.6, -3.0), Color(0, 0, 0, 0))
	# Obeliscos, pilares quebrados e esfinges pequenas de pedra.
	_obelisk(world, center + Vector3(-11.5, 0, 9), 6.4)
	_obelisk(world, center + Vector3(11.5, 0, 9), 5.2, true)
	_obelisk(world, center + Vector3(-13, 0, -8), 4.4, true)
	for spec in [[Vector3(-9, 0, 2), 3.4], [Vector3(9.5, 0, 1), 4.6],
			[Vector3(-7, 0, -12), 2.6], [Vector3(8, 0, -13), 3.8]]:
		var pos: Vector3 = center + spec[0]
		var h: float = spec[1]
		Prim.cylinder_m(world, 0.55, 0.7, h, pos + Vector3(0, h / 2, 0),
			_sandstone_mat())
		Prim.box_m(world, Vector3(1.5, 0.4, 1.5), pos + Vector3(0, h + 0.2, 0),
			_sandstone_mat())
		Prim.static_box(world, Vector3(1.3, h, 1.3), pos + Vector3(0, h / 2, 0),
			Color(0, 0, 0, 0))
	_sign(world, center + Vector3(-6.5, 0, 13.5), "Ruínas da Pirâmide")
	_lantern(world, center + Vector3(-5, 0, 11), Color(1, 0.76, 0.4))
	_lantern(world, center + Vector3(5, 0, 11), Color(1, 0.76, 0.4))

static func _crystal_cluster(world: Node3D, pos: Vector3, scale_f: float,
		color: Color) -> void:
	var cluster := Node3D.new()
	cluster.position = pos
	cluster.scale = Vector3.ONE * scale_f
	world.add_child(cluster)
	var mat := Prim.gloss_mat(color, 0.14, 0.0, 1.05, 0.95)
	for spec in [[Vector3(0, 0.9, 0), 0.42, 1.9, 0.0],
			[Vector3(0.55, 0.6, 0.25), 0.3, 1.25, -16.0],
			[Vector3(-0.5, 0.5, -0.2), 0.26, 1.05, 14.0],
			[Vector3(0.15, 0.42, -0.5), 0.22, 0.85, 8.0]]:
		var crystal := Prim.cone_m(cluster, spec[1], spec[2], spec[0], mat)
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(cluster, 0.14, Vector3(0, 1.95, 0), color.lightened(0.3), 1.4)
	Prim.soft_disc(cluster, 0.95, Vector3(0, 0.04, 0), 0.18)

static func _canyon(world: Node3D) -> void:
	# Canion de arenito a oeste: paredes em faixas com passagem central.
	var rng := RandomNumberGenerator.new()
	rng.seed = 60606
	for side in [-1.0, 1.0]:
		for i in range(7):
			var z: float = -58.0 + i * 8.5
			var x: float = -50.0 + side * (10.5 + rng.randf_range(-1.2, 1.2))
			_mesa(world, Vector3(x, 0, z), rng.randf_range(5.5, 7.5),
				rng.randf_range(11.0, 17.0))
	# Arco natural de pedra sobre a entrada sul do canion.
	for sx in [-4.6, 4.6]:
		Prim.box_m(world, Vector3(1.7, 6.4, 1.7), Vector3(-50 + sx, 3.2, -14),
			_sandstone_mat(Color(1.26, 0.94, 0.62)))
		Prim.static_box(world, Vector3(1.9, 6.4, 1.9),
			Vector3(-50 + sx, 3.2, -14), Color(0, 0, 0, 0))
	var arch := Prim.torus_m(world, 3.7, 4.7, Vector3(-50, 6.2, -14),
		_sandstone_mat(Color(1.32, 1.02, 0.7)))
	arch.scale = Vector3(1, 0.72, 0.42)
	_crystal_cluster(world, Vector3(-55.5, 0, -26), 1.15, Color(1, 0.72, 0.3))
	_crystal_cluster(world, Vector3(-44.5, 0, -40), 1.0, Color(1, 0.82, 0.42))
	_crystal_cluster(world, Vector3(-53, 0, -50), 0.85, Color(0.98, 0.62, 0.35))
	_sign(world, Vector3(-44.5, 0, -10.5), "Cânion de Arenito")
	_lantern(world, Vector3(-45.5, 0, -16), Color(1, 0.76, 0.4))
	_lantern(world, Vector3(-54.5, 0, -16), Color(1, 0.76, 0.4))

static func _mirage_lake(world: Node3D) -> void:
	# Lago de miragem: brilho azul translucido sobre a areia seca,
	# tremulando com particulas de calor — bonito e misterioso.
	var center := Vector3(-10, 0, -50)
	var glow := Prim.cylinder_m(world, 9.5, 10.5, 0.12,
		center + Vector3(0, 0.06, 0),
		Prim.gloss_mat(Color(0.55, 0.9, 1), 0.12, 0.0, 0.75, 0.5))
	glow.scale.z = 0.72
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inner := Prim.cylinder_m(world, 6.8, 6.8, 0.14,
		center + Vector3(0, 0.1, 0),
		Prim.tex_mat("water", Color(0.6, 0.96, 1.05), Vector2(3, 3),
			0.1, 0.62, 0.35))
	inner.scale.z = 0.72
	inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.ambient_particles(world, "MiragemCalor", center + Vector3(0, 0.7, 0),
		Vector3(8, 0.8, 5.5), Color(0.85, 0.97, 1, 0.65),
		34, 2.2, Vector3(0.5, 0.75, 0), Vector3.ZERO, 0.07, true, 26.0)
	for spec in [[Vector3(-20, 0, -43), 1.0, 8.0], [Vector3(0.5, 0, -44), 0.9, -7.0],
			[Vector3(-19, 0, -58), 0.85, -9.0]]:
		_palm(world, spec[0], spec[1], spec[2])
	_crystal_cluster(world, center + Vector3(7.5, 0, -4), 0.8,
		Color(0.62, 0.92, 1))
	_sign(world, center + Vector3(6.5, 0, 8.5), "Lago de Miragem")
	_lantern(world, center + Vector3(-8, 0, 7.5), Color(0.7, 0.94, 1))

static func _guardian_arena(world: Node3D) -> void:
	var center := Vector3(8, 0, -62)
	Prim.cylinder_m(world, 13.5, 14.5, 0.34, center + Vector3(0, 0.17, 0),
		Prim.tex_mat("cobble", Color(1.36, 1.1, 0.8), Vector2(7, 7)))
	Prim.torus_m(world, 10.6, 11.0, center + Vector3(0, 0.42, 0),
		Prim.gloss_mat(Color(0.97, 0.8, 0.32), 0.25, 0.55, 0.9))
	Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.4, 0),
		Prim.gloss_mat(Color(0.2, 0.74, 0.8), 0.25, 0.3, 0.85))
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 13.2, 0, cos(angle) * 13.2)
		if i % 2 == 0:
			_crystal_cluster(world, pos, 0.9 + (i % 3) * 0.18,
				Color(1, 0.74, 0.32))
		else:
			_obelisk(world, pos, 3.6)
	for sx in [-5.5, 5.5]:
		var pole_pos := center + Vector3(sx, 0, 13.5)
		Prim.cylinder(world, 0.07, 0.09, 5.2, pole_pos + Vector3(0, 2.6, 0),
			Color(0.46, 0.34, 0.2))
		Prim.box_m(world, Vector3(1.35, 2.3, 0.1),
			pole_pos + Vector3(0, 3.7, 0),
			Prim.tex_mat("cloth", Color(0.16, 0.62, 0.68), Vector2(1.4, 2.2)))
		var disc := Prim.cylinder(world, 0.34, 0.34, 0.08,
			pole_pos + Vector3(0, 4.0, 0.09), Color(0.97, 0.82, 0.36))
		disc.rotation.x = deg_to_rad(90)
		Prim.cone_m(world, 0.2, 0.5, pole_pos + Vector3(0, 5.45, 0),
			Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.3, 0.6, 0.6))
		var brazier := center + Vector3(sx * 0.72, 0, 15.5)
		Prim.cylinder_m(world, 0.34, 0.2, 1.0, brazier + Vector3(0, 0.5, 0),
			Prim.gloss_mat(Color(0.55, 0.45, 0.32), 0.35, 0.65))
		Prim.cone_m(world, 0.34, 0.8, brazier + Vector3(0, 1.32, 0),
			Prim.gloss_mat(Color(1, 0.58, 0.22), 0.3, 0.0, 1.7))
		Prim.ambient_particles(world, "FagulhasBraseiroSahr",
			brazier + Vector3(0, 1.6, 0), Vector3(0.3, 0.35, 0.3),
			Color(1, 0.72, 0.38, 0.95), 12, 1.0,
			Vector3(0.3, 0.9, 0), Vector3.ZERO, 0.05)
	_sign(world, center + Vector3(-7.5, 0, 16.5), "Arena do Guardião")

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.9, 4.5, 0.42, Vector3(0, 0.21, 0),
		_sandstone_mat())
	for sx in [-2.0, 2.0]:
		Prim.box_m(portal, Vector3(0.9, 5.8, 0.9), Vector3(sx, 2.9, 0),
			_sandstone_mat(Color(1.36, 1.08, 0.76)))
		Prim.box(portal, Vector3(0.16, 3.6, 0.07), Vector3(sx, 2.9, 0.48),
			color, 1.15)
		var tip := Prim.cone_m(portal, 0.42, 0.95, Vector3(sx, 6.25, 0),
			Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.26, 0.65, 0.65))
		tip.rotation.y = deg_to_rad(45)
	Prim.box_m(portal, Vector3(5.0, 0.85, 1.0), Vector3(0, 6.05, 0),
		_sandstone_mat(Color(1.36, 1.08, 0.76)))
	var sun := Prim.cylinder_m(portal, 0.55, 0.55, 0.16, Vector3(0, 6.05, 0.55),
		Prim.gloss_mat(Color(0.97, 0.82, 0.36), 0.25, 0.6, 0.95))
	sun.rotation.x = deg_to_rad(90)
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0), color, 1.35)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0), color, 1.05, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalSahr", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.45, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 0.95
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 7.45, 0),
		Color(1, 0.92, 0.74), 46)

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
	# Faixa dourada na cintura + lenco leve (roupa do deserto).
	Prim.torus_m(npc, 0.26, 0.38, Vector3(0, 1.02, 0),
		Prim.tex_mat("cloth", Color(0.95, 0.78, 0.32), Vector2(3, 0.7))) \
		.rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.24)
	Prim.sphere(npc, 0.34, Vector3(0, 1.88, 0), Color(0.9, 0.68, 0.5))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.02, -0.05), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.88, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.87, 0.345),
			Color(0.42, 0.26, 0.14), 0.45)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.92, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.76, 0.27),
			Color(1, 0.58, 0.55), 0.0, 0.6)
		blush.scale = Vector3(1.15, 0.55, 0.35)
	match style:
		"guia":
			# Turbante teal com joia solar + cajado de palmeira.
			var turban := Prim.torus_m(npc, 0.26, 0.42, Vector3(0, 2.18, 0),
				Prim.tex_mat("cloth", Color(0.16, 0.66, 0.7), Vector2(3, 1)))
			turban.rotation.x = deg_to_rad(90)
			Prim.sphere(npc, 0.3, Vector3(0, 2.3, 0), Color(0.2, 0.72, 0.76)) \
				.scale.y = 0.72
			Prim.sphere(npc, 0.1, Vector3(0, 2.2, 0.4),
				Color(1, 0.8, 0.35), 1.2)
			Prim.cylinder_m(npc, 0.032, 0.04, 1.55, Vector3(0.48, 0.95, 0.14),
				Prim.tex_mat("bark", Color(0.82, 0.64, 0.44), Vector2(1, 2)))
			Prim.sphere(npc, 0.13, Vector3(0.48, 1.85, 0.14),
				Color(1, 0.78, 0.35), 1.3)
		"ferreiro":
			# Barba cheia + avental + martelo (como os outros ferreiros).
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.62, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.05, 0.34),
				Prim.tex_mat("leather", Color(0.52, 0.36, 0.22), Vector2(1.4, 1.6)))
			var wrap := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.92, 0.86, 0.72), Vector2(3, 0.8)))
			wrap.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.48, 1.0, 0.18),
				Color(0.58, 0.42, 0.26)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.6, 1.44, 0.18),
				Color(0.55, 0.58, 0.66))
		"mercadora":
			# Veu coral com moeda dourada + bolsa de cristais.
			var veil := Prim.cone_m(npc, 0.47, 0.85, Vector3(0, 2.28, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.24, 0.36),
				Color(0.97, 0.82, 0.36), 1.1)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.48, 0.92, 0.12),
				Prim.tex_mat("leather", Color(0.64, 0.44, 0.26), Vector2(1.4, 1.4)))
			Prim.cone_m(npc, 0.13, 0.34, Vector3(-0.48, 1.3, 0.12),
				Prim.gloss_mat(Color(1, 0.74, 0.32), 0.18, 0.0, 1.0))
	Prim.label3d(npc, npc_name, Vector3(0, 2.95, 0), Color(1, 0.94, 0.8), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.45, 0), Color(1, 0.9, 0.5), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["amira"], "Amira, Guia do Oásis",
		Color(0.16, 0.62, 0.68), Color(0.16, 0.1, 0.08), "🧭", "guia")
	_chibi(world, NPCS["karim"], "Karim, Ferreiro de Sahr",
		Color(0.72, 0.42, 0.24), Color(0.2, 0.13, 0.1), "🔨", "ferreiro")
	_chibi(world, NPCS["yasmin"], "Yasmin, a Mercadora",
		Color(0.88, 0.44, 0.4), Color(0.24, 0.14, 0.1), "🪙", "mercadora")

static func _ambience(world: Node3D) -> void:
	# Ondas de calor subindo das zonas (a tempestade de areia que segue
	# o jogador vem do WeatherSystem). Poucas particulas por centro.
	for center in [Vector3(0, 1.6, 56), Vector3(-40, 1.8, 14),
			Vector3(46, 2.0, -30), Vector3(8, 2.0, -62),
			Vector3(-50, 1.8, -34), Vector3(44, 1.6, 30)]:
		Prim.ambient_particles(world, "CalorSahr", center,
			Vector3(14, 1.6, 14), Color(1, 0.88, 0.62, 0.55),
			26, 2.6, Vector3(0.7, 0.85, 0.2), Vector3.ZERO, 0.06,
			true, 24.0)
	# Lampioes ao longo do caminho principal.
	for lz in [38.0, 22.0, 6.0, -10.0, -26.0, -42.0]:
		for sx in [-3.4, 3.4]:
			_lantern(world, Vector3(sx, 0, lz), Color(1, 0.8, 0.46))
