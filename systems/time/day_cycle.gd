class_name DayCycle
extends Node3D
## Ciclo dia/noite aprovado (Doc 03): 1 dia do jogo = 24h reais.
## O relogio segue o horario local real do aparelho; ao reabrir, o mundo ja
## esta no horario certo (sem depender de internet).

var sun: DirectionalLight3D
var moon: DirectionalLight3D
var env: WorldEnvironment
var sky_mat: ProceduralSkyMaterial
var lamps: Array = []
var shadows_on := true
var _acc := 0.0
var debug_hour := -1.0  # capturas/testes; -1 = relogio real
var debug_unix := -1  # fase da lua em testes/capturas; -1 = real
var fog_floor := 1  # neblina no Pantano; fumaca em Ignis; ceu claro no Celeste
var _stars: MultiMeshInstance3D
var _star_mat: StandardMaterial3D
var _clouds: Node3D
var _moon_disc: MeshInstance3D
var _petals: Array = []
var _fireflies: Array = []
var _motes: Array = []

func _ready() -> void:
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	sun.shadow_blur = 1.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.light_angular_distance = 0.6
	add_child(sun)
	moon = DirectionalLight3D.new()
	moon.light_color = Color(0.65, 0.75, 1.0)
	moon.light_energy = 0.0
	add_child(moon)
	env = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_energy_multiplier = 1.0
	sky_mat.ground_energy_multiplier = 0.9
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.92
	environment.tonemap_white = 1.05
	# Ajuste de cor compativel (sem pos-processamento pesado): cores vivas
	# e harmoniosas, sem o aspecto lavado da v0.3.0.
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.99
	environment.adjustment_contrast = 1.07
	environment.adjustment_saturation = 1.09
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	environment.fog_light_color = Color(0.62, 0.78, 0.92)
	environment.fog_light_energy = 0.85
	environment.fog_sun_scatter = 0.35
	environment.fog_density = 0.0017
	environment.fog_sky_affect = 0.45
	env.environment = environment
	add_child(env)
	_build_sky_extras()
	_update()

func _build_sky_extras() -> void:
	# Estrelas: MultiMesh barato (220 pontos), visivel so a noite.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 220
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.55
	star_mesh.height = 1.1
	star_mesh.radial_segments = 6
	star_mesh.rings = 3
	_star_mat = StandardMaterial3D.new()
	_star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_star_mat.albedo_color = Color(1, 0.98, 0.9, 0.0)
	_star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	star_mesh.material = _star_mat
	mm.mesh = star_mesh
	for i in range(220):
		var ang := rng.randf_range(0.0, TAU)
		var elev := rng.randf_range(0.18, 1.35)
		var pos := Vector3(cos(ang) * cos(elev), sin(elev), sin(ang) * cos(elev)) * 260.0
		var sc := rng.randf_range(0.5, 1.5)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * sc), pos))
	_stars = MultiMeshInstance3D.new()
	_stars.multimesh = mm
	_stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_stars)
	# Lua: disco luminoso simples.
	_moon_disc = Prim.sphere(self, 7.0, Vector3(-120, 130, -190),
		Color(0.94, 0.97, 1.0), 1.6)
	_moon_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Nuvens fofas: grupos de esferas achatadas translucidas, deriva lenta.
	_clouds = Node3D.new()
	add_child(_clouds)
	var cloud_mat := StandardMaterial3D.new()
	cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cloud_mat.albedo_color = Color(1, 1, 1, 0.52)
	cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in range(9):
		var cloud := Node3D.new()
		cloud.position = Vector3(rng.randf_range(-150, 150), rng.randf_range(52, 78),
			rng.randf_range(-150, 60))
		_clouds.add_child(cloud)
		for j in range(4):
			var puff := Prim.sphere_m(cloud, rng.randf_range(4.5, 8.0),
				Vector3(j * 5.2 - 8.0, rng.randf_range(-0.8, 1.2), rng.randf_range(-2, 2)), cloud_mat)
			puff.scale.y = 0.42
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Neblina por andar: o Pantano das Sombras (5) e bem mais denso e
## esverdeado, mas legivel; os outros andares mantem o padrao.
func set_floor_fog(floor_id: int) -> void:
	fog_floor = floor_id
	_update()

func set_shadows(on: bool) -> void:
	shadows_on = on
	if sun:
		sun.shadow_enabled = on

static func now_hours() -> float:
	var t := Time.get_time_dict_from_system()
	return float(t["hour"]) + float(t["minute"]) / 60.0 + float(t["second"]) / 3600.0

static func clock_text() -> String:
	var t := Time.get_time_dict_from_system()
	return "%02d:%02d" % [int(t["hour"]), int(t["minute"])]

## Fase da lua (v0.10.0): ciclo sinodico de 29,53 dias a partir da
## lua nova de 06/01/2000. Puro/testavel; indicador no HUD e brilho/
## tamanho do disco da lua no mundo. Calendario/festivais pendentes.
static func moon_phase_for_unix(unix_time: int) -> Dictionary:
	var synodic := 29.53058867
	var days := float(unix_time - 947182440) / 86400.0
	var frac := fposmod(days / synodic, 1.0)
	var illum := 0.5 - 0.5 * cos(frac * TAU)
	var names := ["Lua nova", "Lua crescente", "Quarto crescente",
		"Gibosa crescente", "Lua cheia", "Gibosa minguante",
		"Quarto minguante", "Lua minguante"]
	var icons := ["🌑", "🌒", "🌓", "🌔", "🌕", "🌖", "🌗", "🌘"]
	var idx := int(floor(frac * 8.0 + 0.5)) % 8
	return {"fracao": frac, "iluminacao": illum, "nome": names[idx],
		"icone": icons[idx], "indice": idx}

static func moon_phase_now() -> Dictionary:
	return moon_phase_for_unix(int(Time.get_unix_time_from_system()))

static func phase_name(hours: float) -> String:
	if hours >= 5.0 and hours < 8.0:
		return "Manhã"
	if hours >= 8.0 and hours < 17.0:
		return "Dia"
	if hours >= 17.0 and hours < 19.5:
		return "Pôr do sol"
	return "Noite"

func _process(delta: float) -> void:
	if _clouds:
		_clouds.position.x = fmod(_clouds.position.x + delta * 0.55 + 170.0, 340.0) - 170.0
	_acc += delta
	if _acc < 0.5:
		return
	_acc = 0.0
	_update()

func _update() -> void:
	var hours := debug_hour if debug_hour >= 0.0 else now_hours()
	var sun_angle := (hours - 6.0) / 12.0 * PI
	var elevation := sin(sun_angle)
	sun.rotation_degrees = Vector3(-(hours - 6.0) * 15.0, -35.0, 0)
	sun.light_energy = clampf(elevation + 0.14, 0.0, 1.0) * 1.18
	var warmth := clampf(1.0 - absf(elevation) * 1.7, 0.0, 1.0)
	sun.light_color = Color(1.0, 0.94 - warmth * 0.38, 0.86 - warmth * 0.5)
	moon.rotation_degrees = Vector3(-(fmod(hours + 12.0, 24.0) - 6.0) * 15.0, 140.0, 0)
	moon.light_energy = clampf(-elevation, 0.0, 1.0) * 0.34
	var day := clampf(elevation * 1.45 + 0.38, 0.0, 1.0)
	var night := clampf(-elevation * 1.8 + 0.25, 0.0, 1.0)
	# Ceu rico em todas as fases: azul profundo de dia, rosa/laranja no
	# por do sol, indigo/teal a noite (beleza primeiro, pedido do Leon).
	sky_mat.sky_top_color = Color(0.015, 0.04, 0.16).lerp(Color(0.07, 0.36, 0.82), day)
	sky_mat.sky_horizon_color = Color(0.05, 0.12, 0.28).lerp(Color(0.52, 0.8, 0.94), day)
	sky_mat.sky_horizon_color = sky_mat.sky_horizon_color.lerp(
		Color(1.0, 0.52, 0.32), warmth * clampf(day + 0.25, 0.0, 1.0) * 0.85)
	sky_mat.sky_curve = 0.09
	sky_mat.ground_bottom_color = Color(0.02, 0.04, 0.09).lerp(Color(0.16, 0.3, 0.18), day)
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color.darkened(0.12)
	sky_mat.sun_angle_max = 18.0
	sky_mat.sun_curve = 0.06
	env.environment.ambient_light_energy = 0.14 + day * 0.42
	# Andar 5: neblina densa; Andar 6: fumaca quente leve e legivel;
	# Andar 7: ar rarefeito e claro sobre o mar de nuvens (pouca
	# neblina azulada, ilhas distantes ainda legiveis).
	env.environment.fog_density = 0.0052 if fog_floor == 5 \
		else 0.0029 if fog_floor == 6 \
		else 0.0011 if fog_floor == 7 \
		else 0.0042 if fog_floor == 8 \
		else 0.0038 if fog_floor == 9 \
		else 0.0012 if fog_floor == 10 else 0.0017
	var fog_tint := Color(0.42, 0.64, 0.6) if fog_floor == 5 \
		else Color(0.72, 0.5, 0.4) if fog_floor == 6 \
		else Color(0.66, 0.7, 0.92) if fog_floor == 8 \
		else Color(0.55, 0.42, 0.85) if fog_floor == 9 \
		else Color(1, 0.8, 0.68) if fog_floor == 10 \
		else Color(0.72, 0.88, 1)
	env.environment.fog_light_color = sky_mat.sky_horizon_color.lerp(
		fog_tint, 0.55 if fog_floor == 5 else 0.42 if fog_floor == 6
			else 0.3 if fog_floor == 7
			else 0.5 if fog_floor == 8 else 0.55 if fog_floor == 9 \
		else 0.45 if fog_floor == 10 else 0.0)
	# Andar 9 (v0.16.0): escuridao do abismo LEGIVEL — ceu violeta
	# profundo, sol abafado, ambiente minimo garantido e estrelas
	# sempre visiveis; a lanterna do jogador e as zonas iluminadas
	# fazem o contraste. Nunca breu total.
	if fog_floor == 9:
		sun.light_energy *= 0.32
		sun.light_color = Color(0.72, 0.6, 0.98)
		moon.light_energy = maxf(moon.light_energy, 0.3)
		moon.light_color = Color(0.78, 0.66, 1)
		sky_mat.sky_top_color = Color(0.05, 0.03, 0.16)
		sky_mat.sky_horizon_color = Color(0.24, 0.15, 0.44)
		sky_mat.ground_bottom_color = Color(0.04, 0.03, 0.1)
		sky_mat.ground_horizon_color = Color(0.16, 0.11, 0.32)
		env.environment.ambient_light_energy = 0.36
		env.environment.fog_light_energy = 0.7
	# Andar 10 (v0.17.0): amanhecer eterno radiante — ceu rosa-dourado
	# e azul-ceu, sol quente minimo garantido, ambiente claro e
	# estrelas sempre visiveis sobre o palacio. Nunca escurece de vez.
	if fog_floor == 10:
		sun.light_energy = maxf(sun.light_energy, 0.85)
		sun.light_color = Color(1, 0.82, 0.58)
		moon.light_energy = maxf(moon.light_energy, 0.12)
		sky_mat.sky_top_color = Color(0.32, 0.58, 0.95)
		sky_mat.sky_horizon_color = Color(1, 0.78, 0.62)
		sky_mat.ground_bottom_color = Color(0.42, 0.36, 0.52)
		sky_mat.ground_horizon_color = Color(0.98, 0.76, 0.66)
		env.environment.ambient_light_energy = 0.58
		env.environment.fog_light_energy = 0.95
	if _star_mat:
		_star_mat.albedo_color.a = 0.95 if fog_floor == 9 \
			else 0.6 if fog_floor == 10 else night * 0.95
	if _moon_disc:
		# Fase da lua no mundo: cheia brilha maior; nova quase some.
		var moon_info := moon_phase_for_unix(debug_unix if debug_unix >= 0
			else int(Time.get_unix_time_from_system()))
		var illum := float(moon_info["iluminacao"])
		_moon_disc.visible = night > 0.04 and illum > 0.03
		var moon_scale := 0.55 + illum * 0.6
		_moon_disc.scale = Vector3.ONE * moon_scale
		moon.light_energy *= 0.35 + illum * 0.9
		var ma := deg_to_rad((fmod(hours + 12.0, 24.0) - 6.0) * 15.0)
		_moon_disc.position = Vector3(-cos(ma) * 170.0, maxf(sin(ma), 0.12) * 190.0, -190.0)
	if _clouds:
		_clouds.visible = day > 0.03
	if lamps.is_empty() and get_tree().current_scene:
		for n in get_tree().current_scene.find_children("LampadaVila", "OmniLight3D", true, false):
			lamps.append(n)
	for lamp in lamps:
		if is_instance_valid(lamp):
			(lamp as OmniLight3D).light_energy = (1.0 - day) * 1.25
	# Particulas ambientais conforme a fase (petalas/motas de dia,
	# vagalumes a noite) — nos criados pelo WorldBuilder.
	if _petals.is_empty() and get_tree().current_scene:
		for n in get_tree().current_scene.find_children("PetalasCerejeira", "CPUParticles3D", true, false):
			_petals.append(n)
		for n in get_tree().current_scene.find_children("Vagalumes", "CPUParticles3D", true, false):
			_fireflies.append(n)
		for n in get_tree().current_scene.find_children("MotasDouradas", "CPUParticles3D", true, false):
			_motes.append(n)
	for n in _petals:
		if is_instance_valid(n):
			(n as CPUParticles3D).emitting = day > 0.12
	for n in _motes:
		if is_instance_valid(n):
			(n as CPUParticles3D).emitting = day > 0.25
	for n in _fireflies:
		if is_instance_valid(n):
			(n as CPUParticles3D).emitting = night > 0.25
