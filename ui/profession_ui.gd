class_name ProfessionUI
extends PanelContainer
## Oficios v0.8.0: 7 profissoes independentes da classe (aprender todas,
## uma ativa opcional), fabricacao garantida com 5 qualidades, pedras
## magicas/encaixes removiveis e Destino da Cacada. Bonito/organizado,
## adaptado a tela do celular (area segura via HUD).

const NAVY := Color(0.0431, 0.1137, 0.1804)
const PANEL := Color(0.0627, 0.1647, 0.2471)
const TEAL_DARK := Color(0.0549, 0.4549, 0.5647)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const GOLD_LIGHT := Color(0.9647, 0.8510, 0.5412)
const CREAM := Color(1.0, 0.9647, 0.8784)
const GREEN := Color(0.35, 0.95, 0.55)
const RED := Color(1.0, 0.55, 0.5)

var game: Node = null
var mode := "profissoes"  # profissoes | fabricar | pedras
var craft_filter := "todas"
var selected_equip_uid := ""
var title_label: Label
var header_label: Label
var destino_bar: ProgressBar
var destino_label: Label
var result_label: Label
var list_box: VBoxContainer
var tab_buttons: Dictionary = {}
var filter_row: HBoxContainer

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
	panel_style.content_margin_top = 16
	panel_style.content_margin_bottom = 16
	add_theme_stylebox_override("panel", panel_style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	add_child(box)
	var title_row := HBoxContainer.new()
	box.add_child(title_row)
	title_label = _label("⚒ Ofícios — Profissões e Fabricação", 31, GOLD_LIGHT)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_label)
	var close := _button("✕ Fechar", Vector2(130, 46), Color.html("#7C2D12"), 20)
	close.pressed.connect(func() -> void: game.toggle_professions(false))
	title_row.add_child(close)
	# Destino da Cacada sempre visivel no topo do painel.
	var destino_row := HBoxContainer.new()
	destino_row.add_theme_constant_override("separation", 12)
	box.add_child(destino_row)
	destino_label = _label("🎯 Destino da Caçada", 19, GOLD_LIGHT)
	destino_row.add_child(destino_label)
	destino_bar = ProgressBar.new()
	destino_bar.custom_minimum_size = Vector2(0, 20)
	destino_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	destino_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	destino_bar.show_percentage = false
	destino_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	destino_bar.add_theme_stylebox_override("background",
		_style(_alpha(NAVY, 0.9), _alpha(GOLD, 0.5), 10, 1))
	destino_bar.add_theme_stylebox_override("fill",
		_style(Color.html("#A78BFA"), Color.html("#A78BFA"), 10, 0))
	destino_row.add_child(destino_bar)
	header_label = _label("", 19)
	header_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(header_label)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	box.add_child(tabs)
	for spec in [["profissoes", "⚒ Profissões"], ["fabricar", "🔥 Fabricar"],
			["pedras", "💎 Pedras e Encaixes"]]:
		var b := _button(str(spec[1]), Vector2(0, 50), TEAL_DARK, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured := str(spec[0])
		b.pressed.connect(func() -> void:
			mode = captured
			refresh())
		tabs.add_child(b)
		tab_buttons[captured] = b
	filter_row = HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 8)
	box.add_child(filter_row)
	result_label = _label("", 20, GOLD_LIGHT)
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(result_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 330)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(list_box)
	_apply_size()

func _apply_size() -> void:
	var visible_size := get_viewport().get_visible_rect().size
	var w := minf(940.0, visible_size.x - 28.0)
	var h := minf(684.0, visible_size.y - 24.0)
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
	ProfessionSystem.ensure_state(_state())
	for key in tab_buttons.keys():
		(tab_buttons[key] as Button).modulate = \
			Color(1.25, 1.15, 0.85) if key == mode else Color.WHITE
	var d := ProfessionSystem.destino(_state())
	destino_bar.max_value = int(d["meta"])
	destino_bar.value = int(d["contador"])
	destino_label.text = "🎯 Destino da Caçada: %d/%d" % [
		int(d["contador"]), int(d["meta"])]
	for child in list_box.get_children():
		child.queue_free()
	for child in filter_row.get_children():
		child.queue_free()
	filter_row.visible = mode == "fabricar"
	match mode:
		"profissoes": _refresh_professions()
		"fabricar": _refresh_craft()
		"pedras": _refresh_stones()

func _row(icon: String, title: String, desc: String, border: Color,
		actions: Array = []) -> void:
	# actions: [[texto, Callable, habilitado], ...]
	var row_panel := PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel",
		_style(_alpha(NAVY, 0.85), border, 14, 2))
	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 9)
	row_panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	var icon_label := _label(icon, 34)
	icon_label.custom_minimum_size = Vector2(52, 0)
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(icon_label)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	texts.add_child(_label(title, 22))
	var desc_label := _label(desc, 17)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(desc_label)
	for action in actions:
		var b := _button(str(action[0]), Vector2(148, 52),
			Color.html("#15803D"), 19)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.disabled = not bool(action[2])
		var callable: Callable = action[1]
		b.pressed.connect(callable)
		row.add_child(b)
	list_box.add_child(row_panel)

func _refresh_professions() -> void:
	title_label.text = "⚒ Ofícios — Profissões"
	header_label.text = "7 profissões independentes da classe: aprenda todas! Suba de nível usando (coletar, fabricar, negociar). A ativa é opcional. Colete em rochas ⛏, árvores 🌳 e arbustos 🌿 dos andares 1 e 2."
	var active := str(_state().get("profissao_ativa", ""))
	for p in ProfessionSystem.professions():
		var pid := str(p["id"])
		var learned := ProfessionSystem.is_learned(_state(), pid)
		var level := ProfessionSystem.level_of(_state(), pid)
		var xp := ProfessionSystem.xp_of(_state(), pid)
		var need := ProfessionSystem.xp_for_next(level)
		var title := "%s%s" % [str(p["nome"]),
			"  ★ ativa" if pid == active else ""]
		var desc := str(p["descricao"]) + "\n" + str(p["beneficio"])
		if learned:
			desc += "\nNível %d · XP %d/%d" % [level, xp, need] if need > 0 \
				else "\nNível %d (máximo)" % level
		var actions: Array = []
		if not learned:
			actions.append(["Aprender", func() -> void:
				game.learn_profession(pid)
				refresh(), true])
		elif pid != active:
			actions.append(["Tornar ativa", func() -> void:
				game.set_active_profession(pid)
				refresh(), true])
		else:
			actions.append(["★ Ativa", func() -> void:
				game.set_active_profession("")
				refresh(), true])
		_row(str(p["icone"]), title, desc,
			Color.html(str(p["cor"])) if learned else _alpha(GOLD, 0.35), actions)

func _refresh_craft() -> void:
	title_label.text = "🔥 Fabricar — sempre produz!"
	header_label.text = "Fabricação garantida: o item sempre sai e a receita nunca se perde. Qualidade Simples → Obra-prima melhora os atributos (nível da profissão ajuda). Superior/Obra-prima conta como raro no Destino."
	for spec in [["todas", "Todas"], ["ferreiro", "🔨 Ferreiro"],
			["alquimista", "🧪 Alquimista"], ["cozinheiro", "🍲 Cozinheiro"],
			["artesao", "💎 Artesão"]]:
		var fid := str(spec[0])
		var b := _button(str(spec[1]), Vector2(0, 44), TEAL_DARK, 18)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if fid == craft_filter:
			b.modulate = Color(1.25, 1.15, 0.85)
		b.pressed.connect(func() -> void:
			craft_filter = fid
			refresh())
		filter_row.add_child(b)
	for recipe in ProfessionSystem.recipes():
		var pid := str(recipe["profissao"])
		if craft_filter != "todas" and pid != craft_filter:
			continue
		var result_def := ItemSystem.def_by_id(str(recipe["resultado"]))
		var prof := ProfessionSystem.profession_by_id(pid)
		var learned := ProfessionSystem.is_learned(_state(), pid)
		var level := ProfessionSystem.level_of(_state(), pid)
		var mat_parts: Array = []
		var has_all := true
		for mat_id in (recipe.get("materiais", {}) as Dictionary).keys():
			var need := int(recipe["materiais"][mat_id])
			var have := ItemSystem.material_count(_state(), str(mat_id))
			if have < need:
				has_all = false
			mat_parts.append("%s %s %d/%d" % [
				"✓" if have >= need else "✗",
				str(ItemSystem.def_by_id(str(mat_id)).get("nome", mat_id)),
				have, need])
		var desc := "%s Nv. %d+ · +%d XP\nMateriais: %s" % [
			str(prof["nome"]), int(recipe.get("nivel_min", 1)),
			int(recipe.get("xp", 10)), " · ".join(mat_parts)]
		if result_def.has("buff"):
			desc += "\n" + str(result_def.get("descricao", ""))
		elif str(result_def.get("tipo", "")) == "equipamento":
			var stat_parts: Array = []
			for key in (result_def.get("stats", {}) as Dictionary).keys():
				stat_parts.append("%s +%s" % [
					str(ItemSystem.STAT_NAMES.get(key, key)),
					str(int(result_def["stats"][key])) if key != "critico"
					else "%.1f%%" % (float(result_def["stats"][key]) * 100.0)])
			desc += "\n" + " · ".join(stat_parts) + " (× qualidade)"
		var can := learned and level >= int(recipe.get("nivel_min", 1)) and has_all
		var recipe_id := str(recipe["id"])
		var action_text := "Fabricar" if learned else "Aprenda " + str(prof["nome"])
		_row(str(result_def.get("icone", "◆")),
			str(result_def.get("nome", recipe["resultado"])), desc,
			Color.html(str(prof["cor"])) if can else _alpha(GOLD, 0.35),
			[[action_text, func() -> void:
				var result: Dictionary = game.craft_recipe(recipe_id)
				result_label.text = str(result.get("mensagem", ""))
				refresh(), can]])

func _refresh_stones() -> void:
	title_label.text = "💎 Pedras Mágicas e Encaixes"
	header_label.text = "Encaixe pedras nos equipamentos para encantar (dano elemental na arma + brilho da cor do elemento). Remover devolve a pedra à mochila — nada é destruído. Encaixes: Comum/Incomum 1 · Raro 2 · Épico/Lendário 3."
	var equip_items: Array = []
	for slot in (_state().get("equipamentos", {}) as Dictionary).keys():
		equip_items.append(_state()["equipamentos"][slot])
	for inst in _state().get("inventario", []):
		if str(ItemSystem.def_by_id(str(inst.get("id", ""))).get("tipo", "")) == "equipamento":
			equip_items.append(inst)
	if selected_equip_uid == "" and not equip_items.is_empty():
		selected_equip_uid = str(equip_items[0]["uid"])
	# Escolhido primeiro: encaixes/pedras ficam logo abaixo, sem rolar muito.
	equip_items.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		return str(x["uid"]) == selected_equip_uid \
			and str(y["uid"]) != selected_equip_uid)
	var head := _label("1) Escolha o equipamento:", 21, GOLD_LIGHT)
	list_box.add_child(head)
	for inst in equip_items:
		var uid := str(inst["uid"])
		var sockets: Array = inst.get("encaixes", [])
		var slots := ItemSystem.socket_slots(inst)
		var element := ItemSystem.element_of(inst)
		var desc := "%s · encaixes %d/%d%s" % [
			str(ItemSystem.rarity_info(str(inst.get("raridade", "comum")))["nome"]),
			sockets.size(), slots,
			" · encantamento de " + element if element != "" else ""]
		if ItemSystem.is_equipped(_state(), uid):
			desc += " · equipado"
		_row(str(ItemSystem.def_by_id(str(inst["id"])).get("icone", "◆")),
			ItemSystem.display_name(inst), desc,
			GOLD_LIGHT if uid == selected_equip_uid
				else ItemSystem.rarity_color(str(inst.get("raridade", "comum"))),
			[["✓ Escolhido" if uid == selected_equip_uid else "Escolher",
				func() -> void:
					selected_equip_uid = uid
					refresh(), uid != selected_equip_uid]])
	var selected := ItemSystem.find_instance(_state(), selected_equip_uid)
	if selected.is_empty():
		return
	var sockets: Array = selected.get("encaixes", [])
	if not sockets.is_empty():
		list_box.add_child(_label("Pedras encaixadas (remover devolve à mochila):", 21, GOLD_LIGHT))
		for i in range(sockets.size()):
			var stone := ItemSystem.def_by_id(str(sockets[i]))
			var index := i
			_row(str(stone.get("icone", "💎")), str(stone.get("nome", sockets[i])),
				str(stone.get("descricao", "")),
				Color.html(str(stone.get("cor", "#FFFFFF"))),
				[["Remover", func() -> void:
					var result: Dictionary = game.remove_stone(selected_equip_uid, index)
					result_label.text = str(result.get("mensagem", ""))
					refresh(), true]])
	list_box.add_child(_label("2) Pedras na mochila — encaixar no escolhido:", 21, GOLD_LIGHT))
	var any_stone := false
	for def in ItemSystem.all_defs():
		if str(def.get("tipo", "")) != "pedra":
			continue
		var count := ItemSystem.material_count(_state(), str(def["id"]))
		if count <= 0:
			continue
		any_stone = true
		var stone_id := str(def["id"])
		var full := sockets.size() >= ItemSystem.socket_slots(selected)
		_row(str(def.get("icone", "💎")),
			"%s ×%d" % [str(def["nome"]), count],
			str(def.get("descricao", "")),
			Color.html(str(def.get("cor", "#FFFFFF"))),
			[["Encaixar", func() -> void:
				var result: Dictionary = game.socket_stone(selected_equip_uid, stone_id)
				result_label.text = str(result.get("mensagem", ""))
				refresh(), not full]])
	if not any_stone:
		list_box.add_child(_label(
			"Nenhuma pedra ainda — derrote monstros (chance de drop) ou fabrique como Artesão nível 2+.", 19))
