extends SceneTree
func _init() -> void:
	_run.call_deferred()
func _run() -> void:
	var game: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({"nome":"Leon","classe":"espadachim","level":3,"xp":20,"attrs":attrs,"unspent":0,"moedas":120,"pocoes_hp":5,"materiais":{},"pos":[0,1,16],"guardiao_derrotado":false,"abates":0,"dominio":{},"andar":1,"versao_save":1})
	# Forca meio-dia so para a captura de conferencia visual.
	game.day_cycle.set_process(false)
	game.day_cycle.sun.rotation_degrees = Vector3(-55, -35, 0)
	game.day_cycle.sun.light_energy = 1.25
	game.day_cycle.moon.light_energy = 0.0
	game.day_cycle.sky_mat.sky_top_color = Color(0.25, 0.55, 0.95)
	game.day_cycle.sky_mat.sky_horizon_color = Color(0.75, 0.85, 0.95)
	game.day_cycle.env.environment.ambient_light_energy = 0.9
	game.cam_yaw = PI
	game.cam_pitch = 0.38
	for i in range(30):
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png("/tmp/etheria_vila.png")
	# Segunda captura: portal + guardiao
	game.player.global_position = Vector3(0, 1, -18)
	game.cam_yaw = 0.0
	for i in range(20):
		await process_frame
	root.get_texture().get_image().save_png("/tmp/etheria_portal.png")
	print("CAPTURAS OK")
	quit(0)
