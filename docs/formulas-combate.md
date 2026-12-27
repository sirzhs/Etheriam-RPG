# ETHERIA — Fórmulas de combate (v0.4.1)

Pedido do Leon (22/12/2026): **o dano escala com o nível do personagem e
com os atributos ajustados/requisitos**. Todos os valores abaixo são
**provisórios de protótipo** (as fórmulas finais ainda pendem de decisão
dele); nenhum sistema aprovado mudou (5 pontos de atributo por nível,
nível máximo 100, 7 atributos com rendimento decrescente, conjunto
2/4/6, aprimoramento +1..+20 protegido, morte só com Exaustão).

Código: `scripts/combat/combat_formulas.gd` (dano/defesa/crítico/
inimigos), `scripts/progression/progression.gd` (XP e HP/MP/Vigor),
`scripts/items/item_system.gd` (requisito de nível dos equipamentos).
Validação: `tests/test_balance.gd`.

## Atributo principal de cada classe

| Classe | Principal (100%) | Secundário (menor) | Tipo de dano |
|---|---|---|---|
| Espadachim | Força | Destreza | físico |
| Cavaleiro | Força | Vitalidade | físico |
| Assassino | Destreza | Agilidade | físico |
| Arqueiro | Destreza | Agilidade | físico |
| Mago Elemental | Inteligência | Espírito | mágico |
| Mago Arcano | Inteligência | Espírito | mágico |
| Invocador | Inteligência | Espírito | mágico |
| Clérigo | Espírito | Inteligência | mágico (sagrado) |

Rendimento decrescente (já existia): `efetivo(pontos) = pontos^0,85 × 2,2`.
Dobrar os pontos rende menos que o dobro.

## Poder de ataque (antes de combo/habilidade/crítico/defesa)

```
poder = ataque_base_da_classe × 0,30
      + dano_dos_equipamentos × 0,40 × (1 + (nível−1) × 0,015)
      + efetivo(atributo_principal) × 0,55   (0,46 se mágico)
      + efetivo(atributo_secundário) × 0,16
      + (nível−1) × 1,6
```

- `dano_dos_equipamentos` já soma arma + peças + bônus de conjunto,
  com **raridade** (×1,0/1,25/1,6/2,1/2,8), **aprimoramento**
  (+8% por nível, até +20) e atributos aleatórios (Doc 05).
- **Requisito de nível do equipamento** (novo): comum 1, incomum 3,
  raro 6, épico 10, lendário 15, +1 a cada 2 aprimoramentos. Abaixo do
  requisito o item continua equipável, mas rende
  `55% + 45% × nível/requisito` (nunca zero). A tela do item avisa.
- Faixa mostrada na pausa/equipamentos: `poder × 0,9` até `poder × 1,1`.
- Exaustão (morte recente): poder × 0,8, como antes.

## Golpe final

```
dano = poder × multiplicador × variação(0,9–1,1) × crítico
       × (1 − redução_da_defesa_do_alvo),  mínimo 1
multiplicador = combo 1,0 / 1,1 / 1,45  ou  multiplicador da habilidade
chance de crítico = 5% + efetivo(Destreza)×0,30% + efetivo(Sorte)×0,22%
                    + crítico_dos_equipamentos      (teto 50%)
multiplicador do crítico = 1,6 + efetivo(Sorte)×0,004   (teto ×2,2)
redução = defesa / (defesa + 70 + nível_do_defensor×4)
```

A redução tem rendimento decrescente e nunca chega a 100%; a constante
cresce com o nível do defensor, então defesa antiga perde valor.

**Defesa física × mágica** (vale para jogador e inimigos): dano físico
usa a defesa física do alvo; dano mágico/sagrado usa a defesa mágica.
Ex.: o Guardião de pedra tem defesa física alta e mágica menor — mago
bate mais forte nele; o slime é frágil nos dois.

Defesas do personagem (pontos):

```
física = defesa_equipamentos + efetivo(Vitalidade)×0,35
       + efetivo(Agilidade)×0,20 + (nível−1)×1,1
mágica = defesa_equipamentos×0,7 + efetivo(Espírito)×0,5
       + efetivo(Inteligência)×0,15 + (nível−1)×1,1
```

## HP / MP / Vigor máximos (sem equipamentos; equipamentos somam)

```
HP    = 90 + efetivo(Vitalidade)×7 + (nível−1)×9
MP    = 45 + 85×ln(1 + Espírito/8) + (nível−1)×3
Vigor = 80 + efetivo(Agilidade)×3,5 + (nível−1)×0,6
Cura do Clérigo = 28% do HP máximo + efetivo(Espírito)×1,1
```

## Inimigos: escala por nível e zona

Valores-base (nível 1) em `data/enemies.json`; com `L = nível−1`:

```
HP     = base × (1 + L×0,24 + L²×0,0006)
dano   = base × (1 + L×0,095 + L²×0,0002)
defesas= base × (1 + L×0,10)
XP     = base × (1 + L×0,65)     moedas = base × (1 + L×0,35)
```

| Criatura | HP | Dano | Def. fís/mág | XP | Identidade |
|---|---|---|---|---|---|
| Slime do Vale | 60 | 7 | 4 / 2 | 18 | fraco, p/ começar |
| Lobo Cinzento | 95 | 12 | 8 / 5 | 30 | rápido, morde mais |
| Guardião do Vale (Elite) | 300 | 16 | 26 / 16 | 160 | chefe do portal |

**Zonas do Andar 1**: slimes Nv. 1 perto da vila, 2–3 longe; lobos
Nv. 3–5; Guardião Nv. 8. Personagem novo enfrenta a vila com justiça.

**Ajuste adaptativo parcial** (sem apagar a identidade): o nível
efetivo é `zona + min(teto, ⌊(nível_do_jogador − zona)×0,3⌋)`, com teto
+9 (slime, máx. 12), +13 (lobo, máx. 18), +17 (Guardião, máx. 25).
Recalculado ao entrar no jogo e a cada renascimento do inimigo, nunca
no meio da luta. Voltar forte ao Andar 1 fica mais fácil — recompensa
merecida — mas o Guardião continua exigindo luta por muito tempo.
Nome + nível aparecem acima de cada inimigo.

## Exemplos (equipamentos iniciais, foco no atributo principal)

| Personagem | Nv. 1 | Nv. 10 |
|---|---|---|
| Espadachim (Força 8 → 53) | dano 16–20, HP 222, crítico 9% | dano 55–68, HP 303 |
| Mago Elemental (Inteligência 11 → 56) | dano 19–23, HP 211, MP 131 | dano 54–66, HP 292, MP 158 |
| Arqueiro (Destreza 10 → 55) | dano 17–21, crítico 13% | dano 56–69, crítico 28% |

Slime Nv. 1 (HP 60) cai em ~3 golpes de um personagem novo; o lobo
Nv. 3 (HP 141) em ~6–7; o Guardião Nv. 8 (HP 813) pede ~15 golpes de
um Nv. 8 com habilidade/esquiva/poção — luta de elite, não parede.

## Simulação de balanceamento (`tests/test_balance.gd`)

Pressupostos: equipamentos iniciais do Vale, só ataque básico (combo e
crítico médios), 1 golpe a cada 0,42 s, inimigo de **nível igual** ao
jogador acertando a cada 1,3 s com o jogador parado (pior caso —
esquiva, poção e habilidade melhoram tudo). "Dano sofrido" é % do HP
máximo até matar. Tabela completa sai no teste; resumo (foco):

| Nv | Classe | Dano | HP | Slime golpes/TTK/sofrido | Lobo | Guardião |
|---|---|---|---|---|---|---|
| 1 | espadachim | 18 | 222 | 2.8 / 1.2s / 2% | 4.6 / 2.0s / 6% | 17.9 / 7.5s / 29% |
| 1 | arqueiro | 19 | 222 | 2.5 / 1.1s / 2% | 4.2 / 1.8s / 5% | 16.3 / 6.9s / 27% |
| 1 | mago_elemental | 21 | 211 | 2.3 / 1.0s / 2% | 3.8 / 1.6s / 5% | 13.8 / 5.8s / 24% |
| 5 | espadachim | 38 | 258 | 2.6 / 1.1s / 2% | 4.4 / 1.8s / 7% | 17.3 / 7.3s / 34% |
| 10 | espadachim | 61 | 303 | 2.7 / 1.1s / 3% | 4.5 / 1.9s / 8% | 18.1 / 7.6s / 42% |
| 10 | mago_elemental | 60 | 292 | 2.7 / 1.1s / 3% | 4.4 / 1.9s / 8% | 16.5 / 6.9s / 40% |
| 20 | espadachim | 105 | 393 | 2.8 / 1.2s / 3% | 4.8 / 2.0s / 10% | 19.8 / 8.3s / 55% |
| 50 | espadachim | 227 | 663 | 3.3 / 1.4s / 5% | 5.6 / 2.3s / 15% | 23.5 / 9.9s / 86% |
| 100 | espadachim | 417 | 1113 | 3.9 / 1.6s / 7% | 6.6 / 2.8s / 22% | 28.3 / 11.9s / 125% |
| 100 | arqueiro | 417 | 1113 | 3.1 / 1.3s / 6% | 5.3 / 2.2s / 18% | 22.7 / 9.5s / 100% |
| 100 | mago_elemental | 383 | 1102 | 4.0 / 1.7s / 8% | 6.8 / 2.8s / 23% | 26.3 / 11.0s / 117% |
| 100 | espadachim equilibrado | 239 | 1660 | 4.8 / 2.0s / 6% | 8.3 / 3.5s / 17% | 35.4 / 14.9s / 98% |

Verificações automáticas do teste: nenhum inimigo de nível igual cai
em 1 golpe; TTK e dano sofrido dentro das faixas; dano cresce
monotonicamente; paridade mago/arqueiro/corpo a corpo dentro de ±40%
de DPS médio; foco no atributo principal rende +15% a +120% sobre o
equilibrado (que compensa com HP/defesa/crítico); defesa nunca reduz
100%; piso de dano 1; tetos do ajuste adaptativo; requisito de nível
reduz sem bloquear.

## O que o jogador vê

- Pausa/personagem: faixa de dano mín–máx, crítico % e ×, redução de
  defesa física/mágica %, HP/MP/Vigor e de onde o dano vem; cada
  atributo mostra a prévia de +1 ponto (ex.: "Força: 53 → dano +0,8").
- Equipamentos: dano final, crítico e reduções junto dos totais.
- Subida de nível: painel com ganhos (HP/MP/Vigor, faixa de dano
  antes/depois, defesa) + toast.
- Combate: números de dano já com a fórmula (crítico maior e laranja,
  com "CRÍTICO"), nome + nível sobre cada inimigo.
