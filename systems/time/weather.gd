class_name WeatherSystem
extends Node3D
## Clima visual leve por andar (v0.17.0, torre completa): chuva no
## Vale, esporos em Lumen, neve/vento em Drakmor, calor/areia em
## Sahr, neblina/chuva no Pantano, brasas/cinzas em Ignis, vento/
## penas no Celeste, nevoa/cinzas no Reino, motas/bruma no Abismo e
## amanhecer estrelado/aurora dourada no Trono Celestial. Um emissor
## de particulas modesto segue o jogador — so o andar atual simula.
## O estado e deterministico pelo relogio real (blocos de 3h), sem
## depender de internet; calendario completo/estacoes/festivais seguem
## pendentes (docs/decisoes-e-pendencias.md).

const INFO := {
	"limpo": {"nome": "Limpo", "icone": "☀"},
	"chuva": {"nome": "Chuva", "icone": "🌧"},
	"esporos": {"nome": "Esporos", "icone": "✨"},
	"neve": {"nome": "Neve", "icone": "❄"},
	"vento_frio": {"nome": "Vento frio", "icone": "🌬"},
	"calor": {"nome": "Calor", "icone": "🌡"},
	"tempestade_areia": {"nome": "Tempestade de areia", "icone": "🏜"},
	"neblina": {"nome": "Neblina", "icone": "🌫"},
	"chuva_brejo": {"nome": "Chuva do brejo", "icone": "🌧"},
	"brasas": {"nome": "Brasas no ar", "icone": "🔥"},
	"cinzas": {"nome": "Chuva de cinzas", "icone": "🌋"},
	"vento_celeste": {"nome": "Vento celeste", "icone": "💨"},
	"penas": {"nome": "Penas ao vento", "icone": "🪶"},
	"nevoa_fantasma": {"nome": "Névoa fantasma", "icone": "👻"},
	"cinzas_reino": {"nome": "Cinzas do reino", "icone": "🌫"},
	"motas_vazio": {"nome": "Motas do vazio", "icone": "🌀"},
	"bruma_abissal": {"nome": "Bruma abissal", "icone": "🌌"},
	"amanhecer_estrelado": {"nome": "Amanhecer estrelado", "icone": "🌅"},
	"aurora_dourada": {"nome": "Aurora dourada", "icone": "✨"},
}

var current_floor := 1
var current_weather := "limpo"
var debug_unix := -1  # testes/capturas; -1 = relogio real
var _particles: CPUParticles3D = null
var _check_acc := 99.0

## Estado do clima de um andar num instante (unix). Puro/testavel:
## Andar 1 chuva em ~1/4 dos blocos de 3h; Andar 2 esporos sempre
## (mais densos a noite via emissor); Andar 3 alterna neve/vento frio;
## Andar 4 alterna calor tremulante/tempestade de areia leve;
## Andar 5 alterna neblina densa/chuva fina do brejo; Andar 6
## alterna brasas subindo/chuva de cinzas; Andar 7 alterna vento
## celeste/penas ao vento.
static func weather_for_floor(floor_id: int, unix_time: int) -> String:
	var block := int(floor(float(unix_time) / 10800.0))  # blocos de 3h
	match floor_id:
		2:
			return "esporos"
		3:
			return "vento_frio" if block % 3 == 2 else "neve"
		4:
			return "tempestade_areia" if block % 3 == 2 else "calor"
		5:
			return "chuva_brejo" if block % 3 == 2 else "neblina"
		6:
			return "cinzas" if block % 3 == 2 else "brasas"
		7:
			return "penas" if block % 3 == 2 else "vento_celeste"
		8:
			return "cinzas_reino" if block % 3 == 2 else "nevoa_fantasma"
		9:
			return "bruma_abissal" if block % 3 == 2 else "motas_vazio"
		10:
			return "aurora_dourada" if block % 3 == 2 else "amanhecer_estrelado"
		_:
			# Hash simples e estavel do bloco: chuva ocasional.
			var h := (block * 2654435761) % 100
			if h < 0:
				h += 100
			return "chuva" if h < 26 else "limpo"

static func weather_info(weather_id: String) -> Dictionary:
	return INFO.get(weather_id, INFO["limpo"])

func _ready() -> void:
	_particles = CPUParticles3D.new()
	_particles.name = "Clima"
	_particles.local_coords = true
	_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_particles.emission_box_extents = Vector3(13, 6, 13)
	_particles.position = Vector3(0, 8, 0)
	_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_particles)
	_refresh(true)

func set_floor(floor_id: int) -> void:
	current_floor = floor_id
	_refresh(true)

## Segue o jogador (emissor local) — chamado pelo main a cada frame.
func follow(pos: Vector3) -> void:
	global_position = Vector3(pos.x, 0.0, pos.z)

func _process(delta: float) -> void:
	_check_acc += delta
	if _check_acc >= 20.0:
		_check_acc = 0.0
		_refresh(false)

func _now_unix() -> int:
	if debug_unix >= 0:
		return debug_unix
	return int(Time.get_unix_time_from_system())

func _refresh(force: bool) -> void:
	var next := weather_for_floor(current_floor, _now_unix())
	if next == current_weather and not force:
		return
	current_weather = next
	if _particles == null:
		return
	# Orcamento modesto no Compatibility: <= 170 particulas.
	match next:
		"chuva":
			_configure(170, 1.15, Vector3(0.12, -1, 0.05), 11.0,
				Color(0.65, 0.85, 1, 0.5), 0.035, false, 6.0)
		"esporos":
			_configure(70, 4.5, Vector3(0.25, -0.12, 0.1), 0.55,
				Color(0.65, 1, 0.9, 0.85), 0.05, true, 40.0)
		"neve":
			_configure(210, 3.6, Vector3(0.45, -1, 0.12), 2.1,
				Color(1, 1, 1, 0.95), 0.085, true, 24.0)
		"vento_frio":
			_configure(150, 2.4, Vector3(1, -0.55, 0.25), 5.2,
				Color(0.92, 0.97, 1, 0.9), 0.07, true, 18.0)
		"calor":
			# Ondas de calor: motas douradas subindo devagar.
			_configure(80, 3.4, Vector3(0.35, 1, 0.1), 0.85,
				Color(1, 0.86, 0.58, 0.7), 0.075, true, 30.0)
		"tempestade_areia":
			# Areia soprando na horizontal (leve, orcamento modesto).
			_configure(160, 2.0, Vector3(1, -0.12, 0.3), 6.4,
				Color(0.98, 0.8, 0.52, 0.92), 0.09, true, 14.0)
		"neblina":
			# Neblina baixa: motas grandes e lentas perto do chao.
			_configure(90, 5.0, Vector3(0.55, -0.06, 0.2), 0.7,
				Color(0.82, 0.94, 0.92, 0.5), 0.16, true, 34.0)
		"chuva_brejo":
			_configure(150, 1.15, Vector3(0.1, -1, 0.05), 10.0,
				Color(0.7, 0.95, 0.9, 0.55), 0.035, false, 6.0)
		"brasas":
			# Brasas subindo devagar (modesto, legivel).
			_configure(90, 3.6, Vector3(0.35, 1, 0.12), 0.9,
				Color(1, 0.68, 0.32, 0.92), 0.06, true, 30.0)
		"cinzas":
			# Cinza caindo como neve escura e lenta.
			_configure(140, 4.2, Vector3(0.4, -1, 0.1), 1.15,
				Color(0.88, 0.84, 0.82, 0.85), 0.075, true, 22.0)
		"vento_celeste":
			# Correntes de vento soprando de lado sobre as ilhas.
			_configure(120, 2.0, Vector3(1, -0.08, 0.25), 5.6,
				Color(0.86, 0.96, 1, 0.75), 0.05, true, 16.0)
		"nevoa_fantasma":
			# Nevoa baixa de almas: motas grandes e lentas azul-violeta.
			_configure(95, 5.2, Vector3(0.5, -0.05, 0.18), 0.65,
				Color(0.78, 0.86, 1, 0.52), 0.17, true, 34.0)
		"cinzas_reino":
			# Cinzas palidas caindo sobre as ruas assombradas.
			_configure(145, 4.4, Vector3(0.38, -1, 0.1), 1.05,
				Color(0.86, 0.85, 0.92, 0.85), 0.075, true, 22.0)
		"motas_vazio":
			# Motas violeta subindo do abismo (modesto, legivel).
			_configure(95, 4.6, Vector3(0.45, 0.55, 0.15), 0.7,
				Color(0.9, 0.64, 1, 0.9), 0.06, true, 34.0)
		"bruma_abissal":
			# Bruma violeta baixa e lenta sobre as fendas.
			_configure(90, 5.4, Vector3(0.5, -0.04, 0.18), 0.62,
				Color(0.72, 0.56, 0.98, 0.5), 0.17, true, 34.0)
		"amanhecer_estrelado":
			# Estrelas douradas flutuando no amanhecer eterno.
			_configure(95, 4.8, Vector3(0.4, 0.35, 0.12), 0.65,
				Color(1, 0.88, 0.52, 0.92), 0.06, true, 34.0)
		"aurora_dourada":
			# Veu de aurora rosa-dourada descendo devagar.
			_configure(90, 5.4, Vector3(0.55, -0.18, 0.15), 0.6,
				Color(1, 0.76, 0.72, 0.55), 0.15, true, 34.0)
		"penas":
			# Penas brancas flutuando devagar no arquipelago.
			_configure(80, 4.6, Vector3(0.8, -0.45, 0.2), 1.15,
				Color(0.97, 0.98, 1, 0.9), 0.09, false, 26.0)
		_:
			_particles.emitting = false
			_particles.amount = 1

func _configure(amount: int, lifetime: float, direction: Vector3,
		speed: float, color: Color, size: float, round_particle: bool,
		spread: float) -> void:
	_particles.amount = amount
	_particles.lifetime = lifetime
	_particles.preprocess = lifetime
	_particles.direction = direction.normalized()
	_particles.spread = spread
	_particles.gravity = Vector3.ZERO
	_particles.initial_velocity_min = speed * 0.75
	_particles.initial_velocity_max = speed * 1.2
	_particles.damping_min = 0.0
	_particles.damping_max = 0.05
	_particles.scale_amount_min = 0.7
	_particles.scale_amount_max = 1.3
	_particles.color = color
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color.WHITE
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = true
	if round_particle:
		var sm := SphereMesh.new()
		sm.radius = size
		sm.height = size * 2.0
		sm.radial_segments = 6
		sm.rings = 3
		sm.material = m
		_particles.mesh = sm
	else:
		# Gota de chuva: risco fino e comprido.
		var qm := QuadMesh.new()
		qm.size = Vector2(size * 0.7, size * 7.0)
		qm.material = m
		_particles.mesh = qm
	_particles.emitting = true
