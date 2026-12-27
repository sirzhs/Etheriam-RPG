extends SceneTree
## Teste v0.14.0: Andar 7 — Arquipelago Celeste. Portal 6<->7 com
## trava da missao do Guardiao de Ignis, portal do Andar 8 selado
## (hook), ilhas/pontes/correntes de vento com empurrao gentil,
## protecao de queda sem perda, mapa/inimigos/niveis 36-40,
## comportamentos (mergulho da harpia celeste, golpe telegrafado do
## golem de nuvem, rajada do espirito do vento), Guardiao Celeste
## (serafim) em 3 fases com sopro de vento e redemoinhos
## telegrafados, missoes 4+2, coleta/baus/receitas, viagem rapida,
## clima de vento/penas, save no andar e migracao de save antigo.
## Boot continua leve: so o Andar 1 e construido no titulo.
## Rodar: godot --headless --path . -s tests/test_floor7.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["harpia_celeste", "golem_nuvem",
			"espirito_vento", "guardiao_celeste"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 7: " + enemy_id)
	var boss_data := GameData.enemy_by_id("guardiao_celeste")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 300.0,
		"Guardiao Celeste: elite, sopro de vento e respawn longo")
	for item_id in ["pena_celeste", "nucleo_nuvem", "essencia_vento",
			"coracao_celeste", "cristal_celeste", "erva_celeste",
			"madeira_celeste", "nuvem_solidificada", "cha_celeste",
			"manto_celeste", "amuleto_celeste", "elmo_celeste"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 7: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 14
	for enemy_id in ["harpia_celeste", "golem_nuvem",
			"espirito_vento", "guardiao_celeste"]:
		var got_drop := false
		for attempt in range(20):
			if not ItemSystem.roll_drops(enemy_id,
					"mago_elemental", rng).is_empty():
				got_drop = true
				break
		failures += _check(got_drop, "drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain7().size() == 4,
		"4 missoes principais do Andar 7")
	failures += _check(not QuestSystem.by_id("s16_pena").is_empty()
		and not QuestSystem.by_id("s17_observatorio").is_empty(),
		"2 missoes secundarias do Andar 7")
	for node_type in ["cristal_celeste_no", "erva_celeste_no",
			"arvore_celeste", "nuvem_no"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 7: " + node_type)
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_celeste", "r_amuleto_celeste",
			"r_elmo_celeste", "r_cha_celeste", "r_elixir_celeste"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 36-40.
	var harpy_stats := Combat.enemy_stats(
		GameData.enemy_by_id("harpia_celeste"), 36)
	var boss_stats := Combat.enemy_stats(boss_data, 40)
	failures += _check(float(harpy_stats["hp"]) > 700.0
		and float(boss_stats["hp"]) > float(harpy_stats["hp"]) * 3.0
		and float(boss_stats["dano"]) > float(harpy_stats["dano"]),
		"escala 36-40: guardiao bem acima das harpias")
	# --- clima do Celeste (puro/deterministico) ----------------------
	var f7_weather := {}
	for block in range(60):
		f7_weather[WeatherSystem.weather_for_floor(7,
			1700000000 + block * 10800)] = true
	failures += _check(f7_weather.has("vento_celeste")
		and f7_weather.has("penas"),
		"clima Andar 7: vento celeste e penas alternam")
	failures += _check(str(WeatherSystem.weather_info("vento_celeste")["nome"])
			== "Vento celeste"
		and str(WeatherSystem.weather_info("penas")["nome"])
			== "Penas ao vento",
		"clima Andar 7: nomes no HUD")
	# --- cena: boot leve + trava do portal 6 -> 7 --------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	failures += _check(game.enemies.size() == 18
		and not game.built_floors.has(7),
		"boot constroi so o Andar 1 (Andar 7 sob demanda)")
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 170
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 100
	var done := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais", "f3_guardiao", "f4_chegada",
		"f4_cacada", "f4_cristais", "f4_guardiao", "f5_chegada",
		"f5_cacada", "f5_lotus", "f5_guardia", "f6_chegada",
		"f6_cacada", "f6_montaria"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 36, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 4000,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 5,
		"materiais": {}, "pos": [2508, 1, -74], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 380, "dominio": {"espadachim": 36, "xp": 5200},
		"andar": 6, "versao_save": 1,
		"missoes": {"ativas": {"f6_guardiao": 0}, "concluidas": done}})
	await process_frame
	for _f in [2, 3, 4, 5, 6, 7]:
		game._ensure_floor(_f)
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0}
	var boss: Node3D = null
	var harpy_e: Node3D = null
	var golem_e: Node3D = null
	var spirit_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 7:
			if int(e.zone_level) < 36 or int(e.zone_level) > 40:
				levels_ok = false
			match str(e.data["id"]):
				"guardiao_celeste":
					boss = e
				"harpia_celeste":
					if harpy_e == null:
						harpy_e = e
				"golem_nuvem":
					if golem_e == null:
						golem_e = e
				"espirito_vento":
					if spirit_e == null:
						spirit_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[7]) == 17
		and game.enemies.size() == 120,
		"120 inimigos nos andares 1-7 (17 no Celeste)")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 40,
		"zonas do Andar 7 nos niveis 36-40, guardiao 40")
	failures += _check(not game.floor_roots[7].visible
		and game.floor_roots[6].visible,
		"so o andar atual fica visivel/simula")
	game.player.global_position = game.floor6_info["portal7_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6,
		"portal 6->7 selado antes da missao do Guardiao de Ignis")
	game.player.state["missoes"]["concluidas"].append("f6_guardiao")
	game.player.state["missoes"]["ativas"].erase("f6_guardiao")
	game.player.state["guardiao_ignis_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7
		and int(game.player.state["andar"]) == 7
		and game.player.global_position.x > 2900.0,
		"portal 6->7 leva ao Arquipelago e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f7_chegada", "cadeia continua com a chegada ao Celeste")
	failures += _check(game.weather.current_weather in ["vento_celeste", "penas"]
		and game.floor_roots[7].visible and not game.floor_roots[6].visible,
		"clima de vento/penas e so o Andar 7 visivel")
	failures += _check(game.floor_name(7) == "Arquipélago Celeste"
		and game.active_world_info()["npcs"].size() == 4
		and game.active_world_info()["portals"].size() == 2
		and game.active_world_info()["islands"].size() == 9
		and game.active_world_info()["bridges"].size() == 8
		and game.active_world_info()["wind_zones"].size() == 6,
		"nome, 4 NPCs, 2 portais, 9 ilhas, 8 pontes, 6 correntes")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor7_info["npcs"]["aurora"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f7_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f7_cacada",
		"falar com Aurora conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "harpia_celeste")
	failures += _check(QuestSystem.is_done(game.player.state, "f7_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f7_cristais",
		"cacada de harpias celestes conclui e avanca a cadeia")
	# Coleta real num cristal celeste da ilha dos cristais.
	var crystal_before := ItemSystem.material_count(game.player.state,
		"cristal_celeste")
	game.player.global_position = Vector3(2948, 0.5, -28)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cristal_celeste") > crystal_before,
		"cristal celeste coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_celeste", "comum", 5, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("erva_celeste", "comum", 4, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "f7_cristais")
		and QuestSystem.current_main_id(game.player.state) == "f7_guardiao",
		"coleta dos farois conclui e avanca para o Guardiao")
	# Fabricacao com materiais novos.
	ProfessionSystem.learn(game.player.state, "artesao")
	ProfessionSystem.gain_xp(game.player.state, "artesao", 900)
	for mat_id in ["cristal_celeste", "essencia_vento", "fibra_vegetal"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 4, rng))
	var craft := ProfessionSystem.craft(game.player.state,
		"r_amuleto_celeste", rng)
	failures += _check(bool(craft.get("ok", false))
		and ItemSystem.material_count(game.player.state,
			"amuleto_celeste") >= 1,
		"receita do amuleto fabrica com materiais do Celeste")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s17_observatorio")
	game.player.global_position = Vector3(3048, 0.5, 16)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state,
		"s17_observatorio"),
		"secundaria do observatorio conclui ao explorar")
	var obs_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f7_observatorio" and bool(point["descoberto"]):
			obs_discovered = true
	failures += _check(obs_discovered,
		"ponto de viagem do observatorio descoberto")
	game.player.global_position = Vector3(3000, 0.5, 58)
	game._check_discovery()
	game.fast_travel("f7_vila")
	failures += _check(game.player.global_position.distance_to(
		Vector3(3000, 1, 58)) < 3.0,
		"viagem rapida do Andar 7 (vila descoberta explorando)")
	game.accept_quest("s16_pena")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("pena_celeste", "comum", 6, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "s16_pena"),
		"secundaria das penas conclui com recompensa")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(2991, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f7_vila" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau da vila abre e paga moedas")
	# --- correntes de vento + protecao de queda ----------------------
	# Corrente da ponte vila->correntes empurra para o norte (-Z).
	var push: Vector3 = game._wind_push_at(Vector3(3000, 1, 33))
	failures += _check(push.z < -1.0 and absf(push.x) < 0.01,
		"corrente da ponte empurra gentilmente a favor do caminho")
	failures += _check(game._wind_push_at(Vector3(3000, 1, 58)) == Vector3.ZERO,
		"fora das correntes nao ha empurrao")
	game.player.global_position = Vector3(3000, 0.5, 33)
	game._update_celeste(0.016)
	failures += _check(game.player.external_push.z < -1.0,
		"jogador na ponte recebe o empurrao da corrente")
	# Cair da ilha: volta ao ponto seguro, sem dano nem perda.
	game.player.hp = game.player.max_hp() * 0.8
	var hp_before: float = game.player.hp
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(3024, -8, 15)
	game._update_celeste(0.016)
	failures += _check(game.player.global_position.y > -1.0
		and game.player.hp == hp_before
		and int(game.player.state["moedas"]) == coins_before,
		"queda devolve a ilha segura sem dano nem perda")
	failures += _check(game.player.global_position.distance_to(
		Vector3(3024, 1, 15)) < 3.0,
		"ponto seguro e o meio da ponte mais proxima")
	# Inimigo que cai volta ao ninho com o HP que tinha.
	harpy_e.hp = harpy_e.max_hp * 0.5
	harpy_e.global_position = harpy_e.home + Vector3(30, -20, 0)
	await physics_frame
	await physics_frame
	failures += _check(harpy_e.global_position.distance_to(harpy_e.home) < 2.0
		and harpy_e.hp == harpy_e.max_hp * 0.5,
		"inimigo que cai volta ao ninho sem curar")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Harpia celeste: voa pairando e mergulha.
	game.player.global_position = harpy_e.global_position + Vector3(0, 0.5, 8)
	harpy_e.state = "chase"
	harpy_e.swoop_timer = 0.01
	harpy_e.swoop_time = 0.0
	await physics_frame
	await physics_frame
	failures += _check(harpy_e.swoop_time > 0.0
		or harpy_e.velocity.length() > 7.0,
		"harpia celeste mergulha em direcao ao jogador")
	failures += _check(harpy_e.body_root.position.y > 0.3,
		"harpia celeste voa acima do chao")
	# Golem de nuvem: golpe pesado telegrafado + empurrao.
	game.player.hp = game.player.max_hp()
	game.player.global_position = golem_e.global_position + Vector3(0, 0.5, 3)
	golem_e.state = "chase"
	golem_e.slam_timer = 0.01
	golem_e.slam_telegraph = 0.0
	await physics_frame
	await physics_frame
	failures += _check(golem_e.slam_telegraph > 0.0
		and golem_e.slam_ring != null,
		"golem de nuvem telegrafa o golpe pesado")
	hp_before = game.player.hp
	golem_e.slam_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"golpe do golem acerta quem fica no circulo")
	# Espirito do vento: rajada com dano magico + empurrao.
	game.player.hp = game.player.max_hp()
	game.player.global_position = spirit_e.global_position + Vector3(0, 0.5, 7)
	spirit_e.state = "chase"
	spirit_e.spit_timer = 0.01
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before
		and game._gust_timer > 0.0,
		"espirito do vento sopra rajada que empurra")
	# --- guardiao: fases, sopro, redemoinho e morte ------------------
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.state = "chase"
	boss.slam_timer = 99.0
	boss.breath_timer = 99.0
	boss.pool_timer = 99.0
	boss.hp = boss.max_hp * 0.6
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 2, "guardiao entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3, "guardiao entra na fase 3 a 30%")
	failures += _check(boss.body_root.position.y > 0.3,
		"serafim paira sobre a arena")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"sopro de vento telegrafado")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before
		and game._gust_timer > 0.0,
		"sopro de vento acerta e empurra quem fica no cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"sopro de vento nao acerta fora da area")
	game._clear_dynamic_pools()
	# Redemoinho telegrafado sob o jogador empurra para fora.
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.pool_timer = 0.01
	boss.breath_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(boss.pool_telegraph > 0.0
		and boss.pool_marker != null,
		"redemoinho telegrafado sob o jogador")
	boss.pool_telegraph = 0.01
	await physics_frame
	await physics_frame
	var boss_wind := false
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "vento":
			boss_wind = true
	failures += _check(boss_wind, "redemoinho surge apos o telegrafo")
	game.player.global_position = boss.pool_pos + Vector3(1.5, 0.5, 0)
	game._update_celeste(0.016)
	failures += _check(game.player.external_push.length() > 1.5,
		"redemoinho empurra o jogador para fora do circulo")
	game._clear_dynamic_pools()
	# Portal do Andar 8 selado antes do guardiao.
	game.player.global_position = game.floor7_info["portal8_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7,
		"portal do Andar 8 selado antes do Guardiao")
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	failures += _check(boss.dead
		and bool(game.player.state.get("guardiao_celeste_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f7_guardiao")
		and boss.respawn_timer > 290.0,
		"matar o guardiao conclui a cadeia e agenda respawn de 300s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f8_chegada",
		"cadeia continua com a chegada ao Reino Esquecido (v0.15.0)")
	# Portal do Andar 8 abre apos o guardiao (v0.15.0); volta livre.
	game.player.global_position = game.floor7_info["portal8_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8
		and game.player.global_position.x > 3400.0,
		"portal do Andar 8 abre apos o Guardiao Celeste")
	game.player.global_position = game.floor8_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7,
		"portal de retorno 8->7 sempre livre")
	# --- volta livre + save no Andar 7 -------------------------------
	game.player.global_position = game.floor7_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6
		and game.player.global_position.x > 2400.0
		and game.player.global_position.x < 2900.0,
		"portal de retorno 7->6 sempre livre")
	game.player.global_position = game.floor6_info["portal7_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7, "ida de novo ao Andar 7")
	var state7: Dictionary = game.player.state.duplicate(true)
	state7["andar"] = 7
	state7["pos"] = [3000, 1, 58]
	game.start_game(state7)
	await process_frame
	failures += _check(game.current_floor == 7
		and game.player.global_position.x > 2900.0
		and QuestSystem.is_done(game.player.state, "f7_guardiao"),
		"save do Andar 7 reabre no Arquipelago Celeste")
	# Save antigo (v0.13) sem a flag nova migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("guardiao_celeste_derrotado")
	old_state["andar"] = 6
	old_state["pos"] = [2500, 1, 60]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 6
		and game.player.state.has("guardiao_celeste_derrotado")
		and QuestSystem.is_done(game.player.state, "f7_guardiao"),
		"save antigo migra com a flag do Guardiao Celeste")
	if failures == 0:
		print("ETHERIA FLOOR7: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR7: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
