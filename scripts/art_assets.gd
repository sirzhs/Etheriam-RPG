class_name ArtAssets
extends RefCounted
## Arte 2D aprovada do Canva (v0.2.1), otimizada em assets/art/
## (tools/prepare_art.py regenera a partir de ~/workspace/etheria/art-canva).

const TITLE_ART: Texture2D = preload("res://assets/art/title_art.jpg")
const EMBLEM: Texture2D = preload("res://assets/art/emblem.png")

const PORTRAITS := {
	"humano": preload("res://assets/art/portraits/humano.jpg"),
	"elfo": preload("res://assets/art/portraits/elfo.jpg"),
	"anao": preload("res://assets/art/portraits/anao.jpg"),
	"draconiano": preload("res://assets/art/portraits/draconiano.jpg"),
	"feral": preload("res://assets/art/portraits/feral.jpg"),
	"etereo": preload("res://assets/art/portraits/etereo.jpg"),
	"umbrano": preload("res://assets/art/portraits/umbrano.jpg"),
	"celestial": preload("res://assets/art/portraits/celestial.jpg"),
}

const PORTRAITS_ROUND := {
	"humano": preload("res://assets/art/portraits/humano_round.png"),
	"elfo": preload("res://assets/art/portraits/elfo_round.png"),
	"anao": preload("res://assets/art/portraits/anao_round.png"),
	"draconiano": preload("res://assets/art/portraits/draconiano_round.png"),
	"feral": preload("res://assets/art/portraits/feral_round.png"),
	"etereo": preload("res://assets/art/portraits/etereo_round.png"),
	"umbrano": preload("res://assets/art/portraits/umbrano_round.png"),
	"celestial": preload("res://assets/art/portraits/celestial_round.png"),
}

const CLASS_ICONS := {
	"espadachim": preload("res://assets/art/icons/espadachim.jpg"),
	"cavaleiro": preload("res://assets/art/icons/cavaleiro.jpg"),
	"assassino": preload("res://assets/art/icons/assassino.jpg"),
	"arqueiro": preload("res://assets/art/icons/arqueiro.jpg"),
	"mago_elemental": preload("res://assets/art/icons/mago_elemental.jpg"),
	"mago_arcano": preload("res://assets/art/icons/mago_arcano.jpg"),
	"clerigo": preload("res://assets/art/icons/clerigo.jpg"),
	"invocador": preload("res://assets/art/icons/invocador.jpg"),
}

static func portrait(race_id: String) -> Texture2D:
	return PORTRAITS.get(race_id, PORTRAITS["humano"])

static func portrait_round(race_id: String) -> Texture2D:
	return PORTRAITS_ROUND.get(race_id, PORTRAITS_ROUND["humano"])

static func class_icon(class_id: String) -> Texture2D:
	return CLASS_ICONS.get(class_id, CLASS_ICONS["espadachim"])
