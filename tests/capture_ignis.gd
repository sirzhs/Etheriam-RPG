extends SceneTree
## Capturas v0.13.0: cidade de obsidiana, rio de lava com inimigos
## novos, Guardiao de Ignis marcando poca e montarias (cavalo/lobo).
## Tags: cidade | lava | guardiao | montaria | lobo
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_ignis.gd -- cidade

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "cidade"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 16.2
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 140
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 32, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 5200,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 8,
		"materiais": {}, "pos": [2500, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "lobo_gigante" if tag == "lobo" else "cavalo"},
		"abates": 320, "dominio": {"cavaleiro": 32, "xp": 4400},
		"andar": 6, "versao_save": 1,
		"viagem": ["vila", "f6_cidade", "f6_rio", "f6_arena"],
		"missoes": {"ativas": {}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao",
			"f3_chegada", "f3_cacada", "f3_cristais", "f3_guardiao",
			"f4_chegada", "f4_cacada", "f4_cristais", "f4_guardiao",
			"f5_chegada", "f5_cacada", "f5_lotus", "f5_guardia",
			"f6_chegada", "f6_cacada", "f6_montaria"]}})
	var off := Floor6Builder.OFFSET
	match tag:
		"cidade":
			game.player.global_position = off + Vector3(0, 0.1, 63)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(10, 6.5, 70)
			game.camera.look_at(off + Vector3(-9, 1.5, 47))
		"lava":
			for e in game.enemies:
				if int(e.floor_id) == 6:
					e.set_physics_process(false)
			game.player.global_position = off + Vector3(-6, 0.1, 13)
			game.player.facing_yaw = PI
			# Salamandra, golem e harpia alinhados diante da ponte.
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 6:
					continue
				var kind := str(e.data["id"])
				if kind in ["salamandra_lava", "golem_obsidiana",
						"harpia_cinzas"] and kind not in kinds \
						and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(-7 + shown * 6.5, 0.1, 8.5)
					e.rotation.y = 0.12
					e.set_physics_process(false)
					shown += 1
			game.camera.position = off + Vector3(-11, 6.0, 19)
			game.camera.look_at(off + Vector3(1, 1.4, -2))
		"guardiao":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "guardiao_ignis":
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
			game.camera.position = off + Vector3(-9, 9.0, -34)
			game.camera.look_at(off + Vector3(8, 3.4, -60))
		"montaria", "lobo":
			# Montado em galope no caminho da cidade (botao Montar no HUD).
			game.player.global_position = off + Vector3(0, 0.1, 44)
			game.player.facing_yaw = PI / 2.0
			game.time_since_combat = 99.0
			game.mount_cooldown = 0.0
			game.press_mount()
			await create_timer(1.05).timeout
			game.player.set_physics_process(false)
			game.player.rotation.y = PI / 2.0
			game.player.anim_t = 0.72
			game.player._animate(0.016, 1.0)
			game.camera.position = off + Vector3(1.5, 3.4, 51.5)
			game.camera.look_at(off + Vector3(0, 1.7, 43.5))
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v13_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
