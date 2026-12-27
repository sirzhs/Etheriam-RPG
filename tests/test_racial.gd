extends SceneTree
## Teste v0.9.0: 8 racas x 3 habilidades (passiva/ativa/despertar com
## nomes aprovados), ativa dispara efeito+recarga sem usar os 6
## espacos, despertar bloqueado antes da cadeia racial e usavel
## depois (simulado), progressao racial independente preservada ao
## trocar de classe, atributos iniciais iguais, migracao e save/load.
## Rodar: godot --headless --path . -s tests/test_racial.gd

const APPROVED := {
	"humano": ["Espírito Adaptável", "Determinação Humana", "Potencial Inexplorado"],
	"elfo": ["Percepção Élfica", "Sintonia Natural", "Herança Ancestral"],
	"anao": ["Resistência Ancestral", "Olho do Minerador", "Forja Ancestral"],
	"draconiano": ["Sangue Dracônico", "Afinidade Elemental", "Despertar Dracônico"],
	"feral": ["Instinto Selvagem", "Faro do Caçador", "Fúria Primal"],
	"etereo": ["Corpo Etéreo", "Ressonância Espiritual", "Transcendência"],
	"umbrano": ["Véu Sombrio", "Passo nas Trevas", "Coração Abissal"],
	"celestial": ["Asas da Aurora", "Bênção Celeste", "Ascensão"],
}

func _init() -> void:
	_run.call_deferred()

func _state(race_id: String, class_id := "espadachim") -> Dictionary:
	var c := GameData.class_by_id(class_id)
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	return {"nome": "Leon", "classe": class_id, "raca": race_id,
		"level": 8, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 100,
		"pocoes_hp": 5, "pocoes_mp": 3, "slimes_derrotados": 0,
		"materiais": {}, "pos": [0, 1, 16], "guardiao_derrotado": false,
		"abates": 0, "dominio": {}, "andar": 1, "versao_save": 1}

func _run() -> void:
	var failures := 0
	# Dados: 8 racas, nomes aprovados, passiva presente com efeito.
	failures += _check(RacialSystem.race_ids().size() == 8, "8 racas")
	for race_id in APPROVED.keys():
		var state := _state(race_id)
		RacialSystem.ensure_state(state)
		var names := [str(RacialSystem.passive(state)["nome"]),
			str(RacialSystem.active(state)["nome"]),
			str(RacialSystem.awakening_ability(state)["nome"])]
		failures += _check(names == APPROVED[race_id],
			"nomes aprovados: " + race_id)
		failures += _check(not RacialSystem.passive_totals(state).is_empty(),
			"passiva presente: " + race_id)
		failures += _check(float(RacialSystem.active(state)["recarga"]) > 0.0
			and float(RacialSystem.awakening_ability(state)["recarga"]) >= 60.0,
			"recargas ativa/despertar: " + race_id)
	# Atributos iniciais iguais: mesma classe, qualquer raca = mesmos
	# atributos; passiva nao injeta atributo inicial.
	for class_id in ["espadachim", "mago_elemental", "clerigo"]:
		var base: Dictionary = _state("humano", class_id)["attrs"]
		for race_id in APPROVED.keys():
			failures += _check(_state(race_id, class_id)["attrs"] == base,
				"atributos iguais %s/%s" % [class_id, race_id])
	for race_id in APPROVED.keys():
		var totals := RacialSystem.passive_totals(_state(race_id))
		for attr in Progression.ATTRIBUTES:
			failures += _check(not totals.has(attr),
				"passiva sem atributo inicial %s/%s" % [race_id, attr])
	# Migracao de save antigo (formato v0.1).
	var old := _state("elfo")
	old["progressao_racial"] = {"nivel": 3, "missoes_origem": ["origem"],
		"habilidades_desbloqueadas": [], "despertar": false}
	RacialSystem.ensure_state(old)
	failures += _check(RacialSystem.level_of(old) == 3
		and RacialSystem.stage(old) == 0
		and not RacialSystem.is_awakened(old), "migra save antigo")
	var old_awake := _state("celestial")
	old_awake["progressao_racial"] = {"nivel": 5, "despertar": true}
	RacialSystem.ensure_state(old_awake)
	failures += _check(RacialSystem.is_awakened(old_awake)
		and RacialSystem.stage(old_awake) == 3, "migra despertar antigo")
	# Cadeia racial generica: falar -> objetivo -> prova -> despertar.
	for race_id in APPROVED.keys():
		var state := _state(race_id)
		RacialSystem.ensure_state(state)
		var mission := RacialSystem.mission(state)
		var wrong := RacialSystem.record_event(state, "falar", "ninguem")
		failures += _check(not bool(wrong["avancou"])
			and RacialSystem.stage(state) == 0,
			"NPC errado nao avanca: " + race_id)
		var r1 := RacialSystem.record_event(state, "falar",
			str(mission["npc"]))
		failures += _check(int(r1["etapa_concluida"]) == 0
			and RacialSystem.stage(state) == 1, "etapa falar: " + race_id)
		var e: Dictionary = mission["etapa1"]
		var r2: Dictionary = {}
		for i in range(int(e["qtd"])):
			r2 = RacialSystem.record_event(state, str(e["tipo"]),
				str(e["alvo"]))
		failures += _check(int(r2["etapa_concluida"]) == 1
			and RacialSystem.stage(state) == 2
			and not RacialSystem.is_awakened(state),
			"etapa objetivo: " + race_id)
		var r3: Dictionary = {}
		for i in range(int(mission["prova_qtd"])):
			r3 = RacialSystem.record_event(state, "cacada", "slime")
		failures += _check(bool(r3["despertar"])
			and RacialSystem.is_awakened(state)
			and RacialSystem.stage(state) == 3, "prova desperta: " + race_id)
	# Progressao independente e preservada ao trocar de classe.
	var prog := _state("draconiano", "espadachim")
	RacialSystem.ensure_state(prog)
	var levels := RacialSystem.gain_xp(prog, 400)
	var racial_level := RacialSystem.level_of(prog)
	failures += _check(levels > 0 and racial_level > 1,
		"XP racial sobe nivel")
	prog["classe"] = "clerigo"  # troca de classe simulada
	SkillSystem.ensure_state(prog)
	RacialSystem.ensure_state(prog)
	failures += _check(RacialSystem.level_of(prog) == racial_level
		and str(prog["raca"]) == "draconiano",
		"progressao preservada ao trocar de classe")
	failures += _check(RacialSystem.passive_totals(prog)["dano_pct"]
		> RacialSystem.passive_totals(_state("draconiano"))["dano_pct"],
		"passiva escala com nivel racial")
	# Save/load JSON preserva nivel/XP/etapa/despertar.
	var roundtrip: Dictionary = JSON.parse_string(JSON.stringify(prog))
	RacialSystem.ensure_state(roundtrip)
	failures += _check(RacialSystem.level_of(roundtrip) == racial_level
		and RacialSystem.xp_of(roundtrip) == RacialSystem.xp_of(prog),
		"save/load preserva progressao racial")
	# Anao mineracao integrada as profissoes (mesma semente, rende mais).
	var rng_a := RandomNumberGenerator.new()
	rng_a.seed = 7
	var rng_b := RandomNumberGenerator.new()
	rng_b.seed = 7
	var human_gather := ProfessionSystem.gather(_state("humano"), "rocha", rng_a)
	var dwarf_gather := ProfessionSystem.gather(_state("anao"), "rocha", rng_b)
	var qty := func(result: Dictionary) -> int:
		var total := 0
		for inst in result["itens"]:
			total += int(inst["qtd"])
		return total
	failures += _check(qty.call(dwarf_gather) > qty.call(human_gather),
		"anao minera mais (passiva + profissoes)")
	# Gameplay no jogo real: ativa dispara efeito/recarga; despertar
	# bloqueado antes da cadeia e usavel depois de simular a cadeia.
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	for race_id in APPROVED.keys():
		game.start_game(_state(race_id))
		await process_frame
		var player: Node = game.player
		player.hp = player.max_hp() * 0.5
		player.mp = player.max_mp()
		player.vigor = player.max_vigor()
		var slots_before: Array = (player.state["habilidades"]["slots"] as Array).duplicate()
		player.try_awakening()
		failures += _check(player.awakening_cooldown <= 0.0,
			"despertar bloqueado antes da missao: " + race_id)
		player.try_racial()
		failures += _check(player.racial_cooldown > 0.0,
			"ativa entra em recarga: " + race_id)
		failures += _check((player.state["habilidades"]["slots"] as Array) == slots_before,
			"ativa nao usa os 6 espacos: " + race_id)
		var effect_ok := false
		match race_id:
			"humano": effect_ok = player.shield > 0.0 and player.unstoppable_timer > 0.0
			"elfo": effect_ok = player.hp > player.max_hp() * 0.5
			"anao": effect_ok = player.shield > 0.0 and player.buff_value("coleta") > 0.0
			"draconiano": effect_ok = player.mp < player.max_mp()
			"feral": effect_ok = player.buff_value("dano") > 0.0
			"etereo": effect_ok = player.phase_timer > 0.0 and player.is_invulnerable()
			"umbrano": effect_ok = player.buff_value("critico") > 0.0
			"celestial": effect_ok = player.hp > player.max_hp() * 0.5 and player.shield > 0.0
		failures += _check(effect_ok, "ativa dispara efeito: " + race_id)
		var mp_after: float = player.mp
		player.try_racial()
		failures += _check(player.mp == mp_after,
			"ativa em recarga nao recasta: " + race_id)
		# Simula a cadeia completa e usa o despertar.
		var mission := RacialSystem.mission(player.state)
		RacialSystem.record_event(player.state, "falar", str(mission["npc"]))
		var e: Dictionary = mission["etapa1"]
		for i in range(int(e["qtd"])):
			RacialSystem.record_event(player.state, str(e["tipo"]), str(e["alvo"]))
		for i in range(int(mission["prova_qtd"])):
			RacialSystem.record_event(player.state, "cacada", "lobo")
		player.mp = player.max_mp()
		player.vigor = player.max_vigor()
		player.hp = player.max_hp() * 0.5
		player.try_awakening()
		failures += _check(player.awakening_cooldown > 0.0,
			"despertar usavel apos a cadeia: " + race_id)
		var aw_ok := true
		match race_id:
			"humano": aw_ok = player.buff_value("dano") > 0.0
			"anao": aw_ok = player.shield >= player.max_hp() * 0.3
			"draconiano": aw_ok = player.buff_value("dano") > 0.0
			"feral": aw_ok = player.buff_value("lifesteal") > 0.0
			"etereo": aw_ok = player.phase_timer > 0.0
			"umbrano": aw_ok = player.buff_value("critico") > 0.0
			"celestial": aw_ok = player.glide_timer > 0.0 and player.hp > player.max_hp() * 0.5
		failures += _check(aw_ok, "despertar dispara efeito: " + race_id)
	SaveSystem.delete_save()
	if failures == 0:
		print("ETHERIA RACIAL: TODOS PASSARAM")
	else:
		printerr("ETHERIA RACIAL: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
