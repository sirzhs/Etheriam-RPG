class_name HUD
extends CanvasLayer
## HUD v0.2.1 — design aprovado no Figma + arte aprovada do Canva
## (retrato da raca no medalhao, icone da classe). Implementacao do Figma ("ETHERIA — HUD",
## 22/12/2026): paleta navy/teal/dourado, paineis translucidos, medalhao de
## retrato, minimapa funcional, rastreador de missao, 6 slots de habilidade
## (slot 1 = habilidade da classe; 2-6 bloqueados ate as arvores de
## habilidades), pocoes HP/MP com contadores.
## Regra do Leon: sempre ajustar a tela dos celulares — clusters ancorados
## nos cantos, area segura (notch/camera/cantos/gesture bar), escala pela
## altura via stretch canvas_items/expand, sem distorcer nem cortar em
## 16:9, 19.5:9 e 20:9. Layout personalizavel segue como etapa futura.

const NAVY := Color(0.0431, 0.1137, 0.1804)
const PANEL := Color(0.0627, 0.1647, 0.2471)
const TEAL := Color(0.0784, 0.7216, 0.6510)
const TEAL_DARK := Color(0.0549, 0.4549, 0.5647)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const GOLD_LIGHT := Color(0.9647, 0.8510, 0.5412)
const CREAM := Color(1.0000, 0.9647, 0.8784)
const HP_COLOR := Color(0.2431, 0.8118, 0.4314)
const MP_COLOR := Color(0.2196, 0.7412, 0.9725)
const VIGOR_COLOR := Color(0.9608, 0.6471, 0.1412)
const XP_COLOR := Color(0.6549, 0.5451, 0.9804)

var game: Node = null
var root: Control
var joystick: EtheriaJoystick
var minimap: EtheriaMinimap
var hp_bar: ProgressBar
var mp_bar: ProgressBar
var vigor_bar: ProgressBar
var xp_bar: ProgressBar
var hp_text: Label
var mp_text: Label
var vigor_text: Label
var name_label: Label
var portrait_rect: TextureRect
var class_icon_rect: TextureRect
var level_label: Label
var clock_label: Label
var coins_label: Label
var quest_title: Label
var quest_desc: Label
var toast_label: Label
var skill_button: Button
var potion_button: Button
var mp_potion_button: Button
var potion_badge: Label
var mp_potion_badge: Label
var interact_button: Button
var skill_slots: Array = []
var skill_slot_overlays: Array = []
var skill_slot_labels: Array = []
var skills_dim: ColorRect
var skills_panel: SkillUI
var status_panel: PanelContainer
var skill_panel: PanelContainer
var dialogue_panel: PanelContainer
var dialogue_label: Label
var dialogue_title: Label
var dialogue_actions: HBoxContainer
var village_dim: ColorRect
var village_panel: VillageUI
var pause_panel: PanelContainer
var attr_box: VBoxContainer
var death_panel: PanelContainer
var bag_button: Button
var inventory_dim: ColorRect
var inventory_panel: InventoryUI
var professions_dim: ColorRect
var professions_panel: ProfessionUI
var racial_dim: ColorRect
var racial_panel: RacialUI
var racial_button: Button
var awakening_button: Button
var mount_button: Button  # montarias v0.13.0
var destino_label: Label
var _toast_timer := 0.0
var levelup_panel: PanelContainer
var levelup_label: Label
var _levelup_timer := 0.0
var _quest_cache := ""


func _alpha(c: Color, a: float) -> Color:
	var r := c
	r.a = a
	return r

func _style(bg: Color, border: Color, radius: int, border_w := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	# Profundidade limpa e consistente em todo o HUD (lapidado/organizado).
	s.shadow_color = Color(0.01, 0.04, 0.09, 0.42)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 3)
	s.anti_aliasing = true
	return s

func _press_feedback(b: Button) -> void:
	b.resized.connect(func() -> void: b.pivot_offset = b.size / 2.0)
	b.button_down.connect(func() -> void:
		b.pivot_offset = b.size / 2.0
		create_tween().tween_property(b, "scale", Vector2(0.93, 0.93), 0.06))
	b.button_up.connect(func() -> void:
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.15)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))

func _panel_style(alpha := 0.82) -> StyleBoxFlat:
	var s := _style(_alpha(PANEL, alpha), _alpha(GOLD, 0.85), 16)
	s.content_margin_left = 16; s.content_margin_right = 16
	s.content_margin_top = 12; s.content_margin_bottom = 12
	return s

func _label(text: String, font_size: int, color := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

func _bar(color: Color, height: float, with_text: bool) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(240, height)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.max_value = 100
	b.value = 100
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("background", _style(_alpha(NAVY, 0.85), _alpha(GOLD, 0.45), int(height / 2.0), 1))
	b.add_theme_stylebox_override("fill", _style(color, color, int(height / 2.0), 0))
	if with_text:
		var t := _label("", 15)
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(t)
		b.set_meta("text_label", t)
	return b

func _round_button(text: String, size_px: float, bg: Color, font_size := 0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(size_px, size_px)
	b.size = Vector2(size_px, size_px)
	b.add_theme_font_size_override("font_size", font_size if font_size > 0 else int(size_px * 0.21))
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", CREAM)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", _alpha(CREAM, 0.45))
	var r := int(size_px / 2.0)
	b.add_theme_stylebox_override("normal", _style(_alpha(bg, 0.88), GOLD, r, 3))
	b.add_theme_stylebox_override("hover", _style(_alpha(bg.lightened(0.12), 0.92), GOLD_LIGHT, r, 3))
	b.add_theme_stylebox_override("pressed", _style(_alpha(bg.darkened(0.18), 0.98), GOLD_LIGHT, r, 3))
	b.add_theme_stylebox_override("disabled", _style(_alpha(PANEL, 0.6), _alpha(GOLD, 0.35), r, 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_press_feedback(b)
	return b

func _rect_button(text: String, min_size: Vector2, bg := TEAL_DARK, font_size := 24) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", CREAM)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", _alpha(CREAM, 0.45))
	b.add_theme_stylebox_override("normal", _style(_alpha(bg, 0.9), _alpha(GOLD, 0.8), 14))
	b.add_theme_stylebox_override("hover", _style(_alpha(bg.lightened(0.14), 0.95), GOLD_LIGHT, 14))
	b.add_theme_stylebox_override("pressed", _style(_alpha(bg.darkened(0.2), 1.0), GOLD_LIGHT, 14))
	b.add_theme_stylebox_override("disabled", _style(_alpha(PANEL, 0.55), _alpha(GOLD, 0.3), 14))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_press_feedback(b)
	return b

func _badge(parent: Button, at: Vector2) -> Label:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.position = at
	p.custom_minimum_size = Vector2(36, 28)
	p.add_theme_stylebox_override("panel", _style(_alpha(NAVY, 0.95), GOLD, 14))
	var l := _label("0", 17, GOLD_LIGHT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	parent.add_child(p)
	return l

func _place(c: Control, preset: int, pos: Vector2) -> void:
	c.set_anchors_preset(preset)
	c.position = pos
	root.add_child(c)

func build(p_game: Node) -> void:
	game = p_game
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_status()
	_build_clock()
	_build_top_right()
	_build_controls()
	_build_skill_slots()
	toast_label = _label("", 26, GOLD_LIGHT)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.size = Vector2(900, 40)
	_place(toast_label, Control.PRESET_CENTER_TOP, Vector2(-450, 84))
	_build_dialogue()
	_build_pause()
	_build_skills()
	_build_village()
	_build_levelup()
	_build_death()
	_build_inventory()
	_build_professions()
	_build_racial()
	get_tree().root.size_changed.connect(_apply_responsive)
	_apply_responsive()

func _build_status() -> void:
	status_panel = PanelContainer.new()
	status_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_panel.add_theme_stylebox_override("panel", _panel_style(0.85))
	status_panel.custom_minimum_size = Vector2(448, 0)
	_place(status_panel, Control.PRESET_TOP_LEFT, Vector2(16, 14))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 14)
	status_panel.add_child(row)
	var portrait_box := Control.new()
	portrait_box.custom_minimum_size = Vector2(88, 96)
	portrait_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait_box)
	portrait_rect = TextureRect.new()
	portrait_rect.size = Vector2(88, 88)
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if game.player:
		portrait_rect.texture = ArtAssets.portrait_round(str(game.player.state.get("raca", "humano")))
	portrait_box.add_child(portrait_rect)
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.position = Vector2(52, 66)
	badge.custom_minimum_size = Vector2(40, 30)
	badge.add_theme_stylebox_override("panel", _style(_alpha(NAVY, 0.95), GOLD, 15))
	level_label = _label("1", 18, GOLD_LIGHT)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_child(level_label)
	portrait_box.add_child(badge)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 5)
	row.add_child(col)
	var name_row := HBoxContainer.new()
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_row.add_theme_constant_override("separation", 8)
	col.add_child(name_row)
	class_icon_rect = TextureRect.new()
	class_icon_rect.custom_minimum_size = Vector2(34, 34)
	class_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	class_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	class_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if game.player:
		class_icon_rect.texture = ArtAssets.class_icon(str(game.player.state.get("classe", "espadachim")))
	name_row.add_child(class_icon_rect)
	name_label = _label("", 25)
	name_row.add_child(name_label)
	hp_bar = _bar(HP_COLOR, 21, true)
	mp_bar = _bar(MP_COLOR, 17, true)
	vigor_bar = _bar(VIGOR_COLOR, 14, true)
	hp_text = hp_bar.get_meta("text_label")
	mp_text = mp_bar.get_meta("text_label")
	vigor_text = vigor_bar.get_meta("text_label")
	col.add_child(hp_bar)
	col.add_child(mp_bar)
	col.add_child(vigor_bar)
	var xp_row := HBoxContainer.new()
	xp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xp_row.add_theme_constant_override("separation", 10)
	col.add_child(xp_row)
	xp_bar = _bar(XP_COLOR, 8, false)
	xp_row.add_child(xp_bar)
	coins_label = _label("", 17, GOLD_LIGHT)
	xp_row.add_child(coins_label)

func _build_clock() -> void:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _panel_style(0.78))
	_place(panel, Control.PRESET_CENTER_TOP, Vector2(-260, 14))
	panel.custom_minimum_size = Vector2(520, 0)
	clock_label = _label("", 21)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(clock_label)

func _build_top_right() -> void:
	minimap = EtheriaMinimap.new()
	minimap.game = game
	minimap.size = Vector2(132, 132)
	_place(minimap, Control.PRESET_TOP_RIGHT, Vector2(-216, 12))
	var pause_btn := _round_button("❚❚", 56, PANEL, 20)
	pause_btn.pressed.connect(func() -> void: game.toggle_pause())
	_place(pause_btn, Control.PRESET_TOP_RIGHT, Vector2(-72, 12))
	var quest := PanelContainer.new()
	quest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quest.add_theme_stylebox_override("panel", _panel_style(0.78))
	quest.custom_minimum_size = Vector2(318, 0)
	_place(quest, Control.PRESET_TOP_RIGHT, Vector2(-334, 158))
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 2)
	quest.add_child(col)
	quest_title = _label("", 20, GOLD_LIGHT)
	col.add_child(quest_title)
	quest_desc = _label("", 18)
	quest_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(quest_desc)
	destino_label = _label("", 17, Color.html("#C4B5FD"))
	col.add_child(destino_label)

func _build_controls() -> void:
	joystick = EtheriaJoystick.new()
	joystick.size = Vector2(196, 196)
	_place(joystick, Control.PRESET_BOTTOM_LEFT, Vector2(24, -220))
	var attack := _round_button("⚔\nATQ", 134, Color.html("#B45309"), 27)
	attack.button_down.connect(func() -> void: game.press_attack())
	_place(attack, Control.PRESET_BOTTOM_RIGHT, Vector2(-152, -152))
	skill_button = _round_button("✦\nHab.", 86, TEAL_DARK, 20)
	skill_button.button_down.connect(func() -> void: game.press_skill())
	_place(skill_button, Control.PRESET_BOTTOM_RIGHT, Vector2(-252, -130))
	var dodge := _round_button("➤\nEsquiva", 86, Color.html("#2563EB"), 18)
	dodge.button_down.connect(func() -> void: game.press_dodge())
	_place(dodge, Control.PRESET_BOTTOM_RIGHT, Vector2(-240, -242))
	var jump := _round_button("▲\nPular", 78, Color.html("#15803D"), 18)
	jump.button_down.connect(func() -> void: game.press_jump())
	_place(jump, Control.PRESET_BOTTOM_RIGHT, Vector2(-134, -254))
	potion_button = _round_button("♥\nHP+", 70, Color.html("#BE123C"), 19)
	potion_button.button_down.connect(func() -> void: game.press_potion())
	_place(potion_button, Control.PRESET_BOTTOM_RIGHT, Vector2(-336, -162))
	potion_badge = _badge(potion_button, Vector2(46, -10))
	mp_potion_button = _round_button("◆\nMP+", 70, Color.html("#1D4ED8"), 19)
	mp_potion_button.button_down.connect(func() -> void: game.press_mp_potion())
	_place(mp_potion_button, Control.PRESET_BOTTOM_RIGHT, Vector2(-336, -80))
	mp_potion_badge = _badge(mp_potion_button, Vector2(46, -10))
	bag_button = _round_button("🎒\nMochila", 88, Color.html("#7C3AED"), 18)
	bag_button.pressed.connect(func() -> void: game.toggle_inventory(true))
	_place(bag_button, Control.PRESET_BOTTOM_LEFT, Vector2(34, -326))
	var professions_btn := _round_button("⚒\nOfícios", 88, Color.html("#B45309"), 18)
	professions_btn.pressed.connect(func() -> void: game.toggle_professions(true))
	_place(professions_btn, Control.PRESET_BOTTOM_LEFT, Vector2(34, -424))
	var racial_btn := _round_button("🧬\nRaça", 88, Color.html("#9333EA"), 18)
	racial_btn.pressed.connect(func() -> void: game.toggle_racial(true))
	_place(racial_btn, Control.PRESET_BOTTOM_LEFT, Vector2(34, -522))
	# Ativa racial + despertar: botoes proprios (v0.9.0), fora dos 6 espacos.
	var race_info := RacialSystem.info(
		RacialSystem.race_of(game.player.state)) if game.player else {}
	var race_color := Color.html(str(race_info.get("cor", "#9333EA")))
	racial_button = _round_button("%s\nRaça" % str(
		RacialSystem.active(game.player.state).get("icone", "🧬"))
		if game.player else "🧬\nRaça", 86, race_color.darkened(0.25), 19)
	racial_button.button_down.connect(func() -> void: game.press_racial())
	_place(racial_button, Control.PRESET_BOTTOM_RIGHT, Vector2(-344, -252))
	awakening_button = _round_button("🌟\nDespertar", 78,
		Color.html("#B45309"), 15)
	awakening_button.button_down.connect(func() -> void: game.press_awakening())
	_place(awakening_button, Control.PRESET_BOTTOM_RIGHT, Vector2(-436, -170))
	interact_button = _round_button("Falar", 88, Color.html("#B45309"), 21)
	interact_button.visible = false
	interact_button.pressed.connect(func() -> void: game.press_interact())
	_place(interact_button, Control.PRESET_CENTER_BOTTOM, Vector2(-44, -216))
	# Montaria (v0.13.0): botao alcancavel com o polegar, fora dos
	# clusters de combate; icone/texto mudam com selecao/recarga.
	mount_button = _round_button("🐴\nMontar", 86, Color.html("#92400E"), 18)
	mount_button.pressed.connect(func() -> void: game.press_mount())
	_place(mount_button, Control.PRESET_CENTER_BOTTOM, Vector2(-348, -208))

func _build_skill_slots() -> void:
	skill_panel = PanelContainer.new()
	skill_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := _panel_style(0.85)
	s.content_margin_left = 12; s.content_margin_right = 12
	s.content_margin_top = 10; s.content_margin_bottom = 10
	skill_panel.add_theme_stylebox_override("panel", s)
	skill_panel.size = Vector2(442, 86)
	_place(skill_panel, Control.PRESET_CENTER_BOTTOM, Vector2(-221, -100))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	skill_panel.add_child(row)
	skill_slots.clear()
	skill_slot_overlays.clear()
	skill_slot_labels.clear()
	for i in range(6):
		var slot := _rect_button("·", Vector2(63, 63), TEAL_DARK, 27)
		var captured := i
		slot.button_down.connect(func() -> void: game.press_skill_slot(captured))
		var overlay := ColorRect.new()
		overlay.color = _alpha(NAVY, 0.72)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.size = Vector2(63, 63)
		overlay.pivot_offset = Vector2(0, 63)
		overlay.scale.y = 0.0
		slot.add_child(overlay)
		var cd_label := _label("", 20, GOLD_LIGHT)
		cd_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot.add_child(cd_label)
		var num := _label(str(i + 1), 15, GOLD_LIGHT)
		num.position = Vector2(46, 40)
		slot.add_child(num)
		row.add_child(slot)
		skill_slots.append(slot)
		skill_slot_overlays.append(overlay)
		skill_slot_labels.append(cd_label)
	refresh_skill_slots()

## Icones/nomes dos 6 espacos conforme as habilidades equipadas.
func refresh_skill_slots() -> void:
	if game == null or game.player == null or skill_slots.is_empty():
		return
	for i in range(6):
		var skill := SkillSystem.slot_skill(game.player.state, i)
		var slot: Button = skill_slots[i]
		if skill.is_empty():
			slot.text = "·"
			slot.modulate = Color(1, 1, 1, 0.5)
			slot.tooltip_text = "Espaço vazio"
		else:
			slot.text = str(skill.get("icone", "✦"))
			slot.modulate = Color.WHITE
			slot.tooltip_text = str(skill["nome"])

func _build_skills() -> void:
	skills_dim = ColorRect.new()
	skills_dim.color = Color(0.01, 0.04, 0.09, 0.62)
	skills_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	skills_dim.visible = false
	root.add_child(skills_dim)
	skills_panel = SkillUI.new()
	root.add_child(skills_panel)
	skills_panel.build(game)

func set_skills_visible(open: bool) -> void:
	skills_dim.visible = open
	skills_panel.visible = open
	if open:
		_pop_in(skills_panel)

## Area segura + tamanhos de paineis conforme a tela real do aparelho.
func _apply_responsive() -> void:
	if root == null:
		return
	var visible := get_viewport().get_visible_rect().size
	var win := DisplayServer.window_get_size()
	var left := 0.0
	var top := 0.0
	var right := 0.0
	var bottom := 0.0
	if win.x > 0 and win.y > 0:
		var safe := DisplayServer.get_display_safe_area()
		if safe.size.x > 0 and safe.size.y > 0:
			var sx := visible.x / float(win.x)
			var sy := visible.y / float(win.y)
			left = clampf(safe.position.x * sx, 0.0, 90.0)
			top = clampf(safe.position.y * sy, 0.0, 60.0)
			right = clampf(visible.x - float(safe.position.x + safe.size.x) * sx, 0.0, 90.0)
			bottom = clampf(visible.y - float(safe.position.y + safe.size.y) * sy, 0.0, 60.0)
	root.offset_left = left
	root.offset_top = top
	root.offset_right = -right
	root.offset_bottom = -bottom
	var w := visible.x - left - right
	var h := visible.y - top - bottom
	# Telas mais estreitas: reduz levemente status e slots, sem cortar nada.
	if status_panel:
		var ss := clampf(w / 1180.0, 0.78, 1.0)
		status_panel.pivot_offset = Vector2.ZERO
		status_panel.scale = Vector2(ss, ss)
	if skill_panel:
		var ks := clampf((w - 600.0) / 442.0, 0.72, 1.0)
		skill_panel.pivot_offset = Vector2(skill_panel.size.x / 2.0, skill_panel.size.y)
		skill_panel.scale = Vector2(ks, ks)
	# Offsets diretos (position e absoluto e quebraria a centralizacao
	# ao reaplicar no resize).
	if pause_panel:
		var pw := minf(680.0, w - 32.0)
		var ph := minf(664.0, h - 32.0)
		pause_panel.offset_left = -pw / 2.0
		pause_panel.offset_right = pw / 2.0
		pause_panel.offset_top = -ph / 2.0
		pause_panel.offset_bottom = ph / 2.0
	if dialogue_panel:
		var dw := minf(840.0, w - 32.0)
		dialogue_panel.offset_left = -dw / 2.0
		dialogue_panel.offset_right = dw / 2.0
		dialogue_panel.offset_top = -312
		dialogue_panel.offset_bottom = -116
	if inventory_panel:
		inventory_panel._apply_size()
	if skills_panel:
		skills_panel._apply_size()
	if village_panel:
		village_panel._apply_size()
	if professions_panel:
		professions_panel._apply_size()
	if racial_panel:
		racial_panel._apply_size()
	if death_panel:
		var ew := minf(660.0, w - 32.0)
		death_panel.offset_left = -ew / 2.0
		death_panel.offset_right = ew / 2.0
		death_panel.offset_top = -170
		death_panel.offset_bottom = 170

func _panel() -> PanelContainer:
	var p := PanelContainer.new()
	var s := _style(_alpha(PANEL, 0.94), GOLD, 20, 2)
	s.content_margin_left = 28; s.content_margin_right = 28
	s.content_margin_top = 22; s.content_margin_bottom = 22
	p.add_theme_stylebox_override("panel", s)
	p.visible = false
	root.add_child(p)
	return p

func _build_dialogue() -> void:
	dialogue_panel = _panel()
	dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	# Painel sempre dentro da tela (celular): cresce para cima.
	dialogue_panel.offset_left = -470
	dialogue_panel.offset_right = 470
	dialogue_panel.offset_top = -300
	dialogue_panel.offset_bottom = -16
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	dialogue_panel.add_child(box)
	dialogue_title = _label("Mira, a Guia", 27, GOLD_LIGHT)
	box.add_child(dialogue_title)
	dialogue_label = _label("", 23)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.custom_minimum_size = Vector2(0, 64)
	box.add_child(dialogue_label)
	dialogue_actions = HBoxContainer.new()
	dialogue_actions.add_theme_constant_override("separation", 8)
	box.add_child(dialogue_actions)
	var close := _rect_button("Continuar", Vector2(0, 54))
	close.pressed.connect(func() -> void: dialogue_panel.visible = false)
	box.add_child(close)

func _pop_in(panel: PanelContainer) -> void:
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2(0.94, 0.94)
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.18)

func show_dialogue(text: String, title := "Mira, a Guia",
		actions: Array = []) -> void:
	# Altura conforme o texto, sempre dentro da tela do celular.
	var lines := int(ceil(float(text.length()) / 58.0)) + text.count("\n")
	dialogue_panel.offset_top = -clampf(215.0 + float(lines) * 31.0, 260.0, 600.0)
	dialogue_title.text = title
	dialogue_label.text = text
	for child in dialogue_actions.get_children():
		child.queue_free()
	for action in actions:
		var b := _rect_button(str(action[0]), Vector2(0, 54),
			Color.html("#B45309"), 21)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var callable: Callable = action[1]
		b.pressed.connect(func() -> void:
			dialogue_panel.visible = false
			callable.call())
		dialogue_actions.add_child(b)
	dialogue_panel.visible = true
	_pop_in(dialogue_panel)

func _build_village() -> void:
	village_dim = ColorRect.new()
	village_dim.color = Color(0.01, 0.04, 0.09, 0.62)
	village_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	village_dim.visible = false
	root.add_child(village_dim)
	village_panel = VillageUI.new()
	root.add_child(village_panel)
	village_panel.build(game)

func set_village_visible(open: bool) -> void:
	village_dim.visible = open
	village_panel.visible = open
	if open:
		_pop_in(village_panel)

func _build_levelup() -> void:
	# Painel de subida de nivel (nao bloqueia o jogo, some sozinho).
	levelup_panel = _panel()
	levelup_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	levelup_panel.offset_left = -330
	levelup_panel.offset_right = 330
	levelup_panel.offset_top = 118
	levelup_panel.offset_bottom = 286
	levelup_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	levelup_panel.add_child(box)
	var title := _label("✦ SUBIU DE NÍVEL! ✦", 32, GOLD_LIGHT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	levelup_label = _label("", 23)
	levelup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	levelup_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(levelup_label)

func show_level_up(text: String) -> void:
	levelup_label.text = text
	levelup_panel.visible = true
	_levelup_timer = 5.0
	_pop_in(levelup_panel)

func _build_pause() -> void:
	pause_panel = _panel()
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	var scroll := ScrollContainer.new()
	pause_panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	var title := _label("ETHERIA — Personagem", 34, GOLD_LIGHT)
	box.add_child(title)
	attr_box = VBoxContainer.new()
	box.add_child(attr_box)
	var quests_btn := _rect_button("📜 Missões · Loja · Ferreiro · Viagem", Vector2(0, 60), Color.html("#0F766E"), 24)
	quests_btn.pressed.connect(func() -> void:
		game.toggle_pause()
		game.toggle_village(true, "missoes"))
	box.add_child(quests_btn)
	var skills_btn := _rect_button("✦ Habilidades e especialização", Vector2(0, 60), Color.html("#B45309"), 25)
	skills_btn.pressed.connect(func() -> void:
		game.toggle_pause()
		game.toggle_skills(true))
	box.add_child(skills_btn)
	var inv_btn := _rect_button("🎒 Inventário e equipamentos", Vector2(0, 60), Color.html("#7C3AED"), 25)
	inv_btn.pressed.connect(func() -> void:
		game.toggle_pause()
		game.toggle_inventory(true))
	box.add_child(inv_btn)
	var prof_btn := _rect_button("⚒ Ofícios — profissões e fabricação", Vector2(0, 60), Color.html("#0F766E"), 25)
	prof_btn.pressed.connect(func() -> void:
		game.toggle_pause()
		game.toggle_professions(true))
	box.add_child(prof_btn)
	var racial_btn := _rect_button("🧬 Raça, habilidades raciais e despertar", Vector2(0, 60), Color.html("#9333EA"), 25)
	racial_btn.pressed.connect(func() -> void:
		game.toggle_pause()
		game.toggle_racial(true))
	box.add_child(racial_btn)
	var credits_btn := _rect_button("🎬 Créditos", Vector2(0, 56), Color.html("#92400E"), 24)
	credits_btn.pressed.connect(func() -> void: game.show_credits())
	box.add_child(credits_btn)
	var quality := _rect_button("Configurações: sombras ligadas/desligadas", Vector2(0, 56))
	quality.pressed.connect(func() -> void: game.toggle_shadows())
	box.add_child(quality)
	var save_btn := _rect_button("Salvar jogo", Vector2(0, 56))
	save_btn.pressed.connect(func() -> void: game.save_now(true))
	box.add_child(save_btn)
	var resume := _rect_button("Continuar jogando", Vector2(0, 56), Color.html("#15803D"))
	resume.pressed.connect(func() -> void: game.toggle_pause())
	box.add_child(resume)
	var title_btn := _rect_button("Salvar e voltar ao título", Vector2(0, 56), Color.html("#7C2D12"))
	title_btn.pressed.connect(func() -> void: game.back_to_title())
	box.add_child(title_btn)

## Previa do que +1 ponto neste atributo muda (dano/HP/MP/Vigor/critico).
func _attr_preview(p: Node, key: String) -> String:
	var attrs_now: Dictionary = p.attrs()
	var attrs_next := attrs_now.duplicate()
	attrs_next[key] = int(attrs_next[key]) + 1
	var level := int(p.state["level"])
	var equip_dano := float(p.equip_stats.get("dano", 0.0))
	var ap_now := float(Combat.attack_breakdown(str(p.state["classe"]),
		float(p.class_data["ataque_base"]), attrs_now, level, equip_dano)["total"])
	var ap_next := float(Combat.attack_breakdown(str(p.state["classe"]),
		float(p.class_data["ataque_base"]), attrs_next, level, equip_dano)["total"])
	var parts: Array = []
	if ap_next - ap_now >= 0.05:
		parts.append("dano +%.1f" % (ap_next - ap_now))
	var hp_gain := Progression.max_hp(attrs_next, level) - Progression.max_hp(attrs_now, level)
	if hp_gain >= 0.5:
		parts.append("HP +%d" % int(round(hp_gain)))
	var mp_gain := Progression.max_mp(attrs_next, level) - Progression.max_mp(attrs_now, level)
	if mp_gain >= 0.5:
		parts.append("MP +%d" % int(round(mp_gain)))
	var vig_gain := Progression.max_vigor(attrs_next, level) - Progression.max_vigor(attrs_now, level)
	if vig_gain >= 0.5:
		parts.append("Vigor +%d" % int(round(vig_gain)))
	var crit_gain := Combat.crit_chance(attrs_next) - Combat.crit_chance(attrs_now)
	if crit_gain >= 0.0005:
		parts.append("crítico +%.1f%%" % (crit_gain * 100.0))
	return "→ " + ", ".join(parts) if not parts.is_empty() else ""

func refresh_pause() -> void:
	for child in attr_box.get_children():
		child.queue_free()
	var p: Node = game.player
	var names := {"forca": "Força", "vitalidade": "Vitalidade", "agilidade": "Agilidade",
		"inteligencia": "Inteligência", "destreza": "Destreza", "espirito": "Espírito", "sorte": "Sorte"}
	var race_name := str(GameData.race_by_id(str(p.state.get("raca", "humano")))["nome"])
	var info := _label("%s — %s %s  Nv. %d\nPontos de atributo livres: %d  (5 por nível)\nMoedas: %d   Poções HP: %d   Poções MP: %d" % [
		str(p.state["nome"]), race_name, str(p.class_data["nome"]), int(p.state["level"]),
		int(p.state["unspent"]), int(p.state["moedas"]),
		int(p.state.get("pocoes_hp", 0)), int(p.state.get("pocoes_mp", 0))], 22)
	attr_box.add_child(info)
	# Titulo final + New Game+ (v0.17.0), salvos no perfil.
	if bool(p.state.get("titulo_conquistador", false)):
		var title_label := _label("👑 Título: Conquistador da Torre — torre completa 10/10!", 22, GOLD_LIGHT)
		title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		attr_box.add_child(title_label)
	if bool(p.state.get("ng_plus_desbloqueado", false)):
		var ng_active := bool(p.state.get("ng_plus_ativo", false))
		var ng_info := _label("🌅 New Game+ %s (ciclos: %d): replay com inimigos +5 níveis e recompensas maiores. Personagem, itens, missões e título preservados; pode desligar quando quiser." % [
			"ATIVO" if ng_active else "desligado",
			int(p.state.get("ng_plus_ciclos", 0))], 20, GOLD_LIGHT)
		ng_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		attr_box.add_child(ng_info)
		var ng_btn := _rect_button("🌅 Desligar New Game+" if ng_active else "🌅 Ligar New Game+ (inimigos +5 níveis)",
			Vector2(0, 56), Color.html("#B45309"), 23)
		ng_btn.pressed.connect(func() -> void:
			game.toggle_ng_plus()
			refresh_pause())
		attr_box.add_child(ng_btn)
	else:
		var ng_hint := _label("🌅 New Game+: conclua a torre (Andar 10) para desbloquear o replay com inimigos mais fortes.", 19)
		ng_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		attr_box.add_child(ng_hint)
	# Status de combate (v0.4.1): faixa de dano, critico e defesa.
	var b: Dictionary = p.attack_breakdown()
	var defs: Dictionary = p.defenses()
	var tipo := "mágico" if str(b["tipo"]) == "magico" else "físico"
	var stats := _label("⚔ Dano %s: %d–%d  (crítico %.0f%% ×%.2f)\n🛡 Defesa física −%.0f%% · mágica −%.0f%%\nHP %d · MP %d · Vigor %d\nDano vem de: %s (principal) + equipamentos %d + nível %d" % [
		tipo, int(round(float(b["minimo"]))), int(round(float(b["maximo"]))),
		p.crit_chance() * 100.0, p.crit_multiplier(),
		float(defs["reducao_fisica"]) * 100.0,
		float(defs["reducao_magica"]) * 100.0,
		int(p.max_hp()), int(p.max_mp()), int(p.max_vigor()),
		str(names[str(b["atributo_principal"])]),
		int(round(float(b["equipamentos"]))),
		int(round(float(b["nivel"])))], 21, GOLD_LIGHT)
	stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	attr_box.add_child(stats)
	for key in Progression.ATTRIBUTES:
		var row := HBoxContainer.new()
		var equip_bonus := int(p.attrs()[key]) - int(p.state["attrs"][key])
		var bonus_text := " (+%d equip.)" % equip_bonus if equip_bonus != 0 else ""
		var label := _label("%s: %d%s  %s" % [names[key],
			int(p.state["attrs"][key]), bonus_text, _attr_preview(p, key)], 20)
		label.custom_minimum_size = Vector2(470, 46)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(label)
		var plus := _rect_button("+1", Vector2(92, 46), TEAL_DARK, 22)
		plus.disabled = int(p.state["unspent"]) <= 0
		var captured: String = key
		plus.pressed.connect(func() -> void: game.spend_attribute(captured))
		row.add_child(plus)
		attr_box.add_child(row)
	var lines: Array = []
	for k in (p.state["materiais"] as Dictionary).keys():
		lines.append("%s ×%d" % [k, int(p.state["materiais"][k])])
	var mats := _label("Materiais: " + (", ".join(lines) if not lines.is_empty() else "nenhum ainda"), 20)
	mats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	attr_box.add_child(mats)
	# Montarias (v0.13.0): posse, selecao e regras no menu de pausa.
	var owned: Array = game.owned_mounts()
	var mount_title := _label("🐴 Montarias (+60% velocidade, desmonta em combate)", 21, GOLD_LIGHT)
	mount_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	attr_box.add_child(mount_title)
	if owned.is_empty():
		var hint := _label("Nenhuma ainda. Conclua \"Selas para a jornada\" com Orun, nas Terras de Ignis (Andar 6), para ganhar o Cavalo e o Lobo Gigante.", 19)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		attr_box.add_child(hint)
	else:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		attr_box.add_child(row)
		for mount_id in owned:
			var mount_info: Dictionary = game.MOUNT_INFO[str(mount_id)]
			var selected: bool = str(mount_id) == game.selected_mount()
			var btn := _rect_button("%s %s%s" % [str(mount_info["icone"]),
				str(mount_info["nome"]), " ✓" if selected else ""],
				Vector2(0, 56), Color.html("#92400E") if selected else TEAL_DARK, 22)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var captured := str(mount_id)
			btn.pressed.connect(func() -> void: game.select_mount(captured))
			row.add_child(btn)
		var mount_hint := _label("Toque em Montar no HUD (ou tecla M). Invocar leva um instante e tem recarga; ataque, habilidade, esquiva, interação, portal e combate desmontam.", 18)
		mount_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		attr_box.add_child(mount_hint)

func _build_inventory() -> void:
	inventory_dim = ColorRect.new()
	inventory_dim.color = Color(0.01, 0.04, 0.09, 0.62)
	inventory_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	inventory_dim.visible = false
	root.add_child(inventory_dim)
	inventory_panel = InventoryUI.new()
	root.add_child(inventory_panel)
	inventory_panel.build(game)

func set_inventory_visible(open: bool) -> void:
	inventory_dim.visible = open
	inventory_panel.visible = open
	if open:
		_pop_in(inventory_panel)

func _build_professions() -> void:
	professions_dim = ColorRect.new()
	professions_dim.color = Color(0.01, 0.04, 0.09, 0.62)
	professions_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	professions_dim.visible = false
	root.add_child(professions_dim)
	professions_panel = ProfessionUI.new()
	root.add_child(professions_panel)
	professions_panel.build(game)

func set_professions_visible(open: bool) -> void:
	professions_dim.visible = open
	professions_panel.visible = open
	if open:
		_pop_in(professions_panel)

func _build_racial() -> void:
	racial_dim = ColorRect.new()
	racial_dim.color = Color(0.01, 0.04, 0.09, 0.62)
	racial_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	racial_dim.visible = false
	root.add_child(racial_dim)
	racial_panel = RacialUI.new()
	root.add_child(racial_panel)
	racial_panel.build(game)

func set_racial_visible(open: bool) -> void:
	racial_dim.visible = open
	racial_panel.visible = open
	if open:
		_pop_in(racial_panel)

func _build_death() -> void:
	death_panel = _panel()
	death_panel.set_anchors_preset(Control.PRESET_CENTER)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	death_panel.add_child(box)
	var title := _label("Você caiu...", 40, GOLD_LIGHT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var desc := _label("A torre não toma seu progresso: sem perda de XP, níveis ou equipamentos.\nVocê desperta na vila com Exaustão temporária.", 22)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(desc)
	var btn := _rect_button("Despertar na vila", Vector2(0, 64), Color.html("#15803D"), 26)
	btn.pressed.connect(func() -> void: game.respawn_player())
	box.add_child(btn)

func toast(text: String) -> void:
	toast_label.text = text
	toast_label.modulate.a = 1.0
	toast_label.pivot_offset = toast_label.size / 2.0
	toast_label.scale = Vector2(0.92, 0.92)
	create_tween().tween_property(toast_label, "scale", Vector2.ONE, 0.2)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_toast_timer = 3.2

func _quest_text(p: Node) -> Array:
	var lines := QuestSystem.tracker_lines(p.state)
	# Missao racial tambem no rastreador (v0.9.0).
	return [lines[0], str(lines[1]) + "\n" + RacialSystem.tracker_line(p.state)]

func _process(delta: float) -> void:
	if _levelup_timer > 0.0:
		_levelup_timer -= delta
		if _levelup_timer <= 0.0 and levelup_panel:
			levelup_panel.visible = false
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer < 0.8:
			toast_label.modulate.a = maxf(_toast_timer / 0.8, 0.0)
	if game == null or game.player == null:
		return
	var p: Node = game.player
	hp_bar.value = 100.0 * p.hp / maxf(p.max_hp(), 1.0)
	mp_bar.value = 100.0 * p.mp / maxf(p.max_mp(), 1.0)
	vigor_bar.value = 100.0 * p.vigor / maxf(p.max_vigor(), 1.0)
	hp_text.text = "HP %d / %d" % [int(round(p.hp)), int(round(p.max_hp()))]
	mp_text.text = "MP %d / %d" % [int(round(p.mp)), int(round(p.max_mp()))]
	vigor_text.text = "Vigor %d" % int(p.vigor)
	var need := Progression.xp_for_next_level(int(p.state["level"]))
	xp_bar.value = 100.0 if need == 0 else 100.0 * float(p.state["xp"]) / float(need)
	var exh := "  [Exausto]" if p.exhaustion_timer > 0.0 else ""
	# Veneno do Pantano (v0.12.0): icone visivel junto ao nome.
	if float(game.get("poison_timer")) > 0.0:
		exh += "  [☠ Veneno]"
	if game.has_method("_in_lava") and game._in_lava():
		exh += "  [🔥 Lava]"
	if bool(p.state.get("ng_plus_ativo", false)):
		exh += "  🌅 NG+"
	if bool(p.state.get("titulo_conquistador", false)):
		name_label.add_theme_font_size_override("font_size", 20)
		name_label.text = "👑 %s · Conquistador da Torre%s" % [str(p.state["nome"]), exh]
	else:
		name_label.add_theme_font_size_override("font_size", 25)
		name_label.text = "%s · %s%s" % [str(p.state["nome"]), str(p.class_data["nome"]), exh]
	level_label.text = str(int(p.state["level"]))
	coins_label.text = "◉ %d" % int(p.state["moedas"])
	var hours := DayCycle.now_hours()
	var icon := "☀" if hours >= 6.0 and hours < 18.0 else "☾"
	# Clima do andar + fase da lua (v0.10.0), sempre visiveis no HUD.
	var weather_info := WeatherSystem.weather_info(
		str(game.weather.current_weather) if game.weather else "limpo")
	var moon_info := DayCycle.moon_phase_now()
	clock_label.text = "%s %s · %s · %s %s · %s %s" % [icon,
		DayCycle.clock_text(), game.floor_name(int(game.current_floor)),
		str(weather_info["icone"]), str(weather_info["nome"]),
		str(moon_info["icone"]), str(moon_info["nome"])]
	# Habilidades: botao Hab. (espaco 1) + 6 espacos com recarga propria.
	var slot1 := SkillSystem.slot_skill(p.state, 0)
	var skill_total := float(slot1.get("recarga", 1.0))
	if p.skill_cooldown > 0.0:
		skill_button.text = "✦\n%.0fs" % ceilf(p.skill_cooldown)
	else:
		skill_button.text = "%s\nHab." % str(slot1.get("icone", "✦"))
	for i in range(mini(6, skill_slots.size())):
		var sk := SkillSystem.slot_skill(p.state, i)
		var cd := 0.0
		var total := 1.0
		if not sk.is_empty():
			cd = float(p.skill_cooldowns.get(str(sk["id"]), 0.0))
			total = maxf(float(sk.get("recarga", 1.0)), 0.01)
		skill_slot_overlays[i].scale.y = clampf(cd / total, 0.0, 1.0)
		skill_slot_labels[i].text = "%.0fs" % ceilf(cd) if cd > 0.0 else ""
	# Botoes raciais: icone, recarga e cadeado do despertar (v0.9.0).
	if racial_button:
		var active := RacialSystem.active(p.state)
		racial_button.text = "%s\n%.0fs" % [str(active.get("icone", "🧬")),
			ceilf(p.racial_cooldown)] if p.racial_cooldown > 0.0 \
			else "%s\nRaça" % str(active.get("icone", "🧬"))
		racial_button.modulate = Color(1, 1, 1, 0.55) \
			if p.racial_cooldown > 0.0 else Color.WHITE
	if awakening_button:
		var awakened := RacialSystem.is_awakened(p.state)
		var aw := RacialSystem.awakening_ability(p.state)
		if not awakened:
			awakening_button.text = "🔒\nDespertar"
			awakening_button.modulate = Color(1, 1, 1, 0.6)
		elif p.awakening_cooldown > 0.0:
			awakening_button.text = "🌟\n%.0fs" % ceilf(p.awakening_cooldown)
			awakening_button.modulate = Color(1, 1, 1, 0.55)
		else:
			awakening_button.text = "🌟\nDespertar"
			awakening_button.modulate = Color.WHITE
	var hp_potions := int(p.state.get("pocoes_hp", 0))
	var mp_potions := int(p.state.get("pocoes_mp", 0))
	potion_badge.text = str(hp_potions)
	mp_potion_badge.text = str(mp_potions)
	potion_button.modulate = Color(1, 1, 1, 1) if hp_potions > 0 else Color(1, 1, 1, 0.45)
	mp_potion_button.modulate = Color(1, 1, 1, 1) if mp_potions > 0 else Color(1, 1, 1, 0.45)
	# Botao de montaria: estado sempre legivel (v0.13.0).
	if mount_button:
		var owned_mounts: Array = game.owned_mounts()
		if owned_mounts.is_empty():
			mount_button.text = "🔒\nMontar"
			mount_button.modulate = Color(1, 1, 1, 0.55)
		elif p.mounted:
			mount_button.text = "%s\nDescer" % str(
				game.MOUNT_INFO[p.mount_id]["icone"])
			mount_button.modulate = Color.WHITE
		elif float(game.mount_cast_timer) > 0.0:
			mount_button.text = "✦\nChamando"
			mount_button.modulate = Color(1, 1, 1, 0.75)
		elif float(game.mount_cooldown) > 0.0:
			mount_button.text = "%s\n%.0fs" % [str(
				game.MOUNT_INFO[game.selected_mount()]["icone"]),
				ceilf(float(game.mount_cooldown))]
			mount_button.modulate = Color(1, 1, 1, 0.6)
		else:
			mount_button.text = "%s\nMontar" % str(
				game.MOUNT_INFO[game.selected_mount()]["icone"])
			mount_button.modulate = Color.WHITE
	var destino := ProfessionSystem.destino(p.state)
	destino_label.text = "🎯 Destino da Caçada: %d/%d" % [
		int(destino["contador"]), int(destino["meta"])]
	var quest := _quest_text(p)
	var quest_key: String = str(quest[0]) + "|" + str(quest[1])
	if quest_key != _quest_cache:
		_quest_cache = quest_key
		quest_title.text = quest[0]
		quest_desc.text = quest[1]
