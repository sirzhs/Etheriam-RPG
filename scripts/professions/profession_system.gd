class_name ProfessionSystem
extends RefCounted
## Profissoes e fabricacao (v0.8.0, Doc 05): 7 profissoes independentes
## da classe (aprovado) — pode aprender todas, uma ativa opcional.
## Fabricacao SEMPRE produz o item e a receita nunca se perde; qualidade
## Simples/Boa/Excelente/Superior/Obra-prima afeta os atributos.
## Destino da Cacada basico: contador persistido; ao atingir a meta sem
## recompensa rara, a proxima e garantida e o contador zera.
## Pedras magicas/encaixes removiveis sem destruir item nem pedra.
## Valores PROVISORIOS de prototipo (data/professions.json).

const MAX_LEVEL := 50
const DESTINO_META := 25
const QUALITY_ORDER := ["simples", "boa", "excelente", "superior", "obra_prima"]

static var _data: Dictionary = {}

static func load_all() -> void:
	if not _data.is_empty():
		return
	var parsed: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/professions.json"))
	if parsed is Dictionary:
		_data = parsed

static func professions() -> Array:
	load_all()
	return _data.get("profissoes", [])

static func profession_by_id(id: String) -> Dictionary:
	for p in professions():
		if str(p["id"]) == id:
			return p
	return {}

static func recipes() -> Array:
	load_all()
	return _data.get("receitas", [])

static func recipe_by_id(id: String) -> Dictionary:
	for r in recipes():
		if str(r["id"]) == id:
			return r
	return {}

static func recipes_for(profession_id: String) -> Array:
	var out: Array = []
	for r in recipes():
		if str(r["profissao"]) == profession_id:
			out.append(r)
	return out

static func gather_info(node_type: String) -> Dictionary:
	load_all()
	return (_data.get("coleta", {}) as Dictionary).get(node_type, {})

## Migra saves antigos sem apagar progresso. Idempotente.
static func ensure_state(state: Dictionary) -> void:
	load_all()
	if not state.has("profissoes") or not (state["profissoes"] is Dictionary):
		state["profissoes"] = {}
	var profs: Dictionary = state["profissoes"]
	for p in professions():
		var id := str(p["id"])
		if not profs.has(id) or not (profs[id] is Dictionary):
			profs[id] = {"aprendida": false, "nivel": 1, "xp": 0}
		else:
			if not profs[id].has("aprendida"):
				profs[id]["aprendida"] = false
			if not profs[id].has("nivel"):
				profs[id]["nivel"] = 1
			if not profs[id].has("xp"):
				profs[id]["xp"] = 0
	state["profissoes"] = profs
	if not state.has("profissao_ativa"):
		state["profissao_ativa"] = ""
	if not state.has("destino_cacada") or not (state["destino_cacada"] is Dictionary):
		state["destino_cacada"] = {"contador": 0, "meta": DESTINO_META, "recompensas": 0}
	var destino: Dictionary = state["destino_cacada"]
	if not destino.has("contador"):
		destino["contador"] = 0
	if not destino.has("meta"):
		destino["meta"] = DESTINO_META
	if not destino.has("recompensas"):
		destino["recompensas"] = 0

static func is_learned(state: Dictionary, profession_id: String) -> bool:
	ensure_state(state)
	return bool(state["profissoes"].get(profession_id, {}).get("aprendida", false))

static func level_of(state: Dictionary, profession_id: String) -> int:
	ensure_state(state)
	return int(state["profissoes"].get(profession_id, {}).get("nivel", 1))

static func xp_of(state: Dictionary, profession_id: String) -> int:
	ensure_state(state)
	return int(state["profissoes"].get(profession_id, {}).get("xp", 0))

static func xp_for_next(level: int) -> int:
	if level >= MAX_LEVEL:
		return 0
	return 40 + (level - 1) * 35

static func learn(state: Dictionary, profession_id: String) -> Dictionary:
	ensure_state(state)
	var info := profession_by_id(profession_id)
	if info.is_empty():
		return {"ok": false, "mensagem": "Profissão desconhecida."}
	if is_learned(state, profession_id):
		return {"ok": false, "mensagem": "Você já é %s." % str(info["nome"])}
	state["profissoes"][profession_id]["aprendida"] = true
	if str(state.get("profissao_ativa", "")) == "":
		state["profissao_ativa"] = profession_id
	return {"ok": true, "mensagem": "%s %s aprendida! (independente da classe)" % [
		str(info["icone"]), str(info["nome"])]}

static func set_active(state: Dictionary, profession_id: String) -> Dictionary:
	ensure_state(state)
	if profession_id != "" and not is_learned(state, profession_id):
		return {"ok": false, "mensagem": "Aprenda a profissão primeiro."}
	state["profissao_ativa"] = profession_id
	if profession_id == "":
		return {"ok": true, "mensagem": "Nenhuma profissão ativa."}
	return {"ok": true, "mensagem": "Profissão ativa: %s." %
		str(profession_by_id(profession_id)["nome"])}

## XP pelo uso; retorna quantos niveis subiu.
static func gain_xp(state: Dictionary, profession_id: String, amount: int) -> int:
	ensure_state(state)
	if not is_learned(state, profession_id) or amount <= 0:
		return 0
	var entry: Dictionary = state["profissoes"][profession_id]
	entry["xp"] = int(entry["xp"]) + amount
	var levels := 0
	while int(entry["nivel"]) < MAX_LEVEL \
			and int(entry["xp"]) >= xp_for_next(int(entry["nivel"])):
		entry["xp"] = int(entry["xp"]) - xp_for_next(int(entry["nivel"]))
		entry["nivel"] = int(entry["nivel"]) + 1
		levels += 1
	return levels

# ---------------------------------------------------------- beneficios
static func merchant_buy_discount(state: Dictionary) -> float:
	if not is_learned(state, "comerciante"):
		return 0.0
	return minf(0.30, float(level_of(state, "comerciante")) * 0.01)

static func merchant_sell_bonus(state: Dictionary) -> float:
	if not is_learned(state, "comerciante"):
		return 0.0
	return minf(0.50, float(level_of(state, "comerciante")) * 0.015)

static func blacksmith_coin_discount(state: Dictionary) -> float:
	if not is_learned(state, "ferreiro"):
		return 0.0
	return minf(0.30, float(level_of(state, "ferreiro")) * 0.01)

static func blacksmith_chance_bonus(state: Dictionary) -> float:
	if not is_learned(state, "ferreiro"):
		return 0.0
	return minf(0.15, float(level_of(state, "ferreiro")) * 0.005)

## Custo de aprimoramento ja com o desconto do Ferreiro (para a UI).
static func enhance_cost_adjusted(state: Dictionary, inst: Dictionary) -> Dictionary:
	var cost := ItemSystem.enhance_cost(inst)
	cost["moedas"] = maxi(1, int(round(float(cost["moedas"])
		* (1.0 - blacksmith_coin_discount(state)))))
	cost["chance"] = clampf(float(cost["chance"])
		+ blacksmith_chance_bonus(state), 0.0, 1.0)
	return cost

# ------------------------------------------------------- destino cacada
static func destino(state: Dictionary) -> Dictionary:
	ensure_state(state)
	return state["destino_cacada"]

## True se o proximo evento (abate/fabricacao) sem raro atinge a meta.
static func destino_will_guarantee(state: Dictionary) -> bool:
	var d := destino(state)
	return int(d["contador"]) + 1 >= int(d["meta"])

## Registra um evento. Raro zera o contador. Retorna true se este evento
## foi a recompensa garantida do Destino (contador atingiu a meta).
static func destino_register(state: Dictionary, rare: bool) -> bool:
	var d := destino(state)
	if rare:
		var guaranteed := int(d["contador"]) + 1 >= int(d["meta"])
		if guaranteed:
			d["recompensas"] = int(d["recompensas"]) + 1
		d["contador"] = 0
		return guaranteed
	d["contador"] = int(d["contador"]) + 1
	if int(d["contador"]) >= int(d["meta"]):
		# Rede de seguranca: nunca passa da meta sem garantir.
		d["contador"] = int(d["meta"]) - 1
	return false

# ------------------------------------------------------------- coleta
## Coleta de um no (rocha/arvore/erva). Qualquer um coleta o basico;
## a profissao aprendida rende mais, da XP e libera o material extra.
## Retorna {ok, itens: [instancias], xp, niveis, mensagem}.
static func gather(state: Dictionary, node_type: String,
		rng: RandomNumberGenerator = null, bonus_extra := 0) -> Dictionary:
	ensure_state(state)
	var info := gather_info(node_type)
	if info.is_empty():
		return {"ok": false, "mensagem": "Nada para coletar aqui."}
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var profession_id := str(info["profissao"])
	var learned := is_learned(state, profession_id)
	# Cozinheiro tambem aproveita ervas/ingredientes.
	var cook_bonus := node_type.begins_with("erva") and is_learned(state, "cozinheiro")
	var level := level_of(state, profession_id) if learned else 1
	var bonus_qty := bonus_extra  # Olho do Minerador ativo (v0.9.0)
	if learned:
		bonus_qty += 1 + int(level / 6)
	# Resistencia Ancestral (anao, v0.9.0): mao firme na mineracao.
	if profession_id == "minerador":
		bonus_qty += int(RacialSystem.passive_totals(state).get("mineracao", 0.0))
	var items: Array = []
	for entry in info.get("base", []):
		var q: Array = entry.get("qtd", [1, 1])
		var qty := rng.randi_range(int(q[0]), int(q[1])) + bonus_qty
		if cook_bonus:
			qty += 1
		items.append(ItemSystem.make_instance(str(entry["id"]), "comum", qty, rng))
	var extra: Dictionary = info.get("extra", {})
	if not extra.is_empty():
		var chance := float(extra.get("chance_base", 0.0))
		if learned:
			chance += float(extra.get("chance_nivel", 0.0)) * float(level)
		if profession_id == "minerador":
			chance += 0.06 * float(
				RacialSystem.passive_totals(state).get("mineracao", 0.0))
		if rng.randf() < chance:
			items.append(ItemSystem.make_instance(str(extra["id"]), "comum", 1, rng))
	var xp := 0
	var levels := 0
	if learned:
		xp = int(info.get("xp", 10))
		levels = gain_xp(state, profession_id, xp)
	if cook_bonus:
		gain_xp(state, "cozinheiro", 6)
	var names: Array = []
	for inst in items:
		names.append("%s ×%d" % [
			str(ItemSystem.def_by_id(str(inst["id"])).get("nome", inst["id"])),
			int(inst["qtd"])])
	var msg := "%s %s: %s" % [str(info["icone"]), str(info["nome"]),
		", ".join(names)]
	if learned:
		msg += " (+%d XP %s)" % [xp, str(profession_by_id(profession_id)["nome"])]
		if levels > 0:
			msg += " — subiu para o nível %d!" % level_of(state, profession_id)
	else:
		msg += " — aprenda %s para render mais (⚒ Ofícios)." % \
			str(profession_by_id(profession_id)["nome"])
	return {"ok": true, "itens": items, "xp": xp, "niveis": levels,
		"profissao": profession_id, "mensagem": msg}

# --------------------------------------------------------- fabricacao
## Pesos de qualidade conforme o nivel da profissao (sempre produz).
static func quality_weights(level: int) -> Array:
	var l := clampf(float(level - 1), 0.0, 30.0)
	return [maxf(55.0 - l * 1.4, 8.0), 28.0 + l * 0.4, 12.0 + l * 0.55,
		4.0 + l * 0.32, 1.0 + l * 0.13]

static func roll_quality(level: int, rng: RandomNumberGenerator = null,
		forced_roll := -1.0) -> String:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var weights := quality_weights(level)
	var total := 0.0
	for w in weights:
		total += float(w)
	var roll := (forced_roll if forced_roll >= 0.0 else rng.randf()) * total
	var acc := 0.0
	for i in range(weights.size()):
		acc += float(weights[i])
		if roll < acc:
			return QUALITY_ORDER[i]
	return QUALITY_ORDER[QUALITY_ORDER.size() - 1]

static func can_craft(state: Dictionary, recipe_id: String) -> Dictionary:
	ensure_state(state)
	var recipe := recipe_by_id(recipe_id)
	if recipe.is_empty():
		return {"ok": false, "mensagem": "Receita desconhecida."}
	var profession_id := str(recipe["profissao"])
	if not is_learned(state, profession_id):
		return {"ok": false, "mensagem": "Aprenda %s primeiro." %
			str(profession_by_id(profession_id)["nome"])}
	if level_of(state, profession_id) < int(recipe.get("nivel_min", 1)):
		return {"ok": false, "mensagem": "Requer %s nível %d." % [
			str(profession_by_id(profession_id)["nome"]),
			int(recipe.get("nivel_min", 1))]}
	for mat_id in (recipe.get("materiais", {}) as Dictionary).keys():
		var need := int(recipe["materiais"][mat_id])
		if ItemSystem.material_count(state, str(mat_id)) < need:
			return {"ok": false, "mensagem": "Falta %s ×%d." % [
				str(ItemSystem.def_by_id(str(mat_id)).get("nome", mat_id)), need]}
	var result_def := ItemSystem.def_by_id(str(recipe["resultado"]))
	var stackable := str(result_def.get("tipo", "")) in ["material", "consumivel", "pedra"]
	if not stackable and (state.get("inventario", []) as Array).size() >= ItemSystem.CAPACITY:
		return {"ok": false, "mensagem": "Mochila cheia!"}
	return {"ok": true, "mensagem": ""}

## Fabrica: consome materiais, SEMPRE produz, qualidade afeta atributos
## (equipamento) ou forca/duracao do buff (comida/elixir). Superior ou
## Obra-prima conta como raro no Destino da Cacada; na meta, garante
## pelo menos Superior.
static func craft(state: Dictionary, recipe_id: String,
		rng: RandomNumberGenerator = null, forced_roll := -1.0) -> Dictionary:
	var check := can_craft(state, recipe_id)
	if not bool(check["ok"]):
		return check
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var recipe := recipe_by_id(recipe_id)
	var profession_id := str(recipe["profissao"])
	for mat_id in (recipe.get("materiais", {}) as Dictionary).keys():
		ItemSystem.consume_material(state, str(mat_id),
			int(recipe["materiais"][mat_id]))
	var quality := roll_quality(level_of(state, profession_id), rng, forced_roll)
	var guaranteed := false
	if destino_will_guarantee(state) \
			and QUALITY_ORDER.find(quality) < QUALITY_ORDER.find("superior"):
		quality = "superior"
		guaranteed = true
	var inst := ItemSystem.make_instance(str(recipe["resultado"]), "comum",
		int(recipe.get("qtd", 1)), rng)
	inst["qualidade"] = quality
	# Equipamento fabricado ganha atributos aleatorios conforme a qualidade.
	if str(ItemSystem.def_by_id(str(recipe["resultado"])).get("tipo", "")) == "equipamento" \
			and quality in ["excelente", "superior", "obra_prima"]:
		var rarity_for_bonus: String = {"excelente": "incomum", "superior": "raro",
			"obra_prima": "epico"}[quality]
		inst["bonus"] = ItemSystem._roll_bonus(rarity_for_bonus, rng)
	var added := ItemSystem.add_item(state, inst)
	var rare := quality in ["superior", "obra_prima"]
	var destino_hit := destino_register(state, rare)
	var levels := gain_xp(state, profession_id, int(recipe.get("xp", 10)))
	var result_name := str(ItemSystem.def_by_id(str(recipe["resultado"])).get(
		"nome", recipe["resultado"]))
	var msg := "⚒ Fabricou %s (%s)!" % [result_name, ItemSystem.quality_name(quality)]
	if guaranteed or destino_hit:
		msg += " 🎯 Destino da Caçada garantiu a qualidade!"
	if levels > 0:
		msg += " %s subiu para o nível %d!" % [
			str(profession_by_id(profession_id)["nome"]),
			level_of(state, profession_id)]
	if not added:
		msg += " (mochila cheia — item perdido, libere espaço!)"
	return {"ok": true, "item": inst, "qualidade": quality,
		"garantido": guaranteed or destino_hit, "niveis": levels,
		"mensagem": msg}

# ------------------------------------------------- pedras / encaixes
static func socket_stone(state: Dictionary, equip_uid: String,
		stone_id: String) -> Dictionary:
	ensure_state(state)
	var inst := ItemSystem.find_instance(state, equip_uid)
	if inst.is_empty():
		return {"ok": false, "mensagem": "Equipamento não encontrado."}
	var stone_def := ItemSystem.def_by_id(stone_id)
	if str(stone_def.get("tipo", "")) != "pedra":
		return {"ok": false, "mensagem": "Isso não é uma pedra mágica."}
	var slots := ItemSystem.socket_slots(inst)
	if slots <= 0:
		return {"ok": false, "mensagem": "Este item não tem encaixes."}
	if not inst.has("encaixes"):
		inst["encaixes"] = []
	if (inst["encaixes"] as Array).size() >= slots:
		return {"ok": false, "mensagem": "Encaixes cheios (%d/%d)." % [slots, slots]}
	if ItemSystem.material_count(state, stone_id) < 1:
		return {"ok": false, "mensagem": "Você não tem %s." % str(stone_def["nome"])}
	ItemSystem.consume_material(state, stone_id, 1)
	(inst["encaixes"] as Array).append(stone_id)
	return {"ok": true, "mensagem": "%s encaixada em %s! Encantamento de %s ativo." % [
		str(stone_def["nome"]), ItemSystem.display_name(inst),
		str(stone_def.get("elemento", ""))]}

## Remove a pedra sem destruir item nem pedra: ela volta a mochila.
static func remove_stone(state: Dictionary, equip_uid: String,
		index: int) -> Dictionary:
	ensure_state(state)
	var inst := ItemSystem.find_instance(state, equip_uid)
	if inst.is_empty():
		return {"ok": false, "mensagem": "Equipamento não encontrado."}
	var sockets: Array = inst.get("encaixes", [])
	if index < 0 or index >= sockets.size():
		return {"ok": false, "mensagem": "Encaixe vazio."}
	var stone_id := str(sockets[index])
	sockets.remove_at(index)
	inst["encaixes"] = sockets
	ItemSystem.add_item(state, ItemSystem.make_instance(stone_id, "comum", 1))
	return {"ok": true, "mensagem": "%s removida e guardada na mochila (nada foi destruído)." %
		str(ItemSystem.def_by_id(stone_id).get("nome", stone_id))}
