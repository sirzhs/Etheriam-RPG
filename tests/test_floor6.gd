extends SceneTree
## Teste v0.13.0: Andar 6 — Terras de Ignis + montarias. Portal 5<->6
## com trava da missao da Guardia do Pantano, portal do Andar 7 com
## trava do Guardiao de Ignis (v0.14.0), mapa/inimigos/niveis,
## comportamentos (cuspe de fogo da
## salamandra, golpe telegrafado do golem, mergulho da harpia),
## Guardiao de Ignis em 3 fases com sopro de fogo e pocas de lava,
## lava leve com pontes seguras, missoes 4+2 (uma concede montarias),
## coleta/baus/receitas, viagem rapida, clima de brasas/cinzas, save
## no andar (migracao v0.12) e sistema de montarias (obter/invocar
## com cast+recarga/+60% velocidade/desmontar em combate, ataque,
## habilidade, esquiva, interacao e portal; selecao e save).
## Rodar: godot --headless --path . -s tests/test_floor6.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["salamandra_lava", "golem_obsidiana",
			"harpia_cinzas", "guardiao_ignis"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 6: " + enemy_id)
	var boss_data := GameData.enemy_by_id("guardiao_ignis")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 270.0,
		"Guardiao de Ignis: elite, sopro de fogo e respawn longo")
	for item_id in ["escama_salamandra", "nucleo_obsidiana",
			"pena_cinza", "coracao_ignis", "obsidiana", "cristal_brasa",
			"erva_cinza", "madeira_carbonizada", "cha_cinzas",
			"manto_ignis", "amuleto_ignis", "elmo_ignis"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 6: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	for enemy_id in ["salamandra_lava", "golem_obsidiana",
			"harpia_cinzas", "guardiao_ignis"]:
		failures += _check(not ItemSystem.roll_drops(enemy_id,
			"mago_elemental", rng).is_empty(),
			"drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain6().size() == 4,
		"4 missoes principais do Andar 6")
	failures += _check(bool(QuestSystem.by_id("f6_montaria")
		.get("recompensa", {}).get("montaria", false)),
		"missao principal concede as montarias")
	failures += _check(not QuestSystem.by_id("s14_obsidiana").is_empty()
		and not QuestSystem.by_id("s15_ninho").is_empty(),
		"2 missoes secundarias do Andar 6")
	for node_type in ["obsidiana_no", "cristal_brasa_no",
			"erva_cinza_no", "arvore_carbonizada"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 6: " + node_type)
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_ignis", "r_amuleto_ignis",
			"r_elmo_ignis", "r_cha_cinzas", "r_elixir_ignis"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 31-35.
	var salamander := Combat.enemy_stats(
		GameData.enemy_by_id("salamandra_lava"), 31)
	var boss_stats := Combat.enemy_stats(boss_data, 35)
	failures += _check(float(salamander["hp"]) > 600.0
		and float(boss_stats["hp"]) > float(salamander["hp"]) * 3.0
		and float(boss_stats["dano"]) > float(salamander["dano"]),
		"escala 31-35: guardiao bem acima das salamandras")
	# --- clima de Ignis (puro/deterministico) ------------------------
	var f6_weather := {}
	for block in range(60):
		f6_weather[WeatherSystem.weather_for_floor(6,
			1700000000 + block * 10800)] = true
	failures += _check(f6_weather.has("brasas")
		and f6_weather.has("cinzas"),
		"clima Andar 6: brasas e chuva de cinzas alternam")
	failures += _check(str(WeatherSystem.weather_info("brasas")["nome"])
			== "Brasas no ar"
		and str(WeatherSystem.weather_info("cinzas")["nome"])
			== "Chuva de cinzas",
		"clima Andar 6: nomes no HUD")
	# --- cena: trava do portal 5 -> 6 --------------------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 140
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 80
	var done := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais", "f3_guardiao", "f4_chegada",
		"f4_cacada", "f4_cristais", "f4_guardiao", "f5_chegada",
		"f5_cacada", "f5_lotus"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 31, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 3000,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 5,
		"materiais": {}, "pos": [2008, 1, -74], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"abates": 300, "dominio": {"espadachim": 31, "xp": 4200},
		"andar": 5, "versao_save": 1,
		"missoes": {"ativas": {"f5_guardia": 0}, "concluidas": done}})
	await process_frame
	for _f in [2, 3, 4, 5, 6]:
		game._ensure_floor(_f)  # v0.13.1: construcao sob demanda
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0}
	var boss: Node3D = null
	var salamander_e: Node3D = null
	var golem_e: Node3D = null
	var harpy_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 6:
			if int(e.zone_level) < 31 or int(e.zone_level) > 35:
				levels_ok = false
			match str(e.data["id"]):
				"guardiao_ignis":
					boss = e
				"salamandra_lava":
					if salamander_e == null:
						salamander_e = e
				"golem_obsidiana":
					if golem_e == null:
						golem_e = e
				"harpia_cinzas":
					if harpy_e == null:
						harpy_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[2]) == 17
		and int(counts[3]) == 17 and int(counts[4]) == 17
		and int(counts[5]) == 17 and int(counts[6]) == 17,
		"18 + 17 x5 inimigos nos andares 1-6")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 35,
		"zonas do Andar 6 nos niveis 31-35, guardiao 35")
	failures += _check(not game.floor_roots[6].visible
		and game.floor_roots[5].visible,
		"so o andar atual fica visivel/simula")
	failures += _check(game.owned_mounts().is_empty(),
		"save antigo migra sem montarias (padrao vazio)")
	game.player.global_position = game.floor5_info["portal6_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5,
		"portal 5->6 selado antes da missao da Guardia")
	# Conclui a missao da Guardia: portal abre.
	game.player.state["missoes"]["concluidas"].append("f5_guardia")
	game.player.state["missoes"]["ativas"].erase("f5_guardia")
	game.player.state["guardia_pantano_derrotada"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6
		and int(game.player.state["andar"]) == 6
		and game.player.global_position.x > 2400.0,
		"portal 5->6 leva a Ignis e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f6_chegada", "cadeia continua com a chegada a Ignis")
	failures += _check(game.weather.current_weather in ["brasas", "cinzas"]
		and game.floor_roots[6].visible and not game.floor_roots[5].visible,
		"clima de brasas/cinzas e so o Andar 6 visivel")
	failures += _check(game.floor_name(6) == "Terras de Ignis"
		and game.active_world_info()["npcs"].size() == 4
		and game.active_world_info()["portals"].size() == 2
		and game.active_world_info()["lava_zones"].size() >= 20,
		"nome do andar, 4 NPCs, 2 portais e zonas de lava")
	# --- missoes principais + montarias ------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor6_info["npcs"]["vera"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f6_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f6_cacada",
		"falar com Vera conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "salamandra_lava")
	failures += _check(QuestSystem.is_done(game.player.state, "f6_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f6_montaria",
		"cacada de salamandras conclui e avanca a cadeia")
	# Coleta real num cristal de brasa das agulhas.
	var crystal_before := ItemSystem.material_count(game.player.state,
		"cristal_brasa")
	game.player.global_position = Vector3(2550, 0.5, -24)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cristal_brasa") > crystal_before,
		"cristal de brasa coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_brasa", "comum", 5, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("erva_cinza", "comum", 4, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "f6_montaria")
		and "cavalo" in game.owned_mounts()
		and "lobo_gigante" in game.owned_mounts()
		and game.selected_mount() == "cavalo"
		and QuestSystem.current_main_id(game.player.state) == "f6_guardiao",
		"missao das selas concede Cavalo e Lobo Gigante")
	# Fabricacao com materiais novos.
	ProfessionSystem.learn(game.player.state, "artesao")
	ProfessionSystem.gain_xp(game.player.state, "artesao", 600)
	for mat_id in ["cristal_brasa", "obsidiana", "fibra_vegetal"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 4, rng))
	var craft := ProfessionSystem.craft(game.player.state,
		"r_amuleto_ignis", rng)
	failures += _check(bool(craft.get("ok", false))
		and ItemSystem.material_count(game.player.state,
			"amuleto_ignis") >= 1,
		"receita do amuleto fabrica com materiais de Ignis")
	# --- montarias: invocar, velocidade, desmontar -------------------
	game.player.global_position = Vector3(2500, 0.5, 58)
	game.player.hp = game.player.max_hp()
	game.time_since_combat = 99.0
	game.mount_cooldown = 0.0
	game.press_mount()
	failures += _check(game.mount_cast_timer > 0.0
		and not game.player.mounted,
		"invocar montaria tem cast (nao e instantaneo)")
	await create_timer(1.1).timeout
	failures += _check(game.player.mounted
		and game.player.mount_id == "cavalo"
		and game.player.mount_root != null
		and game.player.body_root.position.y > 0.9,
		"cavalo invocado com jogador sentado na sela")
	# Velocidade montado ~ +60% (joystick do HUD alimenta o movimento).
	game.cam_yaw = 0.0
	game.hud.joystick.value = Vector2(0, -1)
	await physics_frame
	await physics_frame
	await physics_frame
	var mounted_speed: float = Vector2(game.player.velocity.x,
		game.player.velocity.z).length()
	game.dismount("")
	game.mount_cooldown = 0.0
	await physics_frame
	await physics_frame
	await physics_frame
	var foot_speed: float = Vector2(game.player.velocity.x,
		game.player.velocity.z).length()
	game.hud.joystick.value = Vector2.ZERO
	failures += _check(foot_speed > 1.0
		and mounted_speed / foot_speed > 1.5
		and mounted_speed / foot_speed < 1.7,
		"montado corre ~60%% mais rapido (%.2f vs %.2f)" % [
			mounted_speed, foot_speed])
	# Nao monta em combate.
	game.time_since_combat = 0.0
	game.press_mount()
	failures += _check(not game.player.mounted
		and game.mount_cast_timer <= 0.0,
		"nao monta em combate")
	game.time_since_combat = 99.0
	# Desmonta ao atacar / habilidade / esquiva / interagir / dano.
	for action in ["ataque", "habilidade", "esquiva", "interacao", "dano"]:
		game.mount_cooldown = 0.0
		game.press_mount()
		await create_timer(1.0).timeout
		if not game.player.mounted:
			failures += _check(false, "remontou para testar " + action)
			continue
		match action:
			"ataque":
				game.press_attack()
			"habilidade":
				game.press_skill_slot(0)
			"esquiva":
				game.player.vigor = game.player.max_vigor()
				game.press_dodge()
			"interacao":
				game.player.global_position = \
					game.floor6_info["npcs"]["vera"] + Vector3(0, 0.5, 2)
				game.press_interact()
			"dano":
				game.player.hp = game.player.max_hp()
				game.damage_player(5.0, null)
		await process_frame
		failures += _check(not game.player.mounted,
			"desmonta automaticamente: " + action)
		game.time_since_combat = 99.0
		game.player.global_position = Vector3(2500, 0.5, 58)
	# Selecao do lobo + visual trocado + save da selecao.
	game.select_mount("lobo_gigante")
	failures += _check(game.selected_mount() == "lobo_gigante",
		"seleciona o Lobo Gigante")
	game.mount_cooldown = 0.0
	game.press_mount()
	await create_timer(1.0).timeout
	failures += _check(game.player.mounted
		and game.player.mount_id == "lobo_gigante",
		"lobo gigante invocado")
	# Portal desmonta (e da para remontar em outro andar).
	game.player.global_position = game.floor6_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5
		and not game.player.mounted,
		"portal desmonta e volta ao Pantano")
	game.player.global_position = Vector3(2000, 0.5, 58)
	game.time_since_combat = 99.0
	game.mount_cooldown = 0.0
	game.press_mount()
	await create_timer(1.0).timeout
	failures += _check(game.player.mounted,
		"montaria funciona em qualquer andar (Pantano)")
	game.dismount("")
	game.player.global_position = game.floor5_info["portal6_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6, "ida de novo ao Andar 6")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s15_ninho")
	game.player.global_position = Vector3(2452, 0.5, -30)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state, "s15_ninho"),
		"secundaria do ninho conclui ao explorar")
	var nest_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f6_ninho" and bool(point["descoberto"]):
			nest_discovered = true
	failures += _check(nest_discovered,
		"ponto de viagem do ninho descoberto")
	game.player.global_position = Vector3(2500, 0.5, 60)
	game._check_discovery()
	game.fast_travel("f6_cidade")
	failures += _check(game.player.global_position.distance_to(
		Vector3(2500, 1, 60)) < 3.0,
		"viagem rapida do Andar 6 (cidade descoberta explorando)")
	game.accept_quest("s14_obsidiana")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("obsidiana", "comum", 6, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "s14_obsidiana"),
		"secundaria da obsidiana conclui com recompensa")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(2491, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f6_cidade" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau da cidade abre e paga moedas")
	# --- lava: rio, ponte segura, poca e dano leve -------------------
	game.player.hp = game.player.max_hp()
	game.player.global_position = Vector3(2516, 0.5, 2)
	failures += _check(game._in_lava(), "rio de lava fora da ponte queima")
	var hp_before: float = game.player.hp
	game._update_lava(0.65)
	failures += _check(game.player.hp < hp_before
		and game.player.hp > game.player.max_hp() * 0.9,
		"lava e dano leve periodico (nao punitivo)")
	game.player.global_position = Vector3(2500, 0.5, 2)
	failures += _check(not game._in_lava(), "ponte de basalto e faixa segura")
	var pool_pos: Vector3 = game.floor6_info["lava_zones"][0]["pos"]
	game.player.global_position = pool_pos + Vector3(0, 0.5, 0)
	failures += _check(game._in_lava(), "poca de lava fixa queima")
	# Poca temporaria (salamandra/guardiao) idem, e expira.
	game.player.global_position = Vector3(2500, 0.5, 58)
	game.spawn_lava_pool(game.player.global_position, 2.4, 5.0)
	failures += _check(game._in_lava(), "poca de lava temporaria queima")
	for pool in game.dynamic_pools:
		pool["ate"] = 0
	game._update_poison(0.1)
	failures += _check(not game._in_lava() and game.dynamic_pools.is_empty(),
		"poca temporaria expira")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Salamandra: cospe fogo (dano + poca de lava).
	game.player.global_position = salamander_e.global_position \
		+ Vector3(0, 0.5, 7)
	salamander_e.state = "chase"
	salamander_e.spit_timer = 0.01
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	var lava_pool_spawned := false
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "lava":
			lava_pool_spawned = true
	failures += _check(game.player.hp < hp_before and lava_pool_spawned,
		"salamandra cospe fogo e deixa poca de lava")
	game._clear_dynamic_pools()
	# Golem: golpe pesado telegrafado.
	game.player.hp = game.player.max_hp()
	game.player.global_position = golem_e.global_position + Vector3(0, 0.5, 3)
	golem_e.state = "chase"
	golem_e.slam_timer = 0.01
	golem_e.slam_telegraph = 0.0
	await physics_frame
	await physics_frame
	failures += _check(golem_e.slam_telegraph > 0.0
		and golem_e.slam_ring != null,
		"golem telegrafa o golpe pesado")
	hp_before = game.player.hp
	golem_e.slam_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"golpe do golem acerta quem fica no circulo")
	# Harpia: voa pairando e mergulha.
	game.player.global_position = harpy_e.global_position + Vector3(0, 0.5, 8)
	harpy_e.state = "chase"
	harpy_e.swoop_timer = 0.01
	harpy_e.swoop_time = 0.0
	await physics_frame
	await physics_frame
	failures += _check(harpy_e.swoop_time > 0.0
		or harpy_e.velocity.length() > 7.0,
		"harpia mergulha em direcao ao jogador")
	failures += _check(harpy_e.body_root.position.y > 0.3,
		"harpia voa acima do chao")
	# --- guardiao: fases, sopro, poca e morte ------------------------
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
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"sopro de fogo telegrafado")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"sopro de fogo acerta quem fica dentro do cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"sopro de fogo nao acerta fora da area")
	game._clear_dynamic_pools()
	# Poca de lava telegrafada sob o jogador vira poca de verdade.
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.pool_timer = 0.01
	boss.breath_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(boss.pool_telegraph > 0.0
		and boss.pool_marker != null,
		"poca de lava telegrafada sob o jogador")
	boss.pool_telegraph = 0.01
	await physics_frame
	await physics_frame
	var boss_lava := false
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "lava":
			boss_lava = true
	failures += _check(boss_lava, "poca do guardiao surge apos o telegrafo")
	game.player.global_position = boss.pool_pos + Vector3(0, 0.5, 0)
	failures += _check(game._in_lava(),
		"poca do guardiao queima igual as fixas")
	game._clear_dynamic_pools()
	# Portal do Andar 7 selado antes do guardiao.
	game.player.global_position = game.floor6_info["portal7_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6,
		"portal do Andar 7 selado antes do Guardiao")
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	failures += _check(boss.dead
		and bool(game.player.state.get("guardiao_ignis_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f6_guardiao")
		and boss.respawn_timer > 260.0,
		"matar o guardiao conclui a cadeia e agenda respawn de 270s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f7_chegada",
		"cadeia continua com a chegada ao Arquipelago Celeste")
	# Portal do Andar 7 abre apos o Guardiao; volta sempre livre.
	game.player.global_position = game.floor6_info["portal7_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 7
		and game.player.global_position.x > 2900.0,
		"portal 6->7 leva ao Arquipelago Celeste")
	game.player.global_position = game.floor7_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6,
		"portal de retorno 7->6 sempre livre")
	# --- volta livre + save no Andar 6 com montarias -----------------
	game.player.global_position = game.floor6_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5
		and game.player.global_position.x > 1900.0
		and game.player.global_position.x < 2400.0,
		"portal de retorno 6->5 sempre livre")
	game.player.global_position = game.floor5_info["portal6_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6, "ida de novo ao Andar 6")
	var state6: Dictionary = game.player.state.duplicate(true)
	state6["andar"] = 6
	state6["pos"] = [2500, 1, 60]
	game.start_game(state6)
	await process_frame
	failures += _check(game.current_floor == 6
		and game.player.global_position.x > 2400.0
		and QuestSystem.is_done(game.player.state, "f6_guardiao")
		and "cavalo" in game.owned_mounts()
		and game.selected_mount() == "lobo_gigante"
		and not game.player.mounted,
		"save do Andar 6 reabre em Ignis com montarias e selecao")
	# Save antigo (v0.12) sem flags/montarias migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("guardiao_ignis_derrotado")
	old_state.erase("montarias")
	old_state["andar"] = 5
	old_state["pos"] = [2000, 1, 60]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 5
		and game.player.state.has("guardiao_ignis_derrotado")
		and game.owned_mounts().is_empty(),
		"save antigo migra com flags e montarias padrao")
	if failures == 0:
		print("ETHERIA FLOOR6: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR6: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
