# ETHERIA — Protótipo v0.17.0 — Torre completa 10/10 👑

RPG de ação e aventura em fantasia anime 3D, feito em **Godot 4** para
**Android** (offline, arquitetura preparada para multiplayer futuro).
Documento-mestre v1.0 de 22/12/2026: Documentos 01–04 aprovados;
Documento 05 (equipamentos) em desenvolvimento — ver
`docs/decisoes-e-pendencias.md`.

## O que a v0.13.0 inclui (jogável) — Andar 6: Terras de Ignis + montarias

- **Andar 6 — Terras de Ignis**: cidade de obsidiana (casas de telhado
  vermelho, praça, forja do Torin, banca da Mila, estábulo do Orun),
  rio de lava cruzando o mapa com **3 pontes de basalto**, campos de
  cinzas, grande forja com fornalha monumental, ninho do dragão com
  ovos quentes, agulhas de obsidiana com cristais de brasa e arena do
  Guardião — caminhos de basalto, placas, cercas e lampiões, brasas
  no ar e limites naturais de agulhas/colinas/árvores carbonizadas.
  Só o andar atual simula/desenha.
- **Lava leve**: rio e poças marcadas (🔥, anel de aviso) aplicam dano
  periódico pequeno com aviso na tela e ícone no HUD; as pontes são
  faixas seguras e a lava sozinha não mata — é aviso, não punição.
- **Montarias** (transporte aprovado): a missão principal "Selas de
  Ignis" concede **Cavalo** 🐴 e **Lobo Gigante** 🐺 (seleção no menu
  de pausa). Botão **Montar/Descer** no HUD (ou tecla M), invocação
  com cast de 0,8s e recarga de 3s, **+60% de velocidade**, galope
  animado com o jogador sentado, funciona em todos os andares e
  desmonta automaticamente em combate/ataque/habilidade/esquiva/
  interação/portal/viagem — sem vantagem de combate. Posse e seleção
  ficam no save.
- **Portal Andar 5 ↔ 6**: o portal da arena da Guardiã do Pântano
  abre ao concluir a missão dela; a volta é sempre livre. O portal do
  **Andar 7** já existe na arena do Guardião de Ignis, selado (gancho).
- **Inimigos novos (Nv. 31–35)**: **Salamandra de Lava** (cospe fogo
  e deixa poça de lava), **Golem de Obsidiana** (golpe pesado lento
  telegrafado) e **Harpia de Cinzas** (voa e mergulha), com drops/
  materiais e equipamentos de Ignis (manto, amuleto, elmo).
  **Guardião de Ignis (Elite Nv. 35)**: dragão de lava com **3 fases**
  (65%/30%), golpe no chão, **sopro de fogo** e **poças de lava
  telegrafadas**, respawn 270s.
- **NPCs**: Vera, Guia das Brasas (missões/viagem), Torin, Ferreiro
  de Ignis (aprimorar), Mila, a Mercadora (loja) e Orun, Domador de
  Montarias, com diálogos e ações.
- **Missões**: 4 principais (chegada → salamandras → selas/montarias
  → Guardião) + 2 secundárias (obsidiana para Torin, ninho do
  dragão). Minimapa/viagem rápida próprios (7 pontos, rio de lava e
  pontes no minimapa), save guarda andar/posição/missões/montarias e
  migra saves antigos.
- **Coleta e baús**: obsidiana, cristais de brasa, ervas de cinza e
  árvores carbonizadas, 4 baús e **5 receitas novas** (manto/amuleto/
  elmo, chá de cinzas, elixir). Drops adaptados à classe e Destino
  da Caçada intactos.
- **Clima de Ignis**: brasas no ar subindo e chuva de cinzas
  alternando pelo relógio real, fog quente do andar, emissor modesto.
- Teste em `tests/test_floor6.gd` (inclui montarias); capturas em
  `../screenshots/etheria_v13_*.png`. Valores provisórios.

## O que resta depois da v0.13.0

Andares 7–10 da torre (o portal do Andar 7 já está no jogo, selado),
calendário/estações/festivais/eventos completos, interior da Caverna
de Cristal, voo celestial completo, layout de HUD personalizável,
encantamentos avançados e categorias de equipamento consolidadas
(Doc 05), multiplayer e balanceamento final.

## O que a v0.12.0 incluía (jogável) — Andar 5: Pântano das Sombras

- **Andar 5 — Pântano das Sombras**: vila em palafitas sobre água
  negra (casas com escadinhas, forja, banca, fogueira), bosque de
  cogumelos luminosos, lago negro com lótus e troncos, cabana da
  bruxa com caldeirão verde, templo afundado com estátuas de sapo,
  poços de veneno borbulhantes e arena da Guardiã — passarelas e
  pontes arqueadas ligando as zonas, placas, cercas e lampiões,
  neblina baixa, vaga-lumes/esporos e limites naturais de árvores
  mortas/colinas/cogumelos gigantes. Só o andar atual simula/desenha.
- **Veneno leve**: poças verdes marcadas (☠, anel de aviso) aplicam
  DoT curto com aviso na tela e ícone no HUD; sair encerra em poucos
  segundos e o **antídoto** (loja/receita da Vó Ciça) cura na hora.
  O veneno sozinho não mata — é aviso, não punição.
- **Portal Andar 4 ↔ 5**: o portal da arena de Sahr abre ao concluir
  a missão do Guardião de Sahr; a volta é sempre livre. O portal do
  **Andar 6** já existe na arena da Guardiã, selado com gancho.
- **Inimigos novos (Nv. 26–30)**: **Sapo Venenoso** (salta e cospe
  veneno), **Espectro do Pântano** (teleporta e lança magia) e
  **Crocodilo Sombrio** (emboscada: emerge da água negra mordendo),
  com drops/materiais e equipamentos do Pântano (manto, amuleto,
  elmo). **Guardiã do Pântano (Elite Nv. 30)**: bruxa-rainha sapo
  com coroa e cajado de lótus, **3 fases** (65%/30%), golpe no chão,
  **cone tóxico** e **poças de veneno telegrafadas**, respawn 240s.
- **NPCs**: Lira, Guia das Palafitas (missões/viagem), Bento,
  Ferreiro do Brejo (aprimorar), Nina, a Mercadora (loja) e Vó Ciça,
  a Bruxa do Brejo (loja/antídotos), com diálogos e ações.
- **Missões**: 4 principais (chegada → sapos → lótus e cogumelos →
  Guardiã) + 2 secundárias (explorar o templo, couro para Bento).
  Minimapa/viagem rápida próprios (7 pontos), save guarda
  andar/posição/missões e migra saves antigos.
- **Coleta e baús**: cogumelos luminosos, ervas do pântano, lótus
  negra e árvores do brejo, 4 baús e **6 receitas novas** (manto/
  amuleto/elmo, antídoto, chá do brejo, elixir). Drops adaptados à
  classe e Destino da Caçada intactos.
- **Clima do brejo**: neblina densa (fog esverdeado do andar) e chuva
  fina do brejo alternando pelo relógio real, emissor modesto.
- Teste em `tests/test_floor5.gd`; capturas em
  `../screenshots/etheria_v12_*.png`. Valores provisórios.

## O que a v0.11.0 incluía (jogável) — Andar 4: Deserto de Sahr

- **Andar 4 — Deserto de Sahr**: vila-oásis com lago turquesa,
  palmeiras, casas de cúpula, forja e banca; dunas, palmeiral,
  ruínas da pirâmide escalonada com obeliscos, cânion de arenito com
  arco natural, lago de miragem tremulante e arena da esfinge —
  zonas organizadas com caminhos, placas, cercas e lampiões, limites
  naturais de dunas/mesas. Só o andar atual é desenhado/simulado.
- **Portal Andar 3 ↔ 4**: o portal ao norte do Pico do Guardião abre
  ao concluir a missão do Guardião de Drakmor (trava avisada na placa
  e na tela); a volta de Sahr para Drakmor é sempre livre. O portal
  do **Andar 5** já existe na arena, selado com o gancho do
  "despertar antigo" para a próxima etapa.
- **Inimigos novos (Nv. 21–25)** com comportamentos próprios:
  **Escorpião de Areia** (circula antes de picar, picada rápida),
  **Múmia Guardiã** (maldição de areia mágica à distância) e
  **Verme das Dunas** (mergulha, desliza rápido sob a areia e emerge
  com dano em área), com drops/materiais próprios e equipamentos de
  Sahr (manto, amuleto, elmo). **Guardião de Sahr (Elite Nv. 25)**:
  esfinge de areia com nemes listrado e asas douradas, **3 fases**
  (65%/30%), golpe no chão e **tempestade de areia em cone
  telegrafados**, respawn de 210s.
- **NPCs do oásis**: Amira, Guia do Oásis (missões/viagem), Karim,
  Ferreiro de Sahr (aprimorar) e Yasmin, a Mercadora (loja), com
  diálogos e ações como nos andares anteriores.
- **Missões**: 4 principais (chegada → escorpiões nas dunas →
  cristais e frutas de cacto → Guardião de Sahr) + 2 secundárias
  (explorar o lago de miragem, bandagens para Karim), no
  diário/rastreador com recompensas. Minimapa e viagem rápida
  próprios do andar (7 pontos descobrindo explorando); save guarda
  andar/posição/missões e migra saves antigos.
- **Coleta e baús de Sahr**: cactos (fruta/água), cristais do
  deserto, ervas do deserto e palmeiras (profissões rendem mais e
  dão XP), 4 baús do tesouro e **5 receitas novas** com materiais de
  Sahr (manto/amuleto/elmo, suco do oásis, elixir). Drops adaptados
  à classe e Destino da Caçada intactos.
- **Clima do deserto**: calor tremulante com motas douradas subindo
  e tempestades de areia leves soprando (um emissor modesto segue o
  jogador; estado determinístico pelo relógio real), além das ondas
  de calor e do brilho da miragem no mundo.
- Teste em `tests/test_floor4.gd`; capturas em
  `../screenshots/etheria_v11_*.png`. Valores provisórios de protótipo.

## O que a v0.10.0 incluía (jogável) — Andares 1–3 completos

- **Andar 3 — Montanhas de Drakmor**: picos nevados, acampamento de
  mineração (cabanas, forja, banca, fogueira), mina com vagonete, rio
  gelado com ponte, abismo com ponte, entrada da Caverna de Cristal,
  Ruínas do Dragão com estátua e Pico do Guardião — zonas organizadas
  com caminhos, placas, cercas e lampiões, limites naturais de picos.
  Só o andar atual é desenhado/simulado (desempenho no celular).
- **Portal Andar 2 ↔ 3**: o portal ao norte da Clareira do Guardião
  abre ao concluir a missão do Guardião da Floresta (trava avisada na
  placa e na tela); a volta de Drakmor para a Floresta é sempre livre,
  como a do Andar 2 para o Vale.
- **Inimigos novos (Nv. 15–20)**: Lobo das Neves, Golem de Gelo e
  Wyvern Jovem, com drops/materiais próprios (pele das neves, cristal
  de gelo, escama de wyvern...) e equipamentos de Drakmor (manto,
  amuleto, elmo). **Guardião de Drakmor (Elite Nv. 20)**: dragão com
  asas/chifres/coroa de cristais, **3 fases** (65%/30%), golpe no chão
  e **sopro gelado em cone telegrafados**, respawn de 180s.
- **NPCs do acampamento**: Dalia, Capitã da Mina (missões/viagem),
  Borin, Ferreiro de Drakmor (aprimorar) e Sanna, a Mercadora (loja),
  com diálogos e ações como nos andares anteriores.
- **Missões**: 4 principais (chegada → lobos nas encostas → cristais e
  minério → Guardião de Drakmor) + 2 secundárias (explorar a caverna,
  escamas para Borin), no diário/rastreador com recompensas. Minimapa
  e viagem rápida próprios do andar (7 pontos descobrindo explorando);
  save guarda andar/posição/missões e migra saves antigos.
- **Coleta e baús de Drakmor**: veios de minério, cristais, pinheiros
  nevados e flores alpinas (profissões rendem mais), 4 baús do tesouro.
- **Clima e lua (passagem leve)**: chuva ocasional no Vale, esporos
  luminosos na Floresta, neve/vento frio em Drakmor (um emissor modesto
  segue o jogador; estado determinístico pelo relógio real) e **fase da
  lua** no HUD e no mundo (brilho/tamanho do disco e da luz do luar).
  Calendário completo, estações, festivais e eventos seguem pendentes.
- Teste em `tests/test_floor3.gd`; capturas em
  `../screenshots/etheria_v10_*.png`. Valores provisórios de protótipo.

## O que a v0.9.0 incluía (jogável)

- **Habilidades raciais e despertar**: as 8 raças aprovadas ganham
  gameplay completo — **passiva** sempre ativa, **ativa racial** em
  botão próprio do HUD (ícone da raça + recarga, sem usar os 6
  espaços de habilidade) e **despertar** (ultimate) em botão 🌟,
  bloqueado até completar a cadeia de missão racial. Nomes aprovados:
  Humanos Espírito Adaptável/Determinação Humana/Potencial
  Inexplorado; Elfos Percepção Élfica/Sintonia Natural/Herança
  Ancestral; Anões Resistência Ancestral/Olho do Minerador/Forja
  Ancestral; Draconianos Sangue Dracônico/Afinidade
  Elemental/Despertar Dracônico; Ferais Instinto Selvagem/Faro do
  Caçador/Fúria Primal; Etéreos Corpo Etéreo/Ressonância
  Espiritual/Transcendência; Umbranos Véu Sombrio/Passo nas
  Trevas/Coração Abissal; Celestiais Asas da Aurora/Bênção
  Celeste/Ascensão.
- **Efeitos de verdade pelas fórmulas da v0.4.1**: escudo/firmeza
  humana, cura/regeneração élfica e celestial, sopro em cone
  dracônico, marca/avanço feral, fase invulnerável etérea, teleporte
  atrás do alvo umbrano, bônus de coleta/mineração anão integrado às
  profissões, salva ancestral élfica, fúria com roubo de vida,
  explosões em área e asas temporárias no despertar draconiano e na
  Ascensão celestial (**planar** de queda lenta; voo completo segue
  pendente). Custos de MP/Vigor e recargas próprias (ativa 14–22s,
  despertar 75–90s), efeitos visuais por raça.
- **Cadeia de missão racial por raça**: falar com o NPC da origem
  (Mira/Breno/Tomás/Lia) → caçar ou coletar nos andares 1–2 → Prova
  do Despertar (6 criaturas, elite conta por 3), com texto próprio de
  cada raça, recompensas (XP racial, moedas, poção, XP) e o despertar
  como recompensa final. Progresso no rastreador do HUD e no painel
  racial.
- **Progressão racial independente** (nível 1–20/XP pelo uso: abates,
  coleta, ativa, despertar, missões), fora da classe/domínio e
  preservada ao trocar de classe; a passiva escala suavemente com o
  nível racial. **Atributos iniciais iguais e toda combinação
  raça × classe continuam valendo** — raça é estilo, não ranking.
- **Painel racial** (botão 🧬 Raça no HUD, menu de pausa ou tecla U):
  retrato, nível/XP racial, as 3 habilidades com custo/recarga e
  estado bloqueado/liberado, e as 3 etapas da missão. Save antigo
  migra sem perder progresso. Dados em `data/racial.json`, sistema em
  `scripts/racial/racial_system.gd`, teste em `tests/test_racial.gd`.
  Valores numéricos provisórios de protótipo.

## O que a v0.8.0 incluía (jogável)

- **Profissões e fabricação (Doc 05)**: 7 profissões independentes da
  classe — Ferreiro, Comerciante, Alquimista, Cozinheiro, Minerador,
  Lenhador e Artesão. Dá para aprender todas (botão ⚒ Ofícios no HUD,
  menu de pausa ou tecla O), com uma ativa opcional; nível/XP sobem
  pelo uso (coletar, fabricar, negociar, aprimorar).
- **Coleta nos andares 1 e 2**: rochas de minério ⛏, árvores 🌳 e
  arbustos de ervas 🌿 organizados por zona, com prompt de interação
  perto do nó e renascimento por temporizador (45–75s). Profissão
  aprendida rende mais, dá XP e libera material extra (prata, fibras,
  essências). Materiais vão para a mochila.
- **Fabricação garantida**: sempre produz o item, a receita nunca se
  perde; qualidade Simples/Boa/Excelente/Superior/Obra-prima afeta os
  atributos (e força/duração de comidas/elixires). Ferreiro faz armas
  de todas as classes e armaduras; Alquimista, poções/elixires;
  Cozinheiro, comidas com bônus temporários; Artesão, acessórios e
  pedras mágicas. Painel mostra materiais que você tem/precisa.
- **Benefícios**: Comerciante dá desconto na compra e bônus na venda;
  Ferreiro barateia o aprimoramento e aumenta a chance (falha continua
  sem destruir/reduzir o item).
- **Destino da Caçada (básico)**: contador persistido visível no HUD e
  no painel de Ofícios; após 25 abates/fabricações sem recompensa
  rara, a próxima é garantida (equipamento raro ou qualidade
  Superior+) e o contador zera.
- **Pedras mágicas e encaixes**: pedras de fogo/gelo/raio/luz/sombra
  (drop de monstros ou lapidadas pelo Artesão) encaixam nos
  equipamentos (Comum/Incomum 1, Raro 2, Épico/Lendário 3 encaixes),
  dão atributos e dano elemental na arma com brilho da cor do
  elemento; remover devolve a pedra à mochila — nada é destruído.
- Save antigo migra sem perder progresso (profissões, destino,
  qualidade/encaixes ganham padrão). Dados em `data/professions.json`,
  sistema em `scripts/professions/profession_system.gd`, teste em
  `tests/test_professions.gd`.
- Pendente do Doc 05: encantamentos avançados/combinações elementais,
  Destino da Caçada completo, categorias lendário/ancestral/divino
  consolidadas e contagem final de espaços.

## O que a v0.7.0 incluía (jogável)

- **Andar 2 — Floresta de Lúmen**: zonas organizadas (acampamento,
  bosque luminoso, rio, cogumelos, ruínas, clareira), NPC Lia, novos
  inimigos e Guardião da Floresta, missões do andar, baús e viagem
  rápida próprios; portal liga os andares 1 e 2.

## O que a v0.6.0 incluía (jogável)

- **Andar 1 completo — missões**: cadeia principal Mira → slimes →
  lobos → coleta → Ruínas Antigas → Guardião (chefe) → portal, com
  recompensas (XP/moedas/poções/itens), diário de missões e rastreador
  no HUD; 5 secundárias de caça/coleta/entrega aceitáveis no diário.
  Save antigo migra (progresso de slimes/Guardião entra na cadeia).
- **NPCs da vila**: Mira (guia), Breno (ferreiro), Lina (comerciante)
  e Tomás (ancião), com diálogos e ações; **loja** comprar/vender e
  **ferreiro** com aprimoramento +20 protegido (mesma regra do Doc 05).
- **Viagem rápida** entre 7 pontos do Vale descobertos explorando.
- **6 baús do tesouro** escondidos nas zonas (moedas + chance de
  equipamento), abertos uma vez e salvos.
- **Guardião chefe de verdade**: fase 2 abaixo de 50% do HP (mais
  rápido/forte, aviso na tela) e golpe no chão **telegrafado** com
  círculo vermelho — saia dele! Renasce em 90s para novos desafios.

## O que a v0.5.0 incluía (jogável)

- **Habilidades e classes**: 9 habilidades por classe em 3 árvores
  (Ofensiva/Defensiva/Técnica, ativas + passivas), com requisito de
  nível e de domínio, pontos de habilidade por nível e domínio
  (1 a cada 5), **redistribuição gratuita fora de combate** e tela de
  árvores com abas (pausa → ✦ Habilidades). A habilidade que cada
  classe já tinha foi migrada aprendida e no espaço 1.
- **6 espaços do HUD funcionais**: equipar ativas nos espaços, custos
  de MP/Vigor, recarga própria com contador, ícones e efeitos
  (dano avanço/projétil/área pelas fórmulas da v0.4.1, cura, escudo
  absorvente, buffs de dano/defesa/velocidade/regeneração). Teclas
  1–6 no PC; botão Hab. usa o espaço 1.
- **Domínio de classe 1–50 pelo uso** das habilidades.
- **Especialização**: no domínio 10, escolha 1 das 3 da classe —
  passiva + habilidade assinatura equipável. Combinar especializações
  fica para depois. Dados provisórios em `data/skills.json`
  (gerados por `tools/generate_skills.py`), teste em
  `tests/test_skills.gd`.

## O que a v0.4.1 incluía (jogável)

- **Dano escala com nível e atributos** (pedido do Leon): poder de
  ataque = classe + equipamentos (arma/raridade/aprimoramento/conjunto,
  com requisito de nível que reduz a efetividade sem bloquear) +
  atributo principal da classe (Força Espadachim/Cavaleiro, Destreza
  Arqueiro/Assassino, Inteligência magos/Invocador, Espírito Clérigo) e
  secundário com rendimento decrescente + contribuição do nível;
  combo/habilidade, variação, crítico (Destreza/Sorte/equipamentos) e
  defesa física × mágica com rendimento decrescente e piso de dano.
  Fórmulas provisórias documentadas em `docs/formulas-combate.md` e
  validadas por simulação (`tests/test_balance.gd`, níveis
  1/5/10/20/50/100, foco vs equilibrado, slime/lobo/Guardião).
- HP/MP/Vigor/defesas escalam com nível + Vitalidade/Espírito/
  Agilidade + equipamentos. Inimigos escalam por nível/zona (slimes
  Nv. 1–3, lobos 3–5, Guardião elite Nv. 8) com ajuste adaptativo
  parcial com teto por criatura, sem apagar a identidade; nome + nível
  sobre cada inimigo.
- Pausa e equipamentos mostram faixa de dano mín–máx, crítico %/× e
  redução de defesa %; distribuir atributo mostra a prévia do ganho;
  subida de nível abre painel com os ganhos. Números de dano já saem
  da fórmula (crítico destacado).

## O que a v0.4.0 incluía (jogável)

- **Inventário e equipamentos (Doc 05, primeira implementação)**: mochila
  organizada com abas Equipamentos/Materiais/Consumíveis, grade com molduras
  por raridade (Comum/Incomum/Raro/Épico/Lendário), ordenar, capacidade 60,
  moedas, detalhe do item com comparação contra o equipado e botões
  Equipar/Guardar/Usar. Tela de equipamentos com retrato, 14 espaços
  (proposta ainda não consolidada), totais e progresso do conjunto.
- **Conjunto do Vale** com bônus progressivos confirmados 2/4/6 peças,
  aplicados de verdade; equipamentos afetam dano, defesa (reduz dano
  recebido), HP/MP/Vigor máximos e crítico. Brilho da arma muda com a
  raridade/aprimoramento.
- **Drops por criatura**: slime (gelatina/erva/poção/equipamento), lobo
  (presa/pele/fragmento/poção/equipamento), Guardião (fragmentos e
  equipamento raro/épico/lendário), com atributos aleatórios por raridade
  e armas adaptadas à classe priorizadas. Aviso de saque no toast.
- **Aprimoramento +1..+20** no detalhe do item, consumindo materiais e
  moedas, chance diminuindo; falha nunca destrói nem reduz o item
  (proteção completa confirmada). Ferreiro/NPC e profissões ficam para depois.
- **Correção dos magos**: Mago Elemental e Mago Arcano agora soltam magia
  de verdade no ataque básico (projéteis de fogo/gelo/raio ou runas roxas,
  sem custo de MP; habilidade continua custando MP) e começam com cajado
  visível na mão (cristal laranja/roxo) e equipado no inventário, inclusive
  em save antigo migrado. Auditoria das outras classes: arqueiro atira
  flechas com arco inicial, clérigo solta luz sagrada com maça inicial,
  invocador solta espírito com grimório/orbe, classes corpo a corpo com
  armas iniciais visíveis/equipadas.
- Save antigo ganha mochila/equipamentos iniciais sem perder progresso.
  Botão 🎒 Mochila no HUD, botão no menu de pausa e tecla I/B no PC.
- Pendente do Doc 05: encantamentos, pedras/encaixes, fabricação e
  profissões, Destino da Caçada completo, equipamentos
  lendários/ancestrais/divinos consolidados e contagem final de espaços.

## O que a v0.3.1 incluía (jogável)

- **Beleza, organização e mapa maior (v0.3.1)**: direção do Leon —
  bonito e bem organizado, inspiração em MMORPG anime clássico (chibi
  fofo, cores vibrantes, vila viva/festiva), arte 100% original do
  ETHERIA. Céu/luz ricos em todas as fases (amanhecer, dia, pôr do sol,
  noite com estrelas/lua/vagalumes), nuvens fofas, pétalas de cerejeira,
  motas douradas, bandeirinhas, barraca de mercado, fumaça nas chaminés,
  personagens chibi com rostos expressivos, monstros charmosos e efeitos
  de combate com mais suco. UI lapidada (título, criação, HUD, pausa,
  diálogo): hierarquia, sombras suaves, feedback ao tocar e transições.
- **Mapa expandido**: Vale do Despertar de 132×132 m para **216×216 m**
  (~2,7× a área), zonas organizadas ligadas por estradas e placas: vila
  central, campos de cultivo ao sul, bosque das cerejeiras a oeste, rio
  com ponte e prado com moinho a leste, lago sereno a noroeste, ruínas
  antigas a nordeste e colina do portal ao norte. 18 inimigos espalhados
  pelas zonas; minimapa com rio e marcadores de zona.

- **Texturas do mundo (v0.3.0)**: 18 texturas procedurais leves
  (128–512px, sem emendas, ~0,55 MB no total, regeneráveis com
  `tools/generate_textures.py`) aplicadas ao Vale do Despertar — grama,
  caminho de terra, praça de pedra, reboco/vigas/telhas das casas, madeira,
  casca/folhagem das árvores (incl. cerejeiras), pedra/musgo, montanhas,
  rio com água animada e portal com redemoinho de runas. Materiais
  compartilhados via cache e shaders simples compatíveis com o renderer
  Compatibility (OpenGL ES), pensando no desempenho Android.
- **Fidelidade ao design de criação (v0.3.0)**: personagens ecoam os
  retratos aprovados (cabelo/pele/traços por raça — elfo prateado de
  orelhas longas, anão ruivo de barba e diadema dourado, draconiano de
  escamas teal e olhos âmbar, feral laranja, etéreo translúcido, umbrano
  de capuz escuro e olhos violeta, celestial loiro de asas/halo), roupa
  navy com acento da classe e detalhes dourados/teal da paleta do HUD,
  Mira e inimigos (slime gelatinoso, lobo de pelagem, Guardião de pedra
  com runas) no mesmo estilo.
- **Correção de abertura (v0.2.2)**: renderer trocado de Mobile (Vulkan) para
  Compatibility (OpenGL ES), mais confiável em celulares Samsung/Exynos, e
  recurso de ícone temático ausente no APK corrigido na exportação
  (`tools/fix_apk_themed_icon.sh` — rodar após toda exportação).


- Tela de título + criação de personagem: nome, **raça** (catálogo aprovado
  com **8 raças**: Humanos, Elfos, Anões, Draconianos, Ferais, Etéreos,
  Umbranos, Celestiais — ver `docs/racas.md`) e **8 classes** aprovadas, em
  qualquer combinação (64 combinações), com atributos iniciais iguais para
  todas as raças e visual primitivo diferenciado por raça. Asas dos
  Celestiais são apenas visuais nesta versão (voo pendente).
- **Andar 1 — Vale do Despertar** (área de teste): vila inicial com casas,
  poço e lampiões, campos, floresta, rio com ponte, montanhas ao redor e o
  **portal para o Andar 2** guardado por um Elite.
- Personagem em terceira pessoa (primitivas estilizadas, cor e arma da
  classe): andar/correr, pular, **esquiva com i-frames custando Vigor**,
  **combo de 3 golpes por toques**, 1 habilidade por classe
  (avanço/projétil/área/cura), poção de HP.
- **HP/MP/Vigor**, XP e subida de nível com **+5 pontos de atributo por nível**
  (distribuíveis no menu de pausa), moedas e materiais de drop.
- Inimigos com IA simples: **Slime do Vale**, **Lobo Cinzento** e o Elite
  **Guardião do Vale** (derrotá-lo libera o portal narrativamente).
- NPC **Mira, a Guia**, com diálogos.
- Morte sem perda de progresso: renasce na vila com **Exaustão** temporária.
- **Dia do jogo = 24h reais**: sol, céu, lua e lampiões seguem o relógio real
  do aparelho; ao reabrir, o mundo já está no horário certo.
- Salvar/continuar em `user://` (JSON), salvamento automático.
- **HUD v0.2 do design aprovado no Figma** ("ETHERIA — HUD", 22/12/2026):
  paleta navy/teal/dourado, painéis translúcidos, medalhão de retrato com
  nível, barras HP/MP/Vigor/XP com valores, relógio do mundo + local,
  **minimapa circular funcional** (NPC, inimigos, portal, norte),
  rastreador de missão inicial (slimes → Guardião → portal), joystick,
  ATQ grande com arco habilidade/esquiva/pular, **poções de HP e MP com
  contadores**, painel com **6 slots de habilidade** (slot 1 = habilidade
  da classe com recarga visual; slots 2–6 bloqueados até as árvores de
  habilidades) e menu de pausa/personagem no mesmo estilo.
- **Arte 2D aprovada do Canva (v0.2.1)**: arte de título (torre entre ilhas
  flutuantes) como fundo da tela inicial com emblema/logo, **retratos das
  8 raças** na criação de personagem e no medalhão do HUD, **ícones das
  8 classes** na criação, no HUD e no slot 1 de habilidade, e emblema como
  ícone do app Android. Assets otimizados em `assets/art/` (~2,3 MB;
  regeneráveis com `tools/prepare_art.py`).
- **Interface sempre ajustada à tela do celular**: clusters ancorados nos
  cantos, área segura (notch/câmera/cantos arredondados/gesture bar),
  escala pela altura, conferido em 16:9, 19.5:9 e 20:9 sem cortar nem
  distorcer elementos.

## O que a v0.2.1 NÃO inclui (próximas etapas, na ordem do documento)

Inventário/equipamentos (Doc 05), árvores de habilidades e especializações
jogáveis, gameplay das habilidades raciais e missões raciais, voo celestial,
profissões/fabricação, missões completas, Andares 2 e 3, estações/
clima/eventos/festivais, layout de HUD personalizável (posição/ordem/
tamanho/transparência) e habilidades dos slots 2–6,
montarias/viagem rápida, multiplayer. Valores numéricos atuais são
**provisórios de protótipo** (fórmulas ainda pendentes de definição).

## Controles

- **Celular**: joystick esquerdo move; arrastar o lado direito gira a câmera;
  botões ATQ / Hab. / Esquiva / Pular / HP+ / MP+ e slot 1 de habilidade;
  botão "Falar/Portal" perto de NPC/portal; "❚❚" pausa.
- **PC (teste)**: WASD/setas movem, Espaço pula, Shift esquiva, J ou clique
  esquerdo ataca, K habilidade, F ativa racial, G despertar, U painel
  racial, Q poção HP, R poção MP, E interage, botão
  direito arrasta a
  câmera, roda do mouse aproxima/afasta, Esc/P pausa.

## Abrir e exportar

1. Abra a pasta `project/` no Godot 4.8 (ou 4.x recente) — cena principal:
   `scenes/main.tscn`.
2. Para Android: instale os export templates da mesma versão, configure o
   Android SDK/JDK 17 nas Editor Settings e use o preset **Android** de
   `export_presets.cfg` (pacote `br.etheria.game`, versão 0.16.0, code 22) e rode
   `tools/fix_apk_themed_icon.sh <apk-bruto> <apk-final>`.
3. Testes: `godot --headless --path . -s tests/test_floor4.gd` (e as
   demais suítes `tests/test_*.gd` + `tests/smoke_test.gd`)

## Estrutura

```
assets/ scenes/ scripts/ (combat, progression, persistence, ...)
data/ (classes.json, enemies.json — dados separados da lógica)
world/tower/floor_01..04/ systems/time/ (ciclo dia/noite)
ui/ (joystick, HUD) tests/ docs/ (decisões e pendências)
```

A maior parte do mundo/personagens do protótipo é gerada por código com primitivas
(`scripts/primitive_factory.gd`, `scripts/world_builder.gd`) para o protótipo
rodar sem assets externos; arte final entra depois sem mudar os sistemas.

## Andar 7 — Arquipélago Celeste (v0.14.0)

- Nove ilhas celestes ligadas por pontes de corda sobre um mar de
  nuvens: Vila Celeste (4 NPCs com asinhas), Ilha das Correntes,
  Jardins do Vento, Observatório, Cristais Flutuantes, Ninho das
  Harpias, Ilha do Limiar, arena do Guardião e ilha do portal do
  Andar 8 (selado, gancho). Portal Ignis↔Celeste com trava da missão
  do Guardião de Ignis e retorno sempre livre.
- Correntes de vento visíveis nas pontes empurram de leve a favor do
  caminho; cair de uma ilha devolve o jogador ao ponto seguro mais
  próximo, sem dano nem perda de progresso. Clima de vento celeste /
  penas ao vento, minimapa desenhando ilhas e pontes, viagem rápida
  (7 pontos).
- Inimigos Nv. 36–40: harpia celeste (mergulho), golem de nuvem
  (golpe telegrafado), espírito do vento (rajada que empurra) e
  Guardião Celeste elite Nv. 40 (serafim de seis asas, 3 fases,
  sopro de vento e redemoinhos telegrafados, respawn 300s).
- 4 missões principais + 2 secundárias, coleta (cristal/erva/árvore
  celestes e nuvem solidificada), 4 baús, drops/materiais/receitas
  novos. Boot leve da v0.13.1 mantido: só o Andar 1 no título,
  andares 2–7 sob demanda; template debug e Compatibility/OpenGL.
- Pendente: andares 8–10 e o restante das pendências do documento.

## Andar 8 — Reino Esquecido (v0.15.0)

- Capital em ruínas organizada em ruas: Praça da Fonte (Lysandra, a
  Historiadora Fantasma, Aldric ferreiro e Morgana mercadora), ruas
  assombradas com casas partidas e estandartes fantasma, Biblioteca
  Esquecida (Elias), Arquivos Secretos com porta selada por runas,
  Cemitério Memorial com chama da memória, Castelo Partido e ruínas
  do trono. Portal Celeste↔Reino com trava da missão do Guardião
  Celeste e retorno sempre livre; portal do Andar 9 selado (gancho).
- **6 Tábuas de Memória** coletáveis e legíveis espalhadas pelo reino
  (lore no diálogo, progresso no save e no minimapa, que também
  desenha as ruas da capital). Clima de névoa fantasma / cinzas do
  reino e neblina espectral; viagem rápida (7 pontos).
- Inimigos Nv. 41–45: cavaleiro espectral (investida em linha reta),
  gárgula do reino (paira e telegrafa o golpe), mago caído
  (teleporta e amaldiçoa) e Rei Esquecido elite Nv. 45 (coroa
  partida, 3 fases, invoca a guarda espectral temporária, golpe,
  sopro espectral e círculos de almas telegrafados, respawn 330s).
- 4 missões principais + 2 secundárias, coleta (cristal espectral,
  ervas memoriais, árvore morta e estátua do reino), 4 baús,
  drops/materiais/receitas novos e loja/ferreiro na praça. Boot leve
  da v0.13.1 mantido: só o Andar 1 no título, andares 2–8 sob
  demanda; template debug e Compatibility/OpenGL, save compatível.
- Pendente: andares 9–10 e o restante das pendências do documento.

## Andar 9 — Domínio Abissal (v0.16.0)

- Abismo escuro e legível organizado em trilhas de luz: Vila das
  Sombras (Vesper guia, Morvain ferreiro de obsidiana, Umbra
  mercadora e a fonte-lanterna), Fendas do Vazio, Jardim de Cristais
  Violeta (Noctis, Guardião da Lanterna), Cachoeiras Invertidas que
  sobem para o céu, Santuário Umbral, Pontes de Obsidiana sobre o
  abismo e Arena Abissal com o trono do olho. Ilhas flutuantes,
  agulhas de cristal e motas do vazio no ar. Portal Reino↔Abissal
  com trava da missão do Rei Esquecido e retorno sempre livre;
  portal do Andar 10 selado (gancho).
- **Mecânica de luz leve**: a lanterna do jogador ilumina um raio
  quente ao redor (anel no chão mostra o alcance) e as **zonas
  iluminadas** (vila, santuário, cristais, cachoeiras, pontes,
  portais — desenhadas no minimapa) regeneram HP/MP devagar. Fora
  delas é escuro, mas sempre legível — nunca breu.
- Inimigos Nv. 46–50: devorador do vazio (flutua e investe de boca
  aberta), cultista umbral (teleporta e amaldiçoa) e besta abissal
  (golpe pesado telegrafado). **Senhor Abissal elite Nv. 50**: 3
  fases (65%/30%), golpe, sopro do vazio, **zonas do vazio
  telegrafadas que puxam para o centro** e invocação de servos do
  vazio temporários com teto de 3 (sem recompensa), respawn 360s.
- 4 missões principais + 2 secundárias, coleta (cristal violeta,
  erva umbral, árvore de sombra e veio abissal), 4 baús,
  drops/materiais/receitas novos, loja/ferreiro na vila, clima de
  motas do vazio / bruma abissal e viagem rápida (7 pontos). Boot
  leve da v0.13.1 mantido: só o Andar 1 no título, andares 2–9 sob
  demanda; template debug e Compatibility/OpenGL, save compatível.
- Pendente: Andar 10 (Trono Celestial) e o restante das pendências
  do documento.

## Andar 10 — Trono Celestial (v0.17.0) — TORRE COMPLETA 10/10 👑

- O topo da torre num **amanhecer eterno radiante**: Vila e
  Acampamento do Amanhecer (Serena guia/viagem, Aurélio ferreiro
  celestial, Celina mercadora da aurora), Pontes Douradas com arcos,
  Jardim das Estrelas com flores-estrela, Observatório Celestial
  (Orion e o telescópio), Salão do Coro (órgão e sinos), Palácio
  Celestial sobre mar de nuvens e a Arena do Trono com coroa
  flutuante e a Coroa Celestial além dela. Portal Abissal↔Trono abre
  após o Senhor Abissal; o retorno é sempre livre.
- **Zonas do amanhecer** regeneram HP/MP devagar (desenhadas no
  minimapa com trilhas douradas); clima de **amanhecer estrelado /
  aurora dourada**, céu rosa-dourado com estrelas sempre visíveis.
- Inimigos Nv. 51–55: sentinela celestial (golpe pesado telegrafado),
  querubim guardião (voa e mergulha) e estrela viva (teleporta e
  lança luz). **Supremo Guardião do Trono elite Nv. 55**: 3 fases
  (65%/30%) com **fúria final** no HP baixo, golpe, sopro radiante,
  **zonas radiantes telegrafadas com teto de 3** e invocação de
  guardas celestiais temporários com teto de 3 (sem recompensa),
  respawn 390s.
- 4 missões principais (encerrando a cadeia) + 2 secundárias, coleta
  (cristal da aurora, erva do amanhecer, árvore da aurora e veio
  dourado), 4 baús, drops/materiais/receitas novos, loja/ferreiro na
  vila e viagem rápida (7 pontos).
- **Final**: ao cair o Supremo, celebração com diálogo (cutscene-lite),
  título **👑 Conquistador da Torre** salvo e mostrado no HUD/perfil,
  **New Game+** desbloqueado (na pausa: replay com inimigos +5 níveis
  e recompensas maiores, personagem preservado, liga/desliga) e
  **créditos** acessíveis do título, da pausa e do final. Rastreador
  anuncia a torre concluída 10/10.
- Boot leve preservado: só o Andar 1 no título, andares 2–10 sob
  demanda; template debug e Compatibility/OpenGL, save compatível.
- Pendente (fora da torre): estações/festivais, voo celestial
  completo, HUD personalizável, preparação multiplayer e
  balanceamento/modelos finais.
