extends SceneTree
## Capturas v0.17.0: Vila do Amanhecer com NPCs, pontes douradas,
## jardim das estrelas com os inimigos novos, Supremo Guardiao
## marcando zona radiante, final (titulo) e creditos.
## Tags: vila | pontes | jardim | supremo | final | creditos
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_trono.gd -- vila

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "vila"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 6.5
	game.day_cycle.debug_unix = 947182440 + 1275720
	game.day_cycle.set_process(false)
	game.weather.debug_unix = 1728000000  # bloco % 3 == 1: amanhecer estrelado
	var c := GameData.class_by_id("cavaleiro")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 260
	game.start_game({"nome": "Leon", "classe": "cavaleiro", "raca": "anao",
		"level": 52, "xp": 300, "attrs": attrs, "unspent": 0, "moedas": 8200,
		"pocoes_hp": 12, "pocoes_mp": 10, "slimes_derrotados": 8,
		"materiais": {}, "pos": [4500, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"guardiao_ignis_derrotado": true,
		"guardiao_celeste_derrotado": true,
		"rei_esquecido_derrotado": true,
		"senhor_abissal_derrotado": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 640, "dominio": {"cavaleiro": 52, "xp": 9200},
		"andar": 10, "versao_save": 1,
		"viagem": ["vila", "f10_vila", "f10_pontes", "f10_arena"],
		"missoes": {"ativas": {"f10_supremo": 0}, "concluidas": ["m1_mira", "m2_slimes",
			"m3_lobos", "m4_coleta", "m5_ruinas", "m6_guardiao", "m7_portal",
			"f2_mira_lia", "f2_espiritos", "f2_essencia", "f2_guardiao",
			"f3_chegada", "f3_cacada", "f3_cristais", "f3_guardiao",
			"f4_chegada", "f4_cacada", "f4_cristais", "f4_guardiao",
			"f5_chegada", "f5_cacada", "f5_lotus", "f5_guardia",
			"f6_chegada", "f6_cacada", "f6_montaria", "f6_guardiao",
			"f7_chegada", "f7_cacada", "f7_cristais", "f7_guardiao",
			"f8_chegada", "f8_cacada", "f8_cristais", "f8_rei",
			"f9_chegada", "f9_cacada", "f9_cristais", "f9_senhor",
			"f10_chegada", "f10_cacada", "f10_cristais"]}})
	game.weather.set_floor(10)
	game.day_cycle.set_floor_fog(10)
	var off := Floor10Builder.OFFSET
	match tag:
		"vila":
			game.player.global_position = off + Vector3(0, 0.1, 64)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(11, 6.0, 74)
			game.camera.look_at(off + Vector3(-6, 1.5, 46))
		"pontes":
			game.player.global_position = off + Vector3(0, 0.1, 30)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(-16, 8.5, 44)
			game.camera.look_at(off + Vector3(10, 1.0, -6))
		"jardim":
			for e in game.enemies:
				if int(e.floor_id) == 10:
					e.set_physics_process(false)
			game.player.global_position = off + Vector3(-38, 0.1, 30)
			game.player.facing_yaw = PI
			var shown := 0
			var kinds: Array = []
			for e in game.enemies:
				if int(e.floor_id) != 10:
					continue
				var kind := str(e.data["id"])
				if kind in ["sentinela_celestial", "querubim_guardiao",
						"estrela_viva"] and kind not in kinds \
						and shown < 3:
					kinds.append(kind)
					e.global_position = off + Vector3(-58 + shown * 8.0,
						0.1, 18)
					e.rotation.y = 0.12
					e.set_physics_process(false)
					if kind in ["querubim_guardiao", "estrela_viva"]:
						e.body_root.position.y = 0.45
					shown += 1
			game.camera.position = off + Vector3(-34, 7.5, 40)
			game.camera.look_at(off + Vector3(-52, 0.5, 10))
		"supremo":
			var boss: Node3D = null
			for e in game.enemies:
				if str(e.data["id"]) == "supremo_guardiao_trono":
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
		"final":
			game.player.global_position = off + Vector3(0, 0.1, -50)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(-13, 7.0, -34)
			game.camera.look_at(off + Vector3(2, 2.2, -62))
			game._ending_celebration()
		"creditos":
			game.player.global_position = off + Vector3(0, 0.1, 64)
			game.player.facing_yaw = PI
			game.camera.position = off + Vector3(11, 6.0, 74)
			game.camera.look_at(off + Vector3(-6, 1.5, 46))
			game.show_credits()
	game._update_throne(0.1)
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v17_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
