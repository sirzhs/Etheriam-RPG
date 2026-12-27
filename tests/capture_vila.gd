extends SceneTree
## Capturas v0.6.0: diario de missoes, loja, NPCs da vila e chefe com
## telegrafia. Tags: missoes | loja | vila | chefe
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_vila.gd -- missoes

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "missoes"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 10.5
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 35
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 8, "xp": 100, "attrs": attrs, "unspent": 0, "moedas": 640,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 5,
		"materiais": {"Gelatina de Slime": 4, "Presa de Lobo": 3},
		"pos": [0, 1, 14], "guardiao_derrotado": false, "abates": 12,
		"dominio": {"espadachim": 8, "xp": 588}, "andar": 1, "versao_save": 1})
	# Progresso plausivel: ja falou com Mira, matou slimes/lobos.
	QuestSystem.record_event(game.player.state, "falar", "mira")
	for i in range(5):
		QuestSystem.record_event(game.player.state, "cacada", "slime")
	for i in range(2):
		QuestSystem.record_event(game.player.state, "cacada", "lobo")
	QuestSystem.accept_side(game.player.state, "s2_presas")
	game.player.global_position = Vector3(0, 0.1, 16)
	game.camera.position = Vector3(0, 5.0, 27)
	game.camera.look_at(Vector3(0, 1.0, 8))
	match tag:
		"missoes":
			game.toggle_village(true, "missoes")
		"loja":
			game.toggle_village(true, "loja")
		"vila":
			game.player.global_position = Vector3(1.5, 0.1, 13)
			game.camera.position = Vector3(1.5, 4.2, 23)
			game.camera.look_at(Vector3(0, 1.0, 8))
			game._talk_npc("lina")
		"chefe":
			var boss: Node3D = game.enemies[17]
			game.player.global_position = Vector3(0, 0.1, -20)
			boss.global_position = Vector3(0, 0.1, -25)
			boss.hp = boss.max_hp * 0.42
			boss.slam_timer = 0.01
			game.camera.position = Vector3(6.5, 5.0, -13)
			game.camera.look_at(Vector3(0, 1.4, -24))
			await create_timer(0.55).timeout
	game.set_process(false)
	for i in range(16):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v06_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
