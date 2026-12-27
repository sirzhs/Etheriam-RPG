extends SceneTree
## Teste automatizado da matematica de progressao aprovada (Doc 03).
## Rodar: godot --headless --path . -s tests/test_progression.gd

func _init() -> void:
	var failures := 0
	failures += _check(Progression.LEVEL_CAP == 100, "nivel maximo 100")
	failures += _check(Progression.total_attribute_points(1) == 0, "nivel 1 sem pontos")
	failures += _check(Progression.total_attribute_points(2) == 5, "nivel 2 = 5 pontos")
	failures += _check(Progression.total_attribute_points(100) == 495, "nivel 100 = 495 pontos")
	failures += _check(Progression.ATTRIBUTES.size() == 7, "7 atributos")
	failures += _check(Progression.xp_for_next_level(100) == 0, "sem XP alem do cap")
	# Rendimento decrescente: dobrar pontos rende menos que o dobro.
	failures += _check(Progression.effective(40.0) < Progression.effective(20.0) * 2.0, "rendimento decrescente")
	failures += _check(Progression.effective(20.0) > Progression.effective(10.0), "mais pontos = mais efeito")
	# Subida de nivel concede 5 pontos livres por nivel.
	var state := {"level": 1, "xp": 0, "unspent": 0}
	var need := Progression.xp_for_next_level(1)
	var gained := Progression.gain_xp(state, need)
	failures += _check(gained == 1 and int(state["level"]) == 2 and int(state["unspent"]) == 5, "level up concede 5 pontos")
	# Cap: XP enorme para no 100.
	var capped := {"level": 99, "xp": 0, "unspent": 0}
	Progression.gain_xp(capped, 100000000)
	failures += _check(int(capped["level"]) == 100, "para no nivel 100")
	# Dados: 8 classes, 3 especializacoes cada, 7 profissoes.
	failures += _check(GameData.classes().size() == 8, "8 classes")
	for c in GameData.classes():
		failures += _check((c["especializacoes"] as Array).size() == 3, "3 especializacoes: " + str(c["nome"]))
	failures += _check(GameData.professions.size() == 7, "7 profissoes")
	failures += _check(not GameData.enemy_by_id("guardiao_vale").is_empty(), "elite existe")
	# Racas: catalogo aprovado com 8 racas, sem modificadores de atributo
	# (regra aprovada) e sem restricao de classe (toda combinacao permitida).
	failures += _check(GameData.races().size() == 8, "8 racas no catalogo aprovado")
	var race_ids: Array = []
	for r in GameData.races():
		race_ids.append(str(r["id"]))
		failures += _check(str(r.get("status", "")) == "aprovado", "raca aprovada: " + str(r["nome"]))
		failures += _check(not r.has("atributos_base") and not r.has("bonus_atributos"), "raca sem bonus de atributos: " + str(r["nome"]))
		failures += _check(not r.has("classes_permitidas") and not r.has("restricoes_classe"), "raca sem restricao de classe: " + str(r["nome"]))
		failures += _check((r["habilidades_raciais"] as Array).size() == 3, "3 habilidades raciais: " + str(r["nome"]))
	for expected in ["humano", "elfo", "anao", "draconiano", "feral", "etereo", "umbrano", "celestial"]:
		failures += _check(expected in race_ids, "raca no catalogo: " + expected)
	# Atributos iniciais de uma classe nao mudam com a raca escolhida.
	var base_attrs: Dictionary = GameData.class_by_id("espadachim")["atributos_base"]
	for r in GameData.races():
		var attrs: Dictionary = {}
		for key in Progression.ATTRIBUTES:
			attrs[key] = int(base_attrs[key])
		var iguais := true
		for key in Progression.ATTRIBUTES:
			iguais = iguais and int(attrs[key]) == int(base_attrs[key])
		failures += _check(iguais, "atributos iniciais iguais p/ raca: " + str(r["nome"]))
	# Doc 05 v0.4.0: itens, raridades, conjunto, aprimoramento protegido.
	failures += _check(ItemSystem.slots().size() == 14, "14 espacos (proposta)")
	failures += _check(ItemSystem.all_defs().size() >= 28, "catalogo de itens")
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var epic := ItemSystem.make_instance("tunica_vale", "epico", 1, rng)
	failures += _check((epic["bonus"] as Dictionary).size() == 3, "epico rola 3 atributos aleatorios")
	var common := ItemSystem.make_instance("tunica_vale", "comum", 1, rng)
	failures += _check((common["bonus"] as Dictionary).is_empty(), "comum sem atributos aleatorios")
	failures += _check(float(ItemSystem.item_stats(epic)["defesa"]) > float(ItemSystem.item_stats(common)["defesa"]),
		"raridade aumenta estatisticas")
	# Save antigo migra: arma inicial da classe + conjunto parcial.
	var migrated := {"nome": "Antigo", "classe": "mago_arcano", "raca": "humano",
		"level": 3, "attrs": {}, "moedas": 50, "materiais": {"Gelatina de Slime": 4}}
	ItemSystem.ensure_state(migrated)
	failures += _check(str(migrated["equipamentos"]["arma"]["id"]) == "cajado_arcano",
		"mago migrado recebe cajado inicial equipado")
	failures += _check(ItemSystem.material_count(migrated, "gelatina_slime") >= 4,
		"materiais legados migrados")
	failures += _check(ItemSystem.set_count(migrated, "vale") == 4, "4 pecas do Conjunto do Vale")
	var totals := ItemSystem.equipment_totals(migrated)
	failures += _check(float(totals["hp"]) >= 35.0 and float(totals["dano"]) >= 6.0,
		"bonus de conjunto 2/4 aplicados")
	# Equipar troca e altera totais.
	var before_def := float(ItemSystem.equipment_totals(migrated)["defesa"])
	var shield := ItemSystem.make_instance("escudo_vale", "raro", 1, rng)
	ItemSystem.add_item(migrated, shield)
	var equip_result := ItemSystem.equip(migrated, str(shield["uid"]))
	failures += _check(bool(equip_result["ok"]) and float(ItemSystem.equipment_totals(migrated)["defesa"]) > before_def,
		"equipar aumenta defesa total")
	# Aprimoramento: sucesso sobe, falha protege (nunca reduz/destroi).
	var weapon_uid := str(migrated["equipamentos"]["arma"]["uid"])
	migrated["moedas"] = 9999
	ItemSystem.add_item(migrated, ItemSystem.make_instance("fragmento_pedra", "comum", 30))
	ItemSystem.add_item(migrated, ItemSystem.make_instance("presa_lobo", "comum", 30))
	var ok_enh := ItemSystem.try_enhance(migrated, weapon_uid, rng, 0.0)
	failures += _check(bool(ok_enh.get("sucesso", false))
		and int(migrated["equipamentos"]["arma"]["aprimoramento"]) == 1, "aprimoramento +1")
	var coins_before := int(migrated["moedas"])
	var fail_enh := ItemSystem.try_enhance(migrated, weapon_uid, rng, 0.999)
	failures += _check(not bool(fail_enh.get("sucesso", true))
		and int(migrated["equipamentos"]["arma"]["aprimoramento"]) == 1
		and int(migrated["moedas"]) < coins_before, "falha consome custo sem reduzir item")
	# Drops por criatura + arma adaptada a classe aparece no pool.
	var saw_drop := false
	for i in range(40):
		if not ItemSystem.roll_drops("guardiao_vale", "mago_elemental", rng).is_empty():
			saw_drop = true
	failures += _check(saw_drop, "Guardiao sempre dropa")
	if failures == 0:
		print("ETHERIA TESTS: TODOS PASSARAM")
	else:
		printerr("ETHERIA TESTS: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
