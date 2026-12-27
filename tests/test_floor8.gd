extends SceneTree
## Teste v0.15.0: Andar 8 — Reino Esquecido. Portal 7<->8 com trava
## da missao do Guardiao Celeste, portal do Andar 9 selado (hook),
## capital em ruinas (castelo partido, ruas assombradas, biblioteca,
## arquivos secretos, cemiterio memorial, praca da fonte, ruinas do
## trono), tabuas de memoria coletaveis, inimigos 41-45
## (investida do cavaleiro espectral, golpe telegrafado da gargula,
## teleporte/maldicao do mago caido), Rei Esquecido em 3 fases com
## invocacao da guarda, sopro espectral e circulos de almas
## telegrafados, missoes 4+2, coleta/baus/receitas, viagem rapida,
## clima de nevoa fantasma/cinzas, save no andar e migracao antiga.
## Boot continua leve: so o Andar 1 e construido no titulo.
## Rodar: godot --headless --path . -s tests/test_floor8.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["cavaleiro_espectral", "gargula_reino",
			"mago_caido", "rei_esquecido"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 8: " + enemy_id)
	var boss_data := GameData.enemy_by_id("rei_esquecido")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 330.0,
		"Rei Esquecido: elite, sopro espectral e respawn longo")
	for item_id in ["essencia_espectral", "pedra_gargula",
			"pagina_perdida", "fragmento_coroa", "cristal_espectral",
			"erva_memorial", "madeira_morta", "pedra_reino",
			"cha_memorial", "manto_reino", "amuleto_reino",
			"elmo_reino"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 8: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 15
	for enemy_id in ["cavaleiro_espectral", "gargula_reino",
			"mago_caido", "rei_esquecido"]:
		var got_drop := false
		for attempt in range(20):
			if not ItemSystem.roll_drops(enemy_id,
					"mago_elemental", rng).is_empty():
				got_drop = true
				break
		failures += _check(got_drop, "drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain8().size() == 4,
		"4 missoes principais do Andar 8")
	failures += _check(not QuestSystem.by_id("s18_arquivos").is_empty()
		and not QuestSystem.by_id("s19_tabuas").is_empty(),
		"2 missoes secundarias do Andar 8")
	for node_type in ["cristal_espectral_no", "erva_memorial_no",
			"arvore_morta", "estatua_reino_no"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 8: " + node_type)
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_reino", "r_amuleto_reino",
			"r_elmo_reino", "r_cha_memorial", "r_elixir_reino"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 41-45.
	var knight_stats := Combat.enemy_stats(
		GameData.enemy_by_id("cavaleiro_espectral"), 41)
	var boss_stats := Combat.enemy_stats(boss_data, 45)
	failures += _check(float(knight_stats["hp"]) > 900.0
		and float(boss_stats["hp"]) > float(knight_stats["hp"]) * 2.5
		and float(boss_stats["dano"]) > float(knight_stats["dano"]),
		"escala 41-45: rei bem acima dos cavaleiros")
	# --- clima do Reino (puro/deterministico) ------------------------
	var f8_weather := {}
	for block in range(60):
		f8_weather[WeatherSystem.weather_for_floor(8,
			1700000000 + block * 10800)] = true
	failures += _check(f8_weather.has("nevoa_fantasma")
		and f8_weather.has("cinzas_reino"),
		"clima Andar 8: nevoa fantasma e cinzas alternam")
	failures += _check(str(WeatherSystem.weather_info("nevoa_fantasma")["nome"])
			== "Névoa fantasma"
		and str(WeatherSystem.weather_info("cinzas_reino")["nome"])
			== "Cinzas do reino",
		"clima Andar 8: nomes no HUD")
	# --- cena: boot leve + trava do portal 7 -> 8 --------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	failures += _check(game.enemies.size() == 18
		and not game.built_floors.has(8),
		"boot constroi so o Andar 1 (Andar 8 sob demanda)")
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 200
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 120
	var done := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais", "f3_guardiao", "f4_chegada",
		"f4_cacada", "f4_cristais", "f4_guardiao", "f5_chegada",
		"f5_cacada", "f5_lotus", "f5_guardia", "f6_chegada",
		"f6_cacada", "f6_montaria", "f6_guardiao", "f7_chegada",
		"f7_cacada", "f7_cristais"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 41, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 5000,
		"pocoes_hp": 12, "pocoes_mp": 10, "slimes_derrotados": 5,
		"materiais": {}, "pos": [3000, 1, 58], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"guardiao_ignis_derrotado": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 460, "dominio": {"espadachim": 41, "xp": 6500},
		"andar": 7, "versao_save": 1,
		"missoes": {"ativas": {"f7_guardiao": 0}, "concluidas": done}})
	await process_frame
	for _f in [2, 3, 4, 5, 6, 7, 8]:
		game._ensure_floor(_f)
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0, 8: 0}
	var boss: Node3D = null
	var knight_e: Node3D = null
	var gargoyle_e: Node3D = null
	var mage_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 8:
			if int(e.zone_level) < 41 or int(e.zone_level) > 45:
				levels_ok = false
			match str(e.data["id"]):
				"rei_esquecido":
					boss = e
				"cavaleiro_espectral":
					if knight_e == null:
						knight_e = e
				"gargula_reino":
					if gargoyle_e == null:
						gargoyle_e = e
				"mago_caido":
					if mage_e == null:
						mage_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[8]) == 17
		and game.enemies.size() == 137,
		"137 inimigos nos andares 1-8 (17 no Reino)")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 45,
		"zonas do Andar 8 nos niveis 41-45, rei 45")
	failures += _check(not game.floor_roots[8].visible
		and game.floor_roots[7].visible,
		"so o andar atual fica visivel/simula")
	game.player.global_position = game.floor7_info["portal8_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7,
		"portal 7->8 selado antes da missao do Guardiao Celeste")
	game.player.state["missoes"]["concluidas"].append("f7_guardiao")
	game.player.state["missoes"]["ativas"].erase("f7_guardiao")
	game.player.state["guardiao_celeste_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8
		and int(game.player.state["andar"]) == 8
		and game.player.global_position.x > 3400.0,
		"portal 7->8 leva ao Reino Esquecido e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f8_chegada", "cadeia continua com a chegada ao Reino")
	failures += _check(game.weather.current_weather in ["nevoa_fantasma",
			"cinzas_reino"]
		and game.floor_roots[8].visible and not game.floor_roots[7].visible,
		"clima de nevoa/cinzas e so o Andar 8 visivel")
	failures += _check(game.floor_name(8) == "Reino Esquecido"
		and game.active_world_info()["npcs"].size() == 4
		and game.active_world_info()["portals"].size() == 2
		and game.active_world_info()["tablets"].size() == 6
		and game.active_world_info()["streets"].size() == 6
		and game.active_world_info()["zones"].size() == 9,
		"nome, 4 NPCs, 2 portais, 6 tabuas, 6 ruas, 9 zonas")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor8_info["npcs"]["lysandra"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f8_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f8_cacada",
		"falar com Lysandra conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "cavaleiro_espectral")
	failures += _check(QuestSystem.is_done(game.player.state, "f8_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f8_cristais",
		"cacada de cavaleiros conclui e avanca a cadeia")
	# Coleta real num cristal espectral dos arquivos.
	var crystal_before := ItemSystem.material_count(game.player.state,
		"cristal_espectral")
	game.player.global_position = Vector3(3444, 0.5, -22)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cristal_espectral") > crystal_before,
		"cristal espectral coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_espectral", "comum", 6, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("erva_memorial", "comum", 5, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "f8_cristais")
		and QuestSystem.current_main_id(game.player.state) == "f8_rei",
		"coleta das lanternas conclui e avanca para o Rei")
	# Fabricacao com materiais novos.
	ProfessionSystem.learn(game.player.state, "artesao")
	ProfessionSystem.gain_xp(game.player.state, "artesao", 1000)
	for mat_id in ["cristal_espectral", "essencia_espectral",
			"fibra_vegetal"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 4, rng))
	var craft := ProfessionSystem.craft(game.player.state,
		"r_amuleto_reino", rng)
	failures += _check(bool(craft.get("ok", false))
		and ItemSystem.material_count(game.player.state,
			"amuleto_reino") >= 1,
		"receita do amuleto fabrica com materiais do Reino")
	# --- secundarias, tabuas, bau e viagem rapida --------------------
	game.accept_quest("s18_arquivos")
	game.player.global_position = Vector3(3450, 0.5, -30)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state,
		"s18_arquivos"),
		"secundaria dos arquivos conclui ao explorar")
	var arch_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f8_arquivos" and bool(point["descoberto"]):
			arch_discovered = true
	failures += _check(arch_discovered,
		"ponto de viagem dos arquivos descoberto")
	game.player.global_position = Vector3(3500, 0.5, 56)
	game._check_discovery()
	game.fast_travel("f8_praca")
	failures += _check(game.player.global_position.distance_to(
		Vector3(3500, 1, 56)) < 3.0,
		"viagem rapida do Andar 8 (praca descoberta explorando)")
	# Tabuas de memoria: ler 4 conclui a secundaria; reler nao reconta.
	game.accept_quest("s19_tabuas")
	for tablet_pos in [Vector3(3494, 0.5, 48), Vector3(3443, 0.5, 9),
			Vector3(3557, 0.5, 9)]:
		game.player.global_position = tablet_pos
		game.press_interact()
		await process_frame
	failures += _check(game.player.state["tabuas_lidas"].size() == 3
		and not QuestSystem.is_done(game.player.state, "s19_tabuas"),
		"3 tabuas lidas registram no save sem concluir ainda")
	game.player.global_position = Vector3(3494, 0.5, 48)
	game.press_interact()
	await process_frame
	failures += _check(game.player.state["tabuas_lidas"].size() == 3,
		"reler tabua nao conta de novo")
	game.player.global_position = Vector3(3443, 0.5, -39)
	game.press_interact()
	await process_frame
	failures += _check(game.player.state["tabuas_lidas"].size() == 4
		and QuestSystem.is_done(game.player.state, "s19_tabuas"),
		"4a tabua conclui a secundaria com recompensa")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(3491, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f8_praca" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau da praca abre e paga moedas")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Cavaleiro espectral: flutua e investe em linha reta.
	game.player.global_position = knight_e.global_position + Vector3(0, 0.5, 8)
	knight_e.state = "chase"
	knight_e.swoop_timer = 0.01
	knight_e.swoop_time = 0.0
	await physics_frame
	await physics_frame
	failures += _check(knight_e.swoop_time > 0.0
		or knight_e.velocity.length() > 7.0,
		"cavaleiro espectral investe em direcao ao jogador")
	failures += _check(knight_e.body_root.position.y > 0.3,
		"cavaleiro espectral flutua acima do chao")
	# Gargula: paira e telegrafa o golpe pesado.
	game.player.hp = game.player.max_hp()
	game.player.global_position = gargoyle_e.global_position + Vector3(0, 0.5, 3)
	gargoyle_e.state = "chase"
	gargoyle_e.slam_timer = 0.01
	gargoyle_e.slam_telegraph = 0.0
	await physics_frame
	await physics_frame
	failures += _check(gargoyle_e.slam_telegraph > 0.0
		and gargoyle_e.slam_ring != null,
		"gargula telegrafa o golpe pesado")
	failures += _check(gargoyle_e.body_root.position.y > 0.5,
		"gargula paira sobre a rua")
	var hp_before: float = game.player.hp
	gargoyle_e.slam_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"golpe da gargula acerta quem fica no circulo")
	# Mago caido: teleporta e amaldicoa a distancia.
	game.player.hp = game.player.max_hp()
	game.player.global_position = mage_e.global_position + Vector3(0, 0.5, 10)
	mage_e.state = "chase"
	mage_e.teleport_timer = 0.01
	mage_e.curse_timer = 99.0
	var mage_home: Vector3 = mage_e.global_position
	await physics_frame
	await physics_frame
	failures += _check(mage_e.global_position.distance_to(mage_home) > 2.0
		and mage_e.global_position.distance_to(
			game.player.global_position) < 6.0,
		"mago caido teleporta para perto do jogador")
	game.player.hp = game.player.max_hp()
	game.player.global_position = mage_e.global_position + Vector3(0, 0.5, 7)
	mage_e.teleport_timer = 99.0
	mage_e.curse_timer = 0.01
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"mago caido amaldicoa a distancia")
	# --- rei: fases, sopro, circulo, invocacao e morte ---------------
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.state = "chase"
	boss.slam_timer = 99.0
	boss.breath_timer = 99.0
	boss.pool_timer = 99.0
	boss.summon_timer = 99.0
	boss.hp = boss.max_hp * 0.6
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 2, "rei entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3, "rei entra na fase 3 a 30%")
	failures += _check(boss.body_root.position.y > 0.3,
		"rei flutua sobre as ruinas do trono")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"sopro espectral telegrafado")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"sopro espectral acerta quem fica no cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"sopro espectral nao acerta fora da area")
	game._clear_dynamic_pools()
	# Circulo de almas telegrafado sob o jogador.
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.pool_timer = 0.01
	boss.breath_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(boss.pool_telegraph > 0.0
		and boss.pool_marker != null,
		"circulo de almas telegrafado sob o jogador")
	boss.pool_telegraph = 0.01
	await physics_frame
	await physics_frame
	var boss_ghost := false
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "espectral":
			boss_ghost = true
	failures += _check(boss_ghost, "circulo de almas surge apos o telegrafo")
	game.player.global_position = boss.pool_pos + Vector3(1.5, 0.5, 0)
	hp_before = game.player.hp
	game._update_ghost(0.7)
	failures += _check(game.player.hp < hp_before
		and game.player.external_push.length() > 1.5,
		"circulo de almas fere e empurra quem fica dentro")
	game._clear_dynamic_pools()
	game.player.external_push = Vector3.ZERO
	# Invocacao da guarda espectral (temporaria, sem recompensa).
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.summon_timer = 0.01
	await physics_frame
	await physics_frame
	var minions: Array = []
	for e in game.enemies:
		if e.summoned and not e.dead:
			minions.append(e)
	failures += _check(minions.size() >= 1,
		"rei invoca a guarda espectral")
	if not minions.is_empty():
		coins_before = int(game.player.state["moedas"])
		var xp_before := int(game.player.state.get("xp", 0))
		minions[0].take_damage(999999.0, game.player.global_position)
		await process_frame
		failures += _check(not is_instance_valid(minions[0])
				or minions[0] not in game.enemies,
			"guarda invocada se dissolve ao cair")
		failures += _check(int(game.player.state["moedas"]) == coins_before
			and int(game.player.state.get("xp", 0)) == xp_before,
			"guarda invocada nao da moedas nem XP")
	# Portal do Andar 9 selado antes do rei.
	game.player.global_position = game.floor8_info["portal9_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8,
		"portal do Andar 9 selado antes do Rei")
	# Invoca de novo: a morte do rei dissolve a guarda restante.
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.summon_timer = 0.01
	await physics_frame
	await physics_frame
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	var minions_left := 0
	for e in game.enemies:
		if e.summoned:
			minions_left += 1
	failures += _check(boss.dead
		and bool(game.player.state.get("rei_esquecido_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f8_rei")
		and boss.respawn_timer > 320.0
		and minions_left == 0,
		"matar o rei conclui a cadeia, dissolve a guarda e agenda respawn de 330s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f9_chegada",
		"cadeia continua com a chegada ao Dominio Abissal")
	# Portal do Andar 9 abre apos o Rei (v0.16.0); volta livre.
	game.player.global_position = game.floor8_info["portal9_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9
		and game.player.global_position.x > 3900.0,
		"portal do Andar 9 abre apos o Rei Esquecido")
	game.player.global_position = game.floor9_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8,
		"volta livre do Abismo ao Reino")
	# --- volta livre + save no Andar 8 -------------------------------
	game.player.global_position = game.floor8_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7
		and game.player.global_position.x > 2900.0
		and game.player.global_position.x < 3400.0,
		"portal de retorno 8->7 sempre livre")
	game.player.global_position = game.floor7_info["portal8_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8, "ida de novo ao Andar 8")
	var state8: Dictionary = game.player.state.duplicate(true)
	state8["andar"] = 8
	state8["pos"] = [3500, 1, 56]
	game.start_game(state8)
	await process_frame
	failures += _check(game.current_floor == 8
		and game.player.global_position.x > 3400.0
		and QuestSystem.is_done(game.player.state, "f8_rei")
		and game.player.state["tabuas_lidas"].size() == 4,
		"save do Andar 8 reabre no Reino Esquecido com as tabuas")
	# Save antigo (v0.14) sem os campos novos migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("rei_esquecido_derrotado")
	old_state.erase("tabuas_lidas")
	old_state["andar"] = 7
	old_state["pos"] = [3000, 1, 58]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 7
		and game.player.state.has("rei_esquecido_derrotado")
		and game.player.state.has("tabuas_lidas")
		and QuestSystem.is_done(game.player.state, "f8_rei"),
		"save antigo migra com flag do Rei e tabuas vazias")
	if failures == 0:
		print("ETHERIA FLOOR8: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR8: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
