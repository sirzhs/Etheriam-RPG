extends SceneTree
## Teste v0.10.0: Andar 3 — Montanhas de Drakmor. Portal 2<->3 com
## trava da missao do Guardiao da Floresta, mapa/inimigos/niveis,
## chefe em 3 fases com sopro telegrafado, missoes 4+2, coleta/baus,
## viagem rapida, clima/lua e save no andar.
## Rodar: godot --headless --path . -s tests/test_floor3.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["lobo_neve", "golem_gelo", "wyvern_jovem",
			"guardiao_drakmor"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 3: " + enemy_id)
	var boss_data := GameData.enemy_by_id("guardiao_drakmor")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 180.0,
		"Guardiao de Drakmor: elite, sopro e respawn longo")
	for item_id in ["pele_neve", "presa_gelo", "cristal_gelo",
			"escama_wyvern", "coracao_drakmor", "minerio_drakmor",
			"cristal_drakmor", "madeira_pinheiro", "flor_alpina",
			"manto_drakmor", "amuleto_drakmor", "elmo_drakmor"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 3: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	failures += _check(not ItemSystem.roll_drops("guardiao_drakmor",
		"espadachim", rng).is_empty(), "Guardiao de Drakmor sempre dropa")
	failures += _check(QuestSystem.main_chain3().size() == 4,
		"4 missoes principais do Andar 3")
	failures += _check(not QuestSystem.by_id("s8_caverna").is_empty()
		and not QuestSystem.by_id("s9_escamas").is_empty(),
		"2 missoes secundarias do Andar 3")
	for node_type in ["rocha_drakmor", "cristal_drakmor_no",
			"pinheiro_neve", "erva_montanha"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 3: " + node_type)
	# Escala de balanceamento nos niveis de zona 15-20.
	var wolf := Combat.enemy_stats(GameData.enemy_by_id("lobo_neve"), 15)
	var boss_stats := Combat.enemy_stats(boss_data, 20)
	failures += _check(float(wolf["hp"]) > 400.0
		and float(boss_stats["hp"]) > float(wolf["hp"]) * 3.0
		and float(boss_stats["dano"]) > float(wolf["dano"]),
		"escala 15-20: chefe bem acima dos lobos")
	# --- clima e lua (puros/deterministicos) -------------------------
	failures += _check(WeatherSystem.weather_for_floor(2, 1700000000)
		== "esporos", "clima Andar 2: esporos")
	var f3_weather := {}
	var f1_weather := {}
	for block in range(60):
		f3_weather[WeatherSystem.weather_for_floor(3,
			1700000000 + block * 10800)] = true
		f1_weather[WeatherSystem.weather_for_floor(1,
			1700000000 + block * 10800)] = true
	failures += _check(f3_weather.has("neve") and f3_weather.has("vento_frio"),
		"clima Andar 3: neve e vento frio alternam")
	failures += _check(f1_weather.has("chuva") and f1_weather.has("limpo"),
		"clima Andar 1: chuva ocasional")
	var new_moon := DayCycle.moon_phase_for_unix(947182440)
	var full_moon := DayCycle.moon_phase_for_unix(947182440 + 1275720)
	failures += _check(str(new_moon["nome"]) == "Lua nova"
		and float(new_moon["iluminacao"]) < 0.05
		and str(full_moon["nome"]) == "Lua cheia"
		and float(full_moon["iluminacao"]) > 0.95,
		"fase da lua: nova e cheia corretas")
	# --- cena: trava do portal 2 -> 3 --------------------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 70
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 40
	var done12 := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 16, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 900,
		"pocoes_hp": 8, "pocoes_mp": 6, "slimes_derrotados": 5,
		"materiais": {}, "pos": [530, 1, -70], "guardiao_derrotado": true,
		"abates": 90, "dominio": {"espadachim": 16, "xp": 1600},
		"andar": 2, "versao_save": 1,
		"missoes": {"ativas": {"f2_guardiao": 0}, "concluidas": done12}})
	await process_frame
	for _f in [2, 3]:
		game._ensure_floor(_f)  # v0.13.1: construcao sob demanda
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0}
	var boss: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 3:
			if int(e.zone_level) < 15 or int(e.zone_level) > 20:
				levels_ok = false
			if str(e.data["id"]) == "guardiao_drakmor":
				boss = e
	failures += _check(int(counts[1]) == 18 and int(counts[2]) == 17
		and int(counts[3]) == 17, "18 + 17 + 17 inimigos nos andares 1-3")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 20,
		"zonas do Andar 3 nos niveis 15-20, chefe 20")
	failures += _check(not game.floor_roots[3].visible
		and game.floor_roots[2].visible,
		"so o andar atual fica visivel/simula")
	game.player.global_position = game.floor2_info["portal3_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 2,
		"portal 2->3 selado antes da missao do Guardiao da Floresta")
	# Conclui a missao do Guardiao da Floresta: portal abre.
	game.player.state["missoes"]["concluidas"].append("f2_guardiao")
	game.player.state["missoes"]["ativas"].erase("f2_guardiao")
	game.player.state["guardiao_floresta_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 3
		and int(game.player.state["andar"]) == 3
		and game.player.global_position.x > 900.0,
		"portal 2->3 leva a Drakmor e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f3_chegada", "cadeia continua com a chegada a Drakmor")
	failures += _check(game.weather.current_weather in ["neve", "vento_frio"]
		and game.floor_roots[3].visible and not game.floor_roots[2].visible,
		"clima de neve/vento e so o Andar 3 visivel")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor3_info["npcs"]["dalia"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f3_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f3_cacada",
		"falar com Dalia conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "lobo_neve")
	failures += _check(QuestSystem.is_done(game.player.state, "f3_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f3_cristais",
		"cacada de lobos conclui e avanca a cadeia")
	# Coleta real num no de cristal da caverna.
	var crystal_before := ItemSystem.material_count(game.player.state,
		"cristal_drakmor")
	game.player.global_position = Vector3(948, 0.5, -24)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cristal_drakmor") > crystal_before,
		"no de cristal de Drakmor coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_drakmor", "comum", 6, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("minerio_drakmor", "comum", 5, rng))
	game._quest_event("coleta", "")
	var has_amulet := false
	for inst in game.player.state["inventario"]:
		if str(inst["id"]) == "amuleto_drakmor":
			has_amulet = true
	failures += _check(QuestSystem.is_done(game.player.state, "f3_cristais")
		and has_amulet
		and QuestSystem.current_main_id(game.player.state) == "f3_guardiao",
		"cristais+minerio concluem e dao o Amuleto de Drakmor")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s8_caverna")
	game.player.global_position = Vector3(946, 0.5, -30)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state, "s8_caverna"),
		"secundaria da caverna conclui ao explorar")
	var cave_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f3_caverna" and bool(point["descoberto"]):
			cave_discovered = true
	failures += _check(cave_discovered, "ponto de viagem da caverna descoberto")
	game.fast_travel("f3_acampamento")
	failures += _check(game.player.global_position.distance_to(
		Vector3(1000, 1, 60)) < 3.0 or not cave_discovered,
		"viagem rapida do Andar 3 (acampamento descoberto explorando)")
	game.accept_quest("s9_escamas")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("escama_wyvern", "comum", 6, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "s9_escamas"),
		"secundaria das escamas conclui com recompensa")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(991, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f3_acampamento" in
		game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau do acampamento abre e paga moedas")
	# --- chefe: fases, sopro e morte ---------------------------------
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.state = "chase"
	boss.slam_timer = 99.0
	boss.breath_timer = 99.0
	boss.hp = boss.max_hp * 0.6
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 2, "chefe entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3, "chefe entra na fase 3 a 30%")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null, "sopro gelado telegrafado em cone")
	var hp_before: float = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"sopro acerta quem fica no cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"sopro nao acerta fora do cone")
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	failures += _check(boss.dead
		and bool(game.player.state.get("guardiao_drakmor_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f3_guardiao")
		and boss.respawn_timer > 170.0,
		"matar o chefe conclui a cadeia e agenda respawn de 180s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f4_chegada",
		"cadeia continua para o Deserto de Sahr (v0.11.0)")
	# --- volta sempre livre + save no Andar 3 ------------------------
	game.player.global_position = game.floor3_info["portal_pos"] \
		+ Vector3(0, 1, -3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 2
		and game.player.global_position.x < 700.0,
		"portal de retorno 3->2 sempre livre")
	game.player.global_position = game.floor2_info["portal3_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 3, "ida de novo ao Andar 3")
	var state3: Dictionary = game.player.state.duplicate(true)
	state3["andar"] = 3
	state3["pos"] = [1000, 1, 60]
	game.start_game(state3)
	await process_frame
	failures += _check(game.current_floor == 3
		and game.player.global_position.x > 900.0
		and QuestSystem.is_done(game.player.state, "f3_guardiao"),
		"save do Andar 3 reabre em Drakmor com missoes")
	# Save antigo (v0.9) sem flags novas migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("guardiao_floresta_derrotado")
	old_state.erase("guardiao_drakmor_derrotado")
	old_state["andar"] = 2
	old_state["pos"] = [500, 1, 62]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 2
		and game.player.state.has("guardiao_floresta_derrotado"),
		"save antigo migra com flags padrao")
	if failures == 0:
		print("ETHERIA FLOOR3: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR3: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
