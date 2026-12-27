class_name VillageUI
extends PanelContainer
## Vila v0.6.0: diario de missoes, loja da Lina (comprar/vender),
## ferreiro Breno (aprimoramento +20 protegido) e viagem rapida entre
## pontos descobertos. Bonito/organizado, adaptado ao celular.

const NAVY := Color(0.0431, 0.1137, 0.1804)
const PANEL := Color(0.0627, 0.1647, 0.2471)
const TEAL_DARK := Color(0.0549, 0.4549, 0.5647)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const GOLD_LIGHT := Color(0.9647, 0.8510, 0.5412)
const CREAM := Color(1.0, 0.9647, 0.8784)
const GREEN := Color(0.35, 0.95, 0.55)

var game: Node = null
var mode := "missoes"
var title_label: Label
var header_label: Label
var list_box: VBoxContainer
var tab_buttons: Dictionary = {}

const SHOP_STOCK := [
	{"id": "pocao_hp", "preco": 25}, {"id": "pocao_mp", "preco": 25},
	{"id": "erva_curativa", "preco": 12}, {"id": "fragmento_pedra", "preco": 18},
	{"id": "gelatina_slime", "preco": 10}, {"id": "anel_vigor", "preco": 160},
	{"id": "capa_cerejeira", "preco": 140}, {"id": "cinto_aventureiro", "preco": 130},
	{"id": "colar_lumen", "preco": 220}, {"id": "anel_precisao", "preco": 240},
	{"id": "cristal_drakmor", "preco": 90}, {"id": "minerio_drakmor", "preco": 70},
	{"id": "manto_drakmor", "preco": 650}, {"id": "elmo_drakmor", "preco": 520},
	{"id": "antidoto_pantano", "preco": 45}, {"id": "lotus_negra", "preco": 120},
	{"id": "cogumelo_luminoso", "preco": 60}, {"id": "manto_pantano", "preco": 900},
	{"id": "elmo_pantano", "preco": 720},
	{"id": "cristal_brasa", "preco": 140}, {"id": "obsidiana", "preco": 90},
	{"id": "erva_cinza", "preco": 70}, {"id": "cha_cinzas", "preco": 55},
	{"id": "manto_ignis", "preco": 1150}, {"id": "elmo_ignis", "preco": 920},
	{"id": "cristal_celeste", "preco": 170}, {"id": "erva_celeste", "preco": 85},
	{"id": "cha_celeste", "preco": 65},
	{"id": "manto_celeste", "preco": 1400}, {"id": "elmo_celeste", "preco": 1120},
	{"id": "cristal_espectral", "preco": 200}, {"id": "erva_memorial", "preco": 100},
	{"id": "cha_memorial", "preco": 75},
	{"id": "manto_reino", "preco": 1650}, {"id": "elmo_reino", "preco": 1320},
	{"id": "cristal_violeta", "preco": 235}, {"id": "erva_umbral", "preco": 118},
	{"id": "cha_umbral", "preco": 88},
	{"id": "manto_abissal", "preco": 1950}, {"id": "elmo_abissal", "preco": 1560},
	{"id": "cristal_aurora", "preco": 270}, {"id": "erva_amanhecer", "preco": 135},
	{"id": "cha_amanhecer", "preco": 100},
	{"id": "manto_trono", "preco": 2250}, {"id": "elmo_trono", "preco": 1800},
]

func _alpha(c: Color, a: float) -> Color:
	var r := c
	r.a = a
	return r

func _style(bg: Color, border: Color, radius := 14, border_w := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0.01, 0.04, 0.09, 0.42)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 3)
	s.anti_aliasing = true
	return s

func _label(text: String, size: int, color := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

func _button(text: String, min_size: Vector2, bg := TEAL_DARK, font_size := 20) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", CREAM)
	b.add_theme_color_override("font_disabled_color", _alpha(CREAM, 0.45))
	b.add_theme_stylebox_override("normal", _style(_alpha(bg, 0.92), _alpha(GOLD, 0.75), 12))
	b.add_theme_stylebox_override("hover", _style(_alpha(bg.lightened(0.14), 0.96), GOLD_LIGHT, 12))
	b.add_theme_stylebox_override("pressed", _style(_alpha(bg.darkened(0.2), 1.0), GOLD_LIGHT, 12))
	b.add_theme_stylebox_override("disabled", _style(_alpha(PANEL, 0.55), _alpha(GOLD, 0.3), 12))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func build(p_game: Node) -> void:
	game = p_game
	visible = false
	set_anchors_preset(Control.PRESET_CENTER)
	var panel_style := _style(_alpha(PANEL, 0.97), GOLD, 20, 2)
	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 18
	panel_style.content_margin_bottom = 18
	add_theme_stylebox_override("panel", panel_style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var title_row := HBoxContainer.new()
	box.add_child(title_row)
	title_label = _label("📜 Missões", 32, GOLD_LIGHT)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_label)
	var close := _button("✕ Fechar", Vector2(130, 48), Color.html("#7C2D12"), 20)
	close.pressed.connect(func() -> void: game.toggle_village(false))
	title_row.add_child(close)
	header_label = _label("", 21, GOLD_LIGHT)
	header_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(header_label)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	box.add_child(tabs)
	for spec in [["missoes", "📜 Missões"], ["loja", "🪙 Loja"],
			["ferreiro", "🔨 Ferreiro"], ["viagem", "🧭 Viagem"]]:
		var b := _button(str(spec[1]), Vector2(0, 52), TEAL_DARK, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured := str(spec[0])
		b.pressed.connect(func() -> void:
			mode = captured
			refresh())
		tabs.add_child(b)
		tab_buttons[captured] = b
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 380)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(list_box)
	_apply_size()

func _apply_size() -> void:
	var visible_size := get_viewport().get_visible_rect().size
	var w := minf(880.0, visible_size.x - 32.0)
	var h := minf(680.0, visible_size.y - 32.0)
	offset_left = -w / 2.0
	offset_right = w / 2.0
	offset_top = -h / 2.0
	offset_bottom = h / 2.0

func _state() -> Dictionary:
	return game.player.state

func refresh() -> void:
	if game == null or game.player == null:
		return
	_apply_size()
	for key in tab_buttons.keys():
		(tab_buttons[key] as Button).modulate = \
			Color(1.25, 1.15, 0.85) if key == mode else Color.WHITE
	for child in list_box.get_children():
		child.queue_free()
	match mode:
		"missoes": _refresh_quests()
		"loja": _refresh_shop()
		"ferreiro": _refresh_forge()
		"viagem": _refresh_travel()

func _row(icon: String, title: String, desc: String,
		action_text := "", action: Callable = Callable(),
		enabled := true, highlight := false) -> void:
	var row_panel := PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel",
		_style(_alpha(NAVY, 0.85), GOLD if highlight else _alpha(GOLD, 0.35), 14, 2))
	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	row_panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	var icon_label := _label(icon, 34)
	icon_label.custom_minimum_size = Vector2(52, 0)
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(icon_label)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	texts.add_child(_label(title, 22, GREEN if highlight else CREAM))
	var desc_label := _label(desc, 18)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(desc_label)
	if action_text != "":
		var b := _button(action_text, Vector2(150, 52), Color.html("#15803D"), 20)
		b.disabled = not enabled
		if action.is_valid():
			b.pressed.connect(action)
		row.add_child(b)
	list_box.add_child(row_panel)

func _reward_text(quest: Dictionary) -> String:
	var r: Dictionary = quest.get("recompensa", {})
	var parts: Array = []
	if int(r.get("xp", 0)) > 0:
		parts.append("%d XP" % int(r["xp"]))
	if int(r.get("moedas", 0)) > 0:
		parts.append("%d moedas" % int(r["moedas"]))
	if r.has("item"):
		parts.append(str(ItemSystem.def_by_id(str(r["item"])).get("nome", r["item"])))
	if int(r.get("pocao_hp", 0)) > 0:
		parts.append("%d poção(ões) HP" % int(r["pocao_hp"]))
	if int(r.get("pocao_mp", 0)) > 0:
		parts.append("%d poção(ões) MP" % int(r["pocao_mp"]))
	return "Recompensa: " + ", ".join(parts)

func _refresh_quests() -> void:
	title_label.text = "📜 Missões — " + game.floor_name(int(game.current_floor))
	var state := _state()
	var done_main := 0
	for quest in QuestSystem.main_chain_all():
		if QuestSystem.is_done(state, str(quest["id"])):
			done_main += 1
	header_label.text = "Principal: %d/%d concluídas · toque em Aceitar nas secundárias" % [
		done_main, QuestSystem.main_chain_all().size()]
	var current := QuestSystem.current_main_id(state)
	for quest in QuestSystem.main_chain_all():
		var qid := str(quest["id"])
		var status := "✓ concluída" if QuestSystem.is_done(state, qid) \
			else ("▶ atual" if qid == current else "🔒 depois")
		var p := QuestSystem.progress(state, qid)
		_row("◆", "%s — %s (%s)" % [str(quest["nome"]), status, str(p[2])],
			"%s\n%s" % [str(quest["descricao"]), _reward_text(quest)],
			"", Callable(), true, qid == current)
	var side_title := _label("Missões secundárias", 24, GOLD_LIGHT)
	list_box.add_child(side_title)
	for quest in QuestSystem.side_quests():
		var qid := str(quest["id"])
		var p := QuestSystem.progress(state, qid)
		if QuestSystem.is_done(state, qid):
			_row("✓", "%s — concluída" % str(quest["nome"]),
				str(quest["descricao"]), "", Callable(), true, true)
		elif QuestSystem.is_active(state, qid):
			_row("▶", "%s (%s)" % [str(quest["nome"]), str(p[2])],
				"%s\n%s" % [str(quest["descricao"]), _reward_text(quest)])
		else:
			var captured := qid
			_row("☆", str(quest["nome"]),
				"%s\n%s" % [str(quest["descricao"]), _reward_text(quest)],
				"Aceitar", func() -> void:
					game.accept_quest(captured)
					refresh())

func _refresh_shop() -> void:
	title_label.text = "🪙 Loja da Lina"
	var state := _state()
	var discount := ProfessionSystem.merchant_buy_discount(state)
	header_label.text = "Moedas: %d · Poções HP: %d · Poções MP: %d%s" % [
		int(state["moedas"]), int(state.get("pocoes_hp", 0)),
		int(state.get("pocoes_mp", 0)),
		" · Comerciante: −%d%% na compra, +%d%% na venda" % [
			int(round(discount * 100.0)),
			int(round(ProfessionSystem.merchant_sell_bonus(state) * 100.0))]
		if discount > 0.0 else ""]
	var buy_title := _label("Comprar", 24, GOLD_LIGHT)
	list_box.add_child(buy_title)
	for entry in SHOP_STOCK:
		var def := ItemSystem.def_by_id(str(entry["id"]))
		var base_price: int = int(entry["preco"])
		var price: int = maxi(1, int(round(float(base_price)
			* (1.0 - ProfessionSystem.merchant_buy_discount(state)))))
		var item_id := str(entry["id"])
		_row(str(def.get("icone", "◆")),
			"%s — %d moedas" % [str(def.get("nome", item_id)), price],
			str(def.get("descricao", "Item útil para a aventura.")),
			"Comprar", func() -> void:
				game.shop_buy(item_id, base_price)
				refresh(),
			int(state["moedas"]) >= price)
	var sell_title := _label("Vender da mochila", 24, GOLD_LIGHT)
	list_box.add_child(sell_title)
	var sold_any := false
	for inst in state.get("inventario", []):
		var def := ItemSystem.def_by_id(str(inst["id"]))
		if str(def.get("tipo", "")) == "consumivel":
			continue
		sold_any = true
		var price: int = game.sell_price(inst)
		var uid := str(inst["uid"])
		_row(str(def.get("icone", "◆")),
			"%s ×%d — vende por %d" % [ItemSystem.display_name(inst),
				int(inst.get("qtd", 1)), price],
			"%s · %s" % [str(ItemSystem.rarity_info(str(inst.get("raridade", "comum")))["nome"]),
				str(def.get("tipo", "")).capitalize()],
			"Vender", func() -> void:
				game.shop_sell(uid)
				refresh())
	if not sold_any:
		list_box.add_child(_label("Nada para vender ainda — derrote monstros e volte!", 19))

func _refresh_forge() -> void:
	title_label.text = "🔨 Ferreiro Breno"
	var state := _state()
	header_label.text = "Moedas: %d · Aprimorar até +20; falha nunca destrói nem reduz o item.%s" % [
		int(state["moedas"]),
		" Ferreiro: −%d%% moedas, +%d%% chance." % [
			int(round(ProfessionSystem.blacksmith_coin_discount(state) * 100.0)),
			int(round(ProfessionSystem.blacksmith_chance_bonus(state) * 100.0))]
		if ProfessionSystem.is_learned(state, "ferreiro") else ""]
	var items: Array = []
	for slot in (state.get("equipamentos", {}) as Dictionary).keys():
		items.append(state["equipamentos"][slot])
	for inst in state.get("inventario", []):
		if str(ItemSystem.def_by_id(str(inst["id"])).get("tipo", "")) == "equipamento":
			items.append(inst)
	if items.is_empty():
		list_box.add_child(_label("Nenhum equipamento para aprimorar.", 19))
		return
	for inst in items:
		var def := ItemSystem.def_by_id(str(inst["id"]))
		var enh := int(inst.get("aprimoramento", 0))
		var uid := str(inst["uid"])
		if enh >= ItemSystem.MAX_ENHANCE:
			_row(str(def.get("icone", "◆")), ItemSystem.display_name(inst),
				"Aprimoramento máximo (+20).", "", Callable(), true, true)
		else:
			var cost := ProfessionSystem.enhance_cost_adjusted(state, inst)
			var mat_name := str(ItemSystem.def_by_id(str(cost["material"]))["nome"])
			var have := ItemSystem.material_count(state, str(cost["material"]))
			_row(str(def.get("icone", "◆")),
				"%s → +%d" % [ItemSystem.display_name(inst), enh + 1],
				"Chance %d%% · custo: %s ×%d (você tem %d) + %d moedas" % [
					int(round(float(cost["chance"]) * 100.0)), mat_name,
					int(cost["qtd"]), have, int(cost["moedas"])],
				"Aprimorar", func() -> void:
					game.enhance_item(uid)
					refresh())

func _refresh_travel() -> void:
	title_label.text = "🧭 Viagem rápida"
	header_label.text = "Pontos descobertos do Vale do Despertar (descubra andando até eles)."
	for point in game.travel_points():
		var discovered := bool(point["descoberto"])
		var point_id := str(point["id"])
		_row(str(point["icone"]), str(point["nome"]),
			str(point["descricao"]) if discovered else "Ainda não descoberto — explore o Vale!",
			"Viajar" if discovered else "🔒",
			func() -> void:
				game.fast_travel(point_id),
			discovered, discovered)
