class_name ItemSystem
extends RefCounted
## Inventario/equipamentos Doc 05 (v0.4.0, primeira implementacao).
## Confirmado: conjuntos progressivos 2/4/6; aprimoramento +1..+20 com
## protecao completa contra falha (nunca destroi nem reduz; materiais e
## moedas sao consumidos); atributos aleatorios por raridade; drops por
## criatura. Proposta: 14 espacos (ainda nao consolidado).
## v0.8.0: qualidade de fabricacao (5 qualidades), pedras magicas/
## encaixes removiveis sem destruicao e encantamento elemental basico.
## Pendente: encantamentos avancados/combinacoes, Destino completo.

const CAPACITY := 60
const MAX_ENHANCE := 20
const STAT_KEYS := ["dano", "defesa", "hp", "mp", "vigor", "critico",
	"forca", "vitalidade", "agilidade", "inteligencia", "destreza", "espirito", "sorte"]
const STAT_NAMES := {"dano": "Dano", "defesa": "Defesa", "hp": "HP máximo",
	"mp": "MP máximo", "vigor": "Vigor máximo", "critico": "Crítico",
	"forca": "Força", "vitalidade": "Vitalidade", "agilidade": "Agilidade",
	"inteligencia": "Inteligência", "destreza": "Destreza", "espirito": "Espírito",
	"sorte": "Sorte"}
const STARTER_WEAPONS := {"espadachim": "espada_iniciante", "cavaleiro": "espada_cavaleiro",
	"assassino": "adagas_iniciante", "arqueiro": "arco_iniciante",
	"mago_elemental": "cajado_elemental", "mago_arcano": "cajado_arcano",
	"clerigo": "maca_sagrada", "invocador": "orbe_espiritual"}
const LEGACY_MATERIALS := {"Gelatina de Slime": "gelatina_slime", "Pele de Lobo": "pele_lobo",
	"Fragmento do Guardião": "fragmento_guardiao", "Presa de Lobo": "presa_lobo",
	"Fragmento de Pedra": "fragmento_pedra", "Erva Curativa": "erva_curativa"}

static var _data: Dictionary = {}
static var _defs: Dictionary = {}
static var _uid_counter := 0

static func load_all() -> void:
	if not _defs.is_empty():
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/items.json"))
	if parsed is Dictionary:
		_data = parsed
		for item in _data.get("itens", []):
			_defs[str(item["id"])] = item

static func def_by_id(id: String) -> Dictionary:
	load_all()
	return _defs.get(id, {})

static func all_defs() -> Array:
	load_all()
	return _data.get("itens", [])

static func slots() -> Array:
	load_all()
	return _data.get("espacos", [])

static func slot_name(slot_id: String) -> String:
	for s in slots():
		if str(s["id"]) == slot_id:
			return str(s["nome"])
	return slot_id

static func rarity_info(rarity: String) -> Dictionary:
	load_all()
	return (_data.get("raridades", {}) as Dictionary).get(rarity, {"nome": rarity, "cor": "#FFFFFF"})

static func rarity_color(rarity: String) -> Color:
	return Color.html(str(rarity_info(rarity).get("cor", "#FFFFFF")))

static func rarity_rank(rarity: String) -> int:
	return ["comum", "incomum", "raro", "epico", "lendario"].find(rarity)

static func _new_uid() -> String:
	_uid_counter += 1
	return "item_%d_%d" % [Time.get_ticks_msec(), _uid_counter]

static func make_instance(id: String, rarity := "comum", qty := 1,
		rng: RandomNumberGenerator = null) -> Dictionary:
	var def := def_by_id(id)
	var inst := {"uid": _new_uid(), "id": id, "qtd": qty, "raridade": rarity,
		"bonus": {}, "aprimoramento": 0, "qualidade": "", "encaixes": []}
	if str(def.get("tipo", "")) == "equipamento" and rarity != "comum":
		inst["bonus"] = _roll_bonus(rarity, rng)
	return inst

static func _roll_bonus(rarity: String, rng: RandomNumberGenerator) -> Dictionary:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var count := int(rarity_info(rarity).get("atributos_aleatorios", 0))
	var pool := ["dano", "defesa", "hp", "mp", "vigor", "critico", "forca",
		"vitalidade", "agilidade", "inteligencia", "destreza", "espirito", "sorte"]
	var bonus: Dictionary = {}
	for i in range(count):
		if pool.is_empty():
			break
		var key: String = pool[rng.randi_range(0, pool.size() - 1)]
		pool.erase(key)
		var mult := float(rarity_info(rarity).get("multiplicador", 1.0))
		if key == "critico":
			bonus[key] = snappedf(rng.randf_range(0.008, 0.02) * mult, 0.001)
		elif key in ["hp", "mp", "vigor"]:
			bonus[key] = int(round(rng.randf_range(6.0, 16.0) * mult))
		elif key in ["dano", "defesa"]:
			bonus[key] = int(round(rng.randf_range(1.0, 4.0) * mult))
		else:
			bonus[key] = int(round(rng.randf_range(1.0, 3.0) * mult))
	return bonus

## Estatisticas efetivas de uma instancia (base x raridade + bonus,
## escaladas pelo aprimoramento).
static func item_stats(inst: Dictionary) -> Dictionary:
	var def := def_by_id(str(inst.get("id", "")))
	var out: Dictionary = {}
	if def.is_empty():
		return out
	var mult := float(rarity_info(str(inst.get("raridade", "comum"))).get("multiplicador", 1.0))
	mult *= quality_mult(str(inst.get("qualidade", "")))
	var enh := int(inst.get("aprimoramento", 0))
	var enh_mult := 1.0 + float(enh) * 0.08
	for key in (def.get("stats", {}) as Dictionary).keys():
		out[key] = float(def["stats"][key]) * mult * enh_mult
	for key in (inst.get("bonus", {}) as Dictionary).keys():
		out[key] = float(out.get(key, 0.0)) + float(inst["bonus"][key]) * enh_mult
	# Pedras encaixadas (v0.8.0): stats da pedra + dano elemental %.
	for stone_id in inst.get("encaixes", []):
		var stone := def_by_id(str(stone_id))
		for key in (stone.get("stats", {}) as Dictionary).keys():
			out[key] = float(out.get(key, 0.0)) + float(stone["stats"][key])
		if str(def.get("espaco", "")) == "arma" and stone.has("elemento"):
			out["dano_elemental"] = float(out.get("dano_elemental", 0.0)) + 0.06
	return out

const QUALITY_MULT := {"simples": 0.9, "boa": 1.0, "excelente": 1.15,
	"superior": 1.35, "obra_prima": 1.6}
const QUALITY_NAMES := {"simples": "Simples", "boa": "Boa",
	"excelente": "Excelente", "superior": "Superior",
	"obra_prima": "Obra-prima"}
const QUALITY_COLORS := {"simples": "#B9C6D2", "boa": "#3ECF6E",
	"excelente": "#38BDF8", "superior": "#A78BFA", "obra_prima": "#E8B84B"}

static func quality_mult(quality: String) -> float:
	return float(QUALITY_MULT.get(quality, 1.0))

static func quality_name(quality: String) -> String:
	return str(QUALITY_NAMES.get(quality, ""))

static func quality_color(quality: String) -> Color:
	return Color.html(str(QUALITY_COLORS.get(quality, "#FFFFFF")))

## Encaixes por raridade (v0.8.0, PROVISORIO).
static func socket_slots(inst: Dictionary) -> int:
	if str(def_by_id(str(inst.get("id", ""))).get("tipo", "")) != "equipamento":
		return 0
	return int({"comum": 1, "incomum": 1, "raro": 2, "epico": 3,
		"lendario": 3}.get(str(inst.get("raridade", "comum")), 1))

static func socketed_stones(inst: Dictionary) -> Array:
	return inst.get("encaixes", [])

## Elemento dominante do encantamento (primeira pedra), "" se nenhum.
static func element_of(inst: Dictionary) -> String:
	for stone_id in inst.get("encaixes", []):
		var stone := def_by_id(str(stone_id))
		if stone.has("elemento"):
			return str(stone["elemento"])
	return ""

static func element_color(element: String) -> Color:
	return Color.html(str({"fogo": "#FF7A33", "gelo": "#6ED3FF",
		"raio": "#FFE14D", "luz": "#FFF3B0", "sombra": "#B388FF"}.get(element, "#FFFFFF")))

## Requisito de nivel do equipamento (v0.4.1, PROVISORIO): raridade e
## aprimoramento pedem nivel; abaixo do requisito o item continua
## equipavel, mas rende proporcionalmente menos (nunca zero).
static func requirement_level(inst: Dictionary) -> int:
	var base: int = {"comum": 1, "incomum": 3, "raro": 6, "epico": 10,
		"lendario": 15}.get(str(inst.get("raridade", "comum")), 1)
	return base + int(inst.get("aprimoramento", 0)) / 2

static func requirement_factor(inst: Dictionary, player_level: int) -> float:
	var req := requirement_level(inst)
	if player_level >= req:
		return 1.0
	return clampf(0.55 + 0.45 * float(player_level) / float(req), 0.55, 1.0)

static func ensure_state(state: Dictionary) -> void:
	## Migra saves antigos: inventario/equipamentos iniciais sem apagar
	## progresso. Idempotente.
	load_all()
	if not state.has("inventario") or not (state["inventario"] is Array):
		state["inventario"] = []
	if not state.has("equipamentos") or not (state["equipamentos"] is Dictionary):
		state["equipamentos"] = {}
	var inv: Array = state["inventario"]
	var equip: Dictionary = state["equipamentos"]
	# Materiais legados (dicionario por nome) viram pilhas do inventario.
	var legacy: Dictionary = state.get("materiais", {})
	for name_key in legacy.keys():
		var id := str(LEGACY_MATERIALS.get(str(name_key), ""))
		var qty := int(legacy[name_key])
		if id != "" and qty > 0 and material_count(state, id) == 0:
			_add_stack(state, make_instance(id, "comum", qty))
	if equip.is_empty():
		_grant_starter(state)
	elif not equip.has("arma"):
		# Save com inventario mas sem arma equipada: garante arma inicial.
		var weapon_id := str(STARTER_WEAPONS.get(str(state.get("classe", "espadachim")), "espada_iniciante"))
		var found := false
		for inst in inv:
			if str(inst.get("id", "")) == weapon_id:
				found = true
		if not found:
			equip["arma"] = make_instance(weapon_id)
	# v0.8.0: instancias antigas ganham qualidade/encaixes vazios.
	for inst in inv:
		if not inst.has("qualidade"):
			inst["qualidade"] = ""
		if not inst.has("encaixes"):
			inst["encaixes"] = []
	for slot in equip.keys():
		if not equip[slot].has("qualidade"):
			equip[slot]["qualidade"] = ""
		if not equip[slot].has("encaixes"):
			equip[slot]["encaixes"] = []
	state["inventario"] = inv
	state["equipamentos"] = equip
	sync_legacy_materials(state)

static func _grant_starter(state: Dictionary) -> void:
	var class_id := str(state.get("classe", "espadachim"))
	var equip: Dictionary = state["equipamentos"]
	equip["arma"] = make_instance(str(STARTER_WEAPONS.get(class_id, "espada_iniciante")))
	if class_id == "cavaleiro":
		equip["secundaria"] = make_instance("escudo_vale")
	elif class_id in ["mago_elemental", "mago_arcano", "invocador", "clerigo"]:
		equip["secundaria"] = make_instance("grimorio_aprendiz")
	# 4 pecas do Conjunto do Vale equipadas (bonus 2 e 4 ativos de inicio).
	for id in ["chapeu_vale", "tunica_vale", "calca_vale", "botas_vale"]:
		equip[str(def_by_id(id)["espaco"])] = make_instance(id)
	state["equipamentos"] = equip
	_add_stack(state, make_instance("erva_curativa", "comum", 3))
	_add_stack(state, make_instance("fragmento_pedra", "comum", 2))
	_add_stack(state, make_instance("gelatina_slime", "comum", 2))
	add_item(state, make_instance("anel_vigor", "incomum", 1))
	add_item(state, make_instance("capa_cerejeira", "comum", 1))

static func sync_legacy_materials(state: Dictionary) -> void:
	var mats: Dictionary = {}
	for inst in state.get("inventario", []):
		var def := def_by_id(str(inst.get("id", "")))
		if str(def.get("tipo", "")) == "material":
			mats[str(def["nome"])] = int(mats.get(str(def["nome"]), 0)) + int(inst.get("qtd", 1))
	state["materiais"] = mats

static func _add_stack(state: Dictionary, inst: Dictionary) -> bool:
	var def := def_by_id(str(inst["id"]))
	if str(def.get("tipo", "")) in ["material", "consumivel", "pedra"]:
		for existing in state["inventario"]:
			if str(existing.get("id", "")) == str(inst["id"]):
				existing["qtd"] = int(existing.get("qtd", 1)) + int(inst.get("qtd", 1))
				return true
	if (state["inventario"] as Array).size() >= CAPACITY:
		return false
	(state["inventario"] as Array).append(inst)
	return true

static func add_item(state: Dictionary, inst: Dictionary) -> bool:
	ensure_light(state)
	var ok := _add_stack(state, inst)
	if ok:
		sync_legacy_materials(state)
	return ok

static func ensure_light(state: Dictionary) -> void:
	if not state.has("inventario"):
		state["inventario"] = []
	if not state.has("equipamentos"):
		state["equipamentos"] = {}

static func material_count(state: Dictionary, id: String) -> int:
	var total := 0
	for inst in state.get("inventario", []):
		if str(inst.get("id", "")) == id:
			total += int(inst.get("qtd", 1))
	return total

static func consume_material(state: Dictionary, id: String, qty: int) -> bool:
	if material_count(state, id) < qty:
		return false
	var remaining := qty
	var inv: Array = state["inventario"]
	for i in range(inv.size() - 1, -1, -1):
		if remaining <= 0:
			break
		if str(inv[i].get("id", "")) == id:
			var take := mini(remaining, int(inv[i].get("qtd", 1)))
			inv[i]["qtd"] = int(inv[i].get("qtd", 1)) - take
			remaining -= take
			if int(inv[i]["qtd"]) <= 0:
				inv.remove_at(i)
	sync_legacy_materials(state)
	return true

static func find_instance(state: Dictionary, uid: String) -> Dictionary:
	for inst in state.get("inventario", []):
		if str(inst.get("uid", "")) == uid:
			return inst
	for slot in (state.get("equipamentos", {}) as Dictionary).keys():
		var inst: Dictionary = state["equipamentos"][slot]
		if str(inst.get("uid", "")) == uid:
			return inst
	return {}

static func is_equipped(state: Dictionary, uid: String) -> bool:
	for slot in (state.get("equipamentos", {}) as Dictionary).keys():
		if str(state["equipamentos"][slot].get("uid", "")) == uid:
			return true
	return false

static func equip(state: Dictionary, uid: String) -> Dictionary:
	## Retorna {ok, mensagem}. Troca devolve a peca antiga ao inventario.
	var inst := find_instance(state, uid)
	if inst.is_empty():
		return {"ok": false, "mensagem": "Item não encontrado."}
	var def := def_by_id(str(inst["id"]))
	if str(def.get("tipo", "")) != "equipamento":
		return {"ok": false, "mensagem": "Este item não é equipável."}
	var classes: Array = def.get("classes", [])
	if not classes.is_empty() and str(state.get("classe", "")) not in classes:
		return {"ok": false, "mensagem": "Sua classe não usa este item."}
	var slot := str(def["espaco"])
	# Anel generico pode ir no outro dedo se o preferido estiver ocupado
	# e o outro livre (simplificacao registrada).
	if slot in ["anel_esq", "anel_dir"]:
		var other := "anel_dir" if slot == "anel_esq" else "anel_esq"
		if (state["equipamentos"] as Dictionary).has(slot) \
				and not (state["equipamentos"] as Dictionary).has(other):
			slot = other
	var inv: Array = state["inventario"]
	for i in range(inv.size()):
		if str(inv[i].get("uid", "")) == uid:
			inv.remove_at(i)
			break
	var old: Dictionary = (state["equipamentos"] as Dictionary).get(slot, {})
	state["equipamentos"][slot] = inst
	if not old.is_empty():
		inv.append(old)
	return {"ok": true, "mensagem": "%s equipado." % str(def["nome"])}

static func unequip(state: Dictionary, slot: String) -> Dictionary:
	var equip: Dictionary = state["equipamentos"]
	if not equip.has(slot):
		return {"ok": false, "mensagem": "Espaço vazio."}
	if (state["inventario"] as Array).size() >= CAPACITY:
		return {"ok": false, "mensagem": "Mochila cheia."}
	var inst: Dictionary = equip[slot]
	equip.erase(slot)
	(state["inventario"] as Array).append(inst)
	return {"ok": true, "mensagem": "%s guardado na mochila." % str(def_by_id(str(inst["id"]))["nome"])}

static func set_count(state: Dictionary, set_id: String) -> int:
	var n := 0
	for slot in (state.get("equipamentos", {}) as Dictionary).keys():
		var inst: Dictionary = state["equipamentos"][slot]
		if str(def_by_id(str(inst.get("id", ""))).get("conjunto", "")) == set_id:
			n += 1
	return n

static func equipment_totals(state: Dictionary) -> Dictionary:
	load_all()
	var totals: Dictionary = {}
	for key in STAT_KEYS:
		totals[key] = 0.0
	var player_level := int(state.get("level", 1))
	for slot in (state.get("equipamentos", {}) as Dictionary).keys():
		var inst: Dictionary = state["equipamentos"][slot]
		var factor := requirement_factor(inst, player_level)
		var stats := item_stats(inst)
		for key in stats.keys():
			totals[key] = float(totals.get(key, 0.0)) + float(stats[key]) * factor
	for set_id in (_data.get("conjuntos", {}) as Dictionary).keys():
		var count := set_count(state, set_id)
		var bonuses: Dictionary = _data["conjuntos"][set_id].get("bonus", {})
		for threshold in ["2", "4", "6"]:
			if count >= int(threshold):
				var stats: Dictionary = bonuses.get(threshold, {}).get("stats", {})
				for key in stats.keys():
					totals[key] = float(totals.get(key, 0.0)) + float(stats[key])
	return totals

static func set_bonus_lines(state: Dictionary) -> Array:
	load_all()
	var lines: Array = []
	for set_id in (_data.get("conjuntos", {}) as Dictionary).keys():
		var info: Dictionary = _data["conjuntos"][set_id]
		var count := set_count(state, set_id)
		lines.append({"nome": str(info["nome"]), "pecas": count,
			"bonus": info.get("bonus", {})})
	return lines

static func enhance_cost(inst: Dictionary) -> Dictionary:
	var enh := int(inst.get("aprimoramento", 0))
	var def := def_by_id(str(inst.get("id", "")))
	var material := "fragmento_pedra"
	if str(def.get("espaco", "")) == "arma":
		material = "presa_lobo" if enh >= 4 else "fragmento_pedra"
	elif enh >= 8:
		material = "fragmento_guardiao"
	elif enh >= 4:
		material = "pele_lobo"
	return {"material": material, "qtd": 1 + enh / 5,
		"moedas": 15 + enh * 12, "chance": clampf(1.0 - float(enh) * 0.04, 0.2, 1.0)}

## Aprimoramento com protecao completa: falha consome materiais/moedas,
## NUNCA destroi nem reduz o item (decisao confirmada Doc 05).
static func try_enhance(state: Dictionary, uid: String,
		rng: RandomNumberGenerator = null, forced_roll := -1.0,
		coin_discount := 0.0, chance_bonus := 0.0) -> Dictionary:
	var inst := find_instance(state, uid)
	if inst.is_empty():
		return {"ok": false, "mensagem": "Item não encontrado."}
	var def := def_by_id(str(inst["id"]))
	if str(def.get("tipo", "")) != "equipamento":
		return {"ok": false, "mensagem": "Só equipamentos podem ser aprimorados."}
	var enh := int(inst.get("aprimoramento", 0))
	if enh >= MAX_ENHANCE:
		return {"ok": false, "mensagem": "Aprimoramento máximo (+20) atingido."}
	var cost := enhance_cost(inst)
	cost["moedas"] = maxi(1, int(round(float(cost["moedas"]) * (1.0 - clampf(coin_discount, 0.0, 0.6)))))
	cost["chance"] = clampf(float(cost["chance"]) + chance_bonus, 0.0, 1.0)
	if int(state.get("moedas", 0)) < int(cost["moedas"]):
		return {"ok": false, "mensagem": "Moedas insuficientes (%d)." % int(cost["moedas"])}
	if material_count(state, str(cost["material"])) < int(cost["qtd"]):
		return {"ok": false, "mensagem": "Falta %s ×%d." % [
			str(def_by_id(str(cost["material"]))["nome"]), int(cost["qtd"])]}
	state["moedas"] = int(state["moedas"]) - int(cost["moedas"])
	consume_material(state, str(cost["material"]), int(cost["qtd"]))
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var roll := forced_roll if forced_roll >= 0.0 else rng.randf()
	if roll < float(cost["chance"]):
		inst["aprimoramento"] = enh + 1
		return {"ok": true, "sucesso": true,
			"mensagem": "%s aprimorado para +%d!" % [str(def["nome"]), enh + 1]}
	return {"ok": true, "sucesso": false,
		"mensagem": "O aprimoramento falhou, mas o item está intacto (+%d)." % enh}

static func _pick_rarity(table: Array, rng: RandomNumberGenerator) -> String:
	var roll := rng.randf()
	var acc := 0.0
	for entry in table:
		acc += float(entry[1])
		if roll <= acc:
			return str(entry[0])
	return str(table[table.size() - 1][0])

static func _equipment_pool(class_id: String, rng: RandomNumberGenerator) -> Dictionary:
	## Drop adaptado a classe: armas da classe tem prioridade (Doc 05).
	var weapons: Array = []
	var others: Array = []
	for def in all_defs():
		if str(def.get("tipo", "")) != "equipamento":
			continue
		var classes: Array = def.get("classes", [])
		if not classes.is_empty():
			if class_id in classes:
				weapons.append(def)
		else:
			others.append(def)
	if rng.randf() < 0.45 and not weapons.is_empty():
		return weapons[rng.randi_range(0, weapons.size() - 1)]
	return others[rng.randi_range(0, others.size() - 1)]

## Tabela de drops por criatura (Doc 05). Retorna instancias prontas.
static func roll_drops(enemy_id: String, class_id: String,
		rng: RandomNumberGenerator = null) -> Array:
	load_all()
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var out: Array = []
	var table: Array = (_data.get("drops", {}) as Dictionary).get(enemy_id, [])
	for entry in table:
		if rng.randf() > float(entry.get("chance", 0.0)):
			continue
		if bool(entry.get("equipamento", false)):
			var rarity := _pick_rarity(entry.get("raridades", [["comum", 1.0]]), rng)
			var def: Dictionary
			if rng.randf() < float(entry.get("garantir_reliquia", 0.0)):
				def = def_by_id("reliquia_guardiao")
			else:
				def = _equipment_pool(class_id, rng)
			out.append(make_instance(str(def["id"]), rarity, 1, rng))
		else:
			var q: Array = entry.get("qtd", [1, 1])
			var qty := rng.randi_range(int(q[0]), int(q[1]))
			out.append(make_instance(str(entry["id"]), "comum", qty, rng))
	return out

static func display_name(inst: Dictionary) -> String:
	var def := def_by_id(str(inst.get("id", "")))
	var name := str(def.get("nome", inst.get("id", "?")))
	var enh := int(inst.get("aprimoramento", 0))
	if enh > 0:
		name += " +%d" % enh
	if str(inst.get("qualidade", "")) in ["superior", "obra_prima"]:
		name += " ✦"
	return name

static func sort_inventory(state: Dictionary) -> void:
	var inv: Array = state.get("inventario", [])
	inv.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da := def_by_id(str(a.get("id", "")))
		var db := def_by_id(str(b.get("id", "")))
		var ra := rarity_rank(str(a.get("raridade", "comum")))
		var rb := rarity_rank(str(b.get("raridade", "comum")))
		if ra != rb:
			return ra > rb
		if str(da.get("tipo", "")) != str(db.get("tipo", "")):
			return str(da.get("tipo", "")) < str(db.get("tipo", ""))
		return str(da.get("nome", "")) < str(db.get("nome", "")))
