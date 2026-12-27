class_name SkillSystem
extends RefCounted
## Habilidades e classes v0.5.0: 3 arvores (ofensiva/defensiva/tecnica)
## com 3 habilidades cada por classe (ativas + passivas), pontos por
## nivel e dominio, dominio 1..50 pelo uso, redistribuicao gratuita
## fora de combate, 6 espacos no HUD e especializacao (1 das 3 da
## classe) a partir do dominio 10, com passiva + habilidade assinatura.
## Combinar especializacoes fica para depois (registrado). Valores
## PROVISORIOS em data/skills.json (tools/generate_skills.py).

const SPEC_MASTERY_REQ := 10
const TREES := ["ofensiva", "defensiva", "tecnica"]
const TREE_NAMES := {"ofensiva": "⚔ Ofensiva", "defensiva": "🛡 Defensiva",
	"tecnica": "✦ Técnica", "especializacao": "🌟 Especialização"}

static var _data: Dictionary = {}
static var _by_id: Dictionary = {}

static func load_all() -> void:
	if not _by_id.is_empty():
		return
	var parsed: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/skills.json"))
	if parsed is Dictionary:
		_data = parsed
		for class_id in (_data.get("classes", {}) as Dictionary).keys():
			var info: Dictionary = _data["classes"][class_id]
			for skill in info.get("habilidades", []):
				_by_id[str(skill["id"])] = skill
			for spec in info.get("especializacoes", []):
				_by_id[str(spec["assinatura"]["id"])] = spec["assinatura"]

static func class_info(class_id: String) -> Dictionary:
	load_all()
	return (_data.get("classes", {}) as Dictionary).get(class_id, {})

static func skills_for_class(class_id: String) -> Array:
	return class_info(class_id).get("habilidades", [])

static func specializations(class_id: String) -> Array:
	return class_info(class_id).get("especializacoes", [])

static func by_id(skill_id: String) -> Dictionary:
	load_all()
	return _by_id.get(skill_id, {})

static func initial_skill_id(class_id: String) -> String:
	return str(class_info(class_id).get("habilidade_inicial", ""))

## Migra saves antigos: a habilidade da classe que ja existia entra
## aprendida e no espaco 1; dominio comeca em 1. Idempotente.
static func ensure_state(state: Dictionary) -> void:
	load_all()
	var class_id := str(state.get("classe", "espadachim"))
	if not state.has("habilidades") or not (state["habilidades"] is Dictionary):
		state["habilidades"] = {}
	var h: Dictionary = state["habilidades"]
	if not h.has("aprendidas") or not (h["aprendidas"] is Dictionary):
		h["aprendidas"] = {}
	if not h.has("slots") or not (h["slots"] is Array) \
			or (h["slots"] as Array).size() != 6:
		h["slots"] = ["", "", "", "", "", ""]
	if not h.has("especializacao"):
		h["especializacao"] = ""
	var initial := initial_skill_id(class_id)
	if initial != "" and not (h["aprendidas"] as Dictionary).has(initial):
		h["aprendidas"][initial] = true
	if str(h["slots"][0]) == "" and initial != "":
		h["slots"][0] = initial
	state["habilidades"] = h
	if not state.has("dominio") or not (state["dominio"] is Dictionary):
		state["dominio"] = {}
	var dom: Dictionary = state["dominio"]
	if not dom.has(class_id):
		dom[class_id] = 1
	if not dom.has("xp"):
		dom["xp"] = 0
	state["dominio"] = dom

static func mastery(state: Dictionary) -> int:
	ensure_light(state)
	return clampi(int(state["dominio"].get(str(state.get("classe", "")), 1)),
		1, Progression.MASTERY_CAP)

static func ensure_light(state: Dictionary) -> void:
	if not state.has("dominio") or not (state["dominio"] is Dictionary):
		state["dominio"] = {}
	if not state.has("habilidades") or not (state["habilidades"] is Dictionary):
		state["habilidades"] = {"aprendidas": {}, "slots": ["", "", "", "", "", ""],
			"especializacao": ""}

## Dominio sobe pelo uso: cada uso de habilidade da XP de dominio;
## nivel = 1 + raiz(xp/12), teto 50 (aprovado).
static func gain_mastery_xp(state: Dictionary, amount: int) -> bool:
	ensure_state(state)
	var class_id := str(state.get("classe", ""))
	var before := mastery(state)
	state["dominio"]["xp"] = int(state["dominio"].get("xp", 0)) + amount
	var level := mini(Progression.MASTERY_CAP,
		1 + int(floor(sqrt(float(state["dominio"]["xp"]) / 12.0))))
	state["dominio"][class_id] = maxi(before, level)
	return mastery(state) > before

## Pontos de habilidade: 1 por nivel (a partir do 2) + 1 a cada 5 de
## dominio. A habilidade inicial e gratuita.
static func points_total(state: Dictionary) -> int:
	return maxi(0, int(state.get("level", 1)) - 1) + mastery(state) / 5

static func points_spent(state: Dictionary) -> int:
	ensure_state(state)
	var initial := initial_skill_id(str(state.get("classe", "")))
	var spent := 0
	for skill_id in (state["habilidades"]["aprendidas"] as Dictionary).keys():
		if str(skill_id) == initial:
			continue
		spent += int(by_id(str(skill_id)).get("custo_pontos", 1))
	return spent

static func points_available(state: Dictionary) -> int:
	return maxi(0, points_total(state) - points_spent(state))

static func is_learned(state: Dictionary, skill_id: String) -> bool:
	ensure_light(state)
	if (state["habilidades"]["aprendidas"] as Dictionary).has(skill_id):
		return true
	# Assinatura da especializacao escolhida conta como aprendida.
	var spec := chosen_specialization(state)
	return not spec.is_empty() \
		and str(spec["assinatura"]["id"]) == skill_id

static func can_learn(state: Dictionary, skill_id: String) -> Dictionary:
	ensure_state(state)
	var skill := by_id(skill_id)
	if skill.is_empty():
		return {"ok": false, "mensagem": "Habilidade desconhecida."}
	if is_learned(state, skill_id):
		return {"ok": false, "mensagem": "Já aprendida."}
	if int(state.get("level", 1)) < int(skill.get("nivel_req", 1)):
		return {"ok": false, "mensagem": "Requer nível %d." % int(skill["nivel_req"])}
	if mastery(state) < int(skill.get("dominio_req", 1)):
		return {"ok": false, "mensagem": "Requer domínio %d." % int(skill["dominio_req"])}
	if points_available(state) < int(skill.get("custo_pontos", 1)):
		return {"ok": false, "mensagem": "Pontos de habilidade insuficientes."}
	return {"ok": true, "mensagem": ""}

static func learn(state: Dictionary, skill_id: String) -> Dictionary:
	var check := can_learn(state, skill_id)
	if not bool(check["ok"]):
		return check
	state["habilidades"]["aprendidas"][skill_id] = true
	# Ativa nova entra no primeiro espaco livre do HUD.
	var skill := by_id(skill_id)
	if str(skill.get("tipo", "")) == "ativa":
		var slots: Array = state["habilidades"]["slots"]
		for i in range(6):
			if str(slots[i]) == "":
				slots[i] = skill_id
				break
	return {"ok": true, "mensagem": "%s aprendida!" % str(skill["nome"])}

## Redistribuicao gratuita fora de combate (aprovado): devolve pontos,
## mantem a habilidade inicial e a especializacao escolhida.
static func respec(state: Dictionary, in_combat: bool) -> Dictionary:
	ensure_state(state)
	if in_combat:
		return {"ok": false, "mensagem": "Não dá para redistribuir em combate."}
	var initial := initial_skill_id(str(state.get("classe", "")))
	state["habilidades"]["aprendidas"] = {initial: true}
	var spec := chosen_specialization(state)
	var signature := str(spec["assinatura"]["id"]) if not spec.is_empty() else ""
	state["habilidades"]["slots"] = [initial, signature, "", "", "", ""]
	return {"ok": true, "mensagem": "Pontos devolvidos. Redistribua como quiser!"}

static func assign_slot(state: Dictionary, skill_id: String, slot: int) -> Dictionary:
	ensure_state(state)
	if slot < 0 or slot > 5:
		return {"ok": false, "mensagem": "Espaço inválido."}
	var skill := by_id(skill_id)
	if skill.is_empty() or str(skill.get("tipo", "")) != "ativa":
		return {"ok": false, "mensagem": "Só habilidades ativas vão aos espaços."}
	if not is_learned(state, skill_id):
		return {"ok": false, "mensagem": "Aprenda a habilidade primeiro."}
	var slots: Array = state["habilidades"]["slots"]
	for i in range(6):
		if str(slots[i]) == skill_id:
			slots[i] = ""
	slots[slot] = skill_id
	return {"ok": true, "mensagem": "%s no espaço %d." % [str(skill["nome"]), slot + 1]}

static func slot_skill(state: Dictionary, slot: int) -> Dictionary:
	ensure_state(state)
	var slots: Array = state["habilidades"]["slots"]
	if slot < 0 or slot >= slots.size() or str(slots[slot]) == "":
		return {}
	return by_id(str(slots[slot]))

static func chosen_specialization(state: Dictionary) -> Dictionary:
	ensure_light(state)
	var spec_id := str(state["habilidades"].get("especializacao", ""))
	if spec_id == "":
		return {}
	for spec in specializations(str(state.get("classe", ""))):
		if str(spec["id"]) == spec_id:
			return spec
	return {}

static func choose_specialization(state: Dictionary, spec_id: String) -> Dictionary:
	ensure_state(state)
	if mastery(state) < SPEC_MASTERY_REQ:
		return {"ok": false, "mensagem": "Especialização libera no domínio %d (você está no %d)." % [SPEC_MASTERY_REQ, mastery(state)]}
	if not chosen_specialization(state).is_empty():
		return {"ok": false, "mensagem": "Especialização já escolhida (combinar vem depois)."}
	for spec in specializations(str(state.get("classe", ""))):
		if str(spec["id"]) == spec_id:
			state["habilidades"]["especializacao"] = spec_id
			var slots: Array = state["habilidades"]["slots"]
			for i in range(6):
				if str(slots[i]) == "":
					slots[i] = str(spec["assinatura"]["id"])
					break
			return {"ok": true, "mensagem": "Especialização: %s! Assinatura: %s." % [
				str(spec["nome"]), str(spec["assinatura"]["nome"])]}
	return {"ok": false, "mensagem": "Especialização desconhecida."}

## Totais passivos (habilidades passivas aprendidas + especializacao).
static func passive_totals(state: Dictionary) -> Dictionary:
	ensure_state(state)
	var totals := {"dano_pct": 0.0, "hp_pct": 0.0, "mp_pct": 0.0,
		"vigor_pct": 0.0, "defesa_pct": 0.0, "critico": 0.0,
		"velocidade_pct": 0.0, "cura_pct": 0.0}
	for skill_id in (state["habilidades"]["aprendidas"] as Dictionary).keys():
		var skill := by_id(str(skill_id))
		var passive: Dictionary = (skill.get("efeito", {}) as Dictionary).get("passivo", {})
		for key in passive.keys():
			totals[key] = float(totals.get(key, 0.0)) + float(passive[key])
	var spec := chosen_specialization(state)
	if not spec.is_empty():
		for key in (spec.get("passiva", {}) as Dictionary).keys():
			totals[key] = float(totals.get(key, 0.0)) + float(spec["passiva"][key])
	return totals
