extends SceneTree
## Probe de boot: instancia a cena principal (titulo), conta nos e mede tempo.
## Tambem simula Continue com save antigo (era v0.2/v0.3, sem campos novos).

func _count_nodes(n: Node) -> int:
	var total := 1
	for c in n.get_children():
		total += _count_nodes(c)
	return total

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	print("BOOT titulo ok em ", Time.get_ticks_msec() - t0, " ms")
	print("nos totais: ", _count_nodes(game))
	print("inimigos: ", game.enemies.size(), " baus: ", game.chests.size(),
		" coleta: ", game.gather_nodes.size())
	print("memoria estatica MB: ", Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
	print("objetos: ", Performance.get_monitor(Performance.OBJECT_COUNT))
	# Save antigo estilo v0.2.2/v0.3: poucos campos, sem inventario/skills/
	# missoes/profissoes/racial/montarias/andar.
	var old_save := {
		"nome": "Leon", "classe": "mago_elemental", "raca": "humano",
		"level": 3, "xp": 40, "attrs": {"forca": 5, "vitalidade": 5,
		"agilidade": 5, "inteligencia": 15, "destreza": 5, "espirito": 5,
		"sorte": 5}, "unspent": 0, "moedas": 50, "pocoes_hp": 3,
		"pos": [0, 1, 14], "guardiao_derrotado": false, "abates": 7,
	}
	game.start_game(old_save)
	await physics_frame
	await physics_frame
	print("SAVE ANTIGO ok, player=", game.player != null,
		" hp=", game.player.hp if game.player else -1,
		" andar=", game.current_floor)
	# Viagem sob demanda por todos os andares e volta.
	for f in [2, 3, 4, 5, 6, 7, 8, 9, 10, 1]:
		game._ensure_floor(f)
		game.set_floor(f, Vector3(500.0 * (f - 1), 1, 14))
		await physics_frame
		print("ANDAR ", f, " ok, inimigos=", game.enemies.size(),
			" nos=", _count_nodes(game))
	# Continue com save no Andar 6 (constroi so o necessario).
	var save6 := old_save.duplicate()
	save6["andar"] = 6
	save6["pos"] = [2500, 1, 14]
	game.start_game(save6)
	await physics_frame
	print("SAVE ANDAR 6 ok, andar=", game.current_floor,
		" player=", game.player != null)
	# Continue com save no Andar 7 (v0.14.0).
	var save7 := old_save.duplicate()
	save7["andar"] = 7
	save7["pos"] = [3000, 1, 58]
	game.start_game(save7)
	await physics_frame
	print("SAVE ANDAR 7 ok, andar=", game.current_floor,
		" player=", game.player != null)
	# Continue com save no Andar 8 (v0.15.0).
	var save8 := old_save.duplicate()
	save8["andar"] = 8
	save8["pos"] = [3500, 1, 66]
	game.start_game(save8)
	await physics_frame
	print("SAVE ANDAR 8 ok, andar=", game.current_floor,
		" player=", game.player != null)
	# Continue com save no Andar 9 (v0.16.0).
	var save9 := old_save.duplicate()
	save9["andar"] = 9
	save9["pos"] = [4000, 1, 66]
	game.start_game(save9)
	await physics_frame
	print("SAVE ANDAR 9 ok, andar=", game.current_floor,
		" player=", game.player != null)
	# Continue com save no Andar 10 (v0.17.0, torre completa).
	var save10 := old_save.duplicate()
	save10["andar"] = 10
	save10["pos"] = [4500, 1, 66]
	game.start_game(save10)
	await physics_frame
	print("SAVE ANDAR 10 ok, andar=", game.current_floor,
		" player=", game.player != null)
	quit(0)
