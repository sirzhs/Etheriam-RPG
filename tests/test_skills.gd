extends SceneTree
## Teste v0.5.0: dados (9/classe, 3 arvores, 3 especializacoes),
## migracao da habilidade existente, pontos, aprender, equipar,
## redistribuir fora de combate, dominio pelo uso, especializacao.
## Rodar: godot --headless --path . -s tests/test_skills.gd

func _init() -> void:
	var failures := 0
	for c in GameData.classes():
		var class_id := str(c["id"])
		var skills := SkillSystem.skills_for_class(class_id)
		failures += _check(skills.size() == 9, "9 habilidades: " + class_id)
		for tree in SkillSystem.TREES:
			var count := 0
			for skill in skills:
				if str(skill["arvore"]) == tree:
					count += 1
			failures += _check(count == 3, "3 na arvore %s: %s" % [tree, class_id])
		var actives := 0
		var passives := 0
		for skill in skills:
			if str(skill["tipo"]) == "ativa":
				actives += 1
			else:
				passives += 1
		failures += _check(actives >= 5 and passives >= 2,
			"ativas+passivas: " + class_id)
		failures += _check(SkillSystem.specializations(class_id).size() == 3,
			"3 especializacoes: " + class_id)
		# Migracao: habilidade existente aprendida e no espaco 1.
		var state := {"nome": "Teste", "classe": class_id, "level": 1,
			"dominio": {class_id: 1}}
		SkillSystem.ensure_state(state)
		var initial := SkillSystem.initial_skill_id(class_id)
		failures += _check(SkillSystem.is_learned(state, initial)
			and str(state["habilidades"]["slots"][0]) == initial,
			"habilidade existente migrada: " + class_id)
		failures += _check(str(SkillSystem.by_id(initial)["nome"])
			== str(c["habilidade"]["nome"]),
			"nome da habilidade preservado: " + class_id)
	# Pontos/aprender/equipar/redistribuir.
	var state := {"nome": "Leon", "classe": "espadachim", "level": 10,
		"dominio": {"espadachim": 10, "xp": 972}}
	SkillSystem.ensure_state(state)
	failures += _check(SkillSystem.points_total(state) == 11,
		"pontos = nivel-1 + dominio/5")
	failures += _check(SkillSystem.points_available(state) == 11,
		"habilidade inicial gratuita")
	var learn := SkillSystem.learn(state, "espadachim_lamina_giratoria")
	failures += _check(bool(learn["ok"])
		and SkillSystem.points_available(state) == 10
		and str(state["habilidades"]["slots"][1]) == "espadachim_lamina_giratoria",
		"aprender gasta ponto e equipa no espaco livre")
	failures += _check(not bool(SkillSystem.learn(state,
		"espadachim_lamina_giratoria")["ok"]), "nao aprende duas vezes")
	var assign := SkillSystem.assign_slot(state,
		"espadachim_lamina_giratoria", 5)
	failures += _check(bool(assign["ok"])
		and str(state["habilidades"]["slots"][5]) == "espadachim_lamina_giratoria"
		and str(state["habilidades"]["slots"][1]) == "",
		"equipar move entre espacos")
	# Requisitos de nivel/dominio.
	var low := {"nome": "Novo", "classe": "mago_elemental", "level": 1,
		"dominio": {"mago_elemental": 1}}
	SkillSystem.ensure_state(low)
	failures += _check(not bool(SkillSystem.can_learn(low,
		"mago_elemental_tempestade")["ok"]), "requisito bloqueia habilidade avancada")
	# Passiva altera totais.
	SkillSystem.learn(state, "espadachim_fio_perfeito")
	failures += _check(float(SkillSystem.passive_totals(state)["dano_pct"]) >= 0.08,
		"passiva de dano aplicada")
	# Redistribuicao: em combate nao, fora sim e devolve pontos.
	failures += _check(not bool(SkillSystem.respec(state, true)["ok"]),
		"sem redistribuir em combate")
	var respec := SkillSystem.respec(state, false)
	failures += _check(bool(respec["ok"])
		and SkillSystem.points_available(state) == 11
		and float(SkillSystem.passive_totals(state)["dano_pct"]) == 0.0,
		"redistribuir devolve pontos e limpa passivas")
	# Dominio pelo uso sobe e respeita teto 50.
	var dom_state := {"nome": "Dom", "classe": "arqueiro", "level": 5,
		"dominio": {"arqueiro": 1, "xp": 0}}
	SkillSystem.ensure_state(dom_state)
	for i in range(12):
		SkillSystem.gain_mastery_xp(dom_state, 1)
	failures += _check(SkillSystem.mastery(dom_state) == 2,
		"dominio sobe pelo uso")
	SkillSystem.gain_mastery_xp(dom_state, 1000000)
	failures += _check(SkillSystem.mastery(dom_state) == 50,
		"dominio para no teto 50")
	# Especializacao: exige dominio 10, da passiva + assinatura equipavel.
	var spec_state := {"nome": "Esp", "classe": "clerigo", "level": 12,
		"dominio": {"clerigo": 9, "xp": 768}}
	SkillSystem.ensure_state(spec_state)
	failures += _check(not bool(SkillSystem.choose_specialization(
		spec_state, "clerigo_spec1")["ok"]), "especializacao exige dominio 10")
	spec_state["dominio"]["clerigo"] = 10
	var choose := SkillSystem.choose_specialization(spec_state, "clerigo_spec1")
	failures += _check(bool(choose["ok"])
		and SkillSystem.is_learned(spec_state, "clerigo_spec1_assinatura")
		and float(SkillSystem.passive_totals(spec_state)["cura_pct"]) >= 0.20,
		"especializacao da passiva + assinatura")
	failures += _check(not bool(SkillSystem.choose_specialization(
		spec_state, "clerigo_spec2")["ok"]), "uma especializacao por vez (combinar depois)")
	if failures == 0:
		print("ETHERIA SKILLS: TODOS PASSARAM")
	else:
		printerr("ETHERIA SKILLS: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)

func _check(cond: bool, name: String) -> int:
	if cond:
		print("  ok - ", name)
		return 0
	printerr("  FALHOU - ", name)
	return 1
