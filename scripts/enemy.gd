class_name Enemy
extends CharacterBody3D
## Inimigo do prototipo: IA simples (ocioso/patrulha, persegue, ataca),
## barra de HP, morte com XP/moedas/material (drop placeholder do Doc 05).

var data: Dictionary = {}
var game: Node = null
var hp := 10.0
var max_hp := 10.0
var home := Vector3.ZERO
var state := "idle"
var wander_target := Vector3.ZERO
var wander_timer := 0.0
var attack_cooldown := 0.0
var dead := false
var respawn_timer := 0.0
var body_root: Node3D
var hp_bar: MeshInstance3D
var hp_bar_bg: MeshInstance3D
var anim_t := 0.0
var flash_timer := 0.0
var zone_level := 1  # nivel da zona onde nasceu (v0.4.1)
var floor_id := 1  # andar da torre (v0.7.0)
var scaled: Dictionary = {}  # estatisticas escaladas pelo nivel efetivo
var name_label: Label3D = null
var boss_phase := 1  # elite: fase 2 abaixo de 50% do HP (v0.6.0)
# Guardiao de Drakmor (v0.10.0): 3 fases (65%/30%) + sopro telegrafado.
var slam_timer := 5.0
var slam_telegraph := 0.0
var slam_ring: MeshInstance3D = null
var breath_timer := 7.0
var breath_telegraph := 0.0
var breath_dir := Vector3.FORWARD
var breath_marker: MeshInstance3D = null
var _wings: Array = []
# Andar 4 (v0.11.0): maldicao da mumia e mergulho do verme.
var curse_timer := 4.0
var burrow_timer := 6.0
var burrowed := 0.0
# Andar 5 (v0.12.0): salto/cuspe do sapo, teleporte do espectro,
# emboscada do crocodilo e pocas telegrafadas da Guardia.
var spit_timer := 4.0
var leap_timer := 3.0
var leap_time := 0.0
var leap_dir := Vector3.FORWARD
var teleport_timer := 5.0
var submerged := false
var pool_timer := 6.0
var pool_telegraph := 0.0
var pool_pos := Vector3.ZERO
var pool_marker: Node3D = null
# Andar 6 (v0.13.0): cuspe de fogo da salamandra, golpe pesado
# telegrafado do golem de obsidiana e mergulho da harpia de cinzas.
# Andar 7 (v0.14.0): harpia celeste mergulha, golem de nuvem
# telegrafa o golpe, espirito do vento sopra rajada que empurra e
# o Guardiao Celeste (serafim) tem 3 fases com sopro/circulos de
# vento telegrafados. Cair da ilha devolve o inimigo ao ninho.
var swoop_timer := 4.0
var swoop_time := 0.0
var swoop_dir := Vector3.FORWARD
# Andar 8 (v0.15.0): cavaleiro espectral investe, gargula paira e
# telegrafa o golpe, mago caido teleporta e amaldicoa, Rei Esquecido
# (elite) tem 3 fases, invoca a guarda espectral e marca circulos
# de almas telegrafados.
# Andar 9 (v0.16.0): devorador do vazio investe de boca aberta,
# cultista umbral teleporta e amaldicoa, besta abissal telegrafa o
# golpe pesado, Senhor Abissal (elite) tem 3 fases, invoca servos
# do vazio (teto no main) e marca zonas do vazio que puxam.
# Andar 10 (v0.17.0): sentinela celestial telegrafa o golpe,
# querubim guardiao mergulha, estrela viva teleporta e lanca luz,
# Supremo Guardiao do Trono (elite final) tem 3 fases com furia no
# HP baixo, invoca guardas (teto no main) e marca zonas radiantes
# (teto no main).
var summon_timer := 9.0
var summoned := false  # guarda invocada pelo Rei (some com ele)

func setup(p_data: Dictionary, p_game: Node, pos: Vector3,
		p_zone_level := 1, p_floor := 1) -> void:
	floor_id = p_floor
	data = p_data
	game = p_game
	position = pos
	home = pos
	zone_level = maxi(1, p_zone_level)
	collision_layer = 4
	collision_mask = 1
	_build_visual()
	_build_hp_bar()
	if str(data.get("tipo", "")) == "crocodilo":
		submerged = true  # emboscada: comeca escondido na agua negra
		body_root.position.y = -0.85
	rescale(1, true)

## Recalcula HP/dano/defesas/XP pelo nivel efetivo: zona + ajuste
## adaptativo parcial (teto por criatura). Chamado ao entrar no jogo e
## a cada renascimento; nunca no meio de uma luta.
func rescale(player_level: int, full := false) -> void:
	var level := Combat.adaptive_level(zone_level, player_level,
		int(data.get("adaptivo_max", 0)))
	# New Game+ (v0.17.0): replay opcional com inimigos +5 niveis
	# (personagem preservado; ligado/desligado na pausa).
	if game and is_instance_valid(game.player) \
			and bool(game.player.state.get("ng_plus_ativo", false)):
		level += 5
	scaled = Combat.enemy_stats(data, level)
	var frac := 1.0 if full or max_hp <= 0.0 else clampf(hp / max_hp, 0.0, 1.0)
	max_hp = float(scaled["hp"])
	hp = max_hp * frac
	if name_label:
		var elite := bool(data.get("elite", false))
		name_label.text = "%s  Nv. %d" % [str(data["nome"]), level]
		name_label.modulate = Color(1, 0.85, 0.3) if elite else Color(0.92, 0.97, 1)

func level() -> int:
	return int(scaled.get("nivel", zone_level))

func _build_visual() -> void:
	body_root = Node3D.new()
	add_child(body_root)
	var s := float(data.get("escala", 1.0))
	var color := Color.html(str(data.get("cor", "#888888")))
	match str(data["tipo"]):
		"slime":
			# Gelatina translucida e brilhante, nucleo teal (paleta do design).
			var b := Prim.sphere_m(body_root, 0.55, Vector3(0, 0.45, 0),
				Prim.gloss_mat(color, 0.14, 0.0, 0.22, 0.82))
			b.scale.y = 0.75
			Prim.sphere_m(body_root, 0.26, Vector3(0, 0.42, 0),
				Prim.gloss_mat(Color(0.1, 0.85, 0.72), 0.2, 0.0, 0.7, 0.9))
			Prim.sphere_m(body_root, 0.14, Vector3(-0.2, 0.72, 0.34),
				Prim.gloss_mat(Color(1, 1, 1), 0.1, 0.0, 0.5, 0.75))
			Prim.sphere(body_root, 0.09, Vector3(-0.18, 0.55, 0.48), Color(0.06, 0.12, 0.14))
			Prim.sphere(body_root, 0.09, Vector3(0.18, 0.55, 0.48), Color(0.06, 0.12, 0.14))
			Prim.sphere(body_root, 0.035, Vector3(-0.15, 0.59, 0.55), Color(1, 1, 1), 0.6)
			Prim.sphere(body_root, 0.035, Vector3(0.21, 0.59, 0.55), Color(1, 1, 1), 0.6)
			# Rostinho fofo: bochechas, boquinha e brotinho na cabeca
			for sx in [-1.0, 1.0]:
				var blush := Prim.sphere(body_root, 0.085, Vector3(sx * 0.34, 0.42, 0.42), Color(1, 0.6, 0.66), 0.0, 0.6)
				blush.scale = Vector3(1.1, 0.55, 0.4)
			var mouth := Prim.torus(body_root, 0.045, 0.065, Vector3(0, 0.42, 0.52), Color(0.1, 0.3, 0.32))
			mouth.scale = Vector3(1, 0.65, 0.4)
			Prim.cylinder(body_root, 0.02, 0.025, 0.18, Vector3(0, 0.92, 0), Color(0.2, 0.55, 0.25))
			var leaf1 := Prim.sphere_m(body_root, 0.13, Vector3(-0.1, 1.04, 0),
				Prim.tex_mat("foliage", Color(0.3, 0.85, 0.4), Vector2(1.4, 1)))
			leaf1.scale = Vector3(1.25, 0.45, 0.7)
			leaf1.rotation.z = deg_to_rad(28)
			var leaf2 := Prim.sphere_m(body_root, 0.11, Vector3(0.1, 1.06, 0),
				Prim.tex_mat("foliage", Color(0.45, 0.95, 0.5), Vector2(1.4, 1)))
			leaf2.scale = Vector3(1.25, 0.45, 0.7)
			leaf2.rotation.z = deg_to_rad(-28)
			Prim.soft_disc(body_root, 0.55, Vector3(0, 0.03, 0), 0.22)
			Prim.collision_capsule(self, 0.5, 1.0, Vector3(0, 0.5, 0))
		"lobo", "lobo_neve":
			# Pelagem texturizada, peito/focinho creme; o das neves e
			# branco-azulado, olhos de gelo e cristais no dorso.
			var fur_mat := Prim.tex_mat("fur", color.darkened(0.08), Vector2(2, 2))
			var fur_dark := Prim.tex_mat("fur", color.darkened(0.12), Vector2(2, 2))
			var cream := Prim.tex_mat("fur", Color(0.86, 0.82, 0.72), Vector2(1.5, 1.5))
			Prim.box_m(body_root, Vector3(0.55, 0.55, 1.15), Vector3(0, 0.65, 0), fur_mat)
			Prim.box_m(body_root, Vector3(0.46, 0.3, 0.9), Vector3(0, 0.44, 0.08), cream)
			Prim.box_m(body_root, Vector3(0.45, 0.45, 0.5), Vector3(0, 0.85, 0.75), fur_mat)
			Prim.box_m(body_root, Vector3(0.28, 0.22, 0.35), Vector3(0, 0.72, 1.1), cream)
			Prim.sphere(body_root, 0.06, Vector3(0, 0.78, 1.28), Color(0.08, 0.08, 0.12))
			Prim.cone_m(body_root, 0.1, 0.3, Vector3(-0.15, 1.22, 0.65), fur_dark)
			Prim.cone_m(body_root, 0.1, 0.3, Vector3(0.15, 1.22, 0.65), fur_dark)
			Prim.cone(body_root, 0.05, 0.16, Vector3(-0.15, 1.2, 0.72), Color(0.95, 0.65, 0.62))
			Prim.cone(body_root, 0.05, 0.16, Vector3(0.15, 1.2, 0.72), Color(0.95, 0.65, 0.62))
			for lx in [-0.18, 0.18]:
				for lz in [-0.4, 0.4]:
					Prim.box_m(body_root, Vector3(0.14, 0.55, 0.14), Vector3(lx, 0.28, lz), fur_dark)
					Prim.box_m(body_root, Vector3(0.16, 0.1, 0.22), Vector3(lx, 0.05, lz + 0.04), cream)
			var tail := Prim.box_m(body_root, Vector3(0.16, 0.16, 0.6), Vector3(0, 0.85, -0.82), fur_mat)
			tail.rotation.x = -0.6
			Prim.sphere_m(body_root, 0.09, Vector3(0, 1.0, -1.05), cream)
			var eye_color := Color(0.45, 0.85, 1) \
				if str(data["tipo"]) == "lobo_neve" else Color(0.95, 0.25, 0.22)
			Prim.sphere(body_root, 0.06, Vector3(-0.13, 0.92, 1.0), eye_color, 0.9)
			Prim.sphere(body_root, 0.06, Vector3(0.13, 0.92, 1.0), eye_color, 0.9)
			if str(data["tipo"]) == "lobo_neve":
				for spec in [[Vector3(0, 1.12, 0.28), 0.34],
						[Vector3(0, 1.18, -0.12), 0.42],
						[Vector3(0, 1.08, -0.48), 0.3]]:
					var shard := Prim.cone_m(body_root, 0.11, spec[1], spec[0],
						Prim.gloss_mat(Color(0.62, 0.9, 1), 0.15, 0.0, 0.95, 0.94))
					shard.rotation.x = deg_to_rad(-18)
				Prim.ambient_particles(body_root, "NeveLobo",
					Vector3(0, 0.8, 0), Vector3(0.55, 0.45, 0.7),
					Color(0.92, 0.97, 1, 0.85), 12, 1.5,
					Vector3(0.3, -0.25, 0), Vector3.ZERO, 0.04)
			Prim.sphere(body_root, 0.02, Vector3(-0.11, 0.96, 1.05), Color.WHITE, 0.9)
			Prim.sphere(body_root, 0.02, Vector3(0.15, 0.96, 1.05), Color.WHITE, 0.9)
			# Juba fofa e coleira dourada com sininho
			Prim.sphere_m(body_root, 0.34, Vector3(0, 0.92, 0.42), fur_dark).scale = Vector3(1.05, 0.95, 0.8)
			Prim.torus_m(body_root, 0.24, 0.3, Vector3(0, 0.8, 0.62),
				Prim.tex_mat("cloth", Color(0.85, 0.3, 0.35), Vector2(2, 1))).rotation.x = deg_to_rad(78)
			Prim.sphere_m(body_root, 0.07, Vector3(0, 0.56, 0.82),
				Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.25, 0.7, 0.4))
			Prim.soft_disc(body_root, 0.62, Vector3(0, 0.03, 0), 0.22)
			Prim.collision_capsule(self, 0.45, 1.1, Vector3(0, 0.55, 0))
		"espirito":
			# Espirito luminoso fofo: orbe teal translucido, asas de luz,
			# olhinhos e particulas de vaga-lume.
			var orb := Prim.sphere_m(body_root, 0.42, Vector3(0, 0.95, 0),
				Prim.gloss_mat(color, 0.15, 0.0, 1.1, 0.88))
			orb.scale.y = 1.12
			Prim.sphere(body_root, 0.2, Vector3(0, 1.0, 0.18), Color.WHITE, 1.2, 0.9)
			for sx in [-1.0, 1.0]:
				Prim.sphere(body_root, 0.07, Vector3(sx * 0.14, 1.02, 0.36), Color(0.05, 0.2, 0.22))
				Prim.sphere(body_root, 0.028, Vector3(sx * 0.12, 1.06, 0.42), Color.WHITE, 0.9)
				var wing := Prim.sphere(body_root, 0.3, Vector3(sx * 0.48, 1.12, -0.08),
					Color(0.75, 1.0, 0.95), 0.9, 0.55)
				wing.scale = Vector3(1.25, 0.42, 0.6)
				wing.rotation.z = deg_to_rad(sx * 32)
				var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.26, 0.88, 0.32),
					Color(1, 0.65, 0.75), 0.4, 0.7)
				blush.scale = Vector3(1.1, 0.55, 0.4)
			var tail := Prim.cone_m(body_root, 0.24, 0.62, Vector3(0, 0.42, 0),
				Prim.gloss_mat(color, 0.2, 0.0, 0.9, 0.75))
			tail.rotation.x = deg_to_rad(180)
			Prim.torus(body_root, 0.16, 0.21, Vector3(0, 1.48, 0),
				Color(1, 0.9, 0.45), 1.2).rotation.x = deg_to_rad(90)
			Prim.ambient_particles(body_root, "Vagalumes", Vector3(0, 0.95, 0),
				Vector3(0.55, 0.5, 0.55), Color(0.65, 1, 0.9, 0.95),
				16, 1.4, Vector3(0, 0.25, 0), Vector3.ZERO, 0.045)
			Prim.soft_disc(body_root, 0.5, Vector3(0, 0.03, 0), 0.2)
			Prim.collision_capsule(self, 0.42, 1.1, Vector3(0, 0.85, 0))
		"cogumelo":
			# Cogumelo ambulante: chapeu roxo brilhante com pintas de luz,
			# pezinho creme e rostinho sonolento.
			Prim.cylinder_m(body_root, 0.3, 0.42, 0.72, Vector3(0, 0.42, 0),
				Prim.tex_mat("cloth", Color(0.96, 0.9, 0.78), Vector2(1.5, 1)))
			var cap := Prim.sphere_m(body_root, 0.72, Vector3(0, 0.92, 0),
				Prim.gloss_mat(color, 0.3, 0.0, 0.55))
			cap.scale.y = 0.62
			for spot in [Vector3(-0.34, 1.22, 0.3), Vector3(0.28, 1.3, 0.22),
					Vector3(0.02, 1.38, -0.25), Vector3(-0.5, 1.02, -0.2),
					Vector3(0.52, 1.05, -0.15)]:
				var dot := Prim.sphere(body_root, 0.11, spot, Color(0.85, 1, 0.95), 1.1)
				dot.scale.y = 0.45
			for sx in [-1.0, 1.0]:
				Prim.sphere(body_root, 0.06, Vector3(sx * 0.13, 0.52, 0.36), Color(0.15, 0.1, 0.2))
				var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.24, 0.42, 0.32),
					Color(1, 0.65, 0.75), 0.0, 0.6)
				blush.scale = Vector3(1.1, 0.55, 0.4)
				Prim.box(body_root, Vector3(0.2, 0.12, 0.3), Vector3(sx * 0.2, 0.06, 0.08),
					Color(0.55, 0.4, 0.7))
			Prim.ambient_particles(body_root, "Esporos", Vector3(0, 1.15, 0),
				Vector3(0.5, 0.3, 0.5), Color(0.85, 0.7, 1, 0.9),
				14, 1.6, Vector3(0, 0.3, 0), Vector3.ZERO, 0.04)
			Prim.soft_disc(body_root, 0.62, Vector3(0, 0.03, 0), 0.22)
			Prim.collision_capsule(self, 0.55, 1.2, Vector3(0, 0.6, 0))
		"raposa":
			# Raposa de musgo: pelagem verde, peito creme, orelhas grandes,
			# cauda felpuda com ponta luminosa e flores no dorso.
			var fur_mat := Prim.tex_mat("fur", color.darkened(0.05), Vector2(2, 2))
			var cream := Prim.tex_mat("fur", Color(0.92, 0.95, 0.82), Vector2(1.5, 1.5))
			Prim.box_m(body_root, Vector3(0.52, 0.5, 1.05), Vector3(0, 0.62, 0), fur_mat)
			Prim.box_m(body_root, Vector3(0.44, 0.28, 0.85), Vector3(0, 0.42, 0.08), cream)
			Prim.box_m(body_root, Vector3(0.44, 0.42, 0.46), Vector3(0, 0.84, 0.72), fur_mat)
			Prim.cone_m(body_root, 0.16, 0.42, Vector3(0, 0.72, 1.12), cream).rotation.x = deg_to_rad(90)
			Prim.sphere(body_root, 0.055, Vector3(0, 0.76, 1.3), Color(0.1, 0.16, 0.12))
			for sx in [-1.0, 1.0]:
				var ear := Prim.cone_m(body_root, 0.13, 0.48, Vector3(sx * 0.16, 1.28, 0.62), fur_mat)
				ear.rotation.z = deg_to_rad(-sx * 10)
				Prim.cone(body_root, 0.06, 0.26, Vector3(sx * 0.16, 1.26, 0.7), Color(1, 0.75, 0.8))
				Prim.sphere(body_root, 0.055, Vector3(sx * 0.13, 0.9, 0.96), Color(0.15, 0.35, 0.2), 0.7)
				Prim.sphere(body_root, 0.02, Vector3(sx * 0.11, 0.94, 1.0), Color.WHITE, 0.9)
			for lx in [-0.17, 0.17]:
				for lz in [-0.36, 0.36]:
					Prim.box_m(body_root, Vector3(0.13, 0.5, 0.13), Vector3(lx, 0.26, lz), fur_mat)
					Prim.box_m(body_root, Vector3(0.15, 0.1, 0.2), Vector3(lx, 0.05, lz + 0.04), cream)
			var tail := Prim.sphere_m(body_root, 0.34, Vector3(0, 0.78, -0.78), fur_mat)
			tail.scale = Vector3(0.8, 0.9, 1.5)
			Prim.sphere(body_root, 0.17, Vector3(0, 0.92, -1.22), Color(0.8, 1, 0.85), 0.9)
			for fx in [-0.16, 0.1]:
				Prim.sphere(body_root, 0.07, Vector3(fx, 0.92, -0.1), Color(1, 0.65, 0.8), 0.5)
				Prim.sphere(body_root, 0.06, Vector3(fx + 0.18, 0.9, 0.25), Color(1, 0.9, 0.5), 0.5)
			Prim.soft_disc(body_root, 0.6, Vector3(0, 0.03, 0), 0.22)
			Prim.collision_capsule(self, 0.44, 1.05, Vector3(0, 0.55, 0))
		"guardiao_floresta":
			# Guardiao da Floresta: golem de madeira viva e musgo, chifres
			# de galhos, coracao luminoso e flores — elite do Andar 2.
			var bark_mat := Prim.tex_mat("bark", Color(1.0, 0.86, 0.66), Vector2(1.6, 1.6))
			var moss_mat := Prim.tex_mat("foliage", Color(0.35, 0.85, 0.45), Vector2(1.6, 1.6))
			Prim.box_m(body_root, Vector3(1.15, 1.25, 0.85), Vector3(0, 1.28, 0), bark_mat)
			Prim.box_m(body_root, Vector3(0.9, 0.5, 0.7), Vector3(0, 1.72, 0.1), moss_mat)
			Prim.box_m(body_root, Vector3(0.56, 0.56, 0.56), Vector3(0, 2.18, 0), bark_mat)
			Prim.sphere_m(body_root, 0.42, Vector3(0, 2.52, 0), moss_mat).scale.y = 0.55
			Prim.sphere(body_root, 0.09, Vector3(-0.14, 2.24, 0.29), Color(0.65, 1, 0.7), 1.5)
			Prim.sphere(body_root, 0.09, Vector3(0.14, 2.24, 0.29), Color(0.65, 1, 0.7), 1.5)
			for sx in [-1.0, 1.0]:
				var horn := Prim.cylinder_m(body_root, 0.035, 0.07, 0.85,
					Vector3(sx * 0.38, 2.62, -0.05), bark_mat)
				horn.rotation.z = deg_to_rad(-sx * 38)
				var twig := Prim.cylinder_m(body_root, 0.025, 0.045, 0.5,
					Vector3(sx * 0.58, 2.86, -0.05), bark_mat)
				twig.rotation.z = deg_to_rad(sx * 30)
				Prim.sphere(body_root, 0.09, Vector3(sx * 0.66, 3.02, -0.05),
					Color(1, 0.7, 0.85), 0.7)
				Prim.sphere_m(body_root, 0.38, Vector3(sx * 0.88, 1.8, 0), moss_mat)
				Prim.box_m(body_root, Vector3(0.46, 1.35, 0.46), Vector3(sx * 0.88, 1.12, 0), bark_mat)
				Prim.box_m(body_root, Vector3(0.56, 0.5, 0.56), Vector3(sx * 0.88, 0.34, 0), moss_mat)
			for lx in [-0.33, 0.33]:
				Prim.box_m(body_root, Vector3(0.44, 0.72, 0.44), Vector3(lx, 0.36, 0), bark_mat)
			Prim.torus_m(body_root, 0.25, 0.33, Vector3(0, 1.38, 0.44),
				Prim.gloss_mat(Color(0.95, 0.8, 0.35), 0.3, 0.6, 0.5))
			Prim.sphere_m(body_root, 0.21, Vector3(0, 1.38, 0.46),
				Prim.gloss_mat(Color(0.45, 1, 0.6), 0.15, 0.0, 1.5))
			for fx in [-0.3, 0.05, 0.36]:
				Prim.sphere(body_root, 0.08, Vector3(fx, 1.98, 0.42), Color(1, 0.65, 0.85), 0.6)
			Prim.ambient_particles(body_root, "VagalumesGuardiao", Vector3(0, 1.6, 0),
				Vector3(1.1, 1.0, 1.1), Color(0.7, 1, 0.8, 0.95),
				22, 1.8, Vector3(0, 0.3, 0), Vector3.ZERO, 0.05)
			Prim.soft_disc(body_root, 1.1, Vector3(0, 0.03, 0), 0.26)
			Prim.collision_capsule(self, 0.78, 2.3, Vector3(0, 1.15, 0))
		"golem_gelo":
			# Golem de gelo: blocos translucidos, ombros de cristal e
			# nucleo gelado pulsante — Montanhas de Drakmor.
			var ice := Prim.gloss_mat(color.lightened(0.12), 0.16, 0.0, 0.35, 0.94)
			var ice_dark := Prim.gloss_mat(color.darkened(0.18), 0.2, 0.0, 0.25, 0.95)
			Prim.box_m(body_root, Vector3(1.05, 1.15, 0.8), Vector3(0, 1.22, 0), ice)
			Prim.box_m(body_root, Vector3(0.54, 0.54, 0.54), Vector3(0, 2.08, 0), ice_dark)
			for sx in [-1.0, 1.0]:
				Prim.sphere(body_root, 0.085, Vector3(sx * 0.14, 2.14, 0.29),
					Color(0.75, 0.96, 1), 1.6)
				var shoulder := Prim.cone_m(body_root, 0.3, 0.95,
					Vector3(sx * 0.82, 2.05, -0.05), ice)
				shoulder.rotation.z = deg_to_rad(-sx * 22)
				Prim.box_m(body_root, Vector3(0.44, 1.25, 0.44),
					Vector3(sx * 0.84, 1.1, 0), ice_dark)
				Prim.box_m(body_root, Vector3(0.56, 0.48, 0.56),
					Vector3(sx * 0.84, 0.32, 0), ice)
				Prim.box_m(body_root, Vector3(0.42, 0.68, 0.42),
					Vector3(sx * 0.32, 0.34, 0), ice_dark)
			for spec in [[Vector3(0, 2.62, 0), 0.5], [Vector3(-0.3, 2.45, -0.1), 0.36],
					[Vector3(0.3, 2.45, -0.1), 0.36]]:
				Prim.cone_m(body_root, 0.15, spec[1], spec[0],
					Prim.gloss_mat(Color(0.72, 0.94, 1), 0.14, 0.0, 1.0, 0.95))
			Prim.torus_m(body_root, 0.24, 0.32, Vector3(0, 1.3, 0.42),
				Prim.gloss_mat(Color(0.85, 0.92, 1), 0.25, 0.55, 0.5))
			Prim.sphere_m(body_root, 0.2, Vector3(0, 1.3, 0.44),
				Prim.gloss_mat(Color(0.55, 0.92, 1), 0.14, 0.0, 1.6))
			Prim.ambient_particles(body_root, "NeveGolem", Vector3(0, 1.4, 0),
				Vector3(0.8, 0.9, 0.8), Color(0.9, 0.97, 1, 0.85),
				14, 1.7, Vector3(0.35, -0.3, 0), Vector3.ZERO, 0.045)
			Prim.soft_disc(body_root, 1.0, Vector3(0, 0.03, 0), 0.24)
			Prim.collision_capsule(self, 0.72, 2.2, Vector3(0, 1.1, 0))
		"escorpiao":
			_build_scorpion(color)
		"mumia":
			_build_mummy(color)
		"verme":
			_build_worm(color)
		"guardiao_sahr":
			_build_sphinx(color)
		"sapo":
			_build_frog(color)
		"espectro":
			_build_specter(color)
		"crocodilo":
			_build_croc(color)
		"guardia_pantano":
			_build_frog_queen(color)
		"salamandra":
			_build_salamander(color)
		"golem_obsidiana":
			_build_obsidian_golem(color)
		"harpia":
			_build_harpy(color)
		"harpia_celeste":
			_build_harpy(color, true)
		"golem_nuvem":
			_build_cloud_golem(color)
		"espirito_vento":
			_build_wind_spirit(color)
		"guardiao_celeste":
			_build_seraph(color)
		"cavaleiro_espectral":
			_build_spectral_knight(color, false)
		"gargula":
			_build_gargoyle(color)
		"mago_caido":
			_build_fallen_mage(color)
		"rei_esquecido":
			_build_spectral_knight(color, true)
		"devorador_vazio":
			_build_void_devourer(color)
		"cultista_umbral":
			_build_umbral_cultist(color)
		"besta_abissal":
			_build_abyss_beast(color)
		"senhor_abissal":
			_build_abyss_lord(color)
		"sentinela_celestial":
			_build_celestial_sentinel(color)
		"querubim_guardiao":
			_build_cherub(color)
		"estrela_viva":
			_build_living_star(color)
		"supremo_guardiao_trono":
			_build_throne_supreme(color)
		"guardiao_ignis":
			_build_dragon(color, true, true)
		"wyvern":
			_build_dragon(color, false)
		"guardiao_drakmor":
			_build_dragon(color, true)
		_:  # golem / elite — pedra com musgo, runas teal e nucleo dourado
			var stone_mat := Prim.tex_mat("stone", Color(1.02, 0.98, 0.92), Vector2(1.4, 1.4))
			var stone_dark := Prim.tex_mat("rock", Color(0.9, 0.88, 0.84), Vector2(1.4, 1.4))
			Prim.box_m(body_root, Vector3(1.1, 1.2, 0.8), Vector3(0, 1.25, 0), stone_mat)
			Prim.box_m(body_root, Vector3(0.55, 0.55, 0.55), Vector3(0, 2.15, 0), stone_dark)
			Prim.box_m(body_root, Vector3(0.62, 0.16, 0.62), Vector3(0, 2.48, 0),
				Prim.tex_mat("foliage", Color(0.4, 0.8, 0.42), Vector2(1.4, 1)))
			Prim.sphere(body_root, 0.09, Vector3(-0.14, 2.2, 0.29), Color(1, 0.62, 0.12), 1.4)
			Prim.sphere(body_root, 0.09, Vector3(0.14, 2.2, 0.29), Color(1, 0.62, 0.12), 1.4)
			for sx in [-0.85, 0.85]:
				Prim.sphere_m(body_root, 0.36, Vector3(sx, 1.78, 0), stone_dark)
				Prim.box_m(body_root, Vector3(0.45, 1.3, 0.45), Vector3(sx, 1.15, 0), stone_mat)
				Prim.box_m(body_root, Vector3(0.55, 0.5, 0.55), Vector3(sx, 0.35, 0), stone_dark)
				Prim.box_m(body_root, Vector3(0.1, 0.7, 0.05), Vector3(sx, 1.2, 0.25),
					Prim.gloss_mat(Color(0.1, 0.85, 0.78), 0.3, 0.0, 1.0))
			for lx in [-0.32, 0.32]:
				Prim.box_m(body_root, Vector3(0.42, 0.7, 0.42), Vector3(lx, 0.35, 0), stone_dark)
			Prim.torus_m(body_root, 0.24, 0.32, Vector3(0, 1.35, 0.42),
				Prim.gloss_mat(Color(0.91, 0.72, 0.29), 0.3, 0.7, 0.5))
			Prim.sphere_m(body_root, 0.2, Vector3(0, 1.35, 0.44),
				Prim.gloss_mat(Color(0.2, 0.9, 0.95), 0.15, 0.0, 1.3))
			# Cristais nos ombros + flores no musgo (guardiao antigo e bonito)
			for sx in [-0.85, 0.85]:
				var crystal := Prim.cone_m(body_root, 0.16, 0.62, Vector3(sx, 2.25, -0.1),
					Prim.gloss_mat(Color(0.5, 0.92, 1), 0.15, 0.1, 1.0, 0.92))
				crystal.rotation.z = deg_to_rad(-sx * 16.0)
			for fx in [-0.2, 0.05, 0.28]:
				Prim.sphere(body_root, 0.07, Vector3(fx, 2.58, 0.18), Color(1, 0.6, 0.7), 0.35)
			Prim.soft_disc(body_root, 1.05, Vector3(0, 0.03, 0), 0.25)
			Prim.collision_capsule(self, 0.75, 2.2, Vector3(0, 1.1, 0))
	body_root.scale = Vector3.ONE * s
	# Nome + nivel acima de todo inimigo (leitura rapida no celular).
	var label_y := (2.9 if bool(data.get("elite", false)) else 1.95) * s
	name_label = Prim.label3d(self, str(data["nome"]), Vector3(0, label_y, 0),
		Color(1, 0.85, 0.3) if bool(data.get("elite", false)) else Color(0.92, 0.97, 1),
		56 if bool(data.get("elite", false)) else 44)

## Dragao original (wyvern jovem e Guardiao de Drakmor): corpo com
## escamas, pescoco/cabeca com chifres, asas grandes, cauda e cristais
## de gelo no dorso. O Guardiao e maior, azul profundo e coroado.
func _build_dragon(color: Color, guardian: bool, lava := false) -> void:
	# lava=true: Guardiao de Ignis — escamas vermelhas, barriga de
	# brasa, asas de fogo e cristais de obsidiana/brasa (v0.13.0).
	var scale_mat := Prim.tex_mat("scales", color.lightened(0.18), Vector2(2.2, 2.2))
	var belly := Prim.tex_mat("scales",
		Color(1.0, 0.72, 0.4) if lava else Color(0.92, 0.95, 0.98), Vector2(2, 2))
	var wing_color := Color(1, 0.52, 0.24, 0.84) if lava \
		else Color(0.45, 0.75, 1, 0.82) if guardian \
		else Color(0.55, 0.95, 0.88, 0.8)
	var crystal_color := Color(1, 0.6, 0.2) if lava else Color(0.62, 0.9, 1)
	var body := Prim.sphere_m(body_root, 0.78, Vector3(0, 1.05, -0.15), scale_mat)
	body.scale = Vector3(0.92, 0.88, 1.3)
	var chest := Prim.sphere_m(body_root, 0.58, Vector3(0, 0.92, 0.42), belly)
	chest.scale = Vector3(0.85, 0.95, 0.9)
	# Pescoco erguido + cabeca com focinho, chifres e olhos brilhantes.
	var neck := Prim.cylinder_m(body_root, 0.3, 0.46, 1.25,
		Vector3(0, 1.78, 0.72), scale_mat)
	neck.rotation.x = deg_to_rad(26)
	Prim.box_m(body_root, Vector3(0.62, 0.54, 0.78), Vector3(0, 2.42, 1.12), scale_mat)
	var snout := Prim.box_m(body_root, Vector3(0.44, 0.34, 0.62),
		Vector3(0, 2.3, 1.72), scale_mat)
	snout.scale.y = 0.9
	Prim.box(body_root, Vector3(0.4, 0.12, 0.5), Vector3(0, 2.12, 1.7),
		color.darkened(0.25))
	for tx in [-0.16, -0.05, 0.05, 0.16]:
		Prim.cone(body_root, 0.035, 0.16, Vector3(tx, 2.08, 1.92),
			Color(0.97, 0.98, 1)).rotation.x = deg_to_rad(180)
	for sx in [-1.0, 1.0]:
		var horn := Prim.cone_m(body_root, 0.11, 0.85,
			Vector3(sx * 0.3, 2.95, 0.82),
			Prim.gloss_mat(crystal_color.lightened(0.35), 0.2, 0.1, 0.45))
		horn.rotation.z = deg_to_rad(-sx * 24)
		horn.rotation.x = deg_to_rad(-26)
		var fin := Prim.sphere(body_root, 0.24, Vector3(sx * 0.42, 2.5, 0.92),
			wing_color, 0.55, 0.85)
		fin.scale = Vector3(0.32, 1.0, 0.75)
		fin.rotation.z = deg_to_rad(-sx * 28)
		Prim.sphere(body_root, 0.085, Vector3(sx * 0.24, 2.52, 1.46),
			Color(1, 0.72, 0.24) if lava else Color(0.65, 0.94, 1) if guardian else Color(1, 0.82, 0.35), 1.6)
		Prim.sphere(body_root, 0.03, Vector3(sx * 0.22, 2.56, 1.53),
			Color.WHITE, 0.9)
		Prim.sphere(body_root, 0.045, Vector3(sx * 0.13, 2.42, 2.02),
			color.darkened(0.4))
		# Asas grandes (batem no _physics_process).
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.55, 1.62, -0.25)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		var arm := Prim.cylinder_m(wing, 0.07, 0.11, 1.9,
			Vector3(sx * 0.85, 0.42, -0.1), scale_mat)
		arm.rotation.z = deg_to_rad(sx * 68)
		var membrane := Prim.sphere(wing, 0.95,
			Vector3(sx * 1.15, 0.18, -0.42), wing_color, 0.4, 0.78)
		membrane.scale = Vector3(1.08, 0.58, 0.16)
		membrane.rotation.z = deg_to_rad(-sx * 18)
		var membrane2 := Prim.sphere(wing, 0.68,
			Vector3(sx * 0.72, -0.28, -0.62), wing_color, 0.35, 0.72)
		membrane2.scale = Vector3(1.05, 0.58, 0.14)
		membrane2.rotation.z = deg_to_rad(-sx * 30)
		Prim.cone_m(wing, 0.09, 0.42, Vector3(sx * 1.78, 0.78, -0.12),
			Prim.gloss_mat(crystal_color.lightened(0.35), 0.2, 0.1, 0.4)) \
			.rotation.z = deg_to_rad(-sx * 55)
		# Pernas com garras.
		for lz in [0.42, -0.62]:
			Prim.box_m(body_root, Vector3(0.34, 0.85, 0.38),
				Vector3(sx * 0.55, 0.45, lz), scale_mat)
			Prim.box_m(body_root, Vector3(0.4, 0.18, 0.52),
				Vector3(sx * 0.55, 0.09, lz + 0.08), belly)
			for cx in [-0.12, 0.0, 0.12]:
				Prim.cone(body_root, 0.04, 0.2,
					Vector3(sx * 0.55 + cx, 0.08, lz + 0.42),
					Color(0.95, 0.97, 1)).rotation.x = deg_to_rad(90)
	# Espinhos/cristais de gelo ao longo do dorso e da cauda.
	for spec in [[Vector3(0, 2.05, 0.55), 0.5], [Vector3(0, 1.92, 0.05), 0.62],
			[Vector3(0, 1.78, -0.5), 0.55], [Vector3(0, 1.5, -1.05), 0.44]]:
		var spike := Prim.cone_m(body_root, 0.14, spec[1], spec[0],
			Prim.gloss_mat(crystal_color, 0.15, 0.0, 0.95, 0.95))
		spike.rotation.x = deg_to_rad(-16)
	var tail := Prim.cylinder_m(body_root, 0.09, 0.34, 1.9,
		Vector3(0, 0.72, -1.55), scale_mat)
	tail.rotation.x = deg_to_rad(72)
	var tail_tip := Prim.cone_m(body_root, 0.26, 0.72, Vector3(0, 0.5, -2.45),
		Prim.gloss_mat(crystal_color, 0.15, 0.0, 1.0, 0.95))
	tail_tip.rotation.x = deg_to_rad(-72)
	if guardian:
		# Coroa de cristais + nucleo gelado no peito + particulas.
		for i in range(5):
			var ang := -0.9 + i * 0.45
			var crown := Prim.cone_m(body_root, 0.1, 0.62,
				Vector3(sin(ang) * 0.34, 3.02, 1.05 - cos(ang) * 0.12),
				Prim.gloss_mat(crystal_color.lightened(0.2), 0.14, 0.0, 1.15, 0.96))
			crown.rotation.z = deg_to_rad(-sin(ang) * 26.0)
		Prim.torus_m(body_root, 0.27, 0.36, Vector3(0, 1.18, 0.86),
			Prim.gloss_mat(Color(0.95, 0.8, 0.38), 0.28, 0.65, 0.55))
		Prim.sphere_m(body_root, 0.23, Vector3(0, 1.18, 0.9),
			Prim.gloss_mat(Color(1, 0.62, 0.2) if lava else Color(0.55, 0.92, 1), 0.14, 0.0, 1.7))
		Prim.ambient_particles(body_root,
			"BrasasGuardiao" if lava else "NeveGuardiao", Vector3(0, 1.7, 0),
			Vector3(1.3, 1.1, 1.3),
			Color(1, 0.68, 0.34, 0.92) if lava else Color(0.88, 0.96, 1, 0.9),
			24, 1.9, Vector3(0.45, 0.55 if lava else -0.35, 0),
			Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 1.15, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.85 if guardian else 0.62,
		2.5 if guardian else 2.0, Vector3(0, 1.15, 0))

## Escorpiao de Areia original: carapaca ambar segmentada, pincas
## grandes, cauda curva com ferrao brilhante e rostinho charmoso.
func _build_scorpion(color: Color) -> void:
	var shell := Prim.tex_mat("leather", color.lightened(0.22), Vector2(2, 2))
	var dark := Prim.tex_mat("leather", color.darkened(0.12), Vector2(2, 2))
	var body := Prim.sphere_m(body_root, 0.52, Vector3(0, 0.48, -0.05), shell)
	body.scale = Vector3(0.95, 0.72, 1.35)
	for i in range(3):
		var seg := Prim.sphere_m(body_root, 0.44 - i * 0.05,
			Vector3(0, 0.56, -0.42 - i * 0.34), dark if i % 2 == 0 else shell)
		seg.scale = Vector3(0.92, 0.66, 0.8)
	# Cabeca com olhos grandes e bochechas.
	Prim.sphere_m(body_root, 0.34, Vector3(0, 0.55, 0.62), shell)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.085, Vector3(sx * 0.15, 0.66, 0.9),
			Color(0.16, 0.1, 0.06))
		Prim.sphere(body_root, 0.032, Vector3(sx * 0.13, 0.71, 0.97),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(body_root, 0.075, Vector3(sx * 0.27, 0.48, 0.86),
			Color(1, 0.58, 0.5), 0.0, 0.6)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Pincas: braco + garra dupla.
		var arm := Prim.cylinder_m(body_root, 0.09, 0.12, 0.72,
			Vector3(sx * 0.52, 0.48, 0.72), dark)
		arm.rotation.z = deg_to_rad(sx * 52)
		arm.rotation.x = deg_to_rad(-28)
		var claw := Prim.sphere_m(body_root, 0.27, Vector3(sx * 0.82, 0.52, 1.05), shell)
		claw.scale = Vector3(0.8, 0.72, 1.25)
		var claw_tip := Prim.cone_m(body_root, 0.13, 0.5,
			Vector3(sx * 0.74, 0.6, 1.42), dark)
		claw_tip.rotation.x = deg_to_rad(90)
		claw_tip.rotation.z = deg_to_rad(sx * 18)
		# Perninhas articuladas.
		for i in range(3):
			var leg := Prim.cylinder_m(body_root, 0.045, 0.06, 0.85,
				Vector3(sx * 0.62, 0.3, 0.32 - i * 0.42), dark)
			leg.rotation.z = deg_to_rad(sx * 58)
			leg.rotation.y = deg_to_rad(sx * (18 - i * 16))
	# Cauda segmentada erguida com ferrao de veneno dourado.
	var tail_points := [Vector3(0, 0.72, -1.25), Vector3(0, 1.12, -1.52),
		Vector3(0, 1.52, -1.5), Vector3(0, 1.82, -1.24), Vector3(0, 1.98, -0.9)]
	for i in range(tail_points.size()):
		Prim.sphere_m(body_root, 0.24 - i * 0.025, tail_points[i],
			shell if i % 2 == 0 else dark)
	var sting := Prim.cone_m(body_root, 0.13, 0.55, Vector3(0, 1.92, -0.55),
		Prim.gloss_mat(Color(1, 0.62, 0.2), 0.18, 0.1, 1.15))
	sting.rotation.x = deg_to_rad(112)
	Prim.sphere(body_root, 0.09, Vector3(0, 1.78, -0.32),
		Color(1, 0.8, 0.3), 1.3, 0.9)
	Prim.ambient_particles(body_root, "AreiaEscorpiao", Vector3(0, 0.5, 0),
		Vector3(0.7, 0.4, 0.9), Color(1, 0.84, 0.52, 0.8),
		12, 1.5, Vector3(0.5, 0.25, 0), Vector3.ZERO, 0.04)
	Prim.soft_disc(body_root, 0.85, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.55, 1.15, Vector3(0, 0.55, 0))

## Mumia Guardia original: chibi de linho dourado, olhos turquesa
## brilhantes, bracos estendidos e amuleto solar no peito.
func _build_mummy(color: Color) -> void:
	var linen := Prim.tex_mat("cloth", color, Vector2(2.2, 2.2))
	var linen_dark := Prim.tex_mat("cloth", color.darkened(0.16), Vector2(2.2, 2.2))
	var gold := Prim.gloss_mat(Color(0.95, 0.78, 0.32), 0.28, 0.65, 0.5)
	Prim.capsule_m(body_root, 0.42, 1.35, Vector3(0, 0.95, 0), linen)
	# Faixas de bandagem enroladas no corpo.
	for i in range(5):
		var band := Prim.torus_m(body_root, 0.36, 0.45,
			Vector3(0, 0.5 + i * 0.26, 0), linen_dark if i % 2 == 0 else linen)
		band.rotation.x = deg_to_rad(90 + (8 if i % 2 == 0 else -8))
	Prim.sphere_m(body_root, 0.38, Vector3(0, 1.92, 0), linen)
	for i in range(3):
		var wrap := Prim.torus_m(body_root, 0.31, 0.4,
			Vector3(0, 2.02 + i * 0.13, -0.02), linen_dark if i % 2 == 0 else linen)
		wrap.rotation.x = deg_to_rad(90)
		wrap.rotation.z = deg_to_rad(-10 + i * 9)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.14, 1.94, 0.34),
			Color(0.35, 0.95, 0.95), 1.5)
		Prim.sphere(body_root, 0.028, Vector3(sx * 0.12, 1.98, 0.4),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.25, 1.8, 0.3),
			Color(1, 0.62, 0.55), 0.0, 0.55)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Bracos estendidos para frente (mumia classica, mas fofa).
		var arm := Prim.capsule_m(body_root, 0.15, 0.95,
			Vector3(sx * 0.42, 1.32, 0.42), linen)
		arm.rotation.x = deg_to_rad(78)
		arm.rotation.z = deg_to_rad(sx * 10)
		Prim.sphere_m(body_root, 0.16, Vector3(sx * 0.5, 1.24, 0.92), linen_dark)
		Prim.box_m(body_root, Vector3(0.24, 0.14, 0.42),
			Vector3(sx * 0.2, 0.07, 0.1), linen_dark)
	# Colar dourado + amuleto olho de Sahr.
	Prim.torus_m(body_root, 0.24, 0.34, Vector3(0, 1.58, 0.1), gold) \
		.rotation.x = deg_to_rad(78)
	Prim.sphere(body_root, 0.16, Vector3(0, 1.34, 0.42),
		Color(0.3, 0.75, 0.95), 1.1).scale = Vector3(1, 1.25, 0.45)
	Prim.sphere(body_root, 0.07, Vector3(0, 1.34, 0.5), Color(0.1, 0.16, 0.3), 0.6)
	# Tira de bandagem solta atras.
	var tail := Prim.box_m(body_root, Vector3(0.2, 0.85, 0.05),
		Vector3(0.3, 1.15, -0.42), linen)
	tail.rotation.z = deg_to_rad(16)
	tail.rotation.x = deg_to_rad(-12)
	Prim.ambient_particles(body_root, "PoMumia", Vector3(0, 1.2, 0),
		Vector3(0.6, 0.9, 0.6), Color(1, 0.88, 0.62, 0.75),
		12, 1.8, Vector3(0.35, 0.3, 0), Vector3.ZERO, 0.045)
	Prim.soft_disc(body_root, 0.62, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.48, 1.9, Vector3(0, 0.95, 0))

## Verme das Dunas original: aneis segmentados emergindo da areia,
## boca circular de dentinhos e olhinhos no topo.
func _build_worm(color: Color) -> void:
	var hide := Prim.tex_mat("leather", color.lightened(0.24), Vector2(2.2, 2.2))
	var hide_dark := Prim.tex_mat("leather", color.darkened(0.08), Vector2(2.2, 2.2))
	var cream := Prim.tex_mat("cloth", Color(0.96, 0.88, 0.72), Vector2(1.6, 1.6))
	# Corpo arqueado saindo da areia (montinho na base).
	var mound := Prim.sphere_m(body_root, 0.95, Vector3(0, 0.02, -0.5),
		Prim.tex_mat("plaster", Color(1.08, 0.87, 0.6), Vector2(3, 2)))
	mound.scale = Vector3(1.15, 0.42, 1.3)
	var arc := [Vector3(0, 0.42, -0.95), Vector3(0, 0.95, -0.78),
		Vector3(0, 1.42, -0.42), Vector3(0, 1.72, 0.05), Vector3(0, 1.82, 0.5)]
	for i in range(arc.size()):
		var seg := Prim.sphere_m(body_root, 0.58 - i * 0.035, arc[i],
			hide if i % 2 == 0 else hide_dark)
		seg.scale = Vector3(0.95, 0.92, 1.05)
		var ring := Prim.torus_m(body_root, 0.44 - i * 0.03, 0.56 - i * 0.03,
			arc[i] + Vector3(0, 0.05, 0.1), cream)
		ring.rotation.x = deg_to_rad(68)
	# Cabeca com boca circular e dentinhos.
	Prim.sphere_m(body_root, 0.52, Vector3(0, 1.8, 0.78), hide)
	var mouth := Prim.torus_m(body_root, 0.24, 0.38, Vector3(0, 1.72, 1.22),
		Prim.gloss_mat(Color(0.72, 0.3, 0.28), 0.35, 0.0, 0.25))
	Prim.sphere(body_root, 0.26, Vector3(0, 1.72, 1.2), Color(0.3, 0.1, 0.12)) \
		.scale = Vector3(1, 1, 0.4)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var tooth := Prim.cone(body_root, 0.05, 0.2,
			Vector3(sin(angle) * 0.27, 1.72 + cos(angle) * 0.27, 1.3),
			Color(0.98, 0.96, 0.9))
		tooth.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		Prim.cylinder_m(body_root, 0.035, 0.045, 0.42,
			Vector3(sx * 0.24, 2.32, 0.66), hide_dark) \
			.rotation.z = deg_to_rad(-sx * 18)
		Prim.sphere(body_root, 0.11, Vector3(sx * 0.33, 2.56, 0.66),
			Color(1, 0.82, 0.35), 1.1)
		Prim.sphere(body_root, 0.045, Vector3(sx * 0.33, 2.56, 0.76),
			Color(0.16, 0.1, 0.06))
		var blush := Prim.sphere(body_root, 0.08, Vector3(sx * 0.42, 1.66, 1.05),
			Color(1, 0.6, 0.52), 0.0, 0.55)
		blush.scale = Vector3(0.5, 0.6, 1.0)
	Prim.ambient_particles(body_root, "AreiaVerme", Vector3(0, 0.6, -0.4),
		Vector3(0.9, 0.6, 1.0), Color(1, 0.85, 0.55, 0.85),
		16, 1.4, Vector3(0.6, 0.5, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 1.0, Vector3(0, 0.03, -0.3), 0.24)
	Prim.collision_capsule(self, 0.62, 2.0, Vector3(0, 1.0, 0.1))

## Guardiao de Sahr: esfinge de areia original — corpo de leao,
## patas dianteiras, cabeca humana com nemes listrado azul/dourado,
## asas douradas e disco solar. Elite do Andar 4.
func _build_sphinx(color: Color) -> void:
	var sand := Prim.tex_mat("plaster", Color(1.1, 0.88, 0.6), Vector2(2, 2))
	var sand_dark := Prim.tex_mat("plaster", Color(0.98, 0.74, 0.48), Vector2(2, 2))
	var blue := Prim.tex_mat("cloth", Color(0.16, 0.42, 0.78), Vector2(2.4, 1.6))
	var gold := Prim.gloss_mat(Color(0.97, 0.8, 0.34), 0.26, 0.65, 0.6)
	# Corpo de leao deitado/erguido + peito.
	var body := Prim.sphere_m(body_root, 0.85, Vector3(0, 0.95, -0.35), sand)
	body.scale = Vector3(0.92, 0.88, 1.45)
	var chest := Prim.sphere_m(body_root, 0.62, Vector3(0, 1.15, 0.55), sand)
	chest.scale = Vector3(0.95, 1.05, 0.9)
	for sx in [-1.0, 1.0]:
		# Patas dianteiras estendidas com garras douradas.
		Prim.box_m(body_root, Vector3(0.42, 0.5, 1.55),
			Vector3(sx * 0.48, 0.28, 0.95), sand)
		Prim.box_m(body_root, Vector3(0.5, 0.34, 0.55),
			Vector3(sx * 0.48, 0.18, 1.78), sand_dark)
		for cx in [-0.15, 0.0, 0.15]:
			Prim.cone_m(body_root, 0.05, 0.28,
				Vector3(sx * 0.48 + cx, 0.14, 2.12), gold) \
				.rotation.x = deg_to_rad(90)
		# Patas traseiras dobradas.
		var haunch := Prim.sphere_m(body_root, 0.55,
			Vector3(sx * 0.72, 0.62, -1.05), sand_dark)
		haunch.scale = Vector3(0.7, 0.95, 1.25)
		Prim.box_m(body_root, Vector3(0.4, 0.3, 0.8),
			Vector3(sx * 0.78, 0.16, -0.35), sand)
		# Asas douradas (batem como as do dragao).
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.62, 1.72, -0.35)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var feather := Prim.sphere_m(wing, 0.72 - i * 0.13,
				Vector3(sx * (0.75 + i * 0.34), 0.32 - i * 0.3, -0.18 - i * 0.16),
				gold if i % 2 == 0 else blue)
			feather.scale = Vector3(1.15, 0.34, 0.5)
			feather.rotation.z = deg_to_rad(-sx * (18 + i * 12))
	# Cauda com tufo dourado.
	var tail := Prim.cylinder_m(body_root, 0.08, 0.2, 1.7,
		Vector3(0.55, 0.62, -1.75), sand_dark)
	tail.rotation.x = deg_to_rad(66)
	tail.rotation.z = deg_to_rad(-20)
	Prim.sphere_m(body_root, 0.24, Vector3(0.95, 0.42, -2.35), gold)
	# Cabeca humana chibi com nemes listrado.
	Prim.cylinder_m(body_root, 0.34, 0.48, 0.75, Vector3(0, 1.95, 0.72), sand)
	Prim.sphere(body_root, 0.46, Vector3(0, 2.55, 0.82), Color(0.92, 0.7, 0.52))
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.085, Vector3(sx * 0.17, 2.6, 1.22),
			Color(0.2, 0.62, 0.9), 1.3)
		Prim.sphere(body_root, 0.032, Vector3(sx * 0.15, 2.65, 1.29),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(body_root, 0.085, Vector3(sx * 0.3, 2.42, 1.16),
			Color(1, 0.6, 0.52), 0.0, 0.55)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Abas laterais do nemes (listras azul/dourado).
		for i in range(3):
			Prim.box_m(body_root, Vector3(0.34, 0.34, 0.62),
				Vector3(sx * 0.52, 2.52 - i * 0.36, 0.72),
				blue if i % 2 == 0 else gold)
	var nemes_top := Prim.sphere_m(body_root, 0.52, Vector3(0, 2.86, 0.74), blue)
	nemes_top.scale = Vector3(1.05, 0.72, 1.0)
	for i in range(3):
		var stripe := Prim.torus_m(body_root, 0.4 + i * 0.07, 0.47 + i * 0.07,
			Vector3(0, 2.8 + i * 0.1, 0.74), gold if i % 2 == 0 else blue)
		stripe.rotation.x = deg_to_rad(90)
		stripe.scale = Vector3(1, 1, 0.62)
	# Disco solar + colar largo + nucleo de areia no peito.
	Prim.cylinder_m(body_root, 0.3, 0.3, 0.12, Vector3(0, 3.42, 0.82), gold) \
		.rotation.x = deg_to_rad(90)
	Prim.sphere(body_root, 0.13, Vector3(0, 3.42, 0.92), Color(1, 0.86, 0.42), 1.5)
	Prim.torus_m(body_root, 0.34, 0.48, Vector3(0, 1.78, 0.82), blue) \
		.rotation.x = deg_to_rad(72)
	Prim.torus_m(body_root, 0.28, 0.4, Vector3(0, 1.62, 0.92), gold) \
		.rotation.x = deg_to_rad(72)
	Prim.sphere_m(body_root, 0.24, Vector3(0, 1.32, 1.08),
		Prim.gloss_mat(Color(1, 0.76, 0.34), 0.15, 0.0, 1.6))
	Prim.ambient_particles(body_root, "AreiaGuardiao", Vector3(0, 1.6, 0),
		Vector3(1.3, 1.1, 1.3), Color(1, 0.84, 0.5, 0.9),
		24, 1.9, Vector3(0.7, 0.35, 0), Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 1.25, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.88, 2.6, Vector3(0, 1.2, 0))


## Sapo Venenoso original: corpo redondo verde, olhos grandes no topo,
## bolsas de veneno roxas nas bochechas e pintas luminosas.
func _build_frog(color: Color) -> void:
	var skin := Prim.tex_mat("leather", color.lightened(0.25), Vector2(2, 2))
	var belly := Prim.tex_mat("cloth", Color(0.94, 0.96, 0.78), Vector2(1.6, 1.6))
	var body := Prim.sphere_m(body_root, 0.62, Vector3(0, 0.55, 0), skin)
	body.scale = Vector3(1.05, 0.85, 1.0)
	var chest := Prim.sphere_m(body_root, 0.44, Vector3(0, 0.48, 0.34), belly)
	chest.scale = Vector3(0.95, 0.9, 0.7)
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(body_root, 0.21, Vector3(sx * 0.3, 1.08, 0.34), skin)
		Prim.sphere(body_root, 0.13, Vector3(sx * 0.3, 1.14, 0.48),
			Color(0.14, 0.2, 0.12))
		Prim.sphere(body_root, 0.05, Vector3(sx * 0.26, 1.2, 0.58),
			Color.WHITE, 0.9)
		# Bolsa de veneno roxa pulsando na bochecha.
		Prim.sphere_m(body_root, 0.2, Vector3(sx * 0.56, 0.62, 0.42),
			Prim.gloss_mat(Color(0.66, 0.45, 0.98), 0.22, 0.0, 0.85, 0.94))
		var blush := Prim.sphere(body_root, 0.08, Vector3(sx * 0.44, 0.78, 0.56),
			Color(1, 0.62, 0.6), 0.0, 0.55)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Pernas traseiras dobradas (prontas para saltar) + pezinhos.
		var leg := Prim.sphere_m(body_root, 0.34, Vector3(sx * 0.62, 0.34, -0.28),
			skin)
		leg.scale = Vector3(0.7, 0.8, 1.3)
		Prim.box_m(body_root, Vector3(0.3, 0.12, 0.5),
			Vector3(sx * 0.58, 0.07, 0.28), skin)
		Prim.capsule_m(body_root, 0.11, 0.55, Vector3(sx * 0.34, 0.3, 0.52), skin)
	var mouth := Prim.torus_m(body_root, 0.2, 0.28, Vector3(0, 0.72, 0.6),
		Prim.gloss_mat(Color(0.3, 0.62, 0.36), 0.35, 0.0, 0.2))
	mouth.scale = Vector3(1.3, 0.55, 0.4)
	for spot in [Vector3(-0.3, 1.02, -0.2), Vector3(0.26, 1.08, -0.34),
			Vector3(0.02, 1.12, 0.05), Vector3(-0.48, 0.82, -0.42)]:
		Prim.sphere(body_root, 0.09, spot, Color(0.78, 0.62, 1), 1.0)
	Prim.ambient_particles(body_root, "VenenoSapo", Vector3(0, 0.8, 0),
		Vector3(0.6, 0.5, 0.6), Color(0.62, 1, 0.55, 0.85),
		12, 1.5, Vector3(0, 0.4, 0), Vector3.ZERO, 0.045)
	Prim.soft_disc(body_root, 0.75, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.55, 1.2, Vector3(0, 0.6, 0))

## Espectro do Pantano original: manto roxo translucido flutuante,
## capuz, olhos luminosos e cauda de nevoa.
func _build_specter(color: Color) -> void:
	var cloak := Prim.gloss_mat(color, 0.3, 0.0, 0.55, 0.88)
	var cloak_dark := Prim.gloss_mat(color.darkened(0.22), 0.3, 0.0, 0.4, 0.9)
	var body := Prim.cone_m(body_root, 0.58, 1.7, Vector3(0, 1.05, 0), cloak)
	body.scale.z = 0.88
	var tail := Prim.cone_m(body_root, 0.34, 0.85, Vector3(0, 0.32, -0.05),
		cloak_dark)
	tail.rotation.x = deg_to_rad(180)
	Prim.sphere_m(body_root, 0.4, Vector3(0, 1.95, 0), cloak_dark)
	Prim.sphere(body_root, 0.31, Vector3(0, 1.9, 0.14), Color(0.1, 0.08, 0.2),
		0.0, 0.95)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.13, 1.94, 0.42),
			Color(0.72, 1, 0.9), 1.6)
		var arm := Prim.capsule_m(body_root, 0.13, 0.85,
			Vector3(sx * 0.52, 1.25, 0.18), cloak)
		arm.rotation.z = deg_to_rad(sx * 34)
		arm.rotation.x = deg_to_rad(-24)
		Prim.sphere(body_root, 0.11, Vector3(sx * 0.72, 0.92, 0.42),
			Color(0.85, 0.78, 1), 0.9, 0.9)
	# Coroa de cogumelinhos espectrais + nucleo frio no peito.
	for i in range(3):
		var ang := -0.7 + i * 0.7
		Prim.cone_m(body_root, 0.13, 0.3,
			Vector3(sin(ang) * 0.34, 2.32, cos(ang) * 0.1 - 0.05),
			Prim.gloss_mat(Color(0.62, 0.98, 0.9), 0.25, 0.0, 1.0, 0.92))
	Prim.sphere_m(body_root, 0.17, Vector3(0, 1.42, 0.42),
		Prim.gloss_mat(Color(0.72, 1, 0.92), 0.15, 0.0, 1.5))
	Prim.ambient_particles(body_root, "NevoaEspectro", Vector3(0, 1.2, 0),
		Vector3(0.65, 0.9, 0.65), Color(0.78, 0.68, 1, 0.9),
		18, 1.9, Vector3(0.25, 0.35, 0), Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 0.6, Vector3(0, 0.03, 0), 0.2)
	Prim.collision_capsule(self, 0.48, 1.9, Vector3(0, 1.05, 0))

## Crocodilo Sombrio original: corpo longo de escamas escuras,
## focinho com dentinhos, olhos no topo e cristas luminosas.
func _build_croc(color: Color) -> void:
	var scales := Prim.tex_mat("scales", color.lightened(0.3), Vector2(2.4, 2.4))
	var belly := Prim.tex_mat("scales", Color(0.82, 0.88, 0.7), Vector2(2, 2))
	var body := Prim.sphere_m(body_root, 0.72, Vector3(0, 0.52, -0.25), scales)
	body.scale = Vector3(0.92, 0.68, 1.55)
	var chest := Prim.sphere_m(body_root, 0.52, Vector3(0, 0.42, 0.42), belly)
	chest.scale = Vector3(0.9, 0.7, 1.0)
	# Focinho longo com mandibula e dentinhos.
	Prim.box_m(body_root, Vector3(0.66, 0.34, 1.15), Vector3(0, 0.58, 1.05),
		scales)
	Prim.box_m(body_root, Vector3(0.56, 0.18, 1.0), Vector3(0, 0.36, 1.08),
		belly)
	for tx in [-0.24, -0.12, 0.0, 0.12, 0.24]:
		Prim.cone(body_root, 0.04, 0.17, Vector3(tx, 0.38, 1.52),
			Color(0.97, 0.98, 0.94)).rotation.x = deg_to_rad(180)
		Prim.cone(body_root, 0.035, 0.14, Vector3(tx, 0.48, 1.58),
			Color(0.97, 0.98, 0.94))
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(body_root, 0.17, Vector3(sx * 0.26, 0.92, 0.72), scales)
		Prim.sphere(body_root, 0.1, Vector3(sx * 0.26, 0.98, 0.84),
			Color(1, 0.82, 0.35), 1.2)
		Prim.sphere(body_root, 0.045, Vector3(sx * 0.26, 0.98, 0.93),
			Color(0.1, 0.14, 0.1))
		Prim.sphere(body_root, 0.05, Vector3(sx * 0.18, 0.78, 1.58),
			color.darkened(0.35))
		for lz in [0.42, -0.72]:
			Prim.box_m(body_root, Vector3(0.3, 0.42, 0.36),
				Vector3(sx * 0.62, 0.24, lz), scales)
			for cx in [-0.1, 0.02, 0.14]:
				Prim.cone(body_root, 0.035, 0.18,
					Vector3(sx * 0.62 + cx, 0.07, lz + 0.28),
					Color(0.94, 0.96, 0.9)).rotation.x = deg_to_rad(90)
	# Cristas dorsais luminosas + cauda forte.
	for spec in [[Vector3(0, 1.05, 0.35), 0.4], [Vector3(0, 1.08, -0.25), 0.46],
			[Vector3(0, 0.98, -0.85), 0.4], [Vector3(0, 0.82, -1.4), 0.32]]:
		var ridge := Prim.cone_m(body_root, 0.13, spec[1], spec[0],
			Prim.gloss_mat(Color(0.5, 0.95, 0.82), 0.2, 0.0, 0.9))
		ridge.rotation.x = deg_to_rad(-14)
	var tail := Prim.cylinder_m(body_root, 0.1, 0.42, 2.0,
		Vector3(0, 0.42, -1.95), scales)
	tail.rotation.x = deg_to_rad(80)
	Prim.ambient_particles(body_root, "GotasCroco", Vector3(0, 0.7, 0),
		Vector3(0.8, 0.5, 1.2), Color(0.65, 0.98, 0.92, 0.85),
		14, 1.5, Vector3(0.3, 0.3, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 1.05, Vector3(0, 0.03, -0.2), 0.26)
	Prim.collision_capsule(self, 0.68, 1.35, Vector3(0, 0.6, 0))

## Guardia do Pantano: bruxa-rainha sapo original — vestido roxo,
## coroa dourada, olhos grandes com cilios, cajado de lotus e manto
## de cogumelos. Elite do Andar 5.
func _build_frog_queen(color: Color) -> void:
	var skin := Prim.tex_mat("leather", Color(0.55, 0.85, 0.58), Vector2(2, 2))
	var dress := Prim.tex_mat("cloth", color.lightened(0.18), Vector2(2.4, 2))
	var gold := Prim.gloss_mat(Color(0.97, 0.8, 0.34), 0.26, 0.65, 0.6)
	# Vestido sino + barriga creme.
	var skirt := Prim.cone_m(body_root, 1.05, 1.9, Vector3(0, 0.98, 0), dress)
	skirt.scale.z = 0.92
	Prim.torus_m(body_root, 0.86, 1.02, Vector3(0, 0.22, 0),
		Prim.gloss_mat(Color(0.62, 1, 0.78), 0.3, 0.0, 0.8)) \
		.rotation.x = deg_to_rad(90)
	var torso := Prim.sphere_m(body_root, 0.66, Vector3(0, 2.05, 0), dress)
	torso.scale = Vector3(1.0, 0.95, 0.9)
	var belly := Prim.sphere_m(body_root, 0.46, Vector3(0, 1.98, 0.36),
		Prim.tex_mat("cloth", Color(0.95, 0.96, 0.8), Vector2(1.6, 1.6)))
	belly.scale = Vector3(0.95, 1.05, 0.65)
	# Cabeca de sapo com olhos enormes e cilios.
	Prim.sphere_m(body_root, 0.58, Vector3(0, 2.95, 0.08), skin)
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(body_root, 0.24, Vector3(sx * 0.34, 3.48, 0.34), skin)
		Prim.sphere(body_root, 0.16, Vector3(sx * 0.34, 3.55, 0.5),
			Color(0.2, 0.14, 0.3))
		Prim.sphere(body_root, 0.06, Vector3(sx * 0.3, 3.63, 0.63),
			Color.WHITE, 0.95)
		for i in range(3):
			var lash := Prim.box(body_root, Vector3(0.04, 0.2, 0.04),
				Vector3(sx * (0.22 + i * 0.13), 3.78, 0.48),
				Color(0.24, 0.16, 0.34))
			lash.rotation.z = deg_to_rad(-sx * (18 - i * 14))
		var blush := Prim.sphere(body_root, 0.11, Vector3(sx * 0.46, 2.82, 0.52),
			Color(1, 0.6, 0.68), 0.0, 0.6)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Bracos com mangas sino e maozinhas.
		var arm := Prim.capsule_m(body_root, 0.19, 1.05,
			Vector3(sx * 0.78, 2.05, 0.22), dress)
		arm.rotation.z = deg_to_rad(sx * 30)
		Prim.sphere_m(body_root, 0.17, Vector3(sx * 1.02, 1.55, 0.4), skin)
		# Ombreiras de cogumelo.
		var cap := Prim.sphere_m(body_root, 0.34, Vector3(sx * 0.68, 2.52, 0),
			Prim.gloss_mat(Color(0.72, 0.55, 1), 0.28, 0.0, 0.8))
		cap.scale.y = 0.55
	var mouth := Prim.torus_m(body_root, 0.2, 0.28, Vector3(0, 2.78, 0.6),
		Prim.gloss_mat(Color(0.85, 0.4, 0.55), 0.35, 0.0, 0.35))
	mouth.scale = Vector3(1.25, 0.55, 0.4)
	# Coroa dourada com lotus + colar e nucleo do pantano.
	Prim.cylinder_m(body_root, 0.42, 0.48, 0.34, Vector3(0, 3.72, 0.02), gold)
	for i in range(5):
		var ang := -1.1 + i * 0.55
		Prim.cone_m(body_root, 0.1, 0.52,
			Vector3(sin(ang) * 0.42, 4.05, 0.02 + cos(ang) * 0.1), gold)
	Prim.sphere(body_root, 0.15, Vector3(0, 3.78, 0.48),
		Color(0.62, 1, 0.8), 1.4)
	Prim.torus_m(body_root, 0.3, 0.42, Vector3(0, 2.42, 0.34), gold) \
		.rotation.x = deg_to_rad(72)
	Prim.sphere_m(body_root, 0.22, Vector3(0, 2.16, 0.62),
		Prim.gloss_mat(Color(0.55, 1, 0.62), 0.15, 0.0, 1.6))
	# Cajado de lotus negra na mao direita.
	Prim.cylinder_m(body_root, 0.045, 0.06, 2.6, Vector3(1.12, 1.7, 0.45),
		Prim.tex_mat("bark", Color(0.46, 0.38, 0.32), Vector2(1, 2.2)))
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var petal := Prim.sphere_m(body_root, 0.2,
			Vector3(1.12 + sin(angle) * 0.24, 3.12, 0.45 + cos(angle) * 0.24),
			Prim.gloss_mat(Color(0.42, 0.28, 0.66), 0.28, 0.0, 0.7))
		petal.scale = Vector3(0.65, 0.55, 1.1)
		petal.rotation.y = angle
	Prim.sphere(body_root, 0.19, Vector3(1.12, 3.24, 0.45),
		Color(0.72, 1, 0.82), 1.6)
	Prim.ambient_particles(body_root, "EsporosGuardia", Vector3(0, 2.0, 0),
		Vector3(1.3, 1.4, 1.3), Color(0.72, 1, 0.78, 0.92),
		26, 2.0, Vector3(0.35, 0.45, 0), Vector3.ZERO, 0.06)
	Prim.soft_disc(body_root, 1.2, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.85, 2.9, Vector3(0, 1.45, 0))

## Salamandra de Lava original: corpo de escamas laranja, crista de
## chamas, bochechas de brasa e cauda com ponta incandescente.
func _build_salamander(color: Color) -> void:
	var scales := Prim.tex_mat("leather", Color(1.08, 0.6, 0.28), Vector2(2.2, 2.2), 0.12)
	var belly := Prim.tex_mat("scales", Color(1.0, 0.84, 0.52), Vector2(2, 2))
	var body := Prim.sphere_m(body_root, 0.62, Vector3(0, 0.5, -0.15), scales)
	body.scale = Vector3(0.95, 0.78, 1.35)
	var chest := Prim.sphere_m(body_root, 0.46, Vector3(0, 0.44, 0.4), belly)
	chest.scale = Vector3(0.9, 0.85, 0.8)
	Prim.sphere_m(body_root, 0.42, Vector3(0, 0.78, 0.72), scales)
	var snout := Prim.box_m(body_root, Vector3(0.46, 0.3, 0.44),
		Vector3(0, 0.68, 1.08), scales)
	snout.scale.y = 0.9
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.085, Vector3(sx * 0.19, 0.9, 1.02),
			Color(0.16, 0.08, 0.06))
		Prim.sphere(body_root, 0.03, Vector3(sx * 0.16, 0.96, 1.09),
			Color.WHITE, 0.9)
		# Bochecha de brasa (onde o cuspe de fogo se forma).
		Prim.sphere_m(body_root, 0.17, Vector3(sx * 0.42, 0.66, 0.82),
			Prim.gloss_mat(Color(1, 0.6, 0.2), 0.22, 0.0, 1.1, 0.95))
		var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.34, 0.8, 1.04),
			Color(1, 0.62, 0.55), 0.0, 0.55)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		for lz in [0.42, -0.55]:
			Prim.box_m(body_root, Vector3(0.2, 0.42, 0.24),
				Vector3(sx * 0.52, 0.22, lz), scales)
			Prim.box_m(body_root, Vector3(0.24, 0.1, 0.34),
				Vector3(sx * 0.54, 0.05, lz + 0.08), belly)
	# Crista de chamas ao longo do dorso.
	for spec in [[Vector3(0, 1.18, 0.55), 0.42], [Vector3(0, 1.12, 0.05), 0.52],
			[Vector3(0, 1.02, -0.45), 0.46], [Vector3(0, 0.88, -0.9), 0.36]]:
		var flame := Prim.cone_m(body_root, 0.15, spec[1], spec[0],
			Prim.gloss_mat(Color(1, 0.58, 0.18), 0.25, 0.0, 1.35, 0.95))
		flame.rotation.x = deg_to_rad(-14)
		Prim.cone_m(body_root, 0.08, spec[1] * 0.62,
			spec[0] + Vector3(0, -0.06, 0.05),
			Prim.gloss_mat(Color(1, 0.85, 0.4), 0.25, 0.0, 1.5, 0.95)) \
			.rotation.x = deg_to_rad(-14)
	var tail := Prim.cylinder_m(body_root, 0.07, 0.26, 1.5,
		Vector3(0, 0.42, -1.25), scales)
	tail.rotation.x = deg_to_rad(74)
	Prim.cone_m(body_root, 0.2, 0.55, Vector3(0, 0.34, -1.95),
		Prim.gloss_mat(Color(1, 0.62, 0.2), 0.25, 0.0, 1.4, 0.95)) \
		.rotation.x = deg_to_rad(-74)
	Prim.ambient_particles(body_root, "BrasasSalamandra", Vector3(0, 0.9, 0),
		Vector3(0.65, 0.6, 0.85), Color(1, 0.7, 0.36, 0.9),
		14, 1.5, Vector3(0.2, 0.7, 0), Vector3.ZERO, 0.045)
	Prim.soft_disc(body_root, 0.8, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.55, 1.25, Vector3(0, 0.62, 0))

## Golem de Obsidiana original: blocos de vidro vulcanico negro,
## ombros-agulha, nucleo de brasa e veios de lava nas juntas.
func _build_obsidian_golem(color: Color) -> void:
	var stone := Prim.tex_mat("rock", Color(0.36, 0.34, 0.44), Vector2(1.5, 1.5),
		0.0, 1.0, 0.42)
	var stone_dark := Prim.tex_mat("rock", Color(0.26, 0.24, 0.34),
		Vector2(1.5, 1.5), 0.0, 1.0, 0.38)
	Prim.box_m(body_root, Vector3(1.12, 1.2, 0.84), Vector3(0, 1.26, 0), stone)
	Prim.box_m(body_root, Vector3(0.56, 0.56, 0.56), Vector3(0, 2.16, 0),
		stone_dark)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.09, Vector3(sx * 0.14, 2.22, 0.3),
			Color(1, 0.66, 0.24), 1.6)
		var shoulder := Prim.cone_m(body_root, 0.32, 1.0,
			Vector3(sx * 0.86, 2.08, -0.05), stone_dark)
		shoulder.rotation.z = deg_to_rad(-sx * 20)
		Prim.box_m(body_root, Vector3(0.46, 1.3, 0.46),
			Vector3(sx * 0.88, 1.12, 0), stone)
		Prim.box_m(body_root, Vector3(0.6, 0.52, 0.6),
			Vector3(sx * 0.88, 0.34, 0), stone_dark)
		Prim.box(body_root, Vector3(0.1, 0.72, 0.05),
			Vector3(sx * 0.88, 1.18, 0.26), Color(1, 0.6, 0.2), 1.2)
		Prim.box_m(body_root, Vector3(0.44, 0.7, 0.44),
			Vector3(sx * 0.33, 0.35, 0), stone_dark)
	for spec in [[Vector3(0, 2.66, 0), 0.52], [Vector3(-0.3, 2.5, -0.1), 0.38],
			[Vector3(0.3, 2.5, -0.1), 0.38]]:
		Prim.cone_m(body_root, 0.15, spec[1], spec[0],
			Prim.gloss_mat(Color(1, 0.62, 0.22), 0.15, 0.0, 1.15, 0.95))
	Prim.torus_m(body_root, 0.25, 0.34, Vector3(0, 1.34, 0.44),
		Prim.gloss_mat(Color(0.95, 0.78, 0.34), 0.28, 0.65, 0.55))
	Prim.sphere_m(body_root, 0.21, Vector3(0, 1.34, 0.47),
		Prim.gloss_mat(Color(1, 0.6, 0.2), 0.14, 0.0, 1.7))
	Prim.ambient_particles(body_root, "BrasasGolem", Vector3(0, 1.5, 0),
		Vector3(0.85, 1.0, 0.85), Color(1, 0.7, 0.36, 0.9),
		14, 1.7, Vector3(0.3, 0.65, 0), Vector3.ZERO, 0.045)
	Prim.soft_disc(body_root, 1.05, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.74, 2.25, Vector3(0, 1.12, 0))

## Harpia de Cinzas original: corpo chibi com asas de penas
## cinzentas, garras e crista de brasas — voa e mergulha.
func _build_harpy(color: Color, celestial := false) -> void:
	var feather := Prim.tex_mat("feather", color.lightened(0.28), Vector2(2, 2))
	var feather_dark := Prim.tex_mat("feather", color.darkened(0.08),
		Vector2(2, 2))
	var body := Prim.sphere_m(body_root, 0.5, Vector3(0, 0.95, 0), feather)
	body.scale = Vector3(0.92, 1.05, 0.95)
	var chest := Prim.sphere_m(body_root, 0.36, Vector3(0, 0.9, 0.3),
		Prim.tex_mat("feather",
			Color(0.96, 0.98, 1) if celestial else Color(0.94, 0.88, 0.8),
			Vector2(1.6, 1.6)))
	chest.scale = Vector3(0.9, 1.0, 0.7)
	Prim.sphere(body_root, 0.34, Vector3(0, 1.68, 0.08), Color(0.96, 0.78, 0.62))
	var hair := Prim.sphere_m(body_root, 0.37, Vector3(0, 1.82, -0.02),
		feather_dark)
	hair.scale = Vector3(1, 0.82, 1)
	for i in range(3):
		var crest := Prim.cone_m(body_root, 0.09, 0.42,
			Vector3(-0.16 + i * 0.16, 2.16, -0.06),
			Prim.gloss_mat(Color(0.62, 0.9, 1) if celestial
				else Color(1, 0.62, 0.24), 0.25, 0.0, 1.1))
		crest.rotation.z = deg_to_rad(-18 + i * 18)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(body_root, 0.07, Vector3(sx * 0.12, 1.7, 0.36),
			Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		Prim.sphere(body_root, 0.048, Vector3(sx * 0.12, 1.69, 0.405),
			Color(0.2, 0.5, 0.9) if celestial else Color(0.72, 0.3, 0.14),
			0.6).scale = Vector3(0.85, 1.3, 0.4)
		var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.22, 1.58, 0.33),
			Color(1, 0.6, 0.55), 0.0, 0.55)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		# Asas grandes de penas (batem no _physics_process).
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.42, 1.32, -0.08)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var feather_mesh := Prim.sphere_m(wing, 0.52 - i * 0.07,
				Vector3(sx * (0.55 + i * 0.34), 0.14 - i * 0.16, -0.1 - i * 0.14),
				feather if i % 2 == 0 else feather_dark)
			feather_mesh.scale = Vector3(1.25, 0.34, 0.62)
			feather_mesh.rotation.z = deg_to_rad(-sx * (14 + i * 12))
		Prim.sphere(wing, 0.09, Vector3(sx * 1.62, -0.28, -0.42),
			Color(0.78, 0.94, 1) if celestial else Color(1, 0.66, 0.28), 1.2)
		# Perninhas com garras douradas.
		Prim.cylinder_m(body_root, 0.07, 0.09, 0.5,
			Vector3(sx * 0.2, 0.42, 0.08), feather_dark)
		for cx in [-0.09, 0.0, 0.09]:
			Prim.cone(body_root, 0.035, 0.2,
				Vector3(sx * 0.2 + cx, 0.14, 0.22),
				Color(0.95, 0.78, 0.34)).rotation.x = deg_to_rad(96)
	var tail := Prim.sphere_m(body_root, 0.4, Vector3(0, 0.72, -0.52),
		feather_dark)
	tail.scale = Vector3(0.85, 0.4, 1.25)
	tail.rotation.x = deg_to_rad(24)
	if celestial:
		Prim.torus_m(body_root, 0.2, 0.27, Vector3(0, 2.34, 0),
			Prim.gloss_mat(Color(0.95, 0.8, 0.38), 0.28, 0.65, 0.9)) \
			.rotation.x = deg_to_rad(90)
	Prim.ambient_particles(body_root,
		"PenasHarpiaCeleste" if celestial else "CinzasHarpia",
		Vector3(0, 1.2, 0), Vector3(0.8, 0.7, 0.8),
		Color(0.86, 0.95, 1, 0.9) if celestial
			else Color(0.92, 0.86, 0.82, 0.88),
		14, 1.7, Vector3(0.5, -0.3, 0), Vector3.ZERO, 0.045, not celestial)
	Prim.soft_disc(body_root, 0.62, Vector3(0, 0.03, 0), 0.2)
	Prim.collision_capsule(self, 0.48, 1.9, Vector3(0, 1.05, 0))

## Golem de Nuvem original: tufos brancos empilhados, ombros de
## cristal celeste, nucleo azul e veios de vento nas juntas.
func _build_cloud_golem(color: Color) -> void:
	var cloud := Prim.tex_mat("cloth", Color(0.97, 0.98, 1), Vector2(2, 1.8))
	var cloud_dark := Prim.tex_mat("cloth", Color(0.86, 0.91, 0.98),
		Vector2(2, 1.8))
	for spec in [[Vector3(0, 1.3, 0), 0.78], [Vector3(0.55, 1.05, 0.25), 0.52],
			[Vector3(-0.55, 1.1, -0.2), 0.55], [Vector3(0, 1.85, -0.1), 0.6]]:
		var puff := Prim.sphere_m(body_root, spec[1], spec[0], cloud)
		puff.scale.y = 0.88
	Prim.sphere_m(body_root, 0.42, Vector3(0, 2.42, 0.05), cloud)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.085, Vector3(sx * 0.15, 2.48, 0.42),
			Color(0.35, 0.75, 1), 1.6)
		var shoulder := Prim.cone_m(body_root, 0.3, 0.95,
			Vector3(sx * 0.92, 2.1, -0.05),
			Prim.gloss_mat(Color(0.62, 0.9, 1), 0.15, 0.0, 1.05, 0.95))
		shoulder.rotation.z = deg_to_rad(-sx * 20)
		var arm := Prim.sphere_m(body_root, 0.42,
			Vector3(sx * 0.95, 1.25, 0), cloud_dark)
		arm.scale = Vector3(0.75, 1.45, 0.75)
		var fist := Prim.sphere_m(body_root, 0.44,
			Vector3(sx * 0.95, 0.42, 0.05), cloud)
		fist.scale.y = 0.85
		Prim.box(body_root, Vector3(0.1, 0.72, 0.05),
			Vector3(sx * 0.95, 1.3, 0.34), Color(0.62, 0.9, 1), 1.2)
		var leg := Prim.sphere_m(body_root, 0.4,
			Vector3(sx * 0.36, 0.38, 0), cloud_dark)
		leg.scale.y = 0.95
	for spec in [[Vector3(0, 2.95, 0), 0.5], [Vector3(-0.32, 2.8, -0.1), 0.36],
			[Vector3(0.32, 2.8, -0.1), 0.36]]:
		Prim.cone_m(body_root, 0.15, spec[1], spec[0],
			Prim.gloss_mat(Color(0.72, 0.93, 1), 0.15, 0.0, 1.1, 0.95))
	Prim.torus_m(body_root, 0.25, 0.34, Vector3(0, 1.42, 0.62),
		Prim.gloss_mat(Color(0.95, 0.8, 0.38), 0.28, 0.65, 0.55))
	Prim.sphere_m(body_root, 0.21, Vector3(0, 1.42, 0.65),
		Prim.gloss_mat(Color(0.55, 0.9, 1), 0.14, 0.0, 1.7))
	Prim.ambient_particles(body_root, "MotasGolemNuvem", Vector3(0, 1.5, 0),
		Vector3(0.9, 1.0, 0.9), Color(0.9, 0.96, 1, 0.9),
		16, 1.9, Vector3(0.55, 0.35, 0), Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 1.05, Vector3(0, 0.03, 0), 0.22)
	Prim.collision_capsule(self, 0.74, 2.4, Vector3(0, 1.2, 0))

## Espirito do Vento original: orbe translucido com aneis de vento,
## asas de luz e cauda em espiral.
func _build_wind_spirit(color: Color) -> void:
	var orb := Prim.sphere_m(body_root, 0.46, Vector3(0, 1.05, 0),
		Prim.gloss_mat(color, 0.15, 0.0, 1.05, 0.86))
	orb.scale.y = 1.1
	Prim.sphere(body_root, 0.22, Vector3(0, 1.1, 0.2), Color.WHITE, 1.2, 0.9)
	for i in range(3):
		var ring := Prim.torus_m(body_root, 0.62 + i * 0.16,
			0.7 + i * 0.16, Vector3(0, 0.78 + i * 0.3, 0),
			Prim.gloss_mat(Color(0.82, 0.96, 1), 0.25, 0.0, 0.95, 0.55))
		ring.rotation.x = deg_to_rad(90 + (i - 1) * 16)
		ring.scale = Vector3(1, 1, 0.35)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.15, 1.12, 0.4),
			Color(0.08, 0.3, 0.45))
		Prim.sphere(body_root, 0.03, Vector3(sx * 0.13, 1.16, 0.46),
			Color.WHITE, 0.9)
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.42, 1.3, -0.08)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var feather_mesh := Prim.sphere_m(wing, 0.4 - i * 0.06,
				Vector3(sx * (0.42 + i * 0.3), 0.12 - i * 0.14,
					-0.08 - i * 0.12),
				Prim.tex_mat("feather", Color(0.9, 0.97, 1),
					Vector2(1.6, 1.6)))
			feather_mesh.scale = Vector3(1.25, 0.34, 0.6)
			feather_mesh.rotation.z = deg_to_rad(-sx * (14 + i * 12))
		var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.28, 0.96, 0.36),
			Color(0.62, 0.88, 1), 0.4, 0.65)
		blush.scale = Vector3(1.1, 0.55, 0.4)
	var tail := Prim.cone_m(body_root, 0.26, 0.85, Vector3(0, 0.38, 0),
		Prim.gloss_mat(color, 0.2, 0.0, 0.9, 0.72))
	tail.rotation.x = deg_to_rad(180)
	Prim.torus_m(body_root, 0.18, 0.24, Vector3(0, 1.68, 0),
		Prim.gloss_mat(Color(0.95, 0.82, 0.42), 0.28, 0.65, 1.0)) \
		.rotation.x = deg_to_rad(90)
	Prim.ambient_particles(body_root, "RajadasEspirito", Vector3(0, 1.05, 0),
		Vector3(0.75, 0.65, 0.75), Color(0.85, 0.97, 1, 0.92),
		18, 1.5, Vector3(0.9, 0.3, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 0.55, Vector3(0, 0.03, 0), 0.2)
	Prim.collision_capsule(self, 0.44, 1.3, Vector3(0, 0.95, 0))

## Guardiao Celeste original: serafim de nuvem e marmore com seis
## asas de penas, aureola dourada, manto claro e coracao de cristal
## — elite do Andar 7, paira sobre a arena.
func _build_seraph(color: Color) -> void:
	var robe := Prim.tex_mat("cloth", Color(0.97, 0.96, 0.92), Vector2(2.2, 2.2))
	var robe_blue := Prim.tex_mat("cloth", Color(0.55, 0.78, 0.98),
		Vector2(2, 2))
	var gold := Prim.gloss_mat(Color(0.95, 0.8, 0.38), 0.28, 0.65, 0.55)
	var body := Prim.capsule_m(body_root, 0.52, 1.9, Vector3(0, 1.35, 0), robe)
	body.scale = Vector3(1.05, 1.0, 0.9)
	var skirt := Prim.cone_m(body_root, 0.78, 1.25, Vector3(0, 0.55, 0),
		robe_blue)
	skirt.rotation.x = deg_to_rad(180)
	Prim.torus_m(body_root, 0.4, 0.54, Vector3(0, 1.55, 0), gold) \
		.rotation.x = deg_to_rad(90)
	Prim.box_m(body_root, Vector3(0.34, 1.15, 0.12), Vector3(0, 1.5, 0.5),
		robe_blue)
	Prim.sphere(body_root, 0.38, Vector3(0, 2.62, 0.05),
		Color(0.96, 0.8, 0.64))
	var hair := Prim.sphere_m(body_root, 0.42,
		Vector3(0, 2.78, -0.06),
		Prim.tex_mat("feather", Color(0.98, 0.9, 0.66), Vector2(1.8, 1.8)))
	hair.scale = Vector3(1, 0.85, 1)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.14, 2.64, 0.38),
			Color(0.25, 0.55, 0.95), 1.1)
		Prim.sphere(body_root, 0.03, Vector3(sx * 0.12, 2.68, 0.44),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(body_root, 0.08, Vector3(sx * 0.25, 2.5, 0.33),
			Color(1, 0.68, 0.62), 0.0, 0.55)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		var arm := Prim.capsule_m(body_root, 0.2, 1.05,
			Vector3(sx * 0.72, 1.65, 0.12), robe)
		arm.rotation.z = deg_to_rad(sx * 24)
		Prim.sphere(body_root, 0.17, Vector3(sx * 0.95, 1.12, 0.22),
			Color(1, 0.94, 0.78), 1.2)
		# Tres pares de asas de serafim (batem no _physics_process).
		for pair in range(3):
			var wing := Node3D.new()
			wing.position = Vector3(sx * 0.45, 2.25 - pair * 0.52, -0.3)
			body_root.add_child(wing)
			_wings.append([wing, sx])
			for i in range(3):
				var feather_mesh := Prim.sphere_m(wing,
					0.62 - pair * 0.09 - i * 0.08,
					Vector3(sx * (0.62 + i * 0.42), 0.2 - i * 0.2,
						-0.1 - i * 0.15),
					Prim.tex_mat("feather",
						Color(0.97, 0.98, 1) if pair % 2 == 0
							else Color(0.88, 0.93, 1),
						Vector2(1.8, 1.8)))
				feather_mesh.scale = Vector3(1.3, 0.34, 0.6)
				feather_mesh.rotation.z = deg_to_rad(-sx * (16 + i * 13))
			Prim.sphere(wing, 0.1,
				Vector3(sx * 1.85, -0.34, -0.48),
				Color(0.98, 0.86, 0.5), 1.3)
	Prim.torus_m(body_root, 0.34, 0.44, Vector3(0, 3.28, 0), gold) \
		.rotation.x = deg_to_rad(90)
	for i in range(3):
		Prim.cone_m(body_root, 0.09, 0.42,
			Vector3(-0.2 + i * 0.2, 3.12, 0.18),
			Prim.gloss_mat(Color(0.72, 0.93, 1), 0.15, 0.0, 1.15, 0.95))
	Prim.torus_m(body_root, 0.27, 0.37, Vector3(0, 1.95, 0.5), gold)
	Prim.sphere_m(body_root, 0.23, Vector3(0, 1.95, 0.53),
		Prim.gloss_mat(Color(0.98, 0.84, 0.42), 0.14, 0.0, 1.8))
	Prim.ambient_particles(body_root, "PenasSerafim", Vector3(0, 1.9, 0),
		Vector3(1.3, 1.2, 1.1), Color(0.96, 0.97, 1, 0.92),
		26, 2.4, Vector3(0.6, -0.35, 0.1), Vector3.ZERO, 0.07, false)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.4, 1.2)
	light.light_color = Color(1, 0.92, 0.72)
	light.omni_range = 13.0
	light.light_energy = 1.1
	body_root.add_child(light)
	Prim.soft_disc(body_root, 1.15, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.72, 2.9, Vector3(0, 1.55, 0))

## Cavaleiro Espectral original: armadura translucida azul-aco,
## elmo com pluma fantasma, espada e escudo com emblema do reino,
## capa rasgada e cauda de nevoa. Com king=true vira o Rei
## Esquecido: maior, coroa partida dourada, manto real e nucleo
## de almas no peito — elite do Andar 8.
func _build_spectral_knight(color: Color, king: bool) -> void:
	var armor := Prim.gloss_mat(color.lightened(0.22), 0.24, 0.45, 0.55, 0.92)
	var armor_dark := Prim.gloss_mat(color.darkened(0.14), 0.28, 0.4, 0.4, 0.94)
	var gold := Prim.gloss_mat(Color(0.95, 0.79, 0.34), 0.28, 0.65, 0.55)
	var cape_color := Color(0.42, 0.36, 0.78) if king else Color(0.34, 0.52, 0.86)
	Prim.capsule_m(body_root, 0.46, 1.5, Vector3(0, 1.12, 0), armor)
	Prim.box_m(body_root, Vector3(0.78, 0.72, 0.2), Vector3(0, 1.42, 0.4),
		armor_dark)
	Prim.torus_m(body_root, 0.3, 0.42, Vector3(0, 1.02, 0), gold) \
		.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		var cape := Prim.box_m(body_root, Vector3(0.52, 1.7, 0.08),
			Vector3(sx * 0.3, 1.15, -0.48),
			Prim.gloss_mat(cape_color, 0.4, 0.0, 0.55, 0.8))
		cape.rotation.x = deg_to_rad(9)
		cape.rotation.z = deg_to_rad(sx * 6)
	Prim.sphere_m(body_root, 0.4, Vector3(0, 2.14, 0.02), armor)
	Prim.box(body_root, Vector3(0.52, 0.11, 0.08), Vector3(0, 2.16, 0.4),
		Color(0.66, 0.94, 1), 1.5)
	for i in range(3):
		var plume := Prim.sphere_m(body_root, 0.3 - i * 0.05,
			Vector3(0, 2.56 - i * 0.14, -0.14 - i * 0.2),
			Prim.gloss_mat(Color(0.72, 0.9, 1), 0.3, 0.0, 0.9, 0.8))
		plume.scale = Vector3(0.42, 1.15, 0.8)
		plume.rotation.x = deg_to_rad(-24 - i * 10)
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(body_root, 0.34, Vector3(sx * 0.6, 1.78, 0), armor_dark)
		var arm := Prim.capsule_m(body_root, 0.17, 1.0,
			Vector3(sx * 0.68, 1.28, 0.14), armor)
		arm.rotation.z = deg_to_rad(sx * 20)
		Prim.sphere(body_root, 0.15, Vector3(sx * 0.82, 0.82, 0.3),
			Color(0.85, 0.92, 1), 0.9, 0.92)
	var blade := Prim.box_m(body_root, Vector3(0.11, 1.55, 0.045),
		Vector3(0.95, 1.55, 0.42),
		Prim.gloss_mat(Color(0.78, 0.94, 1), 0.16, 0.3, 1.25, 0.95))
	blade.rotation.z = deg_to_rad(-24)
	Prim.box_m(body_root, Vector3(0.55, 0.1, 0.1), Vector3(0.8, 0.88, 0.42),
		gold).rotation.z = deg_to_rad(-24)
	Prim.cylinder_m(body_root, 0.045, 0.045, 0.4, Vector3(0.72, 0.66, 0.42),
		Prim.tex_mat("leather", Color(0.42, 0.38, 0.5), Vector2(1, 1))) \
		.rotation.z = deg_to_rad(-24)
	var shield := Prim.box_m(body_root, Vector3(0.88, 1.2, 0.13),
		Vector3(-0.8, 1.3, 0.44), armor_dark)
	shield.rotation.y = deg_to_rad(16)
	Prim.sphere(body_root, 0.22, Vector3(-0.86, 1.48, 0.56),
		Color(0.66, 0.94, 1), 1.25).scale = Vector3(1, 1.3, 0.35)
	var tail := Prim.cone_m(body_root, 0.4, 1.0, Vector3(0, 0.42, -0.05),
		Prim.gloss_mat(color.lightened(0.35), 0.25, 0.0, 0.8, 0.72))
	tail.rotation.x = deg_to_rad(180)
	if king:
		Prim.cylinder_m(body_root, 0.44, 0.5, 0.34, Vector3(0, 2.62, 0), gold)
		for i in range(5):
			var ang := -1.15 + i * 0.58
			var spike_h := 0.34 if i == 3 else 0.68  # ponta partida
			Prim.cone_m(body_root, 0.11, spike_h,
				Vector3(sin(ang) * 0.44, 2.82 + spike_h / 2.0,
					cos(ang) * 0.12), gold)
		Prim.sphere(body_root, 0.16, Vector3(0, 2.66, 0.48),
			Color(0.72, 0.58, 1), 1.5)
		Prim.torus_m(body_root, 0.27, 0.37, Vector3(0, 1.48, 0.52), gold)
		Prim.sphere_m(body_root, 0.23, Vector3(0, 1.48, 0.56),
			Prim.gloss_mat(Color(0.72, 0.62, 1), 0.14, 0.0, 1.75))
		var light := OmniLight3D.new()
		light.position = Vector3(0, 2.3, 1.2)
		light.light_color = Color(0.72, 0.66, 1)
		light.omni_range = 13.0
		light.light_energy = 1.1
		body_root.add_child(light)
	Prim.ambient_particles(body_root,
		"AlmasRei" if king else "AlmasCavaleiro", Vector3(0, 1.5, 0),
		Vector3(0.85, 1.0, 0.85),
		Color(0.78, 0.9, 1, 0.92) if not king else Color(0.82, 0.72, 1, 0.94),
		24 if king else 16, 1.9, Vector3(0.3, 0.55, 0), Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 0.95 if king else 0.7, Vector3(0, 0.03, 0), 0.22)
	Prim.collision_capsule(self, 0.72 if king else 0.52,
		2.7 if king else 2.15, Vector3(0, 1.3, 0))

## Gargula do Reino original: pedra viva azul-acinzentada, chifres,
## asas grandes de pedra, garras e olhos violetas — paira sobre as
## ruas e telegrafa o golpe pesado.
func _build_gargoyle(color: Color) -> void:
	var stone := Prim.tex_mat("stone", color.lightened(0.3), Vector2(1.8, 1.8))
	var stone_dark := Prim.tex_mat("rock", color.darkened(0.02), Vector2(1.8, 1.8))
	var body := Prim.sphere_m(body_root, 0.62, Vector3(0, 0.95, 0), stone)
	body.scale = Vector3(0.98, 1.08, 0.92)
	var chest := Prim.sphere_m(body_root, 0.44, Vector3(0, 0.88, 0.36),
		stone_dark)
	chest.scale = Vector3(0.95, 1.0, 0.7)
	Prim.sphere_m(body_root, 0.42, Vector3(0, 1.78, 0.14), stone)
	Prim.box_m(body_root, Vector3(0.5, 0.3, 0.42), Vector3(0, 1.58, 0.48),
		stone_dark)
	for tx in [-0.15, 0.15]:
		Prim.cone(body_root, 0.045, 0.2, Vector3(tx, 1.42, 0.66),
			Color(0.94, 0.95, 0.98)).rotation.x = deg_to_rad(180)
	for sx in [-1.0, 1.0]:
		var horn := Prim.cone_m(body_root, 0.13, 0.68,
			Vector3(sx * 0.34, 2.28, 0.02), stone_dark)
		horn.rotation.z = deg_to_rad(-sx * 28)
		var ear := Prim.cone_m(body_root, 0.11, 0.48,
			Vector3(sx * 0.46, 1.92, 0.06), stone)
		ear.rotation.z = deg_to_rad(-sx * 62)
		Prim.sphere(body_root, 0.085, Vector3(sx * 0.16, 1.86, 0.5),
			Color(0.78, 0.62, 1), 1.6)
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.5, 1.5, -0.28)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var membrane := Prim.sphere_m(wing, 0.66 - i * 0.1,
				Vector3(sx * (0.72 + i * 0.42), 0.24 - i * 0.26,
					-0.12 - i * 0.16), stone if i % 2 == 0 else stone_dark)
			membrane.scale = Vector3(1.3, 0.36, 0.6)
			membrane.rotation.z = deg_to_rad(-sx * (16 + i * 13))
		Prim.sphere(wing, 0.1, Vector3(sx * 1.95, -0.42, -0.5),
			Color(0.78, 0.68, 1), 1.25)
		var arm := Prim.capsule_m(body_root, 0.19, 1.05,
			Vector3(sx * 0.68, 1.0, 0.24), stone)
		arm.rotation.z = deg_to_rad(sx * 24)
		arm.rotation.x = deg_to_rad(-20)
		for cx in [-0.11, 0.0, 0.11]:
			Prim.cone_m(body_root, 0.045, 0.28,
				Vector3(sx * 0.82 + cx, 0.42, 0.52), stone_dark) \
				.rotation.x = deg_to_rad(96)
		Prim.box_m(body_root, Vector3(0.34, 0.62, 0.38),
			Vector3(sx * 0.38, 0.32, 0.05), stone_dark)
	for spec in [[Vector3(0, 1.62, -0.42), 0.52], [Vector3(-0.3, 1.44, -0.46), 0.38],
			[Vector3(0.3, 1.44, -0.46), 0.38]]:
		var shard := Prim.cone_m(body_root, 0.14, spec[1], spec[0],
			Prim.gloss_mat(Color(0.72, 0.58, 1), 0.15, 0.0, 1.1, 0.95))
		shard.rotation.x = deg_to_rad(-20)
	Prim.sphere_m(body_root, 0.19, Vector3(0, 1.05, 0.62),
		Prim.gloss_mat(Color(0.72, 0.58, 1), 0.14, 0.0, 1.6))
	Prim.ambient_particles(body_root, "PoGargula", Vector3(0, 1.2, 0),
		Vector3(0.85, 0.9, 0.85), Color(0.82, 0.78, 0.98, 0.88),
		14, 1.8, Vector3(0.35, 0.3, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 0.9, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.62, 2.1, Vector3(0, 1.05, 0))

## Mago Caido original: manto violeta translucido, chapeu partido,
## cajado com cristal espectral e grimorio flutuante — teleporta
## pelas ruas e amaldicoa a distancia.
func _build_fallen_mage(color: Color) -> void:
	var robe := Prim.gloss_mat(color, 0.32, 0.0, 0.6, 0.9)
	var robe_dark := Prim.gloss_mat(color.darkened(0.24), 0.32, 0.0, 0.45, 0.92)
	var body := Prim.cone_m(body_root, 0.62, 1.85, Vector3(0, 1.08, 0), robe)
	body.scale.z = 0.9
	var tail := Prim.cone_m(body_root, 0.36, 0.9, Vector3(0, 0.34, -0.05),
		robe_dark)
	tail.rotation.x = deg_to_rad(180)
	Prim.torus_m(body_root, 0.3, 0.42, Vector3(0, 1.28, 0),
		Prim.gloss_mat(Color(0.95, 0.79, 0.34), 0.28, 0.65, 0.55)) \
		.rotation.x = deg_to_rad(90)
	Prim.sphere(body_root, 0.35, Vector3(0, 2.02, 0.06),
		Color(0.9, 0.92, 1), 0.35, 0.94)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.13, 2.04, 0.38),
			Color(0.82, 0.66, 1), 1.6)
		var arm := Prim.capsule_m(body_root, 0.14, 0.9,
			Vector3(sx * 0.54, 1.42, 0.18), robe)
		arm.rotation.z = deg_to_rad(sx * 30)
		Prim.sphere(body_root, 0.12, Vector3(sx * 0.76, 1.05, 0.36),
			Color(0.88, 0.92, 1), 0.9, 0.92)
	var hat := Prim.cone_m(body_root, 0.52, 1.15, Vector3(0, 2.72, -0.04),
		Prim.tex_mat("cloth", color.darkened(0.1), Vector2(2, 1.6)))
	hat.rotation.z = deg_to_rad(-13)
	Prim.torus_m(body_root, 0.42, 0.58, Vector3(0, 2.28, 0),
		Prim.tex_mat("cloth", color.lightened(0.12), Vector2(3, 0.7))) \
		.rotation.x = deg_to_rad(90)
	for sx in [-0.24, 0.06, 0.3]:
		Prim.sphere(body_root, 0.055, Vector3(sx, 2.62 + sx * 0.4, 0.36),
			Color(0.9, 0.88, 1), 1.15)
	Prim.cylinder_m(body_root, 0.04, 0.055, 2.3, Vector3(0.82, 1.45, 0.36),
		Prim.tex_mat("bark", Color(0.42, 0.38, 0.5), Vector2(1, 2.2)))
	Prim.cone_m(body_root, 0.2, 0.72, Vector3(0.82, 2.85, 0.36),
		Prim.gloss_mat(Color(0.72, 0.58, 1), 0.15, 0.0, 1.35, 0.95))
	Prim.sphere(body_root, 0.11, Vector3(0.82, 3.28, 0.36),
		Color(0.85, 0.76, 1), 1.5)
	Prim.box_m(body_root, Vector3(0.55, 0.72, 0.14), Vector3(-0.82, 1.72, 0.4),
		Prim.tex_mat("leather", Color(0.4, 0.34, 0.66), Vector2(1.4, 1.6))) \
		.rotation.y = deg_to_rad(24)
	Prim.sphere(body_root, 0.1, Vector3(-0.86, 1.8, 0.5),
		Color(0.82, 0.7, 1), 1.25)
	Prim.sphere_m(body_root, 0.18, Vector3(0, 1.58, 0.48),
		Prim.gloss_mat(Color(0.72, 0.58, 1), 0.14, 0.0, 1.6))
	Prim.ambient_particles(body_root, "RunasMago", Vector3(0, 1.6, 0),
		Vector3(0.7, 1.0, 0.7), Color(0.82, 0.7, 1, 0.92),
		18, 1.9, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 0.65, Vector3(0, 0.03, 0), 0.2)
	Prim.collision_capsule(self, 0.5, 2.1, Vector3(0, 1.1, 0))

## Devorador do Vazio original: esfera de obsidiana com boca anelar
## de dentes, olho violeta central e tentaculos — flutua e investe.
func _build_void_devourer(color: Color) -> void:
	var hide := Prim.gloss_mat(color.darkened(0.25), 0.3, 0.1, 0.55, 0.96)
	var hide_light := Prim.gloss_mat(color.lightened(0.18), 0.28, 0.1, 0.7, 0.96)
	var body := Prim.sphere_m(body_root, 0.72, Vector3(0, 1.15, 0), hide)
	body.scale = Vector3(1.0, 0.95, 1.05)
	# Boca anelar: torus escuro com dentes ao redor.
	var maw := Prim.torus_m(body_root, 0.34, 0.52, Vector3(0, 1.12, 0.62),
		Prim.gloss_mat(Color(0.16, 0.08, 0.32), 0.35, 0.0, 0.8))
	for i in range(10):
		var angle := TAU * float(i) / 10.0
		var tooth := Prim.cone(body_root, 0.055, 0.26,
			Vector3(sin(angle) * 0.42, 1.12 + cos(angle) * 0.42, 0.72),
			Color(0.96, 0.94, 1))
		tooth.rotation.x = deg_to_rad(90)
	Prim.sphere(body_root, 0.2, Vector3(0, 1.12, 0.66),
		Color(0.85, 0.45, 1), 1.9)
	Prim.sphere(body_root, 0.09, Vector3(0, 1.12, 0.8),
		Color(0.14, 0.06, 0.28), 0.5)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.09, Vector3(sx * 0.42, 1.62, 0.52),
			Color(0.9, 0.6, 1), 1.7)
		var horn := Prim.cone_m(body_root, 0.12, 0.62,
			Vector3(sx * 0.52, 1.86, -0.05), hide_light)
		horn.rotation.z = deg_to_rad(-sx * 30)
		for t in range(3):
			var tent := Prim.capsule_m(body_root, 0.09, 0.85,
				Vector3(sx * (0.55 + t * 0.14), 0.62 - t * 0.08, -0.18 + t * 0.2),
				hide_light)
			tent.rotation.z = deg_to_rad(sx * (28 + t * 12))
			Prim.sphere(body_root, 0.07,
				Vector3(sx * (0.85 + t * 0.2), 0.34 - t * 0.05, -0.18 + t * 0.2),
				Color(0.85, 0.5, 1), 1.4)
	for spec in [[Vector3(0, 1.98, -0.3), 0.55], [Vector3(-0.32, 1.8, -0.42), 0.4],
			[Vector3(0.32, 1.8, -0.42), 0.4]]:
		var shard := Prim.cone_m(body_root, 0.13, spec[1], spec[0],
			Prim.gloss_mat(Color(0.85, 0.45, 1), 0.15, 0.0, 1.3, 0.95))
		shard.rotation.x = deg_to_rad(-22)
	Prim.ambient_particles(body_root, "MotasDevorador", Vector3(0, 1.2, 0),
		Vector3(0.85, 0.9, 0.85), Color(0.88, 0.6, 1, 0.92),
		16, 1.8, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 0.8, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.58, 1.9, Vector3(0, 1.05, 0))

## Cultista Umbral original: manto violeta com capuz, mascara de
## obsidiana, cajado com cristal e grimorio — teleporta e amaldicoa.
func _build_umbral_cultist(color: Color) -> void:
	var robe := Prim.gloss_mat(color.darkened(0.18), 0.32, 0.0, 0.6, 0.94)
	var robe_dark := Prim.gloss_mat(color.darkened(0.42), 0.32, 0.0, 0.45, 0.96)
	var body := Prim.cone_m(body_root, 0.62, 1.85, Vector3(0, 1.08, 0), robe)
	body.scale.z = 0.9
	var tail := Prim.cone_m(body_root, 0.36, 0.9, Vector3(0, 0.34, -0.05),
		robe_dark)
	tail.rotation.x = deg_to_rad(180)
	Prim.torus_m(body_root, 0.3, 0.42, Vector3(0, 1.28, 0),
		Prim.gloss_mat(Color(0.95, 0.79, 0.34), 0.28, 0.65, 0.6)) \
		.rotation.x = deg_to_rad(90)
	Prim.sphere(body_root, 0.35, Vector3(0, 2.02, 0.06),
		Color(0.92, 0.88, 0.98), 0.35)
	# Mascara de obsidiana com olho do abismo.
	var mask := Prim.sphere_m(body_root, 0.3, Vector3(0, 2.04, 0.2),
		Prim.gloss_mat(Color(0.2, 0.14, 0.38), 0.22, 0.3, 0.7))
	mask.scale = Vector3(0.85, 1.05, 0.55)
	Prim.sphere(body_root, 0.11, Vector3(0, 2.08, 0.4),
		Color(0.9, 0.55, 1), 1.8).scale = Vector3(1.3, 0.8, 0.4)
	var hood := Prim.cone_m(body_root, 0.52, 1.05, Vector3(0, 2.62, -0.06),
		Prim.tex_mat("cloth", color.darkened(0.3), Vector2(2, 1.6)))
	hood.rotation.z = deg_to_rad(-10)
	Prim.torus_m(body_root, 0.42, 0.58, Vector3(0, 2.24, 0),
		Prim.tex_mat("cloth", color, Vector2(3, 0.7))) \
		.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		var arm := Prim.capsule_m(body_root, 0.14, 0.9,
			Vector3(sx * 0.54, 1.42, 0.18), robe)
		arm.rotation.z = deg_to_rad(sx * 30)
		Prim.sphere(body_root, 0.12, Vector3(sx * 0.76, 1.05, 0.36),
			Color(0.92, 0.88, 0.98), 0.7)
	Prim.cylinder_m(body_root, 0.04, 0.055, 2.3, Vector3(0.82, 1.45, 0.36),
		Prim.tex_mat("bark", Color(0.3, 0.24, 0.46), Vector2(1, 2.2)))
	Prim.cone_m(body_root, 0.2, 0.72, Vector3(0.82, 2.85, 0.36),
		Prim.gloss_mat(Color(0.85, 0.45, 1), 0.15, 0.0, 1.6, 0.95))
	Prim.sphere(body_root, 0.11, Vector3(0.82, 3.28, 0.36),
		Color(0.95, 0.7, 1), 1.7)
	Prim.box_m(body_root, Vector3(0.55, 0.72, 0.14), Vector3(-0.82, 1.72, 0.4),
		Prim.tex_mat("leather", Color(0.34, 0.24, 0.6), Vector2(1.4, 1.6))) \
		.rotation.y = deg_to_rad(24)
	Prim.sphere(body_root, 0.1, Vector3(-0.86, 1.8, 0.5),
		Color(0.9, 0.6, 1), 1.5)
	Prim.sphere_m(body_root, 0.18, Vector3(0, 1.58, 0.48),
		Prim.gloss_mat(Color(0.85, 0.45, 1), 0.14, 0.0, 1.8))
	Prim.ambient_particles(body_root, "RunasCultista", Vector3(0, 1.6, 0),
		Vector3(0.7, 1.0, 0.7), Color(0.9, 0.62, 1, 0.92),
		18, 1.9, Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.055)
	Prim.soft_disc(body_root, 0.65, Vector3(0, 0.03, 0), 0.22)
	Prim.collision_capsule(self, 0.5, 2.1, Vector3(0, 1.1, 0))

## Besta Abissal original: quadrupede de obsidiana com espinhos de
## cristal, chifres, asas curtas e garras — telegrafa o golpe pesado.
func _build_abyss_beast(color: Color) -> void:
	var hide := Prim.tex_mat("stone", color.lightened(0.32), Vector2(1.8, 1.8))
	var hide_dark := Prim.tex_mat("rock", color.lightened(0.12), Vector2(1.8, 1.8))
	var body := Prim.sphere_m(body_root, 0.68, Vector3(0, 0.95, -0.1), hide)
	body.scale = Vector3(0.95, 0.9, 1.35)
	var chest := Prim.sphere_m(body_root, 0.5, Vector3(0, 0.92, 0.55), hide_dark)
	chest.scale = Vector3(0.95, 1.0, 0.8)
	Prim.sphere_m(body_root, 0.44, Vector3(0, 1.42, 0.95), hide)
	Prim.box_m(body_root, Vector3(0.52, 0.34, 0.55), Vector3(0, 1.24, 1.32),
		hide_dark)
	for tx in [-0.16, -0.05, 0.05, 0.16]:
		Prim.cone(body_root, 0.045, 0.22, Vector3(tx, 1.06, 1.55),
			Color(0.96, 0.94, 1)).rotation.x = deg_to_rad(180)
	for sx in [-1.0, 1.0]:
		var horn := Prim.cone_m(body_root, 0.13, 0.78,
			Vector3(sx * 0.36, 1.92, 0.82), hide_dark)
		horn.rotation.z = deg_to_rad(-sx * 32)
		horn.rotation.x = deg_to_rad(-18)
		Prim.sphere(body_root, 0.09, Vector3(sx * 0.18, 1.5, 1.32),
			Color(0.9, 0.55, 1), 1.8)
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.52, 1.35, -0.35)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var membrane := Prim.sphere_m(wing, 0.58 - i * 0.09,
				Vector3(sx * (0.62 + i * 0.38), 0.2 - i * 0.22,
					-0.1 - i * 0.14), hide if i % 2 == 0 else hide_dark)
			membrane.scale = Vector3(1.3, 0.34, 0.6)
			membrane.rotation.z = deg_to_rad(-sx * (16 + i * 13))
		Prim.sphere(wing, 0.1, Vector3(sx * 1.7, -0.36, -0.42),
			Color(0.9, 0.6, 1), 1.5)
		for lz in [0.62, -0.72]:
			var leg := Prim.capsule_m(body_root, 0.17, 0.95,
				Vector3(sx * 0.46, 0.48, lz), hide_dark)
			leg.rotation.x = deg_to_rad(6 if lz > 0 else -6)
			for cx in [-0.1, 0.0, 0.1]:
				Prim.cone_m(body_root, 0.04, 0.26,
					Vector3(sx * 0.46 + cx, 0.1, lz + 0.24), hide) \
					.rotation.x = deg_to_rad(96)
	var tail := Prim.capsule_m(body_root, 0.13, 1.15, Vector3(0, 1.05, -1.25),
		hide_dark)
	tail.rotation.x = deg_to_rad(58)
	Prim.cone_m(body_root, 0.16, 0.5, Vector3(0, 1.5, -1.72),
		Prim.gloss_mat(Color(0.85, 0.45, 1), 0.15, 0.0, 1.4, 0.95)) \
		.rotation.x = deg_to_rad(-38)
	for spec in [[Vector3(0, 1.66, 0.35), 0.6], [Vector3(0, 1.72, -0.15), 0.7],
			[Vector3(0, 1.62, -0.65), 0.55], [Vector3(-0.3, 1.5, -0.4), 0.42],
			[Vector3(0.3, 1.5, -0.4), 0.42]]:
		var shard := Prim.cone_m(body_root, 0.14, spec[1], spec[0],
			Prim.gloss_mat(Color(0.85, 0.45, 1), 0.15, 0.0, 1.35, 0.95))
		shard.rotation.x = deg_to_rad(-20)
	Prim.sphere_m(body_root, 0.2, Vector3(0, 0.98, 0.92),
		Prim.gloss_mat(Color(0.9, 0.5, 1), 0.14, 0.0, 1.8))
	Prim.ambient_particles(body_root, "MotasBesta", Vector3(0, 1.1, 0),
		Vector3(0.9, 0.85, 1.1), Color(0.9, 0.62, 1, 0.9),
		15, 1.8, Vector3(0.35, 0.35, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 1.0, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.66, 2.0, Vector3(0, 0.95, 0))

## Senhor Abissal original (elite): figura alta de manto e armadura
## de obsidiana, coroa de chifres, asas do vazio, olho no peito e
## lamina violeta — flutua sobre a arena.
func _build_abyss_lord(color: Color) -> void:
	var armor := Prim.gloss_mat(color.darkened(0.35), 0.24, 0.45, 0.65, 0.97)
	var armor_light := Prim.gloss_mat(color.lightened(0.1), 0.24, 0.4, 0.8, 0.97)
	var gold := Prim.gloss_mat(Color(0.95, 0.79, 0.34), 0.28, 0.65, 0.6)
	Prim.capsule_m(body_root, 0.5, 1.65, Vector3(0, 1.22, 0), armor)
	var robe := Prim.cone_m(body_root, 0.66, 1.5, Vector3(0, 0.72, -0.04),
		Prim.gloss_mat(Color(0.34, 0.2, 0.68), 0.35, 0.0, 0.6, 0.92))
	robe.scale.z = 0.9
	Prim.box_m(body_root, Vector3(0.86, 0.8, 0.22), Vector3(0, 1.55, 0.42),
		armor_light)
	Prim.torus_m(body_root, 0.32, 0.45, Vector3(0, 1.1, 0), gold) \
		.rotation.x = deg_to_rad(90)
	# Olho do abismo no peito.
	Prim.sphere(body_root, 0.26, Vector3(0, 1.58, 0.56),
		Color(0.9, 0.5, 1), 2.0).scale = Vector3(1.3, 0.85, 0.4)
	Prim.sphere(body_root, 0.11, Vector3(0, 1.58, 0.68),
		Color(0.14, 0.06, 0.28), 0.5).scale = Vector3(0.55, 1.15, 0.35)
	for sx in [-1.0, 1.0]:
		var cape := Prim.box_m(body_root, Vector3(0.56, 1.9, 0.08),
			Vector3(sx * 0.34, 1.2, -0.52),
			Prim.gloss_mat(Color(0.42, 0.26, 0.85), 0.4, 0.0, 0.65, 0.85))
		cape.rotation.x = deg_to_rad(9)
		cape.rotation.z = deg_to_rad(sx * 6)
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.55, 1.85, -0.35)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var membrane := Prim.sphere_m(wing, 0.78 - i * 0.12,
				Vector3(sx * (0.85 + i * 0.5), 0.35 - i * 0.3,
					-0.14 - i * 0.18),
				Prim.gloss_mat(Color(0.38, 0.24, 0.75), 0.35, 0.0, 0.6, 0.9)
					if i % 2 == 0 else armor)
			membrane.scale = Vector3(1.35, 0.36, 0.62)
			membrane.rotation.z = deg_to_rad(-sx * (18 + i * 13))
		Prim.sphere(wing, 0.12, Vector3(sx * 2.3, -0.5, -0.6),
			Color(0.95, 0.65, 1), 1.6)
		Prim.sphere_m(body_root, 0.38, Vector3(sx * 0.66, 1.92, 0), armor_light)
		var spike := Prim.cone_m(body_root, 0.14, 0.66,
			Vector3(sx * 0.72, 2.32, -0.05), armor_light)
		spike.rotation.z = deg_to_rad(-sx * 22)
		var arm := Prim.capsule_m(body_root, 0.18, 1.1,
			Vector3(sx * 0.74, 1.38, 0.16), armor)
		arm.rotation.z = deg_to_rad(sx * 20)
		Prim.sphere(body_root, 0.16, Vector3(sx * 0.9, 0.88, 0.34),
			Color(0.92, 0.88, 0.98), 0.8)
	Prim.sphere(body_root, 0.42, Vector3(0, 2.32, 0.02),
		Color(0.93, 0.89, 0.99), 0.35)
	Prim.box(body_root, Vector3(0.56, 0.12, 0.08), Vector3(0, 2.34, 0.42),
		Color(0.9, 0.55, 1), 1.9)
	# Coroa de chifres de obsidiana com cristal central.
	Prim.cylinder_m(body_root, 0.46, 0.52, 0.3, Vector3(0, 2.72, 0), gold)
	for i in range(5):
		var ang := -1.15 + i * 0.58
		var spike_h := 0.95 if i == 2 else 0.68
		var horn := Prim.cone_m(body_root, 0.12, spike_h,
			Vector3(sin(ang) * 0.46, 2.9 + spike_h / 2.0, cos(ang) * 0.12),
			armor_light)
		horn.rotation.z = deg_to_rad(-sin(ang) * 26)
	Prim.sphere(body_root, 0.17, Vector3(0, 2.76, 0.5),
		Color(0.9, 0.5, 1), 1.9)
	var blade := Prim.box_m(body_root, Vector3(0.13, 1.75, 0.05),
		Vector3(1.05, 1.7, 0.46),
		Prim.gloss_mat(Color(0.85, 0.55, 1), 0.16, 0.3, 1.6, 0.96))
	blade.rotation.z = deg_to_rad(-24)
	Prim.box_m(body_root, Vector3(0.6, 0.11, 0.11), Vector3(0.88, 0.95, 0.46),
		gold).rotation.z = deg_to_rad(-24)
	Prim.cylinder_m(body_root, 0.05, 0.05, 0.44, Vector3(0.79, 0.72, 0.46),
		Prim.tex_mat("leather", Color(0.32, 0.24, 0.5), Vector2(1, 1))) \
		.rotation.z = deg_to_rad(-24)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.4, 1.3)
	light.light_color = Color(0.85, 0.55, 1)
	light.omni_range = 14.0
	light.light_energy = 1.2
	body_root.add_child(light)
	Prim.ambient_particles(body_root, "MotasSenhorAbissal", Vector3(0, 1.6, 0),
		Vector3(0.95, 1.1, 0.95), Color(0.92, 0.64, 1, 0.94),
		26, 1.9, Vector3(0.3, 0.55, 0), Vector3.ZERO, 0.06)
	Prim.soft_disc(body_root, 1.0, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.74, 2.9, Vector3(0, 1.4, 0))

## Sentinela Celestial original: armadura branca e dourada, asas,
## escudo com sol e lanca de luz — telegrafa o golpe pesado.
func _build_celestial_sentinel(color: Color) -> void:
	var armor := Prim.gloss_mat(Color(0.97, 0.94, 0.9), 0.24, 0.35, 0.5, 0.97)
	var gold := Prim.gloss_mat(Color(0.95, 0.78, 0.34), 0.26, 0.65, 0.65)
	Prim.capsule_m(body_root, 0.48, 1.55, Vector3(0, 1.18, 0), armor)
	var skirt := Prim.cylinder_m(body_root, 0.4, 0.62, 0.75,
		Vector3(0, 0.62, 0),
		Prim.tex_mat("cloth", Color(0.98, 0.72, 0.62), Vector2(2, 1.2)))
	skirt.scale.z = 0.9
	Prim.box_m(body_root, Vector3(0.82, 0.78, 0.2), Vector3(0, 1.52, 0.4),
		gold)
	Prim.sphere(body_root, 0.2, Vector3(0, 1.55, 0.53),
		Color(1, 0.88, 0.5), 1.8)
	Prim.torus_m(body_root, 0.3, 0.42, Vector3(0, 1.08, 0), gold) \
		.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.5, 1.8, -0.32)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var feather := Prim.sphere_m(wing, 0.62 - i * 0.1,
				Vector3(sx * (0.68 + i * 0.42), 0.28 - i * 0.24,
					-0.1 - i * 0.12),
				Prim.gloss_mat(Color(0.98, 0.96, 0.94), 0.35, 0.0, 0.55, 0.96)
					if i % 2 == 0 else gold)
			feather.scale = Vector3(1.3, 0.34, 0.58)
			feather.rotation.z = deg_to_rad(-sx * (18 + i * 13))
		Prim.sphere_m(body_root, 0.34, Vector3(sx * 0.62, 1.86, 0), gold)
		var arm := Prim.capsule_m(body_root, 0.16, 1.0,
			Vector3(sx * 0.7, 1.34, 0.14), armor)
		arm.rotation.z = deg_to_rad(sx * 20)
		Prim.sphere(body_root, 0.14, Vector3(sx * 0.86, 0.86, 0.3),
			Color(0.98, 0.9, 0.82), 0.6)
	Prim.sphere(body_root, 0.4, Vector3(0, 2.28, 0.02),
		Color(0.99, 0.92, 0.85), 0.45)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.07, Vector3(sx * 0.13, 2.3, 0.37),
			Color(0.95, 0.68, 0.25), 1.7)
		var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.24, 2.16, 0.3),
			Color(1, 0.68, 0.72), 0.4, 0.65)
		blush.scale = Vector3(1.1, 0.55, 0.4)
	var helm := Prim.cone_m(body_root, 0.46, 0.95, Vector3(0, 2.78, -0.04),
		gold)
	helm.rotation.z = deg_to_rad(-4)
	Prim.torus(body_root, 0.24, 0.32, Vector3(0, 3.18, 0),
		Color(1, 0.88, 0.5), 1.7).rotation.x = deg_to_rad(90)
	# Escudo com sol nascente (esquerda) e lanca de luz (direita).
	var shield := Prim.cylinder_m(body_root, 0.58, 0.58, 0.14,
		Vector3(-0.98, 1.35, 0.42), gold)
	shield.rotation.x = deg_to_rad(90)
	Prim.sphere(body_root, 0.24, Vector3(-0.98, 1.35, 0.53),
		Color(1, 0.88, 0.5), 1.8).scale = Vector3(1, 1, 0.4)
	Prim.cylinder_m(body_root, 0.04, 0.05, 2.5, Vector3(0.98, 1.55, 0.36),
		Prim.tex_mat("bark", Color(0.62, 0.5, 0.58), Vector2(1, 2.2)))
	Prim.cone_m(body_root, 0.16, 0.78, Vector3(0.98, 3.1, 0.36),
		Prim.gloss_mat(Color(1, 0.9, 0.55), 0.15, 0.3, 1.8, 0.96))
	Prim.ambient_particles(body_root, "EstrelasSentinela",
		Vector3(0, 1.6, 0), Vector3(0.85, 1.0, 0.85),
		Color(1, 0.88, 0.55, 0.92), 16, 1.8,
		Vector3(0.25, 0.55, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 0.95, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.62, 2.5, Vector3(0, 1.25, 0))

## Querubim Guardiao original: chibi de asas grandes, halo e arco
## de luz — voa e mergulha sobre o jogador.
func _build_cherub(color: Color) -> void:
	var robe := Prim.tex_mat("cloth", Color(0.99, 0.94, 0.9), Vector2(2, 1.6))
	var gold := Prim.gloss_mat(Color(0.95, 0.78, 0.34), 0.26, 0.65, 0.6)
	Prim.capsule_m(body_root, 0.42, 1.15, Vector3(0, 1.0, 0), robe)
	var skirt := Prim.cylinder_m(body_root, 0.36, 0.56, 0.6,
		Vector3(0, 0.55, 0),
		Prim.tex_mat("cloth", Color(1, 0.78, 0.82), Vector2(2, 1.2)))
	skirt.scale.z = 0.9
	Prim.torus_m(body_root, 0.28, 0.4, Vector3(0, 1.12, 0), gold) \
		.rotation.x = deg_to_rad(90)
	Prim.sphere(body_root, 0.22, Vector3(0, 1.42, 0.42),
		Color(1, 0.85, 0.5), 1.7).scale = Vector3(1, 1, 0.45)
	for sx in [-1.0, 1.0]:
		var wing := Node3D.new()
		wing.position = Vector3(sx * 0.42, 1.55, -0.3)
		body_root.add_child(wing)
		_wings.append([wing, sx])
		for i in range(3):
			var feather := Prim.sphere_m(wing, 0.66 - i * 0.11,
				Vector3(sx * (0.72 + i * 0.44), 0.3 - i * 0.26,
					-0.1 - i * 0.12),
				Prim.gloss_mat(Color(0.99, 0.97, 0.95), 0.35, 0.0, 0.6, 0.96)
					if i % 2 == 0 else
					Prim.gloss_mat(Color(1, 0.84, 0.88), 0.35, 0.0, 0.55, 0.96))
			feather.scale = Vector3(1.3, 0.34, 0.58)
			feather.rotation.z = deg_to_rad(-sx * (18 + i * 13))
		var arm := Prim.capsule_m(body_root, 0.13, 0.8,
			Vector3(sx * 0.52, 1.22, 0.16), robe)
		arm.rotation.z = deg_to_rad(sx * 28)
		Prim.sphere(body_root, 0.12, Vector3(sx * 0.68, 0.88, 0.32),
			Color(0.99, 0.92, 0.85), 0.6)
	Prim.sphere(body_root, 0.42, Vector3(0, 1.98, 0.04),
		Color(0.99, 0.92, 0.85), 0.45)
	var hair := Prim.sphere(body_root, 0.45, Vector3(0, 2.14, -0.06),
		Color(0.98, 0.8, 0.42))
	hair.scale = Vector3(1, 0.82, 1)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.14, 2.0, 0.4),
			Color(0.45, 0.62, 0.95), 1.2)
		Prim.sphere(body_root, 0.028, Vector3(sx * 0.12, 2.05, 0.46),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(body_root, 0.085, Vector3(sx * 0.26, 1.86, 0.33),
			Color(1, 0.62, 0.7), 0.45, 0.7)
		blush.scale = Vector3(1.1, 0.55, 0.4)
	Prim.torus(body_root, 0.26, 0.35, Vector3(0, 2.62, 0),
		Color(1, 0.88, 0.5), 1.8).rotation.x = deg_to_rad(90)
	# Arco de luz e flecha dourada.
	var bow := Prim.torus_m(body_root, 0.52, 0.62, Vector3(0.78, 1.35, 0.4),
		gold)
	bow.scale = Vector3(0.45, 1, 0.3)
	bow.rotation.y = deg_to_rad(24)
	Prim.cylinder_m(body_root, 0.025, 0.025, 0.95, Vector3(0.82, 1.35, 0.52),
		Prim.gloss_mat(Color(1, 0.92, 0.6), 0.2, 0.0, 1.4)).rotation.x = deg_to_rad(90)
	Prim.cone_m(body_root, 0.07, 0.24, Vector3(0.82, 1.35, 1.05),
		Prim.gloss_mat(Color(1, 0.85, 0.45), 0.2, 0.0, 1.6)).rotation.x = deg_to_rad(90)
	Prim.ambient_particles(body_root, "EstrelasQuerubim",
		Vector3(0, 1.5, 0), Vector3(0.8, 0.95, 0.8),
		Color(1, 0.85, 0.72, 0.92), 16, 1.8,
		Vector3(0.25, 0.55, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 0.85, Vector3(0, 0.03, 0), 0.22)
	Prim.collision_capsule(self, 0.55, 2.2, Vector3(0, 1.1, 0))

## Estrela Viva original: nucleo radiante com pontas de estrela,
## aneis orbitais e rostinho — teleporta e lanca luz a distancia.
func _build_living_star(color: Color) -> void:
	var core_mat := Prim.gloss_mat(Color(1, 0.88, 0.48), 0.16, 0.0, 1.5, 0.97)
	var ray_mat := Prim.gloss_mat(Color(1, 0.78, 0.42), 0.2, 0.2, 1.3, 0.96)
	var core := Prim.sphere_m(body_root, 0.62, Vector3(0, 1.35, 0), core_mat)
	core.scale = Vector3(1, 1.05, 0.92)
	Prim.sphere(body_root, 0.34, Vector3(0, 1.4, 0.34),
		Color(1, 0.97, 0.88), 1.7, 0.95)
	for i in range(8):
		var ang := TAU * float(i) / 8.0
		var ray := Prim.cone_m(body_root, 0.17, 0.85,
			Vector3(sin(ang) * 0.82, 1.35 + cos(ang) * 0.82, -0.05), ray_mat)
		ray.rotation.z = deg_to_rad(-sin(ang) * 90.0)
		ray.rotation.x = deg_to_rad(cos(ang) * 12.0)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.075, Vector3(sx * 0.16, 1.44, 0.6),
			Color(0.72, 0.45, 0.12), 1.0)
		Prim.sphere(body_root, 0.028, Vector3(sx * 0.14, 1.49, 0.66),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(body_root, 0.08, Vector3(sx * 0.32, 1.28, 0.5),
			Color(1, 0.62, 0.62), 0.5, 0.7)
		blush.scale = Vector3(1.1, 0.55, 0.4)
		var arm := Prim.capsule_m(body_root, 0.1, 0.62,
			Vector3(sx * 0.68, 1.18, 0.2), ray_mat)
		arm.rotation.z = deg_to_rad(sx * 42)
	var orbit := Prim.torus_m(body_root, 0.92, 1.04, Vector3(0, 1.35, 0),
		Prim.gloss_mat(Color(1, 0.85, 0.5), 0.25, 0.5, 1.1, 0.9))
	orbit.rotation.x = deg_to_rad(72)
	orbit.scale = Vector3(1, 1, 0.5)
	for i in range(4):
		var ang := TAU * float(i) / 4.0 + 0.4
		Prim.sphere(body_root, 0.11,
			Vector3(sin(ang) * 1.0, 1.35 + cos(ang) * 0.42, cos(ang) * 0.55),
			Color(1, 0.9, 0.55), 1.8)
	var tail := Prim.cone_m(body_root, 0.34, 0.95, Vector3(0, 0.52, -0.05),
		Prim.gloss_mat(Color(1, 0.82, 0.5), 0.2, 0.0, 1.1, 0.8))
	tail.rotation.x = deg_to_rad(180)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 1.6, 0.8)
	light.light_color = Color(1, 0.85, 0.52)
	light.omni_range = 9.0
	light.light_energy = 1.0
	body_root.add_child(light)
	Prim.ambient_particles(body_root, "EstrelasViva",
		Vector3(0, 1.4, 0), Vector3(0.85, 0.9, 0.85),
		Color(1, 0.88, 0.55, 0.95), 20, 1.7,
		Vector3(0.3, 0.5, 0), Vector3.ZERO, 0.05)
	Prim.soft_disc(body_root, 0.8, Vector3(0, 0.03, 0), 0.24)
	Prim.collision_capsule(self, 0.58, 2.0, Vector3(0, 1.15, 0))

## Supremo Guardiao do Trono original (elite final): serafim-rei de
## seis asas, coroa do amanhecer, espadao de luz e nucleo radiante —
## paira sobre a arena do trono.
func _build_throne_supreme(color: Color) -> void:
	var armor := Prim.gloss_mat(Color(0.97, 0.94, 0.9), 0.22, 0.4, 0.55, 0.97)
	var gold := Prim.gloss_mat(Color(0.95, 0.78, 0.34), 0.24, 0.7, 0.7)
	Prim.capsule_m(body_root, 0.52, 1.7, Vector3(0, 1.26, 0), armor)
	var robe := Prim.cone_m(body_root, 0.72, 1.6, Vector3(0, 0.76, -0.04),
		Prim.tex_mat("cloth", Color(0.98, 0.72, 0.62), Vector2(2, 1.4)))
	robe.scale.z = 0.9
	Prim.box_m(body_root, Vector3(0.92, 0.86, 0.22), Vector3(0, 1.62, 0.44),
		gold)
	Prim.sphere(body_root, 0.27, Vector3(0, 1.66, 0.58),
		Color(1, 0.9, 0.55), 2.1).scale = Vector3(1, 1, 0.45)
	Prim.torus_m(body_root, 0.34, 0.48, Vector3(0, 1.14, 0), gold) \
		.rotation.x = deg_to_rad(90)
	for sx in [-1.0, 1.0]:
		var cape := Prim.box_m(body_root, Vector3(0.58, 2.0, 0.08),
			Vector3(sx * 0.36, 1.24, -0.54),
			Prim.tex_mat("cloth", Color(0.98, 0.8, 0.66), Vector2(1.6, 2)))
		cape.rotation.x = deg_to_rad(9)
		cape.rotation.z = deg_to_rad(sx * 6)
		# Tres pares de asas (seis no total).
		for pair in range(3):
			var wing := Node3D.new()
			wing.position = Vector3(sx * 0.55, 2.0 - pair * 0.42, -0.36)
			body_root.add_child(wing)
			_wings.append([wing, sx])
			for i in range(3):
				var feather := Prim.sphere_m(wing, 0.8 - i * 0.13,
					Vector3(sx * (0.88 + i * 0.52), 0.36 - i * 0.3,
						-0.14 - i * 0.18),
					Prim.gloss_mat(Color(0.99, 0.97, 0.94), 0.32, 0.0, 0.6, 0.96)
						if (i + pair) % 2 == 0 else gold)
				feather.scale = Vector3(1.35, 0.34, 0.6)
				feather.rotation.z = deg_to_rad(-sx * (18 + i * 13))
		Prim.sphere_m(body_root, 0.4, Vector3(sx * 0.7, 2.0, 0), gold)
		var arm := Prim.capsule_m(body_root, 0.19, 1.15,
			Vector3(sx * 0.78, 1.42, 0.16), armor)
		arm.rotation.z = deg_to_rad(sx * 20)
		Prim.sphere(body_root, 0.17, Vector3(sx * 0.95, 0.9, 0.34),
			Color(0.99, 0.92, 0.85), 0.7)
	Prim.sphere(body_root, 0.44, Vector3(0, 2.42, 0.02),
		Color(0.99, 0.92, 0.85), 0.5)
	for sx in [-1.0, 1.0]:
		Prim.sphere(body_root, 0.08, Vector3(sx * 0.15, 2.44, 0.4),
			Color(0.95, 0.68, 0.25), 1.9)
	var hair := Prim.sphere(body_root, 0.47, Vector3(0, 2.58, -0.08),
		Color(0.98, 0.85, 0.55))
	hair.scale = Vector3(1, 0.8, 1)
	# Coroa do amanhecer com gemas do ceu.
	Prim.cylinder_m(body_root, 0.48, 0.54, 0.32, Vector3(0, 2.86, 0), gold)
	for i in range(7):
		var ang := -1.2 + i * 0.4
		var spike_h := 1.0 if i == 3 else 0.72
		var spike := Prim.cone_m(body_root, 0.11, spike_h,
			Vector3(sin(ang) * 0.48, 3.02 + spike_h / 2.0, cos(ang) * 0.14),
			gold)
		spike.rotation.z = deg_to_rad(-sin(ang) * 24)
		Prim.sphere(body_root, 0.09,
			Vector3(sin(ang) * 0.52, 3.1 + spike_h, cos(ang) * 0.16),
			Color(1, 0.72, 0.85) if i % 2 else Color(0.72, 0.9, 1), 1.7)
	Prim.torus(body_root, 0.3, 0.4, Vector3(0, 3.55, 0),
		Color(1, 0.9, 0.55), 1.9).rotation.x = deg_to_rad(90)
	# Espadao de luz do amanhecer.
	var blade := Prim.box_m(body_root, Vector3(0.15, 2.0, 0.06),
		Vector3(1.12, 1.85, 0.48),
		Prim.gloss_mat(Color(1, 0.92, 0.6), 0.14, 0.3, 1.9, 0.96))
	blade.rotation.z = deg_to_rad(-24)
	Prim.box_m(body_root, Vector3(0.66, 0.12, 0.12), Vector3(0.94, 0.98, 0.48),
		gold).rotation.z = deg_to_rad(-24)
	Prim.cylinder_m(body_root, 0.055, 0.055, 0.48, Vector3(0.85, 0.74, 0.48),
		Prim.tex_mat("leather", Color(0.62, 0.48, 0.58), Vector2(1, 1))) \
		.rotation.z = deg_to_rad(-24)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.6, 1.4)
	light.light_color = Color(1, 0.87, 0.55)
	light.omni_range = 16.0
	light.light_energy = 1.35
	body_root.add_child(light)
	Prim.ambient_particles(body_root, "EstrelasSupremo",
		Vector3(0, 1.8, 0), Vector3(1.05, 1.2, 1.05),
		Color(1, 0.88, 0.58, 0.95), 30, 1.9,
		Vector3(0.3, 0.6, 0), Vector3.ZERO, 0.06)
	Prim.soft_disc(body_root, 1.05, Vector3(0, 0.03, 0), 0.26)
	Prim.collision_capsule(self, 0.78, 3.1, Vector3(0, 1.5, 0))

func _build_hp_bar() -> void:
	var s := float(data.get("escala", 1.0))
	var y := 1.45 * s + 0.35
	hp_bar_bg = Prim.box(self, Vector3(1.0, 0.11, 0.02), Vector3(0, y, 0), Color(0.15, 0.15, 0.15, 0.85))
	hp_bar = Prim.box(self, Vector3(0.96, 0.08, 0.03), Vector3(0, y, 0), Color(0.9, 0.25, 0.25))
	hp_bar_bg.visible = false
	hp_bar.visible = false

func _physics_process(delta: float) -> void:
	if dead:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			_respawn()
		return
	# Arquipelago Celeste: inimigo que cai da ilha volta ao ninho
	# (sem perder HP nem progresso do jogador).
	if floor_id == 7 and global_position.y < -6.0:
		global_position = home
		velocity = Vector3.ZERO
		state = "idle"
		if game:
			game.spawn_burst(home + Vector3(0, 1.2, 0),
				Color(0.82, 0.95, 1, 0.92), 18, 3.0)
	anim_t += delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	if flash_timer > 0.0:
		flash_timer -= delta
		body_root.scale = Vector3.ONE * float(data.get("escala", 1.0)) * (1.0 + flash_timer * 0.5)
	var player: Node3D = game.player if game and is_instance_valid(game.player) else null
	if player == null or game.player_dead:
		state = "idle"
	var dist := 999.0
	if player:
		dist = global_position.distance_to(player.global_position)
	var aggro := float(data["aggro"])
	if state == "idle" and dist < aggro:
		state = "chase"
	elif state == "chase" and dist > aggro * 1.8:
		state = "idle"
	var speed := float(data["velocidade"]) * _phase_speed_mult()
	if burrowed > 0.0:
		speed *= 1.85  # verme mergulhado desliza rapido sob a areia
	if submerged:
		speed *= 0.5  # crocodilo submerso desliza devagar, so os olhos fora
	var move := Vector3.ZERO
	match state:
		"idle":
			wander_timer -= delta
			if wander_timer <= 0.0:
				wander_timer = randf_range(2.0, 4.5)
				wander_target = home + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))
			var to := wander_target - global_position
			to.y = 0
			if to.length() > 0.6:
				move = to.normalized() * speed * 0.35
		"chase":
			if player:
				var to := player.global_position - global_position
				to.y = 0
				var reach := float(data["alcance"])
				if to.length() > reach:
					move = to.normalized() * speed
					# Escorpiao: circula o jogador antes de picar.
					if str(data["tipo"]) == "escorpiao" \
							and to.length() < 4.4 and attack_cooldown > 0.25:
						var side := Vector3(-to.normalized().z, 0,
							to.normalized().x)
						move = side * speed * 0.82
				elif attack_cooldown <= 0.0 and breath_telegraph <= 0.0 \
						and burrowed <= 0.0 and not submerged:
					attack_cooldown = 0.85 if str(data["tipo"]) == "escorpiao" \
						else [1.3, 1.12, 0.95][boss_phase - 1]
					_lunge()
					var dmg := float(scaled.get("dano", data["dano"])) \
						* _phase_damage_mult()
					game.damage_player(dmg, self)
	if leap_time > 0.0:
		leap_time -= delta
		move = leap_dir * speed * 2.7  # salto do sapo venenoso
	if swoop_time > 0.0:
		swoop_time -= delta
		move = swoop_dir * speed * 2.6  # mergulho da harpia de cinzas
	if breath_telegraph > 0.0 or slam_telegraph > 0.0:
		move = Vector3.ZERO  # plantado enquanto telegrafa sopro/golpe
	if move.length() > 0.01:
		var target_yaw := atan2(move.x, move.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, delta * 8.0)
	velocity.x = move.x
	velocity.z = move.z
	velocity.y = -9.8 if not is_on_floor() else -0.5
	move_and_slide()
	# Especiais do Andar 4: maldicao da mumia (areia magica a
	# distancia) e mergulho do verme (some na areia e emerge perto).
	if player and not game.player_dead and state == "chase":
		if str(data["tipo"]) == "mumia":
			curse_timer -= delta
			if curse_timer <= 0.0 and dist >= 3.5 and dist < 11.5:
				curse_timer = 6.5
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(0.72, 0.55, 1, 0.95), 30, 4.2)
				game.spawn_burst(global_position + Vector3(0, 1.8, 0),
					Color(1, 0.84, 0.5, 0.95), 18, 3.4)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.85, self, true)
		elif str(data["tipo"]) == "verme":
			if burrowed > 0.0:
				burrowed -= delta
				body_root.position.y = -1.55
				if burrowed <= 0.0:
					body_root.position.y = 0.0
					game.spawn_burst(global_position + Vector3(0, 0.7, 0),
						Color(1, 0.82, 0.5, 0.98), 38, 5.0)
					game.shake_camera(0.22)
					if dist < 3.2:
						game.damage_player(
							float(scaled.get("dano", data["dano"])) * 1.25, self)
			else:
				burrow_timer -= delta
				if burrow_timer <= 0.0 and dist > 4.0 and dist < 16.0:
					burrow_timer = 8.0
					burrowed = 2.2
					game.spawn_burst(global_position + Vector3(0, 0.5, 0),
						Color(1, 0.85, 0.55, 0.95), 30, 4.2)
	# Especiais do Andar 5: sapo salta e cospe veneno, espectro
	# teleporta e lanca magia, crocodilo emerge da agua em emboscada.
	if player and not game.player_dead and state == "chase":
		var tipo5 := str(data["tipo"])
		if tipo5 == "sapo":
			leap_timer -= delta
			if leap_timer <= 0.0 and dist >= 3.5 and dist < 9.0 \
					and leap_time <= 0.0:
				leap_timer = 4.5
				leap_time = 0.45
				var to_p := player.global_position - global_position
				to_p.y = 0
				leap_dir = to_p.normalized()
				rotation.y = atan2(leap_dir.x, leap_dir.z)
				game.spawn_burst(global_position + Vector3(0, 0.4, 0),
					Color(0.55, 1, 0.65, 0.9), 16, 3.4)
			spit_timer -= delta
			if spit_timer <= 0.0 and dist >= 4.0 and dist < 11.5:
				spit_timer = 6.0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(0.55, 1, 0.45, 0.95), 26, 4.0)
				game.spawn_burst(global_position + Vector3(0, 1.1, 0),
					Color(0.62, 1, 0.5, 0.95), 14, 3.2)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.8, self, true)
				game.apply_poison(3.5)
		elif tipo5 == "espectro":
			teleport_timer -= delta
			if teleport_timer <= 0.0 and dist >= 4.5 and dist < 17.0:
				teleport_timer = 6.5
				game.spawn_burst(global_position + Vector3(0, 1.2, 0),
					Color(0.72, 0.58, 1, 0.95), 30, 4.2)
				var ang := randf_range(0.0, TAU)
				global_position = player.global_position \
					+ Vector3(sin(ang) * 3.6, 0.2, cos(ang) * 3.6)
				game.spawn_burst(global_position + Vector3(0, 1.2, 0),
					Color(0.8, 0.68, 1, 0.95), 30, 4.2)
			curse_timer -= delta
			if curse_timer <= 0.0 and dist >= 3.5 and dist < 11.5:
				curse_timer = 6.0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(0.72, 0.58, 1, 0.95), 28, 4.2)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.9, self, true)
		elif tipo5 == "crocodilo":
			if submerged and dist < 7.0:
				submerged = false
				body_root.position.y = 0.0
				game.spawn_burst(global_position + Vector3(0, 0.7, 0),
					Color(0.55, 0.95, 0.9, 0.98), 40, 5.2)
				game.shake_camera(0.2)
				game.toast("🐊 Emboscada! O Crocodilo Sombrio emergiu!")
				if dist < 3.6:
					game.damage_player(
						float(scaled.get("dano", data["dano"])) * 1.25, self)
			elif not submerged and dist > 19.0:
				submerged = true
				body_root.position.y = -0.85
	# Especiais do Andar 6: salamandra cospe fogo e deixa poca de
	# lava, golem de obsidiana telegrafa golpe pesado lento, harpia
	# voa e mergulha sobre o jogador.
	if player and not game.player_dead and state == "chase":
		var tipo6 := str(data["tipo"])
		if tipo6 == "salamandra":
			spit_timer -= delta
			if spit_timer <= 0.0 and dist >= 4.0 and dist < 11.5:
				spit_timer = 6.0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(1, 0.62, 0.24, 0.95), 28, 4.2)
				game.spawn_burst(global_position + Vector3(0, 1.0, 0),
					Color(1, 0.78, 0.36, 0.95), 14, 3.2)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.85, self, true)
				game.spawn_lava_pool(player.global_position, 2.2, 5.0)
		elif tipo6 == "golem_obsidiana":
			if slam_telegraph > 0.0:
				slam_telegraph -= delta
				if slam_ring:
					var gpulse := 1.0 + sin(anim_t * 16.0) * 0.05
					slam_ring.scale = Vector3(gpulse, 1.0, gpulse)
				if slam_telegraph <= 0.0:
					_slam_land(player)
			else:
				slam_timer -= delta
				if slam_timer <= 0.0 and dist < 5.5:
					slam_timer = 7.0
					slam_telegraph = 1.05
					slam_ring = Prim.torus(self, 2.9, 3.35,
						Vector3(0, 0.12, 0), Color(1, 0.3, 0.16), 1.25)
					game.toast("⚠ O Golem de Obsidiana ergue os punhos — saia do círculo!")
		elif tipo6 == "harpia":
			swoop_timer -= delta
			if swoop_timer <= 0.0 and dist >= 4.0 and dist < 12.0 \
					and swoop_time <= 0.0:
				swoop_timer = 5.0
				swoop_time = 0.5
				var to_p := player.global_position - global_position
				to_p.y = 0
				swoop_dir = to_p.normalized()
				rotation.y = atan2(swoop_dir.x, swoop_dir.z)
				game.spawn_burst(global_position + Vector3(0, 1.6, 0),
					Color(0.92, 0.86, 0.82, 0.9), 16, 3.4)
	# Especiais do Andar 7: harpia celeste mergulha, golem de nuvem
	# telegrafa o golpe pesado, espirito do vento sopra rajada que
	# causa dano magico leve e empurra o jogador (empurrao curto; a
	# queda da ilha e protegida no main, sem perda de progresso).
	if player and not game.player_dead and state == "chase":
		var tipo7 := str(data["tipo"])
		if tipo7 == "harpia_celeste":
			swoop_timer -= delta
			if swoop_timer <= 0.0 and dist >= 4.0 and dist < 12.0 \
					and swoop_time <= 0.0:
				swoop_timer = 5.0
				swoop_time = 0.5
				var to_p7 := player.global_position - global_position
				to_p7.y = 0
				swoop_dir = to_p7.normalized()
				rotation.y = atan2(swoop_dir.x, swoop_dir.z)
				game.spawn_burst(global_position + Vector3(0, 1.8, 0),
					Color(0.86, 0.95, 1, 0.9), 16, 3.4)
		elif tipo7 == "golem_nuvem":
			if slam_telegraph > 0.0:
				slam_telegraph -= delta
				if slam_ring:
					var npulse := 1.0 + sin(anim_t * 16.0) * 0.05
					slam_ring.scale = Vector3(npulse, 1.0, npulse)
				if slam_telegraph <= 0.0:
					_slam_land(player)
			else:
				slam_timer -= delta
				if slam_timer <= 0.0 and dist < 5.5:
					slam_timer = 7.0
					slam_telegraph = 1.05
					slam_ring = Prim.torus(self, 2.9, 3.35,
						Vector3(0, 0.12, 0), Color(0.55, 0.85, 1), 1.25)
					game.toast("⚠ O Golem de Nuvem ergue os punhos — saia do círculo!")
		elif tipo7 == "espirito_vento":
			spit_timer -= delta
			if spit_timer <= 0.0 and dist >= 4.0 and dist < 11.5:
				spit_timer = 6.0
				var gust_dir := player.global_position - global_position
				gust_dir.y = 0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(0.82, 0.96, 1, 0.95), 26, 4.4)
				game.spawn_burst(global_position + Vector3(0, 1.2, 0),
					Color(0.9, 0.98, 1, 0.95), 14, 3.4)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.8, self, true)
				game.apply_gust(gust_dir.normalized() * 3.2, 0.55)
	# Especiais do Andar 8: cavaleiro espectral investe em linha
	# reta, gargula paira e telegrafa o golpe pesado, mago caido
	# teleporta e amaldicoa a distancia.
	if player and not game.player_dead and state == "chase":
		var tipo8 := str(data["tipo"])
		if tipo8 == "cavaleiro_espectral":
			swoop_timer -= delta
			if swoop_timer <= 0.0 and dist >= 4.0 and dist < 12.5 \
					and swoop_time <= 0.0:
				swoop_timer = 5.0
				swoop_time = 0.5
				var to_p8 := player.global_position - global_position
				to_p8.y = 0
				swoop_dir = to_p8.normalized()
				rotation.y = atan2(swoop_dir.x, swoop_dir.z)
				game.spawn_burst(global_position + Vector3(0, 1.5, 0),
					Color(0.78, 0.92, 1, 0.9), 16, 3.4)
				game.toast("⚔ O Cavaleiro Espectral investe — desvie!")
		elif tipo8 == "gargula":
			if slam_telegraph > 0.0:
				slam_telegraph -= delta
				if slam_ring:
					var gpulse8 := 1.0 + sin(anim_t * 16.0) * 0.05
					slam_ring.scale = Vector3(gpulse8, 1.0, gpulse8)
				if slam_telegraph <= 0.0:
					_slam_land(player)
			else:
				slam_timer -= delta
				if slam_timer <= 0.0 and dist < 5.5:
					slam_timer = 7.0
					slam_telegraph = 1.05
					slam_ring = Prim.torus(self, 2.9, 3.35,
						Vector3(0, 0.12, 0), Color(0.72, 0.58, 1), 1.25)
					game.toast("⚠ A Gárgula ergue as garras — saia do círculo!")
		elif tipo8 == "mago_caido":
			teleport_timer -= delta
			if teleport_timer <= 0.0 and dist >= 4.5 and dist < 17.0:
				teleport_timer = 6.5
				game.spawn_burst(global_position + Vector3(0, 1.4, 0),
					Color(0.82, 0.7, 1, 0.95), 30, 4.2)
				var ang8 := randf_range(0.0, TAU)
				global_position = player.global_position \
					+ Vector3(sin(ang8) * 4.2, 0.2, cos(ang8) * 4.2)
				game.spawn_burst(global_position + Vector3(0, 1.4, 0),
					Color(0.78, 0.9, 1, 0.95), 30, 4.2)
			curse_timer -= delta
			if curse_timer <= 0.0 and dist >= 3.5 and dist < 11.5:
				curse_timer = 6.0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(0.82, 0.7, 1, 0.95), 28, 4.2)
				game.spawn_burst(global_position + Vector3(0, 2.2, 0),
					Color(0.72, 0.58, 1, 0.95), 16, 3.4)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.9, self, true)
	# Especiais do Andar 9: devorador investe de boca aberta,
	# cultista teleporta e amaldicoa, besta telegrafa o golpe pesado.
	if player and not game.player_dead and state == "chase":
		var tipo9 := str(data["tipo"])
		if tipo9 == "devorador_vazio":
			swoop_timer -= delta
			if swoop_timer <= 0.0 and dist >= 4.0 and dist < 12.5 \
					and swoop_time <= 0.0:
				swoop_timer = 5.0
				swoop_time = 0.5
				var to_p9 := player.global_position - global_position
				to_p9.y = 0
				swoop_dir = to_p9.normalized()
				rotation.y = atan2(swoop_dir.x, swoop_dir.z)
				game.spawn_burst(global_position + Vector3(0, 1.4, 0),
					Color(0.88, 0.6, 1, 0.9), 16, 3.4)
				game.toast("🌀 O Devorador do Vazio investe — desvie!")
		elif tipo9 == "besta_abissal":
			if slam_telegraph > 0.0:
				slam_telegraph -= delta
				if slam_ring:
					var bpulse9 := 1.0 + sin(anim_t * 16.0) * 0.05
					slam_ring.scale = Vector3(bpulse9, 1.0, bpulse9)
				if slam_telegraph <= 0.0:
					_slam_land(player)
			else:
				slam_timer -= delta
				if slam_timer <= 0.0 and dist < 5.5:
					slam_timer = 7.0
					slam_telegraph = 1.05
					slam_ring = Prim.torus(self, 2.9, 3.35,
						Vector3(0, 0.12, 0), Color(0.85, 0.45, 1), 1.3)
					game.toast("⚠ A Besta Abissal ergue as garras — saia do círculo!")
		elif tipo9 == "cultista_umbral":
			teleport_timer -= delta
			if teleport_timer <= 0.0 and dist >= 4.5 and dist < 17.0:
				teleport_timer = 6.5
				game.spawn_burst(global_position + Vector3(0, 1.4, 0),
					Color(0.9, 0.6, 1, 0.95), 30, 4.2)
				var ang9 := randf_range(0.0, TAU)
				global_position = player.global_position \
					+ Vector3(sin(ang9) * 4.2, 0.2, cos(ang9) * 4.2)
				game.spawn_burst(global_position + Vector3(0, 1.4, 0),
					Color(0.85, 0.55, 1, 0.95), 30, 4.2)
			curse_timer -= delta
			if curse_timer <= 0.0 and dist >= 3.5 and dist < 11.5:
				curse_timer = 6.0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(0.9, 0.6, 1, 0.95), 28, 4.2)
				game.spawn_burst(global_position + Vector3(0, 2.2, 0),
					Color(0.85, 0.45, 1, 0.95), 16, 3.4)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.9, self, true)

	# Especiais do Andar 10: sentinela telegrafa o golpe pesado,
	# querubim mergulha, estrela viva teleporta e lanca luz.
	if player and not game.player_dead and state == "chase":
		var tipo10 := str(data["tipo"])
		if tipo10 == "sentinela_celestial":
			if slam_telegraph > 0.0:
				slam_telegraph -= delta
				if slam_ring:
					var spulse10 := 1.0 + sin(anim_t * 16.0) * 0.05
					slam_ring.scale = Vector3(spulse10, 1.0, spulse10)
				if slam_telegraph <= 0.0:
					_slam_land(player)
			else:
				slam_timer -= delta
				if slam_timer <= 0.0 and dist < 5.5:
					slam_timer = 7.0
					slam_telegraph = 1.05
					slam_ring = Prim.torus(self, 2.9, 3.35,
						Vector3(0, 0.12, 0), Color(1, 0.8, 0.35), 1.3)
					game.toast("⚠ A Sentinela Celestial ergue a lança — saia do círculo!")
		elif tipo10 == "querubim_guardiao":
			swoop_timer -= delta
			if swoop_timer <= 0.0 and dist >= 4.0 and dist < 12.5 \
					and swoop_time <= 0.0:
				swoop_timer = 5.0
				swoop_time = 0.5
				var to_p10 := player.global_position - global_position
				to_p10.y = 0
				swoop_dir = to_p10.normalized()
				rotation.y = atan2(swoop_dir.x, swoop_dir.z)
				game.spawn_burst(global_position + Vector3(0, 1.8, 0),
					Color(1, 0.85, 0.72, 0.9), 16, 3.4)
				game.toast("🪽 O Querubim Guardião mergulha — desvie!")
		elif tipo10 == "estrela_viva":
			teleport_timer -= delta
			if teleport_timer <= 0.0 and dist >= 4.5 and dist < 17.0:
				teleport_timer = 6.5
				game.spawn_burst(global_position + Vector3(0, 1.5, 0),
					Color(1, 0.88, 0.55, 0.95), 30, 4.2)
				var ang10 := randf_range(0.0, TAU)
				global_position = player.global_position \
					+ Vector3(sin(ang10) * 4.2, 0.2, cos(ang10) * 4.2)
				game.spawn_burst(global_position + Vector3(0, 1.5, 0),
					Color(1, 0.92, 0.62, 0.95), 30, 4.2)
			curse_timer -= delta
			if curse_timer <= 0.0 and dist >= 3.5 and dist < 11.5:
				curse_timer = 6.0
				game.spawn_burst(player.global_position + Vector3(0, 1.3, 0),
					Color(1, 0.88, 0.52, 0.95), 28, 4.2)
				game.spawn_burst(global_position + Vector3(0, 2.0, 0),
					Color(1, 0.92, 0.62, 0.95), 16, 3.4)
				game.damage_player(float(scaled.get("dano", data["dano"]))
					* 0.9, self, true)
	# Chefe elite: golpe no chao telegrafado (circulo vermelho, depois
	# dano em area se o jogador ficar dentro). Fases: elites comuns
	# enfurecem a 50%; o Guardiao de Drakmor tem 3 fases (65%/30%) e
	# sopro gelado telegrafado em cone (v0.10.0).
	if bool(data.get("elite", false)) and player and not game.player_dead:
		var dragon := str(data.get("tipo", "")) in \
			["guardiao_drakmor", "guardiao_sahr", "guardia_pantano",
				"guardiao_ignis", "guardiao_celeste", "rei_esquecido", "senhor_abissal",
				"supremo_guardiao_trono"]
		if dragon and boss_phase == 1 and hp <= max_hp * 0.65:
			boss_phase = 2
			game.on_boss_phase(self, boss_phase)
		elif dragon and boss_phase == 2 and hp <= max_hp * 0.3:
			boss_phase = 3
			game.on_boss_phase(self, boss_phase)
		elif not dragon and boss_phase == 1 and hp <= max_hp * 0.5:
			boss_phase = 2
			game.on_boss_phase(self, boss_phase)
		slam_timer -= delta
		if slam_telegraph > 0.0:
			slam_telegraph -= delta
			if slam_ring:
				var pulse := 1.0 + sin(anim_t * 18.0) * 0.05
				slam_ring.scale = Vector3(pulse, 1.0, pulse)
			if slam_telegraph <= 0.0:
				_slam_land(player)
		elif slam_timer <= 0.0 and dist < 7.5 and breath_telegraph <= 0.0:
			slam_timer = [6.5, 5.2, 4.2][boss_phase - 1]
			slam_telegraph = 0.95
			slam_ring = Prim.torus(self, 3.1, 3.55, Vector3(0, 0.12, 0),
				Color(1, 0.22, 0.18), 1.2)
			game.toast("⚠ %s prepara um golpe no chão — saia do círculo!" % str(data["nome"]))
		# Sopro gelado (so quem tem "sopro" nos dados): cone telegrafado.
		if bool(data.get("sopro", false)):
			breath_timer -= delta
			if breath_telegraph > 0.0:
				breath_telegraph -= delta
				if breath_marker:
					var bpulse := 1.0 + sin(anim_t * 16.0) * 0.04
					breath_marker.scale = Vector3(bpulse, 1.0, 1.0)
				if breath_telegraph <= 0.0:
					_breath_land(player)
			elif breath_timer <= 0.0 and dist >= 3.5 and dist < 12.5 \
					and slam_telegraph <= 0.0:
				breath_timer = [9.0, 7.0, 5.5][boss_phase - 1]
				breath_telegraph = 1.1
				var to_player := player.global_position - global_position
				to_player.y = 0
				breath_dir = to_player.normalized()
				rotation.y = atan2(breath_dir.x, breath_dir.z)
				var sand := str(data.get("tipo", "")) == "guardiao_sahr"
				var swamp := str(data.get("tipo", "")) == "guardia_pantano"
				var lava := str(data.get("tipo", "")) == "guardiao_ignis"
				var wind := str(data.get("tipo", "")) == "guardiao_celeste"
				var spectral := str(data.get("tipo", "")) in ["rei_esquecido", "senhor_abissal"]
				var radiant := str(data.get("tipo", "")) == "supremo_guardiao_trono"
				breath_marker = Prim.box(self, Vector3(4.6, 0.08, 11.0),
					breath_dir * 5.5 + Vector3(0, 0.14, 0),
					Color(1, 0.42, 0.16) if lava else
					Color(0.55, 1, 0.42) if swamp else
					Color(1, 0.85, 0.45) if radiant else
					Color(0.72, 0.62, 1) if spectral else
					Color(0.72, 0.92, 1) if wind else
					Color(1, 0.72, 0.32) if sand else Color(0.45, 0.85, 1),
					1.1, 0.42)
				breath_marker.rotation.y = atan2(breath_dir.x, breath_dir.z)
				game.toast("⚠ %s %s — saia do cone!" % [str(data["nome"]),
					"inspira fundo, sopro de fogo vindo" if lava else
					"ergue o espadão, sopro radiante vindo" if radiant else "abre o olho do abismo, sopro do vazio vindo" if str(data.get("tipo", "")) == "senhor_abissal" else "ergue a espada, sopro espectral vindo" if spectral else
					"abre as seis asas, sopro de vento vindo" if wind else
					"prepara o cone tóxico" if swamp else
					"invoca a tempestade de areia" if sand
					else "inspira fundo, sopro gelado vindo"])
	# Guardia do Pantano / Guardiao de Ignis: poca telegrafada sob o
	# jogador (circulo pulsante, depois a poca fica alguns segundos).
	if str(data.get("tipo", "")) in ["guardia_pantano", "guardiao_ignis",
			"guardiao_celeste", "rei_esquecido", "senhor_abissal",
			"supremo_guardiao_trono"] \
			and player and not game.player_dead and state == "chase":
		var lava_pool := str(data.get("tipo", "")) == "guardiao_ignis"
		var wind_pool := str(data.get("tipo", "")) == "guardiao_celeste"
		var ghost_pool := str(data.get("tipo", "")) == "rei_esquecido"
		var void_pool := str(data.get("tipo", "")) == "senhor_abissal"
		var radiant_pool := str(data.get("tipo", "")) == "supremo_guardiao_trono"
		pool_timer -= delta
		if pool_telegraph > 0.0:
			pool_telegraph -= delta
			if pool_marker and is_instance_valid(pool_marker):
				var ppulse := 1.0 + sin(anim_t * 16.0) * 0.05
				pool_marker.scale = Vector3(ppulse, 1.0, ppulse)
			if pool_telegraph <= 0.0:
				if pool_marker and is_instance_valid(pool_marker):
					pool_marker.queue_free()
				pool_marker = null
				if lava_pool:
					game.spawn_lava_pool(pool_pos, 3.4, 7.0)
				elif wind_pool:
					game.spawn_wind_pool(pool_pos, 3.4, 7.0)
				elif ghost_pool:
					game.spawn_ghost_pool(pool_pos, 3.4, 7.0)
				elif void_pool:
					game.spawn_void_pool(pool_pos, 3.4, 7.0)
				elif radiant_pool:
					game.spawn_radiant_pool(pool_pos, 3.4, 7.0)
				else:
					game.spawn_poison_pool(pool_pos, 3.4, 7.0)
		elif pool_timer <= 0.0 and dist < 16.0:
			pool_timer = [8.0, 6.5, 5.0][boss_phase - 1]
			pool_telegraph = 1.0
			pool_pos = player.global_position
			pool_pos.y = 0.0
			pool_marker = Node3D.new()
			pool_marker.position = pool_pos + Vector3(0, 0.14, 0)
			game.add_child(pool_marker)
			Prim.cylinder(pool_marker, 3.4, 3.4, 0.08, Vector3.ZERO,
				Color(1, 0.48, 0.16) if lava_pool else
				Color(1, 0.82, 0.42) if radiant_pool else Color(0.62, 0.3, 0.95) if void_pool else Color(0.72, 0.62, 1) if ghost_pool else
				Color(0.72, 0.92, 1) if wind_pool else Color(0.55, 1, 0.42))
			var pring := Prim.torus(pool_marker, 3.15, 3.5,
				Vector3(0, 0.06, 0),
				Color(1, 0.78, 0.24) if lava_pool else
				Color(1, 0.92, 0.58) if radiant_pool else Color(0.92, 0.6, 1) if void_pool else Color(0.88, 0.8, 1) if ghost_pool else
				Color(0.9, 0.97, 1) if wind_pool else Color(0.85, 1, 0.4), 1.2)
			pring.rotation.x = deg_to_rad(90)
			pring.scale = Vector3(1, 1, 0.24)
			game.toast("🔥 O Guardião marca uma poça de lava — saia do círculo!"
				if lava_pool else
				"💨 O Guardião Celeste marca um redemoinho — saia do círculo!"
				if wind_pool else
				"🌅 O Supremo Guardião marca uma zona radiante — saia do círculo!"
				if radiant_pool else
				"🌀 O Senhor Abissal marca uma zona do vazio — ela puxa, saia!"
				if void_pool else
				"👑 O Rei Esquecido marca um círculo de almas — saia dele!"
				if ghost_pool else
				"☠ A Guardiã marca uma poça de veneno — saia do círculo!")
	# Rei/Senhor/Supremo: invocam guardas (teto no main)
	# em intervalos menores conforme a fase; o main limita o total e
	# dissolve a guarda quando o Rei cai.
	if str(data.get("tipo", "")) in ["rei_esquecido", "senhor_abissal",
			"supremo_guardiao_trono"] and player \
			and not game.player_dead and state == "chase":
		summon_timer -= delta
		if summon_timer <= 0.0 and dist < 20.0:
			summon_timer = [16.0, 13.0, 10.0][boss_phase - 1]
			game.spawn_boss_minions(self)
	# Asas batem (wyvern/dragao); no sopro, abrem bem alto.
	for wing_entry in _wings:
		var wing: Node3D = wing_entry[0]
		var flap_speed := 11.0 if str(data.get("tipo", "")) in \
				["harpia", "harpia_celeste", "gargula", "besta_abissal", "senhor_abissal",
			"sentinela_celestial", "querubim_guardiao", "supremo_guardiao_trono"] \
			else 7.0 if state == "chase" else 3.2
		var flap := sin(anim_t * flap_speed) * 0.42
		if breath_telegraph > 0.0:
			flap = 0.62
		wing.rotation.z = -float(wing_entry[1]) * flap
	# Animacao simples: slime quica, lobo/golem balanca.
	if burrowed > 0.0:
		body_root.position.y = -1.55
	elif submerged:
		body_root.position.y = -0.85
	elif leap_time > 0.0:
		body_root.position.y = sin((0.45 - leap_time) / 0.45 * PI) * 0.85
	elif str(data["tipo"]) in ["harpia", "harpia_celeste"]:
		# Voa pairando; no mergulho desce ate perto do chao.
		var hover := 1.45 + sin(anim_t * 5.0) * 0.16
		if swoop_time > 0.0:
			hover = lerpf(0.35, 1.45, swoop_time / 0.5)
		body_root.position.y = hover
	elif str(data["tipo"]) == "gargula":
		# Paira sobre a rua; no golpe telegrafado sobe antes de cair.
		body_root.position.y = 0.95 + sin(anim_t * 4.2) * 0.14 \
			+ (0.55 if slam_telegraph > 0.0 else 0.0)
	elif str(data["tipo"]) in ["cavaleiro_espectral", "rei_esquecido",
			"mago_caido", "devorador_vazio", "cultista_umbral",
			"senhor_abissal", "estrela_viva"]:
		# Fantasmas flutuam; o Rei sobe no sopro espectral.
		body_root.position.y = 0.42 + sin(anim_t * 2.8) * 0.13 \
			+ (0.5 if breath_telegraph > 0.0 else 0.0)
	elif str(data["tipo"]) in ["guardiao_celeste", "sentinela_celestial",
			"querubim_guardiao", "supremo_guardiao_trono"]:
		# Serafins/querubim pairam; no sopro sobem com as asas abertas.
		body_root.position.y = 0.65 + sin(anim_t * 2.6) * 0.18 \
			+ (0.55 if breath_telegraph > 0.0 else 0.0)
	elif str(data["tipo"]) in ["slime", "espirito", "espectro",
			"espirito_vento"]:
		body_root.position.y = absf(sin(anim_t * (6.0 if state == "chase" else 3.0))) * 0.18
	else:
		body_root.position.y = absf(sin(anim_t * 7.0)) * 0.05 if move.length() > 0.1 else 0.0
	# Barra de HP olhando para a camera.
	var cam := get_viewport().get_camera_3d()
	if cam and hp_bar.visible:
		for bar in [hp_bar, hp_bar_bg]:
			bar.look_at(cam.global_position, Vector3.UP)

func _phase_speed_mult() -> float:
	if str(data.get("tipo", "")) in ["guardiao_drakmor", "guardiao_sahr",
			"guardia_pantano", "guardiao_ignis", "guardiao_celeste", "rei_esquecido", "senhor_abissal", "supremo_guardiao_trono"]:
		return [1.0, 1.2, 1.45][boss_phase - 1]
	return 1.35 if boss_phase == 2 else 1.0

func _phase_damage_mult() -> float:
	if str(data.get("tipo", "")) in ["guardiao_drakmor", "guardiao_sahr",
			"guardia_pantano", "guardiao_ignis", "guardiao_celeste", "rei_esquecido", "senhor_abissal", "supremo_guardiao_trono"]:
		return [1.0, 1.15, 1.35][boss_phase - 1]
	return 1.3 if boss_phase == 2 else 1.0

## Sopro gelado: dano magico em cone se o jogador ficar na area marcada.
func _breath_land(player: Node3D) -> void:
	if breath_marker:
		breath_marker.queue_free()
		breath_marker = null
	var burst_color := Color(1, 0.88, 0.52, 0.95) \
		if str(data.get("tipo", "")) == "supremo_guardiao_trono" else \
		Color(0.78, 0.68, 1, 0.95) \
		if str(data.get("tipo", "")) in ["rei_esquecido", "senhor_abissal"] else \
		Color(1, 0.58, 0.22, 0.95) \
		if str(data.get("tipo", "")) == "guardiao_ignis" else \
		Color(0.82, 0.95, 1, 0.95) \
		if str(data.get("tipo", "")) == "guardiao_celeste" else \
		Color(0.62, 1, 0.5, 0.95) \
		if str(data.get("tipo", "")) == "guardia_pantano" else \
		Color(1, 0.8, 0.45, 0.95) \
		if str(data.get("tipo", "")) == "guardiao_sahr" \
		else Color(0.62, 0.9, 1, 0.95)
	for i in range(4):
		game.spawn_burst(global_position + breath_dir * (2.2 + i * 2.4)
			+ Vector3(0, 1.5, 0), burst_color, 26, 4.6)
	game.shake_camera(0.28)
	var to_player := player.global_position - global_position
	to_player.y = 0
	if to_player.length() < 11.5 and to_player.length() > 0.01 \
			and breath_dir.angle_to(to_player.normalized()) < deg_to_rad(30):
		game.damage_player(float(scaled.get("dano", data["dano"]))
			* 1.4 * _phase_damage_mult(), self, true)
		if str(data.get("tipo", "")) == "guardia_pantano":
			game.apply_poison(4.0)
		elif str(data.get("tipo", "")) == "guardiao_ignis":
			game.spawn_lava_pool(player.global_position, 2.4, 5.0)
		elif str(data.get("tipo", "")) == "guardiao_celeste":
			game.apply_gust(breath_dir * 4.2, 0.6)
		elif str(data.get("tipo", "")) == "rei_esquecido":
			game.spawn_ghost_pool(player.global_position, 2.4, 5.0)
		elif str(data.get("tipo", "")) == "senhor_abissal":
			game.spawn_void_pool(player.global_position, 2.4, 5.0)
		elif str(data.get("tipo", "")) == "supremo_guardiao_trono":
			game.spawn_radiant_pool(player.global_position, 2.4, 5.0)

func _slam_land(player: Node3D) -> void:
	if slam_ring:
		slam_ring.queue_free()
		slam_ring = null
	var celeste := str(data.get("tipo", "")) in \
		["golem_nuvem", "guardiao_celeste"]
	var reino := str(data.get("tipo", "")) in ["gargula", "rei_esquecido", "besta_abissal", "senhor_abissal"]
	var trono := str(data.get("tipo", "")) in ["sentinela_celestial", "supremo_guardiao_trono"]
	game.spawn_burst(global_position + Vector3(0, 0.6, 0),
		Color(1, 0.88, 0.52, 0.95) if trono else
		Color(0.78, 0.68, 1, 0.95) if reino else
		Color(0.82, 0.95, 1, 0.95) if celeste
			else Color(1, 0.55, 0.3, 0.95), 40, 5.5)
	game.shake_camera(0.35)
	if player.global_position.distance_to(global_position) < 3.6:
		game.damage_player(float(scaled.get("dano", data["dano"]))
			* 1.6 * _phase_damage_mult(), self)
		if celeste:
			var away := player.global_position - global_position
			away.y = 0
			if away.length() > 0.01:
				game.apply_gust(away.normalized() * 3.6, 0.55)

func _lunge() -> void:
	var tw := create_tween()
	var fwd := -global_transform.basis.z
	tw.tween_property(body_root, "position", fwd * 0.35, 0.12)
	tw.tween_property(body_root, "position", Vector3.ZERO, 0.22)

func take_damage(amount: float, from_pos: Vector3, crit := false) -> void:
	if dead:
		return
	hp -= amount
	flash_timer = 0.18
	state = "chase"
	hp_bar.visible = true
	hp_bar_bg.visible = true
	var frac := clampf(hp / max_hp, 0.0, 1.0)
	hp_bar.scale.x = maxf(frac, 0.001)
	hp_bar.position.x = -0.48 * (1.0 - frac)
	# Empurrao leve.
	var push := global_position - from_pos
	push.y = 0
	if push.length() > 0.01:
		global_position += push.normalized() * 0.25
	game.spawn_damage_number(global_position + Vector3(0, 1.8, 0),
		int(round(amount)),
		Color(1, 0.72, 0.18) if crit else Color(1, 0.95, 0.6),
		"CRÍTICO " if crit else "")
	if hp <= 0.0:
		_die()

func _die() -> void:
	dead = true
	if slam_ring:
		slam_ring.queue_free()
		slam_ring = null
	if breath_marker:
		breath_marker.queue_free()
		breath_marker = null
	slam_telegraph = 0.0
	breath_telegraph = 0.0
	burrowed = 0.0
	pool_telegraph = 0.0
	leap_time = 0.0
	swoop_time = 0.0
	if pool_marker and is_instance_valid(pool_marker):
		pool_marker.queue_free()
	pool_marker = null
	respawn_timer = float(data.get("respawn", 15.0))
	visible = false
	set_physics_process(false)
	# Reativa o _physics_process apenas para o timer de respawn via processo.
	set_physics_process(true)
	var coins := randi_range(int(scaled.get("moedas_min", data["moedas"][0])),
		int(scaled.get("moedas_max", data["moedas"][1])))
	game.on_enemy_killed(self, coins)

func _respawn() -> void:
	dead = false
	boss_phase = 1
	slam_timer = 5.0
	slam_telegraph = 0.0
	breath_timer = 7.0
	breath_telegraph = 0.0
	curse_timer = 4.0
	burrow_timer = 6.0
	burrowed = 0.0
	spit_timer = 4.0
	leap_timer = 3.0
	leap_time = 0.0
	teleport_timer = 5.0
	pool_timer = 6.0
	pool_telegraph = 0.0
	swoop_timer = 4.0
	swoop_time = 0.0
	summon_timer = 9.0
	submerged = str(data.get("tipo", "")) == "crocodilo"
	if pool_marker and is_instance_valid(pool_marker):
		pool_marker.queue_free()
	pool_marker = null
	if body_root:
		body_root.position.y = -0.85 if submerged else 0.0
	if slam_ring:
		slam_ring.queue_free()
		slam_ring = null
	if breath_marker:
		breath_marker.queue_free()
		breath_marker = null
	var pl := 1
	if game and game.player:
		pl = int(game.player.state.get("level", 1))
	rescale(pl, true)
	global_position = home
	state = "idle"
	visible = true
	hp_bar.visible = false
	hp_bar_bg.visible = false
	hp_bar.scale.x = 1.0
	hp_bar.position.x = 0.0
