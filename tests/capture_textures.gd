extends SceneTree
## Capturas v0.3.0 (texturas procedurais + fidelidade ao design de criacao).
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_textures.gd -- vila
## Tags: vila | portal | rio | noite | racas

func _init() -> void:
	_run.call_deferred()

func _day(game: Node) -> void:
	game.day_cycle.set_process(false)
	game.day_cycle.sun.rotation_degrees = Vector3(-55, -35, 0)
	game.day_cycle.sun.light_energy = 1.05
	game.day_cycle.sun.light_color = Color(1, 0.95, 0.88)
	game.day_cycle.moon.light_energy = 0.0
	game.day_cycle.sky_mat.sky_top_color = Color(0.16, 0.48, 0.92)
	game.day_cycle.sky_mat.sky_horizon_color = Color(0.68, 0.86, 0.94)
	game.day_cycle.env.environment.ambient_light_energy = 0.62
	game.day_cycle.env.environment.fog_light_color = Color(0.68, 0.86, 0.94)

func _night(game: Node) -> void:
	game.day_cycle.set_process(false)
	game.day_cycle.sun.light_energy = 0.0
	game.day_cycle.moon.rotation_degrees = Vector3(-50, 140, 0)
	game.day_cycle.moon.light_energy = 0.3
	game.day_cycle.sky_mat.sky_top_color = Color(0.03, 0.07, 0.2)
	game.day_cycle.sky_mat.sky_horizon_color = Color(0.07, 0.13, 0.26)
	game.day_cycle.env.environment.ambient_light_energy = 0.32
	game.day_cycle.env.environment.fog_light_color = Color(0.07, 0.13, 0.26)
	for n in game.find_children("LampadaVila", "OmniLight3D", true, false):
		(n as OmniLight3D).light_energy = 1.15

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "vila"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 12, "xp": 40, "attrs": attrs, "unspent": 0, "moedas": 120,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 1,
		"materiais": {}, "pos": [0, 1, 16], "guardiao_derrotado": false,
		"abates": 1, "dominio": {}, "andar": 1, "versao_save": 1})
	_day(game)
	game.hud.visible = false
	match tag:
		"vila":
			game.player.global_position = Vector3(1.6, 0.1, 13.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(-7.2, 5.0, 25.5)
			game.camera.look_at(Vector3(1.2, 1.5, 7))
		"portal":
			game.player.global_position = Vector3(2.2, 0.1, -25.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(10.5, 5.0, -16.5)
			game.camera.look_at(Vector3(0, 2.8, -34))
		"rio":
			game.player.global_position = Vector3(31.5, 0.65, 0)
			game.player.facing_yaw = PI / 2
			game.player.rotation.y = PI / 2
			game.camera.position = Vector3(24.5, 3.6, 10.5)
			game.camera.look_at(Vector3(35, 0.8, -3))
		"noite":
			_night(game)
			game.player.global_position = Vector3(1.6, 0.1, 13.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(-7.2, 5.0, 25.5)
			game.camera.look_at(Vector3(1.2, 1.5, 7))
		"racas":
			game.player.visible = false
			game.player.set_physics_process(false)
			var races := ["humano", "elfo", "anao", "draconiano",
				"feral", "etereo", "umbrano", "celestial"]
			var classes := ["espadachim", "arqueiro", "cavaleiro", "mago_elemental",
				"assassino", "mago_arcano", "invocador", "clerigo"]
			var names := ["Humano", "Elfo", "Anão", "Draconiano",
				"Feral", "Etéreo", "Umbrano", "Celestial"]
			for i in range(races.size()):
				var p := Player.new()
				game.add_child(p)
				p.setup({"nome": names[i], "classe": classes[i], "raca": races[i],
					"level": 1, "xp": 0, "attrs": attrs.duplicate()}, game)
				p.global_position = Vector3(-6.65 + i * 1.9, 0.05, 24)
				p.facing_yaw = 0.0
				p.rotation.y = 0.0
				p.set_physics_process(false)
			game.camera.position = Vector3(0, 2.4, 32.8)
			game.camera.look_at(Vector3(0, 1.25, 24))
	game.set_process(false)
	for i in range(40):
		await process_frame
	var out := OS.get_environment("HOME") + "/workspace/etheria/screenshots/etheria_texturas_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
