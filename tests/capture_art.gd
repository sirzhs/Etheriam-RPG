extends SceneTree
## Capturas v0.2.1 (arte Canva): titulo/criacao/hud.
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_art.gd -- titulo
## Saida: ~/workspace/etheria/screenshots/etheria_<tag>_v021.png (+ sufixo opcional)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "titulo"
	var suffix := str(args[1]) if args.size() > 1 else ""
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if tag == "criacao":
		game._show_creation()
	elif tag == "hud":
		var c := GameData.class_by_id("clerigo")
		var attrs: Dictionary = {}
		for key in Progression.ATTRIBUTES:
			attrs[key] = int(c["atributos_base"][key])
		game.start_game({"nome": "Leon", "classe": "clerigo", "raca": "celestial",
			"level": 12, "xp": 40, "attrs": attrs, "unspent": 0, "moedas": 120,
			"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 1,
			"materiais": {}, "pos": [0, 1, 16], "guardiao_derrotado": false,
			"abates": 1, "dominio": {}, "andar": 1, "versao_save": 1})
		game.day_cycle.set_process(false)
		game.day_cycle.sun.rotation_degrees = Vector3(-55, -35, 0)
		game.day_cycle.sun.light_energy = 1.25
		game.day_cycle.moon.light_energy = 0.0
		game.day_cycle.sky_mat.sky_top_color = Color(0.25, 0.55, 0.95)
		game.day_cycle.sky_mat.sky_horizon_color = Color(0.75, 0.85, 0.95)
		game.day_cycle.env.environment.ambient_light_energy = 0.9
		game.player.hp = game.player.max_hp() * 0.78
		game.player.mp = game.player.max_mp() * 0.62
		game.cam_yaw = PI
		game.cam_pitch = 0.38
	for i in range(30):
		await process_frame
	var out := OS.get_environment("HOME") + "/workspace/etheria/screenshots/etheria_" + tag + "_v021" + suffix + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
