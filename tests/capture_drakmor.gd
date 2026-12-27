extends SceneTree
## Capturas v0.10.0: acampamento da mina, picos/ruinas, Guardiao de
## Drakmor soprando e clima de neve com lua cheia no HUD.
## Tags: acampamento | picos | guardiao | clima
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_drakmor.gd -- acampamento

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "acampamento"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 16.6 if tag != "clima" else 21.4
	# Lua cheia p/ a captura de clima (nova 06/01/2000 + meio ciclo).
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 70
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 17, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 2400,
		"pocoes_hp": 8, "pocoes_mp": 6, "slimes_derrotados": 8,
		"materiais": {}, "pos": [1000, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"abates": 120, "dominio": {"cavaleiro": 17, "xp": 1800},
		"andar": 3, "versao_save": 1,
		"viagem": ["vila", "f3_acampamento", "f3_caverna", "f3_pico"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao"]}})
	var off := Floor3Builder.OFFSET
	match tag:
		"acampamento":
			game.player.global_position = off + Vector3(0, 0.1, 63)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(0, 5.4, 74)
			game.camera.look_at(off + Vector3(0, 1.4, 52))
		"picos":
			game.player.global_position = off + Vector3(-6, 0.1, -34)
			game.player.facing_yaw = PI
			# Lobo, golem e wyvern alinhados na encosta p/ a foto.
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 3:
					continue
				var kind := str(e.data["id"])
				if kind in ["lobo_neve", "golem_gelo", "wyvern_jovem"] \
						and kind not in kinds and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(-14 + shown * 6.5, 0.1, -44)
					e.rotation.y = PI
					e.set_physics_process(false)
					shown += 1
			game.camera.position = off + Vector3(-8, 7.5, -24)
			game.camera.look_at(off + Vector3(-16, 2.0, -58))
		"guardiao":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "guardiao_drakmor":
					boss = e
			game.player.global_position = off + Vector3(30, 0.1, -44)
			game.player.facing_yaw = PI
			boss.global_position = off + Vector3(34, 0.1, -56)
			boss.rotation.y = PI
			boss.hp = boss.max_hp * 0.55
			boss.slam_timer = 99.0
			boss.breath_timer = 0.01
			game.camera.position = off + Vector3(24, 6.0, -38)
			game.camera.look_at(off + Vector3(33, 2.2, -55))
			await create_timer(0.55).timeout
		"clima":
			# Neve forcada + noite de lua cheia: HUD mostra clima/lua.
			game.weather.debug_unix = 1700000000
			while WeatherSystem.weather_for_floor(3,
					game.weather.debug_unix) != "neve":
				game.weather.debug_unix += 10800
			game.weather._refresh(true)
			game.player.global_position = off + Vector3(0, 0.1, 60)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(0, 4.6, 70)
			game.camera.look_at(off + Vector3(0, 1.6, 54))
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v10_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
