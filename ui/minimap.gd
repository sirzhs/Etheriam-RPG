class_name EtheriaMinimap
extends Control
## Minimapa circular do HUD v0.2 (design Figma aprovado em 22/12/2026).
## Centrado no jogador, norte para cima (-Z do mundo): pontos para NPC,
## inimigos vivos (Elite maior), portal e seta do jogador.

var game: Node = null
const RANGE_M := 66.0
var _range_m := 66.0  # metros do mundo representados do centro a borda

const NAVY := Color(0.0431, 0.1137, 0.1804)
const GOLD := Color(0.9098, 0.7216, 0.2941)
const TEAL := Color(0.0784, 0.7216, 0.6510)
const CREAM := Color(1.0000, 0.9647, 0.8784)

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _to_map(world_pos: Vector3, center: Vector3, origin: Vector2, radius: float) -> Vector2:
	var rel := Vector2(world_pos.x - center.x, world_pos.z - center.z) / _range_m * radius
	if rel.length() > radius - 7.0:
		rel = rel.normalized() * (radius - 7.0)
	return origin + rel

func _draw() -> void:
	# Percepcao Elfica (v0.9.0): minimapa enxerga mais longe.
	var range_m := RANGE_M
	if game != null and game.player != null:
		range_m *= 1.0 + float(game.player.passives.get("minimapa", 0.0))
	_range_m = range_m
	var radius := minf(size.x, size.y) / 2.0 - 3.0
	var origin := size / 2.0
	# Fundo + aneis de distancia + borda dourada
	draw_circle(origin, radius, Color(NAVY, 0.82))
	draw_arc(origin, radius * 0.55, 0, TAU, 48, Color(TEAL, 0.25), 1.5)
	draw_arc(origin, radius - 1.5, 0, TAU, 64, GOLD, 3.0)
	if game == null or game.player == null:
		return
	var center: Vector3 = game.player.global_position
	# Rio do andar atual (linha azul), zonas (pontinhos).
	var river_x := float(game.active_world_info().get("rio_x", 34.0))
	if absf(river_x - center.x) < range_m:
		var river_top := _to_map(Vector3(river_x, 0, center.z - range_m), center, origin, radius)
		var river_bot := _to_map(Vector3(river_x, 0, center.z + range_m), center, origin, radius)
		draw_line(river_top, river_bot, Color(0.25, 0.65, 0.95, 0.65), 5.0)
	# Rio de lava de Ignis (linha laranja) + pontes seguras.
	if game.active_world_info().has("lava_z"):
		var lava_z := float(game.active_world_info()["lava_z"])
		if absf(lava_z - center.z) < range_m:
			var lava_left := _to_map(Vector3(center.x - range_m, 0, lava_z), center, origin, radius)
			var lava_right := _to_map(Vector3(center.x + range_m, 0, lava_z), center, origin, radius)
			draw_line(lava_left, lava_right, Color(1, 0.48, 0.16, 0.8), 6.0)
			for bridge_x in game.active_world_info().get("lava_bridges", []):
				var bp := _to_map(Vector3(float(bridge_x), 0, lava_z), center, origin, radius)
				draw_circle(bp, 4.0, Color(0.96, 0.9, 0.78, 0.95))
	# Arquipelago Celeste: ilhas (discos claros) e pontes de corda.
	if game.active_world_info().has("islands"):
		for bridge in game.active_world_info().get("bridges", []):
			var ba := _to_map(bridge["a"], center, origin, radius)
			var bb := _to_map(bridge["b"], center, origin, radius)
			draw_line(ba, bb, Color(0.92, 0.82, 0.62, 0.85), 3.0)
		for island in game.active_world_info()["islands"]:
			var ip := _to_map(island["pos"], center, origin, radius)
			var ir := float(island["rx"]) / _range_m * radius
			draw_circle(ip, ir, Color(0.55, 0.9, 0.68, 0.5))
			draw_arc(ip, ir, 0, TAU, 40, Color(0.85, 0.97, 1, 0.75), 1.6)
	# Reino Esquecido: ruas da capital + tabuas de memoria.
	if game.active_world_info().has("streets"):
		for street in game.active_world_info()["streets"]:
			var sa := _to_map(street["a"], center, origin, radius)
			var sb := _to_map(street["b"], center, origin, radius)
			draw_line(sa, sb, Color(0.82, 0.85, 0.96, 0.55), 3.5)
		var read_tablets: Array = game.player.state.get("tabuas_lidas", [])
		for tablet in game.active_world_info().get("tablets", []):
			var tp := _to_map(tablet["pos"], center, origin, radius)
			var done := str(tablet["id"]) in read_tablets
			draw_circle(tp, 3.4, Color(0.55, 0.95, 0.7, 0.9) if done
				else Color(0.78, 0.68, 1, 0.95))
	# Abismo/Trono: trilhas (violeta/douradas) e zonas de luz.
	if game.active_world_info().has("paths"):
		var path_color := Color(1, 0.84, 0.45, 0.6) \
			if int(game.current_floor) == 10 else Color(0.78, 0.62, 0.98, 0.55)
		for path in game.active_world_info()["paths"]:
			var pa := _to_map(path["a"], center, origin, radius)
			var pb := _to_map(path["b"], center, origin, radius)
			draw_line(pa, pb, path_color, 3.5)
		for lit in game.active_world_info().get("lit_zones", []):
			var lp := _to_map(lit["pos"], center, origin, radius)
			var lr := float(lit["raio"]) / _range_m * radius
			draw_circle(lp, lr, Color(1, 0.8, 0.45, 0.16))
			draw_arc(lp, lr, 0, TAU, 36, Color(1, 0.82, 0.48, 0.65), 1.5)
			draw_circle(lp, 3.0, Color(1, 0.85, 0.5, 0.95))
	if game.active_world_info().has("zones"):
		for zone_name in game.active_world_info()["zones"].keys():
			var zp := _to_map(game.active_world_info()["zones"][zone_name], center, origin, radius)
			draw_circle(zp, 3.2, Color(TEAL, 0.85))
	# Portais do andar (ciano), NPCs (dourado), inimigos (vermelho).
	for portal in game.active_world_info().get("portals", []):
		var pp := _to_map(portal["pos"], center, origin, radius)
		draw_circle(pp, 6.0, Color.html("#38BDF8"))
		draw_arc(pp, 6.0, 0, TAU, 24, CREAM, 1.5)
	for npc_id in game.active_world_info().get("npcs", {}).keys():
		var np := _to_map(game.active_world_info()["npcs"][npc_id],
			center, origin, radius)
		draw_colored_polygon(PackedVector2Array([
			np + Vector2(0, -7), np + Vector2(5, 0), np + Vector2(0, 7), np + Vector2(-5, 0)]), GOLD)
	for e in game.enemies:
		if e.dead or int(e.floor_id) != int(game.current_floor):
			continue
		if Vector2(e.global_position.x - center.x, e.global_position.z - center.z).length() > range_m * 0.96:
			continue
		var ep := _to_map(e.global_position, center, origin, radius)
		if bool(e.data.get("elite", false)):
			draw_circle(ep, 6.5, Color.html("#A78BFA"))
			draw_arc(ep, 6.5, 0, TAU, 24, GOLD, 2.0)
		else:
			draw_circle(ep, 4.0, Color.html("#F87171"))
	# Jogador: seta teal apontando para onde o personagem olha.
	# facing_yaw: 0 = +Z (sul no mapa); norte (-Z) e para cima.
	var dir := Vector2(sin(game.player.facing_yaw), cos(game.player.facing_yaw))
	var side := Vector2(-dir.y, dir.x)
	draw_colored_polygon(PackedVector2Array([
		origin + dir * 11.0, origin - dir * 7.0 + side * 6.5, origin - dir * 7.0 - side * 6.5]), TEAL)
	draw_arc(origin, 12.5, 0, TAU, 32, Color(CREAM, 0.85), 1.5)
	# Indicador de norte
	var font := ThemeDB.fallback_font
	draw_circle(origin + Vector2(0, -radius + 13), 11.0, Color(NAVY, 0.9))
	draw_string(font, origin + Vector2(-6, -radius + 20), "N",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.html("#F6D98A"))
