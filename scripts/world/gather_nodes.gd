class_name GatherNodes
extends RefCounted
## Nos de coleta (v0.8.0 a v0.14.0): rochas de minerio, arvores e
## arbustos de ervas nos andares 1-7 (Sahr: cacto/cristal/palmeira;
## Pantano: cogumelo luminoso, ervas do brejo, lotus negra, arvore
## do brejo; Ignis: obsidiana, cristal de brasa, ervas de cinza,
## arvore carbonizada; Celeste: cristal/erva/arvore celestes e
## nuvem solidificada). Visual organizado (brilho + rotulo),
## arte original com primitivas, custo baixo para o celular.

const LABELS := {"rocha": "⛏ Minério", "arvore": "🌳 Madeira",
	"arvore_lumen": "🌲 Madeira de Lúmen", "erva": "🌿 Ervas",
	"erva_lumen": "✨ Ervas de Lúmen",
	"rocha_drakmor": "⛏ Veio de Drakmor",
	"cristal_drakmor_no": "💎 Cristal de Drakmor",
	"pinheiro_neve": "🌲 Pinheiro Nevado",
	"erva_montanha": "🌸 Flores Alpinas",
	"cacto_sahr": "🌵 Cacto do Oásis",
	"cristal_sahr_no": "🔶 Cristal de Sahr",
	"erva_deserto_no": "🌿 Ervas do Deserto",
	"palmeira_sahr": "🌴 Palmeira",
	"cogumelo_pantano_no": "🍄 Cogumelo Luminoso",
	"erva_pantano_no": "🌿 Ervas do Pântano",
	"lotus_negra_no": "🪷 Lótus Negra", "arvore_brejo": "🌳 Árvore do Brejo",
	"obsidiana_no": "🖤 Veio de Obsidiana",
	"cristal_brasa_no": "🔶 Cristal de Brasa",
	"erva_cinza_no": "🌿 Ervas de Cinza",
	"arvore_carbonizada": "🌳 Árvore Carbonizada",
	"cristal_celeste_no": "💎 Cristal Celeste",
	"erva_celeste_no": "🌿 Ervas Celestes",
	"arvore_celeste": "🌳 Árvore Celeste",
	"nuvem_no": "☁ Nuvem Solidificada",
	"cristal_espectral_no": "🔮 Cristal Espectral",
	"erva_memorial_no": "🌿 Ervas Memoriais",
	"arvore_morta": "🌳 Árvore Morta",
	"estatua_reino_no": "🗿 Estátua do Reino",
	"cristal_violeta_no": "💎 Cristal Violeta",
	"erva_umbral_no": "🌿 Ervas Umbrais",
	"arvore_sombra": "🌳 Árvore de Sombra",
	"veio_abissal_no": "🧱 Veio Abissal",
	"cristal_aurora_no": "💎 Cristal da Aurora",
	"erva_amanhecer_no": "🌿 Ervas do Amanhecer",
	"arvore_aurora": "🌳 Árvore da Aurora",
	"veio_ouro_no": "🧱 Veio Dourado"}

static func build(parent: Node3D, node_type: String, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = "Coleta_" + node_type
	node.position = pos
	parent.add_child(node)
	match node_type:
		"rocha":
			_rock(node)
		"arvore":
			_tree(node, Color(0.25, 0.72, 0.38), Color(0.45, 0.3, 0.18))
		"arvore_lumen":
			_tree(node, Color(0.16, 0.85, 0.72), Color(0.3, 0.22, 0.34))
		"erva":
			_bush(node, Color(0.3, 0.85, 0.45), Color(1, 0.45, 0.4))
		"erva_lumen":
			_bush(node, Color(0.2, 0.9, 0.78), Color(0.65, 0.95, 1))
		"rocha_drakmor":
			_rock(node, Color(0.5, 0.58, 0.78), Color(0.45, 0.68, 1))
		"cristal_drakmor_no":
			_crystal(node)
		"pinheiro_neve":
			_pine(node)
		"erva_montanha":
			_bush(node, Color(0.35, 0.72, 0.62), Color(1, 0.62, 0.78))
		"cacto_sahr":
			_cactus(node)
		"cristal_sahr_no":
			_crystal_sahr(node)
		"erva_deserto_no":
			_bush(node, Color(0.42, 0.78, 0.4), Color(1, 0.72, 0.35))
		"palmeira_sahr":
			_palm(node)
		"cogumelo_pantano_no":
			_glow_shrooms(node)
		"erva_pantano_no":
			_bush(node, Color(0.3, 0.8, 0.52), Color(0.62, 1, 0.72))
		"lotus_negra_no":
			_black_lotus(node)
		"arvore_brejo":
			_swamp_tree(node)
		"obsidiana_no":
			_rock(node, Color(0.34, 0.32, 0.42), Color(1, 0.58, 0.2))
		"cristal_brasa_no":
			_crystal_ember(node)
		"erva_cinza_no":
			_bush(node, Color(0.62, 0.72, 0.52), Color(1, 0.66, 0.3))
		"arvore_carbonizada":
			_charred_tree(node)
		"cristal_celeste_no":
			_crystal_celeste(node)
		"erva_celeste_no":
			_bush(node, Color(0.45, 0.88, 0.66), Color(0.78, 0.94, 1))
		"arvore_celeste":
			_sky_tree(node)
		"nuvem_no":
			_cloud_rock(node)
		"cristal_espectral_no":
			_crystal_espectral(node)
		"erva_memorial_no":
			_bush(node, Color(0.5, 0.72, 0.66), Color(0.82, 0.72, 1))
		"arvore_morta":
			_dead_tree_gather(node)
		"estatua_reino_no":
			_statue_reino(node)
		"cristal_violeta_no":
			_crystal_violeta(node)
		"erva_umbral_no":
			_bush(node, Color(0.42, 0.34, 0.78), Color(0.92, 0.62, 1))
		"arvore_sombra":
			_shadow_tree_gather(node)
		"veio_abissal_no":
			_rock(node, Color(0.36, 0.32, 0.56), Color(0.9, 0.55, 1))
		"cristal_aurora_no":
			_crystal_aurora(node)
		"erva_amanhecer_no":
			_bush(node, Color(0.72, 0.85, 0.45), Color(1, 0.85, 0.45))
		"arvore_aurora":
			_aurora_tree_gather(node)
		"veio_ouro_no":
			_rock(node, Color(0.96, 0.9, 0.82), Color(1, 0.8, 0.35))
	Prim.soft_disc(node, 1.15, Vector3(0, 0.03, 0), 0.22)
	var label_color := Color(1, 0.9, 0.55)
	if node_type.ends_with("lumen"):
		label_color = Color(0.65, 1, 0.95)
	elif node_type.contains("drakmor") or node_type in ["pinheiro_neve",
			"erva_montanha"]:
		label_color = Color(0.78, 0.92, 1)
	elif node_type.contains("sahr") or node_type == "erva_deserto_no":
		label_color = Color(1, 0.86, 0.55)
	elif node_type.contains("pantano") or node_type in ["lotus_negra_no",
			"arvore_brejo"]:
		label_color = Color(0.72, 1, 0.82)
	elif node_type in ["obsidiana_no", "cristal_brasa_no", "erva_cinza_no",
			"arvore_carbonizada"]:
		label_color = Color(1, 0.82, 0.52)
	elif node_type in ["cristal_celeste_no", "erva_celeste_no",
			"arvore_celeste", "nuvem_no"]:
		label_color = Color(0.78, 0.94, 1)
	elif node_type in ["cristal_espectral_no", "erva_memorial_no",
			"arvore_morta", "estatua_reino_no"]:
		label_color = Color(0.85, 0.8, 1)
	elif node_type in ["cristal_violeta_no", "erva_umbral_no",
			"arvore_sombra", "veio_abissal_no"]:
		label_color = Color(0.94, 0.76, 1)
	elif node_type in ["cristal_aurora_no", "erva_amanhecer_no",
			"arvore_aurora", "veio_ouro_no"]:
		label_color = Color(1, 0.9, 0.58)
	Prim.label3d(node, str(LABELS.get(node_type, "Coleta")),
		Vector3(0, 2.45, 0), label_color, 44)
	return node

static func _rock(node: Node3D, tint := Color(0.72, 0.74, 0.8),
		vein := Color(1, 0.55, 0.22)) -> void:
	var rock_mat := Prim.tex_mat("rock", tint, Vector2(1.5, 1.5))
	var main := Prim.sphere_m(node, 0.95, Vector3(0, 0.62, 0), rock_mat)
	main.scale = Vector3(1.15, 0.82, 1.0)
	var side := Prim.sphere_m(node, 0.55, Vector3(0.85, 0.38, 0.35), rock_mat)
	side.scale = Vector3(1.0, 0.75, 1.0)
	var side2 := Prim.sphere_m(node, 0.42, Vector3(-0.8, 0.3, -0.3), rock_mat)
	side2.scale = Vector3(1.0, 0.7, 1.0)
	# Veios de minerio brilhando (ferro laranja + prata).
	var iron := Prim.gloss_mat(vein, 0.25, 0.4, 0.85)
	var silver := Prim.gloss_mat(Color(0.9, 0.95, 1), 0.15, 0.7, 0.8)
	for spec in [[Vector3(0.55, 1.05, 0.55), iron], [Vector3(-0.62, 0.9, 0.5), iron],
			[Vector3(0.05, 1.42, 0.3), silver], [Vector3(0.95, 0.68, 0.62), iron],
			[Vector3(-0.95, 0.55, 0.25), silver], [Vector3(0.3, 0.72, 0.92), silver]]:
		var crystal := Prim.cone_m(node, 0.2, 0.68, spec[0], spec[1])
		crystal.rotation.z = deg_to_rad(randf_range(-24, 24))
	Prim.sphere(node, 0.12, Vector3(0, 1.95, 0), Color(1, 0.8, 0.4), 1.2)

static func _tree(node: Node3D, leaf: Color, trunk: Color) -> void:
	var bark := Prim.tex_mat("bark", trunk.lightened(0.35), Vector2(1, 2))
	Prim.cylinder_m(node, 0.24, 0.38, 1.7, Vector3(0, 0.85, 0), bark)
	var branch := Prim.cylinder_m(node, 0.09, 0.14, 0.9, Vector3(0.42, 1.75, 0), bark)
	branch.rotation.z = deg_to_rad(-38)
	var foliage := Prim.tex_mat("foliage", leaf.lightened(0.25), Vector2(2, 2))
	var crown := Prim.sphere_m(node, 1.15, Vector3(0, 2.55, 0), foliage)
	crown.scale = Vector3(1.1, 0.92, 1.1)
	var crown2 := Prim.sphere_m(node, 0.78, Vector3(0.85, 2.05, 0.25), foliage)
	crown2.scale = Vector3(1, 0.85, 1)
	var crown3 := Prim.sphere_m(node, 0.7, Vector3(-0.8, 2.15, -0.2), foliage)
	crown3.scale = Vector3(1, 0.85, 1)
	# Frutas/pontos de luz indicando que da para coletar.
	for i in range(7):
		var angle := float(i) * TAU / 7.0
		Prim.sphere(node, 0.1, Vector3(cos(angle) * 1.05, 2.35 + sin(angle * 2.0) * 0.35,
			sin(angle) * 1.05), Color(1, 0.55, 0.35), 0.7)

static func _bush(node: Node3D, leaf: Color, fruit: Color) -> void:
	var foliage := Prim.tex_mat("foliage", leaf.lightened(0.3), Vector2(1.5, 1.5))
	var main := Prim.sphere_m(node, 0.72, Vector3(0, 0.55, 0), foliage)
	main.scale = Vector3(1.25, 0.78, 1.1)
	var side := Prim.sphere_m(node, 0.48, Vector3(0.68, 0.42, 0.3), foliage)
	side.scale = Vector3(1.1, 0.75, 1)
	var side2 := Prim.sphere_m(node, 0.44, Vector3(-0.66, 0.4, -0.25), foliage)
	side2.scale = Vector3(1.1, 0.75, 1)
	for i in range(9):
		var angle := float(i) * TAU / 9.0 + 0.4
		Prim.sphere(node, 0.09, Vector3(cos(angle) * 0.82, 0.72 + sin(angle * 3.0) * 0.18,
			sin(angle) * 0.72), fruit, 0.85)
	# Folhinhas subindo (herbinhas).
	for i in range(5):
		var angle := float(i) * TAU / 5.0
		var sprout := Prim.cone(node, 0.09, 0.42,
			Vector3(cos(angle) * 0.45, 1.12, sin(angle) * 0.4), leaf.lightened(0.45))
		sprout.rotation.z = deg_to_rad(cos(angle) * 18.0)

static func _crystal(node: Node3D) -> void:
	# Agrupamento de cristais de Drakmor sobre base de rocha nevada.
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("rock", Color(0.55, 0.62, 0.8), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(0.5, 0.88, 1), 0.14, 0.0, 1.05, 0.95)
	var mat2 := Prim.gloss_mat(Color(0.72, 0.62, 1), 0.14, 0.0, 0.95, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(0.82, 0.96, 1), 1.5)
	Prim.ambient_particles(node, "BrilhoCristal", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(0.65, 0.92, 1, 0.9),
		14, 1.8, Vector3(0, 0.35, 0), Vector3.ZERO, 0.04)

static func _pine(node: Node3D) -> void:
	# Pinheiro nevado coletavel: camadas verde-azuladas com neve.
	Prim.cylinder_m(node, 0.2, 0.34, 1.5, Vector3(0, 0.75, 0),
		Prim.tex_mat("bark", Color(0.6, 0.46, 0.34), Vector2(1.2, 2)))
	var leaf := Prim.tex_mat("foliage", Color(0.18, 0.56, 0.54), Vector2(2.2, 1.8))
	var snow := Prim.tex_mat("plaster", Color(0.97, 1.01, 1.12), Vector2(2, 1.2))
	for i in range(3):
		var r := 1.35 - i * 0.36
		var y := 1.55 + i * 0.95
		Prim.cone_m(node, r, 1.55, Vector3(0, y, 0), leaf)
		var cap := Prim.cone_m(node, r * 0.8, 0.5, Vector3(0, y + 0.48, 0), snow)
		cap.scale.y = 0.7
	Prim.sphere(node, 0.1, Vector3(0, 3.95, 0), Color(0.78, 0.93, 1), 0.9)

static func _cactus(node: Node3D) -> void:
	# Cacto coletavel do oasis: corpo verde, bracos, flores e frutas.
	var green := Prim.tex_mat("foliage", Color(0.26, 0.76, 0.44), Vector2(1.4, 2))
	Prim.capsule_m(node, 0.42, 2.2, Vector3(0, 1.1, 0), green)
	for sx in [-1.0, 1.0]:
		var arm := Prim.capsule_m(node, 0.24, 1.1,
			Vector3(sx * 0.64, 1.3, 0), green)
		arm.rotation.z = deg_to_rad(-sx * 24)
		Prim.sphere(node, 0.11, Vector3(sx * 0.84, 1.92, 0.14),
			Color(1, 0.5, 0.62), 0.6)
	for spec in [Vector3(-0.3, 1.72, 0.34), Vector3(0.34, 1.45, 0.3),
			Vector3(0.05, 2.05, 0.3)]:
		Prim.sphere(node, 0.14, spec, Color(1, 0.62, 0.4), 0.75)
	Prim.sphere(node, 0.15, Vector3(0, 2.32, 0), Color(1, 0.55, 0.68), 0.7)

static func _crystal_sahr(node: Node3D) -> void:
	# Cristais ambar de Sahr sobre base de arenito.
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("rock", Color(0.98, 0.76, 0.54), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(1, 0.72, 0.3), 0.14, 0.0, 1.05, 0.95)
	var mat2 := Prim.gloss_mat(Color(1, 0.85, 0.45), 0.14, 0.0, 0.95, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(1, 0.9, 0.55), 1.5)
	Prim.ambient_particles(node, "BrilhoCristalSahr", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(1, 0.82, 0.45, 0.9),
		14, 1.8, Vector3(0, 0.35, 0), Vector3.ZERO, 0.04)

static func _palm(node: Node3D) -> void:
	# Palmeira coletavel: tronco curvo, folhas e tamaras douradas.
	var trunk_mat := Prim.tex_mat("bark", Color(0.84, 0.66, 0.46), Vector2(1.2, 2.4))
	for i in range(4):
		var seg := Prim.cylinder_m(node, 0.16 - i * 0.02, 0.21 - i * 0.02, 1.1,
			Vector3(i * 0.14, 0.55 + i * 1.0, 0), trunk_mat)
		seg.rotation.z = deg_to_rad(-8)
	var top := Vector3(0.55, 4.35, 0)
	var leaf_mat := Prim.tex_mat("foliage", Color(0.24, 0.8, 0.44), Vector2(2.2, 1.2))
	for i in range(7):
		var angle := TAU * float(i) / 7.0
		var leaf := Prim.sphere_m(node, 1.0,
			top + Vector3(sin(angle) * 1.0, 0.26, cos(angle) * 1.0), leaf_mat)
		leaf.scale = Vector3(0.34, 0.13, 1.2)
		leaf.rotation.y = angle
		leaf.rotation.x = deg_to_rad(24)
	Prim.sphere(node, 0.32, top + Vector3(0, 0.1, 0), Color(0.32, 0.74, 0.4))
	for i in range(7):
		var angle := TAU * float(i) / 7.0 + 0.3
		Prim.sphere(node, 0.13,
			top + Vector3(sin(angle) * 0.44, -0.36, cos(angle) * 0.44),
			Color(1, 0.68, 0.28), 0.6)

static func _glow_shrooms(node: Node3D) -> void:
	# Grupo de cogumelos luminosos coletaveis do Pantano.
	for spec in [[Vector3(0, 0, 0), 1.25, Color(0.5, 0.98, 0.88)],
			[Vector3(0.75, 0, 0.4), 0.85, Color(0.72, 0.55, 1)],
			[Vector3(-0.7, 0, 0.3), 0.7, Color(0.55, 1, 0.6)],
			[Vector3(0.3, 0, -0.65), 0.6, Color(1, 0.66, 0.85)]]:
		var pos: Vector3 = spec[0]
		var sc: float = spec[1]
		Prim.cylinder_m(node, 0.2 * sc, 0.32 * sc, 0.85 * sc,
			pos + Vector3(0, 0.42 * sc, 0),
			Prim.tex_mat("cloth", Color(0.92, 0.9, 0.8), Vector2(1.4, 1)))
		var cap := Prim.sphere_m(node, 0.72 * sc, pos + Vector3(0, 0.98 * sc, 0),
			Prim.gloss_mat(spec[2], 0.28, 0.0, 0.9))
		cap.scale.y = 0.6
		Prim.sphere(node, 0.11 * sc, pos + Vector3(-0.3 * sc, 1.3 * sc, 0.3 * sc),
			Color(0.92, 1, 0.96), 1.3)
	Prim.ambient_particles(node, "EsporosColeta", Vector3(0, 1.3, 0),
		Vector3(0.8, 0.6, 0.8), Color(0.65, 1, 0.9, 0.9),
		14, 1.8, Vector3(0, 0.4, 0), Vector3.ZERO, 0.045)

static func _black_lotus(node: Node3D) -> void:
	# Lotus negra sobre agua escura: petalas roxas e centro luminoso.
	var water := Prim.cylinder_m(node, 1.25, 1.35, 0.12, Vector3(0, 0.06, 0),
		Prim.tex_mat("water", Color(0.1, 0.3, 0.34), Vector2(2, 2),
			0.12, 0.94, 0.18))
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var lily := Prim.cylinder_m(node, 0.42, 0.48, 0.06,
			Vector3(sin(angle) * 0.85, 0.15, cos(angle) * 0.85),
			Prim.tex_mat("foliage", Color(0.3, 0.78, 0.48), Vector2(1.4, 1.4)))
		lily.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var petal := Prim.sphere_m(node, 0.3,
			Vector3(sin(angle) * 0.38, 0.42, cos(angle) * 0.38),
			Prim.gloss_mat(Color(0.34, 0.2, 0.52), 0.3, 0.0, 0.55))
		petal.scale = Vector3(0.65, 0.5, 1.15)
		petal.rotation.y = angle
		petal.rotation.x = deg_to_rad(-24)
	Prim.sphere(node, 0.2, Vector3(0, 0.55, 0), Color(0.75, 1, 0.85), 1.4)
	Prim.ambient_particles(node, "BrilhoLotus", Vector3(0, 0.8, 0),
		Vector3(0.6, 0.5, 0.6), Color(0.8, 0.7, 1, 0.9),
		12, 1.8, Vector3(0, 0.4, 0), Vector3.ZERO, 0.045)

static func _swamp_tree(node: Node3D) -> void:
	# Arvore do brejo coletavel: tronco retorcido, musgo e cogumelos.
	var bark := Prim.tex_mat("bark", Color(0.52, 0.46, 0.4), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(node, 0.26, 0.46, 3.0, Vector3(0, 1.5, 0), bark)
	trunk.rotation.z = deg_to_rad(5)
	for i in range(3):
		var angle := TAU * float(i) / 3.0 + 0.5
		var branch := Prim.cylinder_m(node, 0.06, 0.14, 1.7,
			Vector3(sin(angle) * 0.7, 3.1, cos(angle) * 0.7), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 50.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 50.0)
		var moss := Prim.cone(node, 0.18, 0.9,
			Vector3(sin(angle) * 1.3, 2.85, cos(angle) * 1.3),
			Color(0.42, 0.86, 0.6))
		moss.rotation.x = deg_to_rad(180)
	var crown := Prim.sphere_m(node, 1.15, Vector3(0.15, 3.7, 0),
		Prim.tex_mat("foliage", Color(0.3, 0.72, 0.5), Vector2(2, 1.6)))
	crown.scale = Vector3(1.15, 0.8, 1.1)
	for spec in [Vector3(0.42, 1.1, 0.3), Vector3(-0.4, 1.7, 0.28),
			Vector3(0.3, 2.2, -0.34)]:
		Prim.sphere(node, 0.15, spec, Color(0.55, 1, 0.85), 1.0)

static func _crystal_ember(node: Node3D) -> void:
	# Cristais de brasa sobre base de obsidiana (Terras de Ignis).
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("rock", Color(0.34, 0.32, 0.42), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(1, 0.55, 0.18), 0.14, 0.0, 1.1, 0.95)
	var mat2 := Prim.gloss_mat(Color(1, 0.78, 0.32), 0.14, 0.0, 1.2, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(1, 0.86, 0.45), 1.6)
	Prim.ambient_particles(node, "BrasasCristal", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(1, 0.7, 0.36, 0.9),
		14, 1.8, Vector3(0.2, 0.6, 0), Vector3.ZERO, 0.04)

static func _charred_tree(node: Node3D) -> void:
	# Arvore carbonizada coletavel: tronco negro com brasas vivas.
	var bark := Prim.tex_mat("bark", Color(0.32, 0.28, 0.3), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(node, 0.26, 0.46, 3.0, Vector3(0, 1.5, 0), bark)
	trunk.rotation.z = deg_to_rad(5)
	for i in range(3):
		var angle := TAU * float(i) / 3.0 + 0.5
		var branch := Prim.cylinder_m(node, 0.06, 0.14, 1.7,
			Vector3(sin(angle) * 0.7, 3.1, cos(angle) * 0.7), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 50.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 50.0)
		Prim.sphere(node, 0.09,
			Vector3(sin(angle) * 1.3, 3.55, cos(angle) * 1.3),
			Color(1, 0.62, 0.26), 1.3)
	for spec in [Vector3(0.4, 1.1, 0.3), Vector3(-0.36, 1.9, 0.28),
			Vector3(0.24, 2.5, -0.3)]:
		Prim.sphere(node, 0.11, spec, Color(1, 0.56, 0.18), 1.4)
	Prim.ambient_particles(node, "BrasasArvore", Vector3(0, 2.0, 0),
		Vector3(0.8, 1.0, 0.8), Color(1, 0.7, 0.36, 0.9),
		12, 1.8, Vector3(0.25, 0.65, 0), Vector3.ZERO, 0.04)

static func _crystal_celeste(node: Node3D) -> void:
	# Cristais celestes sobre base de marmore claro (Arquipelago).
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("cobble", Color(0.94, 0.94, 0.9), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(0.55, 0.9, 1), 0.14, 0.0, 1.1, 0.95)
	var mat2 := Prim.gloss_mat(Color(0.88, 0.78, 1), 0.14, 0.0, 1.0, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(1, 0.96, 0.8), 1.6)
	Prim.ambient_particles(node, "BrilhoCristalCeleste", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(0.8, 0.95, 1, 0.9),
		14, 1.8, Vector3(0.25, 0.55, 0), Vector3.ZERO, 0.04)

static func _sky_tree(node: Node3D) -> void:
	# Arvore celeste coletavel: tronco claro, copa verde-azulada e
	# flores de luz (madeira celeste + fibras).
	var bark := Prim.tex_mat("bark", Color(0.72, 0.6, 0.5), Vector2(1.2, 2.2))
	Prim.cylinder_m(node, 0.24, 0.42, 2.9, Vector3(0, 1.45, 0), bark)
	for i in range(3):
		var angle := TAU * float(i) / 3.0 + 0.4
		var branch := Prim.cylinder_m(node, 0.05, 0.12, 1.5,
			Vector3(sin(angle) * 0.58, 2.95, cos(angle) * 0.58), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 46.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 46.0)
	var leaf := Prim.tex_mat("foliage", Color(0.5, 0.9, 0.66), Vector2(2, 1.8))
	for spec in [[Vector3(0, 3.9, 0), 1.4], [Vector3(0.95, 3.35, 0.3), 0.95],
			[Vector3(-0.9, 3.45, -0.25), 1.0]]:
		var crown := Prim.sphere_m(node, spec[1], spec[0], leaf)
		crown.scale.y = 0.82
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		Prim.sphere(node, 0.13,
			Vector3(sin(angle) * 1.25, 3.65 + (i % 2) * 0.4,
				cos(angle) * 1.1),
			Color(1, 0.76, 0.86) if i % 2 == 0 else Color(0.8, 0.94, 1),
			0.9)
	Prim.ambient_particles(node, "PetalasArvoreCeleste", Vector3(0, 3.2, 0),
		Vector3(1.1, 0.9, 1.1), Color(1, 0.85, 0.9, 0.9),
		14, 2.4, Vector3(0.7, -0.4, 0.15), Vector3.ZERO, 0.06, false)

static func _cloud_rock(node: Node3D) -> void:
	# Nuvem solidificada mineravel: tufos brancos com veios de cristal.
	var cloud := Prim.tex_mat("cloth", Color(0.96, 0.97, 1), Vector2(2, 1.6))
	for spec in [[Vector3(0, 0.62, 0), 0.95], [Vector3(0.78, 0.45, 0.3), 0.62],
			[Vector3(-0.75, 0.42, -0.28), 0.58], [Vector3(0.1, 1.05, -0.15), 0.66]]:
		var puff := Prim.sphere_m(node, spec[1], spec[0], cloud)
		puff.scale.y = 0.72
	var vein := Prim.gloss_mat(Color(0.62, 0.9, 1), 0.2, 0.2, 0.95)
	for spec in [Vector3(0.5, 1.05, 0.5), Vector3(-0.55, 0.9, 0.42),
			Vector3(0.05, 1.5, 0.25)]:
		var crystal := Prim.cone_m(node, 0.17, 0.62, spec, vein)
		crystal.rotation.z = deg_to_rad(randf_range(-20, 20))
	Prim.sphere(node, 0.12, Vector3(0, 1.95, 0), Color(0.85, 0.96, 1), 1.3)
	Prim.ambient_particles(node, "MotasNuvem", Vector3(0, 1.1, 0),
		Vector3(0.9, 0.7, 0.9), Color(0.9, 0.96, 1, 0.9),
		14, 2.0, Vector3(0.6, 0.3, 0), Vector3.ZERO, 0.06)

static func _crystal_espectral(node: Node3D) -> void:
	# Cristais espectrais violetas sobre base de pedra do reino.
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("stone", Color(0.62, 0.66, 0.8), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(0.72, 0.58, 1), 0.14, 0.0, 1.1, 0.95)
	var mat2 := Prim.gloss_mat(Color(0.62, 0.9, 1), 0.14, 0.0, 1.0, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(0.85, 0.8, 1), 1.6)
	Prim.ambient_particles(node, "AlmasCristalEspectral", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(0.82, 0.72, 1, 0.9),
		14, 1.8, Vector3(0.2, 0.55, 0), Vector3.ZERO, 0.04)

static func _dead_tree_gather(node: Node3D) -> void:
	# Arvore morta coletavel: tronco palido, galhos nus e almas.
	var bark := Prim.tex_mat("bark", Color(0.56, 0.54, 0.62), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(node, 0.24, 0.44, 3.0, Vector3(0, 1.5, 0), bark)
	trunk.rotation.z = deg_to_rad(4)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + 0.45
		var branch := Prim.cylinder_m(node, 0.045, 0.13, 1.8,
			Vector3(sin(angle) * 0.74, 3.25, cos(angle) * 0.74), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 54.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 54.0)
		Prim.sphere(node, 0.09,
			Vector3(sin(angle) * 1.42, 3.85, cos(angle) * 1.42),
			Color(0.72, 0.92, 1), 1.15)
	Prim.ambient_particles(node, "AlmasArvoreMorta", Vector3(0, 2.2, 0),
		Vector3(0.9, 1.0, 0.9), Color(0.78, 0.9, 1, 0.9),
		12, 2.0, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.05)

static func _statue_reino(node: Node3D) -> void:
	# Estatua partida mineravel: cavaleiro de pedra com veios de alma.
	var stone := Prim.tex_mat("stone", Color(0.7, 0.74, 0.88), Vector2(1.6, 1.6))
	Prim.box_m(node, Vector3(1.5, 0.5, 1.5), Vector3(0, 0.25, 0), stone)
	Prim.capsule_m(node, 0.42, 1.7, Vector3(0, 1.35, 0), stone)
	Prim.sphere_m(node, 0.36, Vector3(0, 2.5, 0), stone)
	Prim.cone_m(node, 0.4, 0.7, Vector3(0, 3.0, 0), stone)
	Prim.box(node, Vector3(0.48, 0.09, 0.07), Vector3(0, 2.52, 0.34),
		Color(0.72, 0.92, 1), 1.2)
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(node, 0.32, Vector3(sx * 0.56, 2.0, 0), stone)
	var vein := Prim.gloss_mat(Color(0.72, 0.62, 1), 0.2, 0.2, 1.0)
	for spec in [Vector3(0.42, 0.95, 0.42), Vector3(-0.48, 0.75, 0.36),
			Vector3(0.05, 1.55, 0.44)]:
		var crystal := Prim.cone_m(node, 0.15, 0.58, spec, vein)
		crystal.rotation.z = deg_to_rad(randf_range(-20, 20))
	Prim.sphere(node, 0.12, Vector3(0, 3.45, 0), Color(0.82, 0.76, 1), 1.3)
	Prim.ambient_particles(node, "AlmasEstatua", Vector3(0, 1.6, 0),
		Vector3(0.7, 0.9, 0.7), Color(0.82, 0.76, 1, 0.9),
		12, 1.9, Vector3(0.25, 0.5, 0), Vector3.ZERO, 0.045)

static func _crystal_violeta(node: Node3D) -> void:
	# Cristais violeta do abismo sobre base de obsidiana.
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("stone", Color(0.36, 0.32, 0.56), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(0.85, 0.45, 1), 0.14, 0.0, 1.35, 0.95)
	var mat2 := Prim.gloss_mat(Color(0.45, 0.85, 1), 0.14, 0.0, 1.15, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(0.98, 0.85, 1), 1.8)
	Prim.ambient_particles(node, "MotasCristalVioleta", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(0.92, 0.66, 1, 0.9),
		14, 1.8, Vector3(0.2, 0.55, 0), Vector3.ZERO, 0.04)

static func _shadow_tree_gather(node: Node3D) -> void:
	# Arvore de sombra coletavel: tronco negro, copa umbral e motas.
	var bark := Prim.tex_mat("bark", Color(0.3, 0.26, 0.46), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(node, 0.24, 0.44, 3.0, Vector3(0, 1.5, 0), bark)
	trunk.rotation.z = deg_to_rad(4)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + 0.45
		var branch := Prim.cylinder_m(node, 0.045, 0.13, 1.8,
			Vector3(sin(angle) * 0.74, 3.25, cos(angle) * 0.74), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 54.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 54.0)
		Prim.sphere(node, 0.1,
			Vector3(sin(angle) * 1.42, 3.85, cos(angle) * 1.42),
			Color(0.9, 0.6, 1), 1.5)
	var canopy := Prim.sphere_m(node, 1.35, Vector3(0, 4.0, 0),
		Prim.gloss_mat(Color(0.44, 0.32, 0.82), 0.4, 0.0, 0.6, 0.74))
	canopy.scale = Vector3(1.25, 0.72, 1.25)
	canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.ambient_particles(node, "MotasArvoreSombra", Vector3(0, 2.4, 0),
		Vector3(0.9, 1.0, 0.9), Color(0.9, 0.66, 1, 0.9),
		12, 2.0, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.045)

static func _crystal_aurora(node: Node3D) -> void:
	# Cristais da aurora rose-dourados sobre base de marmore claro.
	var base := Prim.sphere_m(node, 0.85, Vector3(0, 0.32, 0),
		Prim.tex_mat("stone", Color(0.96, 0.91, 0.84), Vector2(1.5, 1.5)))
	base.scale = Vector3(1.15, 0.55, 1.0)
	var mat := Prim.gloss_mat(Color(1, 0.72, 0.78), 0.14, 0.0, 1.35, 0.95)
	var mat2 := Prim.gloss_mat(Color(1, 0.86, 0.48), 0.14, 0.0, 1.2, 0.95)
	for spec in [[Vector3(0, 1.15, 0), 0.4, 1.9, 0.0, mat],
			[Vector3(0.55, 0.82, 0.28), 0.28, 1.25, -17.0, mat2],
			[Vector3(-0.52, 0.72, -0.22), 0.24, 1.05, 15.0, mat],
			[Vector3(0.12, 0.6, -0.52), 0.2, 0.85, 7.0, mat2]]:
		var crystal := Prim.cone_m(node, spec[1], spec[2], spec[0], spec[4])
		crystal.rotation.z = deg_to_rad(spec[3])
	Prim.sphere(node, 0.13, Vector3(0, 2.18, 0), Color(1, 0.92, 0.6), 1.9)
	Prim.ambient_particles(node, "EstrelasCristalAurora", Vector3(0, 1.2, 0),
		Vector3(0.7, 0.8, 0.7), Color(1, 0.85, 0.58, 0.92),
		14, 1.8, Vector3(0.2, 0.55, 0), Vector3.ZERO, 0.04)

static func _aurora_tree_gather(node: Node3D) -> void:
	# Arvore da aurora coletavel: tronco claro, copa rose e estrelas.
	var bark := Prim.tex_mat("bark", Color(0.72, 0.58, 0.52), Vector2(1.2, 2.2))
	var trunk := Prim.cylinder_m(node, 0.24, 0.44, 3.0, Vector3(0, 1.5, 0), bark)
	trunk.rotation.z = deg_to_rad(4)
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + 0.45
		var branch := Prim.cylinder_m(node, 0.045, 0.13, 1.8,
			Vector3(sin(angle) * 0.74, 3.25, cos(angle) * 0.74), bark)
		branch.rotation.z = deg_to_rad(sin(angle) * 54.0)
		branch.rotation.x = deg_to_rad(-cos(angle) * 54.0)
		Prim.sphere(node, 0.1,
			Vector3(sin(angle) * 1.42, 3.85, cos(angle) * 1.42),
			Color(1, 0.88, 0.5), 1.6)
	var canopy := Prim.sphere_m(node, 1.35, Vector3(0, 4.0, 0),
		Prim.gloss_mat(Color(1, 0.72, 0.78), 0.4, 0.0, 0.6, 0.78))
	canopy.scale = Vector3(1.25, 0.72, 1.25)
	canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Prim.ambient_particles(node, "EstrelasArvoreAurora", Vector3(0, 2.4, 0),
		Vector3(0.9, 1.0, 0.9), Color(1, 0.86, 0.6, 0.92),
		12, 2.0, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.045)
