extends SceneTree
## Teste v0.8.0: profissoes (aprender todas/XP/nivel), coleta, fabricacao
## garantida com 5 qualidades, consumo de materiais, comida com buff,
## Destino da Cacada, encaixe/remocao de pedras, migracao save/load.
## Rodar: godot --headless --path . -s tests/test_professions.gd

func _init() -> void:
	var failures := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var state := {"nome": "Leon", "classe": "espadachim", "level": 5,
		"moedas": 500, "inventario": [], "equipamentos": {}, "materiais": {}}
	ItemSystem.ensure_state(state)
	ProfessionSystem.ensure_state(state)
	# 7 profissoes, aprender todas, ativa opcional.
	failures += _check(ProfessionSystem.professions().size() == 7,
		"7 profissoes")
	for p in ProfessionSystem.professions():
		var r := ProfessionSystem.learn(state, str(p["id"]))
		failures += _check(bool(r["ok"]), "aprender " + str(p["nome"]))
	failures += _check(not bool(ProfessionSystem.learn(state, "ferreiro")["ok"]),
		"nao aprende duas vezes")
	failures += _check(bool(ProfessionSystem.set_active(state, "minerador")["ok"])
		and str(state["profissao_ativa"]) == "minerador", "profissao ativa")
	# XP e nivel pelo uso.
	var levels := ProfessionSystem.gain_xp(state, "ferreiro", 200)
	failures += _check(levels >= 2
		and ProfessionSystem.level_of(state, "ferreiro") >= 3,
		"XP sobe nivel do Ferreiro")
	failures += _check(ProfessionSystem.blacksmith_coin_discount(state) > 0.0
		and ProfessionSystem.blacksmith_chance_bonus(state) > 0.0,
		"Ferreiro: desconto e chance de aprimoramento")
	failures += _check(ProfessionSystem.merchant_buy_discount(state) > 0.0
		and ProfessionSystem.merchant_sell_bonus(state) > 0.0,
		"Comerciante: desconto compra e bonus venda")
	# Coleta: rendimento + XP (minerador/lenhador/alquimista).
	var iron_before := ItemSystem.material_count(state, "minerio_ferro")
	var xp_before := ProfessionSystem.xp_of(state, "minerador")
	var gathered := ProfessionSystem.gather(state, "rocha", rng)
	failures += _check(bool(gathered["ok"]) and int(gathered["xp"]) > 0,
		"minerar da XP")
	for inst in gathered["itens"]:
		ItemSystem.add_item(state, inst)
	failures += _check(ItemSystem.material_count(state, "minerio_ferro") > iron_before,
		"minerar rende minerio")
	failures += _check(ProfessionSystem.xp_of(state, "minerador") != xp_before
		or ProfessionSystem.level_of(state, "minerador") > 1, "XP de mineracao registrado")
	var wood := ProfessionSystem.gather(state, "arvore", rng)
	for inst in wood["itens"]:
		ItemSystem.add_item(state, inst)
	failures += _check(ItemSystem.material_count(state, "madeira_carvalho") >= 2,
		"cortar rende madeira")
	var herbs := ProfessionSystem.gather(state, "erva", rng)
	for inst in herbs["itens"]:
		ItemSystem.add_item(state, inst)
	failures += _check(ItemSystem.material_count(state, "erva_curativa") >= 2,
		"colher rende ervas")
	# Qualidades: logica das 5 faixas.
	failures += _check(ProfessionSystem.roll_quality(1, rng, 0.0) == "simples",
		"qualidade Simples no roll baixo")
	failures += _check(ProfessionSystem.roll_quality(1, rng, 0.999) == "obra_prima",
		"qualidade Obra-prima no roll alto")
	var seen: Dictionary = {}
	for i in range(200):
		seen[ProfessionSystem.roll_quality(10, rng, float(i) / 200.0)] = true
	failures += _check(seen.size() == 5, "5 qualidades alcancaveis")
	failures += _check(ItemSystem.quality_mult("obra_prima")
		> ItemSystem.quality_mult("simples"), "qualidade afeta atributos")
	# Fabricacao garantida + consumo de materiais (receita nunca se perde).
	for mat in [["minerio_ferro", 20], ["madeira_carvalho", 10], ["carvao", 10],
			["erva_curativa", 20], ["gelatina_slime", 10], ["cogumelo_saboroso", 10],
			["fruta_do_vale", 10], ["fibra_vegetal", 10], ["pele_lobo", 5],
			["minerio_prata", 5], ["essencia_lumen", 10], ["fragmento_pedra", 10]]:
		ItemSystem.add_item(state, ItemSystem.make_instance(str(mat[0]), "comum", int(mat[1])))
	var iron_pre := ItemSystem.material_count(state, "minerio_ferro")
	var crafted := ProfessionSystem.craft(state, "r_espada", rng, 0.5)
	failures += _check(bool(crafted["ok"]) and crafted.has("item"),
		"fabricar espada sempre produz")
	failures += _check(ItemSystem.material_count(state, "minerio_ferro") == iron_pre - 4,
		"fabricacao consome materiais")
	failures += _check(str(crafted["item"].get("qualidade", "")) != "",
		"item fabricado tem qualidade")
	var sword_stats := ItemSystem.item_stats(crafted["item"])
	failures += _check(float(sword_stats.get("dano", 0.0)) > 0.0,
		"arma fabricada tem dano")
	# Sem materiais: nao fabrica e nao consome nada.
	var poor := {"nome": "Pobre", "classe": "arqueiro", "level": 1,
		"moedas": 0, "inventario": [], "equipamentos": {}, "materiais": {}}
	ItemSystem.ensure_state(poor)
	ProfessionSystem.ensure_state(poor)
	ProfessionSystem.learn(poor, "ferreiro")
	failures += _check(not bool(ProfessionSystem.craft(poor, "r_espada", rng)["ok"]),
		"sem materiais nao fabrica")
	# Comida com buff fabricada.
	var food := ProfessionSystem.craft(state, "r_ensopado", rng, 0.9)
	failures += _check(bool(food["ok"]), "cozinhar ensopado")
	var food_def := ItemSystem.def_by_id(str(food["item"]["id"]))
	failures += _check(food_def.has("buff")
		and str(food_def["buff"]["stat"]) == "dano"
		and float(food_def["buff"]["duracao"]) >= 120.0,
		"comida tem buff temporizado")
	# Alquimia e artesao.
	ProfessionSystem.gain_xp(state, "artesao", 200)
	failures += _check(bool(ProfessionSystem.craft(state, "r_pocao_hp", rng)["ok"]),
		"alquimia fabrica pocao")
	var stone_craft := ProfessionSystem.craft(state, "r_pedra_fogo", rng)
	failures += _check(bool(stone_craft["ok"])
		and ItemSystem.material_count(state, "pedra_fogo") >= 1,
		"artesao lapida pedra de fogo")
	# Destino da Cacada: contador, garantia na meta e reset no raro.
	var destino_state := {"nome": "Destino", "classe": "mago_arcano",
		"level": 3, "moedas": 100, "inventario": [], "equipamentos": {},
		"materiais": {}}
	ItemSystem.ensure_state(destino_state)
	ProfessionSystem.ensure_state(destino_state)
	ProfessionSystem.learn(destino_state, "artesao")
	for i in range(ProfessionSystem.DESTINO_META - 1):
		ProfessionSystem.destino_register(destino_state, false)
	failures += _check(ProfessionSystem.destino_will_guarantee(destino_state),
		"destino prestes a garantir na meta")
	for mat in [["fragmento_pedra", 4], ["carvao", 4], ["essencia_lumen", 2]]:
		ItemSystem.add_item(destino_state,
			ItemSystem.make_instance(str(mat[0]), "comum", int(mat[1])))
	ProfessionSystem.gain_xp(destino_state, "artesao", 500)
	var guaranteed_craft := ProfessionSystem.craft(destino_state,
		"r_pedra_fogo", rng, 0.0)  # roll baixo forcado
	failures += _check(bool(guaranteed_craft["ok"])
		and str(guaranteed_craft["qualidade"]) in ["superior", "obra_prima"],
		"destino garante qualidade Superior+ na fabricacao")
	failures += _check(int(ProfessionSystem.destino(destino_state)["contador"]) == 0,
		"destino zera apos recompensa rara")
	ProfessionSystem.destino_register(destino_state, false)
	ProfessionSystem.destino_register(destino_state, true)
	failures += _check(int(ProfessionSystem.destino(destino_state)["contador"]) == 0,
		"raro natural zera o destino")
	# Encaixe/remocao de pedra sem destruicao.
	var weapon: Dictionary = state["equipamentos"]["arma"]
	var weapon_uid := str(weapon["uid"])
	var stones_before := ItemSystem.material_count(state, "pedra_fogo")
	var socketed := ProfessionSystem.socket_stone(state, weapon_uid, "pedra_fogo")
	failures += _check(bool(socketed["ok"]), "encaixar pedra de fogo")
	failures += _check(ItemSystem.material_count(state, "pedra_fogo") == stones_before - 1,
		"pedra sai da mochila ao encaixar")
	failures += _check(ItemSystem.element_of(
		ItemSystem.find_instance(state, weapon_uid)) == "fogo",
		"encantamento elemental ativo")
	var totals := ItemSystem.equipment_totals(state)
	failures += _check(float(totals.get("dano_elemental", 0.0)) > 0.0,
		"dano elemental entra nos totais")
	var removed := ProfessionSystem.remove_stone(state, weapon_uid, 0)
	failures += _check(bool(removed["ok"])
		and ItemSystem.material_count(state, "pedra_fogo") == stones_before,
		"remover devolve a pedra (sem destruicao)")
	failures += _check(not ItemSystem.find_instance(state, weapon_uid).is_empty()
		and ItemSystem.element_of(
			ItemSystem.find_instance(state, weapon_uid)) == "",
		"item preservado apos remover")
	# Limite de encaixes por raridade.
	failures += _check(ItemSystem.socket_slots(
		ItemSystem.make_instance("espada_forjada", "comum")) == 1
		and ItemSystem.socket_slots(
			ItemSystem.make_instance("espada_forjada", "lendario")) == 3,
		"encaixes por raridade")
	# Migracao: save antigo sem profissoes/destino/qualidade.
	var old := {"nome": "Antigo", "classe": "clerigo", "level": 8,
		"moedas": 77, "inventario": [{"uid": "x1", "id": "anel_vigor",
			"qtd": 1, "raridade": "raro", "bonus": {}, "aprimoramento": 2}],
		"equipamentos": {}, "materiais": {}}
	ItemSystem.ensure_state(old)
	ProfessionSystem.ensure_state(old)
	failures += _check(old["profissoes"].size() == 7
		and int(old["destino_cacada"]["contador"]) == 0,
		"save antigo ganha profissoes e destino")
	failures += _check(old["inventario"][0].has("encaixes")
		and old["inventario"][0].has("qualidade"),
		"item antigo ganha qualidade/encaixes")
	# Save/load JSON preserva profissoes, destino e encaixes.
	ProfessionSystem.learn(old, "ferreiro")
	ProfessionSystem.gain_xp(old, "ferreiro", 90)
	ProfessionSystem.destino_register(old, false)
	ItemSystem.add_item(old, ItemSystem.make_instance("pedra_luz", "comum", 1))
	ProfessionSystem.socket_stone(old, "x1", "pedra_luz")
	var roundtrip: Dictionary = JSON.parse_string(JSON.stringify(old))
	ProfessionSystem.ensure_state(roundtrip)
	failures += _check(ProfessionSystem.is_learned(roundtrip, "ferreiro")
		and ProfessionSystem.level_of(roundtrip, "ferreiro")
			== ProfessionSystem.level_of(old, "ferreiro"),
		"save/load preserva profissao e nivel")
	failures += _check(int(roundtrip["destino_cacada"]["contador"]) == 1,
		"save/load preserva destino")
	failures += _check(ItemSystem.element_of(
		ItemSystem.find_instance(roundtrip, "x1")) == "luz",
		"save/load preserva encaixe")
	if failures == 0:
		print("ETHERIA PROFISSOES: TODOS PASSARAM")
	else:
		printerr("ETHERIA PROFISSOES: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
