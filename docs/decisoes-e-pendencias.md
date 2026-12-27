# ETHERIA — Decisões aprovadas, propostas e pendências

Registro conforme o documento-mestre v1.0 (22/12/2026), separando o que é
**aprovado**, o que é **proposta** e o que está **implementado** no protótipo.

## Aprovado (Documentos 01–04)

- Identidade: RPG de ação e aventura, fantasia anime 3D, terceira pessoa,
  Godot 4, Android primeiro, offline, arquitetura preparada para multiplayer.
- 8 classes com restrições de armas/armaduras e 3 especializações cada;
  domínio de classe 1–50 independente por classe.
- 7 profissões independentes da classe.
- Torre de 10 andares; primeira versão jogável = andares 1–3
  (Vale do Despertar, Floresta de Lúmen, Montanhas de Drakmor).
- Nível máximo 100; +5 pontos de atributo por nível a partir do nível 2
  (495 no total); 7 atributos com distribuição livre e rendimento decrescente.
- HP/MP/Vigor com regeneração fora de combate (Vigor mais rápido).
- Morte = Exaustão temporária, sem perda de XP/níveis/equipamentos.
- Árvores de habilidades (ofensivo/defensivo/técnico), redistribuição gratuita
  fora de combate.
- Combate: ataque manual por toques formando combos da classe, mira híbrida,
  câmera livre/combate, esquiva em qualquer direção com Vigor e i-frames,
  bloqueio, cancelamentos, ataques carregados, elementos e reações.
- HUD Android: joystick à esquerda, ataque à direita, 6 habilidades,
  esquiva, poções de HP/MP, HUD superior, layout personalizável.
- Tempo: 1 dia do jogo = 24h reais, relógio avança com o jogo fechado;
  4 estações, fases da lua, clima, fenômenos astronômicos, festivais de
  14–30 dias reais, eventos mundiais, NPCs, reputação, títulos, conquistas.

## Confirmado no Documento 05 (equipamentos — em desenvolvimento)

- Bônus de conjunto progressivos (2/4/6 peças).
- Atributos aleatórios completos; encantamentos completos com combinações
  elementais.
- Aprimoramento +1..+20 com **proteção completa contra falha** (nunca destrói
  nem reduz o item; materiais são consumidos).
- Pedras mágicas/encaixes removíveis sem destruição.
- Fabricação completa, sempre produz o item, 5 qualidades (Simples..Obra-prima).
- Tabelas de drop por criatura; sistema "Destino da Caçada" contra azar.

## Propostas (ainda NÃO aprovadas integralmente)

- 14 espaços de equipamento.
- Estágios avançados de encantamento e despertar de equipamentos.
- Categorias lendário/ancestral/divino (Leon autorizou continuar; especificação
  completa pendente).

## Pendências de decisão (não inventar)

1. ~~Catálogo completo de raças~~ — **decisão fechada em 22/12/2026**:
   catálogo aprovado com 8 raças (Humanos, Elfos, Anões, Draconianos,
   Ferais, Etéreos, Umbranos, Celestiais); ver `docs/racas.md`. Gameplay das
   habilidades raciais, missões raciais/despertar e voo celestial seguem
   pendentes de implementação (não de decisão de catálogo).
2. Fórmulas de XP, atributos iniciais/derivados, dano/defesa/resistência.
3. Quantidade, custos e recargas das habilidades.
4. Calendários de festivais e fenômenos astronômicos; regras anti-manipulação
   do relógio offline.
5. Espaços de equipamento definitivos, probabilidades de aprimoramento,
   encaixes, equilíbrio de raridades.
6. Hardware mínimo Android e metas de desempenho.

## Raças — catálogo aprovado (22/12/2026)

- Regras gerais aprovadas (documento complementar): mesmos atributos
  iniciais, habilidades exclusivas por missões raciais, progressão racial
  independente da classe, raça não trocável livremente, toda combinação
  raça × classe permitida, sem ranking de poder entre raças.
- 8 raças aprovadas: Humanos, Elfos, Anões, Draconianos, Ferais, Etéreos,
  Umbranos e Celestiais, cada uma com origem/identidade/aparência e 3
  habilidades raciais (gameplay ainda pendente).

## Implementado no protótipo v0.1 / v0.1.1 (22/12/2026)

Ver README.md. Valores numéricos do protótipo são **provisórios** e estão
marcados como tal no código/dados.

## HUD — design aprovado e implementado na v0.2.0 (22/12/2026)

- Leon aprovou o design "ETHERIA — HUD" no Figma e mandou implementar.
- Implementado: paleta navy `#0B1D2E` / painel `#102A3F` / teal `#14B8A6` /
  dourado `#E8B84B` (HP `#3ECF6E`, MP `#38BDF8`, Vigor `#F5A524`,
  XP `#A78BFA`), painéis translúcidos com borda dourada, medalhão de
  retrato + nível, relógio do mundo + local, minimapa circular funcional
  (jogador/NPC/inimigos/Elite/portal/norte), rastreador da missão inicial
  com contagem real de slimes, joystick, ATQ + arco Hab./Esquiva/Pular,
  poções HP/MP com contadores (poção de MP nova; saves antigos ganham o
  padrão de 3 sem perder progresso), 6 slots de habilidade e menu de
  pausa/personagem restilizado. Estados normal/pressionado/recarga/
  desativado nos botões.
- Regra permanente do Leon: **sempre ajustar à tela dos celulares** —
  clusters ancorados, área segura via DisplayServer, stretch
  canvas_items/expand escalando pela altura; conferido com capturas em
  16:9, 19.5:9 e 20:9 (`screenshots/etheria_hud_*.png`).
- Placeholders honestos: retrato é medalhão estilizado (arte final no
  passe 2D/Canva), ícones são glifos, slots 2–6 bloqueados até as árvores
  de habilidades, layout personalizável do HUD segue pendente, missão do
  rastreador é a inicial fixa do Andar 1 (sistema de missões completo é
  etapa futura).

## Arte 2D — aprovada e implementada na v0.2.1 (22/12/2026)

- Leon aprovou as 4 peças criadas no Canva (arte de título, emblema/logo,
  retratos das 8 raças, ícones das 8 classes) e mandou aplicar no jogo.
- Implementado: fundo da tela de título (cover-fit responsivo 16:9/19.5:9/
  20:9, área segura), emblema + logo, retratos na criação (seleção com
  destaque dourado) e no medalhão do HUD, ícones de classe na criação/HUD/
  slot 1, emblema como ícone do app (launcher + adaptativo) e splash.
- Assets otimizados em `assets/art/` (~2,3 MB no total); fontes em alta
  resolução fora do projeto, regeneração via `tools/prepare_art.py`.
- Pendente de arte: modelos/texturas 3D finais (personagens e mundo seguem
  primitivas estilizadas), ícones de itens/habilidades dos slots 2–6.

## Texturas do mundo + fidelidade ao design — v0.3.0 (22/12/2026)

- Leon confirmou que a v0.2.2 abre no Samsung A36 dele e pediu melhorar
  as texturas; depois reforçou: deixar mais fiel ao design de criação.
- 18 texturas procedurais leves (128–512px, tiling sem emendas, ~0,55 MB,
  `tools/generate_textures.py` → `assets/textures/`) aplicadas ao Andar 1:
  grama, terra, calçamento, reboco, tábuas, casca, telhas tingíveis, pedra
  com musgo, rocha, montanha, folhagem tingível (verde/cerejeira), água
  animada (shader simples), portal com runas girando (shader), tecido,
  couro, pelagem, escamas e penas. Materiais compartilhados em cache
  (`Prim.tex_mat`), renderer Compatibility mantido.
- Personagens alinhados aos retratos aprovados (cabelo/pele/traços por
  raça), roupa navy + acento da classe + dourado/teal; Mira, slime, lobo
  e Guardião no mesmo estilo/paleta.
- Iluminação diurna suavizada (menos estouro de branco); ciclo de 24h
  reais e lampiões noturnos preservados.
- Pendente: modelos 3D finais (primitivas texturizadas por enquanto),
  ícones de itens/habilidades dos slots 2–6, layout de HUD personalizável.


## Beleza, organização e mapa expandido — v0.3.1 (22/12/2026)

- Direção do Leon: "não quero que fique fiel, mais quero que fique
  bonito"; "lapide bem os designs"; inspiração em MMORPG anime clássico
  estilo Ragnarok (chibi, cores vibrantes, vila viva) **como inspiração
  genérica apenas** — nenhum asset/personagem/mapa/UI de terceiros;
  "bem organizado bonito" (zonas e UI arrumadas, sem bagunça visual).
- Implementado: céu/luz/névoa ricos por fase do dia real, estrelas, lua,
  nuvens, pétalas/vagalumes/motas, vila festiva organizada (bandeirinhas
  com fio, barraca, toldos, estandartes, caixas/barris/vasos, fumaça),
  personagens chibi com olhos anime/bochechas, monstros charmosos,
  efeitos de combate/habilidade/cura/nível com partículas, UI lapidada
  com sombras/feedback/transições mantendo navy/teal/dourado.
- Mapa: limites ±66 → ±108 (132×132 m → 216×216 m, ~2,7× área), zonas
  com estradas/placas/cercas (vila, campos sul, bosque oeste, prado leste
  com moinho, lago noroeste, ruínas nordeste, portal norte), 18 inimigos
  por zona, minimapa atualizado (alcance 66 m, rio e zonas). Save,
  respawn e rastreador de missão preservados.
- Performance: MultiMesh para grama/flores, partículas CPU com tetos
  modestos, materiais compartilhados, renderer Compatibility mantido,
  exportação sempre com `tools/fix_apk_themed_icon.sh`.


## Inventário e equipamentos — v0.4.0 (22/12/2026)

- Primeira implementação do Doc 05. Implementado: catálogo em
  `data/items.json`, sistema em `scripts/items/item_system.gd`, tela em
  `ui/inventory_ui.gd` (abas, grade, detalhe com comparação, equipar/
  guardar/usar, ordenar, moedas/capacidade), 14 espaços como **proposta**
  (arma, mão secundária, cabeça, peito, ombros, mãos, pernas, pés, costas,
  cintura, colar, anel esquerdo, anel direito, relíquia; regras de arma de
  duas mãos/dual simplificadas — arma da classe ocupa o espaço de arma).
- Confirmado e aplicado: bônus de conjunto progressivos 2/4/6 (Conjunto do
  Vale), aprimoramento +1..+20 com proteção completa contra falha (nunca
  destrói/reduz; consome materiais/moedas), atributos aleatórios por
  raridade (1–3), drops por criatura com armas da classe priorizadas.
  Equipamentos afetam dano/defesa/HP/MP/Vigor/crítico no combate.
- Correção relatada pelo Leon: magos não soltavam magia nem recebiam cajado
  inicial. Causa: ataque básico era só corpo a corpo para todas as classes
  e não existia item de arma inicial. Correção: ataque básico a distância
  para mago elemental/arcano (fogo/gelo/raio, runas roxas), arqueiro
  (flechas), clérigo (luz) e invocador (espírito), projéteis em passo
  físico com mira assistida; arma inicial visível e equipada para as 8
  classes, incluindo migração de save antigo.
- Pendente: encantamentos, pedras mágicas/encaixes, fabricação garantida e
  profissões (ferreiro/NPC), Destino da Caçada completo, categorias
  lendário/ancestral/divino consolidadas, ícones finais de itens (glyphs
  provisórios), contagem final de espaços e balanceamento.


## Profissões e fabricação — v0.8.0 (22/12/2026)

- Implementado (Doc 05): 7 profissões independentes da classe, todas
  aprendíveis com uma ativa opcional, nível/XP pelo uso; coleta em nós
  (rochas/árvores/ervas) nos andares 1 e 2 com renascimento; fabricação
  garantida com 5 qualidades afetando atributos/buffs; benefícios de
  Comerciante (compra/venda) e Ferreiro (aprimoramento); Destino da
  Caçada básico (meta 25, garantia de raro/Superior+, persistido);
  pedras mágicas/encaixes removíveis sem destruição com encantamento
  elemental básico (atributos + dano elemental + brilho na arma).
- Proposta/valores provisórios: meta do Destino, encaixes por raridade,
  pesos de qualidade, rendimentos de coleta e benefícios por nível.
- Pendente: encantamentos avançados e combinações elementais completas,
  Destino da Caçada completo, categorias lendário/ancestral/divino,
  espaços definitivos e balanceamento.

## Andar 3 + clima/lua — v0.10.0 (22/12/2026)

- Implementado: **primeira versão jogável completa (andares 1–3)**.
  Andar 3 Montanhas de Drakmor (acampamento de mineração, mina, rio
  gelado/abismo com pontes, Caverna de Cristal — só a entrada; interior
  pendente —, Ruínas do Dragão, Pico do Guardião), portal 2↔3 com
  trava da missão do Guardião da Floresta e retorno sempre livre,
  3 inimigos novos + Guardião de Drakmor elite em 3 fases com sopro
  telegrafado, 3 NPCs (missões/ferreiro/loja), 4 missões principais +
  2 secundárias, coleta/baús/viagem rápida/minimapa do andar, save
  compatível com migração. Só o andar atual simula/desenha.
- Clima visual leve por andar (chuva ocasional no Vale, esporos na
  Floresta, neve/vento frio em Drakmor) + fase da lua no HUD/mundo,
  determinísticos pelo relógio real. **Pendentes** (não inventar):
  calendário completo, 4 estações jogáveis, festivais de 14–30 dias,
  fenômenos astronômicos, eventos mundiais e anti-manipulação do
  relógio offline — seguem nas pendências de decisão acima.
- Valores de inimigos/missões/drops/clima são provisórios de protótipo.

## Andar 4 — Deserto de Sahr — v0.11.0 (22/12/2026)

- Implementado (Leon autorizou continuar após a v0.10.0, sequência
  andares 4–6): Andar 4 Deserto de Sahr (vila-oásis, dunas,
  palmeiral, ruínas da pirâmide, cânion de arenito, lago de miragem,
  arena da esfinge), portal 3↔4 com trava da missão do Guardião de
  Drakmor e retorno sempre livre; portal do Andar 5 presente e
  selado com gancho do "despertar antigo". 3 inimigos novos com
  comportamentos próprios (escorpião circula/pica rápido, múmia
  amaldiçoa à distância, verme mergulha/emerge) + Guardião de Sahr
  elite (esfinge) em 3 fases com tempestade de areia telegrafada,
  3 NPCs (missões/ferreiro/loja), 4 missões principais + 2
  secundárias, coleta (cacto/cristal/ervas/palmeira)/baús/viagem
  rápida/minimapa do andar, 5 receitas com materiais de Sahr, save
  compatível com migração. Só o andar atual simula/desenha.
- Clima do deserto: calor tremulante e tempestades de areia leves,
  determinísticos pelo relógio real, emissor modesto seguindo o
  jogador. Valores provisórios de protótipo.
- Pendente: andares 5–10, montarias, e o restante das pendências
  acima. Nada de sistema aprovado foi alterado.

## Andar 5 — Pântano das Sombras — v0.12.0 (22/12/2026)

- Implementado (Leon autorizou continuar, sequência andares 4–6):
  Andar 5 Pântano das Sombras (vila em palafitas, bosque de
  cogumelos luminosos, lago negro, cabana da bruxa, templo afundado,
  poços de veneno, arena da Guardiã), portal 4↔5 com trava da missão
  do Guardião de Sahr e retorno sempre livre; portal do Andar 6
  presente e selado com gancho. Veneno leve das poças (DoT curto com
  aviso/ícone, sair encerra, antídoto cura, não mata sozinho).
  3 inimigos novos com comportamentos próprios (sapo salta/cospe
  veneno, espectro teleporta/lança magia, crocodilo embosca da água)
  + Guardiã do Pântano elite (bruxa-rainha sapo) em 3 fases com cone
  tóxico e poças telegrafadas, 4 NPCs (missões/ferreiro/loja/bruxa),
  4 missões principais + 2 secundárias, coleta (cogumelo/ervas/lótus
  negra/árvore do brejo)/baús/viagem rápida/minimapa do andar,
  6 receitas com materiais do Pântano, save compatível com migração.
  Só o andar atual simula/desenha.
- Clima do brejo: neblina (fog esverdeado mais denso no andar) e
  chuva fina, determinísticos pelo relógio real, emissor modesto.
  Valores provisórios de protótipo.
- Pendente: andares 6–10 (montarias na etapa do Andar 6) e o
  restante das pendências acima. Nada de sistema aprovado foi
  alterado.

## Andar 6 — Terras de Ignis + montarias — v0.13.0 (22/12/2026)

- Implementado (etapa final dos andares 4–6): cidade de obsidiana,
  rio de lava com 3 pontes (dano leve marcado, pontes seguras, lava
  não mata sozinha), campos de cinzas, grande forja, ninho do
  dragão, agulhas de obsidiana e arena; portal 5↔6 com trava da
  missão da Guardiã do Pântano e retorno sempre livre; portal do
  Andar 7 selado (gancho) na arena do Guardião de Ignis.
- Inimigos Nv. 31–35: salamandra de lava (cuspe de fogo + poça),
  golem de obsidiana (golpe telegrafado), harpia de cinzas (mergulho)
  e Guardião de Ignis elite Nv. 35 em 3 fases com sopro de fogo e
  poças de lava telegrafadas (respawn 270s). 4 NPCs, 4 missões
  principais + 2 secundárias, coleta/baús/receitas/drops novos,
  clima de brasas/cinzas, minimapa/viagem rápida (7 pontos).
- Montarias (transporte básico aprovado, sem vantagem de combate):
  missão principal concede Cavalo e Lobo Gigante, seleção na pausa,
  botão Montar/Descer no HUD (cast 0,8s, recarga 3s), +60% de
  velocidade, desmonta em combate/ataque/habilidade/esquiva/
  interação/portal/viagem, não monta em combate, posse/seleção no
  save, funciona em todos os andares.
- Pendente: andares 7–10 e o restante das pendências acima. Nada de
  sistema aprovado foi alterado; valores provisórios.

## v0.13.1 — correcao de abertura (2026-12-22)
Leon reportou que o APK fechava na hora ao abrir no A36. Causas
provaveis corrigidas: (1) a v0.13.0 foi a unica exportada com template
release (lib menor, 1 dex, sem debuggable); voltou ao template debug
usado em todas as versoes anteriores, inclusive a v0.2.2 confirmada
abrindo no aparelho. (2) O boot construa os 6 andares + 103 inimigos
antes do titulo (~20.904 nos, ~365 MB); agora so o Andar 1 e construido
no boot (4.768 nos, ~157 MB) e os andares 2-6 sao construidos sob
demanda ao viajar/continuar save. Renderer Compatibility/OpenGL mantido.

## Andar 7 — Arquipelago Celeste — v0.14.0 (22/12/2026)

- Implementado (primeira etapa dos andares 7-10 autorizados por Leon
  em 22/12/2026): 9 ilhas celestes com pontes de corda sobre mar de
  nuvens, Vila Celeste, observatorio, cristais flutuantes, ninho das
  harpias e arena; portal 6<->7 com trava da missao do Guardiao de
  Ignis e retorno sempre livre; portal do Andar 8 selado (gancho).
- Correntes de vento nas pontes (visual + empurrao gentil a favor do
  caminho) e protecao de queda: cair devolve ao ponto seguro mais
  proximo, sem dano nem perda; inimigos que caem voltam ao ninho.
  Clima de vento celeste/penas, minimapa de ilhas/pontes, viagem
  rapida (7 pontos).
- Inimigos Nv. 36-40: harpia celeste (mergulho), golem de nuvem
  (golpe telegrafado), espirito do vento (rajada que empurra) e
  Guardiao Celeste elite Nv. 40 (serafim, 3 fases, sopro de vento e
  redemoinhos telegrafados, respawn 300s). 4 NPCs, 4 missoes
  principais + 2 secundarias, coleta/baus/receitas/drops novos.
- Boot leve da v0.13.1 preservado (so Andar 1 no titulo; andares
  2-7 sob demanda), template debug, Compatibility/OpenGL, mesmo
  pacote/assinatura, save compativel (flag nova migra).
- Pendente: andares 8-10 e o restante das pendencias acima. Nada de
  sistema aprovado foi alterado; valores provisorios.

## Andar 8 — Reino Esquecido — v0.15.0 (22/12/2026)

- Implementado (segunda etapa dos andares 7-10 autorizados por Leon
  em 22/12/2026): capital em ruinas com praca da fonte, ruas
  assombradas, biblioteca, arquivos secretos, cemiterio memorial,
  castelo partido e ruinas do trono; portal 7<->8 com trava da
  missao do Guardiao Celeste e retorno sempre livre; portal do
  Andar 9 selado (gancho).
- 6 Tabuas de Memoria coletaveis/legiveis (lore, save, minimapa com
  ruas), clima de nevoa fantasma/cinzas do reino, neblina espectral,
  viagem rapida (7 pontos), loja/ferreiro na praca.
- Inimigos Nv. 41-45: cavaleiro espectral (investida), gargula
  (golpe telegrafado), mago caido (teleporte/maldicao) e Rei
  Esquecido elite Nv. 45 (3 fases, invoca guarda espectral
  temporaria sem recompensa, golpe/sopro/circulos de almas
  telegrafados, respawn 330s). 4 NPCs (incl. historiadora fantasma),
  4 missoes principais + 2 secundarias, coleta/baus/receitas/drops.
- Boot leve da v0.13.1 preservado (so Andar 1 no titulo; andares
  2-8 sob demanda), template debug, Compatibility/OpenGL, mesmo
  pacote/assinatura, save compativel (flag do Rei e tabuas migram).
- Pendente: andares 9-10 e o restante das pendencias acima. Nada de
  sistema aprovado foi alterado; valores provisorios.

## Andar 9 — Dominio Abissal — v0.16.0 (22/12/2026)

- Implementado (terceira etapa dos andares 7-10 autorizados por Leon
  em 22/12/2026): vila das sombras iluminada, fendas do vazio,
  jardim de cristais violeta, cachoeiras invertidas, santuario
  umbral, pontes de obsidiana e arena abissal; portal 8<->9 com
  trava da missao do Rei Esquecido e retorno sempre livre; portal
  do Andar 10 selado (gancho).
- Mecanica de luz leve: lanterna do jogador (raio quente + anel no
  chao, so no Andar 9), 8 zonas iluminadas seguras que regeneram
  HP/MP devagar (minimapa desenha trilhas e zonas de luz) e
  escuridao legivel (ambiente minimo garantido, neblina violeta
  moderada, estrelas sempre).
- Inimigos Nv. 46-50: devorador do vazio (investida), cultista
  umbral (teleporte/maldicao), besta abissal (golpe telegrafado) e
  Senhor Abissal elite Nv. 50 (3 fases, invoca servos do vazio
  temporarios sem recompensa com teto de 3, golpe/sopro/zonas do
  vazio telegrafadas que puxam para o centro, respawn 360s). 4 NPCs,
  4 missoes principais + 2 secundarias, coleta/baus/receitas/drops,
  clima de motas do vazio/bruma abissal, viagem rapida (7 pontos).
- Boot leve da v0.13.1 preservado (so Andar 1 no titulo; andares
  2-9 sob demanda), template debug, Compatibility/OpenGL, mesmo
  pacote/assinatura, save compativel (flag do Senhor migra).
- Pendente: Andar 10 e o restante das pendencias acima. Nada de
  sistema aprovado foi alterado; valores provisorios.

## Andar 10 — Trono Celestial + conclusao da torre — v0.17.0 (22/12/2026)

- Implementado (etapa final dos andares 7-10 autorizados por Leon em
  22/12/2026): palacio radiante do amanhecer eterno — vila/
  acampamento do amanhecer, pontes douradas, jardim das estrelas,
  observatorio, salao do coro, palacio sobre nuvens, arena do trono
  e Coroa Celestial; portal 9<->10 apos o Senhor Abissal, retorno
  sempre livre. TORRE COMPLETA: 10/10 andares jogaveis.
- Zonas do amanhecer regeneram HP/MP (minimapa com trilhas douradas),
  clima amanhecer estrelado/aurora dourada, ceu rosa-dourado com
  estrelas. Inimigos Nv. 51-55 (sentinela telegrafa, querubim
  mergulha, estrela viva teleporta/lanca luz) e Supremo Guardiao do
  Trono elite Nv. 55: 3 fases com furia final, golpe/sopro/zonas
  radiantes telegrafadas (teto 3), invocacao de guardas (teto 3, sem
  recompensa), respawn 390s. 4 NPCs, 4 missoes principais encerrando
  a cadeia + 2 secundarias, coleta/baus/receitas/drops, loja/
  ferreiro, viagem rapida (7 pontos).
- Final implementado: celebracao + dialogo cutscene-lite, titulo
  Conquistador da Torre salvo (HUD/perfil), New Game+ basico
  desbloqueado (flag liga/desliga na pausa, inimigos +5 niveis e
  recompensas maiores, personagem/itens/missoes/titulo preservados)
  e tela de creditos (titulo/pausa/final). Rastreador: torre
  concluida 10/10.
- Boot leve preservado (so Andar 1 no titulo; andares 2-10 sob
  demanda), template debug, Compatibility/OpenGL, mesmo pacote/
  assinatura, save compativel (flags do final/NG+ migram; final ja
  concluido garante titulo/NG+).
- Pendente (propostas, nao aprovadas como sistemas): estacoes/
  festivais, voo celestial completo, HUD personalizavel, preparacao
  multiplayer, balanceamento/modelos finais e consolidacao do
  Doc 05. Nada de sistema aprovado foi alterado; valores provisorios.
