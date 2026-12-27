class_name RacialSystem
extends RefCounted
## Habilidades raciais e despertar v0.9.0: 8 racas x 3 habilidades
## (passiva sempre ativa + ativa em botao proprio do HUD, sem usar os
## 6 espacos + despertar desbloqueado por cadeia de missao racial
## falar -> cacar/coletar -> prova). Progressao racial (nivel/XP)
## independente da classe e preservada ao trocar de classe (fica em
## state["progressao_racial"], fora de classe/dominio). Nomes
## aprovados em docs/racas.md; valores PROVISORIOS em data/racial.json.
## Atributos iniciais iguais e toda combinacao raca x classe intactos:
## a passiva e estilo de jogo, nao atributo inicial nem ranking.

const MAX_LEVEL := 20
const ETAPA_FALAR := 0
const ETAPA_OBJETIVO := 1
const ETAPA_PROVA := 2
const ETAPA_CONCLUIDA := 3

static var _data: Dictionary = {}

static func load_all() -> void:
	if not _data.is_empty():
		return
	var parsed: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/racial.json"))
	if parsed is Dictionary:
		_data = parsed

static func race_ids() -> Array:
	load_all()
	return (_data.get("racas", {}) as Dictionary).keys()

static func info(race_id: String) -> Dictionary:
	load_all()
	return (_data.get("racas", {}) as Dictionary).get(race_id, {})

static func race_of(state: Dictionary) -> String:
	var race_id := str(state.get("raca", "humano"))
	return race_id if not info(race_id).is_empty() else "humano"

static func passive(state: Dictionary) -> Dictionary:
	return info(race_of(state)).get("passiva", {})

static func active(state: Dictionary) -> Dictionary:
	return info(race_of(state)).get("ativa", {})

static func awakening_ability(state: Dictionary) -> Dictionary:
	return info(race_of(state)).get("despertar", {})

static func mission(state: Dictionary) -> Dictionary:
	return info(race_of(state)).get("missao", {})

## Migra saves antigos (progressao_racial da v0.1: nivel/missoes_origem/
## habilidades_desbloqueadas/despertar) sem apagar progresso. Idempotente.
static func ensure_state(state: Dictionary) -> void:
	load_all()
	if not state.has("progressao_racial") \
			or not (state["progressao_racial"] is Dictionary):
		state["progressao_racial"] = {}
	var p: Dictionary = state["progressao_racial"]
	if not p.has("nivel"):
		p["nivel"] = 1
	if not p.has("xp"):
		p["xp"] = 0
	if not p.has("progresso"):
		p["progresso"] = 0
	if not p.has("despertar"):
		p["despertar"] = false
	if not p.has("etapa"):
		p["etapa"] = ETAPA_CONCLUIDA if bool(p["despertar"]) else ETAPA_FALAR
	if bool(p["despertar"]):
		p["etapa"] = ETAPA_CONCLUIDA
	# Campos legados preservados para compatibilidade de save.
	if not p.has("missoes_origem"):
		p["missoes_origem"] = []
	if not p.has("habilidades_desbloqueadas"):
		p["habilidades_desbloqueadas"] = []
	state["progressao_racial"] = p

static func level_of(state: Dictionary) -> int:
	ensure_state(state)
	return clampi(int(state["progressao_racial"]["nivel"]), 1, MAX_LEVEL)

static func xp_of(state: Dictionary) -> int:
	ensure_state(state)
	return int(state["progressao_racial"]["xp"])

static func xp_for_next(level: int) -> int:
	if level >= MAX_LEVEL:
		return 0
	return 50 + (level - 1) * 40  # PROVISORIO

## XP racial pelo uso (abates, coleta, ativa, despertar, missoes).
## Independente do XP de personagem e do dominio de classe.
static func gain_xp(state: Dictionary, amount: int) -> int:
	ensure_state(state)
	if amount <= 0:
		return 0
	var p: Dictionary = state["progressao_racial"]
	p["xp"] = int(p["xp"]) + amount
	var levels := 0
	while int(p["nivel"]) < MAX_LEVEL \
			and int(p["xp"]) >= xp_for_next(int(p["nivel"])):
		p["xp"] = int(p["xp"]) - xp_for_next(int(p["nivel"]))
		p["nivel"] = int(p["nivel"]) + 1
		levels += 1
	if int(p["nivel"]) >= MAX_LEVEL:
		p["xp"] = 0
	return levels

static func stage(state: Dictionary) -> int:
	ensure_state(state)
	return int(state["progressao_racial"]["etapa"])

static func stage_progress(state: Dictionary) -> int:
	ensure_state(state)
	return int(state["progressao_racial"]["progresso"])

static func is_awakened(state: Dictionary) -> bool:
	ensure_state(state)
	return bool(state["progressao_racial"]["despertar"])

## Objetivo atual: [atual, necessario, texto] para painel/rastreador.
static func objective(state: Dictionary) -> Array:
	ensure_state(state)
	var m := mission(state)
	match stage(state):
		ETAPA_FALAR:
			return [0, 1, "Fale com %s — %s" % [
				_npc_name(str(m.get("npc", "mira"))), str(m.get("titulo", ""))]]
		ETAPA_OBJETIVO:
			var e: Dictionary = m.get("etapa1", {})
			return [mini(stage_progress(state), int(e.get("qtd", 1))),
				int(e.get("qtd", 1)), str(e.get("texto", ""))]
		ETAPA_PROVA:
			return [mini(stage_progress(state), int(m.get("prova_qtd", 6))),
				int(m.get("prova_qtd", 6)), str(m.get("prova_texto", ""))]
		_:
			return [1, 1, "Despertar desbloqueado: %s" % str(
				awakening_ability(state).get("nome", ""))]

static func _npc_name(npc_id: String) -> String:
	return {"mira": "Mira, a Guia", "breno": "Breno, o Ferreiro",
		"lina": "Lina, a Comerciante", "lia": "Lia, a Sábia",
		"tomas": "Tomás, o Ancião"}.get(npc_id, npc_id)

static func tracker_line(state: Dictionary) -> String:
	var o := objective(state)
	if stage(state) >= ETAPA_CONCLUIDA:
		return "🧬 %s Nv. %d · Despertar liberado" % [
			str(awakening_ability(state).get("nome", "")), level_of(state)]
	return "🧬 Missão racial (%d/%d): %s" % [int(o[0]), int(o[1]), str(o[2])]

## Totais da passiva racial (escala suave com o nivel racial).
## Chaves reaproveitam as passivas de habilidades quando possivel.
static func passive_totals(state: Dictionary) -> Dictionary:
	ensure_state(state)
	var totals := {}
	var mult := 1.0 + 0.03 * float(level_of(state) - 1)
	var efeito: Dictionary = passive(state).get("efeito", {})
	for key in efeito.keys():
		totals[key] = float(efeito[key]) * mult
	return totals

## Registra evento da cadeia racial. evento: falar/cacada/coleta;
## alvo: npc/inimigo/tipo de no. Retorna {avancou, etapa_concluida,
## despertar, mensagem, recompensa{xp_racial,xp,moedas,pocao_hp}}.
static func record_event(state: Dictionary, event: String,
		target: String, elite := false) -> Dictionary:
	ensure_state(state)
	var none := {"avancou": false, "etapa_concluida": -1,
		"despertar": false, "mensagem": "", "recompensa": {}}
	if stage(state) >= ETAPA_CONCLUIDA:
		return none
	var m := mission(state)
	var p: Dictionary = state["progressao_racial"]
	var matched := false
	var gain := 1
	match stage(state):
		ETAPA_FALAR:
			matched = event == "falar" and target == str(m.get("npc", ""))
		ETAPA_OBJETIVO:
			var e: Dictionary = m.get("etapa1", {})
			if event == str(e.get("tipo", "")):
				var alvo := str(e.get("alvo", ""))
				matched = target == alvo \
					or (alvo == "erva_lumen" and target == "erva") \
					or (alvo == "erva" and target == "erva_lumen")
		ETAPA_PROVA:
			matched = event == "cacada"
			gain = 3 if elite else 1
	if not matched:
		return none
	p["progresso"] = int(p["progresso"]) + gain
	var need := int(objective(state)[1])
	if int(p["progresso"]) < need:
		return {"avancou": true, "etapa_concluida": -1, "despertar": false,
			"mensagem": "", "recompensa": {}}
	# Etapa concluida: avanca e entrega recompensa (aplicada pelo main).
	var done_stage := stage(state)
	p["etapa"] = done_stage + 1
	p["progresso"] = 0
	var reward := {}
	var message := ""
	match done_stage:
		ETAPA_FALAR:
			reward = {"xp_racial": 30}
			message = "🧬 %s: %s" % [str(m.get("titulo", "")),
				str((m.get("etapa1", {}) as Dictionary).get("texto", ""))]
		ETAPA_OBJETIVO:
			reward = {"xp_racial": 60, "moedas": 80, "pocao_hp": 1}
			message = "🧬 Objetivo cumprido! %s" % str(m.get("prova_texto", ""))
		ETAPA_PROVA:
			p["despertar"] = true
			var unlocked: Array = p["habilidades_desbloqueadas"]
			var aw_name := str(awakening_ability(state).get("nome", ""))
			if aw_name not in unlocked:
				unlocked.append(aw_name)
			reward = {"xp_racial": 120, "xp": 150, "moedas": 200,
				"pocao_hp": 1}
			message = "🌟 DESPERTAR! %s desbloqueado! %s" % [
				aw_name, str(m.get("conclusao", ""))]
	return {"avancou": true, "etapa_concluida": done_stage,
		"despertar": done_stage == ETAPA_PROVA, "mensagem": message,
		"recompensa": reward}
