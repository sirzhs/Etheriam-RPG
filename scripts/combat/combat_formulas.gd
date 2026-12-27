class_name Combat
extends RefCounted
## Formulas de combate v0.4.1 (pedido do Leon: o dano escala com o nivel
## do personagem e com os atributos ajustados/requisitos).
## TODOS os valores numericos sao PROVISORIOS de prototipo, documentados
## em docs/formulas-combate.md e validados por tests/test_balance.gd.
## Nenhum sistema aprovado muda: 5 pontos/nivel, cap 100, 7 atributos com
## rendimento decrescente, conjunto 2/4/6, aprimoramento protegido.

## Atributo principal (100%) e secundario (contribuicao menor) por classe.
const MAIN_ATTR := {
	"espadachim": "forca", "cavaleiro": "forca",
	"assassino": "destreza", "arqueiro": "destreza",
	"mago_elemental": "inteligencia", "mago_arcano": "inteligencia",
	"invocador": "inteligencia", "clerigo": "espirito",
}
const SECONDARY_ATTR := {
	"espadachim": "destreza", "cavaleiro": "vitalidade",
	"assassino": "agilidade", "arqueiro": "agilidade",
	"mago_elemental": "espirito", "mago_arcano": "espirito",
	"invocador": "espirito", "clerigo": "inteligencia",
}
const ATTR_NAMES := {"forca": "Força", "vitalidade": "Vitalidade",
	"agilidade": "Agilidade", "inteligencia": "Inteligência",
	"destreza": "Destreza", "espirito": "Espírito", "sorte": "Sorte"}
## Multiplicadores do combo de 3 golpes (Doc 03, ja existiam).
const COMBO_MULTS := [1.0, 1.1, 1.45]
const VARIANCE_MIN := 0.9
const VARIANCE_MAX := 1.1
const CRIT_CAP := 0.50

static func is_magic_class(class_id: String) -> bool:
	return class_id in ["mago_elemental", "mago_arcano", "invocador", "clerigo"]

static func damage_type(class_id: String) -> String:
	return "magico" if is_magic_class(class_id) else "fisico"

static func main_attr(class_id: String) -> String:
	return str(MAIN_ATTR.get(class_id, "forca"))

## Poder de ataque (antes de combo/habilidade/critico/defesa do alvo).
## Retorna o detalhamento completo para a tela de status mostrar de onde
## vem cada parte: classe + equipamentos (arma/raridade/aprimoramento/
## conjunto ja somados em equip_dano) + atributo principal/secundario
## com rendimento decrescente + contribuicao direta do nivel.
static func attack_breakdown(class_id: String, class_base: float,
		attrs: Dictionary, level: int, equip_dano: float) -> Dictionary:
	var magic := is_magic_class(class_id)
	var main_key := main_attr(class_id)
	var sec_key := str(SECONDARY_ATTR.get(class_id, "destreza"))
	var from_class := class_base * 0.30
	# Equipamentos acompanham um pouco o nivel (dominio da arma); itens de
	# andares futuros terao valores base maiores (Doc 05 pendente).
	var from_equip := equip_dano * 0.40 * (1.0 + float(level - 1) * 0.015)
	var from_main := Progression.effective(float(attrs.get(main_key, 0))) \
		* (0.46 if magic else 0.55)
	var from_sec := Progression.effective(float(attrs.get(sec_key, 0))) * 0.16
	var from_level := float(level - 1) * 1.6
	var total := from_class + from_equip + from_main + from_sec + from_level
	return {"total": total, "classe": from_class, "equipamentos": from_equip,
		"principal": from_main, "secundario": from_sec, "nivel": from_level,
		"atributo_principal": main_key, "atributo_secundario": sec_key,
		"tipo": damage_type(class_id),
		"minimo": total * VARIANCE_MIN, "maximo": total * VARIANCE_MAX}

static func crit_chance(attrs: Dictionary, equip_crit := 0.0) -> float:
	# Destreza e Sorte (rendimento decrescente) + critico de equipamentos.
	return clampf(0.05
		+ Progression.effective(float(attrs.get("destreza", 0))) * 0.0030
		+ Progression.effective(float(attrs.get("sorte", 0))) * 0.0022
		+ equip_crit, 0.0, CRIT_CAP)

static func crit_multiplier(attrs: Dictionary) -> float:
	return clampf(1.6 + Progression.effective(float(attrs.get("sorte", 0))) * 0.004,
		1.6, 2.2)

## Defesas do personagem (pontos). Fisica: equipamentos + Vitalidade +
## Agilidade + nivel. Magica: equipamentos (70%) + Espirito +
## Inteligencia + nivel.
static func player_defenses(attrs: Dictionary, level: int,
		equip_defesa: float) -> Dictionary:
	var fis := equip_defesa \
		+ Progression.effective(float(attrs.get("vitalidade", 0))) * 0.35 \
		+ Progression.effective(float(attrs.get("agilidade", 0))) * 0.20 \
		+ float(level - 1) * 1.1
	var mag := equip_defesa * 0.7 \
		+ Progression.effective(float(attrs.get("espirito", 0))) * 0.5 \
		+ Progression.effective(float(attrs.get("inteligencia", 0))) * 0.15 \
		+ float(level - 1) * 1.1
	return {"fisica": fis, "magica": mag,
		"reducao_fisica": defense_reduction(fis, level),
		"reducao_magica": defense_reduction(mag, level)}

## Reducao percentual com rendimento decrescente: nunca chega a 100%,
## cada ponto de defesa vale menos que o anterior, e a constante cresce
## com o nivel do defensor (defesa antiga perde valor em niveis altos).
static func defense_reduction(defense: float, defender_level: int) -> float:
	var d := maxf(defense, 0.0)
	return d / (d + 70.0 + float(defender_level) * 4.0)

## Resolve um golpe: poder x combo/habilidade x variacao x critico,
## reduzido pela defesa (fisica ou magica) do alvo, com piso minimo.
static func resolve_damage(attack_power: float, multiplier: float,
		crit: bool, crit_mult: float, variance: float,
		target_defense: float, target_level: int) -> Dictionary:
	var reduction := defense_reduction(target_defense, target_level)
	var raw := attack_power * multiplier * variance * (crit_mult if crit else 1.0)
	var final := maxf(1.0, raw * (1.0 - reduction))
	return {"dano": final, "critico": crit, "reducao": reduction,
		"bruto": raw}

## Dano medio esperado de um golpe basico (combo medio + critico medio),
## usado na simulacao de balanceamento e nas previas.
static func expected_hit(attack_power: float, crit: float, crit_mult: float,
		target_defense: float, target_level: int) -> float:
	var combo_avg := (COMBO_MULTS[0] + COMBO_MULTS[1] + COMBO_MULTS[2]) / 3.0
	var crit_avg := 1.0 + crit * (crit_mult - 1.0)
	return maxf(1.0, attack_power * combo_avg * crit_avg
		* (1.0 - defense_reduction(target_defense, target_level)))

## Cura da habilidade do Clerigo: percentual do HP maximo + Espirito.
static func heal_amount(max_hp_value: float, attrs: Dictionary) -> float:
	return max_hp_value * 0.28 \
		+ Progression.effective(float(attrs.get("espirito", 0))) * 1.1

## Nivel efetivo do inimigo: nivel da zona + ajuste adaptativo parcial
## (30% da diferenca para o nivel do jogador, com teto por criatura).
## A identidade nao muda: slime continua slime (fraco), Guardiao continua
## elite; voltar forte ao Andar 1 fica mais facil, nao impossivel nem
## trivial de imediato.
static func adaptive_level(zone_level: int, player_level: int,
		adaptive_cap: int) -> int:
	var bonus := int(floor(float(maxi(0, player_level - zone_level)) * 0.3))
	return zone_level + mini(bonus, maxi(0, adaptive_cap))

## Estatisticas do inimigo escaladas pelo nivel (base = nivel 1).
## HP cresce mais que o dano; defesas e XP/moedas acompanham.
static func enemy_stats(data: Dictionary, level: int) -> Dictionary:
	var l := float(maxi(1, level) - 1)
	var hp := float(data.get("hp", 10)) * (1.0 + l * 0.24 + l * l * 0.0006)
	var dano := float(data.get("dano", 1)) * (1.0 + l * 0.095 + l * l * 0.0002)
	var def_fis := float(data.get("def_fis", 0)) * (1.0 + l * 0.10)
	var def_mag := float(data.get("def_mag", 0)) * (1.0 + l * 0.10)
	var xp := int(round(float(data.get("xp", 1)) * (1.0 + l * 0.65)))
	var coins: Array = data.get("moedas", [1, 2])
	var coin_mult := 1.0 + l * 0.35
	return {"nivel": maxi(1, level), "hp": hp, "dano": dano,
		"def_fis": def_fis, "def_mag": def_mag, "xp": xp,
		"moedas_min": int(round(float(coins[0]) * coin_mult)),
		"moedas_max": int(round(float(coins[1]) * coin_mult))}
