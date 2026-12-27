extends SceneTree
## Capturas v0.14.0: Vila Celeste, ilhas/pontes com inimigos novos
## e Guardiao Celeste marcando redemoinho.
## Tags: vila | ilhas | guardiao
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_celeste.gd -- vila

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "vila"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 15.4
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 170
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 37, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 6400,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 8,
		"materiais": {}, "pos": [3000, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"guardiao_ignis_derrotado": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 390, "dominio": {"cavaleiro": 37, "xp": 5400},
		"andar": 7, "versao_save": 1,
		"viagem": ["vila", "f7_vila", "f7_correntes", "f7_arena"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao",
			"f3_chegada", "f3_cacada", "f3_cristais", "f3_guardiao",
			"f4_chegada", "f4_cacada", "f4_cristais", "f4_guardiao",
			"f5_chegada", "f5_cacada", "f5_lotus", "f5_guardia",
			"f6_chegada", "f6_cacada", "f6_montaria", "f6_guardiao",
			"f7_chegada", "f7_cacada"]}})
	var off := Floor7Builder.OFFSET
	match tag:
		"vila":
			game.player.global_position = off + Vector3(0, 0.1, 63)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(11, 7.0, 72)
			game.camera.look_at(off + Vector3(-9, 1.5, 47))
		"ilhas":
			for e in game.enemies:
				if int(e.floor_id) == 7:
					e.set_physics_process(false)
			game.player.global_position = off + Vector3(0, 0.1, 33)
			game.player.facing_yaw = PI
			# Harpia, golem e espirito alinhados na Ilha das Correntes.
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 7:
					continue
				var kind := str(e.data["id"])
				if kind in ["harpia_celeste", "golem_nuvem",
						"espirito_vento"] and kind not in kinds \
						and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(-7 + shown * 7.0,
						0.1, 20)
					e.rotation.y = 0.12
					e.set_physics_process(false)
					if kind == "harpia_celeste":
						e.body_root.position.y = 1.45
					shown += 1
			game.camera.position = off + Vector3(-16, 10.0, 44)
			game.camera.look_at(off + Vector3(6, 0.5, 2))
		"guardiao":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "guardiao_celeste":
					boss = e
			game.player.global_position = off + Vector3(4, 0.1, -48)
			game.player.facing_yaw = PI
			boss.global_position = off + Vector3(8, 0.1, -62)
			boss.rotation.y = PI
			boss.hp = boss.max_hp * 0.55
			boss.slam_timer = 99.0
			boss.breath_timer = 99.0
			boss.pool_timer = 0.01
			await create_timer(0.55).timeout
			game.set_process(false)
			game.camera.position = off + Vector3(-10, 9.5, -36)
			game.camera.look_at(off + Vector3(8, 3.6, -62))
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v14_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
