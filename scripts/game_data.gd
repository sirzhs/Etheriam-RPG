class_name GameData
extends RefCounted
## Carrega dados (classes/inimigos) de data/*.json — dados separados da logica.

static var _classes: Array = []
static var _enemies: Dictionary = {}
static var professions: Array = []
static var _races: Array = []

static func load_all() -> void:
	if not _classes.is_empty():
		return
	var c: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/classes.json"))
	if c is Dictionary:
		_classes = c.get("classes", [])
		professions = c.get("profissoes", [])
	var r: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/races.json"))
	if r is Dictionary:
		_races = r.get("racas", [])
	var e: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	if e is Dictionary:
		for enemy in e.get("inimigos", []):
			_enemies[enemy["id"]] = enemy

static func classes() -> Array:
	load_all()
	return _classes

static func class_by_id(id: String) -> Dictionary:
	for c in classes():
		if c["id"] == id:
			return c
	return classes()[0] if not classes().is_empty() else {}

static func enemy_by_id(id: String) -> Dictionary:
	load_all()
	return _enemies.get(id, {})

static func races() -> Array:
	load_all()
	return _races

static func race_by_id(id: String) -> Dictionary:
	for r in races():
		if r["id"] == id:
			return r
	return races()[0] if not races().is_empty() else {}
