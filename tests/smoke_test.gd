extends SceneTree
## Smoke test headless: instancia o jogo, cria personagem, luta, usa
## habilidade, salva e recarrega. Rodar:
## godot --headless --path . -s tests/smoke_test.gd

var failures := 0

func _check(cond: bool, name: String) -> void:
	if cond:
		print("  ok - ", name)
	else:
		failures += 1
		printerr("  FALHOU - ", name)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game: Node = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	_check(game.enemies.size() == 18, "boot constroi so o Andar 1 (18 inimigos)")
	for f in [2, 3, 4, 5, 6, 7, 8, 9, 10]:
		game._ensure_floor(f)
	_check(game.enemies.size() == 171, "171 inimigos apos construir andares 2-10 sob demanda")
	var c := GameData.class_by_id("espadachim")
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	game.start_game({
		"nome": "Teste", "classe": "espadachim", "level": 1, "xp": 0,
		"attrs": attrs, "unspent": 0, "moedas": 20, "pocoes_hp": 5,
		"materiais": {}, "pos": [0, 1, 14], "guardiao_derrotado": false,
		"abates": 0, "dominio": {"espadachim": 1}, "andar": 1, "versao_save": 1,
	})
	await physics_frame
	await physics_frame
	_check(game.player != null, "personagem criado")
	_check(game.player.hp > 0.0, "HP inicial positivo")
	# Teleporta para perto de um slime e ataca (combo).
	var slime: Node3D = game.enemies[0]
	game.player.global_position = slime.global_position + Vector3(0, 0.5, 1.6)
	await physics_frame
	var hp_before: float = slime.hp
	for i in range(6):
		game.press_attack()
		await create_timer(0.4).timeout
	_check(slime.hp < hp_before or slime.dead, "combo causou dano no slime")
	# Habilidade da classe consome MP.
	var mp_before: float = game.player.mp
	game.press_skill()
	await process_frame
	_check(game.player.mp < mp_before, "habilidade consumiu MP")
	# Esquiva consome Vigor e da i-frames.
	game.player.vigor = game.player.max_vigor()
	game.press_dodge()
	_check(game.player.is_invulnerable(), "esquiva ativa i-frames")
	var hp_p: float = game.player.hp
	game.damage_player(50.0, slime)
	_check(game.player.hp == hp_p, "i-frames bloqueiam dano")
	await create_timer(0.6).timeout
	# Dano normal e pocao.
	game.damage_player(20.0, slime)
	_check(game.player.hp < hp_p, "dano reduz HP")
	var potions: int = int(game.player.state["pocoes_hp"])
	game.press_potion()
	_check(int(game.player.state["pocoes_hp"]) == potions - 1, "pocao consumida")
	# Pocao de MP (v0.2): save antigo sem o campo recebe padrao 3.
	_check(int(game.player.state.get("pocoes_mp", -1)) == 3,
		"save antigo ganha pocoes_mp padrao")
	game.player.mp = game.player.max_mp() * 0.3
	var mp_potions: int = int(game.player.state["pocoes_mp"])
	var mp_before_potion: float = game.player.mp
	game.press_mp_potion()
	_check(int(game.player.state["pocoes_mp"]) == mp_potions - 1
		and game.player.mp > mp_before_potion, "pocao de MP consumida e restaura MP")
	# HUD v0.2: 6 slots, minimapa e rastreador de missao presentes.
	_check(game.hud.skill_slots.size() == 6, "HUD com 6 slots de habilidade")
	_check(game.hud.minimap != null, "minimapa presente")
	_check(game.hud.quest_title != null, "rastreador de missao presente")
	# Arte v0.2.1: retrato da raca no medalhao + icone da classe no HUD.
	_check(game.hud.portrait_rect != null and game.hud.portrait_rect.texture != null,
		"retrato da raca no HUD")
	_check(game.hud.class_icon_rect != null and game.hud.class_icon_rect.texture != null,
		"icone da classe no HUD")
	_check(ArtAssets.PORTRAITS.size() == 8 and ArtAssets.CLASS_ICONS.size() == 8,
		"8 retratos e 8 icones carregados")
	# XP e nivel.
	var levels := Progression.gain_xp(game.player.state, Progression.xp_for_next_level(1))
	_check(levels == 1 and int(game.player.state["unspent"]) == 5, "subiu de nivel com 5 pontos")
	# Salvar e recarregar.
	game.save_now(false)
	var loaded := SaveSystem.load_game()
	_check(str(loaded.get("nome", "")) == "Teste", "save/load JSON funciona")
	_check(loaded.has("pocoes_mp"), "save grava pocoes_mp")
	_check(loaded.has("inventario") and loaded.has("equipamentos"), "save grava mochila/equipamentos")
	# Visual primitivo das 8 racas aprovadas instancia sem erro.
	for r in GameData.races():
		var p := Player.new()
		root.add_child(p)
		p.setup({"nome": "Teste", "classe": "espadachim", "raca": str(r["id"]),
			"level": 1, "xp": 0, "attrs": attrs.duplicate()}, game)
		_check(p.body_root != null and p.body_root.get_child_count() > 10,
			"visual da raca: " + str(r["nome"]))
		p.queue_free()
		await process_frame
	# Texturas v0.3: materiais procedurais carregam e sao compartilhados.
	_check(Prim.tex_mat("grass") != null and Prim.tex_mat("grass") == Prim.tex_mat("grass"),
		"texturas procedurais com cache de material")
	_check(Prim.tex_mat("portal", Color.WHITE, Vector2.ONE, 0.8).emission_enabled,
		"textura do portal com emissao")
	# Inventario v0.4.0: migracao, conjunto, equipar e aprimorar.
	_check(game.player.state.has("inventario") and game.player.state.has("equipamentos"),
		"save antigo ganhou mochila/equipamentos")
	_check(str(game.player.state["equipamentos"]["arma"]["id"]) == "espada_iniciante",
		"arma inicial equipada")
	_check(ItemSystem.set_count(game.player.state, "vale") == 4, "conjunto do Vale 4 pecas")
	_check(game.hud.bag_button != null and game.hud.inventory_panel != null,
		"botao mochila e tela de inventario no HUD")
	var ring_uid := ""
	for inst in game.player.state["inventario"]:
		if str(inst["id"]) == "anel_vigor":
			ring_uid = str(inst["uid"])
	var vigor_before: float = game.player.max_vigor()
	game.equip_item(ring_uid)
	_check(game.player.max_vigor() > vigor_before, "equipar anel aumenta Vigor maximo")
	game.player.state["moedas"] = 9999
	ItemSystem.add_item(game.player.state, ItemSystem.make_instance("fragmento_pedra", "comum", 20))
	ItemSystem.add_item(game.player.state, ItemSystem.make_instance("presa_lobo", "comum", 20))
	var weapon_uid := str(game.player.state["equipamentos"]["arma"]["uid"])
	game.player.state["equipamentos"]["arma"]["aprimoramento"] = 5
	var enh_fail := ItemSystem.try_enhance(game.player.state, weapon_uid, null, 0.999)
	_check(not bool(enh_fail.get("sucesso", true))
		and int(game.player.state["equipamentos"]["arma"]["aprimoramento"]) == 5,
		"falha de aprimoramento protege o item")
	# Todas as classes: arma inicial visivel/equipada e ataque basico acerta
	# na distancia certa (magos/arqueiro/clerigo/invocador a distancia).
	var original_player = game.player
	for e in game.enemies:
		e.dead = true
		e.visible = false
		e.set_physics_process(false)
	for cdata in GameData.classes():
		var cid := str(cdata["id"])
		var attrs2: Dictionary = {}
		for key in Progression.ATTRIBUTES:
			attrs2[key] = int(cdata["atributos_base"][key])
		var p2 := Player.new()
		root.add_child(p2)
		p2.setup({"nome": "Teste", "classe": cid, "raca": "humano", "level": 5,
			"xp": 0, "attrs": attrs2, "unspent": 0, "moedas": 100,
			"pocoes_hp": 5, "pocoes_mp": 3, "materiais": {}}, game)
		_check(str(p2.state["equipamentos"]["arma"]["id"]) == str(ItemSystem.STARTER_WEAPONS[cid]),
			"arma inicial equipada: " + cid)
		_check(p2.weapon_root != null and p2.weapon_root.get_child_count() >= 2,
			"arma inicial visivel: " + cid)
		game.player = p2
		var target: Node3D = game.enemies[1]
		target.dead = false
		target.visible = true
		target.set_physics_process(true)
		target.hp = target.max_hp
		var ranged_class: bool = cid in ["arqueiro", "mago_elemental", "mago_arcano", "clerigo", "invocador"]
		p2.global_position = target.global_position + Vector3(0, 0.5, 5.5 if ranged_class else 1.7)
		p2.facing_yaw = PI
		p2.rotation.y = PI
		await physics_frame
		var target_hp: float = target.hp
		var projectiles_before: int = game.projectiles.size()
		p2.try_attack()
		if ranged_class:
			_check(game.projectiles.size() > projectiles_before,
				"ataque a distancia dispara projetil: " + cid)
		await create_timer(1.1).timeout
		_check(target.hp < target_hp or target.dead, "ataque basico acerta: " + cid)
		game.player = original_player
		p2.queue_free()
		await process_frame
	# Relogio do mundo coerente com horario real.
	_check(DayCycle.now_hours() >= 0.0 and DayCycle.now_hours() < 24.0, "relogio 24h reais")
	if failures == 0:
		print("ETHERIA SMOKE: TODOS PASSARAM")
	else:
		printerr("ETHERIA SMOKE: ", failures, " FALHAS")
	quit(1 if failures > 0 else 0)
