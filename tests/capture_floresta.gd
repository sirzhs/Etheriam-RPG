extends SceneTree
## Capturas v0.7.0: acampamento, bosque com inimigos novos e Guardiao
## da Floresta. Tags: acampamento | bosque | guardiao
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_floresta.gd -- acampamento

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "acampamento"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 17.2  # entardecer: luzes da floresta brilham
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("mago_elemental")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["inteligencia"] = int(attrs["inteligencia"]) + 50
	game.start_game({"nome": "Leon", "classe": "mago_elemental", "raca": "elfo",
		"level": 11, "xp": 200, "attrs": attrs, "unspent": 0, "moedas": 820,
		"pocoes_hp": 6, "pocoes_mp": 5, "slimes_derrotados": 8,
		"materiais": {}, "pos": [500, 1, 62], "guardiao_derrotado": true,
		"abates": 40, "dominio": {"mago_elemental": 11, "xp": 1320},
		"andar": 2, "versao_save": 1,
		"viagem": ["vila", "f2_acampamento", "f2_bosque"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal"]}})
	var off := Floor2Builder.OFFSET
	match tag:
		"acampamento":
			game.player.global_position = off + Vector3(0, 0.1, 60)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(0, 5.2, 70)
			game.camera.look_at(off + Vector3(0, 1.2, 52))
		"bosque":
			game.player.global_position = off + Vector3(-24, 0.1, 16)
			game.player.facing_yaw = PI
			# Espirito, cogumelo e raposa na frente para a foto.
			var shown := 0
			var seen_kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 2:
					continue
				var kind := str(e.data["tipo"])
				if kind in ["espirito", "cogumelo", "raposa"] \
						and kind not in seen_kinds and shown < 3:
					seen_kinds.append(kind)
					e.global_position = off + Vector3(-28 + shown * 4.5, 0.1, 9.5)
					e.set_physics_process(false)
					e.take_damage(24.0, game.player.global_position, shown == 0)
					shown += 1
			game.camera.position = off + Vector3(-24, 5.0, 25)
			game.camera.look_at(off + Vector3(-24, 1.2, 9))
		"guardiao":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "guardiao_floresta":
					boss = e
			game.player.global_position = off + Vector3(26, 0.1, -46)
			boss.global_position = off + Vector3(30, 0.1, -54)
			boss.hp = boss.max_hp * 0.45
			boss.slam_timer = 0.01
			game.camera.position = off + Vector3(22, 5.5, -38)
			game.camera.look_at(off + Vector3(29, 1.6, -53))
			await create_timer(0.5).timeout
	game.set_process(false)
	for i in range(14):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v07_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
