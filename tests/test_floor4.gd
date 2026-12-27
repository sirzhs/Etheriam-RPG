extends SceneTree
## Teste v0.11.0: Andar 4 — Deserto de Sahr. Portal 3<->4 com trava da
## missao do Guardiao de Drakmor, portal do Andar 5 selado (despertar),
## mapa/inimigos/niveis, comportamentos (circulo do escorpiao, maldicao
## da mumia, mergulho do verme), chefe esfinge em 3 fases com
## tempestade telegrafada, missoes 4+2, coleta/baus/receitas, viagem
## rapida, clima de calor/areia e save no andar.
## Rodar: godot --headless --path . -s tests/test_floor4.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["escorpiao_areia", "mumia_guardia", "verme_dunas",
			"guardiao_sahr"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 4: " + enemy_id)
	var boss_data := GameData.enemy_by_id("guardiao_sahr")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 210.0,
		"Guardiao de Sahr: elite, tempestade e respawn longo")
	for item_id in ["ferrao_escorpiao", "carapaca_areia", "bandagem_antiga",
			"amuleto_mumia", "dente_verme", "couro_verme", "coracao_sahr",
			"cristal_sahr", "fruta_cacto", "agua_cacto", "erva_deserto",
			"tamara_dourada", "madeira_tamareira", "manto_sahr",
			"amuleto_sahr", "elmo_sahr", "suco_oasis"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 4: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for enemy_id in ["escorpiao_areia", "mumia_guardia", "verme_dunas",
			"guardiao_sahr"]:
		failures += _check(not ItemSystem.roll_drops(enemy_id,
			"mago_elemental", rng).is_empty(),
			"drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain4().size() == 4,
		"4 missoes principais do Andar 4")
	failures += _check(not QuestSystem.by_id("s10_miragem").is_empty()
		and not QuestSystem.by_id("s11_bandagens").is_empty(),
		"2 missoes secundarias do Andar 4")
	for node_type in ["cacto_sahr", "cristal_sahr_no", "erva_deserto_no",
			"palmeira_sahr"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 4: " + node_type)
	# Receitas novas usando materiais de Sahr.
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_sahr", "r_amuleto_sahr", "r_elmo_sahr",
			"r_suco_oasis", "r_elixir_sahr"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 21-25.
	var scorpion := Combat.enemy_stats(GameData.enemy_by_id("escorpiao_areia"), 21)
	var boss_stats := Combat.enemy_stats(boss_data, 25)
	failures += _check(float(scorpion["hp"]) > 500.0
		and float(boss_stats["hp"]) > float(scorpion["hp"]) * 3.0
		and float(boss_stats["dano"]) > float(scorpion["dano"]),
		"escala 21-25: chefe bem acima dos escorpioes")
	# --- clima do deserto (puro/deterministico) ----------------------
	var f4_weather := {}
	for block in range(60):
		f4_weather[WeatherSystem.weather_for_floor(4,
			1700000000 + block * 10800)] = true
	failures += _check(f4_weather.has("calor")
		and f4_weather.has("tempestade_areia"),
		"clima Andar 4: calor e tempestade de areia alternam")
	failures += _check(str(WeatherSystem.weather_info("calor")["nome"]) == "Calor"
		and str(WeatherSystem.weather_info("tempestade_areia")["nome"])
			== "Tempestade de areia",
		"clima Andar 4: nomes no HUD")
	# --- cena: trava do portal 3 -> 4 --------------------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 95
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 55
	var done123 := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 21, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 1500,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 5,
		"materiais": {}, "pos": [1034, 1, -70], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"abates": 160, "dominio": {"espadachim": 21, "xp": 2600},
		"andar": 3, "versao_save": 1,
		"missoes": {"ativas": {"f3_guardiao": 0}, "concluidas": done123}})
	await process_frame
	for _f in [2, 3, 4]:
		game._ensure_floor(_f)  # v0.13.1: construcao sob demanda
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0}
	var boss: Node3D = null
	var scorpion_e: Node3D = null
	var mummy_e: Node3D = null
	var worm_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 4:
			if int(e.zone_level) < 21 or int(e.zone_level) > 25:
				levels_ok = false
			match str(e.data["id"]):
				"guardiao_sahr":
					boss = e
				"escorpiao_areia":
					if scorpion_e == null:
						scorpion_e = e
				"mumia_guardia":
					if mummy_e == null:
						mummy_e = e
				"verme_dunas":
					if worm_e == null:
						worm_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[2]) == 17
		and int(counts[3]) == 17 and int(counts[4]) == 17,
		"18 + 17 + 17 + 17 inimigos nos andares 1-4")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 25,
		"zonas do Andar 4 nos niveis 21-25, chefe 25")
	failures += _check(not game.floor_roots[4].visible
		and game.floor_roots[3].visible,
		"so o andar atual fica visivel/simula")
	game.player.global_position = game.floor3_info["portal4_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 3,
		"portal 3->4 selado antes da missao do Guardiao de Drakmor")
	# Conclui a missao do Guardiao de Drakmor: portal abre.
	game.player.state["missoes"]["concluidas"].append("f3_guardiao")
	game.player.state["missoes"]["ativas"].erase("f3_guardiao")
	game.player.state["guardiao_drakmor_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 4
		and int(game.player.state["andar"]) == 4
		and game.player.global_position.x > 1400.0,
		"portal 3->4 leva a Sahr e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f4_chegada", "cadeia continua com a chegada a Sahr")
	failures += _check(game.weather.current_weather in ["calor", "tempestade_areia"]
		and game.floor_roots[4].visible and not game.floor_roots[3].visible,
		"clima de calor/areia e so o Andar 4 visivel")
	failures += _check(game.floor_name(4) == "Deserto de Sahr"
		and game.active_world_info()["npcs"].size() == 3
		and game.active_world_info()["portals"].size() == 2,
		"nome do andar, 3 NPCs e 2 portais (volta + Andar 5)")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor4_info["npcs"]["amira"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f4_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f4_cacada",
		"falar com Amira conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "escorpiao_areia")
	failures += _check(QuestSystem.is_done(game.player.state, "f4_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f4_cristais",
		"cacada de escorpioes conclui e avanca a cadeia")
	# Coleta real num cacto do oasis (fruta/agua + XP de profissao).
	var fruit_before := ItemSystem.material_count(game.player.state,
		"fruta_cacto")
	game.player.global_position = Vector3(1488, 0.5, 38)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"fruta_cacto") > fruit_before,
		"cacto do oasis coleta fruta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_sahr", "comum", 6, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("fruta_cacto", "comum", 5, rng))
	game._quest_event("coleta", "")
	var has_amulet := false
	for inst in game.player.state["inventario"]:
		if str(inst["id"]) == "amuleto_sahr":
			has_amulet = true
	failures += _check(QuestSystem.is_done(game.player.state, "f4_cristais")
		and has_amulet
		and QuestSystem.current_main_id(game.player.state) == "f4_guardiao",
		"cristais+frutas concluem e dao o Amuleto de Sahr")
	# Fabricacao com materiais novos (suco do oasis, sempre produz).
	ProfessionSystem.learn(game.player.state, "cozinheiro")
	ProfessionSystem.gain_xp(game.player.state, "cozinheiro", 300)
	for mat_id in ["fruta_cacto", "tamara_dourada", "agua_cacto"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 3, rng))
	var craft := ProfessionSystem.craft(game.player.state, "r_suco_oasis", rng)
	failures += _check(bool(craft.get("ok", false)),
		"receita do suco do oasis fabrica com materiais de Sahr")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s10_miragem")
	game.player.global_position = Vector3(1490, 0.5, -50)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state, "s10_miragem"),
		"secundaria da miragem conclui ao explorar")
	var mirage_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f4_miragem" and bool(point["descoberto"]):
			mirage_discovered = true
	failures += _check(mirage_discovered,
		"ponto de viagem da miragem descoberto")
	game.player.global_position = Vector3(1500, 0.5, 60)
	game._check_discovery()
	game.fast_travel("f4_oasis")
	failures += _check(game.player.global_position.distance_to(
		Vector3(1500, 1, 60)) < 3.0,
		"viagem rapida do Andar 4 (oasis descoberto explorando)")
	game.accept_quest("s11_bandagens")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("bandagem_antiga", "comum", 6, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "s11_bandagens"),
		"secundaria das bandagens conclui com recompensa")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(1491, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f4_oasis" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau do oasis abre e paga moedas")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Mumia: maldicao magica a distancia.
	game.player.global_position = mummy_e.global_position + Vector3(0, 0.5, 7)
	mummy_e.state = "chase"
	mummy_e.curse_timer = 0.01
	var hp_before: float = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"mumia amaldiçoa a distancia (dano magico)")
	# Verme: mergulha, desliza e emerge com dano em area.
	game.player.hp = game.player.max_hp()
	game.player.global_position = worm_e.global_position + Vector3(0, 0.5, 8)
	worm_e.state = "chase"
	worm_e.burrow_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(worm_e.burrowed > 0.0,
		"verme mergulha na areia")
	hp_before = game.player.hp
	game.player.global_position = worm_e.global_position + Vector3(0, 0.5, 1.5)
	worm_e.burrowed = 0.01
	await physics_frame
	await physics_frame
	failures += _check(worm_e.burrowed <= 0.0 and game.player.hp < hp_before,
		"verme emerge perto e acerta em area")
	# Escorpiao: circula em vez de ir reto quando a picada recarrega.
	game.player.global_position = scorpion_e.global_position + Vector3(0, 0.5, 3.2)
	scorpion_e.state = "chase"
	scorpion_e.attack_cooldown = 0.8
	await physics_frame
	failures += _check(absf(scorpion_e.velocity.x) > 0.5,
		"escorpiao circula o jogador antes de picar")
	# --- chefe: fases, tempestade e morte ----------------------------
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.state = "chase"
	boss.slam_timer = 99.0
	boss.breath_timer = 99.0
	boss.hp = boss.max_hp * 0.6
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 2, "esfinge entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3, "esfinge entra na fase 3 a 30%")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"tempestade de areia telegrafada em cone")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"tempestade acerta quem fica no cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"tempestade nao acerta fora do cone")
	# Portal do Andar 5 selado antes do guardiao.
	game.player.global_position = game.floor4_info["portal5_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 4,
		"portal do Andar 5 selado antes do Guardiao de Sahr")
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	failures += _check(boss.dead
		and bool(game.player.state.get("guardiao_sahr_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f4_guardiao")
		and boss.respawn_timer > 200.0,
		"matar a esfinge conclui a cadeia e agenda respawn de 210s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f5_chegada",
		"rastreador segue para o Pantano das Sombras (v0.12.0)")
	# Portal do Andar 5 abre apos o Guardiao de Sahr (v0.12.0).
	game.player.global_position = game.floor4_info["portal5_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5,
		"portal do Andar 5 abre apos o Guardiao de Sahr")
	# Volta livre ao Andar 4 para o restante do teste.
	game.player.global_position = game.floor5_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 4,
		"portal de retorno 5->4 sempre livre")
	# --- volta sempre livre + save no Andar 4 ------------------------
	game.player.global_position = game.floor4_info["portal_pos"] \
		+ Vector3(0, 1, -3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 3
		and game.player.global_position.x > 900.0
		and game.player.global_position.x < 1400.0,
		"portal de retorno 4->3 sempre livre")
	game.player.global_position = game.floor3_info["portal4_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 4, "ida de novo ao Andar 4")
	var state4: Dictionary = game.player.state.duplicate(true)
	state4["andar"] = 4
	state4["pos"] = [1500, 1, 60]
	game.start_game(state4)
	await process_frame
	failures += _check(game.current_floor == 4
		and game.player.global_position.x > 1400.0
		and QuestSystem.is_done(game.player.state, "f4_guardiao"),
		"save do Andar 4 reabre em Sahr com missoes")
	# Save antigo (v0.10) sem flags novas migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("guardiao_sahr_derrotado")
	old_state["andar"] = 3
	old_state["pos"] = [1000, 1, 60]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 3
		and game.player.state.has("guardiao_sahr_derrotado"),
		"save antigo migra com flags padrao")
	if failures == 0:
		print("ETHERIA FLOOR4: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR4: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
