extends SceneTree
## Capturas de conferencia da v0.1.1: criacao com 8 racas + fileira das
## 4 novas racas (Ferais, Etereos, Umbranos, Celestiais).
## Rodar com display (Xvfb): godot --path . -s tests/capture_racas.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	# 1) Tela de criacao com as 8 racas aprovadas.
	game._show_creation()
	game._select_race("celestial")
	game._select_class("clerigo")
	for i in range(20):
		await process_frame
	root.get_texture().get_image().save_png("/tmp/etheria_criacao_8racas.png")
	# 2) Fileira das 4 novas racas na vila (meio-dia forcado p/ conferencia).
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({"nome": "Leon", "classe": "espadachim", "raca": "celestial",
		"level": 1, "xp": 0, "attrs": attrs, "unspent": 0, "moedas": 20,
		"pocoes_hp": 5, "materiais": {}, "pos": [0, 1, 16],
		"guardiao_derrotado": false, "abates": 0, "dominio": {}, "andar": 1,
		"versao_save": 1})
	game.day_cycle.set_process(false)
	game.day_cycle.sun.rotation_degrees = Vector3(-55, -35, 0)
	game.day_cycle.sun.light_energy = 1.25
	game.day_cycle.moon.light_energy = 0.0
	game.day_cycle.sky_mat.sky_top_color = Color(0.25, 0.55, 0.95)
	game.day_cycle.sky_mat.sky_horizon_color = Color(0.75, 0.85, 0.95)
	game.day_cycle.env.environment.ambient_light_energy = 0.9
	game.hud.visible = false
	game.player.visible = false
	game.player.set_physics_process(false)
	var novas := ["feral", "etereo", "umbrano", "celestial"]
	var nomes := ["Feral", "Etéreo", "Umbrano", "Celestial"]
	for i in range(novas.size()):
		var p := Player.new()
		game.add_child(p)
		p.setup({"nome": nomes[i], "classe": "espadachim", "raca": novas[i],
			"level": 1, "xp": 0, "attrs": attrs.duplicate()}, game)
		p.global_position = Vector3(-4.8 + i * 2.4, 0.05, 22)
		p.facing_yaw = 0.0
		p.rotation.y = 0.0
		p.set_physics_process(false)
	game.camera.position = Vector3(-1.2, 2.1, 28.5)
	game.camera.look_at(Vector3(-1.2, 1.35, 22))
	# Mantem a camera fixa durante as capturas (o jogo reposiciona a cada frame).
	game.set_process(false)
	for i in range(30):
		await process_frame
	root.get_texture().get_image().save_png("/tmp/etheria_novas_racas.png")
	print("CAPTURAS RACAS OK")
	quit(0)
