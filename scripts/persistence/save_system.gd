class_name SaveSystem
extends RefCounted
## Persistencia local (offline). Separada da logica para permitir, no futuro,
## sincronizacao validada pelo servidor (multiplayer) sem reescrever o jogo.

const SAVE_PATH := "user://etheria_save.json"

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func save_game(data: Dictionary) -> bool:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true

static func load_game() -> Dictionary:
	if not has_save():
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed if parsed is Dictionary else {}

static func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
