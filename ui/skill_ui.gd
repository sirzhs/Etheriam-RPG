class_name SkillUI
extends PanelContainer
## Arvores de habilidades v0.5.0: abas Ofensiva/Defensiva/Tecnica/
## Especializacao, pontos, dominio, aprender, equipar nos 6 espacos do
## HUD e redistribuicao gratuita fora de combate. Bonito/organizado,
## adaptado a tela do celular (area segura via HUD).

const NAVY := Color(0.0431, 0.1137, 0.1804)
const PANEL := Color(0.0627, 0.1647, 0.2471)
const TEAL := Color(0.0784, 0.7216, 0.6510)
const TEAL_DARK := Color(0.0549, 0.4549, 0.5647)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const GOLD_LIGHT := Color(0.9647, 0.8510, 0.5412)
const CREAM := Color(1.0, 0.9647, 0.8784)
const GREEN := Color(0.35, 0.95, 0.55)

var game: Node = null
var tree := "ofensiva"
var assign_skill_id := ""
var header_label: Label
var list_box: VBoxContainer
var tab_buttons: Dictionary = {}
var slot_row: HBoxContainer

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
	var title := _label("✦ Habilidades", 32, GOLD_LIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	var close := _button("✕ Fechar", Vector2(130, 48), Color.html("#7C2D12"), 20)
	close.pressed.connect(func() -> void: game.toggle_skills(false))
	title_row.add_child(close)
	header_label = _label("", 21, GOLD_LIGHT)
	header_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(header_label)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	box.add_child(tabs)
	for tree_id in ["ofensiva", "defensiva", "tecnica", "especializacao"]:
		var b := _button(str(SkillSystem.TREE_NAMES[tree_id]), Vector2(0, 52), TEAL_DARK, 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured: String = tree_id
		b.pressed.connect(func() -> void:
			tree = captured
			assign_skill_id = ""
			refresh())
		tabs.add_child(b)
		tab_buttons[tree_id] = b
	slot_row = HBoxContainer.new()
	slot_row.add_theme_constant_override("separation", 8)
	box.add_child(slot_row)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 330)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(list_box)
	var respec := _button("↺ Redistribuir pontos (grátis fora de combate)",
		Vector2(0, 54), Color.html("#7C3AED"), 21)
	respec.pressed.connect(func() -> void:
		game.respec_skills()
		refresh())
	box.add_child(respec)
	_apply_size()

func _apply_size() -> void:
	var visible_size := get_viewport().get_visible_rect().size
	var w := minf(880.0, visible_size.x - 32.0)
	var h := minf(660.0, visible_size.y - 32.0)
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
	var state := _state()
	var spec := SkillSystem.chosen_specialization(state)
	header_label.text = "%s · Nível %d · Domínio %d/50 · Pontos livres: %d%s" % [
		str(game.player.class_data["nome"]), int(state["level"]),
		SkillSystem.mastery(state), SkillSystem.points_available(state),
		" · Especialização: " + str(spec["nome"]) if not spec.is_empty() else
		" · Especialização no domínio %d" % SkillSystem.SPEC_MASTERY_REQ]
	for tree_id in tab_buttons.keys():
		(tab_buttons[tree_id] as Button).modulate = \
			Color(1.25, 1.15, 0.85) if tree_id == tree else Color.WHITE
	_refresh_slot_row(state)
	for child in list_box.get_children():
		child.queue_free()
	if tree == "especializacao":
		_refresh_specs(state)
	else:
		for skill in SkillSystem.skills_for_class(str(state["classe"])):
			if str(skill["arvore"]) == tree:
				list_box.add_child(_skill_row(state, skill))

func _refresh_slot_row(state: Dictionary) -> void:
	for child in slot_row.get_children():
		child.queue_free()
	var hint := _label("Espaços do HUD:" if assign_skill_id == ""
		else "Toque no espaço para equipar:", 19, GOLD_LIGHT)
	slot_row.add_child(hint)
	for i in range(6):
		var skill := SkillSystem.slot_skill(state, i)
		var text := "%d %s" % [i + 1,
			str(skill.get("icone", "·")) if not skill.is_empty() else "·"]
		var b := _button(text, Vector2(74, 48),
			Color.html("#B45309") if assign_skill_id != "" else TEAL_DARK, 20)
		b.tooltip_text = str(skill.get("nome", "vazio"))
		var captured := i
		b.pressed.connect(func() -> void:
			if assign_skill_id != "":
				game.assign_skill_slot(assign_skill_id, captured)
				assign_skill_id = ""
				refresh())
		slot_row.add_child(b)

func _skill_row(state: Dictionary, skill: Dictionary) -> PanelContainer:
	var row_panel := PanelContainer.new()
	var learned := SkillSystem.is_learned(state, str(skill["id"]))
	row_panel.add_theme_stylebox_override("panel",
		_style(_alpha(NAVY, 0.85), GOLD if learned else _alpha(GOLD, 0.35), 14, 2))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	row_panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	var icon := _label(str(skill.get("icone", "✦")), 38)
	icon.custom_minimum_size = Vector2(56, 0)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(icon)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	var kind := "Ativa" if str(skill["tipo"]) == "ativa" else "Passiva"
	var name_label := _label("%s  (%s)%s" % [str(skill["nome"]), kind,
		"  ✓ aprendida" if learned else ""], 23,
		GREEN if learned else CREAM)
	texts.add_child(name_label)
	var cost_parts: Array = []
	if int(skill.get("custo_mp", 0)) > 0:
		cost_parts.append("%d MP" % int(skill["custo_mp"]))
	if int(skill.get("custo_vigor", 0)) > 0:
		cost_parts.append("%d Vigor" % int(skill["custo_vigor"]))
	if float(skill.get("recarga", 0.0)) > 0.0:
		cost_parts.append("recarga %.0fs" % float(skill["recarga"]))
	if float(skill.get("dano_mult", 0.0)) > 0.0:
		cost_parts.append("dano ×%.1f" % float(skill["dano_mult"]))
	var desc := _label("%s\nRequer nível %d · domínio %d · %d ponto(s)%s" % [
		str(skill["descricao"]), int(skill["nivel_req"]),
		int(skill["dominio_req"]), int(skill["custo_pontos"]),
		" · " + " · ".join(cost_parts) if not cost_parts.is_empty() else ""], 18)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(desc)
	if learned and str(skill["tipo"]) == "ativa":
		var equip := _button("Equipar", Vector2(124, 52), Color.html("#B45309"), 20)
		var sid := str(skill["id"])
		equip.pressed.connect(func() -> void:
			assign_skill_id = sid
			refresh())
		row.add_child(equip)
	elif not learned:
		var check := SkillSystem.can_learn(state, str(skill["id"]))
		var learn_btn := _button("Aprender", Vector2(124, 52),
			Color.html("#15803D"), 20)
		learn_btn.disabled = not bool(check["ok"])
		learn_btn.tooltip_text = str(check["mensagem"])
		var sid2 := str(skill["id"])
		learn_btn.pressed.connect(func() -> void:
			game.learn_skill(sid2)
			refresh())
		row.add_child(learn_btn)
	return row_panel

func _refresh_specs(state: Dictionary) -> void:
	var chosen := SkillSystem.chosen_specialization(state)
	var intro := _label("Escolha 1 especialização no domínio %d: passiva + habilidade assinatura. Combinar especializações vem depois." % SkillSystem.SPEC_MASTERY_REQ, 19, GOLD_LIGHT)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list_box.add_child(intro)
	for spec in SkillSystem.specializations(str(state["classe"])):
		var is_chosen := not chosen.is_empty() \
			and str(chosen["id"]) == str(spec["id"])
		var fake_skill := {"id": str(spec["assinatura"]["id"]),
			"nome": "%s — %s %s" % [str(spec["nome"]),
				str(spec["assinatura"]["icone"]), str(spec["assinatura"]["nome"])],
			"tipo": "ativa",
			"descricao": "Passiva: %s. Assinatura: %s" % [
				str(spec["passiva_desc"]), str(spec["assinatura"]["descricao"])],
			"icone": "🌟", "nivel_req": 1,
			"dominio_req": SkillSystem.SPEC_MASTERY_REQ, "custo_pontos": 0,
			"custo_mp": int(spec["assinatura"]["custo_mp"]),
			"custo_vigor": 0, "recarga": float(spec["assinatura"]["recarga"]),
			"dano_mult": float(spec["assinatura"]["dano_mult"])}
		var row_panel := _skill_row(state, fake_skill)
		list_box.add_child(row_panel)
		if chosen.is_empty():
			var choose := _button("Escolher %s" % str(spec["nome"]),
				Vector2(0, 52), Color.html("#B45309"), 21)
			choose.disabled = SkillSystem.mastery(state) < SkillSystem.SPEC_MASTERY_REQ
			var spec_id := str(spec["id"])
			choose.pressed.connect(func() -> void:
				game.choose_specialization(spec_id)
				refresh())
			list_box.add_child(choose)
		elif is_chosen:
			var chosen_label := _label("✓ Especialização atual", 20, GREEN)
			list_box.add_child(chosen_label)
