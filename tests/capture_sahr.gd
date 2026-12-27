extends SceneTree
## Capturas v0.11.0: vila-oasis, piramide com inimigos novos, Guardiao
## de Sahr invocando tempestade e clima de areia ao entardecer.
## Tags: oasis | piramide | guardiao | clima
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_sahr.gd -- oasis

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "oasis"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 16.4 if tag != "clima" else 18.6
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 95
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 22, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 3200,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 8,
		"materiais": {}, "pos": [1500, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"abates": 180, "dominio": {"cavaleiro": 22, "xp": 2800},
		"andar": 4, "versao_save": 1,
		"viagem": ["vila", "f4_oasis", "f4_piramide", "f4_arena"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao",
			"f3_chegada", "f3_cacada", "f3_cristais", "f3_guardiao"]}})
	var off := Floor4Builder.OFFSET
	match tag:
		"oasis":
			game.player.global_position = off + Vector3(0, 0.1, 63)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(12, 8.0, 70)
			game.camera.look_at(off + Vector3(-12, 1.0, 44))
		"piramide":
			game.player.global_position = off + Vector3(34, 0.1, -8)
			game.player.facing_yaw = PI
			# Escorpiao, mumia e verme alinhados diante da piramide.
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 4:
					continue
				var kind := str(e.data["id"])
				if kind in ["escorpiao_areia", "mumia_guardia", "verme_dunas"] \
						and kind not in kinds and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(39 + shown * 6.5, 0.1, -15)
					e.rotation.y = PI
					e.set_physics_process(false)
					shown += 1
			game.camera.position = off + Vector3(32, 7.0, -2)
			game.camera.look_at(off + Vector3(45, 2.6, -28))
		"guardiao":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "guardiao_sahr":
					boss = e
			game.player.global_position = off + Vector3(4, 0.1, -48)
			game.player.facing_yaw = PI
			boss.global_position = off + Vector3(8, 0.1, -60)
			boss.rotation.y = PI
			boss.hp = boss.max_hp * 0.55
			boss.slam_timer = 99.0
			boss.breath_timer = 0.01
			await create_timer(0.55).timeout
			game.set_process(false)
			game.camera.position = off + Vector3(-8, 8.5, -34)
			game.camera.look_at(off + Vector3(8, 3.2, -60))
		"clima":
			# Tempestade de areia forcada ao entardecer: HUD mostra clima.
			game.weather.debug_unix = 1700000000
			while WeatherSystem.weather_for_floor(4,
					game.weather.debug_unix) != "tempestade_areia":
				game.weather.debug_unix += 10800
			game.weather._refresh(true)
			game.player.global_position = off + Vector3(0, 0.1, 60)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(0, 4.8, 71)
			game.camera.look_at(off + Vector3(-4, 1.6, 52))
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v11_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
