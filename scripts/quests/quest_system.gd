class_name QuestSystem
extends RefCounted
## Missoes v0.17.0 (Andares 1-10, torre completa): cadeias
## principais de todos os andares, do Vale do Despertar ao Trono
## Celestial (final com titulo e New Game+ no main),
## secundarias de
## cacada/coleta/entrega/exploracao, diario e rastreador no HUD.
## Recompensas aplicadas pelo main (XP/moedas/itens/pocoes).

static var _data: Dictionary = {}
static var _by_id: Dictionary = {}

static func load_all() -> void:
	if not _by_id.is_empty():
		return
	var parsed: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/quests.json"))
	if parsed is Dictionary:
		_data = parsed
		for quest in _data.get("principal", []) + _data.get("principal2", []) \
				+ _data.get("principal3", []) + _data.get("principal4", []) \
				+ _data.get("principal5", []) + _data.get("principal6", []) \
				+ _data.get("principal7", []) + _data.get("principal8", []) \
				+ _data.get("principal9", []) \
				+ _data.get("principal10", []) \
				+ _data.get("secundarias", []):
			_by_id[str(quest["id"])] = quest

static func main_chain() -> Array:
	load_all()
	return _data.get("principal", [])

static func main_chain2() -> Array:
	load_all()
	return _data.get("principal2", [])

static func main_chain3() -> Array:
	load_all()
	return _data.get("principal3", [])

static func main_chain4() -> Array:
	load_all()
	return _data.get("principal4", [])

static func main_chain5() -> Array:
	load_all()
	return _data.get("principal5", [])

static func main_chain6() -> Array:
	load_all()
	return _data.get("principal6", [])

static func main_chain7() -> Array:
	load_all()
	return _data.get("principal7", [])

static func main_chain8() -> Array:
	load_all()
	return _data.get("principal8", [])

static func main_chain9() -> Array:
	load_all()
	return _data.get("principal9", [])

static func main_chain10() -> Array:
	load_all()
	return _data.get("principal10", [])

## Cadeia principal completa (Andares 1 a 10, em ordem).
static func main_chain_all() -> Array:
	return main_chain() + main_chain2() + main_chain3() + main_chain4() \
		+ main_chain5() + main_chain6() + main_chain7() + main_chain8() \
		+ main_chain9() + main_chain10()

static func side_quests() -> Array:
	load_all()
	return _data.get("secundarias", [])

static func by_id(quest_id: String) -> Dictionary:
	load_all()
	return _by_id.get(quest_id, {})

static func is_main(quest_id: String) -> bool:
	for quest in main_chain_all():
		if str(quest["id"]) == quest_id:
			return true
	return false

## Migra saves: progresso antigo (slimes/Guardiao) entra na cadeia.
static func ensure_state(state: Dictionary) -> void:
	load_all()
	if not state.has("missoes") or not (state["missoes"] is Dictionary):
		state["missoes"] = {"ativas": {}, "concluidas": []}
	var m: Dictionary = state["missoes"]
	if not m.has("ativas") or not (m["ativas"] is Dictionary):
		m["ativas"] = {}
	if not m.has("concluidas") or not (m["concluidas"] is Array):
		m["concluidas"] = []
	state["missoes"] = m
	if bool(state.get("guardiao_derrotado", false)):
		for quest in main_chain():
			if str(quest["id"]) != "m7_portal" \
					and str(quest["id"]) not in m["concluidas"]:
				m["concluidas"].append(str(quest["id"]))
				m["ativas"].erase(str(quest["id"]))
	_activate_current_main(state)

static func _activate_current_main(state: Dictionary) -> void:
	var current := current_main_id(state)
	if current != "" and not state["missoes"]["ativas"].has(current):
		state["missoes"]["ativas"][current] = 0

static func current_main_id(state: Dictionary) -> String:
	ensure_light(state)
	for quest in main_chain_all():
		if str(quest["id"]) not in state["missoes"]["concluidas"]:
			return str(quest["id"])
	return ""

static func ensure_light(state: Dictionary) -> void:
	if not state.has("missoes") or not (state["missoes"] is Dictionary):
		state["missoes"] = {"ativas": {}, "concluidas": []}

static func is_active(state: Dictionary, quest_id: String) -> bool:
	ensure_light(state)
	return state["missoes"]["ativas"].has(quest_id)

static func is_done(state: Dictionary, quest_id: String) -> bool:
	ensure_light(state)
	return quest_id in state["missoes"]["concluidas"]

static func accept_side(state: Dictionary, quest_id: String) -> Dictionary:
	ensure_state(state)
	if is_main(quest_id):
		return {"ok": false, "mensagem": "A missão principal já está ativa."}
	if is_done(state, quest_id):
		return {"ok": false, "mensagem": "Missão já concluída."}
	if is_active(state, quest_id):
		return {"ok": false, "mensagem": "Missão já ativa."}
	if by_id(quest_id).is_empty():
		return {"ok": false, "mensagem": "Missão desconhecida."}
	state["missoes"]["ativas"][quest_id] = 0
	return {"ok": true, "mensagem": "Missão aceita: %s" % str(by_id(quest_id)["nome"])}

## Progresso numerico atual (cacada/falar/entrega/explorar/portal) ou
## fracao da coleta. Retorna [atual, necessario, texto].
static func progress(state: Dictionary, quest_id: String) -> Array:
	ensure_state(state)
	var quest := by_id(quest_id)
	if quest.is_empty():
		return [0, 1, ""]
	if str(quest["tipo"]) == "coleta":
		var parts: Array = []
		var have_total := 0
		var need_total := 0
		for item_id in (quest["itens"] as Dictionary).keys():
			var have := mini(ItemSystem.material_count(state, str(item_id)),
				int(quest["itens"][item_id]))
			have_total += have
			need_total += int(quest["itens"][item_id])
			parts.append("%s %d/%d" % [
				str(ItemSystem.def_by_id(str(item_id)).get("nome", item_id)),
				have, int(quest["itens"][item_id])])
		return [have_total, need_total, ", ".join(parts)]
	var need := int(quest.get("qtd", 1))
	var have := mini(int(state["missoes"]["ativas"].get(quest_id, 0)), need)
	return [have, need, "%d/%d" % [have, need]]

static func is_complete(state: Dictionary, quest_id: String) -> bool:
	var p := progress(state, quest_id)
	return int(p[0]) >= int(p[1])

## Registra um evento e retorna ids de missoes concluidas agora
## (recompensa aplicada pelo chamador). evento: cacada/falar/entrega/
## explorar/portal/coleta; alvo: id do inimigo/npc/zona.
static func record_event(state: Dictionary, event: String,
		target: String) -> Array:
	ensure_state(state)
	var completed: Array = []
	for quest_id in (state["missoes"]["ativas"] as Dictionary).keys():
		var quest := by_id(str(quest_id))
		if quest.is_empty():
			continue
		var qtype := str(quest["tipo"])
		var matches := (qtype == event and str(quest.get("alvo", "")) == target) \
			or (qtype == "coleta" and event == "coleta")
		if not matches:
			continue
		if qtype != "coleta":
			state["missoes"]["ativas"][quest_id] = \
				int(state["missoes"]["ativas"][quest_id]) + 1
		if is_complete(state, str(quest_id)):
			completed.append(str(quest_id))
	for quest_id in completed:
		complete(state, str(quest_id))
	return completed

## Conclui (consome itens de coleta) e ativa a proxima da cadeia.
static func complete(state: Dictionary, quest_id: String) -> void:
	ensure_state(state)
	var quest := by_id(quest_id)
	if str(quest.get("tipo", "")) == "coleta":
		for item_id in (quest["itens"] as Dictionary).keys():
			ItemSystem.consume_material(state, str(item_id),
				int(quest["itens"][item_id]))
	state["missoes"]["ativas"].erase(quest_id)
	if quest_id not in state["missoes"]["concluidas"]:
		state["missoes"]["concluidas"].append(quest_id)
	_activate_current_main(state)

## Texto do rastreador do HUD: missao principal atual + secundarias.
static func tracker_lines(state: Dictionary) -> Array:
	ensure_state(state)
	var current := current_main_id(state)
	if current == "":
		return ["◆ Missão: Torre concluída — 10/10 andares! 👑",
			"Conquistador da Torre: explore, aprimore ou ative o New Game+ na pausa"]
	var quest := by_id(current)
	var p := progress(state, current)
	var side_count := 0
	for quest_id in (state["missoes"]["ativas"] as Dictionary).keys():
		if not is_main(str(quest_id)):
			side_count += 1
	var extra := " · +%d secundária(s)" % side_count if side_count > 0 else ""
	return ["◆ Missão: %s (%s)%s" % [str(quest["nome"]), str(p[2]), extra],
		str(quest["descricao"])]
