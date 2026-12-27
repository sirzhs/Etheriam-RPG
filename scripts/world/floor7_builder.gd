class_name Floor7Builder
extends RefCounted
## Andar 7 — Arquipelago Celeste (v0.14.0): ilhas flutuantes sobre um
## mar de nuvens, ligadas por pontes de madeira e corda com correntes
## de vento suaves (visual + empurrao leve ao longo da ponte), vila
## celeste, jardins do vento, observatorio, cristais flutuantes,
## ninho das harpias e arena do Guardiao Celeste. Cair nao pune: o
## main devolve o jogador a ilha segura mais proxima, sem perder
## progresso. Arte original, organizado, Compatibility/OpenGL.
## Deslocado em +3000 no X; construido sob demanda (boot leve).

const OFFSET := Vector3(3000, 0, 0)
const SPAWN := Vector3(0, 1.0, 66)
const PORTAL_POS := Vector3(0, 0, 74)
const PORTAL8_POS := Vector3(8, 0, -88)
const NPC_POS := Vector3(4.5, 0, 58)
const MAP_HALF := 100.0
## Ilhas: [centro local, raio_x, raio_z, nome]. O topo fica em y=0.
const ISLANDS := [
	[Vector3(0, 0, 58), 21.0, 20.0, "Vila Celeste"],
	[Vector3(0, 0, 14), 16.0, 15.0, "Ilha das Correntes"],
	[Vector3(-48, 0, 16), 19.0, 17.0, "Jardins do Vento"],
	[Vector3(48, 0, 16), 19.0, 17.0, "Observatório"],
	[Vector3(-48, 0, -34), 19.0, 17.0, "Cristais Flutuantes"],
	[Vector3(48, 0, -34), 19.0, 17.0, "Ninho das Harpias"],
	[Vector3(0, 0, -28), 13.0, 12.0, "Ilha do Limiar"],
	[Vector3(8, 0, -64), 17.0, 15.0, "Arena do Guardião"],
	[Vector3(8, 0, -88), 9.0, 8.0, "Portal do Andar 8"],
]
## Pontes de corda: [de, para] (centros das ilhas; o tabuleiro
## atravessa o vao e entra um pouco em cada ilha).
const BRIDGES := [
	[Vector3(0, 0, 58), Vector3(0, 0, 14)],
	[Vector3(0, 0, 14), Vector3(-48, 0, 16)],
	[Vector3(0, 0, 14), Vector3(48, 0, 16)],
	[Vector3(-48, 0, 16), Vector3(-48, 0, -34)],
	[Vector3(48, 0, 16), Vector3(48, 0, -34)],
	[Vector3(0, 0, 14), Vector3(0, 0, -28)],
	[Vector3(0, 0, -28), Vector3(8, 0, -64)],
	[Vector3(8, 0, -64), Vector3(8, 0, -88)],
]
## Correntes de vento: [posicao local, raio, direcao, forca]. O
## empurrao e gentil e sempre ao longo da ponte (nunca para fora).
const WIND_ZONES := [
	[Vector3(0, 0, 33), 6.5, Vector3(0, 0, -1), 1.5],
	[Vector3(-24, 0, 15), 6.5, Vector3(-1, 0, 0), 1.4],
	[Vector3(24, 0, 15), 6.5, Vector3(1, 0, 0), 1.4],
	[Vector3(0, 0, -7), 6.5, Vector3(0, 0, -1), 1.5],
	[Vector3(-48, 0, -9), 6.5, Vector3(0, 0, -1), 1.4],
	[Vector3(48, 0, -9), 6.5, Vector3(0, 0, -1), 1.4],
]
const ZONES := {
	"vila_celeste": Vector3(0, 0, 58), "ilha_correntes": Vector3(0, 0, 14),
	"jardins_vento": Vector3(-48, 0, 16), "observatorio": Vector3(48, 0, 16),
	"cristais_flutuantes": Vector3(-48, 0, -34),
	"ninho_harpias": Vector3(48, 0, -34), "limiar": Vector3(0, 0, -28),
	"arena_guardiao": Vector3(8, 0, -64), "portal7": PORTAL_POS,
	"portal8": PORTAL8_POS,
}
const NPCS := {
	"aurora": NPC_POS, "icaro": Vector3(-7.5, 0, 52),
	"luma": Vector3(8.5, 0, 62), "teo": Vector3(44, 0, 22),
}

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "ArquipelagoCeleste"
	world.position = OFFSET
	root.add_child(world)
	_cloud_sea(world)
	for spec in ISLANDS:
		_island(world, spec[0], float(spec[1]), float(spec[2]))
	for spec in BRIDGES:
		_rope_bridge(world, spec[0], spec[1])
	_wind_currents(world)
	_village(world)
	_gardens(world)
	_observatory(world)
	_crystal_island(world)
	_harpy_nest(world)
	_threshold(world)
	_guardian_arena(world)
	_portal(world, PORTAL_POS, "Portal — Terras de Ignis\n(Andar 6)",
		Color(1, 0.62, 0.3), "PortalRing7Retorno")
	_portal(world, PORTAL8_POS, "Portal — Andar 8",
		Color(0.72, 0.62, 1), "PortalRing8")
	_sign(world, PORTAL8_POS + Vector3(4.6, 0, 4.6),
		"Selado: o Guardião Celeste guarda a passagem")
	_npcs(world)
	_ambience(world)
	var zones: Dictionary = {}
	for key in ZONES.keys():
		zones[key] = ZONES[key] + OFFSET
	var npcs: Dictionary = {}
	for key in NPCS.keys():
		npcs[key] = NPCS[key] + OFFSET
	var islands: Array = []
	var safe_points: Array = []
	for spec in ISLANDS:
		islands.append({"pos": (spec[0] as Vector3) + OFFSET,
			"rx": float(spec[1]), "rz": float(spec[2]),
			"nome": str(spec[3])})
		safe_points.append((spec[0] as Vector3) + OFFSET + Vector3(0, 1, 0))
	var bridges: Array = []
	for spec in BRIDGES:
		var a: Vector3 = (spec[0] as Vector3) + OFFSET
		var b: Vector3 = (spec[1] as Vector3) + OFFSET
		bridges.append({"a": a, "b": b, "largura": 3.4})
		safe_points.append((a + b) / 2.0 + Vector3(0, 1, 0))
	var wind: Array = []
	for spec in WIND_ZONES:
		wind.append({"pos": (spec[0] as Vector3) + OFFSET,
			"raio": float(spec[1]), "dir": spec[2],
			"forca": float(spec[3])})
	return {"spawn": SPAWN + OFFSET, "npc_pos": NPC_POS + OFFSET,
		"portal_pos": PORTAL_POS + OFFSET,
		"portal8_pos": PORTAL8_POS + OFFSET, "map_half": MAP_HALF,
		"zones": zones, "npcs": npcs, "rio_x": 99999.0,
		"islands": islands, "bridges": bridges, "wind_zones": wind,
		"safe_points": safe_points,
		"portals": [
			{"id": "portal_f7_retorno", "pos": PORTAL_POS + OFFSET,
				"rotulo": "Portal — Ignis"},
			{"id": "portal_f7_f8", "pos": PORTAL8_POS + OFFSET,
				"rotulo": "Portal — Andar 8"}],
		"root": world}

# ------------------------------------------------------------ materiais
static func _grass_mat(tint := Color(0.52, 0.86, 0.58)) -> Material:
	return Prim.tex_mat("grass", tint, Vector2(10, 10))

static func _rock_mat(tint := Color(0.78, 0.74, 0.72)) -> Material:
	return Prim.tex_mat("rock", tint, Vector2(3, 2.4))

static func _marble_mat(tint := Color(0.96, 0.94, 0.9)) -> Material:
	return Prim.tex_mat("cobble", tint, Vector2(3, 3), 0.0, 1.0, 0.55)

static func _wood_mat(tint := Color(0.78, 0.58, 0.4)) -> Material:
	return Prim.tex_mat("wood_planks", tint, Vector2(2.4, 1.2))

static func _gold_mat() -> Material:
	return Prim.gloss_mat(Color(0.95, 0.78, 0.32), 0.28, 0.65, 0.45)

static func _crystal_mat(color := Color(0.55, 0.9, 1)) -> Material:
	return Prim.gloss_mat(color, 0.15, 0.0, 1.05, 0.94)

# ------------------------------------------------------------ base
static func _cloud_sea(world: Node3D) -> void:
	# Mar de nuvens bem abaixo das ilhas: disco macio + tufos
	# arredondados em dois niveis (sem colisao; cair e protegido).
	var sea := Prim.cylinder_m(world, 150.0, 150.0, 1.2,
		Vector3(0, -16.5, -6),
		Prim.tex_mat("cloth", Color(0.94, 0.97, 1), Vector2(24, 24),
			0.0, 0.96))
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rng := RandomNumberGenerator.new()
	rng.seed = 71414
	for i in range(64):
		var pos := Vector3(rng.randf_range(-118, 118),
			rng.randf_range(-15.5, -10.5), rng.randf_range(-122, 106))
		var puff := Prim.sphere_m(world, rng.randf_range(4.5, 10.0), pos,
			Prim.tex_mat("cloth",
				Color(0.97, 0.98, 1) if i % 3 else Color(0.88, 0.93, 1),
				Vector2(3, 2), 0.0, 0.94))
		puff.scale = Vector3(rng.randf_range(1.2, 1.9), 0.36,
			rng.randf_range(0.9, 1.4))
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Ilhotas distantes decorativas com cristal/arvore (profundidade).
	for spec in [[Vector3(-92, -3, 52), 7.0], [Vector3(94, -2, 44), 8.0],
			[Vector3(-96, -4, -52), 6.0], [Vector3(92, -3, -70), 7.5],
			[Vector3(-70, 2, -96), 5.5], [Vector3(66, 3, -100), 6.5],
			[Vector3(0, 4, -118), 7.0]]:
		_island(world, spec[0], float(spec[1]), float(spec[1]) * 0.85, false)
		_sky_crystal(world, (spec[0] as Vector3) + Vector3(0, 0.4, 0), 1.5)
		_sky_tree(world, (spec[0] as Vector3) + Vector3(2.4, 0.2, 1.2), 1.1)

static func _island(world: Node3D, center: Vector3, rx: float,
		rz: float, collide := true) -> void:
	# Topo gramado eliptico + saia de rocha afunilando para baixo +
	# ponta de cristal: a silhueta classica de ilha flutuante.
	var top := Prim.cylinder_m(world, 1.0, 0.96, 0.7,
		center + Vector3(0, -0.35, 0), _grass_mat())
	top.scale = Vector3(rx, 1.0, rz)
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rim := Prim.torus_m(world, 0.94, 1.0, center + Vector3(0, 0.02, 0),
		_marble_mat(Color(0.9, 0.92, 0.88)))
	rim.scale = Vector3(rx, rz, 0.32)
	rim.rotation.x = deg_to_rad(90)
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var skirt := Prim.cylinder_m(world, 0.92, 0.34, 6.5,
		center + Vector3(0, -3.9, 0), _rock_mat())
	skirt.scale = Vector3(rx, 1.0, rz)
	skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tip := Prim.cone_m(world, 0.34, 5.5, center + Vector3(0, -9.6, 0),
		_rock_mat(Color(0.68, 0.64, 0.66)))
	tip.scale = Vector3(rx, 1.0, rz)
	tip.rotation.x = deg_to_rad(180)
	tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.sphere(world, 0.5, center + Vector3(0, -12.6, 0),
		Color(0.62, 0.92, 1), 1.3)
	if collide:
		# Colisao eliptica aproximada por caixa central + 4 caixas
		# menores nos eixos: anda-se ate perto da borda sem cair por
		# um canto invisivel; a borda de verdade e o vazio.
		Prim.static_box(world, Vector3(rx * 1.62, 0.5, rz * 1.62),
			center + Vector3(0, -0.26, 0), Color(0, 0, 0, 0))
		Prim.static_box(world, Vector3(rx * 1.92, 0.5, rz * 0.9),
			center + Vector3(0, -0.26, 0), Color(0, 0, 0, 0))
		Prim.static_box(world, Vector3(rx * 0.9, 0.5, rz * 1.92),
			center + Vector3(0, -0.26, 0), Color(0, 0, 0, 0))
	# Cristais e flores na borda (leitura da beira da ilha).
	var rng := RandomNumberGenerator.new()
	rng.seed = int(center.x * 7.0 + center.z * 13.0 + 700.0)
	for i in range(10):
		var angle := TAU * float(i) / 10.0 + rng.randf_range(-0.12, 0.12)
		var pos := center + Vector3(sin(angle) * rx * 0.9, 0,
			cos(angle) * rz * 0.9)
		if i % 3 == 0:
			_sky_crystal(world, pos, rng.randf_range(0.45, 0.75))
		elif i % 3 == 1:
			_sky_flower(world, pos, rng.randf_range(0.8, 1.2))
		else:
			var rock := Prim.sphere_m(world, rng.randf_range(0.35, 0.6),
				pos + Vector3(0, 0.22, 0), _marble_mat())
			rock.scale.y = 0.72

static func _rope_bridge(world: Node3D, from: Vector3, to: Vector3) -> void:
	# Ponte de tabuas com cordas e postes, levemente arqueada, com
	# colisao plana por cima (andar montado tambem funciona).
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var yaw := -atan2(dir.z, dir.x)
	var mid := (from + to) / 2.0
	var deck := Prim.box_m(world, Vector3(length, 0.22, 3.4),
		mid + Vector3(0, -0.11, 0), _wood_mat())
	deck.rotation.y = yaw
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.static_box(world, Vector3(length, 0.5, 3.4),
		mid + Vector3(0, -0.26, 0), Color(0, 0, 0, 0), yaw)
	var perp := Vector3(-dir.normalized().z, 0, dir.normalized().x)
	var steps := int(length / 2.6)
	for i in range(steps + 1):
		var t := float(i) / maxf(float(steps), 1.0)
		var pos := from + dir * t
		var arch := sin(t * PI) * 0.35
		var plank := Prim.box_m(world, Vector3(0.32, 0.1, 3.55),
			pos + Vector3(0, 0.05 + arch * 0.3, 0),
			_wood_mat(Color(0.86, 0.66, 0.46) if i % 2 == 0
				else Color(0.74, 0.54, 0.38)))
		plank.rotation.y = yaw
		plank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for side in [-1.0, 1.0]:
			var edge := pos + perp * float(side) * 1.62
			if i % 2 == 0:
				Prim.cylinder_m(world, 0.07, 0.09, 1.25,
					edge + Vector3(0, 0.62 + arch * 0.3, 0),
					_wood_mat(Color(0.58, 0.42, 0.3)))
				Prim.sphere(world, 0.11,
					edge + Vector3(0, 1.34 + arch * 0.3, 0),
					Color(0.72, 0.94, 1), 1.35)
			# Bandeirinhas coloridas na corda (festa celeste).
			if i % 3 == 1:
				var flag_colors := [Color(0.38, 0.78, 0.95),
					Color(0.98, 0.72, 0.36), Color(0.95, 0.55, 0.68),
					Color(0.55, 0.9, 0.66)]
				var flag := Prim.box(world, Vector3(0.5, 0.62, 0.05),
					edge + Vector3(0, 0.82 + arch * 0.3, 0),
					flag_colors[i % 4])
				flag.rotation.y = yaw
	for side in [-1.0, 1.0]:
		for hy in [1.22, 0.78]:
			var rope := Prim.box_m(world, Vector3(length, 0.07, 0.07),
				mid + perp * float(side) * 1.62 + Vector3(0, hy, 0),
				Prim.tex_mat("cloth", Color(0.88, 0.78, 0.56),
					Vector2(18, 0.6)))
			rope.rotation.y = yaw
			rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _wind_currents(world: Node3D) -> void:
	# Fitas translucidas + particulas soprando na direcao do empurrao.
	for spec in WIND_ZONES:
		var pos: Vector3 = spec[0]
		var dir: Vector3 = spec[2]
		var yaw := atan2(dir.x, dir.z)
		for lane in [-1.0, 0.0, 1.0]:
			var perp := Vector3(-dir.z, 0, dir.x) * float(lane) * 1.05
			var ribbon := Prim.box(world, Vector3(0.55, 0.06, 9.5),
				pos + perp + Vector3(0, 0.55 + absf(float(lane)) * 0.35, 0),
				Color(0.72, 0.94, 1), 0.85, 0.34)
			ribbon.rotation.y = yaw
			ribbon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Prim.ambient_particles(world, "CorrenteVento",
			pos + Vector3(0, 1.1, 0), Vector3(2.6, 0.9, 2.6),
			Color(0.82, 0.96, 1, 0.92), 30, 1.7,
			dir * 5.2 + Vector3(0, 0.35, 0), Vector3.ZERO, 0.06,
			true, 14.0)
		Prim.label3d(world, "💨", pos + Vector3(0, 2.6, 0),
			Color(0.82, 0.96, 1), 72)

# ------------------------------------------------------------ decoracao
static func _sky_crystal(world: Node3D, pos: Vector3, scale_f: float,
		color := Color(0.55, 0.9, 1)) -> void:
	var crystal := Node3D.new()
	crystal.position = pos
	crystal.scale = Vector3.ONE * scale_f
	world.add_child(crystal)
	var mat := _crystal_mat(color)
	var mat2 := _crystal_mat(color.lightened(0.22))
	for spec in [[Vector3(0, 0.9, 0), 0.36, 1.8, 0.0, mat],
			[Vector3(0.48, 0.62, 0.24), 0.25, 1.2, -17.0, mat2],
			[Vector3(-0.45, 0.54, -0.2), 0.21, 1.0, 15.0, mat]]:
		var shard := Prim.cone_m(crystal, spec[1], spec[2], spec[0], spec[4])
		shard.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(crystal, 0.12, Vector3(0, 1.9, 0), Color(1, 0.96, 0.78), 1.5)
	Prim.soft_disc(crystal, 0.8, Vector3(0, 0.04, 0), 0.18)

static func _floating_crystal(world: Node3D, pos: Vector3,
		scale_f: float, color := Color(0.62, 0.88, 1)) -> void:
	# Cristal solto flutuando ao redor das ilhas (sem colisao).
	var crystal := Node3D.new()
	crystal.position = pos
	crystal.scale = Vector3.ONE * scale_f
	crystal.rotation.z = deg_to_rad(randf_range(-14, 14))
	world.add_child(crystal)
	var main := Prim.cone_m(crystal, 0.42, 2.1, Vector3(0, 0.4, 0),
		_crystal_mat(color))
	main.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var under := Prim.cone_m(crystal, 0.42, 1.5, Vector3(0, -1.35, 0),
		_crystal_mat(color.darkened(0.12)))
	under.rotation.x = deg_to_rad(180)
	under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.sphere(crystal, 0.14, Vector3(0, 1.62, 0),
		Color(1, 0.96, 0.8), 1.5)
	Prim.ambient_particles(crystal, "BrilhoCristal", Vector3.ZERO,
		Vector3(0.7, 1.0, 0.7), Color(0.78, 0.94, 1, 0.9),
		10, 1.8, Vector3(0.2, 0.5, 0), Vector3.ZERO, 0.045)

static func _sky_flower(world: Node3D, pos: Vector3, scale_f: float) -> void:
	var flower := Node3D.new()
	flower.position = pos
	flower.scale = Vector3.ONE * scale_f
	world.add_child(flower)
	var leaf := Prim.tex_mat("foliage", Color(0.42, 0.85, 0.55),
		Vector2(1.5, 1.5))
	var bush := Prim.sphere_m(flower, 0.5, Vector3(0, 0.36, 0), leaf)
	bush.scale = Vector3(1.25, 0.72, 1.1)
	var petal_colors := [Color(1, 0.62, 0.78), Color(0.72, 0.88, 1),
		Color(1, 0.88, 0.5), Color(0.86, 0.72, 1)]
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		Prim.sphere(flower, 0.11,
			Vector3(sin(angle) * 0.52, 0.66, cos(angle) * 0.48),
			petal_colors[i % 4], 0.75)
	Prim.sphere(flower, 0.1, Vector3(0, 0.78, 0), Color(1, 0.95, 0.72), 0.9)

static func _sky_tree(world: Node3D, pos: Vector3, scale_f: float,
		leaf_color := Color(0.45, 0.88, 0.62)) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * scale_f
	world.add_child(tree)
	var bark := Prim.tex_mat("bark", Color(0.62, 0.5, 0.42), Vector2(1.2, 2.2))
	Prim.cylinder_m(tree, 0.2, 0.42, 3.1, Vector3(0, 1.55, 0), bark)
	for i in range(3):
		var angle := TAU * float(i) / 3.0 + 0.4
		var branch := Prim.cylinder_m(tree, 0.05, 0.12, 1.6,
			Vector3(sin(angle) * 0.62, 3.15, cos(angle) * 0.62), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 46.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 46.0)
	var leaf := Prim.tex_mat("foliage", leaf_color, Vector2(2, 1.8))
	for spec in [[Vector3(0, 4.15, 0), 1.5], [Vector3(1.05, 3.55, 0.3), 1.0],
			[Vector3(-1.0, 3.65, -0.25), 1.05], [Vector3(0.25, 3.4, 0.95), 0.9]]:
		var crown := Prim.sphere_m(tree, spec[1], spec[0], leaf)
		crown.scale.y = 0.82
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		Prim.sphere(tree, 0.13,
			Vector3(sin(angle) * 1.35, 3.85 + (i % 2) * 0.45,
				cos(angle) * 1.2),
			Color(1, 0.72, 0.82) if i % 2 == 0 else Color(0.78, 0.92, 1),
			0.85)
	Prim.soft_disc(tree, 1.25, Vector3(0, 0.04, 0), 0.2)
	Prim.static_box(tree, Vector3(0.9, 2.4, 0.9), Vector3(0, 1.2, 0),
		Color(0, 0, 0, 0))

static func _lantern(parent: Node3D, pos: Vector3, color: Color) -> void:
	Prim.cylinder_m(parent, 0.06, 0.08, 2.6, pos + Vector3(0, 1.3, 0),
		_marble_mat(Color(0.82, 0.84, 0.88)))
	Prim.sphere(parent, 0.24, pos + Vector3(0, 2.72, 0), color, 1.6)
	Prim.cone_m(parent, 0.44, 0.38, pos + Vector3(0, 3.08, 0),
		Prim.tex_mat("roof_tiles", Color(0.36, 0.62, 0.92), Vector2(2, 1)))
	Prim.sphere(parent, 0.1, pos + Vector3(0, 3.34, 0),
		Color(1, 0.88, 0.52), 1.0)

static func _sign(world: Node3D, pos: Vector3, text: String) -> void:
	Prim.cylinder(world, 0.06, 0.08, 1.9, pos + Vector3(0, 0.95, 0),
		Color(0.52, 0.42, 0.34))
	Prim.box_m(world, Vector3(3.6, 0.62, 0.12), pos + Vector3(0, 1.72, 0),
		_wood_mat(Color(0.95, 0.88, 0.72)))
	Prim.label3d(world, text, pos + Vector3(0, 1.72, 0.1),
		Color(0.2, 0.3, 0.44), 34)

static func _path(world: Node3D, from: Vector3, to: Vector3,
		width := 3.6) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var mid := (from + to) / 2.0
	var yaw := -atan2(dir.z, dir.x)
	var deck := Prim.box_m(world, Vector3(length, 0.1, width),
		mid + Vector3(0, 0.05, 0), _marble_mat(Color(0.93, 0.92, 0.86)))
	deck.rotation.y = yaw
	deck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var steps := int(length / 3.2)
	for i in range(steps + 1):
		var t := float(i) / maxf(float(steps), 1.0)
		var pos := from + dir * t
		for side in [-1.0, 1.0]:
			var perp: Vector3 = Vector3(-dir.normalized().z, 0,
				dir.normalized().x) * float(side) * (width / 2.0 - 0.2)
			var dot := Prim.sphere(world, 0.1, pos + perp + Vector3(0, 0.14, 0),
				Color(0.72, 0.94, 1), 1.2)
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _fence(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.6)
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.13, 0.95, 0.13), pos + Vector3(0, 0.47, 0),
			_wood_mat(Color(0.92, 0.9, 0.86)))
	for hy in [0.7, 0.36]:
		var rail := Prim.box_m(world, Vector3(length, 0.11, 0.08),
			(from + to) / 2.0 + Vector3(0, hy, 0),
			_wood_mat(Color(0.92, 0.9, 0.86)))
		rail.rotation.y = -atan2(dir.z, dir.x)

# ------------------------------------------------------------ zonas
static func _sky_house(world: Node3D, pos: Vector3, rot_y: float,
		accent: Color, roof: Color) -> void:
	# Casa da vila celeste: parede clara, telhado azul/rosa, cristal
	# no beiral e fumaca macia de nuvem.
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	Prim.box_m(house, Vector3(5.4, 0.3, 4.7), Vector3(0, 0.15, 0),
		_marble_mat())
	Prim.box_m(house, Vector3(4.6, 2.7, 3.9), Vector3(0, 1.65, 0),
		Prim.tex_mat("plaster", Color(0.97, 0.95, 0.9), Vector2(2.4, 1.6)))
	Prim.box_m(house, Vector3(4.8, 0.32, 4.1), Vector3(0, 2.95, 0),
		Prim.tex_mat("cloth", accent, Vector2(3, 0.8)))
	var roof_mesh := Prim.prism_m(house, Vector3(5.3, 1.8, 4.6),
		Vector3(0, 4.0, 0),
		Prim.tex_mat("roof_tiles", roof, Vector2(3, 1.8)))
	roof_mesh.rotation.y = deg_to_rad(90)
	Prim.box_m(house, Vector3(0.16, 0.16, 4.7), Vector3(0, 4.92, 0),
		_gold_mat())
	Prim.box_m(house, Vector3(0.98, 1.95, 0.14), Vector3(-0.85, 1.28, 2.0),
		_wood_mat(Color(0.5, 0.62, 0.88)))
	Prim.sphere(house, 0.07, Vector3(-0.5, 1.28, 2.1),
		Color(0.95, 0.78, 0.3), 0.6)
	for wx in [0.95, -1.85]:
		Prim.box_m(house, Vector3(0.8, 0.88, 0.12), Vector3(wx, 1.95, 2.0),
			Prim.gloss_mat(Color(0.78, 0.94, 1), 0.22, 0.0, 1.15))
		Prim.box(house, Vector3(0.94, 0.12, 0.18), Vector3(wx, 2.46, 2.02),
			accent)
	Prim.cylinder_m(house, 0.26, 0.34, 1.5, Vector3(1.5, 4.6, -0.8),
		_marble_mat())
	Prim.ambient_particles(house, "NuvemCasa", Vector3(1.5, 5.6, -0.8),
		Vector3(0.3, 0.35, 0.3), Color(0.97, 0.98, 1, 0.7),
		12, 2.4, Vector3(0.5, 0.8, 0), Vector3.ZERO, 0.11, true, 22.0)
	_sky_crystal(house, Vector3(1.95, 2.9, 2.05), 0.55)
	for vx in [-2.2, 2.0]:
		Prim.cylinder_m(house, 0.28, 0.2, 0.5, Vector3(vx, 0.55, 2.15),
			Prim.tex_mat("plaster", Color(0.72, 0.82, 0.95), Vector2(1.4, 1)))
		_sky_flower(house, Vector3(vx, 0.72, 2.15), 0.55)
	Prim.soft_disc(house, 3.3, Vector3(0, 0.04, 0), 0.18)
	Prim.static_box(house, Vector3(4.8, 3.4, 4.1), Vector3(0, 1.7, 0),
		Color(0, 0, 0, 0))

static func _village(world: Node3D) -> void:
	var plaza := Prim.cylinder_m(world, 9.5, 10.0, 0.22,
		Vector3(0, 0.11, 56), _marble_mat(Color(0.94, 0.93, 0.88)))
	plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus_m(world, 7.6, 8.0, Vector3(0, 0.26, 56),
		_gold_mat())
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.22)
	_path(world, Vector3(0, 0, 74), Vector3(0, 0, 40))
	_sky_house(world, Vector3(13, 0, 46), deg_to_rad(-14),
		Color(0.42, 0.72, 0.98), Color(0.36, 0.62, 0.94))
	_sky_house(world, Vector3(14, 0, 66), deg_to_rad(166),
		Color(0.95, 0.62, 0.74), Color(0.88, 0.5, 0.66))
	_sky_house(world, Vector3(-13, 0, 46), deg_to_rad(12),
		Color(0.55, 0.88, 0.72), Color(0.34, 0.72, 0.62))
	# Forja do Icaro: marmore, fogo azul de cristal e bigorna.
	var forge := Node3D.new()
	forge.position = Vector3(-7.5, 0.2, 47.5)
	world.add_child(forge)
	Prim.box_m(forge, Vector3(2.3, 1.8, 1.7), Vector3(0, 0.9, 0),
		_marble_mat(Color(0.86, 0.88, 0.92)))
	Prim.box(forge, Vector3(1.15, 0.9, 0.2), Vector3(0, 0.72, 0.87),
		Color(0.45, 0.82, 1), 1.6)
	Prim.cone_m(forge, 0.42, 0.95, Vector3(0, 0.78, 0.92),
		Prim.gloss_mat(Color(0.82, 0.96, 1), 0.3, 0.0, 1.8))
	Prim.cylinder_m(forge, 0.3, 0.38, 1.9, Vector3(0.7, 2.5, -0.3),
		_marble_mat())
	Prim.ambient_particles(forge, "FagulhasForjaCeleste",
		Vector3(0, 1.4, 0.85), Vector3(0.4, 0.4, 0.3),
		Color(0.78, 0.94, 1, 0.95), 16, 1.1,
		Vector3(0.2, 1.0, 0.25), Vector3.ZERO, 0.05)
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(0, 1.7, 1.7)
	forge_light.light_color = Color(0.62, 0.88, 1)
	forge_light.omni_range = 12.0
	forge_light.light_energy = 1.0
	forge.add_child(forge_light)
	Prim.box(world, Vector3(0.95, 0.5, 0.55), Vector3(-5.6, 0.45, 50.6),
		Color(0.42, 0.48, 0.6))
	Prim.box(world, Vector3(1.2, 0.22, 0.42), Vector3(-5.6, 0.82, 50.6),
		Color(0.78, 0.84, 0.94))
	# Banca da Luma: toldo azul/branco e cristais celestes.
	Prim.box_m(world, Vector3(2.6, 0.95, 0.95), Vector3(8.5, 0.68, 64.2),
		_wood_mat())
	for i in range(5):
		Prim.box(world, Vector3(0.58, 0.1, 1.7),
			Vector3(7.35 + i * 0.58, 2.62, 64.2),
			Color(0.36, 0.66, 0.95) if i % 2 == 0
				else Color(0.97, 0.96, 0.9))
	for sx in [-1.2, 1.2]:
		Prim.cylinder(world, 0.05, 0.05, 2.4, Vector3(8.5 + sx, 1.4, 64.2),
			Color(0.52, 0.44, 0.36))
	for spec in [[Vector3(7.9, 1.2, 64.1), Color(0.55, 0.9, 1)],
			[Vector3(8.5, 1.2, 64.2), Color(0.98, 0.82, 0.45)],
			[Vector3(9.1, 1.2, 64.1), Color(0.86, 0.72, 1)]]:
		_sky_crystal(world, spec[0], 0.5, spec[1])
	# Fonte de nuvem no centro da praca.
	var fountain := Node3D.new()
	fountain.position = Vector3(0, 0.2, 53)
	world.add_child(fountain)
	Prim.cylinder_m(fountain, 1.7, 1.9, 0.6, Vector3(0, 0.3, 0),
		_marble_mat())
	Prim.cylinder_m(fountain, 1.45, 1.45, 0.16, Vector3(0, 0.62, 0),
		Prim.tex_mat("water", Color(0.45, 0.82, 0.98), Vector2(2.4, 2.4),
			0.15, 0.9, 0.15))
	Prim.cylinder_m(fountain, 0.22, 0.34, 1.5, Vector3(0, 1.25, 0),
		_marble_mat())
	_sky_crystal(fountain, Vector3(0, 1.95, 0), 0.85)
	Prim.ambient_particles(fountain, "FonteCeleste", Vector3(0, 2.3, 0),
		Vector3(0.5, 0.4, 0.5), Color(0.78, 0.94, 1, 0.9),
		22, 1.3, Vector3(0, 1.1, 0), Vector3(0, -1.6, 0), 0.05)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.6, 0)
	light.light_color = Color(0.66, 0.9, 1)
	light.omni_range = 14.0
	light.light_energy = 1.0
	fountain.add_child(light)
	Prim.static_box(fountain, Vector3(3.4, 1.2, 3.4), Vector3(0, 0.6, 0),
		Color(0, 0, 0, 0))
	_sky_tree(world, Vector3(-15, 0, 62), 1.35, Color(0.55, 0.9, 0.68))
	_sky_tree(world, Vector3(16, 0, 56), 1.15, Color(0.95, 0.72, 0.82))
	_fence(world, Vector3(-16, 0, 45), Vector3(-4, 0, 45))
	_fence(world, Vector3(4, 0, 45), Vector3(16, 0, 45))
	for pos in [Vector3(-4, 0.2, 48), Vector3(4, 0.2, 48),
			Vector3(-4, 0.2, 66), Vector3(4, 0.2, 66),
			Vector3(13, 0.2, 56), Vector3(-8, 0.2, 56)]:
		_lantern(world, pos, Color(0.72, 0.94, 1))
	_sign(world, Vector3(3.2, 0.2, 63), "Vila Celeste")
	_sign(world, Vector3(-3.4, 0, 42), "Ponte das Correntes ↓")
	_sign(world, Vector3(3.4, 0, 70), "Portal — Ignis")

static func _gardens(world: Node3D) -> void:
	var center := Vector3(-48, 0, 16)
	_path(world, center + Vector3(16, 0, 0), center + Vector3(-14, 0, 0))
	_path(world, center + Vector3(0, 0, 14), center + Vector3(0, 0, -14))
	var rng := RandomNumberGenerator.new()
	rng.seed = 2717
	for i in range(26):
		var angle := rng.randf_range(0, TAU)
		var dist := rng.randf_range(4.0, 15.5)
		var pos := center + Vector3(sin(angle) * dist, 0, cos(angle) * dist)
		if absf(pos.x - center.x) < 3.0 or absf(pos.z - center.z) < 3.0:
			continue
		if i % 4 == 0:
			_sky_tree(world, pos, rng.randf_range(0.85, 1.25),
				Color(0.5, 0.9, 0.64) if i % 8 == 0
					else Color(0.95, 0.74, 0.84))
		elif i % 4 == 1:
			_sky_flower(world, pos, rng.randf_range(1.0, 1.6))
		elif i % 4 == 2:
			_sky_crystal(world, pos, rng.randf_range(0.55, 0.9),
				Color(0.62, 0.95, 0.78))
		else:
			# Cata-vento de jardim girando no visual (estatico, bonito).
			Prim.cylinder(world, 0.04, 0.05, 1.5, pos + Vector3(0, 0.75, 0),
				Color(0.6, 0.5, 0.4))
			for b in range(4):
				var blade := Prim.box(world, Vector3(0.16, 0.62, 0.04),
					pos + Vector3(sin(b * PI / 2.0) * 0.3, 1.62
						+ cos(b * PI / 2.0) * 0.3, 0.06),
					Color(0.98, 0.78, 0.42) if b % 2 == 0
						else Color(0.55, 0.85, 0.98))
				blade.rotation.z = b * PI / 2.0 + 0.5
	# Arco de flores na entrada da ponte.
	for sx in [-2.6, 2.6]:
		Prim.cylinder_m(world, 0.14, 0.18, 4.2,
			center + Vector3(15, 2.1, sx), _marble_mat())
		_sky_flower(world, center + Vector3(15, 3.6, sx), 1.1)
	var arch := Prim.torus_m(world, 2.3, 2.65, center + Vector3(15, 4.2, 0),
		Prim.tex_mat("foliage", Color(0.5, 0.88, 0.6), Vector2(3, 1)))
	arch.scale = Vector3(1, 0.6, 0.4)
	arch.rotation.y = deg_to_rad(90)
	Prim.ambient_particles(world, "PetalasJardins", center + Vector3(0, 2.2, 0),
		Vector3(11, 2.0, 10), Color(1, 0.8, 0.88, 0.9),
		34, 3.6, Vector3(0.9, -0.35, 0.2), Vector3.ZERO, 0.07,
		false, 30.0)
	_sign(world, center + Vector3(11, 0, 3.4), "Jardins do Vento")
	_lantern(world, center + Vector3(11, 0, -3.4), Color(0.72, 0.94, 1))

static func _observatory(world: Node3D) -> void:
	var center := Vector3(48, 0, 16)
	_path(world, center + Vector3(-16, 0, 0), center + Vector3(13, 0, 0))
	_path(world, center + Vector3(0, 0, 13), center + Vector3(0, 0, -14))
	var platform := Prim.cylinder_m(world, 10.5, 11.2, 0.4,
		center + Vector3(3, 0.2, -3), _marble_mat(Color(0.92, 0.92, 0.9)))
	platform.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Torre do observatorio com cupula azul e telescopio dourado.
	var tower := Node3D.new()
	tower.position = center + Vector3(5, 0.4, -5)
	world.add_child(tower)
	Prim.cylinder_m(tower, 3.1, 3.6, 6.4, Vector3(0, 3.2, 0),
		Prim.tex_mat("plaster", Color(0.96, 0.94, 0.9), Vector2(3, 2.4)))
	Prim.torus_m(tower, 3.05, 3.4, Vector3(0, 6.45, 0), _gold_mat()) \
		.rotation.x = deg_to_rad(90)
	var dome := Prim.sphere_m(tower, 3.25, Vector3(0, 6.5, 0),
		Prim.tex_mat("roof_tiles", Color(0.3, 0.52, 0.92), Vector2(4, 2),
			0.0, 1.0, 0.5, 0.25))
	dome.scale.y = 0.78
	Prim.box_m(tower, Vector3(1.1, 2.2, 0.16), Vector3(0, 1.4, 3.45),
		_wood_mat(Color(0.42, 0.56, 0.88)))
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + 0.5
		Prim.box_m(tower, Vector3(0.7, 1.0, 0.14),
			Vector3(sin(angle) * 3.32, 3.9, cos(angle) * 3.32),
			Prim.gloss_mat(Color(0.82, 0.94, 1), 0.2, 0.0, 1.2)) \
			.rotation.y = angle
	# Telescopio apontando para o ceu.
	var scope := Node3D.new()
	scope.position = Vector3(1.6, 7.6, 1.2)
	scope.rotation.z = deg_to_rad(-38)
	scope.rotation.y = deg_to_rad(-24)
	tower.add_child(scope)
	Prim.cylinder_m(scope, 0.34, 0.46, 3.6, Vector3(0, 0, 0), _gold_mat())
	Prim.cylinder_m(scope, 0.5, 0.5, 0.5, Vector3(0, 1.95, 0),
		Prim.gloss_mat(Color(0.72, 0.92, 1), 0.15, 0.0, 1.1, 0.9))
	Prim.cylinder_m(scope, 0.16, 0.16, 0.7, Vector3(0, -2.0, 0),
		_marble_mat(Color(0.5, 0.54, 0.66)))
	Prim.sphere(tower, 0.34, Vector3(0, 9.35, 0), Color(1, 0.88, 0.5), 1.5)
	Prim.static_box(tower, Vector3(6.6, 6.8, 6.6), Vector3(0, 3.4, 0),
		Color(0, 0, 0, 0))
	# Esfera armilar + cartas celestes em pedestais.
	var armillary := Node3D.new()
	armillary.position = center + Vector3(-5, 0.4, 5)
	world.add_child(armillary)
	Prim.cylinder_m(armillary, 0.5, 0.7, 1.3, Vector3(0, 0.65, 0),
		_marble_mat())
	for i in range(3):
		var ring := Prim.torus_m(armillary, 1.15, 1.32,
			Vector3(0, 2.35, 0), _gold_mat())
		ring.rotation.x = deg_to_rad(i * 55.0)
		ring.rotation.y = deg_to_rad(i * 38.0)
	Prim.sphere(armillary, 0.42, Vector3(0, 2.35, 0),
		Color(0.45, 0.78, 0.98), 0.9)
	Prim.ambient_particles(armillary, "EstrelasObservatorio",
		Vector3(0, 2.4, 0), Vector3(1.5, 1.2, 1.5),
		Color(1, 0.94, 0.72, 0.92), 18, 2.2,
		Vector3(0.25, 0.4, 0), Vector3.ZERO, 0.05)
	for spec in [center + Vector3(-8, 0, -4), center + Vector3(-2, 0, 10),
			center + Vector3(11, 0, 5)]:
		_sky_crystal(world, spec, 0.9, Color(0.86, 0.76, 1))
	_sky_tree(world, center + Vector3(-11, 0, 8), 1.1,
		Color(0.72, 0.84, 0.98))
	_sign(world, center + Vector3(-11, 0, 3.4), "Observatório Celeste")
	_lantern(world, center + Vector3(-11, 0, -3.4), Color(0.86, 0.8, 1))
	_lantern(world, center + Vector3(10, 0.4, 3), Color(0.72, 0.94, 1))

static func _crystal_island(world: Node3D) -> void:
	var center := Vector3(-48, 0, -34)
	_path(world, center + Vector3(0, 0, 15), center + Vector3(0, 0, -13))
	var platform := Prim.cylinder_m(world, 12.5, 13.2, 0.34,
		center + Vector3(0, 0.17, 0), _marble_mat(Color(0.88, 0.92, 0.96)))
	platform.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus_m(world, 9.2, 9.6, center + Vector3(0, 0.4, 0),
		_crystal_mat(Color(0.62, 0.9, 1)))
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.2)
	# Cristal-mae gigante no centro + satelites flutuando ao redor.
	_sky_crystal(world, center + Vector3(0, 0.3, -3), 3.4,
		Color(0.58, 0.88, 1))
	for i in range(6):
		var angle := TAU * float(i) / 6.0 + 0.3
		_floating_crystal(world,
			center + Vector3(sin(angle) * 13.5, 3.4 + (i % 3) * 1.1,
				cos(angle) * 12.5),
			0.85 + (i % 3) * 0.3,
			Color(0.62, 0.9, 1) if i % 2 == 0 else Color(0.86, 0.74, 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 9097
	for i in range(14):
		var angle := rng.randf_range(0, TAU)
		var dist := rng.randf_range(5.5, 14.5)
		var pos := center + Vector3(sin(angle) * dist, 0.3,
			cos(angle) * dist)
		if i % 3 == 0:
			_sky_flower(world, pos, rng.randf_range(0.9, 1.3))
		else:
			_sky_crystal(world, pos, rng.randf_range(0.7, 1.5),
				Color(0.62, 0.9, 1) if i % 2 == 0
					else Color(0.9, 0.78, 1))
	Prim.ambient_particles(world, "MotasCristal", center + Vector3(0, 2.6, 0),
		Vector3(10, 2.4, 10), Color(0.78, 0.94, 1, 0.92),
		32, 3.0, Vector3(0.5, 0.55, 0.15), Vector3.ZERO, 0.055,
		true, 30.0)
	var light := OmniLight3D.new()
	light.position = center + Vector3(0, 4.2, -3)
	light.light_color = Color(0.62, 0.88, 1)
	light.omni_range = 17.0
	light.light_energy = 1.05
	world.add_child(light)
	_sign(world, center + Vector3(3.4, 0, 12), "Cristais Flutuantes")
	_lantern(world, center + Vector3(-3.4, 0, 12), Color(0.72, 0.94, 1))

static func _harpy_nest(world: Node3D) -> void:
	var center := Vector3(48, 0, -34)
	_path(world, center + Vector3(0, 0, 15), center + Vector3(0, 0, -13))
	var disc := Prim.cylinder_m(world, 11.5, 12.4, 0.32,
		center + Vector3(0, 0.16, 0),
		Prim.tex_mat("grass", Color(0.62, 0.86, 0.6), Vector2(8, 8)))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Ninho gigante de galhos e penas com ovos celestes.
	for i in range(16):
		var angle := TAU * float(i) / 16.0
		var pos := center + Vector3(sin(angle) * 8.6, 0.3,
			cos(angle) * 8.6)
		var branch := Prim.cylinder_m(world, 0.14, 0.24, 3.4, pos,
			Prim.tex_mat("bark", Color(0.58, 0.46, 0.38), Vector2(1, 2)))
		branch.rotation.z = deg_to_rad(sin(angle) * 68.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 68.0)
		if i % 3 == 0:
			var feather := Prim.sphere_m(world, 0.5,
				pos + Vector3(0, 0.9, 0),
				Prim.tex_mat("feather", Color(0.82, 0.92, 1),
					Vector2(1.4, 2)))
			feather.scale = Vector3(0.34, 1.5, 0.58)
			feather.rotation.z = deg_to_rad(sin(angle) * 26.0)
	for spec in [[Vector3(0, 0, 0), 1.2, Color(0.72, 0.9, 1)],
			[Vector3(2.5, 0, 1.3), 0.95, Color(0.95, 0.84, 0.92)],
			[Vector3(-2.4, 0, 1.1), 0.9, Color(0.82, 0.95, 0.86)],
			[Vector3(1.1, 0, -2.5), 0.85, Color(0.98, 0.92, 0.72)]]:
		var egg := Prim.sphere_m(world, spec[1],
			center + spec[0] + Vector3(0, spec[1] * 1.05 + 0.3, 0),
			Prim.tex_mat("scales", spec[2], Vector2(2.2, 2.2), 0.2))
		egg.scale.y = 1.3
		Prim.sphere(world, 0.15,
			center + spec[0] + Vector3(0.3, spec[1] * 1.95 + 0.3, 0.3),
			Color(1, 0.96, 0.8), 1.1)
	_sky_tree(world, center + Vector3(-12, 0, 6), 1.4,
		Color(0.6, 0.9, 0.7))
	_sky_tree(world, center + Vector3(12, 0, -5), 1.25,
		Color(0.95, 0.76, 0.86))
	Prim.ambient_particles(world, "PenasNinho", center + Vector3(0, 2.2, 0),
		Vector3(8, 1.8, 8), Color(0.92, 0.96, 1, 0.9),
		26, 3.2, Vector3(0.8, -0.4, 0.2), Vector3.ZERO, 0.07,
		false, 28.0)
	_sign(world, center + Vector3(3.4, 0, 12), "Ninho das Harpias")
	_lantern(world, center + Vector3(-3.4, 0, 12), Color(0.72, 0.94, 1))

static func _threshold(world: Node3D) -> void:
	# Ilha das Correntes + Ilha do Limiar: encruzilhada e antecamara.
	var hub := Vector3(0, 0, 14)
	_path(world, hub + Vector3(-14, 0, 0), hub + Vector3(14, 0, 0))
	_path(world, hub + Vector3(0, 0, 13), hub + Vector3(0, 0, -13))
	# Rosa dos ventos de marmore e ouro no cruzamento.
	Prim.cylinder_m(world, 3.4, 3.7, 0.24, hub + Vector3(0, 0.12, 0),
		_marble_mat())
	for i in range(4):
		var angle := TAU * float(i) / 4.0
		var point := Prim.cone_m(world, 0.55, 2.6,
			hub + Vector3(sin(angle) * 2.0, 0.3, cos(angle) * 2.0),
			_gold_mat())
		point.rotation.x = deg_to_rad(90)
		point.rotation.y = angle
		point.scale.y = 0.35
	_sky_crystal(world, hub + Vector3(0, 0.24, 0), 1.15)
	for spec in [hub + Vector3(-9, 0, 8), hub + Vector3(9, 0, 8),
			hub + Vector3(-9, 0, -8), hub + Vector3(9, 0, -8)]:
		_sky_tree(world, spec, 1.0, Color(0.58, 0.9, 0.68))
	_sign(world, hub + Vector3(-11, 0, 3.4), "← Jardins do Vento")
	_sign(world, hub + Vector3(11, 0, 3.4), "Observatório →")
	_sign(world, hub + Vector3(3.4, 0, -11), "Ilha do Limiar ↓")
	# Limiar: pilares partidos e estatua de serafim guardando a ponte.
	var limiar := Vector3(0, 0, -28)
	_path(world, limiar + Vector3(0, 0, 10), limiar + Vector3(2, 0, -10))
	for spec in [[Vector3(-7, 0, 4), 5.2], [Vector3(7, 0, 4), 4.1],
			[Vector3(-8, 0, -5), 3.4], [Vector3(8.5, 0, -6), 5.6]]:
		Prim.cylinder_m(world, 0.62, 0.78, spec[1],
			limiar + spec[0] + Vector3(0, spec[1] / 2.0, 0), _marble_mat())
		Prim.box_m(world, Vector3(1.7, 0.4, 1.7),
			limiar + spec[0] + Vector3(0, 0.2, 0), _marble_mat())
		_sky_crystal(world,
			limiar + spec[0] + Vector3(0, spec[1] + 0.1, 0), 0.6)
		Prim.static_box(world, Vector3(1.5, spec[1], 1.5),
			limiar + spec[0] + Vector3(0, spec[1] / 2.0, 0),
			Color(0, 0, 0, 0))
	_seraph_statue(world, limiar + Vector3(-4.5, 0, -2), 1.0)
	_seraph_statue(world, limiar + Vector3(5.5, 0, -3), 1.0)
	_sign(world, limiar + Vector3(3.4, 0, 8), "Arena do Guardião ↓")
	_lantern(world, limiar + Vector3(-3.4, 0, 8), Color(0.86, 0.8, 1))

static func _seraph_statue(world: Node3D, pos: Vector3,
		scale_f: float) -> void:
	var statue := Node3D.new()
	statue.position = pos
	statue.scale = Vector3.ONE * scale_f
	statue.rotation.y = deg_to_rad(180)
	world.add_child(statue)
	var stone := _marble_mat(Color(0.94, 0.93, 0.9))
	Prim.box_m(statue, Vector3(1.6, 0.7, 1.6), Vector3(0, 0.35, 0), stone)
	Prim.capsule_m(statue, 0.42, 1.9, Vector3(0, 1.75, 0), stone)
	Prim.sphere_m(statue, 0.36, Vector3(0, 2.95, 0), stone)
	Prim.torus_m(statue, 0.3, 0.4, Vector3(0, 3.48, 0), _gold_mat()) \
		.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		for i in range(3):
			var feather := Prim.sphere_m(statue, 0.62 - i * 0.1,
				Vector3(sx * (0.65 + i * 0.42), 2.55 - i * 0.34, -0.28),
				Prim.tex_mat("feather", Color(0.95, 0.96, 0.98),
					Vector2(1.4, 2)))
			feather.scale = Vector3(1.3, 0.36, 0.55)
			feather.rotation.z = deg_to_rad(-sx * (18 + i * 14))
	Prim.sphere(statue, 0.17, Vector3(0, 2.05, 0.42),
		Color(0.62, 0.9, 1), 1.3)
	Prim.static_box(statue, Vector3(1.5, 3.2, 1.5), Vector3(0, 1.6, 0),
		Color(0, 0, 0, 0))

static func _guardian_arena(world: Node3D) -> void:
	var center := Vector3(8, 0, -64)
	Prim.cylinder_m(world, 13.5, 14.2, 0.34, center + Vector3(0, 0.17, 0),
		_marble_mat(Color(0.93, 0.93, 0.9)))
	var ring := Prim.torus_m(world, 10.6, 11.0, center + Vector3(0, 0.42, 0),
		_gold_mat())
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.22)
	var inner := Prim.torus_m(world, 4.6, 5.0, center + Vector3(0, 0.4, 0),
		_crystal_mat(Color(0.72, 0.92, 1)))
	inner.rotation.x = deg_to_rad(90)
	inner.scale = Vector3(1, 1, 0.22)
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var pos := center + Vector3(sin(angle) * 13.0, 0, cos(angle) * 12.2)
		if i % 2 == 0:
			Prim.cylinder_m(world, 0.5, 0.66, 3.8 + (i % 3) * 0.8,
				pos + Vector3(0, 1.9 + (i % 3) * 0.4, 0), _marble_mat())
			_sky_crystal(world, pos + Vector3(0, 3.9 + (i % 3) * 0.8, 0),
				0.75)
		else:
			_floating_crystal(world, pos + Vector3(0, 2.8, 0), 0.95,
				Color(0.86, 0.76, 1))
	for sx in [-5.5, 5.5]:
		var pole_pos := center + Vector3(sx, 0, 13.0)
		Prim.cylinder_m(world, 0.07, 0.09, 5.2, pole_pos + Vector3(0, 2.6, 0),
			_marble_mat(Color(0.8, 0.84, 0.9)))
		Prim.box_m(world, Vector3(1.35, 2.3, 0.1),
			pole_pos + Vector3(0, 3.7, 0),
			Prim.tex_mat("cloth", Color(0.36, 0.62, 0.95), Vector2(1.4, 2.2)))
		Prim.sphere(world, 0.34, pole_pos + Vector3(0, 4.0, 0.12),
			Color(1, 0.9, 0.55), 1.2).scale = Vector3(1, 1, 0.3)
		Prim.sphere(world, 0.2, pole_pos + Vector3(0, 5.45, 0),
			Color(0.78, 0.94, 1), 1.3)
	_sign(world, center + Vector3(-7.5, 0, 15.5), "Arena do Guardião Celeste")
	_lantern(world, center + Vector3(7.5, 0, 14.5), Color(0.86, 0.8, 1))

static func _portal(world: Node3D, pos: Vector3, label: String,
		color: Color, ring_name: String) -> void:
	# Portal celeste: pilares de marmore, arco dourado e anel de luz.
	var portal := Node3D.new()
	portal.position = pos
	world.add_child(portal)
	Prim.cylinder_m(portal, 3.9, 4.5, 0.42, Vector3(0, 0.21, 0),
		_marble_mat())
	for sx in [-2.0, 2.0]:
		Prim.cylinder_m(portal, 0.42, 0.58, 6.2, Vector3(sx, 3.1, 0),
			_marble_mat())
		Prim.box(portal, Vector3(0.16, 3.8, 0.07), Vector3(sx, 2.9, 0.52),
			color, 1.2)
		_sky_crystal(portal, Vector3(sx, 6.15, 0), 0.62, color)
	var arch := Prim.torus_m(portal, 1.85, 2.2, Vector3(0, 5.9, 0),
		_gold_mat())
	arch.scale = Vector3(1, 0.55, 0.5)
	var ring := Prim.torus(portal, 1.6, 2.02, Vector3(0, 3.05, 0), color, 1.4)
	ring.name = ring_name
	var disc := Prim.sphere(portal, 1.55, Vector3(0, 3.05, 0), color, 1.1, 0.42)
	disc.scale = Vector3(1, 1.28, 0.16)
	Prim.ambient_particles(portal, "PortalCeleste", Vector3(0, 3.05, 0),
		Vector3(1.35, 1.8, 0.3), Color(color, 0.95),
		28, 1.6, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.06)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.4, 2)
	light.light_color = color
	light.omni_range = 12.0
	light.light_energy = 1.0
	portal.add_child(light)
	Prim.label3d(portal, label, Vector3(0, 7.9, 0),
		Color(0.96, 0.98, 1), 46)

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
		Prim.tex_mat("cloth", Color(0.92, 0.8, 0.48), Vector2(3, 0.7))) \
		.rotation.x = deg_to_rad(90)
	Prim.soft_disc(npc, 0.52, Vector3(0, 0.03, 0), 0.22)
	Prim.sphere(npc, 0.34, Vector3(0, 1.88, 0), Color(0.94, 0.72, 0.55))
	var hair := Prim.sphere(npc, 0.37, Vector3(0, 2.02, -0.05), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.88, 0.3),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var iris := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.87, 0.345),
			Color(0.2, 0.45, 0.85), 0.45)
		iris.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.92, 0.38),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.07, Vector3(sx * 0.22, 1.76, 0.27),
			Color(1, 0.62, 0.62), 0.0, 0.6)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Asinhas celestes de todos os moradores do arquipelago.
		var wing := Prim.sphere_m(npc, 0.34, Vector3(sx * 0.48, 1.42, -0.3),
			Prim.tex_mat("feather", Color(0.94, 0.97, 1), Vector2(1.4, 2)))
		wing.scale = Vector3(1.25, 0.4, 0.55)
		wing.rotation.z = deg_to_rad(sx * 30)
	match style:
		"guia":
			var hood := Prim.cone_m(npc, 0.48, 0.85, Vector3(0, 2.3, -0.06),
				Prim.tex_mat("cloth", Color(0.42, 0.72, 0.98),
					Vector2(2, 1.4)))
			hood.rotation.z = deg_to_rad(-7)
			Prim.sphere(npc, 0.1, Vector3(0, 2.24, 0.38),
				Color(0.78, 0.94, 1), 1.3)
			Prim.cylinder_m(npc, 0.032, 0.04, 1.65, Vector3(0.48, 0.95, 0.14),
				Prim.tex_mat("bark", Color(0.62, 0.5, 0.42), Vector2(1, 2)))
			Prim.cone_m(npc, 0.15, 0.42, Vector3(0.48, 1.98, 0.14),
				_crystal_mat())
		"ferreiro":
			var beard := Prim.sphere(npc, 0.3, Vector3(0, 1.62, 0.16),
				hair_color)
			beard.scale = Vector3(0.95, 1.25, 0.8)
			Prim.box_m(npc, Vector3(0.56, 0.85, 0.1), Vector3(0, 1.05, 0.34),
				Prim.tex_mat("leather", Color(0.48, 0.56, 0.72),
					Vector2(1.4, 1.6)))
			var band := Prim.torus_m(npc, 0.27, 0.4, Vector3(0, 2.16, 0),
				Prim.tex_mat("cloth", Color(0.42, 0.72, 0.98),
					Vector2(3, 0.8)))
			band.rotation.x = deg_to_rad(90)
			Prim.cylinder(npc, 0.035, 0.04, 0.85, Vector3(0.48, 1.0, 0.18),
				Color(0.56, 0.44, 0.32)).rotation.z = deg_to_rad(-16)
			Prim.box(npc, Vector3(0.34, 0.2, 0.2), Vector3(0.6, 1.44, 0.18),
				Color(0.78, 0.84, 0.94))
		"mercadora":
			var veil := Prim.cone_m(npc, 0.47, 0.85, Vector3(0, 2.28, -0.06),
				Prim.tex_mat("cloth", cloth.darkened(0.05), Vector2(2, 1.4)))
			veil.rotation.z = deg_to_rad(-6)
			Prim.sphere(npc, 0.09, Vector3(0, 2.24, 0.36),
				Color(1, 0.86, 0.5), 1.3)
			Prim.box_m(npc, Vector3(0.42, 0.5, 0.22), Vector3(-0.48, 0.92, 0.12),
				Prim.tex_mat("leather", Color(0.62, 0.5, 0.4),
					Vector2(1.4, 1.4)))
			Prim.cone_m(npc, 0.13, 0.36, Vector3(-0.48, 1.32, 0.12),
				_crystal_mat(Color(0.98, 0.82, 0.45)))
		"astronomo":
			var hat := Prim.cone_m(npc, 0.5, 1.05, Vector3(0, 2.5, -0.04),
				Prim.tex_mat("cloth", Color(0.3, 0.42, 0.88),
					Vector2(2, 1.6)))
			hat.rotation.z = deg_to_rad(-9)
			Prim.torus_m(npc, 0.4, 0.55, Vector3(0, 2.08, 0),
				Prim.tex_mat("cloth", Color(0.36, 0.52, 0.95),
					Vector2(3, 0.7))).rotation.x = deg_to_rad(90)
			for sx in [-0.22, 0.05, 0.28]:
				Prim.sphere(npc, 0.055, Vector3(sx, 2.42 + sx * 0.4, 0.34),
					Color(1, 0.92, 0.58), 1.2)
			Prim.box_m(npc, Vector3(0.46, 0.58, 0.12),
				Vector3(0.5, 1.05, 0.2),
				Prim.tex_mat("leather", Color(0.36, 0.46, 0.82),
					Vector2(1.4, 1.6)))
			Prim.sphere(npc, 0.09, Vector3(0.5, 1.18, 0.28),
				Color(0.78, 0.94, 1), 1.1)
	Prim.label3d(npc, npc_name, Vector3(0, 3.05, 0), Color(0.97, 0.98, 1), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.55, 0), Color(0.78, 0.94, 1), 80)

static func _npcs(world: Node3D) -> void:
	_chibi(world, NPCS["aurora"], "Aurora, Guia Celeste",
		Color(0.42, 0.72, 0.98), Color(0.92, 0.82, 0.55), "🧭", "guia")
	_chibi(world, NPCS["icaro"], "Ícaro, Ferreiro Celeste",
		Color(0.55, 0.62, 0.78), Color(0.42, 0.34, 0.28), "🔨", "ferreiro")
	_chibi(world, NPCS["luma"], "Luma, a Mercadora",
		Color(0.95, 0.66, 0.78), Color(0.5, 0.36, 0.62), "🪙", "mercadora")
	_chibi(world, NPCS["teo"], "Téo, o Astrônomo",
		Color(0.36, 0.5, 0.92), Color(0.3, 0.26, 0.4), "🔭", "astronomo")

static func _ambience(world: Node3D) -> void:
	# Motas de luz e penas ao vento por zona (modesto) + cristais
	# flutuantes ao redor das pontes principais.
	for center in [Vector3(0, 2.2, 58), Vector3(0, 2.2, 14),
			Vector3(-48, 2.2, 16), Vector3(48, 2.2, 16),
			Vector3(-48, 2.4, -34), Vector3(48, 2.2, -34),
			Vector3(8, 2.4, -64)]:
		Prim.ambient_particles(world, "MotasCelestes", center,
			Vector3(11, 2.2, 11), Color(0.86, 0.95, 1, 0.9),
			26, 3.4, Vector3(0.7, 0.35, 0.15), Vector3.ZERO, 0.055,
			true, 32.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1407
	for i in range(14):
		var angle := rng.randf_range(0, TAU)
		var dist := rng.randf_range(74.0, 104.0)
		_floating_crystal(world,
			Vector3(sin(angle) * dist, rng.randf_range(-2.0, 7.0),
				-8.0 + cos(angle) * dist),
			rng.randf_range(0.8, 1.7),
			Color(0.62, 0.9, 1) if i % 2 == 0 else Color(0.88, 0.78, 1))
	for pos in [Vector3(-3.2, 0, 38), Vector3(3.2, 0, 38),
			Vector3(-3.2, 0, -2), Vector3(3.2, 0, -2)]:
		_lantern(world, pos, Color(0.72, 0.94, 1))
