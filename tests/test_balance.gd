extends SceneTree
## Simulacao de balanceamento v0.4.1 (docs/formulas-combate.md).
## Niveis 1/5/10/20/50/100, foco no atributo principal vs distribuicao
## equilibrada, contra slime/lobo/Guardiao de nivel igual ao jogador.
## Pressupostos: equipamentos iniciais do Vale, so ataque basico (combo
## medio + critico medio), 1 golpe a cada 0,42s, inimigo acerta a cada
## 1,3s e o jogador fica parado (pior caso; esquiva/pocao/habilidade
## melhoram). Rodar: godot --headless --path . -s tests/test_balance.gd

const LEVELS := [1, 5, 10, 20, 50, 100]
const CLASSES := ["espadachim", "arqueiro", "mago_elemental"]
const ENEMIES := ["slime", "lobo", "guardiao_vale"]

func _init() -> void:
	var failures := 0
	print("ETHERIA BALANCE v0.4.1 — nivel igual, equipamentos iniciais")
	print("| Nv | Build | Classe | Dano | HP | Slime golpes/TTK/dano sofrido | Lobo | Guardião |")
	print("|---|---|---|---|---|---|---|---|")
	var prev_ap := {}
	for level in LEVELS:
		for mode in ["foco", "equilibrado"]:
			for class_id in CLASSES:
				var sim := _simulate(class_id, level, mode)
				var cells: Array = []
				for enemy_id in ENEMIES:
					var e: Dictionary = sim["enemies"][enemy_id]
					cells.append("%.1f / %.1fs / %.0f%%" % [float(e["hits"]),
						float(e["ttk"]), float(e["taken_pct"]) * 100.0])
				print("| %d | %s | %s | %.0f | %.0f | %s | %s | %s |" % [
					level, mode, class_id, float(sim["ap"]), float(sim["hp"]),
					cells[0], cells[1], cells[2]])
				# Sem trivializacao: nenhum inimigo de nivel igual cai em
				# 1 golpe (nem o slime), e o elite exige luta de verdade.
				failures += _check(float(sim["enemies"]["slime"]["hits"]) >= 2.0,
					"slime nao cai em 1 golpe %s Nv%d %s" % [class_id, level, mode])
				failures += _check(float(sim["enemies"]["lobo"]["hits"]) >= 3.0,
					"lobo exige luta %s Nv%d %s" % [class_id, level, mode])
				failures += _check(float(sim["enemies"]["guardiao_vale"]["hits"]) >= 10.0,
					"Guardiao e elite %s Nv%d %s" % [class_id, level, mode])
				# Dano sofrido parado (pior caso) dentro do razoavel.
				failures += _check(float(sim["enemies"]["slime"]["taken_pct"]) <= 0.12,
					"slime nao ameaca demais %s Nv%d %s" % [class_id, level, mode])
				failures += _check(float(sim["enemies"]["lobo"]["taken_pct"]) <= 0.30,
					"lobo justo %s Nv%d %s" % [class_id, level, mode])
				var guard_cap := 1.35 if mode == "foco" else 1.10
				failures += _check(float(sim["enemies"]["guardiao_vale"]["taken_pct"]) <= guard_cap,
					"Guardiao vencivel c/ esquiva/pocao %s Nv%d %s" % [class_id, level, mode])
				# Progressao monotona do dano entre os niveis testados.
				var key: String = class_id + mode
				if prev_ap.has(key):
					failures += _check(float(sim["ap"]) > float(prev_ap[key]),
						"dano cresce %s %s Nv%d" % [class_id, mode, level])
				prev_ap[key] = float(sim["ap"])
	# Paridade mago/arqueiro/corpo a corpo: DPS medio dentro de ±40%.
	for level in LEVELS:
		for mode in ["foco", "equilibrado"]:
			var dps: Array = []
			for class_id in CLASSES:
				dps.append(float(_simulate(class_id, level, mode)["dps_vs_lobo"]))
			var ratio := float(dps.max()) / float(dps.min())
			failures += _check(ratio <= 1.40,
				"paridade de classes Nv%d %s (razao %.2f)" % [level, mode, ratio])
	# Foco no principal bate mais que equilibrado (mas nao absurdamente).
	for level in [10, 50, 100]:
		var focus := float(_simulate("espadachim", level, "foco")["ap"])
		var balanced := float(_simulate("espadachim", level, "equilibrado")["ap"])
		failures += _check(focus > balanced * 1.15 and focus < balanced * 2.2,
			"foco recompensado Nv%d (%.0f vs %.0f)" % [level, focus, balanced])
	# Formulas pontuais: defesa decrescente, piso de dano, adaptativo.
	failures += _check(Combat.defense_reduction(100.0, 10)
		< Combat.defense_reduction(200.0, 10)
		and Combat.defense_reduction(200.0, 10) < 1.0,
		"defesa com rendimento decrescente, nunca 100%")
	failures += _check(float(Combat.resolve_damage(1.0, 1.0, false, 1.6, 0.9,
		100000.0, 100)["dano"]) >= 1.0, "piso minimo de dano = 1")
	failures += _check(Combat.adaptive_level(1, 1, 9) == 1
		and Combat.adaptive_level(1, 100, 9) == 10
		and Combat.adaptive_level(8, 20, 17) == 11,
		"ajuste adaptativo parcial com teto")
	failures += _check(Combat.main_attr("espadachim") == "forca"
		and Combat.main_attr("cavaleiro") == "forca"
		and Combat.main_attr("arqueiro") == "destreza"
		and Combat.main_attr("assassino") == "destreza"
		and Combat.main_attr("mago_elemental") == "inteligencia"
		and Combat.main_attr("mago_arcano") == "inteligencia"
		and Combat.main_attr("invocador") == "inteligencia"
		and Combat.main_attr("clerigo") == "espirito",
		"atributo principal de cada classe")
	# Requisito de nivel reduz, nao bloqueia.
	var legendary := ItemSystem.make_instance("reliquia_guardiao", "lendario")
	failures += _check(ItemSystem.requirement_level(legendary) == 15
		and ItemSystem.requirement_factor(legendary, 15) == 1.0
		and ItemSystem.requirement_factor(legendary, 1) >= 0.55
		and ItemSystem.requirement_factor(legendary, 1) < 0.65,
		"requisito de nivel: efetividade reduzida abaixo dele")
	# Andar 1 justo p/ personagem novo: Nv1 vs slime Nv1-2 e lobo Nv3.
	var fresh := _simulate("espadachim", 1, "foco")
	failures += _check(float(fresh["enemies"]["slime"]["hits"]) <= 4.0,
		"personagem novo mata slime em poucos golpes")
	if failures == 0:
		print("ETHERIA BALANCE: TODOS PASSARAM")
	else:
		printerr("ETHERIA BALANCE: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _simulate(class_id: String, level: int, mode: String) -> Dictionary:
	var c := GameData.class_by_id(class_id)
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	var points := Progression.total_attribute_points(level)
	if mode == "foco":
		var main := Combat.main_attr(class_id)
		attrs[main] = int(attrs[main]) + points
	else:
		for i in range(points):
			var key: String = Progression.ATTRIBUTES[i % 7]
			attrs[key] = int(attrs[key]) + 1
	# Equipamentos iniciais reais (arma da classe + Conjunto do Vale).
	var state := {"nome": "Sim", "classe": class_id, "raca": "humano",
		"level": level, "attrs": attrs.duplicate(), "moedas": 0,
		"inventario": [], "equipamentos": {}, "materiais": {}}
	ItemSystem.ensure_state(state)
	var equip := ItemSystem.equipment_totals(state)
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(attrs[key]) + int(round(float(equip.get(key, 0.0))))
	var breakdown := Combat.attack_breakdown(class_id,
		float(c["ataque_base"]), attrs, level, float(equip.get("dano", 0.0)))
	var ap := float(breakdown["total"])
	var crit := Combat.crit_chance(attrs, float(equip.get("critico", 0.0)))
	var crit_mult := Combat.crit_multiplier(attrs)
	var hp := Progression.max_hp(attrs, level) + float(equip.get("hp", 0.0))
	var defs := Combat.player_defenses(attrs, level,
		float(equip.get("defesa", 0.0)))
	var magic := Combat.is_magic_class(class_id)
	var enemies: Dictionary = {}
	var dps_vs_lobo := 0.0
	for enemy_id in ENEMIES:
		var e := Combat.enemy_stats(GameData.enemy_by_id(enemy_id), level)
		var target_def := float(e["def_mag"] if magic else e["def_fis"])
		var avg_hit := Combat.expected_hit(ap, crit, crit_mult, target_def, level)
		var hits := float(e["hp"]) / avg_hit
		var ttk := hits * 0.42
		var taken := float(e["dano"]) * (1.0 - float(defs["reducao_fisica"])) \
			* (ttk / 1.3)
		enemies[enemy_id] = {"hits": hits, "ttk": ttk,
			"taken_pct": taken / hp, "avg_hit": avg_hit}
		if enemy_id == "lobo":
			dps_vs_lobo = avg_hit / 0.42
	return {"ap": ap, "hp": hp, "crit": crit, "enemies": enemies,
		"dps_vs_lobo": dps_vs_lobo}

func _check(cond: bool, name: String) -> int:
	if cond:
		return 0
	printerr("  FALHOU - ", name)
	return 1
