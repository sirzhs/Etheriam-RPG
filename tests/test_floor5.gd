extends SceneTree
## Teste v0.12.0: Andar 5 — Pantano das Sombras. Portal 4<->5 com
## trava da missao do Guardiao de Sahr, portal do Andar 6 selado
## (hook), mapa/inimigos/niveis, comportamentos (salto/cuspe do sapo,
## teleporte do espectro, emboscada do crocodilo), Guardia em 3 fases
## com cone toxico e pocas telegrafadas, veneno leve das pocas +
## antidoto, missoes 4+2, coleta/baus/receitas, viagem rapida, clima
## de neblina/chuva do brejo e save no andar (migracao v0.11).
## Rodar: godot --headless --path . -s tests/test_floor5.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["sapo_venenoso", "espectro_pantano",
			"crocodilo_sombrio", "guardia_pantano"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 5: " + enemy_id)
	var boss_data := GameData.enemy_by_id("guardia_pantano")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 240.0,
		"Guardia do Pantano: elite, cone toxico e respawn longo")
	for item_id in ["bolsa_veneno", "essencia_espectral",
			"couro_crocodilo", "dente_crocodilo", "coracao_pantano",
			"cogumelo_luminoso", "erva_pantano", "lotus_negra",
			"madeira_brejo", "antidoto_pantano", "cha_pantano",
			"manto_pantano", "amuleto_pantano", "elmo_pantano"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 5: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for enemy_id in ["sapo_venenoso", "espectro_pantano",
			"crocodilo_sombrio", "guardia_pantano"]:
		failures += _check(not ItemSystem.roll_drops(enemy_id,
			"mago_elemental", rng).is_empty(),
			"drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain5().size() == 4,
		"4 missoes principais do Andar 5")
	failures += _check(not QuestSystem.by_id("s12_templo").is_empty()
		and not QuestSystem.by_id("s13_couro").is_empty(),
		"2 missoes secundarias do Andar 5")
	for node_type in ["cogumelo_pantano_no", "erva_pantano_no",
			"lotus_negra_no", "arvore_brejo"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 5: " + node_type)
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_pantano", "r_amuleto_pantano",
			"r_elmo_pantano", "r_antidoto", "r_cha_pantano",
			"r_elixir_pantano"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 26-30.
	var frog := Combat.enemy_stats(GameData.enemy_by_id("sapo_venenoso"), 26)
	var boss_stats := Combat.enemy_stats(boss_data, 30)
	failures += _check(float(frog["hp"]) > 500.0
		and float(boss_stats["hp"]) > float(frog["hp"]) * 3.0
		and float(boss_stats["dano"]) > float(frog["dano"]),
		"escala 26-30: guardia bem acima dos sapos")
	# --- clima do pantano (puro/deterministico) ----------------------
	var f5_weather := {}
	for block in range(60):
		f5_weather[WeatherSystem.weather_for_floor(5,
			1700000000 + block * 10800)] = true
	failures += _check(f5_weather.has("neblina")
		and f5_weather.has("chuva_brejo"),
		"clima Andar 5: neblina e chuva do brejo alternam")
	failures += _check(str(WeatherSystem.weather_info("neblina")["nome"])
			== "Neblina"
		and str(WeatherSystem.weather_info("chuva_brejo")["nome"])
			== "Chuva do brejo",
		"clima Andar 5: nomes no HUD")
	# --- cena: trava do portal 4 -> 5 --------------------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 120
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 70
	var done123 := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais", "f3_guardiao", "f4_chegada",
		"f4_cacada", "f4_cristais"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 26, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 2000,
		"pocoes_hp": 10, "pocoes_mp": 8, "slimes_derrotados": 5,
		"materiais": {}, "pos": [1508, 1, -74], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"abates": 220, "dominio": {"espadachim": 26, "xp": 3400},
		"andar": 4, "versao_save": 1,
		"missoes": {"ativas": {"f4_guardiao": 0}, "concluidas": done123}})
	await process_frame
	for _f in [2, 3, 4, 5]:
		game._ensure_floor(_f)  # v0.13.1: construcao sob demanda
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0}
	var boss: Node3D = null
	var frog_e: Node3D = null
	var specter_e: Node3D = null
	var croc_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 5:
			if int(e.zone_level) < 26 or int(e.zone_level) > 30:
				levels_ok = false
			match str(e.data["id"]):
				"guardia_pantano":
					boss = e
				"sapo_venenoso":
					if frog_e == null:
						frog_e = e
				"espectro_pantano":
					if specter_e == null:
						specter_e = e
				"crocodilo_sombrio":
					if croc_e == null:
						croc_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[2]) == 17
		and int(counts[3]) == 17 and int(counts[4]) == 17
		and int(counts[5]) == 17,
		"18 + 17 + 17 + 17 + 17 inimigos nos andares 1-5")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 30,
		"zonas do Andar 5 nos niveis 26-30, guardia 30")
	failures += _check(not game.floor_roots[5].visible
		and game.floor_roots[4].visible,
		"so o andar atual fica visivel/simula")
	failures += _check(croc_e.submerged,
		"crocodilo comeca submerso (emboscada)")
	game.player.global_position = game.floor4_info["portal5_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 4,
		"portal 4->5 selado antes da missao do Guardiao de Sahr")
	# Conclui a missao do Guardiao de Sahr: portal abre.
	game.player.state["missoes"]["concluidas"].append("f4_guardiao")
	game.player.state["missoes"]["ativas"].erase("f4_guardiao")
	game.player.state["guardiao_sahr_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5
		and int(game.player.state["andar"]) == 5
		and game.player.global_position.x > 1900.0,
		"portal 4->5 leva ao Pantano e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f5_chegada", "cadeia continua com a chegada ao Pantano")
	failures += _check(game.weather.current_weather in ["neblina", "chuva_brejo"]
		and game.floor_roots[5].visible and not game.floor_roots[4].visible,
		"clima de neblina/brejo e so o Andar 5 visivel")
	failures += _check(game.floor_name(5) == "Pântano das Sombras"
		and game.active_world_info()["npcs"].size() == 4
		and game.active_world_info()["portals"].size() == 2
		and game.active_world_info()["poison_pools"].size() >= 5,
		"nome do andar, 4 NPCs, 2 portais e pocos de veneno")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor5_info["npcs"]["lira"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f5_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f5_cacada",
		"falar com Lira conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "sapo_venenoso")
	failures += _check(QuestSystem.is_done(game.player.state, "f5_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f5_lotus",
		"cacada de sapos conclui e avanca a cadeia")
	# Coleta real num cogumelo luminoso do bosque.
	var shroom_before := ItemSystem.material_count(game.player.state,
		"cogumelo_luminoso")
	game.player.global_position = Vector3(1950, 0.5, 26)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cogumelo_luminoso") > shroom_before,
		"cogumelo luminoso coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("lotus_negra", "comum", 5, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cogumelo_luminoso", "comum", 6, rng))
	game._quest_event("coleta", "")
	var has_amulet := false
	for inst in game.player.state["inventario"]:
		if str(inst["id"]) == "amuleto_pantano":
			has_amulet = true
	failures += _check(QuestSystem.is_done(game.player.state, "f5_lotus")
		and has_amulet
		and QuestSystem.current_main_id(game.player.state) == "f5_guardia",
		"lotus+cogumelos concluem e dao o Amuleto do Pantano")
	# Fabricacao do antidoto com materiais novos.
	ProfessionSystem.learn(game.player.state, "alquimista")
	ProfessionSystem.gain_xp(game.player.state, "alquimista", 400)
	for mat_id in ["erva_pantano", "lotus_negra"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 4, rng))
	var craft := ProfessionSystem.craft(game.player.state, "r_antidoto", rng)
	failures += _check(bool(craft.get("ok", false))
		and ItemSystem.material_count(game.player.state,
			"antidoto_pantano") >= 1,
		"receita do antidoto fabrica com materiais do Pantano")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s12_templo")
	game.player.global_position = Vector3(2046, 0.5, -32)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state, "s12_templo"),
		"secundaria do templo conclui ao explorar")
	var temple_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f5_templo" and bool(point["descoberto"]):
			temple_discovered = true
	failures += _check(temple_discovered,
		"ponto de viagem do templo descoberto")
	game.player.global_position = Vector3(2000, 0.5, 60)
	game._check_discovery()
	game.fast_travel("f5_vila")
	failures += _check(game.player.global_position.distance_to(
		Vector3(2000, 1, 60)) < 3.0,
		"viagem rapida do Andar 5 (vila descoberta explorando)")
	game.accept_quest("s13_couro")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("couro_crocodilo", "comum", 6, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "s13_couro"),
		"secundaria do couro conclui com recompensa")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(1991, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f5_vila" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau da vila abre e paga moedas")
	# --- veneno das pocas + antidoto ---------------------------------
	game.player.hp = game.player.max_hp()
	game.cure_poison()
	var pool_pos: Vector3 = game.floor5_info["poison_pools"][0]["pos"]
	game.player.global_position = pool_pos + Vector3(0, 0.5, 0)
	game._update_poison(0.1)
	failures += _check(game.poison_timer > 0.0,
		"dentro da poca borbulhante aplica veneno")
	var hp_before: float = game.player.hp
	game._update_poison(1.05)
	failures += _check(game.player.hp < hp_before
		and game.player.hp > game.player.max_hp() * 0.9,
		"veneno e DoT leve (nao punitivo)")
	# Sair da poca encerra apos poucos segundos.
	game.player.global_position = Vector3(2000, 0.5, 60)
	for i in range(40):
		game._update_poison(0.1)
	failures += _check(game.poison_timer <= 0.0,
		"sair da poca encerra o veneno")
	# Antidoto cura na hora.
	game.apply_poison(6.0)
	var antidote_uid := ""
	for inst in game.player.state["inventario"]:
		if str(inst["id"]) == "antidoto_pantano":
			antidote_uid = str(inst["uid"])
	failures += _check(antidote_uid != "", "antidoto na mochila")
	game.use_consumable(antidote_uid)
	failures += _check(game.poison_timer <= 0.0,
		"antidoto cura o veneno na hora")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Sapo: cospe veneno a distancia (dano + veneno).
	game.cure_poison()
	game.player.global_position = frog_e.global_position + Vector3(0, 0.5, 7)
	frog_e.state = "chase"
	frog_e.spit_timer = 0.01
	frog_e.leap_timer = 99.0
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before
		and game.poison_timer > 0.0,
		"sapo cospe veneno (dano magico + envenena)")
	game.cure_poison()
	# Sapo: salta em direcao ao jogador.
	game.player.global_position = frog_e.global_position + Vector3(0, 0.5, 6)
	frog_e.leap_timer = 0.01
	frog_e.spit_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(frog_e.leap_time > 0.0
		or frog_e.velocity.length() > 6.0,
		"sapo salta em direcao ao jogador")
	# Espectro: teleporta para perto do jogador.
	game.player.global_position = specter_e.global_position + Vector3(0, 0.5, 10)
	specter_e.state = "chase"
	specter_e.teleport_timer = 0.01
	specter_e.curse_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(specter_e.global_position.distance_to(
		game.player.global_position) < 6.0,
		"espectro teleporta para perto do jogador")
	# Crocodilo: emerge em emboscada e acerta quem esta perto.
	game.player.hp = game.player.max_hp()
	croc_e.submerged = true
	croc_e.body_root.position.y = -0.85
	game.player.global_position = croc_e.global_position + Vector3(0, 0.5, 2.5)
	croc_e.state = "chase"
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(not croc_e.submerged
		and game.player.hp < hp_before,
		"crocodilo emerge em emboscada e morde")
	# --- guardia: fases, cone, poca e morte --------------------------
	game.player.hp = game.player.max_hp()
	game.cure_poison()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.state = "chase"
	boss.slam_timer = 99.0
	boss.breath_timer = 99.0
	boss.pool_timer = 99.0
	boss.hp = boss.max_hp * 0.6
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 2, "guardia entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3, "guardia entra na fase 3 a 30%")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"cone toxico telegrafado")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before
		and game.poison_timer > 0.0,
		"cone toxico acerta e envenena quem fica dentro")
	game.cure_poison()
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"cone toxico nao acerta fora da area")
	# Poca telegrafada sob o jogador vira poca de verdade.
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.pool_timer = 0.01
	boss.breath_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(boss.pool_telegraph > 0.0
		and boss.pool_marker != null,
		"poca de veneno telegrafada sob o jogador")
	boss.pool_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.dynamic_pools.size() >= 1,
		"poca da guardia surge apos o telegrafo")
	game.player.global_position = boss.pool_pos + Vector3(0, 0.5, 0)
	game.cure_poison()
	game._update_poison(0.1)
	failures += _check(game.poison_timer > 0.0,
		"poca da guardia envenena igual as fixas")
	game.cure_poison()
	# Portal do Andar 6 selado antes da guardia.
	game.player.global_position = game.floor5_info["portal6_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5,
		"portal do Andar 6 selado antes da Guardia")
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	failures += _check(boss.dead
		and bool(game.player.state.get("guardia_pantano_derrotada", false))
		and QuestSystem.is_done(game.player.state, "f5_guardia")
		and boss.respawn_timer > 230.0,
		"matar a guardia conclui a cadeia e agenda respawn de 240s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f6_chegada",
		"cadeia continua com a chegada as Terras de Ignis")
	# Portal do Andar 6 abre apos a Guardia (v0.13.0) e a volta e livre.
	game.player.global_position = game.floor5_info["portal6_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 6
		and game.player.global_position.x > 2400.0,
		"portal 5->6 leva as Terras de Ignis apos a Guardia")
	game.player.global_position = game.floor6_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5,
		"portal de retorno 6->5 sempre livre")
	# --- volta sempre livre + save no Andar 5 ------------------------
	game.player.global_position = game.floor5_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 4
		and game.player.global_position.x > 1400.0
		and game.player.global_position.x < 1900.0,
		"portal de retorno 5->4 sempre livre")
	game.player.global_position = game.floor4_info["portal5_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 5, "ida de novo ao Andar 5")
	var state5: Dictionary = game.player.state.duplicate(true)
	state5["andar"] = 5
	state5["pos"] = [2000, 1, 60]
	game.start_game(state5)
	await process_frame
	failures += _check(game.current_floor == 5
		and game.player.global_position.x > 1900.0
		and QuestSystem.is_done(game.player.state, "f5_guardia"),
		"save do Andar 5 reabre no Pantano com missoes")
	# Save antigo (v0.11) sem flags novas migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("guardia_pantano_derrotada")
	old_state["andar"] = 4
	old_state["pos"] = [1500, 1, 60]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 4
		and game.player.state.has("guardia_pantano_derrotada"),
		"save antigo migra com flags padrao")
	if failures == 0:
		print("ETHERIA FLOOR5: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR5: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
