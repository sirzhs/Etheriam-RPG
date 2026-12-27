class_name InventoryUI
extends PanelContainer
## Mochila + equipamentos (Doc 05, v0.4.0): grade organizada por abas,
## espacos equipados ao redor do retrato, detalhe com comparacao e
## aprimoramento. Bonito/organizado, adaptado a tela do celular.

const NAVY := Color(0.0431, 0.1137, 0.1804)
const PANEL := Color(0.0627, 0.1647, 0.2471)
const TEAL := Color(0.0784, 0.7216, 0.6510)
const TEAL_DARK := Color(0.0549, 0.4549, 0.5647)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const GOLD_LIGHT := Color(0.9647, 0.8510, 0.5412)
const CREAM := Color(1.0, 0.9647, 0.8784)
const GREEN := Color(0.35, 0.95, 0.55)
const RED := Color(1.0, 0.5, 0.45)

var game: Node = null
var filter := "equipamento"
var selected_uid := ""
var coins_label: Label
var capacity_label: Label
var portrait_rect: TextureRect
var char_label: Label
var slots_grid: GridContainer
var totals_label: Label
var set_label: Label
var items_grid: GridContainer
var items_title: Label
var detail_title: Label
var detail_body: Label
var action_button: Button
var enhance_button: Button
var enhance_info: Label
var tab_buttons: Dictionary = {}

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
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", _alpha(CREAM, 0.45))
	b.add_theme_stylebox_override("normal", _style(_alpha(bg, 0.92), _alpha(GOLD, 0.75)))
	b.add_theme_stylebox_override("hover", _style(_alpha(bg.lightened(0.14), 0.96), GOLD_LIGHT))
	b.add_theme_stylebox_override("pressed", _style(_alpha(bg.darkened(0.18), 1.0), GOLD_LIGHT))
	b.add_theme_stylebox_override("disabled", _style(_alpha(PANEL, 0.55), _alpha(GOLD, 0.3)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func build(p_game: Node) -> void:
	game = p_game
	visible = false
	set_anchors_preset(Control.PRESET_CENTER)
	var s := _style(_alpha(PANEL, 0.97), GOLD, 22, 2)
	s.content_margin_left = 22; s.content_margin_right = 22
	s.content_margin_top = 16; s.content_margin_bottom = 16
	add_theme_stylebox_override("panel", s)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	add_child(box)
	# Cabecalho
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	box.add_child(header)
	var title := _label("🎒 Mochila e Equipamentos", 32, GOLD_LIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	coins_label = _label("", 24, GOLD_LIGHT)
	header.add_child(coins_label)
	capacity_label = _label("", 20)
	header.add_child(capacity_label)
	var close := _button("✕ Fechar", Vector2(132, 44), Color.html("#7C2D12"), 20)
	close.pressed.connect(func() -> void: game.toggle_inventory(false))
	header.add_child(close)
	# Abas + ordenar
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	box.add_child(tabs)
	for spec in [["equipamento", "⚔ Equipamentos"], ["material", "🌿 Materiais"],
			["consumivel", "♥ Consumíveis"], ["pedra", "💎 Pedras"]]:
		var key: String = spec[0]
		var b := _button(str(spec[1]), Vector2(196, 44), TEAL_DARK, 20)
		b.toggle_mode = true
		b.pressed.connect(func() -> void:
			filter = key
			refresh())
		tabs.add_child(b)
		tab_buttons[key] = b
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tabs.add_child(spacer)
	var sort_btn := _button("⇅ Ordenar", Vector2(170, 44), PANEL, 20)
	sort_btn.pressed.connect(func() -> void:
		ItemSystem.sort_inventory(game.player.state)
		refresh())
	tabs.add_child(sort_btn)
	# Corpo: equipados | mochila | detalhe
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)
	body.add_child(_build_left())
	body.add_child(_vsep())
	body.add_child(_build_center())
	body.add_child(_vsep())
	body.add_child(_build_right())
	get_tree().root.size_changed.connect(_apply_size)
	_apply_size()

func _vsep() -> VSeparator:
	var v := VSeparator.new()
	v.add_theme_stylebox_override("separator", _style(_alpha(GOLD, 0.35), _alpha(GOLD, 0.35), 1, 1))
	return v

func _build_left() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(300, 0)
	col.add_theme_constant_override("separation", 7)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	portrait_rect = TextureRect.new()
	portrait_rect.custom_minimum_size = Vector2(76, 76)
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(portrait_rect)
	char_label = _label("", 21)
	char_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	char_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(char_label)
	slots_grid = GridContainer.new()
	slots_grid.columns = 2
	slots_grid.add_theme_constant_override("h_separation", 7)
	slots_grid.add_theme_constant_override("v_separation", 7)
	col.add_child(slots_grid)
	totals_label = _label("", 16)
	totals_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(totals_label)
	set_label = _label("", 15, GOLD_LIGHT)
	set_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(set_label)
	return col

func _build_center() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(428, 0)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	items_title = _label("Mochila", 23, GOLD_LIGHT)
	col.add_child(items_title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	items_grid = GridContainer.new()
	items_grid.columns = 5
	items_grid.add_theme_constant_override("h_separation", 8)
	items_grid.add_theme_constant_override("v_separation", 8)
	items_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(items_grid)
	var hint := _label("Toque em um item para ver detalhes,\nequipar, usar ou aprimorar.", 17, _alpha(CREAM, 0.8))
	col.add_child(hint)
	return col

func _build_right() -> VBoxContainer:
	var col := VBoxContainer.new()
	col.custom_minimum_size = Vector2(302, 0)
	col.add_theme_constant_override("separation", 9)
	detail_title = _label("Detalhes", 25, GOLD_LIGHT)
	detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(detail_title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	detail_body = _label("", 19)
	detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_body.custom_minimum_size = Vector2(286, 0)
	scroll.add_child(detail_body)
	action_button = _button("Equipar", Vector2(0, 48), Color.html("#15803D"), 22)
	action_button.pressed.connect(_on_action)
	col.add_child(action_button)
	enhance_info = _label("", 17, _alpha(CREAM, 0.9))
	enhance_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(enhance_info)
	enhance_button = _button("✦ Aprimorar", Vector2(0, 48), Color.html("#B45309"), 22)
	enhance_button.pressed.connect(_on_enhance)
	col.add_child(enhance_button)
	return col

func _apply_size() -> void:
	var visible_size := get_viewport().get_visible_rect().size
	var w := minf(1140.0, visible_size.x - 28.0)
	var h := minf(668.0, visible_size.y - 24.0)
	offset_left = -w / 2.0
	offset_right = w / 2.0
	offset_top = -h / 2.0
	offset_bottom = h / 2.0

func _state() -> Dictionary:
	return game.player.state

func _filtered_items() -> Array:
	var out: Array = []
	if filter == "consumivel":
		for spec in [["pocao_hp", "pocoes_hp"], ["pocao_mp", "pocoes_mp"]]:
			var qty := int(_state().get(spec[1], 0))
			if qty > 0:
				out.append({"uid": "consumivel_" + str(spec[0]), "id": spec[0],
					"qtd": qty, "raridade": "comum", "bonus": {}, "aprimoramento": 0})
		# Comidas/elixires fabricados (v0.8.0) vivem na mochila.
		for inst in _state().get("inventario", []):
			if str(ItemSystem.def_by_id(str(inst.get("id", ""))).get("tipo", "")) == "consumivel":
				out.append(inst)
		return out
	for inst in _state().get("inventario", []):
		var def := ItemSystem.def_by_id(str(inst.get("id", "")))
		if str(def.get("tipo", "")) == filter:
			out.append(inst)
	return out

func _selected() -> Dictionary:
	if selected_uid.begins_with("consumivel_"):
		for inst in _filtered_items():
			if str(inst["uid"]) == selected_uid:
				return inst
		return {}
	return ItemSystem.find_instance(_state(), selected_uid)

func refresh() -> void:
	if game == null or game.player == null:
		return
	_apply_size()
	for key in tab_buttons.keys():
		(tab_buttons[key] as Button).button_pressed = key == filter
	coins_label.text = "◉ %d moedas" % int(_state().get("moedas", 0))
	capacity_label.text = "%d/%d" % [(_state().get("inventario", []) as Array).size(), ItemSystem.CAPACITY]
	portrait_rect.texture = ArtAssets.portrait(str(_state().get("raca", "humano")))
	var race_name := str(GameData.race_by_id(str(_state().get("raca", "humano")))["nome"])
	char_label.text = "%s\n%s %s · Nv. %d" % [str(_state()["nome"]), race_name,
		str(game.player.class_data["nome"]), int(_state()["level"])]
	_refresh_slots()
	_refresh_totals()
	_refresh_items()
	_refresh_detail()

func _refresh_slots() -> void:
	for child in slots_grid.get_children():
		child.queue_free()
	var equip: Dictionary = _state().get("equipamentos", {})
	for slot in ItemSystem.slots():
		var slot_id := str(slot["id"])
		var inst: Dictionary = equip.get(slot_id, {})
		var text := "%s %s" % [str(slot["icone"]), str(slot["nome"])]
		var rarity := "comum"
		if not inst.is_empty():
			text = "%s %s" % [str(ItemSystem.def_by_id(str(inst["id"])).get("icone", "◆")),
				ItemSystem.display_name(inst)]
			rarity = str(inst.get("raridade", "comum"))
		var b := _button(text, Vector2(146, 35), PANEL, 13)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		var border := ItemSystem.rarity_color(rarity) if not inst.is_empty() else _alpha(GOLD, 0.35)
		b.add_theme_stylebox_override("normal",
			_style(_alpha(TEAL_DARK if not inst.is_empty() else NAVY, 0.9), border, 12,
				3 if not inst.is_empty() and str(inst.get("uid", "")) == selected_uid else 2))
		if inst.is_empty():
			b.modulate = Color(1, 1, 1, 0.55)
			b.disabled = true
		else:
			var uid := str(inst["uid"])
			b.pressed.connect(func() -> void:
				selected_uid = uid
				refresh())
		slots_grid.add_child(b)

func _fmt_stat(key: String, value: float) -> String:
	if key == "critico":
		return "%.1f%%" % (value * 100.0)
	return str(int(round(value)))

func _refresh_totals() -> void:
	var t := ItemSystem.equipment_totals(_state())
	var text := "Equipamentos: Dano +%s · Defesa +%s\nHP +%s · MP +%s · Vigor +%s · Crítico +%s" % [
		_fmt_stat("dano", t["dano"]), _fmt_stat("defesa", t["defesa"]),
		_fmt_stat("hp", t["hp"]), _fmt_stat("mp", t["mp"]),
		_fmt_stat("vigor", t["vigor"]), _fmt_stat("critico", t["critico"])]
	# Status final de combate com as formulas v0.4.1.
	if game and game.player:
		var pl: Node = game.player
		var b: Dictionary = pl.attack_breakdown()
		var defs: Dictionary = pl.defenses()
		text += "\n⚔ Dano final: %d–%d · Crítico %.0f%% ×%.2f\n🛡 Redução: física −%.0f%% · mágica −%.0f%%" % [
			int(round(float(b["minimo"]))), int(round(float(b["maximo"]))),
			pl.crit_chance() * 100.0, pl.crit_multiplier(),
			float(defs["reducao_fisica"]) * 100.0,
			float(defs["reducao_magica"]) * 100.0]
	totals_label.text = text
	var lines: Array = []
	for info in ItemSystem.set_bonus_lines(_state()):
		lines.append("%s (%d/6)" % [str(info["nome"]), int(info["pecas"])])
		for threshold in ["2", "4", "6"]:
			var active := int(info["pecas"]) >= int(threshold)
			lines.append("%s %s peças: %s" % ["✓" if active else "○", threshold,
				str(info["bonus"].get(threshold, {}).get("descricao", ""))])
	set_label.text = "\n".join(lines)

func _refresh_items() -> void:
	for child in items_grid.get_children():
		child.queue_free()
	var titles := {"equipamento": "⚔ Equipamentos na mochila",
		"material": "🌿 Materiais", "consumivel": "♥ Consumíveis e comidas",
		"pedra": "💎 Pedras mágicas (encaixe em ⚒ Ofícios)"}
	items_title.text = str(titles.get(filter, "Mochila"))
	var items := _filtered_items()
	if items.is_empty():
		var empty := _label("Nada aqui ainda.\nDerrote monstros para conseguir itens!", 19)
		empty.custom_minimum_size = Vector2(400, 90)
		items_grid.add_child(empty)
		return
	for inst in items:
		var def := ItemSystem.def_by_id(str(inst["id"]))
		var rarity := str(inst.get("raridade", "comum"))
		var b := _button(str(def.get("icone", "◆")), Vector2(78, 78), PANEL, 34)
		b.tooltip_text = ItemSystem.display_name(inst)
		b.add_theme_stylebox_override("normal",
			_style(_alpha(PANEL, 0.95), ItemSystem.rarity_color(rarity), 14,
				4 if str(inst.get("uid", "")) == selected_uid else 2))
		if str(inst.get("uid", "")) == selected_uid:
			b.add_theme_stylebox_override("normal",
				_style(_alpha(TEAL_DARK, 0.96), GOLD_LIGHT, 14, 4))
		var qty := int(inst.get("qtd", 1))
		if qty > 1:
			var badge := _label("×%d" % qty, 16, GOLD_LIGHT)
			badge.position = Vector2(42, 52)
			b.add_child(badge)
		var enh := int(inst.get("aprimoramento", 0))
		if enh > 0:
			var badge := _label("+%d" % enh, 16, GOLD_LIGHT)
			badge.position = Vector2(4, 2)
			b.add_child(badge)
		var uid := str(inst["uid"])
		b.pressed.connect(func() -> void:
			selected_uid = uid
			refresh())
		items_grid.add_child(b)

func _stat_lines(inst: Dictionary) -> Array:
	var lines: Array = []
	var stats := ItemSystem.item_stats(inst)
	for key in ItemSystem.STAT_KEYS:
		if stats.has(key) and absf(float(stats[key])) > 0.001:
			lines.append("%s +%s" % [str(ItemSystem.STAT_NAMES[key]), _fmt_stat(key, float(stats[key]))])
	return lines

func _refresh_detail() -> void:
	var inst := _selected()
	if inst.is_empty():
		detail_title.text = "Detalhes"
		detail_body.text = "Selecione um item da mochila ou um equipamento vestido."
		action_button.disabled = true
		action_button.text = "Equipar"
		enhance_button.disabled = true
		enhance_info.text = ""
		return
	var def := ItemSystem.def_by_id(str(inst["id"]))
	var rarity := str(inst.get("raridade", "comum"))
	detail_title.text = ItemSystem.display_name(inst)
	detail_title.add_theme_color_override("font_color", ItemSystem.rarity_color(rarity))
	var lines: Array = []
	lines.append("%s · %s" % [str(ItemSystem.rarity_info(rarity)["nome"]),
		ItemSystem.slot_name(str(def["espaco"])) if def.has("espaco") else str(def.get("tipo", "")).capitalize()])
	if def.has("conjunto"):
		lines.append("Parte do Conjunto do Vale")
	if str(def.get("tipo", "")) == "equipamento":
		var req := ItemSystem.requirement_level(inst)
		var pl_level := int(_state().get("level", 1))
		if pl_level >= req:
			lines.append("Requer nível %d ✓" % req)
		else:
			lines.append("Requer nível %d — rende %d%% até lá" % [req,
				int(round(ItemSystem.requirement_factor(inst, pl_level) * 100.0))])
	if def.has("descricao"):
		lines.append(str(def["descricao"]))
	var quality := str(inst.get("qualidade", ""))
	if quality != "":
		lines.append("Qualidade: %s (atributos ×%.2f)" % [
			ItemSystem.quality_name(quality), ItemSystem.quality_mult(quality)])
	if str(def.get("tipo", "")) == "equipamento":
		var sockets: Array = inst.get("encaixes", [])
		var slots := ItemSystem.socket_slots(inst)
		var socket_names: Array = []
		for stone_id in sockets:
			socket_names.append(str(ItemSystem.def_by_id(str(stone_id)).get("nome", stone_id)))
		lines.append("Encaixes: %d/%d%s" % [sockets.size(), slots,
			" — " + ", ".join(socket_names) if not socket_names.is_empty() else " (vazios)"])
		var element := ItemSystem.element_of(inst)
		if element != "":
			lines.append("Encantamento: %s (+dano elemental na arma)" % element.capitalize())
	var stats := _stat_lines(inst)
	if not stats.is_empty():
		lines.append("")
		lines.append_array(stats)
	# Comparacao com o equipado no mesmo espaco.
	if str(def.get("tipo", "")) == "equipamento" and not ItemSystem.is_equipped(_state(), selected_uid):
		var current: Dictionary = (_state().get("equipamentos", {}) as Dictionary).get(str(def["espaco"]), {})
		lines.append("")
		if current.is_empty():
			lines.append("Espaço livre — equipar só soma.")
		else:
			lines.append("Comparado a %s:" % ItemSystem.display_name(current))
			var mine := ItemSystem.item_stats(inst)
			var theirs := ItemSystem.item_stats(current)
			for key in ItemSystem.STAT_KEYS:
				var diff := float(mine.get(key, 0.0)) - float(theirs.get(key, 0.0))
				if absf(diff) > 0.001:
					lines.append("%s %s%s" % ["▲" if diff > 0 else "▼",
						str(ItemSystem.STAT_NAMES[key]),
						("+" if diff > 0 else "") + _fmt_stat(key, diff)])
	detail_body.text = "\n".join(lines)
	# Acao principal
	action_button.disabled = false
	if str(def.get("tipo", "")) == "consumivel":
		action_button.text = "♥ Usar"
	elif ItemSystem.is_equipped(_state(), selected_uid):
		action_button.text = "Guardar na mochila"
	elif str(def.get("tipo", "")) == "equipamento":
		action_button.text = "⚔ Equipar"
	elif str(def.get("tipo", "")) == "pedra":
		action_button.text = "💎 Encaixar em ⚒ Ofícios"
		action_button.disabled = true
	else:
		action_button.text = "Material de coleta/fabricação"
		action_button.disabled = true
	# Aprimoramento
	if str(def.get("tipo", "")) == "equipamento":
		var enh := int(inst.get("aprimoramento", 0))
		if enh >= ItemSystem.MAX_ENHANCE:
			enhance_info.text = "Aprimoramento máximo (+20)."
			enhance_button.disabled = true
			enhance_button.text = "✦ +20 máximo"
		else:
			var cost := ProfessionSystem.enhance_cost_adjusted(_state(), inst)
			var mat_name := str(ItemSystem.def_by_id(str(cost["material"]))["nome"])
			var have := ItemSystem.material_count(_state(), str(cost["material"]))
			enhance_info.text = "Aprimorar +%d → +%d · chance %d%%\nCusto: %s ×%d (você tem %d) + %d moedas\nFalha não destrói nem reduz o item." % [
				enh, enh + 1, int(round(float(cost["chance"]) * 100.0)),
				mat_name, int(cost["qtd"]), have, int(cost["moedas"])]
			enhance_button.disabled = false
			enhance_button.text = "✦ Aprimorar para +%d" % (enh + 1)
	else:
		enhance_info.text = ""
		enhance_button.disabled = true
		enhance_button.text = "✦ Aprimorar"

func _on_action() -> void:
	var inst := _selected()
	if inst.is_empty():
		return
	var def := ItemSystem.def_by_id(str(inst["id"]))
	if str(def.get("tipo", "")) == "consumivel":
		if selected_uid.begins_with("consumivel_"):
			if str(inst["id"]) == "pocao_hp":
				game.player.use_potion()
			else:
				game.player.use_mp_potion()
		else:
			game.use_consumable(selected_uid)
	elif ItemSystem.is_equipped(_state(), selected_uid):
		game.unequip_item(str(def["espaco"]))
	else:
		game.equip_item(selected_uid)
	refresh()

func _on_enhance() -> void:
	game.enhance_item(selected_uid)
	refresh()
