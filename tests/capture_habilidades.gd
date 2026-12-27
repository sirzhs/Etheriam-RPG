extends SceneTree
## Capturas v0.5.0: arvore de habilidades, especializacao e HUD com os
## 6 espacos funcionais. Tags: arvore | especializacao | hud
## Uso: xvfb-run godot --path . --resolution 1600x720 -s tests/capture_habilidades.gd -- arvore

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tag := str(args[0]) if args.size() > 0 else "arvore"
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
	attrs["forca"] = int(attrs["forca"]) + 45
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 10, "xp": 120, "attrs": attrs, "unspent": 0, "moedas": 340,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 3,
		"materiais": {}, "pos": [0, 1, 16], "guardiao_derrotado": false,
		"abates": 9, "dominio": {"espadachim": 12, "xp": 1452},
		"andar": 1, "versao_save": 1})
	for skill_id in ["espadachim_lamina_giratoria", "espadachim_fio_perfeito",
			"espadachim_postura_guarda", "espadachim_passo_vento",
			"espadachim_foco_letal"]:
		SkillSystem.learn(game.player.state, skill_id)
	SkillSystem.choose_specialization(game.player.state, "espadachim_spec1")
	game.player.refresh_skills()
	game.hud.refresh_skill_slots()
	game.player.global_position = Vector3(0, 0.1, 38)
	game.camera.position = Vector3(0, 4.6, 45.5)
	game.camera.look_at(Vector3(0, 1.0, 32))
	if tag in ["arvore", "especializacao"]:
		game.toggle_skills(true)
		if tag == "especializacao":
			game.hud.skills_panel.tree = "especializacao"
			game.hud.skills_panel.refresh()
	else:
		game.player.try_skill_slot(3)  # escudo
		game.player.try_skill_slot(5)  # assinatura
	game.set_process(false)
	for i in range(20):
		await process_frame
	var out := OS.get_environment("HOME") \
		+ "/workspace/etheria/screenshots/etheria_v05_" + tag + ".png"
	root.get_texture().get_image().save_png(out)
	print("CAPTURA OK: ", out, " ", root.get_visible_rect().size)
	quit(0)
