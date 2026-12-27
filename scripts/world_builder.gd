class_name WorldBuilder
extends RefCounted
## Constroi o Andar 1 — Vale do Despertar: vila inicial, campos, floresta,
## rio, portal para o Andar 2 (visual), NPC.
## v0.3.1: passe de beleza — inspiracao em MMORPG anime classico (chibi,
## cores vibrantes, vila viva e festiva), tudo original do ETHERIA.
## Beleza primeiro (pedido do Leon): arte aprovada e inspiracao, nao regra.

const SPAWN := Vector3(0, 1.0, 14)
const NPC_POS := Vector3(3.5, 0, 8)
const PORTAL_POS := Vector3(0, 0, -34)
## Mapa expandido v0.3.1: limites jogaveis +-108 (antes +-66) =
## 216x216 m contra 132x132 m (~2,7x a area), zonas organizadas.
const MAP_HALF := 108.0
const ZONES := {
	"vila": Vector3(0, 0, 8), "campos_sul": Vector3(0, 0, 62),
	"bosque_oeste": Vector3(-68, 0, 8), "prado_leste": Vector3(68, 0, 0),
	"lago_noroeste": Vector3(-62, 0, -58), "ruinas_nordeste": Vector3(64, 0, -56),
	"portal": PORTAL_POS,
}

# Paleta do design aprovado
const NAVY := Color(0.043, 0.114, 0.18)
const TEAL := Color(0.078, 0.72, 0.65)
const GOLD := Color(0.91, 0.72, 0.29)
const CREAM := Color(1.0, 0.96, 0.88)

static func build(root: Node3D) -> Dictionary:
	var world := Node3D.new()
	world.name = "ValeDoDespertar"
	root.add_child(world)
	_ground(world)
	_village(world)
	_nature(world)
	_portal(world)
	_npc(world)
	_village_npcs(world)
	_zones(world)
	_mountains(world)
	_ambience(world)
	return {"spawn": SPAWN, "npc_pos": NPC_POS, "portal_pos": PORTAL_POS,
		"map_half": MAP_HALF, "zones": ZONES, "rio_x": 34.0,
		"portals": [{"id": "portal_f1_f2", "pos": PORTAL_POS,
			"rotulo": "Portal — Floresta"}],
		"npcs": {"mira": NPC_POS, "breno": Vector3(-6.5, 0, 3.5),
			"lina": Vector3(7.5, 0, 14.5), "tomas": Vector3(-3.5, 0, 12.5)}}

static func _water_material() -> ShaderMaterial:
	# Agua animada simples, compativel com o renderer Compatibility.
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_disabled;
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 uv = UV * vec2(2.0, 26.0);
	vec3 a = texture(tex, uv + vec2(0.0, TIME * 0.035)).rgb;
	vec3 b = texture(tex, uv * 1.7 + vec2(0.13, -TIME * 0.022)).rgb;
	ALBEDO = mix(a, b, 0.45);
	float sparkle = smoothstep(0.93, 1.0, sin((UV.x * 90.0) + TIME * 2.2) * sin((UV.y * 420.0) - TIME * 3.1));
	ALBEDO += vec3(0.55, 0.75, 0.85) * sparkle;
	ALPHA = 0.88;
	ROUGHNESS = 0.12;
	SPECULAR = 0.85;
	EMISSION = ALBEDO * 0.14;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tex", load("res://assets/textures/water.png"))
	return m

static func _portal_material() -> ShaderMaterial:
	# Disco do portal: redemoinho de runas girando, bordas suaves.
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;
uniform sampler2D tex : source_color, repeat_disable, filter_linear_mipmap;
void fragment() {
	vec2 c = UV - vec2(0.5);
	float r = length(c) * 2.0;
	float ang = TIME * 0.25 + r * 1.6;
	float ca = cos(ang);
	float sa = sin(ang);
	vec2 ruv = mat2(vec2(ca, -sa), vec2(sa, ca)) * c + vec2(0.5);
	vec3 col = texture(tex, ruv).rgb;
	ALBEDO = col * 1.35;
	ALPHA = smoothstep(1.0, 0.72, r) * 0.92;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tex", load("res://assets/textures/portal.png"))
	return m

static func _ground(world: Node3D) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	world.add_child(body)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(340, 340)
	plane.material = Prim.tex_mat("grass", Color(0.44, 0.74, 0.44), Vector2(84, 84))
	ground.mesh = plane
	body.add_child(ground)
	Prim.collision_box(body, Vector3(238, 1, 238), Vector3(0, -0.5, 0))
	# Praca de pedra da vila e caminhos de terra ate o portal
	Prim.box_m(world, Vector3(18, 0.06, 18), Vector3(0, 0.03, 8),
		Prim.tex_mat("cobble", Color(0.82, 0.78, 0.72), Vector2(10, 10)))
	Prim.box_m(world, Vector3(4, 0.05, 46), Vector3(0, 0.025, -12),
		Prim.tex_mat("dirt_path", Color(0.78, 0.66, 0.5), Vector2(2.4, 22)))
	Prim.box_m(world, Vector3(4, 0.05, 62), Vector3(0, 0.025, 45),
		Prim.tex_mat("dirt_path", Color(0.78, 0.66, 0.5), Vector2(2.4, 28)))
	# Estrada leste-oeste organizada: praca -> ponte -> prado / bosque
	var road_mat := Prim.tex_mat("dirt_path", Color(0.78, 0.66, 0.5), Vector2(24, 2.2))
	Prim.box_m(world, Vector3(58, 0.05, 4), Vector3(-38, 0.024, 8), road_mat)
	Prim.box_m(world, Vector3(30, 0.05, 4), Vector3(17, 0.024, 0), road_mat)
	Prim.box_m(world, Vector3(62, 0.05, 4), Vector3(68, 0.024, 0), road_mat)
	Prim.box_m(world, Vector3(4, 0.05, 34), Vector3(68, 0.024, -20), road_mat)
	Prim.box_m(world, Vector3(4, 0.05, 40), Vector3(-62, 0.024, -28), road_mat)
	# Bordas de terra/pedra do rio + agua animada + ponte de madeira
	Prim.box_m(world, Vector3(12.4, 0.05, 238), Vector3(34, 0.015, 0),
		Prim.tex_mat("dirt_path", Color(0.72, 0.68, 0.58), Vector2(3, 58)))
	var river := Prim.box_m(world, Vector3(10, 0.08, 238), Vector3(34, 0.045, 0), _water_material())
	river.name = "Rio"
	var plank_mat := Prim.tex_mat("wood_planks", Color(0.84, 0.74, 0.62), Vector2(2.4, 0.5))
	for i in range(7):
		Prim.static_box_m(world, Vector3(11, 0.25, 1.1), Vector3(34, 0.35, -3.3 + i * 1.1), plank_mat)
	var rail_mat := Prim.tex_mat("bark", Color(1.05, 0.95, 0.85), Vector2(1, 1))
	for sx in [-1.0, 1.0]:
		for px in [29.2, 32.0, 34.8, 37.6]:
			Prim.cylinder_m(world, 0.07, 0.09, 0.95, Vector3(px, 0.85, sx * 3.55), rail_mat)
		var rail := Prim.box_m(world, Vector3(9.6, 0.1, 0.12), Vector3(34, 1.32, sx * 3.55), plank_mat)
		rail.rotation.z = 0.0
	# Colinas suaves com grama mais escura
	for hill in [[-88, -84, 22, 6], [92, 72, 24, 7], [-92, 78, 20, 5.5], [88, -88, 21, 6], [-20, -92, 18, 5], [18, 96, 20, 5]]:
		var h := Prim.sphere_m(world, float(hill[2]),
			Vector3(hill[0], -float(hill[2]) + float(hill[3]), hill[1]),
			Prim.tex_mat("grass", Color(0.42, 0.72, 0.44), Vector2(10, 6)))
		h.scale.y = 0.35

static func _house(world: Node3D, pos: Vector3, rot_y: float, wall: Color, roof: Color) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world.add_child(house)
	# Fundacao de pedra + paredes de reboco + vigas de madeira (enxaimel)
	Prim.box_m(house, Vector3(5.3, 0.55, 4.7), Vector3(0, 0.27, 0),
		Prim.tex_mat("stone", Color.WHITE, Vector2(3, 0.6)))
	Prim.static_box_m(house, Vector3(5, 3, 4.4), Vector3(0, 1.95, 0),
		Prim.tex_mat("plaster", wall, Vector2(2.2, 1.4)))
	var beam := Prim.tex_mat("bark", Color(0.72, 0.58, 0.44), Vector2(1, 1))
	for sx in [-2.42, 2.42]:
		for sz in [-2.12, 2.12]:
			Prim.box_m(house, Vector3(0.24, 3.0, 0.24), Vector3(sx, 1.95, sz), beam)
	Prim.box_m(house, Vector3(5.1, 0.24, 0.18), Vector3(0, 3.32, 2.16), beam)
	Prim.box_m(house, Vector3(5.1, 0.24, 0.18), Vector3(0, 0.72, 2.16), beam)
	Prim.box_m(house, Vector3(0.18, 0.24, 4.5), Vector3(2.46, 3.32, 0), beam)
	Prim.box_m(house, Vector3(0.18, 0.24, 4.5), Vector3(-2.46, 3.32, 0), beam)
	# Telhado de telhas tingido + cumeeira dourada discreta
	var roof_mat := Prim.tex_mat("roof_tiles", roof, Vector2(4.5, 2.2))
	# Telhado cheio (prisma) com beirais — sem vao nem placa flutuante.
	Prim.prism_m(house, Vector3(6.1, 1.85, 5.5), Vector3(0, 4.32, 0), roof_mat)
	Prim.box_m(house, Vector3(6.25, 0.16, 0.34), Vector3(0, 5.28, 0),
		Prim.gloss_mat(GOLD.darkened(0.1), 0.4, 0.4))
	for sx in [-2.95, 2.95]:
		Prim.sphere_m(house, 0.14, Vector3(sx, 5.3, 0), Prim.gloss_mat(GOLD, 0.3, 0.65, 0.3))
	# Empena triangular de reboco sob o telhado (frente e tras)
	for sz in [-2.18, 2.18]:
		Prim.prism_m(house, Vector3(5.0, 1.55, 0.14), Vector3(0, 4.18, sz),
			Prim.tex_mat("plaster", wall, Vector2(2.2, 1.0)))
	# Janelinhas redondas nas laterais (nada de parede branca vazia)
	for sx in [-2.53, 2.53]:
		for wz in [-1.1, 1.1]:
			Prim.box_m(house, Vector3(0.1, 0.86, 0.86), Vector3(sx, 2.25, wz), beam)
			Prim.box_m(house, Vector3(0.12, 0.68, 0.68), Vector3(sx * 1.01, 2.25, wz),
				Prim.gloss_mat(Color(1, 0.84, 0.5), 0.2, 0.0, 0.9))
			Prim.box_m(house, Vector3(0.14, 0.68, 0.07), Vector3(sx * 1.015, 2.25, wz), beam)
	# Toldo listrado sobre a porta + estandarte colorido (vila viva/festiva)
	for i in range(5):
		var stripe := Prim.box_m(house, Vector3(0.42, 0.07, 1.05),
			Vector3(-0.84 + i * 0.42, 2.82, 2.62),
			Prim.tex_mat("cloth", TEAL.lightened(0.15) if i % 2 == 0 else CREAM, Vector2(1, 1)))
		stripe.rotation.x = deg_to_rad(24)
	Prim.box_m(house, Vector3(0.06, 1.15, 0.06), Vector3(1.05, 3.15, 2.3), beam)
	var banner := Prim.box_m(house, Vector3(0.52, 0.95, 0.05), Vector3(1.05, 2.55, 2.34),
		Prim.tex_mat("cloth", roof.lightened(0.12), Vector2(1, 1.4)))
	banner.rotation.z = deg_to_rad(3)
	Prim.sphere_m(house, 0.09, Vector3(1.05, 2.78, 2.38), Prim.gloss_mat(GOLD, 0.3, 0.6, 0.35))
	# Caixas, barril e vasos de flores junto a porta
	Prim.box_m(house, Vector3(0.62, 0.62, 0.62), Vector3(-1.95, 0.72, 2.55),
		Prim.tex_mat("wood_planks", Color(0.92, 0.8, 0.64), Vector2(1, 1)))
	Prim.box_m(house, Vector3(0.5, 0.5, 0.5), Vector3(-1.9, 1.28, 2.5),
		Prim.tex_mat("wood_planks", Color(0.85, 0.72, 0.56), Vector2(1, 1))).rotation.y = deg_to_rad(18)
	var barrel := Prim.cylinder_m(house, 0.3, 0.34, 0.78, Vector3(2.0, 0.8, 2.55),
		Prim.tex_mat("wood_planks", Color(0.8, 0.64, 0.46), Vector2(2, 1)))
	for by in [0.58, 1.02]:
		Prim.torus_m(house, 0.3, 0.36, Vector3(2.0, by, 2.55),
			Prim.gloss_mat(NAVY.lightened(0.3), 0.4, 0.6)).rotation.x = deg_to_rad(90)
	for vx in [-1.15, 1.15]:
		Prim.cylinder_m(house, 0.17, 0.13, 0.3, Vector3(vx, 0.56, 2.62),
			Prim.tex_mat("roof_tiles", Color(0.85, 0.42, 0.28), Vector2(1, 0.6)))
		Prim.sphere_m(house, 0.2, Vector3(vx, 0.82, 2.62),
			Prim.tex_mat("foliage", Color(0.98, 0.55, 0.66), Vector2(1.6, 1.2)))
	# Porta de tabuas com ferragens + degrau de pedra
	Prim.box_m(house, Vector3(1.15, 2.15, 0.14), Vector3(0, 1.5, 2.26),
		Prim.tex_mat("wood_planks", Color(0.78, 0.62, 0.48), Vector2(0.7, 1.4)))
	Prim.sphere_m(house, 0.07, Vector3(0.38, 1.5, 2.38), Prim.gloss_mat(GOLD, 0.3, 0.7))
	Prim.box_m(house, Vector3(1.6, 0.18, 0.7), Vector3(0, 0.42, 2.55),
		Prim.tex_mat("stone", Color.WHITE, Vector2(1, 0.4)))
	# Janelas quentes com moldura e floreira
	for sx in [-1.55, 1.55]:
		Prim.box_m(house, Vector3(1.06, 1.06, 0.1), Vector3(sx, 2.15, 2.24), beam)
		Prim.box_m(house, Vector3(0.88, 0.88, 0.12), Vector3(sx, 2.15, 2.26),
			Prim.gloss_mat(Color(1, 0.82, 0.45), 0.25, 0.0, 0.85))
		Prim.box_m(house, Vector3(0.08, 0.88, 0.14), Vector3(sx, 2.15, 2.27), beam)
		Prim.box_m(house, Vector3(0.88, 0.08, 0.14), Vector3(sx, 2.15, 2.27), beam)
		Prim.box_m(house, Vector3(1.0, 0.22, 0.3), Vector3(sx, 1.52, 2.4),
			Prim.tex_mat("wood_planks", Color.WHITE, Vector2(1, 0.3)))
		for fx in [-0.32, 0.0, 0.32]:
			Prim.sphere_m(house, 0.13, Vector3(sx + fx, 1.72, 2.42),
				Prim.tex_mat("foliage", Color(0.95, 0.55, 0.65), Vector2(1, 1)))
	# Chamine de pedra
	Prim.box_m(house, Vector3(0.55, 1.3, 0.55), Vector3(1.7, 4.6, -0.6),
		Prim.tex_mat("stone", Color.WHITE, Vector2(0.7, 1.2)))
	Prim.ambient_particles(house, "FumacaChamine", Vector3(1.7, 5.45, -0.6),
		Vector3(0.12, 0.1, 0.12), Color(1, 1, 1, 0.12), 6, 3.4,
		Vector3(0.35, 0.85, 0.1), Vector3(0.12, 0.25, 0), 0.14)

static func _village(world: Node3D) -> void:
	# Paredes creme do design; telhados terracota/teal/verde/dourado/rosa
	_house(world, Vector3(-8, 0, 4), deg_to_rad(90), CREAM, Color(0.78, 0.3, 0.18))
	_house(world, Vector3(8.5, 0, 3), deg_to_rad(-90), Color(0.96, 0.9, 0.8), Color(0.05, 0.5, 0.58))
	_house(world, Vector3(-7.5, 0, 13), deg_to_rad(90), Color(0.94, 0.88, 0.76), Color(0.16, 0.55, 0.3))
	_house(world, Vector3(8, 0, 13.5), deg_to_rad(-90), CREAM, Color(0.92, 0.52, 0.14))
	_house(world, Vector3(-13, 0, -6), deg_to_rad(35), Color(0.95, 0.89, 0.78), Color(0.82, 0.3, 0.48))
	# Poco central de pedra com agua e telhadinho de telhas
	Prim.cylinder_m(world, 1.1, 1.25, 0.95, Vector3(-3, 0.48, 8),
		Prim.tex_mat("stone", Color.WHITE, Vector2(3, 0.8)))
	Prim.cylinder_m(world, 0.95, 0.95, 0.1, Vector3(-3, 0.88, 8),
		Prim.gloss_mat(Color(0.16, 0.5, 0.78), 0.12, 0.0, 0.25))
	var post_mat := Prim.tex_mat("bark", Color(0.8, 0.66, 0.5), Vector2(1, 2))
	Prim.box_m(world, Vector3(0.16, 1.9, 0.16), Vector3(-3.95, 0.95, 8), post_mat)
	Prim.box_m(world, Vector3(0.16, 1.9, 0.16), Vector3(-2.05, 0.95, 8), post_mat)
	var well_roof := Prim.cone_m(world, 1.65, 0.95, Vector3(-3, 2.3, 8),
		Prim.tex_mat("roof_tiles", Color(0.82, 0.36, 0.24), Vector2(3, 1.2)))
	well_roof.scale.z = 0.8
	Prim.sphere_m(world, 0.11, Vector3(-3, 2.85, 8), Prim.gloss_mat(GOLD, 0.3, 0.6, 0.4))
	# Postes de luz da vila (metal navy + globo dourado)
	for pos in [Vector3(-5, 0, 1), Vector3(5, 0, 1), Vector3(-5, 0, 16), Vector3(5, 0, 16)]:
		Prim.cylinder_m(world, 0.06, 0.1, 3.2, pos + Vector3(0, 1.6, 0),
			Prim.gloss_mat(NAVY.lightened(0.25), 0.4, 0.6))
		Prim.cone_m(world, 0.34, 0.3, pos + Vector3(0, 3.68, 0),
			Prim.gloss_mat(TEAL.darkened(0.25), 0.4, 0.4))
		Prim.sphere_m(world, 0.22, pos + Vector3(0, 3.35, 0),
			Prim.gloss_mat(Color(1, 0.85, 0.45), 0.2, 0.0, 1.5))
		Prim.torus_m(world, 0.2, 0.26, pos + Vector3(0, 3.12, 0),
			Prim.gloss_mat(GOLD, 0.35, 0.6))
		var light := OmniLight3D.new()
		light.position = pos + Vector3(0, 3.35, 0)
		light.light_color = Color(1, 0.85, 0.55)
		light.omni_range = 7.0
		light.light_energy = 0.0  # acende a noite (day_cycle)
		light.name = "LampadaVila"
		world.add_child(light)
	# Cercas baixas de madeira ao redor da praca
	var fence_mat := Prim.tex_mat("wood_planks", Color(0.9, 0.8, 0.66), Vector2(2, 0.6))
	for spec in [[Vector3(-6.5, 0, -0.5), 0.0], [Vector3(6.5, 0, -0.5), 0.0],
			[Vector3(-6.5, 0, 17.5), 0.0], [Vector3(6.5, 0, 17.5), 0.0]]:
		var f := Node3D.new()
		f.position = spec[0]
		world.add_child(f)
		for px in [-2.4, -1.2, 0.0, 1.2, 2.4]:
			Prim.box_m(f, Vector3(0.12, 0.85, 0.12), Vector3(px, 0.42, 0), fence_mat)
		Prim.box_m(f, Vector3(5.2, 0.12, 0.08), Vector3(0, 0.68, 0), fence_mat)
		Prim.box_m(f, Vector3(5.2, 0.12, 0.08), Vector3(0, 0.34, 0), fence_mat)
	# Arbustos floridos perto das casas
	for pos in [Vector3(-5.2, 0, 7.5), Vector3(5.4, 0, 9.5), Vector3(-4.6, 0, 12.5),
			Vector3(4.8, 0, 4.2), Vector3(-10.5, 0, 10), Vector3(11, 0, 8)]:
		Prim.sphere_m(world, 0.62, pos + Vector3(0, 0.45, 0),
			Prim.tex_mat("foliage", Color(0.2, 0.55, 0.24), Vector2(2, 1.4)))
		Prim.sphere_m(world, 0.42, pos + Vector3(0.45, 0.62, 0.2),
			Prim.tex_mat("foliage", Color(0.95, 0.6, 0.7), Vector2(2, 1.4)))
	# Placa da vila
	Prim.box_m(world, Vector3(0.16, 1.7, 0.16), Vector3(2.6, 0.85, 18), post_mat)
	Prim.box_m(world, Vector3(2.3, 0.75, 0.1), Vector3(2.6, 1.68, 18),
		Prim.tex_mat("wood_planks", Color(0.92, 0.8, 0.62), Vector2(1.6, 0.6)))
	Prim.label3d(world, "Vale do Despertar\nAndar 1", Vector3(2.6, 1.73, 18.1), Color(1, 0.95, 0.8), 42)

static func _tree(world: Node3D, pos: Vector3, s: float, leaf: Color) -> void:
	var tree := Node3D.new()
	tree.position = pos
	tree.scale = Vector3.ONE * s
	tree.rotation.y = fmod(pos.x * 12.9898 + pos.z * 78.233, TAU)
	world.add_child(tree)
	Prim.cylinder_m(tree, 0.15, 0.28, 1.9, Vector3(0, 0.95, 0),
		Prim.tex_mat("bark", Color.WHITE, Vector2(1.5, 1.6)))
	# Galhos
	for sx in [-1.0, 1.0]:
		var branch := Prim.cylinder_m(tree, 0.05, 0.09, 0.95, Vector3(sx * 0.38, 1.95, 0),
			Prim.tex_mat("bark", Color.WHITE, Vector2(1, 1)))
		branch.rotation.z = deg_to_rad(-42.0 * sx)
	var leaf_mat := Prim.tex_mat("foliage", leaf, Vector2(2.4, 1.8))
	var leaf_mat2 := Prim.tex_mat("foliage", leaf.lightened(0.14), Vector2(2.4, 1.8))
	var leaf_mat3 := Prim.tex_mat("foliage", leaf.darkened(0.14), Vector2(2.4, 1.8))
	Prim.soft_disc(tree, 1.55, Vector3(0, 0.03, 0), 0.2)
	Prim.sphere_m(tree, 1.38, Vector3(0, 2.85, 0), leaf_mat)
	Prim.sphere_m(tree, 0.98, Vector3(0.78, 2.3, 0.32), leaf_mat2)
	Prim.sphere_m(tree, 0.92, Vector3(-0.72, 2.4, -0.28), leaf_mat3)
	Prim.sphere_m(tree, 0.76, Vector3(0.12, 3.62, -0.16), leaf_mat2)
	Prim.sphere_m(tree, 0.66, Vector3(-0.35, 3.15, 0.55), leaf_mat)
	Prim.sphere_m(tree, 0.6, Vector3(0.55, 3.25, -0.5), leaf_mat3)
	# Frutinhas/flores pontilhando a copa (charme anime)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(pos.x * 131.0 + pos.z * 57.0)) + 7
	var dot_mat := Prim.gloss_mat(Color(1, 0.62, 0.68), 0.35, 0.0, 0.35)
	for i in range(7):
		var a := rng.randf_range(0.0, TAU)
		Prim.sphere_m(tree, 0.09, Vector3(cos(a) * rng.randf_range(0.8, 1.3),
			rng.randf_range(2.3, 3.6), sin(a) * rng.randf_range(0.8, 1.3)), dot_mat)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	tree.add_child(body)
	Prim.collision_capsule(body, 0.3, 1.8, Vector3(0, 0.9, 0))

static func _nature(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	var placed := 0
	while placed < 112:
		var x := rng.randf_range(-102, 102)
		var z := rng.randf_range(-102, 102)
		if absf(x) < 13 and z > -8 and z < 22:
			continue
		if absf(x) < 4.5 and z > -40 and z < 28:
			continue
		if absf(x - 34) < 7:
			continue
		if Vector2(x, z).distance_to(Vector2(PORTAL_POS.x, PORTAL_POS.z)) < 9:
			continue
		if absf(z) < 4 and x > 8:
			continue
		if absf(z - 8) < 4 and x < -10:
			continue
		if Vector2(x, z).distance_to(Vector2(-62, -58)) < 15:
			continue
		if absf(x) < 24 and z > 42 and z < 84:
			continue
		var leaf := Color(0.1, rng.randf_range(0.42, 0.56), 0.16)
		if placed % 9 == 0:
			leaf = Color(0.97, 0.46, 0.6)  # cerejeiras anime (retratos/arte)
		_tree(world, Vector3(x, 0, z), rng.randf_range(0.85, 1.5), leaf)
		placed += 1
	for i in range(38):
		var x := rng.randf_range(-100, 100)
		var z := rng.randf_range(-100, 100)
		if absf(x) < 11 and z > -6 and z < 20:
			continue
		var rock := Prim.sphere_m(world, rng.randf_range(0.4, 1.1), Vector3(x, 0.25, z),
			Prim.tex_mat("rock", Color(0.8, 0.83, 0.88), Vector2(1.6, 1.2)))
		rock.scale = Vector3(1.0, 0.65, rng.randf_range(0.75, 1.0))
		rock.rotation.y = rng.randf_range(0, TAU)
	# Pedras nas margens do rio
	for i in range(34):
		var side := -1.0 if i % 2 == 0 else 1.0
		var rock := Prim.sphere_m(world, rng.randf_range(0.3, 0.65),
			Vector3(34 + side * rng.randf_range(5.0, 5.7), 0.16, rng.randf_range(-104, 104)),
			Prim.tex_mat("rock", Color(0.94, 0.97, 1.0), Vector2(1.4, 1)))
		rock.scale.y = 0.6

static func _portal(world: Node3D) -> void:
	var portal := Node3D.new()
	portal.position = PORTAL_POS
	world.add_child(portal)
	Prim.cylinder_m(portal, 4.6, 5.3, 0.5, Vector3(0, 0.25, 0),
		Prim.tex_mat("stone", Color(0.92, 0.96, 1.02), Vector2(6, 0.7)))
	Prim.cylinder_m(portal, 3.6, 3.9, 0.34, Vector3(0, 0.62, 0),
		Prim.tex_mat("cobble", Color(0.9, 0.95, 1.0), Vector2(5, 5)))
	# Anel de runas douradas no chao
	var ground_ring := Prim.torus_m(portal, 3.1, 3.32, Vector3(0, 0.82, 0),
		Prim.gloss_mat(GOLD, 0.35, 0.5, 0.55))
	ground_ring.rotation.x = deg_to_rad(90)
	for i in range(6):
		var ang := TAU * float(i) / 6.0
		var pillar_pos := Vector3(sin(ang) * 4.4, 0, cos(ang) * 4.4)
		Prim.static_box_m(portal, Vector3(0.72, 4.6, 0.72), pillar_pos + Vector3(0, 2.3, 0),
			Prim.tex_mat("stone", Color(0.94, 0.97, 1.03), Vector2(0.8, 2.6)))
		Prim.box_m(portal, Vector3(0.9, 0.34, 0.9), pillar_pos + Vector3(0, 4.72, 0),
			Prim.tex_mat("stone", Color.WHITE, Vector2(1, 0.4)))
		# Faixa de runas teal brilhante no pilar
		var rune := Prim.box_m(portal, Vector3(0.16, 3.4, 0.06),
			pillar_pos * 0.93 + Vector3(0, 2.4, 0),
			Prim.gloss_mat(TEAL.lightened(0.35), 0.3, 0.0, 1.1))
		rune.rotation.y = ang
		Prim.sphere_m(portal, 0.3, pillar_pos + Vector3(0, 5.25, 0),
			Prim.gloss_mat(Color(0.45, 0.85, 1), 0.18, 0.0, 1.3))
	var ring := Prim.torus_m(portal, 2.5, 2.98, Vector3(0, 3.1, 0),
		Prim.tex_mat("portal", Color(0.75, 0.95, 1.1), Vector2(6, 1), 0.85, 1.0, 0.35))
	ring.rotation.x = deg_to_rad(90)
	ring.name = "PortalRing"
	var disc := Prim.quad_m(portal, Vector2(5.1, 5.1), Vector3(0, 3.1, 0), _portal_material())
	disc.name = "PortalDisc"
	Prim.label3d(portal, "Portal — Andar 2\nFloresta de Lúmen\n(guardado pelo Guardião)", Vector3(0, 7.2, 0), Color(0.75, 0.9, 1), 46)
	# Cristais flutuantes + faiscas magicas subindo (portal vivo)
	for i in range(5):
		var ang2 := TAU * float(i) / 5.0 + 0.4
		var crystal := Prim.cone_m(portal, 0.22, 0.85,
			Vector3(sin(ang2) * 3.6, 1.5 + (i % 2) * 0.7, cos(ang2) * 3.6),
			Prim.gloss_mat(Color(0.45, 0.9, 1), 0.15, 0.1, 1.1, 0.9))
		crystal.rotation.x = deg_to_rad(180)
		crystal.rotation.z = deg_to_rad(sin(ang2) * 18.0)
	Prim.ambient_particles(portal, "FaiscasPortal", Vector3(0, 2.6, 0),
		Vector3(2.2, 2.2, 2.2), Color(0.65, 0.92, 1, 0.9), 42, 2.6,
		Vector3(0, 0.75, 0), Vector3(0, 0.35, 0), 0.055)
	Prim.ambient_particles(portal, "FaiscasDouradas", Vector3(0, 1.2, 0),
		Vector3(3.4, 0.5, 3.4), Color(1, 0.85, 0.4, 0.85), 26, 3.2,
		Vector3(0, 0.5, 0), Vector3(0, 0.22, 0), 0.045)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 3.2, 2)
	light.light_color = Color(0.45, 0.75, 1)
	light.omni_range = 12.0
	light.light_energy = 0.8
	portal.add_child(light)

static func _npc(world: Node3D) -> void:
	# Mira, a Guia — roxo/teal/dourado, fiel ao design de criacao.
	var npc := Node3D.new()
	npc.position = NPC_POS
	npc.rotation.y = deg_to_rad(-25)
	npc.name = "NPCMira"
	world.add_child(npc)
	Prim.capsule_m(npc, 0.38, 1.25, Vector3(0, 0.92, 0),
		Prim.tex_mat("cloth", Color(0.5, 0.32, 0.78), Vector2(2, 2)))
	Prim.torus_m(npc, 0.2, 0.3, Vector3(0, 1.52, 0),
		Prim.tex_mat("cloth", TEAL.lightened(0.2), Vector2(3, 1))).rotation.x = deg_to_rad(90)
	Prim.box_m(npc, Vector3(0.56, 0.12, 0.38), Vector3(0, 0.92, 0),
		Prim.tex_mat("leather", Color(0.42, 0.28, 0.16), Vector2(2, 0.6)))
	Prim.sphere_m(npc, 0.09, Vector3(0, 0.92, 0.2), Prim.gloss_mat(GOLD, 0.3, 0.7, 0.35))
	Prim.soft_disc(npc, 0.5, Vector3(0, 0.03, 0), 0.26)
	Prim.sphere(npc, 0.33, Vector3(0, 1.84, 0), Color(0.98, 0.8, 0.66))
	var hair := Prim.sphere(npc, 0.36, Vector3(0, 1.98, -0.04), Color(0.72, 0.38, 0.16))
	hair.scale = Vector3(1, 0.85, 1)
	for i in range(5):
		var fringe := Prim.sphere(npc, 0.12, Vector3(-0.22 + i * 0.11, 2.06, 0.24), Color(0.72, 0.38, 0.16))
		fringe.scale = Vector3(1, 0.72, 0.7)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.84, 0.29), Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var ir := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.83, 0.335), Color(0.2, 0.65, 0.55), 0.35)
		ir.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.88, 0.37), Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.065, Vector3(sx * 0.21, 1.72, 0.26), Color(1, 0.62, 0.62), 0.0, 0.55)
		blush.scale = Vector3(1.15, 0.55, 0.35)
	Prim.box(npc, Vector3(0.5, 0.85, 0.12), Vector3(0, 1.42, -0.24), Color(0.72, 0.38, 0.16))
	Prim.cone_m(npc, 0.44, 0.58, Vector3(0, 2.3, 0),
		Prim.tex_mat("cloth", Color(0.4, 0.26, 0.68), Vector2(2, 1)))
	Prim.torus_m(npc, 0.36, 0.44, Vector3(0, 2.06, 0),
		Prim.gloss_mat(GOLD, 0.35, 0.6)).rotation.x = deg_to_rad(90)
	var mouth := Prim.torus(npc, 0.032, 0.05, Vector3(0, 1.71, 0.32), Color(0.62, 0.3, 0.28))
	mouth.scale = Vector3(1, 0.62, 0.4)
	Prim.cylinder_m(npc, 0.03, 0.035, 1.35, Vector3(0.45, 1.0, 0.1),
		Prim.tex_mat("bark", Color(0.85, 0.7, 0.52), Vector2(1, 2)))
	Prim.sphere_m(npc, 0.13, Vector3(0.45, 1.78, 0.1),
		Prim.gloss_mat(Color(0.8, 0.6, 1), 0.15, 0.0, 1.0))
	Prim.label3d(npc, "Mira, a Guia", Vector3(0, 2.85, 0), Color(1, 0.92, 0.7), 48)
	Prim.label3d(npc, "!", Vector3(0, 3.35, 0), Color(1, 0.85, 0.2), 96)

## NPCs da vila v0.6.0: Breno (ferreiro), Lina (comerciante) e Tomas
## (anciao) — chibi fofo, cores proprias, bancas simples e organizadas.
static func _village_npcs(world: Node3D) -> void:
	_chibi_npc(world, Vector3(-6.5, 0, 3.5), "Breno, o Ferreiro",
		Color(0.62, 0.3, 0.14), Color(0.25, 0.16, 0.1), "🔨")
	# Bigorna + barril do ferreiro
	Prim.box(world, Vector3(0.9, 0.5, 0.55), Vector3(-7.6, 0.25, 4.6), Color(0.35, 0.38, 0.45))
	Prim.box(world, Vector3(1.15, 0.22, 0.4), Vector3(-7.6, 0.6, 4.6), Color(0.55, 0.6, 0.68))
	Prim.cylinder_m(world, 0.42, 0.48, 0.95, Vector3(-5.4, 0.48, 4.8),
		Prim.tex_mat("wood_planks", Color(0.9, 0.72, 0.5), Vector2(2, 1)))
	_chibi_npc(world, Vector3(7.5, 0, 14.5), "Lina, a Comerciante",
		Color(0.85, 0.45, 0.6), Color(0.95, 0.75, 0.35), "🪙")
	# Banca da comerciante: balcao + toldo listrado + caixotes
	Prim.box_m(world, Vector3(2.4, 0.9, 0.9), Vector3(7.5, 0.45, 16.2),
		Prim.tex_mat("wood_planks", Color(0.95, 0.78, 0.55), Vector2(2, 1)))
	for i in range(5):
		Prim.box(world, Vector3(0.52, 0.1, 1.5), Vector3(6.45 + i * 0.53, 2.35, 16.2),
			Color(0.9, 0.4, 0.5) if i % 2 == 0 else Color(0.97, 0.93, 0.85))
	for sx in [-1.05, 1.05]:
		Prim.cylinder(world, 0.05, 0.05, 2.3, Vector3(7.5 + sx, 1.15, 16.2), Color(0.45, 0.3, 0.16))
	Prim.box(world, Vector3(0.6, 0.6, 0.6), Vector3(6.1, 0.3, 15.2), Color(0.72, 0.52, 0.3))
	Prim.sphere(world, 0.16, Vector3(7.0, 1.05, 16.1), Color(0.95, 0.35, 0.4), 0.3)
	Prim.sphere(world, 0.16, Vector3(7.5, 1.05, 16.2), Color(0.4, 0.9, 0.5), 0.3)
	Prim.sphere(world, 0.16, Vector3(8.0, 1.05, 16.1), Color(0.45, 0.65, 1.0), 0.3)
	_chibi_npc(world, Vector3(-3.5, 0, 12.5), "Tomás, o Ancião",
		Color(0.35, 0.5, 0.62), Color(0.92, 0.92, 0.9), "📜")
	# Banco + cajado do anciao
	Prim.box_m(world, Vector3(1.7, 0.16, 0.55), Vector3(-3.5, 0.48, 13.7),
		Prim.tex_mat("wood_planks", Color(0.9, 0.72, 0.5), Vector2(2, 1)))
	Prim.cylinder(world, 0.035, 0.035, 1.7, Vector3(-2.95, 0.85, 12.7), Color(0.45, 0.3, 0.16))

static func _chibi_npc(world: Node3D, pos: Vector3, npc_name: String,
		cloth: Color, hair_color: Color, icon: String) -> void:
	var npc := Node3D.new()
	npc.position = pos
	npc.name = "NPC" + npc_name.split(",")[0]
	world.add_child(npc)
	Prim.capsule_m(npc, 0.38, 1.25, Vector3(0, 0.92, 0),
		Prim.tex_mat("cloth", cloth, Vector2(2, 2)))
	Prim.torus_m(npc, 0.2, 0.3, Vector3(0, 1.52, 0),
		Prim.tex_mat("cloth", Color(0.95, 0.85, 0.55), Vector2(3, 1))).rotation.x = deg_to_rad(90)
	Prim.box_m(npc, Vector3(0.56, 0.12, 0.38), Vector3(0, 0.92, 0),
		Prim.tex_mat("leather", Color(0.42, 0.28, 0.16), Vector2(2, 0.6)))
	Prim.soft_disc(npc, 0.5, Vector3(0, 0.03, 0), 0.26)
	Prim.sphere(npc, 0.33, Vector3(0, 1.84, 0), Color(0.98, 0.8, 0.66))
	var hair := Prim.sphere(npc, 0.36, Vector3(0, 1.98, -0.04), hair_color)
	hair.scale = Vector3(1, 0.85, 1)
	for i in range(5):
		var fringe := Prim.sphere(npc, 0.12, Vector3(-0.22 + i * 0.11, 2.06, 0.24), hair_color)
		fringe.scale = Vector3(1, 0.72, 0.7)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(npc, 0.07, Vector3(sx * 0.12, 1.84, 0.29), Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var ir := Prim.sphere(npc, 0.048, Vector3(sx * 0.12, 1.83, 0.335), Color(0.25, 0.3, 0.55), 0.35)
		ir.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(npc, 0.018, Vector3(sx * 0.105, 1.88, 0.37), Color.WHITE, 0.9)
		var blush := Prim.sphere(npc, 0.065, Vector3(sx * 0.21, 1.72, 0.26), Color(1, 0.62, 0.62), 0.0, 0.55)
		blush.scale = Vector3(1.15, 0.55, 0.35)
	var mouth := Prim.torus(npc, 0.032, 0.05, Vector3(0, 1.71, 0.32), Color(0.62, 0.3, 0.28))
	mouth.scale = Vector3(1, 0.62, 0.4)
	Prim.label3d(npc, npc_name, Vector3(0, 2.85, 0), Color(1, 0.92, 0.7), 48)
	Prim.label3d(npc, icon, Vector3(0, 3.35, 0), Color(1, 0.9, 0.5), 72)

static func _mountains(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var mtn_mat := Prim.tex_mat("mountain", Color(0.42, 0.52, 0.78), Vector2(4, 2.4))
	var mtn_mat2 := Prim.tex_mat("mountain", Color(0.5, 0.46, 0.74), Vector2(4, 2.4))
	var mtn_mat3 := Prim.tex_mat("mountain", Color(0.34, 0.58, 0.72), Vector2(4, 2.4))
	var snow_mat := Prim.tex_mat("rock", Color(0.96, 0.99, 1.05), Vector2(2, 1.2))
	for i in range(34):
		var ang := TAU * float(i) / 34.0 + rng.randf_range(-0.05, 0.05)
		var dist := rng.randf_range(124, 142)
		var pos := Vector3(sin(ang) * dist, 0, cos(ang) * dist)
		var h := rng.randf_range(20, 36)
		Prim.cone_m(world, rng.randf_range(16, 24), h, pos + Vector3(0, h / 2 - 1, 0), [mtn_mat, mtn_mat2, mtn_mat3][i % 3])
		Prim.cone_m(world, 4.5, h * 0.34, pos + Vector3(0, h - h * 0.17 - 1, 0), snow_mat)
	# Parede invisivel do limite da area de teste
	for spec in [[Vector3(0, 5, -MAP_HALF), Vector3(220, 10, 2)], [Vector3(0, 5, MAP_HALF), Vector3(220, 10, 2)],
			[Vector3(-MAP_HALF, 5, 0), Vector3(2, 10, 220)], [Vector3(MAP_HALF, 5, 0), Vector3(2, 10, 220)]]:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.position = spec[0]
		world.add_child(body)
		Prim.collision_box(body, spec[1], Vector3.ZERO)


## Ambiente vivo: grama/flores em MultiMesh (barato), petalas de cerejeira,
## vagalumes, motas douradas, bandeirinhas festivas, barraca de mercado,
## pedrinhas na borda do caminho e nenufares no rio.
static func _ambience(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261222
	# --- tufos de grama (MultiMesh, 520 instancias, 1 draw call) ---
	var tuft_mesh := CylinderMesh.new()
	tuft_mesh.top_radius = 0.01
	tuft_mesh.bottom_radius = 0.3
	tuft_mesh.height = 0.55
	tuft_mesh.radial_segments = 7
	tuft_mesh.material = Prim.tex_mat("foliage", Color(0.2, 0.62, 0.26), Vector2(1.4, 1))
	var tufts := MultiMesh.new()
	tufts.transform_format = MultiMesh.TRANSFORM_3D
	tufts.use_colors = true
	tufts.mesh = tuft_mesh
	tufts.instance_count = 720
	var placed := 0
	var guard := 0
	while placed < 720 and guard < 9000:
		guard += 1
		var x := rng.randf_range(-104, 104)
		var z := rng.randf_range(-104, 104)
		if absf(x) < 10.5 and z > -3 and z < 19:
			continue
		if absf(x) < 2.8 and z > -40 and z < 28:
			continue
		if absf(x - 34) < 6.2:
			continue
		var sc := rng.randf_range(0.7, 1.5)
		var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(sc, sc * rng.randf_range(0.8, 1.3), sc))
		tufts.set_instance_transform(placed, Transform3D(basis, Vector3(x, 0.24, z)))
		tufts.set_instance_color(placed, Color(0.75, rng.randf_range(0.9, 1.2), 0.75))
		placed += 1
	tufts.instance_count = placed
	var tuft_node := MultiMeshInstance3D.new()
	tuft_node.multimesh = tufts
	tuft_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(tuft_node)
	# --- flores coloridas em canteiros (MultiMesh, 340) ---
	var flower_mesh := SphereMesh.new()
	flower_mesh.radius = 0.075
	flower_mesh.height = 0.15
	flower_mesh.radial_segments = 8
	flower_mesh.rings = 4
	var flower_mat := StandardMaterial3D.new()
	flower_mat.vertex_color_use_as_albedo = true
	flower_mat.roughness = 0.6
	flower_mat.emission_enabled = true
	flower_mat.emission = Color(1, 1, 1)
	flower_mat.emission_energy_multiplier = 0.08
	flower_mesh.material = flower_mat
	var flowers := MultiMesh.new()
	flowers.transform_format = MultiMesh.TRANSFORM_3D
	flowers.use_colors = true
	flowers.mesh = flower_mesh
	flowers.instance_count = 400
	var palette := [Color(1, 0.42, 0.58), Color(1, 0.82, 0.25), Color(0.72, 0.5, 1),
		Color(1, 0.98, 0.94), Color(1, 0.55, 0.3), Color(0.45, 0.8, 1)]
	var fi := 0
	# canteiros ao redor da praca e das casas
	for center in [Vector2(-10.8, 0.5), Vector2(10.8, 0.5), Vector2(-10.8, 17.5), Vector2(10.8, 17.5),
			Vector2(-4.5, 20.5), Vector2(4.5, 20.5), Vector2(-11, -4), Vector2(12, -4.5)]:
		for i in range(16):
			if fi >= 400:
				break
			var pos := Vector3(center.x + rng.randf_range(-1.6, 1.6), 0.2,
				center.y + rng.randf_range(-1.1, 1.1))
			flowers.set_instance_transform(fi, Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.8, 1.4)), pos))
			flowers.set_instance_color(fi, palette[fi % palette.size()])
			fi += 1
	while fi < 400:
		var x := rng.randf_range(-100, 100)
		var z := rng.randf_range(-100, 100)
		if (absf(x) < 10 and z > -4 and z < 19) or absf(x - 34) < 6:
			continue
		flowers.set_instance_transform(fi, Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.8, 1.3)), Vector3(x, 0.2, z)))
		flowers.set_instance_color(fi, palette[fi % palette.size()])
		fi += 1
	var flower_node := MultiMeshInstance3D.new()
	flower_node.multimesh = flowers
	flower_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(flower_node)
	# --- pedrinhas decorando as bordas do caminho ---
	var stone_mat := Prim.tex_mat("rock", Color(0.95, 0.95, 0.98), Vector2(1, 1))
	for i in range(40):
		var z := 74.0 - i * 2.6
		if z > -2.0 and z < 19.0:
			continue
		for sx in [-2.35, 2.35]:
			var st := Prim.sphere_m(world, rng.randf_range(0.11, 0.17),
				Vector3(sx + rng.randf_range(-0.12, 0.12), 0.1, z), stone_mat)
			st.scale.y = 0.62
	# --- bandeirinhas festivas sobre a praca ---
	var flag_colors := [Color(0.95, 0.35, 0.45), Color(0.1, 0.75, 0.7), Color(1, 0.78, 0.25),
		Color(0.55, 0.45, 0.95), Color(0.35, 0.8, 0.45)]
	for row_z in [3.2, 15.8]:
		for i in range(12):
			var x0 := -6.0 + i * 1.0
			var y0 := 3.86 - (1.0 - pow(absf(x0) / 6.0, 2.0)) * 0.55
			var x1 := x0 + 1.0
			var y1 := 3.86 - (1.0 - pow(absf(x1) / 6.0, 2.0)) * 0.55
			var seg := Prim.box_m(world, Vector3(1.04, 0.03, 0.03),
				Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, row_z),
				Prim.gloss_mat(Color(0.35, 0.22, 0.12), 0.7))
			seg.rotation.z = atan2(y1 - y0, 1.0)
		for i in range(13):
			var fx := -6.0 + i * 1.0
			var sag := 3.55 - (1.0 - pow(absf(fx) / 6.0, 2.0)) * 0.55
			var flag := Prim.box_m(world, Vector3(0.42, 0.5, 0.04), Vector3(fx, sag, row_z),
				Prim.tex_mat("cloth", flag_colors[i % flag_colors.size()], Vector2(1, 1)))
			flag.rotation.z = deg_to_rad(sin(fx * 1.4) * 7.0)
	# --- barraca de mercado perto do poco ---
	var stall := Node3D.new()
	stall.position = Vector3(-5.6, 0, 10.5)
	stall.rotation.y = deg_to_rad(90)
	world.add_child(stall)
	Prim.box_m(stall, Vector3(2.6, 0.95, 1.2), Vector3(0, 0.62, 0),
		Prim.tex_mat("wood_planks", Color(0.9, 0.78, 0.6), Vector2(2, 1)))
	for sx in [-1.2, 1.2]:
		Prim.cylinder_m(stall, 0.05, 0.06, 2.3, Vector3(sx, 1.15, 0.5),
			Prim.tex_mat("bark", Color(0.85, 0.7, 0.52), Vector2(1, 2)))
	for i in range(6):
		var stripe := Prim.box_m(stall, Vector3(0.52, 0.06, 1.7),
			Vector3(-1.3 + i * 0.52, 2.42, 0.18),
			Prim.tex_mat("cloth", Color(0.92, 0.36, 0.42) if i % 2 == 0 else CREAM, Vector2(1, 1)))
		stripe.rotation.x = deg_to_rad(16)
	for i in range(6):
		Prim.sphere_m(stall, 0.17, Vector3(-1.0 + i * 0.4, 1.24, 0.25),
			Prim.gloss_mat(flag_colors[i % flag_colors.size()], 0.35, 0.0, 0.15))
	Prim.cylinder_m(stall, 0.26, 0.3, 0.68, Vector3(1.7, 0.34, 0.3),
		Prim.tex_mat("wood_planks", Color(0.82, 0.66, 0.48), Vector2(2, 1)))
	# --- nenufares e espuma nas margens do rio ---
	var foam_mat := Prim.gloss_mat(Color(0.95, 1, 1), 0.25, 0.0, 0.25, 0.55)
	for sx in [29.15, 38.85]:
		Prim.box_m(world, Vector3(0.55, 0.04, 228), Vector3(sx, 0.1, 0), foam_mat)
	for i in range(12):
		var pad := Prim.cylinder_m(world, rng.randf_range(0.35, 0.6), rng.randf_range(0.35, 0.6),
			0.05, Vector3(rng.randf_range(30.5, 37.5), 0.12, rng.randf_range(-100, 100)),
			Prim.tex_mat("foliage", Color(0.22, 0.66, 0.34), Vector2(1.4, 1.4)))
		if i % 3 == 0:
			Prim.sphere_m(world, 0.13, pad.position + Vector3(0.15, 0.12, 0.1),
				Prim.gloss_mat(Color(1, 0.62, 0.74), 0.35, 0.0, 0.3))
	# --- particulas ambientais (ligadas/desligadas pelo ciclo do dia) ---
	Prim.ambient_particles(world, "PetalasCerejeira", Vector3(-14, 4.5, -8),
		Vector3(30, 3.5, 30), Color(1, 0.72, 0.8, 0.62), 44, 7.0,
		Vector3(0.55, -0.42, 0.2), Vector3(0.08, -0.16, 0), 0.045, false, 55.0)
	Prim.ambient_particles(world, "MotasDouradas", Vector3(0, 2.2, 6),
		Vector3(20, 2.0, 20), Color(1, 0.88, 0.5, 0.75), 46, 6.0,
		Vector3(0.22, 0.16, 0.1), Vector3(0, 0.03, 0), 0.04)
	Prim.ambient_particles(world, "Vagalumes", Vector3(0, 1.3, 4),
		Vector3(24, 1.1, 24), Color(0.75, 1, 0.45, 0.95), 52, 5.0,
		Vector3(0.4, 0.22, 0.3), Vector3(0, 0.05, 0), 0.05)


## Zonas organizadas do mapa expandido: bosque oeste, prado leste com
## moinho, campos de cultivo ao sul, lago noroeste, ruinas nordeste,
## placas de sinalizacao e cercas alinhadas. Tudo em seu lugar.
static func _signpost(world: Node3D, pos: Vector3, text: String, rot_y := 0.0) -> void:
	var sign_node := Node3D.new()
	sign_node.position = pos
	sign_node.rotation.y = rot_y
	world.add_child(sign_node)
	var post := Prim.tex_mat("bark", Color(0.85, 0.7, 0.52), Vector2(1, 2))
	Prim.box_m(sign_node, Vector3(0.16, 2.0, 0.16), Vector3(0, 1.0, 0), post)
	Prim.box_m(sign_node, Vector3(2.5, 0.72, 0.1), Vector3(0, 1.95, 0),
		Prim.tex_mat("wood_planks", Color(0.94, 0.82, 0.62), Vector2(1.8, 0.6)))
	Prim.cone_m(sign_node, 0.16, 0.3, Vector3(0, 2.45, 0),
		Prim.gloss_mat(GOLD, 0.35, 0.6, 0.3))
	Prim.label3d(sign_node, text, Vector3(0, 2.0, 0.12), Color(0.24, 0.14, 0.06), 40)

static func _fence_run(world: Node3D, from: Vector3, to: Vector3) -> void:
	var dir := to - from
	dir.y = 0
	var length := dir.length()
	var steps := int(length / 1.6)
	var mat := Prim.tex_mat("wood_planks", Color(0.9, 0.8, 0.66), Vector2(2, 0.6))
	for i in range(steps + 1):
		var pos := from + dir * (float(i) / maxf(float(steps), 1.0))
		Prim.box_m(world, Vector3(0.13, 0.9, 0.13), pos + Vector3(0, 0.45, 0), mat)
	for hy in [0.68, 0.34]:
		var rail := Prim.box_m(world, Vector3(length, 0.11, 0.08),
			(from + to) / 2.0 + Vector3(0, hy, 0), mat)
		rail.rotation.y = -atan2(dir.z, dir.x)

static func _zones(world: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31337
	_signpost(world, Vector3(3.2, 0, 20.5), "Campos do Sul ↓")
	_signpost(world, Vector3(-11, 0, 5.2), "← Bosque das Cerejeiras", deg_to_rad(90))
	_signpost(world, Vector3(12, 0, -3.2), "Rio e Prado do Leste →", deg_to_rad(-90))
	_signpost(world, Vector3(3.2, 0, -4.5), "↑ Portal — Andar 2")
	# Bosque oeste: cerejeira gigante central + anel de arvores alinhado
	_tree(world, Vector3(-68, 0, 8), 2.5, Color(0.97, 0.46, 0.6))
	for i in range(14):
		var ang := TAU * float(i) / 14.0
		if absf(sin(ang)) < 0.22 and cos(ang) > 0:
			continue
		_tree(world, Vector3(-68 + cos(ang) * 17.0, 0, 8 + sin(ang) * 17.0),
			rng.randf_range(1.15, 1.55), Color(0.95, 0.5, 0.62) if i % 2 == 0 else Color(0.12, 0.5, 0.2))
	Prim.cylinder_m(world, 3.2, 3.6, 0.28, Vector3(-68, 0.14, 8),
		Prim.tex_mat("cobble", Color(0.9, 0.86, 0.8), Vector2(4, 4)))
	Prim.ambient_particles(world, "PetalasCerejeira", Vector3(-68, 6.5, 8),
		Vector3(9, 3.5, 9), Color(1, 0.72, 0.8, 0.7), 52, 7.0,
		Vector3(0.5, -0.4, 0.2), Vector3(0.08, -0.15, 0), 0.05, false, 55.0)
	# Prado leste: moinho fofo, fardos de feno e cercas alinhadas
	var mill := Node3D.new()
	mill.position = Vector3(76, 0, -16)
	mill.rotation.y = deg_to_rad(-28)
	world.add_child(mill)
	Prim.cylinder_m(mill, 2.0, 2.6, 6.4, Vector3(0, 3.2, 0),
		Prim.tex_mat("plaster", Color(0.98, 0.93, 0.84), Vector2(3, 2.4)))
	Prim.cone_m(mill, 2.9, 2.0, Vector3(0, 7.4, 0),
		Prim.tex_mat("roof_tiles", Color(0.06, 0.52, 0.6), Vector2(4, 1.6)))
	Prim.box_m(mill, Vector3(1.1, 2.0, 0.14), Vector3(0, 1.35, 2.42),
		Prim.tex_mat("wood_planks", Color(0.8, 0.64, 0.48), Vector2(0.8, 1.4)))
	Prim.box_m(mill, Vector3(0.8, 0.8, 0.12), Vector3(0, 4.6, 2.18),
		Prim.gloss_mat(Color(1, 0.84, 0.5), 0.2, 0.0, 0.9))
	for i in range(4):
		var blade := Prim.box_m(mill, Vector3(0.62, 3.6, 0.08), Vector3(0, 6.1, 2.55),
			Prim.tex_mat("cloth", CREAM, Vector2(1, 2)))
		blade.rotation.z = deg_to_rad(45.0 + i * 90.0)
		blade.position += Vector3(sin(blade.rotation.z), cos(blade.rotation.z), 0) * 1.55
	Prim.sphere_m(mill, 0.34, Vector3(0, 6.1, 2.62), Prim.gloss_mat(GOLD, 0.3, 0.65, 0.3))
	_fence_run(world, Vector3(50, 0, -12), Vector3(92, 0, -12))
	_fence_run(world, Vector3(50, 0, 14), Vector3(92, 0, 14))
	_fence_run(world, Vector3(50, 0, -12), Vector3(50, 0, -3))
	_fence_run(world, Vector3(50, 0, 3), Vector3(50, 0, 14))
	for pos in [Vector3(58, 0, -7), Vector3(66, 0, 8), Vector3(84, 0, 6), Vector3(88, 0, -6)]:
		var hay := Prim.cylinder_m(world, 0.85, 0.85, 1.15, pos + Vector3(0, 0.85, 0),
			Prim.tex_mat("fur", Color(0.96, 0.8, 0.38), Vector2(2.4, 1.2)))
		hay.rotation.z = deg_to_rad(90)
	# Campos do sul: fileiras de cultivo organizadas + espantalho
	var crop_colors := [Color(0.35, 0.78, 0.3), Color(0.98, 0.78, 0.25), Color(0.55, 0.85, 0.35)]
	for field in range(3):
		var fx := -18.0 + field * 18.0
		Prim.box_m(world, Vector3(14, 0.07, 30), Vector3(fx, 0.035, 62),
			Prim.tex_mat("dirt_path", Color(0.62, 0.46, 0.32), Vector2(5, 10)))
		for row in range(7):
			for col in range(11):
				var crop := Prim.cone_m(world, 0.34, 0.85,
					Vector3(fx - 5.4 + row * 1.8, 0.42, 50.0 + col * 2.5),
					Prim.tex_mat("foliage", crop_colors[field], Vector2(1.3, 1)))
				crop.scale.z = 0.8
	_fence_run(world, Vector3(-27, 0, 45), Vector3(27, 0, 45))
	_fence_run(world, Vector3(-27, 0, 79), Vector3(27, 0, 79))
	var scare := Node3D.new()
	scare.position = Vector3(4.5, 0, 56)
	world.add_child(scare)
	Prim.cylinder_m(scare, 0.06, 0.07, 2.2, Vector3(0, 1.1, 0),
		Prim.tex_mat("bark", Color(0.85, 0.7, 0.52), Vector2(1, 2)))
	Prim.box_m(scare, Vector3(1.7, 0.09, 0.09), Vector3(0, 1.72, 0),
		Prim.tex_mat("bark", Color(0.85, 0.7, 0.52), Vector2(2, 0.5)))
	Prim.box_m(scare, Vector3(0.72, 0.85, 0.3), Vector3(0, 1.32, 0),
		Prim.tex_mat("cloth", Color(0.16, 0.55, 0.72), Vector2(1.6, 1.6)))
	Prim.sphere(scare, 0.3, Vector3(0, 2.12, 0), Color(0.96, 0.82, 0.55))
	Prim.cylinder_m(scare, 0.52, 0.52, 0.07, Vector3(0, 2.36, 0),
		Prim.tex_mat("fur", Color(0.96, 0.8, 0.38), Vector2(2, 0.6)))
	Prim.cone_m(scare, 0.3, 0.34, Vector3(0, 2.55, 0),
		Prim.tex_mat("fur", Color(0.96, 0.8, 0.38), Vector2(1.6, 0.8)))
	Prim.sphere(scare, 0.045, Vector3(-0.1, 2.16, 0.27), Color(0.12, 0.1, 0.08))
	Prim.sphere(scare, 0.045, Vector3(0.1, 2.16, 0.27), Color(0.12, 0.1, 0.08))
	# Lago noroeste: areia, agua calma, deque e juncos
	Prim.cylinder_m(world, 13.5, 14.5, 0.16, Vector3(-62, 0.08, -58),
		Prim.tex_mat("dirt_path", Color(0.94, 0.86, 0.66), Vector2(6, 6)))
	Prim.cylinder_m(world, 11.5, 11.5, 0.2, Vector3(-62, 0.14, -58), _water_material())
	for i in range(7):
		Prim.static_box_m(world, Vector3(1.9, 0.22, 0.95), Vector3(-52.5 - i * 0.95, 0.42, -58),
			Prim.tex_mat("wood_planks", Color(0.88, 0.76, 0.6), Vector2(1.2, 0.6)))
	for i in range(16):
		var ang := TAU * float(i) / 16.0
		var reed := Prim.cone_m(world, 0.14, rng.randf_range(0.9, 1.5),
			Vector3(-62 + cos(ang) * 12.3, 0.55, -58 + sin(ang) * 12.3),
			Prim.tex_mat("foliage", Color(0.2, 0.66, 0.36), Vector2(1.2, 1.4)))
		reed.rotation.z = rng.randf_range(-0.12, 0.12)
	_signpost(world, Vector3(-48, 0, -46), "Lago Sereno", deg_to_rad(35))
	# Ruinas nordeste: pilares quebrados, arco e bau (exploracao)
	var ruin_mat := Prim.tex_mat("stone", Color(0.94, 0.95, 1.0), Vector2(1, 2.2))
	for i in range(6):
		var ang := TAU * float(i) / 6.0
		var h: float = [4.6, 2.6, 5.2, 3.4, 4.9, 2.2][i]
		Prim.static_box_m(world, Vector3(0.95, h, 0.95),
			Vector3(64 + cos(ang) * 7.5, h / 2.0, -56 + sin(ang) * 7.5), ruin_mat)
		Prim.box_m(world, Vector3(1.2, 0.36, 1.2),
			Vector3(64 + cos(ang) * 7.5, h + 0.18, -56 + sin(ang) * 7.5), ruin_mat)
	Prim.cylinder_m(world, 5.2, 5.8, 0.34, Vector3(64, 0.17, -56),
		Prim.tex_mat("cobble", Color(0.88, 0.9, 0.96), Vector2(5, 5)))
	Prim.box_m(world, Vector3(1.15, 0.62, 0.75), Vector3(64, 0.65, -56),
		Prim.tex_mat("wood_planks", Color(0.72, 0.48, 0.3), Vector2(1.2, 0.8)))
	Prim.box_m(world, Vector3(1.2, 0.3, 0.8), Vector3(64, 1.1, -56),
		Prim.tex_mat("wood_planks", Color(0.8, 0.56, 0.36), Vector2(1.2, 0.6)))
	Prim.box_m(world, Vector3(0.24, 0.34, 0.1), Vector3(64, 0.95, -55.58),
		Prim.gloss_mat(GOLD, 0.28, 0.75, 0.45))
	Prim.ambient_particles(world, "MotasDouradas", Vector3(64, 2.4, -56),
		Vector3(6, 2.2, 6), Color(1, 0.88, 0.5, 0.8), 30, 5.0,
		Vector3(0.2, 0.3, 0.1), Vector3(0, 0.05, 0), 0.045)
	_signpost(world, Vector3(54, 0, -44), "Ruínas Antigas", deg_to_rad(-35))
	# Colina do portal: degraus largos e lanternas de pedra no caminho
	for i in range(4):
		Prim.box_m(world, Vector3(7.5 - i * 0.7, 0.22, 1.5), Vector3(0, 0.11 + i * 0.1, -24.5 - i * 1.45),
			Prim.tex_mat("stone", Color(0.94, 0.96, 1.02), Vector2(3, 0.6)))
	for lz in [-14.0, -20.0, -26.0]:
		for sx in [-3.1, 3.1]:
			Prim.box_m(world, Vector3(0.42, 1.05, 0.42), Vector3(sx, 0.52, lz), ruin_mat)
			Prim.sphere_m(world, 0.2, Vector3(sx, 1.28, lz),
				Prim.gloss_mat(Color(0.65, 0.92, 1), 0.18, 0.0, 1.15))
			Prim.cone_m(world, 0.42, 0.34, Vector3(sx, 1.62, lz),
				Prim.tex_mat("stone", Color(0.9, 0.92, 0.98), Vector2(1, 0.6)))
