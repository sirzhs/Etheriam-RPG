extends SceneTree
## Capturas v0.15.0: Praca da Fonte com os NPCs fantasma, ruas
## assombradas com os inimigos novos e Rei Esquecido marcando um
## circulo de almas nas ruinas do trono.
## Tags: praca | ruas | rei
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_reino.gd -- praca

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "praca"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 16.8
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	game.weather.debug_unix = 1728000000  # bloco % 3 == 1: nevoa fantasma
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 200
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 42, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 7200,
		"pocoes_hp": 12, "pocoes_mp": 10, "slimes_derrotados": 8,
		"materiais": {}, "pos": [3500, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"guardiao_ignis_derrotado": true,
		"guardiao_celeste_derrotado": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 470, "dominio": {"cavaleiro": 42, "xp": 6600},
		"andar": 8, "versao_save": 1,
		"viagem": ["vila", "f8_praca", "f8_ruas", "f8_trono"],
		"tabuas_lidas": ["tabua_praca"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao",
			"f3_chegada", "f3_cacada", "f3_cristais", "f3_guardiao",
			"f4_chegada", "f4_cacada", "f4_cristais", "f4_guardiao",
			"f5_chegada", "f5_cacada", "f5_lotus", "f5_guardia",
			"f6_chegada", "f6_cacada", "f6_montaria", "f6_guardiao",
			"f7_chegada", "f7_cacada", "f7_cristais", "f7_guardiao",
			"f8_chegada"]}})
	game.weather.set_floor(8)
	var off := Floor8Builder.OFFSET
	match tag:
		"praca":
			game.player.global_position = off + Vector3(0, 0.1, 64)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(10, 5.5, 72)
			game.camera.look_at(off + Vector3(-6, 1.5, 48))
		"ruas":
			for e in game.enemies:
				if int(e.floor_id) == 8:
					e.set_physics_process(false)
			game.player.global_position = off + Vector3(0, 0.1, 34)
			game.player.facing_yaw = PI
			# Cavaleiro, gargula e mago alinhados nas ruas assombradas.
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 8:
					continue
				var kind := str(e.data["id"])
				if kind in ["cavaleiro_espectral", "gargula_reino",
						"mago_caido"] and kind not in kinds \
						and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(-8 + shown * 8.0,
						0.1, 16)
					e.rotation.y = 0.12
					e.set_physics_process(false)
					if kind == "gargula_reino":
						e.body_root.position.y = 1.1
					elif kind in ["cavaleiro_espectral", "mago_caido"]:
						e.body_root.position.y = 0.45
					shown += 1
			game.camera.position = off + Vector3(-13, 7.5, 40)
			game.camera.look_at(off + Vector3(5, 0.5, 4))
		"rei":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "rei_esquecido":
					boss = e
			game.player.global_position = off + Vector3(4, 0.1, -44)
			game.player.facing_yaw = PI
			boss.global_position = off + Vector3(0, 0.1, -58)
			boss.rotation.y = 0.0
			boss.hp = boss.max_hp * 0.55
			boss.slam_timer = 99.0
			boss.breath_timer = 99.0
			boss.summon_timer = 99.0
			boss.pool_timer = 0.01
			await create_timer(0.55).timeout
			game.set_process(false)
			game.camera.position = off + Vector3(-16, 9.0, -30)
			game.camera.look_at(off + Vector3(2, 2.6, -60))
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v15_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
