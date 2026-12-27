# ETHERIA — Raças

Documento complementar de raças recebido em 22/12/2026.
**Catálogo completo aprovado por Leon em 22/12/2026: 8 raças.**

## Regras gerais APROVADAS

- Todas as raças começam com os **mesmos atributos**.
- Cada raça tem **habilidades raciais exclusivas**; habilidades especiais são
  desbloqueadas por **missões raciais**.
- A **progressão racial é independente da classe** e persiste ao trocar de
  classe. A raça **não pode ser trocada livremente**.
- Todas as raças disponíveis desde a primeira versão.
- Personalização de aparência racial **não concede vantagens de atributos**.
- **Nenhuma raça é obrigatória ou melhor para qualquer classe** — toda
  combinação raça × classe é permitida (ex.: Anão Mago Elemental, Elfo
  Cavaleiro, Draconiano Clérigo, Humano Invocador). As diferenças raciais dão
  estilos e possibilidades diferentes, não ranking de poder.
- Cada raça tem sua linha de progressão: missões de origem, desafios raciais,
  habilidades especiais, conhecimento ancestral, segredos da raça e despertar.

## Catálogo aprovado — 8 raças

1. **Humanos** — civilizações humanas pelos andares; adaptabilidade,
   versatilidade, aprendizado; aparência diversificada. Habilidades:
   Espírito Adaptável, Determinação Humana, Potencial Inexplorado (evolui por
   missão especial).
2. **Elfos** — povos antigos das florestas e da magia natural; natureza,
   percepção, energia mágica; orelhas pontudas, porte elegante. Habilidades:
   Percepção Élfica, Sintonia Natural, Herança Ancestral (missão racial).
3. **Anões** — civilizações subterrâneas, fortalezas, montanhas antigas;
   resistência, artesanato, domínio dos materiais; porte característico,
   barbas/ornamentos. Habilidades: Resistência Ancestral, Olho do Minerador,
   Forja Ancestral.
4. **Draconianos** — descendentes de antigos seres dracônicos; herança
   dracônica, afinidade elemental; chifres, escamas, olhos especiais, possível
   cauda conforme a linhagem. Habilidades: Sangue Dracônico, Afinidade
   Elemental, Despertar Dracônico (transformação/poder por missão).
5. **Ferais** — povos bestiais das florestas e savanas; instinto, sentidos
   aguçados, vínculo com a natureza selvagem; orelhas e cauda animais, traços
   felinos/caninos variados por linhagem. Habilidades: Instinto Selvagem,
   Faro do Caçador, Fúria Primal (despertar via missão racial).
6. **Etéreos** — seres espirituais ligados ao fluxo de mana da torre;
   espiritualidade, ressonância mágica, equilíbrio; tons translúcidos,
   marcas luminosas pelo corpo, cabelos etéreos. Habilidades: Corpo Etéreo,
   Ressonância Espiritual, Transcendência (via missão racial).
7. **Umbranos** — povos das sombras ligados ao Pântano das Sombras e ao
   Domínio Abissal; furtividade, resiliência nas trevas, segredos antigos;
   tons escuros de pele/cabelo, olhos luminosos. Habilidades: Véu Sombrio,
   Passo nas Trevas, Coração Abissal (via missão racial).
8. **Celestiais** — linhagem alada ligada ao Arquipélago Celeste e ao Trono
   Celestial; luz, liberdade, guardiões do céu; asas, halo de luz, tons
   claros/dourados. Habilidades: Asas da Aurora, Bênção Celeste, Ascensão
   (via missão racial).

## Implementado

- v0.1: criação de personagem nome + raça (4 iniciais) + classe (8), qualquer
  combinação; atributos iniciais iguais; visual primitivo diferenciado;
  `data/races.json`; save com `raca` e `progressao_racial`.
- v0.1.1: catálogo completo com as **8 raças aprovadas** na criação de
  personagem (8 raças × 8 classes), dados atualizados com status aprovado e
  visual primitivo das novas raças: feral com orelhas/cauda animais; etéreo
  translúcido com marcas luminosas e orbes; umbrano com capuz/manto escuros
  e olhos luminosos; celestial com asas em camadas e halo de luz.
  (Imagens de referência de outros jogos serviram só de inspiração — nenhum
  asset copiado. Primitivas apenas.)

## Implementado na v0.9.0

- Gameplay das 3 habilidades de cada raça (nomes aprovados acima, na
  ordem passiva → ativa → despertar): passiva sempre ativa, ativa em
  botão próprio do HUD com ícone/recarga (fora dos 6 espaços) e
  despertar desbloqueado pela cadeia de missão racial
  (falar com NPC da origem → caçar/coletar → Prova do Despertar).
- Progressão racial independente da classe (nível/XP), preservada ao
  trocar de classe; painel racial com habilidades, progressão, estado
  da missão e despertar bloqueado/liberado; rastreador do HUD mostra a
  missão racial. Dados/valores provisórios em `data/racial.json`,
  sistema em `scripts/racial/racial_system.gd`, teste
  `tests/test_racial.gd`. Atributos iniciais iguais e toda combinação
  raça × classe preservados.
- Celestiais: Ascensão dá asas temporárias e **planar** (queda lenta);
  voo completo segue pendente.

## Falta (próximas etapas)

Personalização de aparência racial, voo jogável completo dos
Celestiais e aprofundar a linha de progressão (conhecimento ancestral,
segredos da raça) além do despertar.
