extends SceneTree
## Teste v0.17.0: Andar 9 — Dominio Abissal. Portal 8<->9 com trava
## da missao do Rei Esquecido, portal do Andar 10 selado ate o Senhor
## (depois abre o Trono Celestial, retorno livre),
## vila das sombras iluminada, fendas do vazio, cristais violeta,
## cachoeiras invertidas, santuario umbral, pontes de obsidiana e
## arena abissal; mecanica de luz leve (lanterna do jogador com
## raio quente, zonas iluminadas que regeneram, escuridao legivel),
## inimigos 46-50 (investida do devorador, teleporte/maldicao do
## cultista, golpe telegrafado da besta), Senhor Abissal em 3 fases
## com invocacao com teto, sopro do vazio e zonas que puxam
## telegrafadas, missoes 4+2, coleta/baus/receitas, viagem rapida,
## clima de motas do vazio/bruma abissal, save no andar e migracao.
## Boot continua leve: so o Andar 1 e construido no titulo.
## Rodar: godot --headless --path . -s tests/test_floor9.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var failures := 0
	# --- dados -------------------------------------------------------
	for enemy_id in ["devorador_vazio", "cultista_umbral",
			"besta_abissal", "senhor_abissal"]:
		failures += _check(not GameData.enemy_by_id(enemy_id).is_empty(),
			"inimigo do Andar 9: " + enemy_id)
	var boss_data := GameData.enemy_by_id("senhor_abissal")
	failures += _check(bool(boss_data.get("elite", false))
		and bool(boss_data.get("sopro", false))
		and float(boss_data.get("respawn", 0)) >= 360.0,
		"Senhor Abissal: elite, sopro do vazio e respawn longo")
	for item_id in ["nucleo_vazio", "selo_umbral", "garra_abissal",
			"coracao_abismo", "cristal_violeta", "erva_umbral",
			"madeira_sombra", "pedra_abissal", "cha_umbral",
			"manto_abissal", "amuleto_abissal", "elmo_abissal"]:
		failures += _check(not ItemSystem.def_by_id(item_id).is_empty(),
			"item do Andar 9: " + item_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 16
	for enemy_id in ["devorador_vazio", "cultista_umbral",
			"besta_abissal", "senhor_abissal"]:
		var got_drop := false
		for attempt in range(20):
			if not ItemSystem.roll_drops(enemy_id,
					"mago_elemental", rng).is_empty():
				got_drop = true
				break
		failures += _check(got_drop, "drop adaptado a classe: " + enemy_id)
	failures += _check(QuestSystem.main_chain9().size() == 4,
		"4 missoes principais do Andar 9")
	failures += _check(not QuestSystem.by_id("s20_santuario").is_empty()
		and not QuestSystem.by_id("s21_garras").is_empty(),
		"2 missoes secundarias do Andar 9")
	for node_type in ["cristal_violeta_no", "erva_umbral_no",
			"arvore_sombra", "veio_abissal_no"]:
		failures += _check(not ProfessionSystem.gather_info(node_type).is_empty(),
			"coleta do Andar 9: " + node_type)
	var recipe_ids: Array = []
	for recipe in ProfessionSystem.recipes():
		recipe_ids.append(str(recipe["id"]))
	for recipe_id in ["r_manto_abissal", "r_amuleto_abissal",
			"r_elmo_abissal", "r_cha_umbral", "r_elixir_abissal"]:
		failures += _check(recipe_id in recipe_ids, "receita: " + recipe_id)
	# Escala de balanceamento nos niveis de zona 46-50.
	var dev_stats := Combat.enemy_stats(
		GameData.enemy_by_id("devorador_vazio"), 46)
	var boss_stats := Combat.enemy_stats(boss_data, 50)
	failures += _check(float(dev_stats["hp"]) > 1000.0
		and float(boss_stats["hp"]) > float(dev_stats["hp"]) * 2.5
		and float(boss_stats["dano"]) > float(dev_stats["dano"]),
		"escala 46-50: senhor bem acima dos devoradores")
	# --- clima do Abismo (puro/deterministico) -----------------------
	var f9_weather := {}
	for block in range(60):
		f9_weather[WeatherSystem.weather_for_floor(9,
			1700000000 + block * 10800)] = true
	failures += _check(f9_weather.has("motas_vazio")
		and f9_weather.has("bruma_abissal"),
		"clima Andar 9: motas do vazio e bruma alternam")
	failures += _check(str(WeatherSystem.weather_info("motas_vazio")["nome"])
			== "Motas do vazio"
		and str(WeatherSystem.weather_info("bruma_abissal")["nome"])
			== "Bruma abissal",
		"clima Andar 9: nomes no HUD")
	# --- cena: boot leve + trava do portal 8 -> 9 --------------------
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	failures += _check(game.enemies.size() == 18
		and not game.built_floors.has(9),
		"boot constroi so o Andar 1 (Andar 9 sob demanda)")
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	attrs["forca"] = int(attrs["forca"]) + 220
	attrs["vitalidade"] = int(attrs["vitalidade"]) + 140
	var done := ["m1_mira", "m2_slimes", "m3_lobos", "m4_coleta",
		"m5_ruinas", "m6_guardiao", "m7_portal", "f2_mira_lia",
		"f2_espiritos", "f2_essencia", "f2_guardiao", "f3_chegada",
		"f3_cacada", "f3_cristais", "f3_guardiao", "f4_chegada",
		"f4_cacada", "f4_cristais", "f4_guardiao", "f5_chegada",
		"f5_cacada", "f5_lotus", "f5_guardia", "f6_chegada",
		"f6_cacada", "f6_montaria", "f6_guardiao", "f7_chegada",
		"f7_cacada", "f7_cristais", "f7_guardiao", "f8_chegada",
		"f8_cacada", "f8_cristais"]
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "humano",
		"level": 46, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 6000,
		"pocoes_hp": 12, "pocoes_mp": 10, "slimes_derrotados": 5,
		"materiais": {}, "pos": [3500, 1, 56], "guardiao_derrotado": true,
		"guardiao_floresta_derrotado": true,
		"guardiao_drakmor_derrotado": true,
		"guardiao_sahr_derrotado": true,
		"guardia_pantano_derrotada": true,
		"guardiao_ignis_derrotado": true,
		"guardiao_celeste_derrotado": true,
		"montarias": {"possuidas": ["cavalo", "lobo_gigante"],
			"selecionada": "cavalo"},
		"abates": 540, "dominio": {"espadachim": 46, "xp": 7600},
		"andar": 8, "versao_save": 1,
		"missoes": {"ativas": {"f8_rei": 0}, "concluidas": done}})
	await process_frame
	for _f in [2, 3, 4, 5, 6, 7, 8, 9]:
		game._ensure_floor(_f)
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0, 8: 0, 9: 0}
	var boss: Node3D = null
	var dev_e: Node3D = null
	var beast_e: Node3D = null
	var cult_e: Node3D = null
	var levels_ok := true
	for e in game.enemies:
		counts[int(e.floor_id)] = int(counts[int(e.floor_id)]) + 1
		if int(e.floor_id) == 9:
			if int(e.zone_level) < 46 or int(e.zone_level) > 50:
				levels_ok = false
			match str(e.data["id"]):
				"senhor_abissal":
					boss = e
				"devorador_vazio":
					if dev_e == null:
						dev_e = e
				"besta_abissal":
					if beast_e == null:
						beast_e = e
				"cultista_umbral":
					if cult_e == null:
						cult_e = e
	failures += _check(int(counts[1]) == 18 and int(counts[9]) == 17
		and game.enemies.size() == 154,
		"154 inimigos nos andares 1-9 (17 no Abismo)")
	failures += _check(levels_ok and boss != null
		and int(boss.zone_level) == 50,
		"zonas do Andar 9 nos niveis 46-50, senhor 50")
	failures += _check(not game.floor_roots[9].visible
		and game.floor_roots[8].visible,
		"so o andar atual fica visivel/simula")
	game.player.global_position = game.floor8_info["portal9_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8,
		"portal 8->9 selado antes da missao do Rei Esquecido")
	game.player.state["missoes"]["concluidas"].append("f8_rei")
	game.player.state["missoes"]["ativas"].erase("f8_rei")
	game.player.state["rei_esquecido_derrotado"] = true
	QuestSystem.ensure_state(game.player.state)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9
		and int(game.player.state["andar"]) == 9
		and game.player.global_position.x > 3900.0,
		"portal 8->9 leva ao Dominio Abissal e salva o andar")
	failures += _check(QuestSystem.current_main_id(game.player.state)
		== "f9_chegada", "cadeia continua com a chegada ao Abismo")
	failures += _check(game.weather.current_weather in ["motas_vazio",
			"bruma_abissal"]
		and game.floor_roots[9].visible and not game.floor_roots[8].visible,
		"clima de motas/bruma e so o Andar 9 visivel")
	failures += _check(game.floor_name(9) == "Domínio Abissal"
		and game.active_world_info()["npcs"].size() == 4
		and game.active_world_info()["portals"].size() == 2
		and game.active_world_info()["lit_zones"].size() == 8
		and game.active_world_info()["paths"].size() == 6
		and game.active_world_info()["zones"].size() == 9,
		"nome, 4 NPCs, 2 portais, 8 zonas iluminadas, 6 trilhas, 9 zonas")
	# --- mecanica de luz: lanterna + zona iluminada ------------------
	game.player.global_position = Vector3(4000, 0.5, 56)
	game._update_abyss(0.1)
	failures += _check(game._lantern != null and game._lantern.visible
		and game._lantern_light.omni_range >= 14.0
		and game._lantern.global_position.distance_to(
			game.player.global_position) < 0.5,
		"lanterna do jogador acende e segue no Andar 9")
	failures += _check(game._in_lit_zone(),
		"vila das sombras e zona iluminada segura")
	game.player.hp = game.player.max_hp() * 0.5
	game.player.mp = game.player.max_mp() * 0.5
	var hp_lit: float = game.player.hp
	var mp_lit: float = game.player.mp
	game._update_abyss(2.0)
	failures += _check(game.player.hp > hp_lit and game.player.mp > mp_lit,
		"zona iluminada regenera HP e MP devagar")
	game.player.global_position = Vector3(4000, 0.5, 16)
	failures += _check(not game._in_lit_zone(),
		"fendas do vazio ficam fora das zonas iluminadas")
	# Escuridao legivel: ambiente minimo garantido no Andar 9.
	game.day_cycle.set_floor_fog(9)
	failures += _check(game.day_cycle.env.environment.ambient_light_energy >= 0.3
		and game.day_cycle.env.environment.fog_density < 0.005,
		"escuridao legivel: ambiente minimo e neblina moderada")
	# --- missoes principais ------------------------------------------
	var coins_before := int(game.player.state["moedas"])
	game.player.global_position = game.floor9_info["npcs"]["vesper"] \
		+ Vector3(0, 0.5, 2)
	game.press_interact()
	await process_frame
	failures += _check(QuestSystem.is_done(game.player.state, "f9_chegada")
		and int(game.player.state["moedas"]) > coins_before
		and QuestSystem.current_main_id(game.player.state) == "f9_cacada",
		"falar com Vesper conclui a chegada com recompensa")
	for i in range(6):
		game._quest_event("cacada", "devorador_vazio")
	failures += _check(QuestSystem.is_done(game.player.state, "f9_cacada")
		and QuestSystem.current_main_id(game.player.state) == "f9_cristais",
		"cacada de devoradores conclui e avanca a cadeia")
	# Coleta real num cristal violeta do santuario.
	var crystal_before := ItemSystem.material_count(game.player.state,
		"cristal_violeta")
	game.player.global_position = Vector3(3944, 0.5, -22)
	game.press_interact()
	await process_frame
	failures += _check(ItemSystem.material_count(game.player.state,
		"cristal_violeta") > crystal_before,
		"cristal violeta coleta de verdade")
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("cristal_violeta", "comum", 6, rng))
	ItemSystem.add_item(game.player.state,
		ItemSystem.make_instance("erva_umbral", "comum", 5, rng))
	game._quest_event("coleta", "")
	failures += _check(QuestSystem.is_done(game.player.state, "f9_cristais")
		and QuestSystem.current_main_id(game.player.state) == "f9_senhor",
		"coleta das lanternas conclui e avanca para o Senhor")
	# Fabricacao com materiais novos.
	ProfessionSystem.learn(game.player.state, "artesao")
	ProfessionSystem.gain_xp(game.player.state, "artesao", 1400)
	for mat_id in ["cristal_violeta", "nucleo_vazio", "fibra_vegetal"]:
		ItemSystem.add_item(game.player.state,
			ItemSystem.make_instance(mat_id, "comum", 4, rng))
	var craft := ProfessionSystem.craft(game.player.state,
		"r_amuleto_abissal", rng)
	failures += _check(bool(craft.get("ok", false))
		and ItemSystem.material_count(game.player.state,
			"amuleto_abissal") >= 1,
		"receita do amuleto fabrica com materiais do Abismo")
	# --- secundarias, bau e viagem rapida ----------------------------
	game.accept_quest("s20_santuario")
	game.player.global_position = Vector3(3950, 0.5, -30)
	game._check_discovery()
	failures += _check(QuestSystem.is_done(game.player.state,
		"s20_santuario"),
		"secundaria do santuario conclui ao explorar")
	var shrine_discovered := false
	for point in game.travel_points():
		if str(point["id"]) == "f9_santuario" and bool(point["descoberto"]):
			shrine_discovered = true
	failures += _check(shrine_discovered,
		"ponto de viagem do santuario descoberto")
	game.player.global_position = Vector3(4000, 0.5, 56)
	game._check_discovery()
	game.fast_travel("f9_vila")
	failures += _check(game.player.global_position.distance_to(
		Vector3(4000, 1, 56)) < 3.0,
		"viagem rapida do Andar 9 (vila descoberta explorando)")
	coins_before = int(game.player.state["moedas"])
	game.player.global_position = Vector3(3991, 0.5, 44)
	game.press_interact()
	await process_frame
	failures += _check("bau_f9_vila" in game.player.state["baus_abertos"]
		and int(game.player.state["moedas"]) > coins_before,
		"bau da vila abre e paga moedas")
	# --- comportamentos dos inimigos novos ---------------------------
	game.player.hp = game.player.max_hp()
	# Devorador: flutua e investe de boca aberta.
	game.player.global_position = dev_e.global_position + Vector3(0, 0.5, 8)
	dev_e.state = "chase"
	dev_e.swoop_timer = 0.01
	dev_e.swoop_time = 0.0
	await physics_frame
	await physics_frame
	failures += _check(dev_e.swoop_time > 0.0
		or dev_e.velocity.length() > 7.0,
		"devorador do vazio investe em direcao ao jogador")
	failures += _check(dev_e.body_root.position.y > 0.3,
		"devorador flutua acima do chao")
	# Besta: telegrafa o golpe pesado.
	game.player.hp = game.player.max_hp()
	game.player.global_position = beast_e.global_position + Vector3(0, 0.5, 3)
	beast_e.state = "chase"
	beast_e.slam_timer = 0.01
	beast_e.slam_telegraph = 0.0
	await physics_frame
	await physics_frame
	failures += _check(beast_e.slam_telegraph > 0.0
		and beast_e.slam_ring != null,
		"besta abissal telegrafa o golpe pesado")
	var hp_before: float = game.player.hp
	beast_e.slam_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"golpe da besta acerta quem fica no circulo")
	# Cultista: teleporta e amaldicoa a distancia.
	game.player.hp = game.player.max_hp()
	game.player.global_position = cult_e.global_position + Vector3(0, 0.5, 10)
	cult_e.state = "chase"
	cult_e.teleport_timer = 0.01
	cult_e.curse_timer = 99.0
	var cult_home: Vector3 = cult_e.global_position
	await physics_frame
	await physics_frame
	failures += _check(cult_e.global_position.distance_to(cult_home) > 2.0
		and cult_e.global_position.distance_to(
			game.player.global_position) < 6.0,
		"cultista umbral teleporta para perto do jogador")
	game.player.hp = game.player.max_hp()
	game.player.global_position = cult_e.global_position + Vector3(0, 0.5, 7)
	cult_e.teleport_timer = 99.0
	cult_e.curse_timer = 0.01
	hp_before = game.player.hp
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"cultista umbral amaldicoa a distancia")
	# --- senhor: fases, sopro, zona do vazio, invocacao e morte ------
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
	failures += _check(boss.boss_phase == 2, "senhor entra na fase 2 a 65%")
	boss.hp = boss.max_hp * 0.25
	await physics_frame
	await physics_frame
	failures += _check(boss.boss_phase == 3, "senhor entra na fase 3 a 30%")
	failures += _check(boss.body_root.position.y > 0.3,
		"senhor flutua sobre a arena abissal")
	boss.breath_timer = 0.01
	await physics_frame
	await physics_frame
	failures += _check(boss.breath_telegraph > 0.0
		and boss.breath_marker != null,
		"sopro do vazio telegrafado")
	hp_before = game.player.hp
	boss.breath_telegraph = 0.01
	await physics_frame
	await physics_frame
	failures += _check(game.player.hp < hp_before,
		"sopro do vazio acerta quem fica no cone")
	hp_before = game.player.hp
	game.player.global_position = boss.global_position + Vector3(9, 0.5, 0)
	boss.breath_dir = Vector3(0, 0, 1)
	boss._breath_land(game.player)
	failures += _check(game.player.hp == hp_before,
		"sopro do vazio nao acerta fora da area")
	game._clear_dynamic_pools()
	# Zona do vazio telegrafada sob o jogador (puxa para o centro).
	game.player.hp = game.player.max_hp()
	game.player.global_position = boss.global_position + Vector3(0, 0.5, 9)
	boss.pool_timer = 0.01
	boss.breath_timer = 99.0
	await physics_frame
	await physics_frame
	failures += _check(boss.pool_telegraph > 0.0
		and boss.pool_marker != null,
		"zona do vazio telegrafada sob o jogador")
	boss.pool_telegraph = 0.01
	await physics_frame
	await physics_frame
	var boss_void := false
	for pool in game.dynamic_pools:
		if str(pool.get("tipo", "")) == "vazio":
			boss_void = true
	failures += _check(boss_void, "zona do vazio surge apos o telegrafo")
	game.player.global_position = boss.pool_pos + Vector3(1.5, 0.5, 0)
	hp_before = game.player.hp
	game._update_abyss(0.7)
	failures += _check(game.player.hp < hp_before
		and game.player.external_push.length() > 1.5
		and game.player.external_push.x < 0.0,
		"zona do vazio fere e puxa para o centro")
	game._clear_dynamic_pools()
	game.player.external_push = Vector3.ZERO
	# Invocacao de servos do vazio (temporarios, teto de 3).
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
		"senhor invoca servos do vazio com teto")
	game.spawn_boss_minions(boss)
	game.spawn_boss_minions(boss)
	var minions_capped := 0
	for e in game.enemies:
		if e.summoned and not e.dead:
			minions_capped += 1
	failures += _check(minions_capped <= 3,
		"invocacao respeita o teto de 3 servos")
	if not minions.is_empty():
		coins_before = int(game.player.state["moedas"])
		var xp_before := int(game.player.state.get("xp", 0))
		minions[0].take_damage(999999.0, game.player.global_position)
		await process_frame
		failures += _check(not is_instance_valid(minions[0])
				or minions[0] not in game.enemies,
			"servo invocado se dissolve ao cair")
		failures += _check(int(game.player.state["moedas"]) == coins_before
			and int(game.player.state.get("xp", 0)) == xp_before,
			"servo invocado nao da moedas nem XP")
	# Portal do Andar 10 selado antes do senhor.
	game.player.global_position = game.floor9_info["portal10_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9,
		"portal do Andar 10 selado antes do Senhor")
	boss.take_damage(999999.0, game.player.global_position)
	await process_frame
	var minions_left := 0
	for e in game.enemies:
		if e.summoned:
			minions_left += 1
	failures += _check(boss.dead
		and bool(game.player.state.get("senhor_abissal_derrotado", false))
		and QuestSystem.is_done(game.player.state, "f9_senhor")
		and boss.respawn_timer > 350.0
		and minions_left == 0,
		"matar o senhor conclui a cadeia, dissolve servos e agenda respawn de 360s")
	failures += _check(QuestSystem.current_main_id(game.player.state)
			== "f10_chegada",
		"cadeia continua com a chegada ao Trono Celestial")
	# Portal do Andar 10 abre apos o Senhor; retorno sempre livre.
	game.player.global_position = game.floor9_info["portal10_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 10
		and game.player.global_position.x > 4400.0,
		"portal 9->10 abre apos o Senhor Abissal")
	game.player.global_position = game.floor10_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9
		and game.player.global_position.x > 3900.0
		and game.player.global_position.x < 4400.0,
		"retorno 10->9 sempre livre")
	# --- volta livre + save no Andar 9 -------------------------------
	game.player.global_position = game.floor9_info["portal_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 8
		and game.player.global_position.x > 3400.0
		and game.player.global_position.x < 3900.0,
		"portal de retorno 9->8 sempre livre")
	game._update_abyss(0.1)
	failures += _check(not game._lantern.visible,
		"lanterna apaga fora do Andar 9")
	game.player.global_position = game.floor8_info["portal9_pos"] \
		+ Vector3(0, 1, 3)
	game.press_interact()
	await process_frame
	failures += _check(game.current_floor == 9, "ida de novo ao Andar 9")
	var state9: Dictionary = game.player.state.duplicate(true)
	state9["andar"] = 9
	state9["pos"] = [4000, 1, 56]
	game.start_game(state9)
	await process_frame
	failures += _check(game.current_floor == 9
		and game.player.global_position.x > 3900.0
		and QuestSystem.is_done(game.player.state, "f9_senhor"),
		"save do Andar 9 reabre no Dominio Abissal")
	# Save antigo (v0.15) sem os campos novos migra sem perder progresso.
	var old_state: Dictionary = game.player.state.duplicate(true)
	old_state.erase("senhor_abissal_derrotado")
	old_state["andar"] = 8
	old_state["pos"] = [3500, 1, 56]
	game.start_game(old_state)
	await process_frame
	failures += _check(game.current_floor == 8
		and game.player.state.has("senhor_abissal_derrotado")
		and QuestSystem.is_done(game.player.state, "f9_senhor"),
		"save antigo migra com flag do Senhor Abissal")
	if failures == 0:
		print("ETHERIA FLOOR9: TODOS PASSARAM")
	else:
		printerr("ETHERIA FLOOR9: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
