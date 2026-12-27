class_name Progression
extends RefCounted
## Regras de progressao aprovadas (Doc 03): nivel maximo 100, +5 pontos de
## atributo por nivel a partir do nivel 2 (495 no total), dominio de classe
## 1..50, 7 atributos com rendimento decrescente.
## FORMULAS DE XP/derivados: PROVISORIAS de prototipo (pendentes de
## definicao), documentadas em docs/formulas-combate.md (v0.4.1).
## Dano/defesa/critico/inimigos: scripts/combat/combat_formulas.gd.

const LEVEL_CAP := 100
const POINTS_PER_LEVEL := 5
const MASTERY_CAP := 50
const ATTRIBUTES := ["forca", "vitalidade", "agilidade", "inteligencia", "destreza", "espirito", "sorte"]

static func xp_for_next_level(level: int) -> int:
	if level >= LEVEL_CAP:
		return 0
	return int(round(60.0 * pow(float(level), 1.45)))  # PROVISORIO

static func total_attribute_points(level: int) -> int:
	return maxi(0, (mini(level, LEVEL_CAP) - 1) * POINTS_PER_LEVEL)

## Rendimento decrescente aprovado: cada ponto vale menos que o anterior.
static func effective(points: float) -> float:
	return pow(maxf(points, 0.0), 0.85) * 2.2  # PROVISORIO

## HP maximo (sem equipamentos): base + Vitalidade (rendimento
## decrescente) + crescimento direto por nivel.
static func max_hp(attrs: Dictionary, level: int) -> float:
	return 90.0 + effective(float(attrs.get("vitalidade", 0))) * 7.0 \
		+ float(level - 1) * 9.0

## MP maximo (sem equipamentos): base + Espirito em curva logaritmica
## (evita MP absurdo de Clerigo focado em Espirito) + nivel.
static func max_mp(attrs: Dictionary, level: int) -> float:
	return 45.0 + 85.0 * log(1.0 + float(attrs.get("espirito", 0)) / 8.0) \
		+ float(level - 1) * 3.0

## Vigor maximo (sem equipamentos): base + Agilidade + nivel.
static func max_vigor(attrs: Dictionary, level: int = 1) -> float:
	return 80.0 + effective(float(attrs.get("agilidade", 0))) * 3.5 \
		+ float(level - 1) * 0.6

## Aplica XP; retorna quantos niveis subiu. state: {level, xp, unspent}
static func gain_xp(state: Dictionary, amount: int) -> int:
	var gained := 0
	state["xp"] = int(state.get("xp", 0)) + amount
	while int(state["level"]) < LEVEL_CAP and int(state["xp"]) >= xp_for_next_level(int(state["level"])):
		state["xp"] = int(state["xp"]) - xp_for_next_level(int(state["level"]))
		state["level"] = int(state["level"]) + 1
		state["unspent"] = int(state.get("unspent", 0)) + POINTS_PER_LEVEL
		gained += 1
	if int(state["level"]) >= LEVEL_CAP:
		state["xp"] = 0
	return gained
