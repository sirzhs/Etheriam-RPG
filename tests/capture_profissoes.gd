extends SceneTree
## Capturas v0.8.0: painel de Oficios (profissoes/fabricar/pedras) e
## nos de coleta no mundo.
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_profissoes.gd -- profissoes
## Tags: profissoes | fabricar | pedras | coleta

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "profissoes"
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
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 12, "xp": 40, "attrs": attrs, "unspent": 5, "moedas": 840,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 3,
		"materiais": {}, "pos": [0, 1, 16], "guardiao_derrotado": false,
		"abates": 9, "dominio": {}, "andar": 1, "versao_save": 1})
	var state: Dictionary = game.player.state
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for pid in ["ferreiro", "comerciante", "alquimista", "cozinheiro",
			"minerador", "lenhador", "artesao"]:
		ProfessionSystem.learn(state, pid)
		ProfessionSystem.gain_xp(state, pid, 260)
	ProfessionSystem.set_active(state, "ferreiro")
	for i in range(17):
		ProfessionSystem.destino_register(state, false)
	for mat in [["minerio_ferro", 14], ["madeira_carvalho", 9], ["carvao", 8],
			["erva_curativa", 12], ["gelatina_slime", 6], ["cogumelo_saboroso", 7],
			["fruta_do_vale", 8], ["fibra_vegetal", 9], ["pele_lobo", 4],
			["minerio_prata", 3], ["essencia_lumen", 6], ["fragmento_pedra", 8],
			["pedra_fogo", 2], ["pedra_gelo", 1], ["pedra_luz", 1]]:
		ItemSystem.add_item(state,
			ItemSystem.make_instance(str(mat[0]), "comum", int(mat[1]), rng))
	# Arma rara com pedra encaixada para a aba de pedras.
	var weapon := ItemSystem.make_instance("espada_forjada", "raro", 1, rng)
	weapon["qualidade"] = "excelente"
	ItemSystem.add_item(state, weapon)
	ProfessionSystem.socket_stone(state, str(weapon["uid"]), "pedra_fogo")
	game.player.refresh_equipment()
	if tag == "coleta":
		# Perto da rocha de minerio, com prompt de interacao.
		for e in game.enemies:
			e.global_position = Vector3(90, 1, 90)
			e.set_physics_process(false)
		game.player.global_position = Vector3(-21.6, 0.1, -15.2)
		game.player.facing_yaw = atan2(-24.0 + 21.6, -18.0 + 15.2)
		game.player.rotation.y = game.player.facing_yaw
		game.cam_yaw = game.player.facing_yaw + PI
		game.camera.position = Vector3(-17.6, 3.1, -20.5)
		game.camera.look_at(Vector3(-23.2, 0.9, -16.8))
		game.set_process(false)
		for i in range(40):
			await process_frame
		# Reexibe o prompt (process desligado nao atualiza o botao).
		game.hud.interact_button.visible = true
		game.hud.interact_button.text = "⛏ Minerar"
		await process_frame
		_save(tag)
		return
	game.player.global_position = Vector3(1.6, 0.1, 13.5)
	game.camera.position = Vector3(1.6, 4.2, 22.5)
	game.camera.look_at(Vector3(1.2, 1.4, 8))
	game.toggle_professions(true)
	if tag == "fabricar":
		game.hud.professions_panel.mode = "fabricar"
		game.hud.professions_panel.result_label.text = \
			"⚒ Fabricou Espada Forjada (Excelente)!"
		game.hud.professions_panel.refresh()
	elif tag == "pedras":
		game.hud.professions_panel.mode = "pedras"
		game.hud.professions_panel.selected_equip_uid = str(weapon["uid"])
		game.hud.professions_panel.refresh()
	game.set_process(false)
	for i in range(45):
		await process_frame
	_save(tag)

func _save(tag: String) -> void:
	var suffix := ""
	if root.get_visible_rect().size.x < 1400:
		suffix = "_16x9"
	var out := OS.get_environment("HOME") + \
		"/workspace/etheria/screenshots/etheria_v08_" + tag + suffix + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
