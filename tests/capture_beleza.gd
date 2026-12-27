extends SceneTree
## Capturas v0.3.1 (passe de beleza + UI lapidada + organizacao).
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_beleza.gd -- vila
## Tags: vila | por-do-sol | noite | racas | titulo | criacao | hud | pausa

func _init() -> void:
	_run.call_deferred()

func _set_hour(game: Node, hour: float) -> void:
	game.day_cycle.debug_hour = hour
	game.day_cycle.set_process(false)
	game.day_cycle._update()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "vila"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if tag in ["titulo", "criacao"]:
		if tag == "criacao":
			game._show_creation()
		for i in range(50):
			await process_frame
		_save(tag)
		return
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 12, "xp": 40, "attrs": attrs, "unspent": 5, "moedas": 120,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 1,
		"materiais": {"Gelatina de Slime": 3}, "pos": [0, 1, 16],
		"guardiao_derrotado": false, "abates": 1, "dominio": {}, "andar": 1,
		"versao_save": 1})
	match tag:
		"vila":
			_set_hour(game, 10.5)
			game.hud.visible = false
			game.player.global_position = Vector3(1.6, 0.1, 13.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(-7.2, 5.0, 25.5)
			game.camera.look_at(Vector3(1.2, 1.5, 7))
		"por-do-sol":
			_set_hour(game, 17.8)
			game.hud.visible = false
			game.player.global_position = Vector3(2.2, 0.1, -25.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(10.5, 5.0, -16.5)
			game.camera.look_at(Vector3(0, 2.8, -34))
		"noite":
			_set_hour(game, 21.5)
			game.hud.visible = false
			game.player.global_position = Vector3(1.6, 0.1, 13.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(-7.2, 5.0, 25.5)
			game.camera.look_at(Vector3(1.2, 1.5, 7))
		"racas":
			_set_hour(game, 10.5)
			game.hud.visible = false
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
		"hud":
			_set_hour(game, 10.5)
			game.player.global_position = Vector3(1.6, 0.1, 13.5)
			game.player.facing_yaw = PI
			game.player.rotation.y = PI
			game.camera.position = Vector3(1.6, 4.2, 22.5)
			game.camera.look_at(Vector3(1.2, 1.4, 8))
			game.toast("Bem-vindo ao Vale do Despertar!")
		"mapa":
			_set_hour(game, 10.5)
			game.hud.visible = false
			game.player.global_position = Vector3(0, 0.1, 8)
			game.day_cycle.env.environment.fog_density = 0.0005
			game.camera.position = Vector3(0, 92, 108)
			game.camera.look_at(Vector3(0, 0, -14))
		"pausa":
			_set_hour(game, 10.5)
			game.player.global_position = Vector3(1.6, 0.1, 13.5)
			game.camera.position = Vector3(1.6, 4.2, 22.5)
			game.camera.look_at(Vector3(1.2, 1.4, 8))
			game.hud.refresh_pause()
			game.hud.pause_panel.visible = true
			game.hud._pop_in(game.hud.pause_panel)
	game.set_process(false)
	for i in range(45):
		await process_frame
	_save(tag)

func _save(tag: String) -> void:
	var out := OS.get_environment("HOME") + "/workspace/etheria/screenshots/etheria_beleza_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
