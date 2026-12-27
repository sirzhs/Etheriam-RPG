extends SceneTree
## Capturas v0.4.0: inventario/equipamentos/detalhe + mago com cajado.
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_inventario.gd -- inventario
## Tags: inventario | detalhe | mago

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "inventario"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 10.5
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var class_id := "mago_elemental" if tag == "mago" else "espadachim"
	var c := GameData.class_by_id(class_id)
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({"nome": "Leon", "classe": class_id, "raca": "humano",
		"level": 12, "xp": 40, "attrs": attrs, "unspent": 5, "moedas": 340,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 3,
		"materiais": {"Gelatina de Slime": 6, "Pele de Lobo": 3},
		"pos": [0, 1, 16], "guardiao_derrotado": false, "abates": 9,
		"dominio": {}, "andar": 1, "versao_save": 1})
	# Mochila cheia de exemplos bonitos (raridades variadas).
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for spec in [["ombreiras_vale", "raro"], ["luvas_vale", "incomum"],
			["colar_lumen", "epico"], ["anel_precisao", "raro"],
			["reliquia_guardiao", "lendario"], ["cinto_aventureiro", "incomum"],
			["escudo_vale", "raro"], ["fragmento_guardiao", "comum"],
			["presa_lobo", "comum"], ["erva_curativa", "comum"]]:
		var inst := ItemSystem.make_instance(str(spec[0]), str(spec[1]),
			3 if str(spec[0]) in ["fragmento_guardiao", "presa_lobo", "erva_curativa"] else 1, rng)
		if str(spec[0]) == "reliquia_guardiao":
			inst["aprimoramento"] = 7
		ItemSystem.add_item(game.player.state, inst)
	game.player.refresh_equipment()
	if tag == "mago":
		game.hud.visible = false
		var slime: Node3D = game.enemies[0]
		slime.global_position = Vector3(7, 0.1, 17)
		game.player.global_position = Vector3(0, 0.1, 24)
		game.player.facing_yaw = atan2(slime.global_position.x - game.player.global_position.x,
			slime.global_position.z - game.player.global_position.z)
		game.player.rotation.y = game.player.facing_yaw
		game.camera.position = Vector3(-5.5, 4.0, 32)
		game.camera.look_at(Vector3(3.2, 1.1, 19))
		await physics_frame
		game.player.try_attack()
		await create_timer(0.16).timeout
		_save(tag)
		return
	game.player.global_position = Vector3(1.6, 0.1, 13.5)
	game.camera.position = Vector3(1.6, 4.2, 22.5)
	game.camera.look_at(Vector3(1.2, 1.4, 8))
	game.toggle_inventory(true)
	if tag == "detalhe":
		for inst in game.player.state["inventario"]:
			if str(inst["id"]) == "reliquia_guardiao":
				game.hud.inventory_panel.selected_uid = str(inst["uid"])
		game.hud.inventory_panel.refresh()
	game.set_process(false)
	for i in range(45):
		await process_frame
	_save(tag)

func _save(tag: String) -> void:
	var suffix := ""
	if root.get_visible_rect().size.x < 1400:
		suffix = "_16x9"
	var out := OS.get_environment("HOME") + "/workspace/etheria/screenshots/etheria_v04_" + tag + suffix + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
