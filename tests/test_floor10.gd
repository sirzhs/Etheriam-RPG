extends SceneTree
## Teste v0.17.0: Andar 10 — Trono Celestial + conclusao da torre.
## Portal Abissal<->Trono apos o Senhor Abissal (retorno livre), vila/
## acampamento do amanhecer, pontes douradas, jardim das estrelas,
## observatorio, salao do coro, palacio e arena do trono; zonas do
## amanhecer que regeneram, inimigos 51-55 (golpe telegrafado da
## sentinela, mergulho do querubim, teleporte/luz da estrela viva),
## Supremo Guardiao em 3 fases com furia final, invocacao e zonas
## radiantes com teto, missoes 4+2 encerrando a cadeia, final com
## titulo Conquistador da Torre salvo, New Game+ liga/desliga sem
## apagar o personagem, creditos, coleta/baus/receitas, viagem
## rapida, clima de amanhecer estrelado/aurora dourada, save no
## andar e migracao. Boot leve: so o Andar 1 no titulo.
## Rodar: godot --headless --path . -s tests/test_floor10.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["sentinela_celestial", "querubim_guardiao",
			"estrela_viva", "supremo_guardiao_trono"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 10: " + enemy_id)
	var boss_data := GameData.enemy_by_id("supremo_guardiao_trono")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 390.0,
		"Supremo: elite, sopro radiante e respawn longo")
	for item_id in ["nucleo_aurora", "pena_querubim", "fragmento_estrela",
			"coracao_trono", "cristal_aurora", "erva_amanhecer",
			"madeira_aurora", "pedra_dourada", "cha_amanhecer",
			"manto_trono", "amuleto_trono", "elmo_trono"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 10: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for enemy_id in ["sentinela_celestial", "querubim_guardiao",
			"estrela_viva", "supremo_guardiao_trono"]:
		var got_drop := false
		for attempt in range(20):
			if not ItemSystem.roll_drops(enemy_id,
					"mago_elemental", rng).is_empty():
				got_drop = true
				break
		failures += _check(got_drop, "drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain10().size() == 4,
		"4 missoes principais do Andar 10")
	failures += _check(not QuestSystem.by_id("s22_observatorio").is_empty()
		and not QuestSystem.by_id("s23_fragmentos").is_empty(),
		"2 missoes secundarias do Andar 10")
	for node_type in ["cristal_aurora_no", "erva_amanhecer_no",
			"arvore_aurora", "veio_ouro_no"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 10: " + node_type)
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_trono", "r_amuleto_trono",
			"r_elmo_trono", "r_cha_amanhecer", "r_elixir_trono"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 51-55.
	var sent_stats := Combat.enemy_stats(
		GameData.enemy_by_id("sentinela_celestial"), 51)
	var boss_stats := Combat.enemy_stats(boss_data, 55)
	failures += _check(float(sent_stats["hp"]) > 1000.0
		and float(boss_stats["hp"]) > float(sent_stats["hp"]) * 2.5
		and float(boss_stats["dano"]) > float(sent_stats["dano"]),
		"escala 51-55: supremo bem acima das sentinelas")
	# --- clima do Trono (puro/deterministico) ------------------------
	var f10_weather := {}
	for block in range(60):
		f10_weather[WeatherSystem.weather_for_floor(10,
			1700000000 + block * 10800)] = true
	failures += _check(f10_weather.has("amanhecer_estrelado")
		and f10_weather.has("aurora_dourada"),
		"clima Andar 10: amanhecer estrelado e aurora alternam")
	failures += _check(str(WeatherSystem.weather_info("amanhecer_estrelado")["nome"])
			== "Amanhecer estrelado"
		and str(WeatherSystem.weather_info("aurora_dourada")["nome"])
			== "Aurora dourada",
		"clima Andar 10: nomes no HUD")
	# --- cena: boot leve + trava do portal 9 -> 10 -------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	failures += _check(game.enemies.size() == 18
		and not game.built_floors.has(10),
		"boot constroi so o Andar 1 (Andar 10 sob demanda)")
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 260
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 170
	var done := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais", "f3_guardiao", "f4_chegada",
		"f4_cacada", "f4_cristais", "f4_guardiao", "f5_chegada",
		"f5_cacada", "f5_lotus", "f5_guardia", "f6_chegada",
		"f6_cacada", "f6_montaria", "f6_guardiao", "f7_chegada",
		"f7_cacada", "f7_cristais", "f7_guardiao", "f8_chegada",
		"f8_cacada", "f8_cristais", "f8_rei", "f9_chegada",
		"f9_cacada", "f9_cristais"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 51, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 8000,
		"pocoes_hp": 14, "pocoes_mp": 12, "slimes_derrotados": 5,
		"materiais": {}, "pos": [4000, 1, 66], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"guardiao_ignis_derrotado": true,
		"guardiao_celeste_derrotado": true,
		"rei_esquecido_derrotado": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 620, "dominio": {"espadachim": 51, "xp": 9000},
		"andar": 9, "versao_save": 1,
		"missoes": {"ativas": {"f9_senhor": 0}, "concluidas": done}})
	await process_frame
	for _f in [2, 3, 4, 5, 6, 7, 8, 9, 10]:
		game._ensure_floor(_f)
	var counts := {}
	var boss: Node3D = null
	var sent_e: Node3D = null
	var cherub_e: Node3D = null
	var star_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts.get(int(e.floor_id), 0)) + 1
		if int(e.floor_id) == 10:
			if int(e.zone_level) < 51 or int(e.zone_level) > 55:
				levels_ok = false
			match str(e.data["id"]):
				"supremo_guardiao_trono":
					boss = e
				"sentinela_celestial":
					if sent_e == null:
						sent_e = e
				"querubim_guardiao":
					if cherub_e == null:
						cherub_e = e
				"estrela_viva":
					if star_e == null:
						star_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[10]) == 17
		and game.enemies.size() == 171,
		"171 inimigos nos andares 1-10 (17 no Trono)")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 55,
		"zonas do Andar 10 nos niveis 51-55, supremo 55")
	failures += _check(not game.floor_roots[10].visible
		and game.floor_roots[9].visible,
		"so o andar atual fica visivel/simula")
	game.player.global_position = game.floor9_info["portal10_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9,
		"portal 9->10 selado antes do Senhor Abissal")
	game.player.state["missoes"]["concluidas"].append("f9_senhor")
	game.player.state["missoes"]["ativas"].erase("f9_senhor")
	game.player.state["senhor_abissal_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 10
		and int(game.player.state["andar"]) == 10
		and game.player.global_position.x > 4400.0,
		"portal 9->10 leva ao Trono Celestial e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f10_chegada", "cadeia continua com a chegada ao Trono")
	failures += _check(game.weather.current_weather in ["amanhecer_estrelado",
			"aurora_dourada"]
		and game.floor_roots[10].visible and not game.floor_roots[9].visible,
		"clima do amanhecer e so o Andar 10 visivel")
	failures += _check(game.floor_name(10) == "Trono Celestial"
		and game.active_world_info()["npcs"].size() == 4
		and game.active_world_info()["portals"].size() == 1
		and game.active_world_info()["dawn_zones"].size() == 8
		and game.active_world_info()["paths"].size() == 6
		and game.active_world_info()["zones"].size() == 9,
		"nome, 4 NPCs, portal de retorno, 8 zonas do amanhecer, 6 trilhas, 9 zonas")
	# --- zonas do amanhecer + ceu radiante ---------------------------
	game.player.global_position = Vector3(4500, 0.5, 56)
	failures += _check(game._in_dawn_zone(),
		"vila do amanhecer e zona do amanhecer segura")
	game.player.hp = game.player.max_hp() * 0.5
	game.player.mp = game.player.max_mp() * 0.5
	var hp_dawn: float = game.player.hp
	var mp_dawn: float = game.player.mp
	game._update_throne(2.0)
	failures += _check(game.player.hp > hp_dawn and game.player.mp > mp_dawn,
		"zona do amanhecer regenera HP e MP devagar")
	game.player.global_position = Vector3(4500, 0.5, 16)
	failures += _check(not game._in_dawn_zone(),
		"pontes douradas ficam fora das zonas do amanhecer")
	game.day_cycle.set_floor_fog(10)
	failures += _check(game.day_cycle.env.environment.ambient_light_energy >= 0.5
		and game.day_cycle.env.environment.fog_density < 0.003,
		"amanhecer eterno: ambiente claro e neblina leve")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor10_info["npcs"]["serena"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f10_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f10_cacada",
		"falar com Serena conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "sentinela_celestial")
	failures += _check(QuestSystem.is_done(game.player.state, "f10_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f10_cristais",
		"cacada de sentinelas conclui e avanca a cadeia")
	# Coleta real num cristal da aurora do salao do coro.
	var crystal_before := ItemSystem.material_count(game.player.state,
		"cristal_aurora")
	game.player.global_position = Vector3(4444, 0.5, -22)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cristal_aurora") > crystal_before,
		"cristal da aurora coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_aurora", "comum", 6, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("erva_amanhecer", "comum", 5, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "f10_cristais")
		and QuestSystem.current_main_id(game.player.state) == "f10_supremo",
		"coleta das lamparinas conclui e avanca para o Supremo")
	# Fabricacao com materiais novos.
	ProfessionSystem.learn(game.player.state, "artesao")
	ProfessionSystem.gain_xp(game.player.state, "artesao", 1800)
	for mat_id in ["cristal_aurora", "nucleo_aurora", "fibra_vegetal"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 4, rng))
	var craft := ProfessionSystem.craft(game.player.state,
		"r_amuleto_trono", rng)
	failures += _check(bool(craft.get("ok", false))
		and ItemSystem.material_count(game.player.state,
			"amuleto_trono") >= 1,
		"receita do amuleto fabrica com materiais do Trono")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s22_observatorio")
	game.player.global_position = Vector3(4550, 0.5, 18)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state,
		"s22_observatorio"),
		"secundaria do observatorio conclui ao explorar")
	var obs_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f10_observatorio" and bool(point["descoberto"]):
			obs_discovered = true
	failures += _check(obs_discovered,
		"ponto de viagem do observatorio descoberto")
	game.player.global_position = Vector3(4500, 0.5, 56)
	game._check_discovery()
	game.fast_travel("f10_vila")
	failures += _check(game.player.global_position.distance_to(
		Vector3(4500, 1, 56)) < 3.0,
		"viagem rapida do Andar 10 (vila descoberta explorando)")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(4491, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f10_vila" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau da vila abre e paga moedas")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Querubim: voa e mergulha.
	game.player.global_position = cherub_e.global_position + Vector3(0, 0.5, 8)
	cherub_e.state = "chase"
	cherub_e.swoop_timer = 0.01
	cherub_e.swoop_time = 0.0
	await physics_frame
	await physics_frame
	failures += _check(cherub_e.swoop_time > 0.0
		or cherub_e.velocity.length() > 7.0,
		"querubim guardiao mergulha em direcao ao jogador")
	failures += _check(cherub_e.body_root.position.y > 0.3,
		"querubim voa acima do chao")
	# Sentinela: telegrafa o golpe pesado.
	game.player.hp = game.player.max_hp()
	game.player.global_position = sent_e.global_position + Vector3(0, 0.5, 3)
	sent_e.state = "chase"
	sent_e.slam_timer = 0.01
	sent_e.slam_telegraph = 0.0
	await physics_frame
	await physics_frame
	failures += _check(sent_e.slam_telegraph > 0.0
		and sent_e.slam_ring != null,
		"sentinela celestial telegrafa o golpe pesado")
	var hp_before: float = game.player.hp
	sent_e.slam_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"golpe da sentinela acerta quem fica no circulo")
	# Estrela viva: teleporta e lanca luz a distancia.
	game.player.hp = game.player.max_hp()
	game.player.global_position = star_e.global_position + Vector3(0, 0.5, 10)
	star_e.state = "chase"
	star_e.teleport_timer = 0.01
	star_e.curse_timer = 99.0
	var star_home: Vector3 = star_e.global_position
	await physics_frame
	await physics_frame
	failures += _check(star_e.global_position.distance_to(star_home) > 2.0
		and star_e.global_position.distance_to(
			game.player.global_position) < 6.0,
		"estrela viva teleporta para perto do jogador")
	game.player.hp = game.player.max_hp()
	game.player.global_position = star_e.global_position + Vector3(0, 0.5, 7)
	star_e.teleport_timer = 99.0
	star_e.curse_timer = 0.01
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"estrela viva lanca luz a distancia")
	# --- supremo: fases, sopro, zona radiante, invocacao e final -----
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
	failures += _check(boss.boss_phase == 2, "supremo entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3,
		"supremo entra na furia final (fase 3) a 30%")
	failures += _check(boss.body_root.position.y > 0.3,
		"supremo paira sobre a arena do trono")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"sopro radiante telegrafado")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"sopro radiante acerta quem fica no cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"sopro radiante nao acerta fora da area")
	game._clear_dynamic_pools()
	# Zona radiante telegrafada sob o jogador (teto de 3).
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.pool_timer = 0.01
	boss.breath_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(boss.pool_telegraph > 0.0
		and boss.pool_marker != null,
		"zona radiante telegrafada sob o jogador")
	boss.pool_telegraph = 0.01
	await physics_frame
	await physics_frame
	var boss_radiant := 0
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "radiante":
			boss_radiant += 1
	failures += _check(boss_radiant >= 1,
		"zona radiante surge apos o telegrafo")
	game.spawn_radiant_pool(game.player.global_position, 3.0, 7.0)
	game.spawn_radiant_pool(game.player.global_position, 3.0, 7.0)
	game.spawn_radiant_pool(game.player.global_position, 3.0, 7.0)
	game.spawn_radiant_pool(game.player.global_position, 3.0, 7.0)
	boss_radiant = 0
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "radiante":
			boss_radiant += 1
	failures += _check(boss_radiant <= 3,
		"zonas radiantes respeitam o teto de 3")
	game.player.global_position = boss.pool_pos + Vector3(1.0, 0.5, 0)
	hp_before = game.player.hp
	game._update_throne(0.7)
	failures += _check(game.player.hp < hp_before,
		"zona radiante fere quem fica na area marcada")
	game._clear_dynamic_pools()
	# Invocacao de guardas celestiais (temporarios, teto de 3).
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.summon_timer = 0.01
	await physics_frame
	await physics_frame
	var minions: Array = []
	for e in game.enemies:
		if e.summoned and not e.dead:
			minions.append(e)
	failures += _check(minions.size() >= 1 and minions.size() <= 3,
		"supremo invoca guardas celestiais com teto")
	game.spawn_boss_minions(boss)
	game.spawn_boss_minions(boss)
	var minions_capped := 0
	for e in game.enemies:
		if e.summoned and not e.dead:
			minions_capped += 1
	failures += _check(minions_capped <= 3,
		"invocacao respeita o teto de 3 guardas")
	if not minions.is_empty():
		coins_before = int(game.player.state["moedas"])
		var xp_before := int(game.player.state.get("xp", 0))
		minions[0].take_damage(999999.0, game.player.global_position)
		await process_frame
		failures += _check(not is_instance_valid(minions[0])
				or minions[0] not in game.enemies,
			"guarda invocado se dissolve ao cair")
		failures += _check(int(game.player.state["moedas"]) == coins_before
			and int(game.player.state.get("xp", 0)) == xp_before,
			"guarda invocado nao da moedas nem XP")
	# Matar o supremo: final, titulo, New Game+ e respawn.
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	var minions_left := 0
	for e in game.enemies:
		if e.summoned:
			minions_left += 1
	failures += _check(boss.dead
		and bool(game.player.state.get("supremo_guardiao_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f10_supremo")
		and boss.respawn_timer > 380.0
		and minions_left == 0,
		"matar o supremo conclui a cadeia, dissolve guardas e agenda respawn de 390s")
	failures += _check(bool(game.player.state.get("torre_concluida", false))
		and bool(game.player.state.get("titulo_conquistador", false))
		and bool(game.player.state.get("ng_plus_desbloqueado", false)),
		"final salva titulo Conquistador da Torre e desbloqueia New Game+")
	failures += _check("10/10" in
		str(QuestSystem.tracker_lines(game.player.state)[0]),
		"rastreador anuncia a torre concluida 10/10")
	# New Game+: liga (inimigos +5 niveis), desliga, personagem intacto.
	sent_e.rescale(int(game.player.state.get("level", 1)), false)
	var level_before := int(sent_e.scaled.get("nivel", 0))
	var coins_keep := int(game.player.state["moedas"])
	game.toggle_ng_plus()
	failures += _check(bool(game.player.state.get("ng_plus_ativo", false))
		and int(sent_e.scaled.get("nivel", 0)) == level_before + 5
		and int(game.player.state["moedas"]) == coins_keep
		and bool(game.player.state.get("titulo_conquistador", false)),
		"New Game+ liga com inimigos +5 niveis e personagem preservado")
	game.toggle_ng_plus()
	failures += _check(not bool(game.player.state.get("ng_plus_ativo", false))
		and int(sent_e.scaled.get("nivel", 0)) == level_before,
		"New Game+ desliga e volta ao normal")
	# Creditos abrem e fecham (titulo/pausa/final usam a mesma tela).
	game.show_credits()
	await process_frame
	failures += _check(game.credits_layer != null
		and is_instance_valid(game.credits_layer),
		"creditos abrem")
	game.close_credits()
	await process_frame
	failures += _check(game.credits_layer == null, "creditos fecham")
	# --- volta livre + save no Andar 10 ------------------------------
	game.player.global_position = game.floor10_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9
		and game.player.global_position.x > 3900.0
		and game.player.global_position.x < 4400.0,
		"portal de retorno 10->9 sempre livre")
	game.player.global_position = game.floor9_info["portal10_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 10, "ida de novo ao Andar 10")
	var state10: Dictionary = game.player.state.duplicate(true)
	state10["andar"] = 10
	state10["pos"] = [4500, 1, 66]
	game.start_game(state10)
	await process_frame
	failures += _check(game.current_floor == 10
		and game.player.global_position.x > 4400.0
		and QuestSystem.is_done(game.player.state, "f10_supremo")
		and bool(game.player.state.get("titulo_conquistador", false)),
		"save do Andar 10 reabre no Trono com o titulo")
	# Save antigo (v0.16) sem os campos novos migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	for flag in ["supremo_guardiao_derrotado", "torre_concluida",
			"titulo_conquistador", "ng_plus_desbloqueado",
			"ng_plus_ativo", "ng_plus_ciclos"]:
		old_state.erase(flag)
	old_state["andar"] = 9
	old_state["pos"] = [4000, 1, 66]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 9
		and game.player.state.has("ng_plus_ativo")
		and bool(game.player.state.get("titulo_conquistador", false))
		and QuestSystem.is_done(game.player.state, "f10_supremo"),
		"save antigo migra com titulo/NG+ do final concluido")
	if failures == 0:
		print("ETHERIA FLOOR10: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR10: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
