class_name Player
extends CharacterBody3D
## Personagem jogavel v0.1: corpo primitivo estilizado com cor da classe,
## andar/correr/pular, esquiva com i-frames (custa Vigor), combo de 3 golpes
## por toques, habilidade da classe, HP/MP/Vigor, morte -> Exaustao (Doc 03).

var game: Node = null
var class_data: Dictionary = {}
var state: Dictionary = {}  # nome, classe, level, xp, attrs, unspent, moedas, materiais, pocoes
var hp := 100.0
var mp := 50.0
var vigor := 100.0
var move_input := Vector2.ZERO  # fornecido pelo HUD/teclado (relativo a camera)
var cam_yaw := 0.0
var external_push := Vector3.ZERO  # correntes/rajadas do Celeste (v0.14.0)
var facing_yaw := 0.0
var combo_step := 0
var combo_timer := 0.0
var attack_timer := 0.0
var dodge_timer := 0.0
var dodge_dir := Vector3.ZERO
var skill_cooldown := 0.0
var exhaustion_timer := 0.0
var dead := false
var body_root: Node3D
var arm_r: Node3D
var arm_l: Node3D
var leg_r: Node3D
var leg_l: Node3D
var weapon_root: Node3D
var anim_t := 0.0
var hurt_flash := 0.0
var base_scale := Vector3.ONE  # escala visual da raca (sem efeito em atributos)
var equip_stats: Dictionary = {}  # totais de equipamentos/conjunto (Doc 05)
var passives: Dictionary = {}  # passivas de habilidades/especializacao (v0.5)
var buffs: Dictionary = {}  # stat -> {valor, tempo}
var shield := 0.0  # escudo absorvente de habilidades defensivas
var skill_cooldowns: Dictionary = {}  # skill_id -> segundos restantes
var racial_cooldown := 0.0  # ativa racial (botao proprio, v0.9.0)
var awakening_cooldown := 0.0  # despertar (botao proprio, v0.9.0)
var phase_timer := 0.0  # invulnerabilidade eterea/transcendencia
var glide_timer := 0.0  # planar celestial (voo completo pendente)
var unstoppable_timer := 0.0  # determinacao humana
var weapon_aura: Node3D = null
# Montarias (v0.13.0): transporte basico aprovado — cavalo e lobo
# gigante, +60% de velocidade, sem vantagem de combate (desmonta ao
# lutar). Visual chibi original com o jogador sentado na sela.
var mounted := false
var mount_id := ""
var mount_root: Node3D = null
var _mount_legs: Array = []
var _mount_tail: Node3D = null
var _mount_head: Node3D = null
const MOUNT_SPEED_MULT := 1.6
const MOUNT_SEAT_Y := 1.02

const GRAVITY := 22.0
const DODGE_COST := 25.0
const DODGE_TIME := 0.32

func setup(p_state: Dictionary, p_game: Node) -> void:
	state = p_state
	game = p_game
	ItemSystem.ensure_state(state)  # mochila/equipamentos + migracao de save
	SkillSystem.ensure_state(state)  # habilidades/dominio + migracao (v0.5)
	RacialSystem.ensure_state(state)  # raca/despertar + migracao (v0.9.0)
	passives = _merged_passives()
	class_data = GameData.class_by_id(str(state["classe"]))
	collision_layer = 2
	collision_mask = 1
	equip_stats = ItemSystem.equipment_totals(state)
	_build_visual()
	refresh_equipment_visual()
	hp = max_hp()
	mp = max_mp()
	vigor = max_vigor()

func attrs() -> Dictionary:
	# Atributos base + bonus de equipamentos/conjunto (Doc 05).
	var out: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		out[key] = int(state["attrs"].get(key, 0)) + int(round(float(equip_stats.get(key, 0.0))))
	return out

## Passivas de habilidades/especializacao + passiva racial (v0.9.0).
func _merged_passives() -> Dictionary:
	var totals := SkillSystem.passive_totals(state)
	for key in RacialSystem.passive_totals(state).keys():
		totals[key] = float(totals.get(key, 0.0)) \
			+ float(RacialSystem.passive_totals(state)[key])
	return totals

func refresh_skills() -> void:
	passives = _merged_passives()
	hp = minf(hp, max_hp())
	mp = minf(mp, max_mp())
	vigor = minf(vigor, max_vigor())

func buff_value(stat: String) -> float:
	var b: Dictionary = buffs.get(stat, {})
	return float(b.get("valor", 0.0)) if float(b.get("tempo", 0.0)) > 0.0 else 0.0

func refresh_equipment() -> void:
	equip_stats = ItemSystem.equipment_totals(state)
	hp = minf(hp, max_hp())
	mp = minf(mp, max_mp())
	vigor = minf(vigor, max_vigor())
	refresh_equipment_visual()

func defenses() -> Dictionary:
	var defs := Combat.player_defenses(attrs(), int(state["level"]),
		float(equip_stats.get("defesa", 0.0)))
	var mult := 1.0 + float(passives.get("defesa_pct", 0.0)) + buff_value("defesa")
	for key in ["fisica", "magica"]:
		defs[key] = float(defs[key]) * mult
	defs["reducao_fisica"] = Combat.defense_reduction(float(defs["fisica"]), int(state["level"]))
	defs["reducao_magica"] = Combat.defense_reduction(float(defs["magica"]), int(state["level"]))
	return defs

func defense() -> float:
	return float(defenses()["fisica"])

func crit_chance() -> float:
	return clampf(Combat.crit_chance(attrs(), float(equip_stats.get("critico", 0.0)))
		+ float(passives.get("critico", 0.0)) + buff_value("critico"),
		0.0, Combat.CRIT_CAP)

func crit_multiplier() -> float:
	return Combat.crit_multiplier(attrs())

func refresh_equipment_visual() -> void:
	# Brilho da arma conforme a raridade equipada (visual bonito/legivel).
	if weapon_root == null:
		return
	if weapon_aura:
		weapon_aura.queue_free()
		weapon_aura = null
	var weapon: Dictionary = (state.get("equipamentos", {}) as Dictionary).get("arma", {})
	if weapon.is_empty():
		return
	var rarity := str(weapon.get("raridade", "comum"))
	var element := ItemSystem.element_of(weapon)
	if rarity == "comum" and int(weapon.get("aprimoramento", 0)) == 0 \
			and element == "":
		return
	weapon_aura = Node3D.new()
	weapon_root.add_child(weapon_aura)
	# Brilho do encantamento elemental tem prioridade visual (v0.8.0).
	var color := ItemSystem.element_color(element) if element != "" \
		else ItemSystem.rarity_color(rarity)
	var ring := Prim.torus(weapon_aura, 0.2, 0.26, Vector3(0, -0.35, 0), color, 1.1)
	ring.rotation.x = deg_to_rad(72)
	Prim.sphere(weapon_aura, 0.07, Vector3(0.18, -0.62, 0.08), color, 1.2)
	Prim.sphere(weapon_aura, 0.055, Vector3(-0.16, -0.12, -0.06), color, 1.2)

func max_hp() -> float:
	return (Progression.max_hp(attrs(), int(state["level"]))
		+ float(equip_stats.get("hp", 0.0))) * (1.0 + float(passives.get("hp_pct", 0.0)))

func max_mp() -> float:
	return (Progression.max_mp(attrs(), int(state["level"]))
		+ float(equip_stats.get("mp", 0.0))) * (1.0 + float(passives.get("mp_pct", 0.0)))

func max_vigor() -> float:
	return (Progression.max_vigor(attrs(), int(state["level"]))
		+ float(equip_stats.get("vigor", 0.0))) * (1.0 + float(passives.get("vigor_pct", 0.0)))

func is_magic_class() -> bool:
	return Combat.is_magic_class(str(state["classe"]))

## Detalhamento do dano (v0.4.1): classe + equipamentos (arma/raridade/
## aprimoramento/conjunto, com requisito de nivel) + atributo principal
## da classe e secundario com rendimento decrescente + nivel.
func attack_breakdown() -> Dictionary:
	var b := Combat.attack_breakdown(str(state["classe"]),
		float(class_data["ataque_base"]), attrs(), int(state["level"]),
		float(equip_stats.get("dano", 0.0)))
	# Encantamento elemental (v0.8.0): pedras na arma somam dano %.
	b["total"] = float(b["total"]) * (1.0 + float(passives.get("dano_pct", 0.0))
		+ buff_value("dano") + float(equip_stats.get("dano_elemental", 0.0)))
	if exhaustion_timer > 0.0:
		b["total"] = float(b["total"]) * 0.8  # Exaustao (Doc 03)
		b["minimo"] = float(b["total"]) * Combat.VARIANCE_MIN
		b["maximo"] = float(b["total"]) * Combat.VARIANCE_MAX
	return b

func attack_power() -> float:
	return float(attack_breakdown()["total"])

func _build_visual() -> void:
	# Chibi fofo estilo MMORPG anime classico (inspiracao generica, arte
	# original): cabecao expressivo, corpo compacto, cores vibrantes.
	# Beleza e organizacao primeiro (pedidos do Leon).
	body_root = Node3D.new()
	add_child(body_root)
	var accent := Color.html(str(class_data.get("cor", "#e74c3c")))
	var race_id := str(state.get("raca", "humano"))
	var skin := Color(0.98, 0.80, 0.66)
	var hair_color := Color(0.32, 0.19, 0.1)  # humano: castanho (retrato)
	match race_id:
		"elfo":
			skin = Color(0.99, 0.86, 0.72)
			hair_color = Color(0.88, 0.9, 0.94)  # prateado longo
		"anao":
			skin = Color(0.96, 0.76, 0.6)
			hair_color = Color(0.62, 0.3, 0.12)  # ruivo acobreado
		"draconiano":
			skin = Color(0.92, 0.74, 0.6)
			hair_color = Color(0.1, 0.14, 0.2)
		"feral":
			hair_color = Color(0.85, 0.45, 0.16)  # laranja
		"etereo":
			skin = Color(0.82, 0.92, 1.0)
			hair_color = Color(0.72, 0.88, 1.0)
		"umbrano":
			skin = Color(0.88, 0.78, 0.72)
			hair_color = Color(0.16, 0.12, 0.3)
		"celestial":
			skin = Color(0.99, 0.86, 0.7)
			hair_color = Color(0.95, 0.8, 0.42)  # loiro dourado
	var navy := Color(0.07, 0.16, 0.26)
	var cloth_mat := Prim.tex_mat("cloth", navy.lightened(0.14), Vector2(2, 2))
	var accent_mat := Prim.tex_mat("cloth", accent, Vector2(2, 2))
	var leather_mat := Prim.tex_mat("leather", Color(0.4, 0.26, 0.15), Vector2(1.5, 1))
	var gold_mat := Prim.gloss_mat(Color(0.91, 0.72, 0.29), 0.32, 0.65, 0.25)
	# Pernas navy + botas de couro com fivela dourada
	leg_l = Node3D.new(); leg_l.position = Vector3(-0.16, 0.78, 0); body_root.add_child(leg_l)
	leg_r = Node3D.new(); leg_r.position = Vector3(0.16, 0.78, 0); body_root.add_child(leg_r)
	Prim.box_m(leg_l, Vector3(0.23, 0.68, 0.27), Vector3(0, -0.34, 0), cloth_mat)
	Prim.box_m(leg_r, Vector3(0.23, 0.68, 0.27), Vector3(0, -0.34, 0), cloth_mat)
	Prim.box_m(leg_l, Vector3(0.22, 0.14, 0.36), Vector3(0, -0.72, 0.06), leather_mat)
	Prim.box_m(leg_r, Vector3(0.22, 0.14, 0.36), Vector3(0, -0.72, 0.06), leather_mat)
	# Torso: tunica navy, faixa da classe, cinto de couro e medalhao dourado
	Prim.box_m(body_root, Vector3(0.66, 0.68, 0.4), Vector3(0, 1.18, 0), cloth_mat)
	Prim.box_m(body_root, Vector3(0.68, 0.34, 0.42), Vector3(0, 1.34, 0), accent_mat)
	Prim.box_m(body_root, Vector3(0.6, 0.07, 0.36), Vector3(0, 1.16, 0), gold_mat)
	Prim.box_m(body_root, Vector3(0.6, 0.15, 0.36), Vector3(0, 0.9, 0), leather_mat)
	Prim.sphere_m(body_root, 0.09, Vector3(0, 1.36, 0.2), gold_mat)
	Prim.sphere_m(body_root, 0.045, Vector3(0, 1.36, 0.27),
		Prim.gloss_mat(Color(0.1, 0.85, 0.78), 0.15, 0.0, 0.8))
	# Saia da tunica (silhueta chibi) + sombra de contato macia
	var skirt := Prim.cylinder_m(body_root, 0.34, 0.48, 0.34, Vector3(0, 0.78, 0), accent_mat)
	skirt.scale.z = 0.78
	Prim.soft_disc(body_root, 0.52, Vector3(0, 0.03, 0), 0.26)
	# Ombreiras da classe com trim dourado
	for sx in [-1.0, 1.0]:
		Prim.sphere_m(body_root, 0.17, Vector3(sx * 0.38, 1.54, 0), accent_mat)
		Prim.torus_m(body_root, 0.13, 0.17, Vector3(sx * 0.38, 1.46, 0), gold_mat).rotation.x = deg_to_rad(90)
	# Cabeca anime: rosto, cabelo da raca, olhos
	Prim.sphere(body_root, 0.34, Vector3(0, 1.86, 0), skin)
	var hair := Prim.sphere(body_root, 0.37, Vector3(0, 2.0, -0.04), hair_color)
	hair.scale = Vector3(1, 0.84, 1)
	# Franja volumosa em mechinhas + brilho no cabelo
	for i in range(5):
		var spike := Prim.cone(body_root, 0.11, 0.4, Vector3(-0.22 + i * 0.11, 2.3, -0.02), hair_color)
		spike.rotation.z = deg_to_rad(-20 + i * 10)
		var fringe := Prim.sphere(body_root, 0.13, Vector3(-0.24 + i * 0.12, 2.08, 0.24), hair_color)
		fringe.scale = Vector3(1, 0.72, 0.7)
	var shine := Prim.sphere(body_root, 0.16, Vector3(-0.14, 2.18, 0.2), hair_color.lightened(0.35))
	shine.scale = Vector3(1.25, 0.4, 0.55)
	shine.rotation.z = deg_to_rad(-18)
	# Olhos anime grandes: branco, iris colorida, pupila e brilho
	var iris := accent.lerp(Color(0.15, 0.35, 0.75), 0.45)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(body_root, 0.075, Vector3(sx * 0.13, 1.86, 0.3), Color.WHITE)
		white.scale = Vector3(0.82, 1.25, 0.45)
		var ir := Prim.sphere(body_root, 0.052, Vector3(sx * 0.13, 1.85, 0.345), iris, 0.35)
		ir.scale = Vector3(0.85, 1.3, 0.4)
		Prim.sphere(body_root, 0.026, Vector3(sx * 0.13, 1.85, 0.375), Color(0.05, 0.05, 0.1))
		Prim.sphere(body_root, 0.02, Vector3(sx * 0.115, 1.9, 0.39), Color.WHITE, 0.9)
		# Bochecha rosada fofa
		var blush := Prim.sphere(body_root, 0.07, Vector3(sx * 0.22, 1.74, 0.27), Color(1, 0.62, 0.62), 0.0, 0.55)
		blush.scale = Vector3(1.15, 0.55, 0.35)
	# Boquinha sorridente
	var mouth := Prim.torus(body_root, 0.035, 0.055, Vector3(0, 1.73, 0.33), Color(0.62, 0.3, 0.28))
	mouth.scale = Vector3(1, 0.62, 0.4)
	# Cachecol teal do design + faixa da classe
	var scarf := Prim.torus_m(body_root, 0.16, 0.27, Vector3(0, 1.58, 0),
		Prim.tex_mat("cloth", Color(0.08, 0.62, 0.58), Vector2(3, 1)))
	scarf.rotation.x = deg_to_rad(90)
	# Bracos com manga da classe e bracelete dourado
	arm_l = Node3D.new(); arm_l.position = Vector3(-0.38, 1.5, 0); body_root.add_child(arm_l)
	arm_r = Node3D.new(); arm_r.position = Vector3(0.38, 1.5, 0); body_root.add_child(arm_r)
	Prim.box_m(arm_l, Vector3(0.18, 0.62, 0.2), Vector3(0, -0.3, 0), accent_mat)
	Prim.box_m(arm_r, Vector3(0.18, 0.62, 0.2), Vector3(0, -0.3, 0), accent_mat)
	Prim.box_m(arm_l, Vector3(0.2, 0.1, 0.22), Vector3(0, -0.56, 0), gold_mat)
	Prim.box_m(arm_r, Vector3(0.2, 0.1, 0.22), Vector3(0, -0.56, 0), gold_mat)
	Prim.sphere(arm_l, 0.1, Vector3(0, -0.68, 0), skin)
	Prim.sphere(arm_r, 0.1, Vector3(0, -0.68, 0), skin)
	_apply_race_visual(race_id, accent)
	weapon_root = Node3D.new()
	weapon_root.position = Vector3(0, -0.64, 0.05)
	arm_r.add_child(weapon_root)
	_build_weapon(str(class_data.get("arma", "espada")), accent)
	Prim.collision_capsule(self, 0.36, 1.7, Vector3(0, 0.9, 0))
	Prim.label3d(self, str(state["nome"]), Vector3(0, 2.55, 0), Color.WHITE, 48)

func _build_weapon(kind: String, accent: Color) -> void:
	# Arma inicial visivel para TODAS as classes (correcao v0.4.0: magos
	# com cajado de cristal na mao; arqueiro com arco e flecha; clerigo
	# com maca sagrada; invocador com grimorio e orbe).
	var steel := Color(0.85, 0.88, 0.92)
	var steel_mat := Prim.gloss_mat(steel, 0.22, 0.85)
	var gold_mat := Prim.gloss_mat(Color(0.91, 0.72, 0.29), 0.3, 0.7, 0.2)
	var wood_mat := Prim.tex_mat("bark", Color(0.85, 0.68, 0.5), Vector2(1, 2))
	var class_id := str(state.get("classe", ""))
	if class_id in ["mago_elemental", "mago_arcano"]:
		# Cajado: cabo de madeira longo, garra dourada e cristal brilhante
		# (laranja elemental / roxo arcano).
		var crystal := Color(1.0, 0.52, 0.16) if class_id == "mago_elemental" else Color(0.62, 0.38, 1.0)
		Prim.cylinder_m(weapon_root, 0.04, 0.05, 1.75, Vector3(0, -0.42, 0), wood_mat)
		Prim.torus_m(weapon_root, 0.1, 0.15, Vector3(0, 0.34, 0), gold_mat).rotation.x = deg_to_rad(90)
		for i in range(3):
			var claw := Prim.cone_m(weapon_root, 0.035, 0.3,
				Vector3(sin(i * TAU / 3.0) * 0.13, 0.42, cos(i * TAU / 3.0) * 0.13), gold_mat)
			claw.rotation.z = deg_to_rad(-18) * cos(i * TAU / 3.0)
			claw.rotation.x = deg_to_rad(18) * sin(i * TAU / 3.0)
		var gem := Prim.sphere(weapon_root, 0.17, Vector3(0, 0.52, 0), crystal, 1.5)
		gem.scale = Vector3(0.82, 1.25, 0.82)
		Prim.sphere(weapon_root, 0.07, Vector3(-0.05, 0.62, 0.1), Color.WHITE, 1.2)
		Prim.ambient_particles(weapon_root, "Cristal", Vector3(0, 0.52, 0),
			Vector3(0.16, 0.2, 0.16), Color(crystal.r, crystal.g, crystal.b, 0.9),
			18, 0.8, Vector3(0, 0.35, 0), Vector3.ZERO, 0.05)
		return
	match kind:
		"espada", "espada_escudo":
			Prim.box_m(weapon_root, Vector3(0.07, 0.95, 0.16), Vector3(0, -0.55, 0), steel_mat)
			Prim.cone(weapon_root, 0.08, 0.22, Vector3(0, -1.12, 0), steel)
			Prim.box_m(weapon_root, Vector3(0.3, 0.07, 0.2), Vector3(0, -0.08, 0), gold_mat)
			Prim.sphere(weapon_root, 0.055, Vector3(0, -0.08, 0.1), accent, 0.7)
			if kind == "espada_escudo":
				Prim.box_m(arm_l, Vector3(0.08, 0.78, 0.58), Vector3(-0.16, -0.45, 0.1),
					Prim.tex_mat("cloth", Color(0.1, 0.22, 0.38), Vector2(1.5, 2)))
				Prim.box_m(arm_l, Vector3(0.04, 0.6, 0.1), Vector3(-0.22, -0.45, 0.1), gold_mat)
				Prim.sphere(arm_l, 0.12, Vector3(-0.23, -0.45, 0.1), accent, 0.4)
		"adagas":
			for hand in [weapon_root]:
				Prim.box_m(hand, Vector3(0.05, 0.52, 0.1), Vector3(0, -0.3, 0), steel_mat)
				Prim.box_m(hand, Vector3(0.16, 0.05, 0.12), Vector3(0, -0.05, 0), gold_mat)
			var w2 := Node3D.new()
			w2.position = Vector3(0, -0.64, 0.05)
			arm_l.add_child(w2)
			Prim.box_m(w2, Vector3(0.05, 0.52, 0.1), Vector3(0, -0.3, 0), steel_mat)
			Prim.box_m(w2, Vector3(0.16, 0.05, 0.12), Vector3(0, -0.05, 0), gold_mat)
		"arco":
			var bow := Prim.torus_m(weapon_root, 0.46, 0.55, Vector3(0, -0.35, 0), wood_mat)
			bow.scale = Vector3(0.42, 1.2, 1)
			Prim.box(weapon_root, Vector3(0.02, 1.18, 0.02), Vector3(0.11, -0.35, 0), Color(0.92, 0.92, 0.92))
			# Flecha pronta na corda.
			var arrow := Prim.cylinder(weapon_root, 0.018, 0.018, 0.72, Vector3(0.11, -0.35, 0.18), Color(0.75, 0.58, 0.36))
			arrow.rotation.x = deg_to_rad(90)
			Prim.cone(weapon_root, 0.045, 0.14, Vector3(0.11, -0.35, 0.58), steel)
			Prim.box(weapon_root, Vector3(0.02, 0.12, 0.16), Vector3(0.11, -0.35, -0.14), accent)
		"cajado":
			Prim.cylinder_m(weapon_root, 0.04, 0.05, 1.6, Vector3(0, -0.4, 0), wood_mat)
			Prim.sphere(weapon_root, 0.15, Vector3(0, 0.48, 0), accent, 1.2)
		"maca":
			Prim.cylinder_m(weapon_root, 0.04, 0.04, 0.66, Vector3(0, -0.3, 0), wood_mat)
			Prim.sphere_m(weapon_root, 0.18, Vector3(0, -0.72, 0), gold_mat)
			Prim.sphere(weapon_root, 0.08, Vector3(0, -0.72, 0.15), Color(1, 0.92, 0.55), 1.0)
			Prim.box_m(weapon_root, Vector3(0.05, 0.34, 0.05), Vector3(0, -0.72, 0.19), gold_mat)
			Prim.box_m(weapon_root, Vector3(0.22, 0.05, 0.05), Vector3(0, -0.66, 0.19), gold_mat)
		_:  # orbe / grimorio do invocador
			Prim.box_m(arm_l, Vector3(0.34, 0.44, 0.1), Vector3(-0.1, -0.62, 0.14),
				Prim.tex_mat("cloth", Color(0.16, 0.3, 0.42), Vector2(1, 1)))
			Prim.box_m(arm_l, Vector3(0.28, 0.38, 0.04), Vector3(-0.1, -0.62, 0.2),
				Prim.tex_mat("cloth", Color(0.96, 0.9, 0.74), Vector2(1, 1)))
			Prim.sphere(weapon_root, 0.17, Vector3(0, -0.22, 0.14), accent, 1.2)
			Prim.sphere(weapon_root, 0.06, Vector3(-0.05, -0.14, 0.26), Color.WHITE, 1.0)
			var ring := Prim.torus_m(weapon_root, 0.21, 0.26, Vector3(0, -0.22, 0.14), gold_mat)
			ring.rotation.x = deg_to_rad(70)

func _physics_process(delta: float) -> void:
	if dead:
		return
	anim_t += delta
	attack_timer = maxf(0.0, attack_timer - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	racial_cooldown = maxf(0.0, racial_cooldown - delta)
	awakening_cooldown = maxf(0.0, awakening_cooldown - delta)
	phase_timer = maxf(0.0, phase_timer - delta)
	glide_timer = maxf(0.0, glide_timer - delta)
	unstoppable_timer = maxf(0.0, unstoppable_timer - delta)
	for skill_id in skill_cooldowns.keys():
		skill_cooldowns[skill_id] = maxf(0.0, float(skill_cooldowns[skill_id]) - delta)
	for stat in buffs.keys():
		buffs[stat]["tempo"] = float(buffs[stat]["tempo"]) - delta
		if float(buffs[stat]["tempo"]) <= 0.0:
			buffs.erase(stat)
	if buff_value("regen") > 0.0 and not dead:
		hp = minf(max_hp(), hp + max_hp() * buff_value("regen") * delta)
	# Aura de cura celestial (passiva racial v0.9.0).
	if float(passives.get("regen_pct", 0.0)) > 0.0 and not dead:
		hp = minf(max_hp(), hp + max_hp()
			* float(passives["regen_pct"]) * delta)
	exhaustion_timer = maxf(0.0, exhaustion_timer - delta)
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_step = 0
	# Regeneracao fora de combate (Doc 03): HP/MP lentos, Vigor mais rapido.
	var in_combat: bool = game != null and game.time_since_combat < 4.0
	if not in_combat:
		hp = minf(max_hp(), hp + max_hp() * 0.008 * delta)
		mp = minf(max_mp(), mp + max_mp() * 0.02 * delta)
	if dodge_timer <= 0.0:
		vigor = minf(max_vigor(), vigor + max_vigor() * 0.22 * delta)
	# Direcao desejada (relativa a camera).
	var wish := Vector3.ZERO
	if move_input.length() > 0.05:
		var basis_yaw := Basis(Vector3.UP, cam_yaw)
		wish = (basis_yaw * Vector3(move_input.x, 0, move_input.y))
		wish.y = 0
		wish = wish.normalized() * minf(move_input.length(), 1.0)
	var speed := float(class_data.get("velocidade", 5.4)) \
		* (1.0 + float(passives.get("velocidade_pct", 0.0)) + buff_value("velocidade"))
	if mounted:
		speed *= MOUNT_SPEED_MULT  # montaria: +60% (so transporte)
	if exhaustion_timer > 0.0:
		speed *= 0.8
	if dodge_timer > 0.0:
		dodge_timer -= delta
		velocity.x = dodge_dir.x * 11.0
		velocity.z = dodge_dir.z * 11.0
	else:
		velocity.x = wish.x * speed + external_push.x
		velocity.z = wish.z * speed + external_push.z
		if wish.length() > 0.05 and attack_timer <= 0.0:
			facing_yaw = lerp_angle(facing_yaw, atan2(wish.x, wish.z), delta * 12.0)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		# Planar da Ascensao celestial: queda lenta (voo pendente).
		if glide_timer > 0.0 and velocity.y < -2.2:
			velocity.y = -2.2
	elif velocity.y < 0.0:
		velocity.y = -0.5
	rotation.y = facing_yaw
	move_and_slide()
	_animate(delta, wish.length())

func _animate(delta: float, move_amount: float) -> void:
	var running := move_amount > 0.05 and is_on_floor()
	var swing := sin(anim_t * 10.0) * (0.65 if running else 0.05)
	if mounted:
		# Sentado na sela: pernas dobradas, maos nas redeas, corpo
		# balanca com o galope; a montaria galopa com as 4 patas.
		var gallop := sin(anim_t * 9.0) if running else sin(anim_t * 2.0) * 0.3
		if attack_timer <= 0.0:
			arm_r.rotation.x = -0.55 + gallop * 0.08
			arm_l.rotation.x = -0.55 - gallop * 0.08
		leg_r.rotation.x = -1.15
		leg_l.rotation.x = -1.15
		leg_r.rotation.z = 0.38
		leg_l.rotation.z = -0.38
		body_root.position.y = MOUNT_SEAT_Y \
			+ (absf(sin(anim_t * 9.0)) * 0.09 if running
				else sin(anim_t * 2.0) * 0.02)
		if mount_root:
			mount_root.position.y = absf(sin(anim_t * 9.0)) * 0.07 \
				if running else 0.0
			mount_root.rotation.x = sin(anim_t * 9.0) * 0.045 \
				if running else 0.0
		for i in range(_mount_legs.size()):
			var leg: Node3D = _mount_legs[i]
			var phase := 0.0 if i in [0, 3] else PI
			leg.rotation.x = sin(anim_t * 9.0 + phase) * 0.62 \
				if running else sin(anim_t * 2.0 + phase) * 0.04
		if _mount_tail:
			_mount_tail.rotation.z = sin(anim_t * (6.0 if running else 2.4)) * 0.3
		if _mount_head:
			_mount_head.rotation.x = sin(anim_t * 9.0) * 0.07 \
				if running else sin(anim_t * 1.8) * 0.04
	else:
		if attack_timer <= 0.0:
			arm_r.rotation.x = swing
			arm_l.rotation.x = -swing
		leg_r.rotation.x = -swing
		leg_l.rotation.x = swing
		leg_r.rotation.z = 0.0
		leg_l.rotation.z = 0.0
		body_root.position.y = absf(sin(anim_t * 10.0)) * 0.06 if running else sin(anim_t * 2.0) * 0.015
	if hurt_flash > 0.0:
		hurt_flash -= delta
		body_root.scale = base_scale * (1.0 + hurt_flash * 0.4)
	else:
		body_root.scale = base_scale

func try_jump() -> void:
	if dead or not is_on_floor():
		return
	velocity.y = 8.5

func try_dodge() -> void:
	if dead or dodge_timer > 0.0 or vigor < DODGE_COST:
		return
	vigor -= DODGE_COST
	dodge_timer = DODGE_TIME
	attack_timer = 0.0  # cancelamento de combo em esquiva (Doc 03)
	var dir := Vector3(sin(facing_yaw), 0, cos(facing_yaw))
	if move_input.length() > 0.05:
		var basis_yaw := Basis(Vector3.UP, cam_yaw)
		dir = (basis_yaw * Vector3(move_input.x, 0, move_input.y))
		dir.y = 0
		dir = dir.normalized()
		facing_yaw = atan2(dir.x, dir.z)
	dodge_dir = dir
	if game and game.has_method("spawn_burst"):
		game.spawn_burst(global_position + Vector3(0, 0.7, 0), Color(0.65, 0.95, 1, 0.9), 12, 2.0)
	var tw := create_tween()
	tw.tween_property(body_root, "rotation:x", deg_to_rad(360), DODGE_TIME)
	tw.tween_callback(func() -> void: body_root.rotation.x = 0.0)

func is_invulnerable() -> bool:
	# Janela curta de i-frames da esquiva (Doc 03) ou fase eterea (v0.9.0).
	return dodge_timer > 0.08 or phase_timer > 0.0

## Ataque manual: cada toque = um golpe; toques seguidos = combo de 3 (Doc 03).
func try_attack() -> void:
	if dead or attack_timer > 0.0 or dodge_timer > 0.0:
		return
	combo_step = combo_step % 3 + 1
	combo_timer = 0.9
	# Furia Primal (feral): ataques mais rapidos durante o buff.
	attack_timer = 0.38 * (1.0 - clampf(buff_value("velocidade_ataque"), 0.0, 0.5))
	var ranged := str(state.get("classe", "")) in \
		["arqueiro", "mago_elemental", "mago_arcano", "clerigo", "invocador"]
	# Mira hibrida: vira para o inimigo mais proximo no alcance da classe.
	var reach := 17.0 + float(passives.get("alcance", 0.0)) if ranged else 4.5
	var target: Node3D = game.nearest_enemy(global_position, reach)
	if target:
		var to := target.global_position - global_position
		facing_yaw = atan2(to.x, to.z)
		rotation.y = facing_yaw
	var mult: float = Combat.COMBO_MULTS[combo_step - 1]
	_swing_arm(combo_step)
	if ranged:
		# Ataque basico a distancia sem custo de MP (magia/flecha/luz/
		# espirito); a habilidade da classe continua custando MP.
		game.ranged_attack(self, mult, combo_step)
	else:
		game.melee_hit(self, 2.6, mult, combo_step == 3)

func _swing_arm(step: int) -> void:
	var tw := create_tween()
	arm_r.rotation = Vector3.ZERO
	match step:
		1:
			tw.tween_property(arm_r, "rotation:z", deg_to_rad(-120), 0.1)
			tw.tween_property(arm_r, "rotation:z", deg_to_rad(40), 0.14)
		2:
			tw.tween_property(arm_r, "rotation:z", deg_to_rad(90), 0.1)
			tw.tween_property(arm_r, "rotation:z", deg_to_rad(-60), 0.14)
		_:
			tw.tween_property(arm_r, "rotation:x", deg_to_rad(-170), 0.12)
			tw.tween_property(arm_r, "rotation:x", deg_to_rad(30), 0.16)
	tw.tween_property(arm_r, "rotation", Vector3.ZERO, 0.12)

func try_skill() -> void:
	try_skill_slot(0)

## Usa a habilidade ativa do espaco do HUD (0..5): custos de MP/Vigor,
## recarga propria e dominio pelo uso (v0.5.0).
func try_skill_slot(slot: int) -> void:
	if dead:
		return
	var skill := SkillSystem.slot_skill(state, slot)
	if skill.is_empty():
		game.toast("Espaço %d vazio — aprenda e equipe habilidades (pausa)." % (slot + 1))
		return
	var skill_id := str(skill["id"])
	if float(skill_cooldowns.get(skill_id, 0.0)) > 0.0:
		return
	if mp < float(skill.get("custo_mp", 0)):
		game.toast("MP insuficiente para " + str(skill["nome"]))
		return
	if vigor < float(skill.get("custo_vigor", 0)):
		game.toast("Vigor insuficiente para " + str(skill["nome"]))
		return
	mp -= float(skill.get("custo_mp", 0))
	vigor -= float(skill.get("custo_vigor", 0))
	skill_cooldowns[skill_id] = float(skill.get("recarga", 1.0))
	if slot == 0:
		skill_cooldown = float(skill.get("recarga", 1.0))
	attack_timer = 0.3
	_swing_arm(3)
	if SkillSystem.gain_mastery_xp(state, 1):
		game.toast("Domínio de %s subiu para %d!" % [
			str(class_data["nome"]), SkillSystem.mastery(state)])
	game.cast_skill(self, skill)

## Ativa racial (v0.9.0): botao proprio do HUD, nao usa os 6 espacos.
func try_racial() -> void:
	_try_racial_ability(false)

## Despertar (v0.9.0): so depois da cadeia de missao racial.
func try_awakening() -> void:
	_try_racial_ability(true)

func _try_racial_ability(awakening: bool) -> void:
	if dead:
		return
	var ability := RacialSystem.awakening_ability(state) if awakening \
		else RacialSystem.active(state)
	if awakening and not RacialSystem.is_awakened(state):
		var o := RacialSystem.objective(state)
		game.toast("🔒 %s bloqueado — missão racial: %s (%d/%d)" % [
			str(ability.get("nome", "Despertar")), str(o[2]),
			int(o[0]), int(o[1])])
		return
	var cd := awakening_cooldown if awakening else racial_cooldown
	if cd > 0.0:
		return
	if mp < float(ability.get("custo_mp", 0)):
		game.toast("MP insuficiente para " + str(ability["nome"]))
		return
	if vigor < float(ability.get("custo_vigor", 0)):
		game.toast("Vigor insuficiente para " + str(ability["nome"]))
		return
	mp -= float(ability.get("custo_mp", 0))
	vigor -= float(ability.get("custo_vigor", 0))
	if awakening:
		awakening_cooldown = float(ability.get("recarga", 80.0))
	else:
		racial_cooldown = float(ability.get("recarga", 15.0))
	attack_timer = maxf(attack_timer, 0.3)
	_swing_arm(3)
	var levels := RacialSystem.gain_xp(state, 8 if awakening else 3)
	if levels > 0:
		refresh_skills()
		game.toast("🧬 Nível racial %d! Passiva mais forte." % RacialSystem.level_of(state))
	game.cast_racial(self, ability, awakening)

func use_potion() -> void:
	if dead:
		return
	if int(state.get("pocoes_hp", 0)) <= 0:
		game.toast("Sem poções de HP!")
		return
	if hp >= max_hp() * 0.98:
		game.toast("HP já está cheio.")
		return
	state["pocoes_hp"] = int(state["pocoes_hp"]) - 1
	hp = minf(max_hp(), hp + max_hp() * 0.4)
	game.spawn_damage_number(global_position + Vector3(0, 2.2, 0), int(max_hp() * 0.4), Color(0.4, 1, 0.5), "+")
	game.toast("Poção de HP usada (" + str(state["pocoes_hp"]) + " restantes)")

## Pocao de MP (HUD aprovado: pocoes HP/MP com contadores). Saves antigos
## sem "pocoes_mp" recebem o padrao em main.start_game (compativel).
func use_mp_potion() -> void:
	if dead:
		return
	if int(state.get("pocoes_mp", 0)) <= 0:
		game.toast("Sem poções de MP!")
		return
	if mp >= max_mp() * 0.98:
		game.toast("MP já está cheio.")
		return
	state["pocoes_mp"] = int(state["pocoes_mp"]) - 1
	mp = minf(max_mp(), mp + max_mp() * 0.4)
	game.spawn_damage_number(global_position + Vector3(0, 2.2, 0), int(max_mp() * 0.4), Color(0.45, 0.75, 1), "+")
	game.toast("Poção de MP usada (" + str(state["pocoes_mp"]) + " restantes)")

func take_damage(amount: float, magic := false) -> void:
	if dead or is_invulnerable():
		if is_invulnerable():
			game.spawn_damage_number(global_position + Vector3(0, 2.2, 0), 0, Color(0.7, 0.9, 1), "Esquiva!")
		return
	# Corpo Etereo / Veu Sombrio (v0.9.0): chance de o golpe atravessar.
	if randf() < float(passives.get("esquiva", 0.0)):
		game.spawn_damage_number(global_position + Vector3(0, 2.2, 0), 0,
			Color(0.75, 0.95, 1), "Atravessou!")
		return
	# Defesa fisica/magica com rendimento decrescente (v0.4.1).
	var defs := defenses()
	var reduction := float(defs["reducao_magica"] if magic else defs["reducao_fisica"])
	var reduced := maxf(1.0, amount * (1.0 - reduction))
	# Resistencia racial (sangue draconico / asas da aurora).
	var resist := float(passives.get(
		"resist_magica" if magic else "resist_fisica", 0.0))
	reduced = maxf(1.0, reduced * (1.0 - clampf(resist, 0.0, 0.5)))
	if shield > 0.0:
		var absorbed := minf(shield, reduced)
		shield -= absorbed
		reduced -= absorbed
	hp -= reduced
	amount = reduced
	hurt_flash = 0.2
	game.time_since_combat = 0.0
	game.spawn_damage_number(global_position + Vector3(0, 2.2, 0), int(round(amount)), Color(1, 0.45, 0.4), "-")
	if hp <= 0.0:
		hp = 0.0
		dead = true
		game.on_player_died()

func respawn(pos: Vector3) -> void:
	dead = false
	global_position = pos
	velocity = Vector3.ZERO
	hp = max_hp() * 0.6
	mp = max_mp() * 0.6
	vigor = max_vigor()
	exhaustion_timer = 60.0  # Exaustao temporaria, sem perda de XP/itens (Doc 03)

## Diferenciacao visual simples por raca (primitivas). Aparencia nao concede
## vantagens de atributos (regra aprovada); catalogo de 8 racas aprovado
## em 22/12/2026. Habilidades raciais: gameplay ainda pendente.
func _apply_race_visual(race_id: String, accent: Color) -> void:
	match race_id:
		"elfo":
			base_scale = Vector3(0.94, 1.06, 0.94)
			body_root.scale = base_scale
			for sx in [-1.0, 1.0]:
				var ear := Prim.cone(body_root, 0.07, 0.42, Vector3(sx * 0.34, 1.95, 0), Color(0.98, 0.8, 0.66))
				ear.rotation.z = deg_to_rad(-72.0 * sx)
			Prim.box(body_root, Vector3(0.44, 1.05, 0.1), Vector3(0, 1.45, -0.26), Color(0.88, 0.9, 0.94))
		"anao":
			base_scale = Vector3(1.14, 0.84, 1.14)
			body_root.scale = base_scale
			Prim.box_m(body_root, Vector3(0.44, 0.62, 0.18), Vector3(0, 1.48, 0.2),
				Prim.tex_mat("fur", Color(0.66, 0.34, 0.14), Vector2(1.5, 1.5)))
			Prim.box(body_root, Vector3(0.5, 0.12, 0.1), Vector3(0, 1.78, 0.24), Color(0.62, 0.3, 0.12))
			Prim.torus_m(body_root, 0.24, 0.29, Vector3(0, 2.08, 0),
				Prim.gloss_mat(Color(0.91, 0.72, 0.29), 0.3, 0.7, 0.3)).rotation.x = deg_to_rad(90)
			Prim.sphere(body_root, 0.07, Vector3(0, 1.3, 0.3), Color(0.9, 0.7, 0.25), 0.4)
		"draconiano":
			for sx in [-1.0, 1.0]:
				var horn := Prim.cone(body_root, 0.08, 0.46, Vector3(sx * 0.2, 2.22, -0.08), Color(0.85, 0.8, 0.7))
				horn.rotation.z = deg_to_rad(-28.0 * sx)
				horn.rotation.x = deg_to_rad(24)
				Prim.box_m(body_root, Vector3(0.2, 0.42, 0.06), Vector3(sx * 0.4, 1.3, 0.1), Prim.tex_mat("scales", Color(0.35, 0.95, 0.88), Vector2(1.2, 1.6)))
			Prim.sphere(body_root, 0.05, Vector3(-0.13, 1.86, 0.36), Color(1, 0.7, 0.15), 0.8)
			Prim.sphere(body_root, 0.05, Vector3(0.13, 1.86, 0.36), Color(1, 0.7, 0.15), 0.8)
			var tail := Prim.cylinder_m(body_root, 0.03, 0.11, 1.0, Vector3(0, 0.72, -0.55), Prim.tex_mat("scales", Color(0.35, 0.9, 0.84), Vector2(1.5, 2)))
			tail.rotation.x = deg_to_rad(58)
			Prim.cone(body_root, 0.12, 0.3, Vector3(0, 0.38, -0.95), accent)
		"feral":
			# Orelhas animais, focinho discreto, garras e cauda felina/canina.
			for sx in [-1.0, 1.0]:
				var ear := Prim.cone(body_root, 0.11, 0.34, Vector3(sx * 0.17, 2.28, -0.02), Color(0.72, 0.45, 0.22))
				ear.rotation.z = deg_to_rad(-14.0 * sx)
				var inner := Prim.cone(body_root, 0.055, 0.2, Vector3(sx * 0.17, 2.26, 0.05), Color(0.95, 0.65, 0.6))
				inner.rotation.z = deg_to_rad(-14.0 * sx)
				Prim.box(body_root, Vector3(0.05, 0.16, 0.05), Vector3(sx * 0.38, 0.78, 0.08), Color(0.92, 0.9, 0.85))
			Prim.box(body_root, Vector3(0.2, 0.1, 0.12), Vector3(0, 1.76, 0.26), Color(0.85, 0.62, 0.45))
			Prim.sphere(body_root, 0.045, Vector3(0, 1.8, 0.33), Color(0.25, 0.14, 0.12))
			Prim.sphere(body_root, 0.05, Vector3(-0.1, 1.86, 0.26), Color(0.95, 0.62, 0.12), 0.6)
			Prim.sphere(body_root, 0.05, Vector3(0.1, 1.86, 0.26), Color(0.95, 0.62, 0.12), 0.6)
			var tail := Prim.cylinder(body_root, 0.035, 0.07, 0.95, Vector3(0.12, 0.78, -0.5), Color(0.72, 0.45, 0.22))
			tail.rotation.x = deg_to_rad(52)
			tail.rotation.z = deg_to_rad(-12)
			Prim.sphere(body_root, 0.11, Vector3(0.24, 0.48, -0.88), Color(0.95, 0.88, 0.75))
		"etereo":
			# Tons translucidos, marcas luminosas e orbes espirituais flutuantes.
			Prim.sphere(body_root, 0.34, Vector3(0, 1.86, 0), Color(0.62, 0.9, 1.0), 0.55, 0.38)
			Prim.box(body_root, Vector3(0.66, 0.8, 0.42), Vector3(0, 1.22, 0), Color(0.55, 0.85, 1.0), 0.35, 0.32)
			Prim.box(body_root, Vector3(0.4, 0.95, 0.08), Vector3(0, 1.5, -0.28), Color(0.75, 0.95, 1.0), 0.5, 0.55)
			for sx in [-1.0, 1.0]:
				Prim.sphere(body_root, 0.05, Vector3(sx * 0.13, 1.86, 0.37), Color(0.75, 0.98, 1.0), 1.4)
				Prim.box(body_root, Vector3(0.05, 0.34, 0.03), Vector3(sx * 0.2, 1.32, 0.2), Color(0.65, 0.95, 1.0), 1.2)
				Prim.sphere(body_root, 0.07, Vector3(sx * 0.52, 1.62, 0.08), Color(0.7, 0.95, 1.0), 1.1, 0.8)
			Prim.sphere(body_root, 0.055, Vector3(0, 2.08, 0.24), Color(0.8, 1.0, 1.0), 1.5)
		"umbrano":
			# Capuz/cabelo escuros, olhos luminosos, manto e farrapos de sombra.
			var hood := Prim.sphere(body_root, 0.34, Vector3(0, 1.94, -0.05), Color(0.09, 0.07, 0.16))
			hood.scale = Vector3(1, 1.08, 1)
			Prim.box(body_root, Vector3(0.46, 0.95, 0.1), Vector3(0, 1.48, -0.27), Color(0.11, 0.08, 0.2))
			Prim.box(body_root, Vector3(0.62, 0.72, 0.08), Vector3(0, 1.02, -0.24), Color(0.13, 0.1, 0.24))
			for sx in [-1.0, 1.0]:
				Prim.sphere(body_root, 0.055, Vector3(sx * 0.13, 1.86, 0.37), Color(0.72, 0.42, 1.0), 1.6)
				var wisp := Prim.cone(body_root, 0.09, 0.5, Vector3(sx * 0.34, 0.62, -0.18), Color(0.2, 0.12, 0.38))
				wisp.rotation.x = deg_to_rad(180)
			Prim.box(body_root, Vector3(0.06, 0.3, 0.03), Vector3(0, 1.3, 0.2), Color(0.62, 0.35, 0.95), 0.9)
		"celestial":
			# Asas em camadas + halo de luz (apenas visual na v0.1.1; voo pendente).
			var halo := Prim.torus(body_root, 0.17, 0.23, Vector3(0, 2.42, 0), Color(1.0, 0.86, 0.35), 1.2)
			halo.rotation.x = deg_to_rad(90)
			Prim.box(body_root, Vector3(0.42, 0.8, 0.09), Vector3(0, 1.56, -0.26), Color(0.96, 0.9, 0.68))
			for sx in [-1.0, 1.0]:
				for i in range(3):
					var feather := Prim.box(body_root, Vector3(0.72 - i * 0.13, 0.16, 0.05),
						Vector3(sx * (0.58 + i * 0.1), 1.62 - i * 0.24, -0.3 - i * 0.04),
						Color(0.97, 0.95, 0.9) if i % 2 == 0 else Color(0.95, 0.84, 0.5), 0.25)
					feather.rotation.z = deg_to_rad(sx * (34 - i * 16))
					feather.rotation.y = deg_to_rad(-sx * 18)
				Prim.sphere(body_root, 0.05, Vector3(sx * 0.1, 1.86, 0.26), Color(0.35, 0.65, 1.0), 0.7)
		_:  # humano: neutro
			pass

## Monta/desmonta o visual (chamado pelo main): cavalo chibi fofo ou
## lobo gigante, com sela colorida e o jogador sentado (MOUNT_SEAT_Y).
func set_mount_visual(p_mount_id: String) -> void:
	if mount_root:
		mount_root.queue_free()
		mount_root = null
	_mount_legs = []
	_mount_tail = null
	_mount_head = null
	mount_id = p_mount_id
	mounted = p_mount_id != ""
	if not mounted:
		body_root.position.y = 0.0
		return
	mount_root = Node3D.new()
	mount_root.name = "Montaria"
	add_child(mount_root)
	if p_mount_id == "lobo_gigante":
		_build_wolf_mount()
	else:
		_build_horse_mount()
	Prim.soft_disc(mount_root, 0.95, Vector3(0, 0.03, 0), 0.26)

func _mount_leg(parent: Node3D, pos: Vector3, fur: Material,
		hoof: Color, length := 0.78) -> void:
	var leg := Node3D.new()
	leg.position = pos
	parent.add_child(leg)
	Prim.box_m(leg, Vector3(0.19, length, 0.22), Vector3(0, -length / 2.0, 0), fur)
	Prim.box(leg, Vector3(0.21, 0.13, 0.3), Vector3(0, -length + 0.05, 0.04), hoof)
	_mount_legs.append(leg)

func _mount_saddle(parent: Node3D, blanket: Color, leather: Color) -> void:
	Prim.box_m(parent, Vector3(0.86, 0.14, 0.95), Vector3(0, 1.3, -0.05),
		Prim.tex_mat("cloth", blanket, Vector2(2.2, 2.2)))
	Prim.box_m(parent, Vector3(0.62, 0.2, 0.7), Vector3(0, 1.44, -0.05),
		Prim.tex_mat("leather", leather, Vector2(1.6, 1.6)))
	Prim.sphere_m(parent, 0.09, Vector3(0, 1.58, 0.3),
		Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.28, 0.65, 0.45))
	for sx in [-1.0, 1.0]:
		Prim.box(parent, Vector3(0.06, 0.42, 0.14), Vector3(sx * 0.42, 1.08, 0.05),
			leather)
		Prim.torus(parent, 0.09, 0.13, Vector3(sx * 0.44, 0.84, 0.05),
			Color(0.85, 0.88, 0.92)).rotation.y = deg_to_rad(90)

## Cavalo chibi original: corpo arredondado castanho, crina escura,
## focinho creme, olhos grandes e sela vermelha com manta dourada.
func _build_horse_mount() -> void:
	var coat := Prim.tex_mat("fur", Color(0.72, 0.48, 0.3), Vector2(2, 2))
	var coat_dark := Prim.tex_mat("fur", Color(0.42, 0.28, 0.18), Vector2(2, 2))
	var cream := Prim.tex_mat("fur", Color(0.96, 0.88, 0.72), Vector2(1.6, 1.6))
	var body := Prim.sphere_m(mount_root, 0.62, Vector3(0, 1.02, -0.08), coat)
	body.scale = Vector3(0.88, 0.82, 1.42)
	var chest := Prim.sphere_m(mount_root, 0.48, Vector3(0, 0.98, 0.52), coat)
	chest.scale = Vector3(0.9, 0.95, 0.9)
	_mount_head = Node3D.new()
	_mount_head.position = Vector3(0, 1.34, 0.72)
	mount_root.add_child(_mount_head)
	var neck := Prim.cylinder_m(_mount_head, 0.26, 0.4, 0.85,
		Vector3(0, 0.22, 0.12), coat)
	neck.rotation.x = deg_to_rad(32)
	Prim.box_m(_mount_head, Vector3(0.46, 0.5, 0.62), Vector3(0, 0.62, 0.42), coat)
	var muzzle := Prim.box_m(_mount_head, Vector3(0.36, 0.32, 0.46),
		Vector3(0, 0.5, 0.82), cream)
	muzzle.scale.y = 0.92
	for sx in [-1.0, 1.0]:
		Prim.sphere(_mount_head, 0.045, Vector3(sx * 0.1, 0.52, 1.04),
			Color(0.3, 0.2, 0.16))
		var white := Prim.sphere(_mount_head, 0.075, Vector3(sx * 0.2, 0.72, 0.66),
			Color.WHITE)
		white.scale = Vector3(0.7, 1.2, 0.5)
		Prim.sphere(_mount_head, 0.05, Vector3(sx * 0.22, 0.71, 0.7),
			Color(0.16, 0.1, 0.08)).scale = Vector3(0.7, 1.25, 0.45)
		Prim.sphere(_mount_head, 0.02, Vector3(sx * 0.2, 0.77, 0.74),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(_mount_head, 0.07, Vector3(sx * 0.24, 0.56, 0.72),
			Color(1, 0.62, 0.58), 0.0, 0.55)
		blush.scale = Vector3(0.6, 0.55, 1.0)
		var ear := Prim.cone_m(_mount_head, 0.09, 0.34,
			Vector3(sx * 0.16, 1.02, 0.3), coat)
		ear.rotation.z = deg_to_rad(-sx * 12)
		Prim.cone(_mount_head, 0.045, 0.2, Vector3(sx * 0.16, 1.0, 0.36),
			Color(0.96, 0.68, 0.62))
	# Crina escura em mechinhas + topete.
	for i in range(5):
		var tuft := Prim.sphere_m(_mount_head, 0.2,
			Vector3(0, 0.92 - i * 0.17, 0.28 - i * 0.13), coat_dark)
		tuft.scale = Vector3(0.55, 1.05, 0.8)
		tuft.rotation.x = deg_to_rad(24)
	Prim.sphere_m(_mount_head, 0.19, Vector3(0, 0.96, 0.52), coat_dark) \
		.scale = Vector3(0.9, 0.7, 0.9)
	# Cabresto dourado + redeas ate a sela.
	Prim.torus_m(_mount_head, 0.24, 0.3, Vector3(0, 0.56, 0.78),
		Prim.tex_mat("leather", Color(0.72, 0.36, 0.24), Vector2(2.4, 0.8))) \
		.rotation.x = deg_to_rad(78)
	for sx in [-1.0, 1.0]:
		var rein := Prim.cylinder(mount_root, 0.022, 0.022, 1.25,
			Vector3(sx * 0.24, 1.72, 0.86), Color(0.5, 0.36, 0.24))
		rein.rotation.x = deg_to_rad(58)
	for lx in [-0.3, 0.3]:
		for lz in [0.52, -0.66]:
			_mount_leg(mount_root, Vector3(lx, 0.82, lz), coat,
				Color(0.3, 0.24, 0.22))
	_mount_tail = Node3D.new()
	_mount_tail.position = Vector3(0, 1.28, -0.92)
	mount_root.add_child(_mount_tail)
	var tail := Prim.cylinder_m(_mount_tail, 0.09, 0.2, 0.95,
		Vector3(0, -0.42, -0.14), coat_dark)
	tail.rotation.x = deg_to_rad(18)
	Prim.sphere_m(_mount_tail, 0.17, Vector3(0, -0.88, -0.3), coat_dark) \
		.scale = Vector3(0.85, 1.25, 0.85)
	_mount_saddle(mount_root, Color(0.95, 0.72, 0.3), Color(0.66, 0.32, 0.22))

## Lobo gigante chibi original: pelagem cinza-azulada felpuda, juba,
## focinho creme, olhos ambar e sela azul com manta clara.
func _build_wolf_mount() -> void:
	var fur := Prim.tex_mat("fur", Color(0.52, 0.58, 0.7), Vector2(2.2, 2.2))
	var fur_dark := Prim.tex_mat("fur", Color(0.36, 0.42, 0.56), Vector2(2.2, 2.2))
	var cream := Prim.tex_mat("fur", Color(0.94, 0.94, 0.9), Vector2(1.8, 1.8))
	var body := Prim.sphere_m(mount_root, 0.66, Vector3(0, 1.04, -0.1), fur)
	body.scale = Vector3(0.92, 0.86, 1.45)
	var chest := Prim.sphere_m(mount_root, 0.52, Vector3(0, 1.0, 0.52), cream)
	chest.scale = Vector3(0.92, 0.98, 0.9)
	# Juba felpuda ao redor do pescoco.
	Prim.sphere_m(mount_root, 0.56, Vector3(0, 1.28, 0.62), fur_dark) \
		.scale = Vector3(1.02, 0.98, 0.82)
	_mount_head = Node3D.new()
	_mount_head.position = Vector3(0, 1.42, 0.86)
	mount_root.add_child(_mount_head)
	Prim.sphere_m(_mount_head, 0.42, Vector3(0, 0.28, 0.1), fur)
	var snout := Prim.box_m(_mount_head, Vector3(0.38, 0.3, 0.5),
		Vector3(0, 0.16, 0.52), cream)
	snout.scale.y = 0.92
	Prim.sphere(_mount_head, 0.075, Vector3(0, 0.24, 0.78), Color(0.1, 0.1, 0.14))
	for tx in [-0.1, 0.1]:
		Prim.cone(_mount_head, 0.032, 0.14, Vector3(tx, 0.02, 0.66),
			Color(0.97, 0.98, 1)).rotation.x = deg_to_rad(180)
	for sx in [-1.0, 1.0]:
		var white := Prim.sphere(_mount_head, 0.08, Vector3(sx * 0.17, 0.4, 0.42),
			Color.WHITE)
		white.scale = Vector3(0.78, 1.22, 0.48)
		Prim.sphere(_mount_head, 0.053, Vector3(sx * 0.17, 0.39, 0.47),
			Color(0.95, 0.62, 0.18), 0.55).scale = Vector3(0.8, 1.28, 0.42)
		Prim.sphere(_mount_head, 0.021, Vector3(sx * 0.15, 0.45, 0.5),
			Color.WHITE, 0.9)
		var blush := Prim.sphere(_mount_head, 0.07, Vector3(sx * 0.27, 0.24, 0.4),
			Color(1, 0.64, 0.6), 0.0, 0.5)
		blush.scale = Vector3(0.65, 0.55, 1.0)
		var ear := Prim.cone_m(_mount_head, 0.13, 0.44,
			Vector3(sx * 0.24, 0.78, 0.02), fur_dark)
		ear.rotation.z = deg_to_rad(-sx * 14)
		Prim.cone(_mount_head, 0.065, 0.26, Vector3(sx * 0.24, 0.74, 0.1),
			Color(0.96, 0.7, 0.66))
	# Coleira vermelha com sininho dourado.
	Prim.torus_m(mount_root, 0.4, 0.5, Vector3(0, 1.32, 0.78),
		Prim.tex_mat("cloth", Color(0.82, 0.3, 0.32), Vector2(3, 0.9))) \
		.rotation.x = deg_to_rad(72)
	Prim.sphere_m(mount_root, 0.09, Vector3(0, 1.0, 1.06),
		Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.25, 0.7, 0.5))
	for lx in [-0.32, 0.32]:
		for lz in [0.54, -0.68]:
			_mount_leg(mount_root, Vector3(lx, 0.84, lz), fur_dark,
				Color(0.92, 0.92, 0.88), 0.8)
	_mount_tail = Node3D.new()
	_mount_tail.position = Vector3(0, 1.3, -0.98)
	mount_root.add_child(_mount_tail)
	var tail := Prim.sphere_m(_mount_tail, 0.34, Vector3(0, -0.18, -0.42), fur)
	tail.scale = Vector3(0.78, 0.85, 1.55)
	tail.rotation.x = deg_to_rad(-24)
	Prim.sphere_m(_mount_tail, 0.2, Vector3(0, -0.02, -0.88), cream) \
		.scale = Vector3(0.8, 0.8, 1.1)
	_mount_saddle(mount_root, Color(0.62, 0.85, 0.95), Color(0.34, 0.5, 0.78))
