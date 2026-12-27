extends SceneTree
## Capturas v0.4.1: combate com nome+nivel e numeros de dano, tela de
## status (pausa) com faixa de dano/critico/defesa e painel de level up.
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_combate.gd -- combate
## Tags: combate | status | levelup

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "combate"
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.day_cycle.debug_hour = 10.5
	game.day_cycle.set_process(false)
	game.day_cycle._update()
	var c := GameData.class_by_id("mago_elemental")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["inteligencia"] = int(attrs["inteligencia"]) + 45  # foco Nv. 10
	game.start_game({"nome": "Leon", "classe": "mago_elemental", "raca": "humano",
		"level": 10, "xp": 120, "attrs": attrs, "unspent": 5, "moedas": 340,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 3,
		"materiais": {"Gelatina de Slime": 6},
		"pos": [0, 1, 16], "guardiao_derrotado": false, "abates": 9,
		"dominio": {}, "andar": 1, "versao_save": 1})
	game.player.global_position = Vector3(0, 0.1, 38)
	game.player.facing_yaw = PI
	game.player.rotation.y = PI
	# Slime e lobo na frente, com nome+nivel e barra de HP.
	var slime: Node3D = game.enemies[0]
	slime.global_position = Vector3(-2.6, 0.1, 32.5)
	slime.set_physics_process(false)
	var wolf: Node3D = game.enemies[10]
	wolf.global_position = Vector3(2.9, 0.1, 31.5)
	wolf.set_physics_process(false)
	game.camera.position = Vector3(0, 4.6, 45.5)
	game.camera.look_at(Vector3(0, 1.0, 32))
	if tag == "status":
		game.hud.refresh_pause()
		game.hud.pause_panel.visible = true
		game.hud._pop_in(game.hud.pause_panel)
	elif tag == "levelup":
		game.hud.show_level_up("Nível 11!  +5 pontos de atributo\nHP máx +9 · MP máx +3 · Vigor +1\nDano 57–69 (era 54–66) · Defesa −28%")
	else:
		slime.take_damage(18.0, game.player.global_position, true)
		wolf.take_damage(42.0, game.player.global_position, false)
		game.player.try_attack()
		await create_timer(0.18).timeout
	game.set_process(false)
	for i in range(8):
		await process_frame
	if tag == "combate":
		game.spawn_damage_number(slime.global_position + Vector3(0, 1.9, 0),
			87, Color(1, 0.72, 0.18), "CRÍTICO ")
		game.spawn_damage_number(wolf.global_position + Vector3(0, 1.9, 0),
			54, Color(1, 0.95, 0.6))
		for i in range(4):
			await process_frame
	_save(tag)

func _save(tag: String) -> void:
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v041_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
