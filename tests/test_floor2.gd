extends SceneTree
## Teste v0.7.0: dados do Andar 2, portal ida/volta apos o Guardiao,
## inimigos/missoes/drops novos, save com andar e posicao.
## Rodar: godot --headless --path . -s tests/test_floor2.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	for enemy_id in ["espirito_lumen", "cogumelo_brilhante", "raposa_musgo",
			"guardiao_floresta"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 2: " + enemy_id)
	failures += _check(bool(GameData.enemy_by_id("guardiao_floresta").get("elite", false)),
		"Guardiao da Floresta e elite")
	for item_id in ["essencia_lumen", "esporo_brilhante", "pelo_musgo",
			"coracao_floresta", "manto_lumen", "amuleto_lumen"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 2: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	failures += _check(not ItemSystem.roll_drops("guardiao_floresta",
		"espadachim", rng).is_empty(), "Guardiao da Floresta sempre dropa")
	failures += _check(QuestSystem.main_chain2().size() == 4,
		"4 missoes principais do Andar 2")
	# Escala dos novos inimigos nos niveis de zona.
	var spirit := Combat.enemy_stats(GameData.enemy_by_id("espirito_lumen"), 10)
	failures += _check(float(spirit["hp"]) > 200.0
		and float(spirit["def_mag"]) > float(spirit["def_fis"]),
		"espirito resiste a magia, fraco ao fisico")
	# Cena: portal apos derrotar o Guardiao, ida e volta.
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 40
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 9, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 500,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 5,
		"materiais": {}, "pos": [0, 1, -28], "guardiao_derrotado": true,
		"abates": 20, "dominio": {"espadachim": 9, "xp": 864},
		"andar": 1, "versao_save": 1})
	game._ensure_floor(2)  # v0.13.1: construcao sob demanda
	var f1_enemies := 0
	var f2_enemies := 0
	for e in game.enemies:
		if int(e.floor_id) == 1:
			f1_enemies += 1
		elif int(e.floor_id) == 2:
			f2_enemies += 1
	failures += _check(f1_enemies == 18 and f2_enemies == 17,
		"18 inimigos Andar 1 + 17 Andar 2")
	failures += _check(game.current_floor == 1, "comeca no Andar 1")
	game.player.global_position = game.world_info["portal_pos"] + Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 2
		and int(game.player.state["andar"]) == 2
		and game.player.global_position.x > 400.0,
		"portal leva a Floresta de Lumen e salva o andar")
	failures += _check(QuestSystem.is_done(game.player.state, "m7_portal"),
		"missao do portal concluida na viagem")
	failures += _check(QuestSystem.current_main_id(game.player.state) == "f2_mira_lia",
		"cadeia continua com Lia no acampamento")
	# Volta pelo portal do Andar 2.
	game.player.global_position = game.floor2_info["portal_pos"] + Vector3(0, 1, -3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 1
		and game.player.global_position.x < 100.0,
		"portal de retorno traz ao Vale")
	# Save no Andar 2 reabre no Andar 2.
	var state2: Dictionary = game.player.state.duplicate(true)
	state2["andar"] = 2
	state2["pos"] = [500, 1, 62]
	game.start_game(state2)
	await process_frame
	failures += _check(game.current_floor == 2
		and game.player.global_position.x > 400.0,
		"save do Andar 2 reabre na floresta")
	if failures == 0:
		print("ETHERIA FLOOR2: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR2: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
