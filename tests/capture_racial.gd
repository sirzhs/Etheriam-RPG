extends SceneTree
## Capturas v0.9.0: painel racial, despertar draconiano/celestial e
## botoes raciais do HUD.
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_racial.gd -- painel
## Tags: painel | draconiano | celestial | hud

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "painel"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 10.5
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var race_id := "celestial" if tag == "celestial" else "draconiano"
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": race_id,
		"level": 12, "xp": 40, "attrs": attrs, "unspent": 5, "moedas": 840,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 3,
		"materiais": {}, "pos": [0, 1, 16], "guardiao_derrotado": false,
		"abates": 9, "dominio": {}, "andar": 1, "versao_save": 1})
	var state: Dictionary = game.player.state
	RacialSystem.gain_xp(state, 260)
	game.player.refresh_skills()
	if tag == "painel":
		# Cadeia em andamento: prova 4/6, despertar ainda bloqueado.
		var mission := RacialSystem.mission(state)
		RacialSystem.record_event(state, "falar", str(mission["npc"]))
		var e: Dictionary = mission["etapa1"]
		for i in range(int(e["qtd"])):
			RacialSystem.record_event(state, str(e["tipo"]), str(e["alvo"]))
		for i in range(4):
			RacialSystem.record_event(state, "cacada", "lobo")
		game.player.global_position = Vector3(1.6, 0.1, 13.5)
		game.camera.position = Vector3(1.6, 4.2, 22.5)
		game.camera.look_at(Vector3(1.2, 1.4, 8))
		game.toggle_racial(true)
		game.set_process(false)
		for i in range(45):
			await process_frame
		_save(tag)
		return
	# Despertar liberado para as capturas de efeito/HUD.
	state["progressao_racial"]["despertar"] = true
	state["progressao_racial"]["etapa"] = 3
	for e in game.enemies:
		e.global_position = Vector3(90, 1, 90)
		e.set_physics_process(false)
	game.player.global_position = Vector3(0, 0.1, 20)
	game.player.facing_yaw = PI
	game.player.rotation.y = PI
	# Inimigos ao redor para o efeito atingir algo visivel.
	var near := [Vector3(-2.5, 0.1, 16.5), Vector3(2.5, 0.1, 16.8),
		Vector3(0.5, 0.1, 15.5)]
	for i in range(near.size()):
		game.enemies[i].global_position = near[i]
		game.enemies[i].visible = true
	game.cam_yaw = 0.0
	game.camera.position = Vector3(0, 3.6, 27.0)
	game.camera.look_at(Vector3(0, 1.4, 17))
	if tag == "hud":
		game.set_process(false)
		for i in range(40):
			await process_frame
		_save(tag)
		return
	game.player.mp = game.player.max_mp()
	game.player.vigor = game.player.max_vigor()
	game.player.try_awakening()
	game.set_process(false)
	for i in range(6):
		await process_frame
	_save(tag)

func _save(tag: String) -> void:
	var suffix := ""
	if root.get_visible_rect().size.x < 1400:
		suffix = "_16x9"
	var out := OS.get_environment("HOME") + \
		"/workspace/etheria/screenshots/etheria_v09_" + tag + suffix + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
