extends SceneTree
## Teste v0.6.0: cadeia principal, secundarias, coleta consome itens,
## migracao de save com Guardiao derrotado, rastreador.
## Rodar: godot --headless --path . -s tests/test_quests.gd

func _init() -> void:
	var failures := 0
	failures += _check(QuestSystem.main_chain().size() == 7, "7 missoes principais")
	failures += _check(QuestSystem.side_quests().size() >= 5, "5+ secundarias")
	var state := {"nome": "Leon", "classe": "espadachim", "level": 1,
		"inventario": [], "equipamentos": {}, "materiais": {}}
	ItemSystem.ensure_state(state)
	QuestSystem.ensure_state(state)
	failures += _check(QuestSystem.current_main_id(state) == "m1_mira",
		"cadeia comeca falando com Mira")
	var done := QuestSystem.record_event(state, "falar", "mira")
	failures += _check(done == ["m1_mira"]
		and QuestSystem.current_main_id(state) == "m2_slimes",
		"falar com Mira conclui e ativa slimes")
	for i in range(5):
		done = QuestSystem.record_event(state, "cacada", "slime")
	failures += _check(done == ["m2_slimes"], "5 slimes concluem a missao")
	for i in range(4):
		done = QuestSystem.record_event(state, "cacada", "lobo")
	failures += _check(done == ["m3_lobos"], "4 lobos concluem a missao")
	# Coleta: so conclui com os itens e consome ao entregar.
	done = QuestSystem.record_event(state, "coleta", "")
	failures += _check(done.is_empty(), "coleta incompleta nao conclui")
	ItemSystem.add_item(state, ItemSystem.make_instance("gelatina_slime", "comum", 5))
	ItemSystem.add_item(state, ItemSystem.make_instance("erva_curativa", "comum", 3))
	var gel_before := ItemSystem.material_count(state, "gelatina_slime")
	done = QuestSystem.record_event(state, "coleta", "")
	failures += _check(done == ["m4_coleta"]
		and ItemSystem.material_count(state, "gelatina_slime") == gel_before - 5,
		"coleta conclui e consome os itens")
	done = QuestSystem.record_event(state, "explorar", "ruinas_nordeste")
	failures += _check(done == ["m5_ruinas"], "explorar ruinas conclui")
	done = QuestSystem.record_event(state, "cacada", "guardiao_vale")
	failures += _check(done == ["m6_guardiao"], "Guardiao conclui")
	done = QuestSystem.record_event(state, "portal", "portal")
	failures += _check(done == ["m7_portal"]
		and QuestSystem.current_main_id(state) == "f2_mira_lia",
		"portal fecha o Andar 1 e abre a cadeia de Lumen")
	# Secundarias: aceitar, progresso, entrega.
	var accept := QuestSystem.accept_side(state, "s3_entrega")
	failures += _check(bool(accept["ok"]), "aceitar secundaria de entrega")
	done = QuestSystem.record_event(state, "entrega", "tomas")
	failures += _check(done == ["s3_entrega"], "entrega ao anciao conclui")
	failures += _check(not bool(QuestSystem.accept_side(state, "s3_entrega")["ok"]),
		"nao repete secundaria concluida")
	# Migracao: save antigo com Guardiao derrotado.
	var old := {"nome": "Antigo", "classe": "mago_arcano", "level": 9,
		"guardiao_derrotado": true, "slimes_derrotados": 20,
		"inventario": [], "equipamentos": {}, "materiais": {}}
	ItemSystem.ensure_state(old)
	QuestSystem.ensure_state(old)
	failures += _check(QuestSystem.current_main_id(old) == "m7_portal",
		"save antigo migra para a missao do portal")
	# Completa tambem o Andar 2: cadeia segue para Drakmor (v0.10.0).
	QuestSystem.record_event(state, "falar", "lia")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "espirito_lumen")
	ItemSystem.add_item(state, ItemSystem.make_instance("essencia_lumen", "comum", 5))
	QuestSystem.record_event(state, "coleta", "essencia_lumen")
	QuestSystem.record_event(state, "cacada", "guardiao_floresta")
	failures += _check(QuestSystem.current_main_id(state) == "f3_chegada",
		"cadeia segue para as Montanhas de Drakmor")
	# Completa o Andar 3: cadeia segue para Sahr (v0.11.0).
	QuestSystem.record_event(state, "falar", "dalia")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "lobo_neve")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_drakmor", "comum", 5))
	ItemSystem.add_item(state, ItemSystem.make_instance("minerio_drakmor", "comum", 4))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "guardiao_drakmor")
	failures += _check(QuestSystem.current_main_id(state) == "f4_chegada",
		"cadeia segue para o Deserto de Sahr")
	# Completa o Andar 4: cadeia segue para o Pantano das Sombras.
	QuestSystem.record_event(state, "falar", "amira")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "escorpiao_areia")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_sahr", "comum", 5))
	ItemSystem.add_item(state, ItemSystem.make_instance("fruta_cacto", "comum", 4))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "guardiao_sahr")
	failures += _check(QuestSystem.current_main_id(state) == "f5_chegada",
		"cadeia segue para o Pantano das Sombras")
	# Completa o Andar 5: cadeia segue para as Terras de Ignis.
	QuestSystem.record_event(state, "falar", "lira")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "sapo_venenoso")
	ItemSystem.add_item(state, ItemSystem.make_instance("lotus_negra", "comum", 4))
	ItemSystem.add_item(state, ItemSystem.make_instance("cogumelo_luminoso", "comum", 5))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "guardia_pantano")
	failures += _check(QuestSystem.current_main_id(state) == "f6_chegada",
		"cadeia segue para as Terras de Ignis")
	# Completa o Andar 6 (incl. missao das montarias): cadeia segue
	# para o Arquipelago Celeste.
	QuestSystem.record_event(state, "falar", "vera")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "salamandra_lava")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_brasa", "comum", 4))
	ItemSystem.add_item(state, ItemSystem.make_instance("erva_cinza", "comum", 3))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "guardiao_ignis")
	failures += _check(QuestSystem.current_main_id(state) == "f7_chegada",
		"cadeia segue para o Arquipelago Celeste")
	# Completa o Andar 7: cadeia segue para o Reino Esquecido.
	QuestSystem.record_event(state, "falar", "aurora")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "harpia_celeste")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_celeste", "comum", 4))
	ItemSystem.add_item(state, ItemSystem.make_instance("erva_celeste", "comum", 3))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "guardiao_celeste")
	failures += _check(QuestSystem.current_main_id(state) == "f8_chegada",
		"cadeia segue para o Reino Esquecido")
	# Completa o Andar 8: cadeia segue para o Dominio Abissal.
	QuestSystem.record_event(state, "falar", "lysandra")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "cavaleiro_espectral")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_espectral", "comum", 4))
	ItemSystem.add_item(state, ItemSystem.make_instance("erva_memorial", "comum", 3))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "rei_esquecido")
	failures += _check(QuestSystem.current_main_id(state) == "f9_chegada",
		"cadeia segue para o Dominio Abissal")
	# Completa o Andar 9: cadeia segue para o Trono Celestial.
	QuestSystem.record_event(state, "falar", "vesper")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "devorador_vazio")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_violeta", "comum", 4))
	ItemSystem.add_item(state, ItemSystem.make_instance("erva_umbral", "comum", 3))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "senhor_abissal")
	failures += _check(QuestSystem.current_main_id(state) == "f10_chegada",
		"cadeia segue para o Trono Celestial")
	# Completa o Andar 10: torre completa 10/10 no rastreador.
	QuestSystem.record_event(state, "falar", "serena")
	for i in range(6):
		QuestSystem.record_event(state, "cacada", "sentinela_celestial")
	ItemSystem.add_item(state, ItemSystem.make_instance("cristal_aurora", "comum", 4))
	ItemSystem.add_item(state, ItemSystem.make_instance("erva_amanhecer", "comum", 3))
	QuestSystem.record_event(state, "coleta", "")
	QuestSystem.record_event(state, "cacada", "supremo_guardiao_trono")
	failures += _check(QuestSystem.current_main_id(state) == ""
		and QuestSystem.tracker_lines(state)[0].contains("10/10"),
		"rastreador mostra torre concluida 10/10")
	if failures == 0:
		print("ETHERIA QUESTS: TODOS PASSARAM")
	else:
		printerr("ETHERIA QUESTS: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
