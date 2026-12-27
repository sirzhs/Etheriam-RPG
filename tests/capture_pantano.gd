extends SceneTree
## Capturas v0.12.0: vila das palafitas, templo afundado com inimigos
## novos, Guardia do Pantano marcando poca e neblina ao entardecer.
## Tags: vila | templo | guardia | neblina
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_pantano.gd -- vila

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "vila"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 16.2 if tag != "neblina" else 18.4
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 120
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 27, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 4200,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 8,
		"materiais": {}, "pos": [2000, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"abates": 240, "dominio": {"cavaleiro": 27, "xp": 3600},
		"andar": 5, "versao_save": 1,
		"viagem": ["vila", "f5_vila", "f5_templo", "f5_arena"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao",
			"f3_chegada", "f3_cacada", "f3_cristais", "f3_guardiao",
			"f4_chegada", "f4_cacada", "f4_cristais", "f4_guardiao"]}})
	var off := Floor5Builder.OFFSET
	match tag:
		"vila":
			game.player.global_position = off + Vector3(0, 0.1, 63)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(12, 8.0, 71)
			game.camera.look_at(off + Vector3(-12, 1.2, 44))
		"templo":
			for e in game.enemies:
				if int(e.floor_id) == 5:
					e.set_physics_process(false)
			game.player.global_position = off + Vector3(34, 0.1, -12)
			game.player.facing_yaw = PI
			# Sapo, espectro e crocodilo alinhados diante do templo.
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 5:
					continue
				var kind := str(e.data["id"])
				if kind in ["sapo_venenoso", "espectro_pantano",
						"crocodilo_sombrio"] and kind not in kinds \
						and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(37 + shown * 6.0, 0.1, -16)
					e.rotation.y = PI
					e.submerged = false
					e.body_root.position.y = 0.0
					e.set_physics_process(false)
					shown += 1
			game.camera.position = off + Vector3(31, 7.0, -4)
			game.camera.look_at(off + Vector3(46, 2.8, -32))
		"guardia":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "guardia_pantano":
					boss = e
			game.player.global_position = off + Vector3(4, 0.1, -48)
			game.player.facing_yaw = PI
			boss.global_position = off + Vector3(8, 0.1, -60)
			boss.rotation.y = PI
			boss.hp = boss.max_hp * 0.55
			boss.slam_timer = 99.0
			boss.breath_timer = 99.0
			boss.pool_timer = 0.01
			await create_timer(0.55).timeout
			game.set_process(false)
			game.camera.position = off + Vector3(-8, 8.5, -34)
			game.camera.look_at(off + Vector3(8, 3.2, -60))
		"neblina":
			# Neblina forcada ao entardecer: HUD mostra clima + veneno.
			game.weather.debug_unix = 1700000000
			while WeatherSystem.weather_for_floor(5,
					game.weather.debug_unix) != "neblina":
				game.weather.debug_unix += 10800
			game.weather._refresh(true)
			game.apply_poison(30.0)
			game.player.global_position = off + Vector3(-6, 0.1, -40)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(-6, 5.2, -30)
			game.camera.look_at(off + Vector3(-14, 1.4, -52))
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v12_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
