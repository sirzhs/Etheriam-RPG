class_name RacialUI
extends PanelContainer
## Painel racial v0.9.0: retrato da raca, progressao racial
## independente (nivel/XP), as 3 habilidades aprovadas (passiva,
## ativa do botao proprio, despertar bloqueado/liberado) e o estado
## da cadeia de missao racial. Bonito/organizado, adaptado a tela do
## celular (area segura via HUD, tamanho responsivo).

const NAVY := Color(0.0431, 0.1137, 0.1804)
const PANEL := Color(0.0627, 0.1647, 0.2471)
const TEAL_DARK := Color(0.0549, 0.4549, 0.5647)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const GOLD_LIGHT := Color(0.9647, 0.8510, 0.5412)
const CREAM := Color(1.0, 0.9647, 0.8784)
const GREEN := Color(0.35, 0.95, 0.55)
const MUTED := Color(0.75, 0.82, 0.9)

var game: Node = null
var title_label: Label
var header_label: Label
var xp_bar: ProgressBar
var xp_label: Label
var list_box: VBoxContainer
var portrait_rect: TextureRect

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

func _button(text: String, min_size: Vector2, bg := TEAL_DARK,
		font_size := 20) -> Button:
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
	title_row.add_theme_constant_override("separation", 14)
	box.add_child(title_row)
	portrait_rect = TextureRect.new()
	portrait_rect.custom_minimum_size = Vector2(62, 62)
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(portrait_rect)
	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	title_row.add_child(title_col)
	title_label = _label("🧬 Raça e Despertar", 28, GOLD_LIGHT)
	title_col.add_child(title_label)
	header_label = _label("", 17)
	header_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(header_label)
	var close := _button("✕ Fechar", Vector2(130, 46), Color.html("#7C2D12"), 20)
	close.pressed.connect(func() -> void: game.toggle_racial(false))
	title_row.add_child(close)
	var xp_row := HBoxContainer.new()
	xp_row.add_theme_constant_override("separation", 12)
	box.add_child(xp_row)
	xp_label = _label("🧬 Progressão racial", 19, GOLD_LIGHT)
	xp_row.add_child(xp_label)
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(0, 20)
	xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xp_bar.show_percentage = false
	xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_bar.add_theme_stylebox_override("background",
		_style(_alpha(NAVY, 0.9), _alpha(GOLD, 0.5), 10, 1))
	xp_bar.add_theme_stylebox_override("fill",
		_style(Color.html("#F59E0B"), Color.html("#F59E0B"), 10, 0))
	xp_row.add_child(xp_bar)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 300)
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
	var h := minf(700.0, visible_size.y - 16.0)
	offset_left = -w / 2.0
	offset_right = w / 2.0
	offset_top = -h / 2.0
	offset_bottom = h / 2.0

func _row(icon: String, title: String, desc: String, border: Color,
		badge: String, badge_color: Color) -> void:
	var row_panel := PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel",
		_style(_alpha(NAVY, 0.85), border, 14, 2))
	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 6)
	row_panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	var icon_label := _label(icon, 30)
	icon_label.custom_minimum_size = Vector2(52, 0)
	icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(icon_label)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 2)
	row.add_child(texts)
	var title_l := _label(title, 21, GOLD_LIGHT)
	title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(title_l)
	var desc_l := _label(desc, 17)
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(desc_l)
	var badge_l := _label(badge, 19, badge_color)
	badge_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(badge_l)
	list_box.add_child(row_panel)

func refresh() -> void:
	if game == null or game.player == null:
		return
	_apply_size()
	var state: Dictionary = game.player.state
	RacialSystem.ensure_state(state)
	var race_id := RacialSystem.race_of(state)
	var race := GameData.race_by_id(race_id)
	var info := RacialSystem.info(race_id)
	var accent := Color.html(str(info.get("cor", "#F59E0B")))
	portrait_rect.texture = ArtAssets.portrait_round(race_id)
	title_label.text = "%s %s — Raça e Despertar" % [
		str(info.get("icone", "🧬")), str(race.get("nome", race_id))]
	header_label.text = "%s · progressão independente da classe (persiste ao trocar de classe)" % str(race.get("identidade", ""))
	var level := RacialSystem.level_of(state)
	var need := RacialSystem.xp_for_next(level)
	xp_label.text = "🧬 Nível racial %d" % level
	xp_bar.max_value = maxi(need, 1)
	xp_bar.value = RacialSystem.xp_of(state) if need > 0 else 1
	for child in list_box.get_children():
		child.queue_free()
	var passive := RacialSystem.passive(state)
	_row(str(passive.get("icone", "✦")),
		"Passiva — " + str(passive.get("nome", "")),
		str(passive.get("descricao", "")), accent, "sempre ativa", GREEN)
	var active := RacialSystem.active(state)
	_row(str(active.get("icone", "✦")),
		"Ativa — " + str(active.get("nome", "")),
		"%s\nCusto: %d MP · %d Vigor · recarga %ds (botão %s no HUD, fora dos 6 espaços)" % [
			str(active.get("descricao", "")), int(active.get("custo_mp", 0)),
			int(active.get("custo_vigor", 0)), int(active.get("recarga", 0)),
			str(active.get("icone", "✦"))],
		accent, "liberada", GREEN)
	var aw := RacialSystem.awakening_ability(state)
	var awakened := RacialSystem.is_awakened(state)
	_row(str(aw.get("icone", "🌟")) if awakened else "🔒",
		"Despertar — " + str(aw.get("nome", "")),
		"%s\nCusto: %d MP · %d Vigor · recarga %ds (botão 🌟 no HUD)" % [
			str(aw.get("descricao", "")), int(aw.get("custo_mp", 0)),
			int(aw.get("custo_vigor", 0)), int(aw.get("recarga", 0))],
		GOLD if awakened else MUTED,
		"DESPERTO!" if awakened else "bloqueado",
		GOLD_LIGHT if awakened else MUTED)
	# Cadeia de missao racial: 3 etapas com estado.
	var mission := RacialSystem.mission(state)
	var stage := RacialSystem.stage(state)
	var objective := RacialSystem.objective(state)
	var steps := [
		"Falar — %s" % str(mission.get("intro", "")),
		str((mission.get("etapa1", {}) as Dictionary).get("texto", "")),
		str(mission.get("prova_texto", "")),
	]
	for i in range(3):
		var mark := "✅" if stage > i else ("▶" if stage == i else "🔒")
		var extra := ""
		if stage == i:
			extra = "  (%d/%d)" % [int(objective[0]), int(objective[1])]
		_row(mark, "Missão racial %d/3 — %s" % [i + 1,
				str(mission.get("titulo", ""))],
			str(steps[i]) + extra,
			GREEN if stage > i else (accent if stage == i else MUTED),
			"feita" if stage > i else ("agora" if stage == i else "depois"),
			GREEN if stage > i else (GOLD_LIGHT if stage == i else MUTED))
	if awakened:
		_row("🌟", "Despertar completo",
			str(mission.get("conclusao", "")), GOLD, "parabéns!", GOLD_LIGHT)
