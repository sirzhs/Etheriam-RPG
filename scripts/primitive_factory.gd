class_name Prim
extends RefCounted
## Fabrica de primitivas estilizadas. v0.3.0: materiais com texturas
## procedurais leves (assets/textures, geradas por tools/generate_textures.py),
## compartilhados via cache para desempenho no Android.

static var _tex_cache := {}
static var _mat_cache := {}

## Material com textura procedural + tingimento (paleta navy/teal/dourado
## do design aprovado). uv = repeticoes da textura na superficie.
static func tex_mat(tex_name: String, tint := Color.WHITE, uv := Vector2.ONE,
		emission := 0.0, alpha := 1.0, roughness := 0.85, metallic := 0.0) -> StandardMaterial3D:
	var key := "%s|%s|%s|%.2f|%.2f|%.2f|%.2f" % [tex_name, tint.to_html(), uv, emission, alpha, roughness, metallic]
	if _mat_cache.has(key):
		return _mat_cache[key]
	if not _tex_cache.has(tex_name):
		_tex_cache[tex_name] = load("res://assets/textures/" + tex_name + ".png")
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex_cache[tex_name]
	var c := tint
	c.a = alpha
	m.albedo_color = c
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.uv1_scale = Vector3(uv.x, uv.y, 1.0)
	m.roughness = roughness
	m.metallic = metallic
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = tint
		m.emission_energy_multiplier = emission
		m.emission_texture = _tex_cache[tex_name]
	_mat_cache[key] = m
	return m

## Material liso com brilho controlado (metal, gelatina, olhos...).
static func gloss_mat(color: Color, roughness := 0.35, metallic := 0.0,
		emission := 0.0, alpha := 1.0) -> StandardMaterial3D:
	var m := mat(color, emission, alpha)
	m.roughness = roughness
	m.metallic = metallic
	return m

static func box_m(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func sphere_m(parent: Node3D, radius: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 20
	mesh.rings = 10
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func cylinder_m(parent: Node3D, r_top: float, r_bottom: float, height: float,
		pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = r_top
	mesh.bottom_radius = r_bottom
	mesh.height = height
	mesh.radial_segments = 16
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func cone_m(parent: Node3D, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
	return cylinder_m(parent, 0.01, radius, height, pos, material)

static func capsule_m(parent: Node3D, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func torus_m(parent: Node3D, inner: float, outer: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 32
	mesh.ring_segments = 12
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func quad_m(parent: Node3D, size: Vector2, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = size
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func static_box_m(parent: Node3D, size: Vector3, pos: Vector3, material: Material, rot_y := 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = rot_y
	parent.add_child(body)
	box_m(body, size, Vector3.ZERO, material)
	collision_box(body, size, Vector3.ZERO)
	return body

static func mat(color: Color, emission := 0.0, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var c := color
	c.a = alpha
	m.albedo_color = c
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.85
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

static func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, emission := 0.0, alpha := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat(color, emission, alpha)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func sphere(parent: Node3D, radius: float, pos: Vector3, color: Color, emission := 0.0, alpha := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	mesh.material = mat(color, emission, alpha)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func cylinder(parent: Node3D, r_top: float, r_bottom: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = r_top
	mesh.bottom_radius = r_bottom
	mesh.height = height
	mesh.radial_segments = 12
	mesh.material = mat(color)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func cone(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	return cylinder(parent, 0.01, radius, height, pos, color)

static func capsule(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.material = mat(color)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func torus(parent: Node3D, inner: float, outer: float, pos: Vector3, color: Color, emission := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 24
	mesh.ring_segments = 10
	mesh.material = mat(color, emission)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

static func label3d(parent: Node3D, text: String, pos: Vector3, color := Color.WHITE, size := 64) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.font_size = size
	l.modulate = color
	l.outline_size = 12
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	parent.add_child(l)
	return l

static func collision_box(parent: Node3D, size: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	parent.add_child(cs)
	return cs

static func collision_capsule(parent: Node3D, radius: float, height: float, pos: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	cs.position = pos
	parent.add_child(cs)
	return cs

static func static_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, rot_y := 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = rot_y
	parent.add_child(body)
	if color.a > 0.0:
		box(body, size, Vector3.ZERO, color, 0.0, color.a)
	collision_box(body, size, Vector3.ZERO)
	return body

## Prisma (telhados/cumeeiras cheias, sem o vao das placas inclinadas).
static func prism_m(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = size
	mesh.left_to_right = 0.5
	mesh.material = material
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi

## Disco macio de sombra/contato sob personagens e arvores (barato e bonito).
static func soft_disc(parent: Node3D, radius: float, pos: Vector3, alpha := 0.28) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.02
	mesh.radial_segments = 24
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.02, 0.08, 0.05, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = m
	mi.mesh = mesh
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _particle_mesh(color: Color, size: float, round_particle: bool) -> Mesh:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = true
	if round_particle:
		var sm := SphereMesh.new()
		sm.radius = size
		sm.height = size * 2.0
		sm.radial_segments = 8
		sm.rings = 4
		sm.material = m
		return sm
	var qm := QuadMesh.new()
	qm.size = Vector2(size * 2.0, size * 1.4)
	qm.material = m
	return qm

## Particulas ambientais baratas (petalas, vagalumes, motas, fumaca, portal).
static func ambient_particles(parent: Node3D, node_name: String, pos: Vector3,
		extents: Vector3, color: Color, amount: int, lifetime: float,
		velocity: Vector3, gravity: Vector3, size: float,
		round_particle := true, spread := 35.0) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = node_name
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = lifetime
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = extents
	p.direction = velocity.normalized() if velocity.length() > 0.01 else Vector3.UP
	p.spread = spread
	p.gravity = gravity
	p.initial_velocity_min = velocity.length() * 0.55
	p.initial_velocity_max = velocity.length() * 1.25
	p.damping_min = 0.1
	p.damping_max = 0.35
	p.scale_amount_min = 0.65
	p.scale_amount_max = 1.35
	p.color = color
	p.mesh = _particle_mesh(Color.WHITE, size, round_particle)
	parent.add_child(p)
	return p

## Explosao curta de particulas (golpes, habilidades, cura, nivel).
static func burst(parent: Node3D, pos: Vector3, color: Color, amount := 16,
		speed := 3.2, size := 0.07) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = 0.55
	p.one_shot = true
	p.explosiveness = 0.92
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.22
	p.direction = Vector3.UP
	p.spread = 180.0
	p.gravity = Vector3(0, -3.5, 0)
	p.initial_velocity_min = speed * 0.45
	p.initial_velocity_max = speed
	p.damping_min = 1.2
	p.damping_max = 2.2
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	p.color = color
	p.mesh = _particle_mesh(Color.WHITE, size, true)
	parent.add_child(p)
	p.emitting = true
	if p.is_inside_tree():
		p.get_tree().create_timer(1.1).timeout.connect(p.queue_free)
	return p
