extends Node3D
## ETHERIA v0.17.0 — controlador principal. Torre completa 10/10:
## Andares 1-10 jogaveis (Vale ao Trono Celestial, com final, titulo
## Conquistador da Torre, New Game+ opcional e creditos).
## Fluxo: titulo -> criacao (8 racas aprovadas + 8 classes) -> jogo.
## Andares constroem sob demanda (boot so Andar 1 — protecao do A36).
## Arquitetura offline, dados/logica/persistencia separados.

var player: Player = null
var player_dead := false
var hud: HUD = null
var day_cycle: DayCycle = null
var camera: Camera3D = null
var enemies: Array = []
var chests: Array = []
var gather_nodes: Array = []  # nos de coleta v0.8.0
var professions_open := false
var racial_open := false
var village_open := false
var shake_timer := 0.0
var projectiles: Array = []
var time_since_combat := 99.0
var cam_yaw := 0.0
var cam_pitch := 0.42
var cam_dist := 9.0
var paused_game := false
var inventory_open := false
var shadows_on := true
var world_info: Dictionary = {}
var floor2_info: Dictionary = {}
var floor3_info: Dictionary = {}
var floor4_info: Dictionary = {}
var floor5_info: Dictionary = {}
var floor6_info: Dictionary = {}
var floor7_info: Dictionary = {}
var floor8_info: Dictionary = {}
var floor9_info: Dictionary = {}
var floor10_info: Dictionary = {}
var poison_timer := 0.0  # veneno do Pantano (v0.12.0): DoT leve
var _poison_tick := 0.0
var _poison_warned := false
var _lava_tick := 0.0  # lava de Ignis (v0.13.0): dano leve marcado
var _lava_warned := false
var _gust_push := Vector3.ZERO  # rajada do Celeste (v0.14.0)
var _gust_timer := 0.0
var _wind_warned := false
var _ghost_tick := 0.0  # circulos de almas do Rei (v0.15.0)
var _ghost_warned := false
var _void_tick := 0.0  # zonas do vazio do Senhor Abissal (v0.16.0)
var _void_warned := false
var _lit_warned := false  # zonas iluminadas do Abismo (v0.16.0)
var _dark_warned := false
var _radiant_tick := 0.0  # zonas radiantes do Supremo (v0.17.0)
var _radiant_warned := false
var _dawn_warned := false  # zonas do amanhecer do Trono (v0.17.0)
var credits_layer: CanvasLayer = null  # creditos (titulo/pausa/final)
var _lantern: Node3D = null  # lanterna do jogador no Andar 9
var _lantern_light: OmniLight3D = null
var dynamic_pools: Array = []  # pocas {pos, raio, ate, node, tipo}
# Montarias (v0.13.0): invocar com cast + recarga; desmonta em
# combate/ataque/habilidade/esquiva/interacao/portal.
var mount_cast_timer := 0.0
var mount_cooldown := 0.0
const MOUNT_CAST_TIME := 0.8
const MOUNT_COOLDOWN_TIME := 3.0
const MOUNT_INFO := {
	"cavalo": {"nome": "Cavalo", "icone": "🐴"},
	"lobo_gigante": {"nome": "Lobo Gigante", "icone": "🐺"},
}
var weather: WeatherSystem = null
var current_floor := 1
var floor_roots: Dictionary = {}
var built_floors: Dictionary = {}  # v0.13.1: andares construidos sob demanda
var title_layer: CanvasLayer = null
var selected_class_id := "espadachim"
var selected_race_id := "humano"
var race_buttons: Dictionary = {}
var name_edit: LineEdit = null
var class_desc: Label = null
var class_buttons: Dictionary = {}
var dialogue_index := 0
var autosave_timer := 0.0
var portal_ring: Node3D = null
var _rng := RandomNumberGenerator.new()

const NPC_INFO := {
	"mira": {"nome": "Mira, a Guia", "linhas": [
		"Bem-vindo(a) ao Vale do Despertar, o primeiro andar da torre de ETHERIA.",
		"Slimes e lobos rondam os campos. Toque em ATQ para golpear — toques seguidos formam combos!",
		"O portal ao norte leva à Floresta de Lúmen, mas o Guardião do Vale protege a passagem.",
		"Descanse na vila: seu HP e MP se recuperam fora de combate. E lembre — aqui, um dia dura 24 horas reais."]},
	"breno": {"nome": "Breno, o Ferreiro", "linhas": [
		"Quer deixar essa arma cantando? Aprimoro até +20 — e olha, se falhar, seu item fica intactinho.",
		"Presas de lobo e fragmentos de pedra são o pão de cada dia da forja. Traga que eu trabalho!"]},
	"lina": {"nome": "Lina, a Comerciante", "linhas": [
		"Poções, ervas, anéis brilhantes... tudo com preço de amiga, aventureiro(a)!",
		"Também compro o que você encontrar por aí. Gelatina de slime vende que é uma beleza!"]},
	"lia": {"nome": "Lia, a Sábia", "linhas": [
		"Bem-vindo(a) à Floresta de Lúmen, o segundo andar. A luz aqui tem vontade própria...",
		"Espíritos de Lúmen resistem a magia, mas são frágeis ao aço. Cogumelos e raposas, o contrário nem tanto.",
		"O Guardião da Floresta dorme na clareira ao nordeste. Só o acorde quando estiver pronto(a).",
		"Derrotando o Guardião, o portal ao norte da clareira abre para as Montanhas de Drakmor, o terceiro andar."]},
	"dalia": {"nome": "Dalia, Capitã da Mina", "linhas": [
		"Bem-vindo(a) às Montanhas de Drakmor, o terceiro andar. Aqui o vento morde — fique perto das lanternas.",
		"Lobos das neves rondam as encostas, golems guardam os veios e wyverns fazem ninho nas ruínas.",
		"Precisamos de cristais e minério de Drakmor. A caverna de cristal fica a oeste, cruzando a ponte do abismo.",
		"E cuidado com o Guardião de Drakmor no pico ao nordeste: ele telegrafa o sopro gelado e o golpe no chão. Saia da área marcada!"]},
	"borin": {"nome": "Borin, Ferreiro de Drakmor", "linhas": [
		"Forja quente, coração quente! Aprimoro até +20 — se falhar, seu item fica intactinho, palavra de ferreiro.",
		"Escamas de wyvern e minério de Drakmor são o ouro daqui. Traga que eu trabalho!"]},
	"sanna": {"nome": "Sanna, a Mercadora", "linhas": [
		"Poções, cristais, mantos quentinhos... tudo para sobreviver ao inverno de Drakmor!",
		"Também compro o que você encontrar: peles das neves e escamas de wyvern valem bem aqui."]},
	"amira": {"nome": "Amira, Guia do Oásis", "linhas": [
		"Bem-vindo(a) ao Deserto de Sahr, o quarto andar. Beba água, sombra é tesouro aqui.",
		"Escorpiões circulam antes de picar, múmias amaldiçoam de longe e vermes mergulham na areia — fique de olho no montinho!",
		"A pirâmide guarda cristais e bandagens antigas. O lago ao norte? Miragem... ou quase isso.",
		"O Guardião de Sahr, a esfinge de areia, espera na arena ao norte. Ele invoca tempestades em cone — saia da área marcada!"]},
	"karim": {"nome": "Karim, Ferreiro de Sahr", "linhas": [
		"Forja quente como o meio-dia! Aprimoro até +20 — se falhar, seu item fica intactinho.",
		"Bandagens antigas, carapaças e dentes de verme são o ouro daqui. Traga que eu trabalho!"]},
	"yasmin": {"nome": "Yasmin, a Mercadora", "linhas": [
		"Poções, tâmaras, cristais do deserto... tudo para atravessar Sahr sorrindo!",
		"Também compro o que você encontrar: ferrões e olhos de Sahr valem bem aqui."]},
	"lira": {"nome": "Lira, Guia das Palafitas", "linhas": [
		"Bem-vindo(a) ao Pântano das Sombras, o quinto andar. Fique nas passarelas e siga os lampiões.",
		"Sapos saltam e cospem veneno, espectros teleportam e crocodilos sombrios esperam na água negra — só os olhos de fora!",
		"Poças verdes borbulhantes envenenam: saia rápido ou tome um antídoto da Vó Ciça. Não é punição, é aviso.",
		"A Guardiã do Pântano, a bruxa-rainha sapo, espera na arena ao norte. Ela marca poças de veneno no chão — saia do círculo!"]},
	"bento": {"nome": "Bento, Ferreiro do Brejo", "linhas": [
		"Forja úmida, coração seco! Aprimoro até +20 — se falhar, seu item fica intactinho.",
		"Couro e dentes de crocodilo são o ouro daqui. Traga que eu trabalho!"]},
	"nina": {"nome": "Nina, a Mercadora", "linhas": [
		"Antídotos, lótus negra, cogumelos que brilham... tudo para atravessar o brejo sorrindo!",
		"Também compro o que você encontrar: bolsas de veneno e essências valem bem aqui."]},
	"cica": {"nome": "Vó Ciça, a Bruxa do Brejo", "linhas": [
		"Chega mais, criança... O caldeirão já sabia que você vinha. Hehe.",
		"Meu antídoto cura o veneno das poças e dos sapos na hora. Lótus negra e erva do pântano, é só juntar e fabricar.",
		"A Guardiã era minha irmã de brejo... Se for enfrentá-la, leve antídoto e não fique parado nas poças que ela marca!"]},
	"vera": {"nome": "Vera, Guia das Brasas", "linhas": [
		"Bem-vindo(a) às Terras de Ignis, o sexto andar. Fique nos caminhos de basalto e siga os lampiões.",
		"Salamandras cospem fogo e deixam poças de lava, golems de obsidiana telegrafam o golpe pesado e harpias mergulham do céu!",
		"O rio de lava queima quem atravessa fora das pontes — dano leve, mas constante. Use as pontes seguras!",
		"O Guardião de Ignis, o dragão de lava, espera na arena ao norte. Ele telegrafa o sopro de fogo e as poças — saia da área marcada!"]},
	"torin": {"nome": "Torin, Ferreiro de Ignis", "linhas": [
		"Forja quente como o coração da montanha! Aprimoro até +20 — se falhar, seu item fica intactinho.",
		"Obsidiana e núcleos de golem são o ouro daqui. Traga que eu trabalho!"]},
	"mila": {"nome": "Mila, a Mercadora", "linhas": [
		"Cristais de brasa, ervas de cinza, mantos de escama... tudo para atravessar Ignis sorrindo!",
		"Também compro o que você encontrar: escamas e penas de cinza valem bem aqui."]},
	"orun": {"nome": "Orun, Domador de Montarias", "linhas": [
		"Chega mais! No meu estábulo moram um cavalo valente e um lobo gigante bonzinho.",
		"Traga cristais de brasa e ervas de cinza para as selas, e os dois são seus — escolha o favorito no menu de pausa!",
		"Montado você corre 60% mais rápido em qualquer andar. Mas em combate eles somem: nada de lutar montado, hein?"]},
	"aurora": {"nome": "Aurora, Guia Celeste", "linhas": [
		"Bem-vindo(a) ao Arquipélago Celeste, o sétimo andar. Ilhas flutuantes sobre um mar de nuvens — siga as pontes de corda e as bandeirinhas!",
		"As correntes de vento nas pontes empurram de leve a favor do caminho. E se cair... o vento te devolve à ilha mais próxima, sem perder nada. Promessa de guia!",
		"Harpias celestes mergulham dos jardins e do ninho, golems de nuvem telegrafam o golpe e espíritos do vento sopram rajadas que empurram.",
		"O Guardião Celeste, o serafim de seis asas, paira na arena ao norte. Ele telegrafa o sopro de vento e os redemoinhos — saia da área marcada!"]},
	"icaro": {"nome": "Ícaro, Ferreiro Celeste", "linhas": [
		"Forja de fogo azul, coração leve! Aprimoro até +20 — se falhar, seu item fica intactinho.",
		"Penas celestes e núcleos de nuvem são o ouro daqui. Traga que eu trabalho!"]},
	"luma": {"nome": "Luma, a Mercadora", "linhas": [
		"Cristais celestes, ervas do vento, mantos de pena... tudo para atravessar o arquipélago sorrindo!",
		"Também compro o que você encontrar: penas e essências do vento valem bem aqui."]},
	"teo": {"nome": "Téo, o Astrônomo", "linhas": [
		"Shh... estou mapeando as correntes. Daqui do observatório dá para ver o portal do Andar 8 brilhando além da arena.",
		"Os cristais flutuantes a oeste guardam a luz do céu. Colete com cuidado — e não se preocupe com a queda, o vento é gentil aqui."]},
	"lysandra": {"nome": "Lysandra, Historiadora Fantasma", "linhas": [
		"Bem-vindo(a) ao Reino Esquecido, o oitavo andar. Eu sou Lysandra — historiadora, fantasma e, ao que parece, a única que ainda lembra de tudo.",
		"Cavaleiros espectrais patrulham as ruas e investem em linha reta; gárgulas pairam e telegrafam o golpe; magos caídos teleportam e amaldiçoam de longe.",
		"Leia as Tábuas de Memória espalhadas pelo reino: cada uma devolve um pedaço da nossa história — e a última fala do rei.",
		"O Rei Esquecido espera nas ruínas do trono, ao norte. Ele invoca a guarda e marca círculos de almas — saia da área marcada!"]},
	"aldric": {"nome": "Aldric, Ferreiro da Corte", "linhas": [
		"Forja fria, coração quente! Aprimoro até +20 — se falhar, seu item fica intactinho, palavra de fantasma.",
		"Essências espectrais e pedra de gárgula são o ouro daqui. Traga que eu trabalho!"]},
	"morgana": {"nome": "Morgana, Mercadora das Relíquias", "linhas": [
		"Cristais espectrais, ervas memoriais, mantos da corte... relíquias de um reino inteiro, preço de amiga!",
		"Também compro o que você encontrar: páginas perdidas e essências valem bem aqui."]},
	"elias": {"nome": "Elias, o Bibliotecário", "linhas": [
		"Shh... os livros estão dormindo. Eu guardo cada nome do reino nestas estantes — inclusive o que foi apagado.",
		"Os Arquivos Secretos ficam atrás da biblioteca, a oeste. Se for até lá, leia a tábua e volte para me contar."]},
	"vesper": {"nome": "Vesper, Guia do Abismo", "linhas": [
		"Bem-vindo(a) ao Domínio Abissal, o nono andar. Sua lanterna acendeu sozinha — ela sempre acende para quem chega vivo.",
		"Devoradores investem de boca aberta nas fendas; cultistas teleportam e amaldiçoam; bestas telegrafam o golpe pesado. Fique na luz quando puder.",
		"As zonas iluminadas — vila, santuário, cristais, cachoeiras e pontes — regeneram HP e MP devagar. Fora delas, sua lanterna mostra o caminho.",
		"O Senhor Abissal espera na arena ao norte. Ele invoca servos e marca zonas do vazio que puxam você para o centro — saia da área marcada!"]},
	"morvain": {"nome": "Morvain, Ferreiro de Obsidiana", "linhas": [
		"Forja violeta, coração quente! Aprimoro até +20 — se falhar, seu item fica intactinho, palavra de ferreiro.",
		"Garras abissais e pedra de obsidiana são o ouro daqui. Traga que eu trabalho!"]},
	"umbra": {"nome": "Umbra, Mercadora do Vazio", "linhas": [
		"Cristais violeta, ervas umbrais, mantos do abismo... tudo para atravessar a escuridão sorrindo!",
		"Também compro o que você encontrar: núcleos do vazio e selos umbrais valem bem aqui."]},
	"noctis": {"nome": "Noctis, Guardião da Lanterna", "linhas": [
		"Shh... a lanterna eterna está ouvindo. Eu guardo a chama do santuário desde antes da vila existir.",
		"O Santuário Umbral fica a oeste, atrás dos cristais. Se for até lá, descanse na luz e volte para me contar."]},
	"serena": {"nome": "Serena, Guia do Amanhecer", "linhas": [
		"Bem-vindo(a) ao Trono Celestial, o décimo e último andar. O céu daqui é um amanhecer eterno — e você chegou até ele.",
		"Sentinelas telegrafam o golpe nas pontes douradas, querubins mergulham e estrelas vivas teleportam lançando luz. Fique nas zonas do amanhecer para se recuperar.",
		"O Supremo Guardião do Trono espera na arena ao norte, sob a coroa flutuante. Ele invoca guardas e marca zonas radiantes — saia da área marcada!",
		"Depois dele, a torre é sua: título de Conquistador da Torre, celebração e New Game+ para rejogar mais forte, se quiser."]},
	"aurelio": {"nome": "Aurélio, Ferreiro Celestial", "linhas": [
		"Forja do amanhecer, coração radiante! Aprimoro até +20 — se falhar, seu item fica intactinho, palavra de ferreiro.",
		"Fragmentos de estrela e pedra dourada são o ouro daqui. Traga que eu trabalho!"]},
	"celina": {"nome": "Celina, Mercadora da Aurora", "linhas": [
		"Cristais da aurora, ervas do amanhecer, mantos do trono... tudo para celebrar o topo da torre sorrindo!",
		"Também compro o que você encontrar: penas de querubim e núcleos da aurora valem bem aqui."]},
	"orion": {"nome": "Orion, Astrônomo do Coro", "linhas": [
		"Shh... estou regendo as estrelas. Daqui do observatório dá para ver todos os dez andares brilhando lá embaixo.",
		"O Salão do Coro fica a sudoeste e o palácio, a sudeste. Se for até o observatório, volte para me contar o que viu."]},
	"tomas": {"nome": "Tomás, o Ancião", "linhas": [
		"Ah, um novo aventureiro... O Vale já viu muitos. Poucos passaram do Guardião.",
		"Explore com calma: baús escondidos, zonas novas para viagem rápida... a torre recompensa os curiosos."]},
}
const CHEST_PLAN := [
	["bau_vila", Vector3(-9, 0, 16), 60], ["bau_campos", Vector3(14, 0, 58), 90],
	["bau_bosque", Vector3(-64, 0, 2), 130], ["bau_prado", Vector3(64, 0, -8), 130],
	["bau_lago", Vector3(-58, 0, -52), 180], ["bau_ruinas", Vector3(60, 0, -50), 240],
]
const TRAVEL_POINTS_F2 := [
	["f2_acampamento", "🏕", "Acampamento de Lúmen", "Lia e a fogueira.", Vector3(500, 1, 58)],
	["f2_bosque", "🌲", "Bosque Luminoso", "Árvores que brilham.", Vector3(470, 1, 10)],
	["f2_rio", "🏞", "Rio de Lúmen", "Ponte sobre águas luminosas.", Vector3(548, 1, -8)],
	["f2_cogumelos", "🍄", "Campo de Cogumelos", "Esporos brilhantes.", Vector3(448, 1, -34)],
	["f2_ruinas", "🏛", "Ruínas de Lúmen", "Pilares com runas de luz.", Vector3(462, 1, -54)],
	["f2_clareira", "🌿", "Clareira do Guardião", "Território do elite.", Vector3(530, 1, -42)],
]
const CHEST_PLAN_F2 := [
	["bau_f2_acampamento", Vector3(493, 0, 48), 160],
	["bau_f2_rio", Vector3(556, 0, 18), 220],
	["bau_f2_ruinas", Vector3(462, 0, -62), 320],
]
const TRAVEL_POINTS_F3 := [
	["f3_acampamento", "⛏", "Acampamento da Mina", "Dalia, Borin e Sanna.", Vector3(1000, 1, 60)],
	["f3_encosta", "🏔", "Encostas de Drakmor", "Lobos das neves e pinheiros.", Vector3(966, 1, 16)],
	["f3_mina", "⛏", "Mina de Drakmor", "Veios de minério azulado.", Vector3(1050, 1, 34)],
	["f3_rio", "🧊", "Ponte do Rio Gelado", "Gelo, lanternas e vento.", Vector3(1044, 1, -6)],
	["f3_caverna", "💎", "Caverna de Cristal", "Cristais sob a montanha.", Vector3(946, 1, -30)],
	["f3_ruinas", "🐉", "Ruínas do Dragão", "Estatua antiga e runas.", Vector3(970, 1, -50)],
	["f3_pico", "❄", "Pico do Guardião", "Território do elite.", Vector3(1034, 1, -42)],
]
const CHEST_PLAN_F3 := [
	["bau_f3_acampamento", Vector3(991, 0, 44), 380],
	["bau_f3_caverna", Vector3(949, 0, -37), 520],
	["bau_f3_ruinas", Vector3(970, 0, -62), 680],
	["bau_f3_pico", Vector3(1046, 0, -66), 820],
]
const TRAVEL_POINTS_F4 := [
	["f4_oasis", "🌴", "Vila do Oásis", "Amira, Karim e Yasmin.", Vector3(1500, 1, 60)],
	["f4_dunas", "🏜", "Dunas de Sahr", "Escorpiões e calor.", Vector3(1460, 1, 14)],
	["f4_palmeiral", "🌴", "Palmeiral", "Tâmaras e sombra boa.", Vector3(1544, 1, 30)],
	["f4_piramide", "🔺", "Ruínas da Pirâmide", "Múmias guardiãs.", Vector3(1546, 1, -16)],
	["f4_canion", "🧱", "Cânion de Arenito", "Cristais e vermes.", Vector3(1450, 1, -30)],
	["f4_miragem", "💧", "Lago de Miragem", "Brilha sem ter água.", Vector3(1490, 1, -42)],
	["f4_arena", "🌞", "Arena do Guardião", "Território da esfinge.", Vector3(1508, 1, -46)],
]
const CHEST_PLAN_F4 := [
	["bau_f4_oasis", Vector3(1491, 0, 44), 480],
	["bau_f4_piramide", Vector3(1546, 0, -14), 700],
	["bau_f4_canion", Vector3(1450, 0, -52), 860],
	["bau_f4_arena", Vector3(1520, 0, -70), 1050],
]
const TRAVEL_POINTS_F5 := [
	["f5_vila", "🛖", "Vila das Palafitas", "Lira, Bento e Nina.", Vector3(2000, 1, 60)],
	["f5_cogumelos", "🍄", "Bosque de Cogumelos", "Cogumelos que brilham.", Vector3(1958, 1, 24)],
	["f5_lago", "🪷", "Lago Negro", "Lótus negra e crocodilos.", Vector3(2036, 1, 34)],
	["f5_bruxa", "🧪", "Cabana da Bruxa", "Vó Ciça e o caldeirão.", Vector3(1952, 1, -20)],
	["f5_templo", "🏛", "Templo Afundado", "Estátuas de sapo e runas.", Vector3(2046, 1, -18)],
	["f5_pocos", "☠", "Poços de Veneno", "Borbulham verde. Cuidado!", Vector3(1994, 1, -40)],
	["f5_arena", "🐸", "Arena da Guardiã", "Território da rainha sapo.", Vector3(2008, 1, -46)],
]
const CHEST_PLAN_F5 := [
	["bau_f5_vila", Vector3(1991, 0, 44), 620],
	["bau_f5_cogumelos", Vector3(1958, 0, 8), 820],
	["bau_f5_templo", Vector3(2046, 0, -16), 1050],
	["bau_f5_arena", Vector3(2020, 0, -70), 1300],
]
const TRAVEL_POINTS_F6 := [
	["f6_cidade", "🌋", "Cidade de Obsidiana", "Vera, Torin, Mila e Orun.", Vector3(2500, 1, 60)],
	["f6_cinzas", "🌫", "Campos de Cinzas", "Ervas de cinza e salamandras.", Vector3(2458, 1, 24)],
	["f6_forja", "🔥", "Grande Forja", "Fornalha monumental.", Vector3(2544, 1, 32)],
	["f6_ninho", "🐉", "Ninho do Dragão", "Ovos quentes e harpias.", Vector3(2452, 1, -22)],
	["f6_agulhas", "🖤", "Agulhas de Obsidiana", "Cristais de brasa.", Vector3(2546, 1, -20)],
	["f6_rio", "🌋", "Rio de Lava", "Pontes seguras de basalto.", Vector3(2500, 1, 12)],
	["f6_arena", "🐲", "Arena do Guardião", "Território do dragão de lava.", Vector3(2508, 1, -46)],
]
const CHEST_PLAN_F6 := [
	["bau_f6_cidade", Vector3(2491, 0, 44), 780],
	["bau_f6_cinzas", Vector3(2458, 0, 8), 1000],
	["bau_f6_agulhas", Vector3(2546, 0, -18), 1280],
	["bau_f6_arena", Vector3(2520, 0, -70), 1550],
]
const TRAVEL_POINTS_F7 := [
	["f7_vila", "☁", "Vila Celeste", "Aurora, Ícaro e Luma.", Vector3(3000, 1, 58)],
	["f7_correntes", "💨", "Ilha das Correntes", "Encruzilhada das pontes.", Vector3(3000, 1, 14)],
	["f7_jardins", "🌸", "Jardins do Vento", "Flores e cata-ventos.", Vector3(2952, 1, 16)],
	["f7_observatorio", "🔭", "Observatório Celeste", "Téo e o telescópio.", Vector3(3048, 1, 16)],
	["f7_cristais", "💎", "Cristais Flutuantes", "Cristal-mãe e satélites.", Vector3(2952, 1, -34)],
	["f7_ninho", "🪶", "Ninho das Harpias", "Ovos celestes e penas.", Vector3(3048, 1, -34)],
	["f7_arena", "🌟", "Arena do Guardião", "Território do serafim.", Vector3(3008, 1, -52)],
]
const CHEST_PLAN_F7 := [
	["bau_f7_vila", Vector3(2991, 0, 44), 900],
	["bau_f7_observatorio", Vector3(3056, 0, 6), 1150],
	["bau_f7_cristais", Vector3(2946, 0, -40), 1450],
	["bau_f7_arena", Vector3(3018, 0, -72), 1800],
]
const TRAVEL_POINTS_F8 := [
	["f8_praca", "⛲", "Praça da Fonte", "Lysandra, Aldric e Morgana.", Vector3(3500, 1, 56)],
	["f8_ruas", "👻", "Ruas Assombradas", "Casas partidas e estandartes.", Vector3(3500, 1, 16)],
	["f8_biblioteca", "📚", "Biblioteca Esquecida", "Elias e os livros dormindo.", Vector3(3450, 1, 18)],
	["f8_cemiterio", "🪦", "Cemitério Memorial", "A chama da memória.", Vector3(3550, 1, 18)],
	["f8_arquivos", "📜", "Arquivos Secretos", "O nome apagado do rei.", Vector3(3450, 1, -30)],
	["f8_castelo", "🏰", "Castelo Partido", "Gárgulas vigiam o pátio.", Vector3(3550, 1, -30)],
	["f8_trono", "👑", "Ruínas do Trono", "Território do Rei Esquecido.", Vector3(3500, 1, -44)],
]
const CHEST_PLAN_F8 := [
	["bau_f8_praca", Vector3(3491, 0, 44), 1050],
	["bau_f8_biblioteca", Vector3(3442, 0, 6), 1350],
	["bau_f8_arquivos", Vector3(3444, 0, -40), 1700],
	["bau_f8_trono", Vector3(3512, 0, -72), 2100],
]
const TRAVEL_POINTS_F9 := [
	["f9_vila", "🏮", "Vila das Sombras", "Vesper, Morvain e Umbra.", Vector3(4000, 1, 56)],
	["f9_fendas", "🌀", "Fendas do Vazio", "Devoradores rondam as fendas.", Vector3(4000, 1, 16)],
	["f9_cristais", "💎", "Cristais Violeta", "Noctis e o cristal-mãe.", Vector3(3950, 1, 18)],
	["f9_cachoeiras", "🌊", "Cachoeiras Invertidas", "A água sobe para o céu.", Vector3(4050, 1, 18)],
	["f9_santuario", "🏮", "Santuário Umbral", "A lanterna eterna.", Vector3(3950, 1, -30)],
	["f9_pontes", "🌉", "Pontes de Obsidiana", "Sobre o abismo sem fundo.", Vector3(4050, 1, -30)],
	["f9_arena", "👁", "Arena Abissal", "Território do Senhor Abissal.", Vector3(4000, 1, -44)],
]
const CHEST_PLAN_F9 := [
	["bau_f9_vila", Vector3(3991, 0, 44), 1220],
	["bau_f9_cristais", Vector3(3942, 0, 6), 1560],
	["bau_f9_santuario", Vector3(3944, 0, -40), 1960],
	["bau_f9_arena", Vector3(4012, 0, -72), 2420],
]
const TRAVEL_POINTS_F10 := [
	["f10_vila", "🌅", "Vila do Amanhecer", "Serena, Aurélio e Celina.", Vector3(4500, 1, 56)],
	["f10_pontes", "🌉", "Pontes Douradas", "Encruzilhada dos arcos dourados.", Vector3(4500, 1, 16)],
	["f10_jardim", "⭐", "Jardim das Estrelas", "Flores-estrela e cristal-mãe.", Vector3(4450, 1, 18)],
	["f10_observatorio", "🔭", "Observatório Celestial", "Orion e o telescópio.", Vector3(4550, 1, 18)],
	["f10_coro", "🎵", "Salão do Coro", "Órgão dourado e sinos.", Vector3(4450, 1, -30)],
	["f10_palacio", "🏰", "Palácio Celestial", "Cúpula do amanhecer sobre as nuvens.", Vector3(4550, 1, -30)],
	["f10_arena", "👑", "Arena do Trono", "Território do Supremo Guardião.", Vector3(4500, 1, -44)],
]
const CHEST_PLAN_F10 := [
	["bau_f10_vila", Vector3(4491, 0, 44), 1400],
	["bau_f10_jardim", Vector3(4442, 0, 6), 1780],
	["bau_f10_coro", Vector3(4444, 0, -40), 2240],
	["bau_f10_arena", Vector3(4512, 0, -72), 2760],
]
## Zonas de exploracao das missoes (id da missao, alvo, posicao, raio).
const EXPLORE_POINTS := [
	["m5_ruinas", "ruinas_nordeste", Vector3(60, 0, -50), 18.0],
	["s8_caverna", "caverna_cristal", Vector3(946, 0, -30), 16.0],
	["s10_miragem", "lago_miragem", Vector3(1490, 0, -50), 16.0],
	["s12_templo", "templo_afundado", Vector3(2046, 0, -32), 17.0],
	["s15_ninho", "ninho_dragao", Vector3(2452, 0, -30), 17.0],
	["s17_observatorio", "observatorio_celeste", Vector3(3048, 0, 16), 17.0],
	["s18_arquivos", "arquivos_secretos", Vector3(3450, 0, -30), 17.0],
	["s20_santuario", "santuario_umbral", Vector3(3950, 0, -30), 17.0],
	["s22_observatorio", "observatorio_trono", Vector3(4550, 0, 18), 17.0],
]
const TRAVEL_POINTS := [
	["vila", "🏠", "Vila do Despertar", "O coração do Andar 1.", Vector3(0, 1, 14)],
	["campos_sul", "🌾", "Campos do Sul", "Fazendas e slimes mansos.", Vector3(0, 1, 58)],
	["bosque_oeste", "🌸", "Bosque das Cerejeiras", "Pétalas ao vento.", Vector3(-64, 1, 8)],
	["prado_leste", "🌻", "Prado do Leste", "Moinho e rio sereno.", Vector3(64, 1, 0)],
	["lago_noroeste", "🏖", "Lago Sereno", "Águas calmas ao noroeste.", Vector3(-58, 1, -52)],
	["ruinas_nordeste", "🏛", "Ruínas Antigas", "Ecos de outra era.", Vector3(60, 1, -50)],
	["portal", "🌀", "Portal do Andar 2", "Guardado pelo Guardião do Vale.", Vector3(0, 1, -28)],
]
const NPC_LINES := [
	"Bem-vindo(a) ao Vale do Despertar, o primeiro andar da torre de ETHERIA.",
	"Slimes e lobos rondam os campos. Toque em ATQ para golpear — toques seguidos formam combos!",
	"O portal ao norte leva à Floresta de Lúmen, mas o Guardião do Vale protege a passagem.",
	"Descanse na vila: seu HP e MP se recuperam fora de combate. E lembre — aqui, um dia dura 24 horas reais.",
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	GameData.load_all()
	day_cycle = DayCycle.new()
	add_child(day_cycle)
	camera = Camera3D.new()
	camera.fov = 62.0
	camera.far = 460.0
	add_child(camera)
	# v0.13.1 (correcao de abertura no celular): constroi SO o Andar 1
	# no boot. Antes os 6 andares + 103 inimigos eram construidos antes
	# do titulo (~21 mil nos), o que podia derrubar o app ao abrir.
	# Os demais andares sao construidos sob demanda (_ensure_floor)
	# ao viajar pelo portal ou continuar um save naquele andar.
	_ensure_floor(1)
	weather = WeatherSystem.new()
	add_child(weather)
	portal_ring = find_child("PortalRing", true, false)
	_apply_floor_visibility()
	_show_title()
	# Camera de vitrine atras do titulo
	camera.position = Vector3(10, 6, 30)
	camera.look_at(Vector3(0, 2, 0))

## Constroi um andar (mundo + inimigos + baus + coleta) na primeira
## vez que ele e necessario; chamadas seguintes nao fazem nada.
func _ensure_floor(floor_id: int) -> void:
	if built_floors.has(floor_id):
		return
	built_floors[floor_id] = true
	match floor_id:
		2:
			floor2_info = Floor2Builder.build(self)
			floor_roots[2] = floor2_info["root"]
		3:
			floor3_info = Floor3Builder.build(self)
			floor_roots[3] = floor3_info["root"]
		4:
			floor4_info = Floor4Builder.build(self)
			floor_roots[4] = floor4_info["root"]
		5:
			floor5_info = Floor5Builder.build(self)
			floor_roots[5] = floor5_info["root"]
		6:
			floor6_info = Floor6Builder.build(self)
			floor_roots[6] = floor6_info["root"]
		7:
			floor7_info = Floor7Builder.build(self)
			floor_roots[7] = floor7_info["root"]
		8:
			floor8_info = Floor8Builder.build(self)
			floor_roots[8] = floor8_info["root"]
		9:
			floor9_info = Floor9Builder.build(self)
			floor_roots[9] = floor9_info["root"]
		10:
			floor10_info = Floor10Builder.build(self)
			floor_roots[10] = floor10_info["root"]
		_:
			world_info = WorldBuilder.build(self)
			floor_roots[1] = find_child("ValeDoDespertar", true, false)
	_spawn_enemies(floor_id)
	_spawn_chests(floor_id)
	_spawn_gather_nodes(floor_id)
	_apply_floor_visibility()

func _spawn_enemies(floor_id: int) -> void:
	if floor_id == 1:
		# Zonas do mapa expandido: campos, bosque, prado, lago, ruinas, portal.
		# [id, posicao, nivel da zona] — perto da vila e facil p/ personagem
		# novo; longe/ruinas mais forte; Guardiao elite Nv. 8 (v0.4.1).
		var plan := [
			["slime", Vector3(-10, 1, -8), 1], ["slime", Vector3(9, 1, -14), 1],
			["slime", Vector3(-16, 1, 2), 1], ["slime", Vector3(15, 1, 20), 2],
			["slime", Vector3(-6, 1, -22), 2], ["slime", Vector3(-38, 1, 34), 2],
			["slime", Vector3(44, 1, 34), 3], ["slime", Vector3(62, 1, -6), 3],
			["slime", Vector3(-52, 1, -38), 3], ["slime", Vector3(20, 1, 58), 2],
			["lobo", Vector3(18, 1, -6), 3], ["lobo", Vector3(-20, 1, -16), 3],
			["lobo", Vector3(24, 1, 12), 4], ["lobo", Vector3(-14, 1, 26), 4],
			["lobo", Vector3(-58, 1, 22), 5], ["lobo", Vector3(80, 1, 8), 5],
			["lobo", Vector3(56, 1, -42), 5], ["guardiao_vale", Vector3(0, 1, -27), 8],
		]
		for entry in plan:
			var enemy := Enemy.new()
			add_child(enemy)
			enemy.setup(GameData.enemy_by_id(entry[0]), self, entry[1], int(entry[2]))
			enemies.append(enemy)
	if floor_id == 2:
		# Andar 2 — Floresta de Lumen (deslocado +500 no X): niveis 9-14.
		var plan2 := [
			["espirito_lumen", Vector3(-18, 1, 34), 9], ["espirito_lumen", Vector3(14, 1, 28), 9],
			["espirito_lumen", Vector3(-30, 1, 4), 10], ["espirito_lumen", Vector3(24, 1, -2), 10],
			["espirito_lumen", Vector3(-12, 1, -26), 11], ["espirito_lumen", Vector3(34, 1, -34), 11],
			["cogumelo_brilhante", Vector3(-46, 1, -28), 10], ["cogumelo_brilhante", Vector3(-58, 1, -40), 11],
			["cogumelo_brilhante", Vector3(-38, 1, -44), 11], ["cogumelo_brilhante", Vector3(18, 1, -48), 12],
			["cogumelo_brilhante", Vector3(-64, 1, -18), 12],
			["raposa_musgo", Vector3(38, 1, 22), 11], ["raposa_musgo", Vector3(-42, 1, 18), 11],
			["raposa_musgo", Vector3(62, 1, -24), 12], ["raposa_musgo", Vector3(-24, 1, -52), 12],
			["raposa_musgo", Vector3(8, 1, -62), 13],
			["guardiao_floresta", Vector3(30, 1, -56), 14],
		]
		for entry in plan2:
			var enemy2 := Enemy.new()
			add_child(enemy2)
			enemy2.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor2Builder.OFFSET, int(entry[2]), 2)
			enemies.append(enemy2)
	if floor_id == 3:
		# Andar 3 — Montanhas de Drakmor (deslocado +1000 no X): niveis 15-20.
		var plan3 := [
			["lobo_neve", Vector3(-24, 1, 34), 15], ["lobo_neve", Vector3(20, 1, 30), 15],
			["lobo_neve", Vector3(-36, 1, 8), 16], ["lobo_neve", Vector3(28, 1, 12), 16],
			["lobo_neve", Vector3(-18, 1, -18), 16], ["lobo_neve", Vector3(12, 1, -28), 17],
			["golem_gelo", Vector3(54, 1, 22), 16], ["golem_gelo", Vector3(-52, 1, -16), 17],
			["golem_gelo", Vector3(62, 1, -22), 17], ["golem_gelo", Vector3(-14, 1, -44), 18],
			["golem_gelo", Vector3(20, 1, -48), 18],
			["wyvern_jovem", Vector3(-38, 1, -48), 17], ["wyvern_jovem", Vector3(56, 1, -40), 18],
			["wyvern_jovem", Vector3(-62, 1, 22), 17], ["wyvern_jovem", Vector3(8, 1, -64), 19],
			["wyvern_jovem", Vector3(48, 1, 52), 16],
			["guardiao_drakmor", Vector3(34, 1, -58), 20],
		]
		for entry in plan3:
			var enemy3 := Enemy.new()
			add_child(enemy3)
			enemy3.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor3Builder.OFFSET, int(entry[2]), 3)
			enemies.append(enemy3)
	if floor_id == 4:
		# Andar 4 — Deserto de Sahr (deslocado +1500 no X): niveis 21-25.
		var plan4 := [
			["escorpiao_areia", Vector3(-26, 1, 36), 21], ["escorpiao_areia", Vector3(24, 1, 32), 21],
			["escorpiao_areia", Vector3(-40, 1, 12), 22], ["escorpiao_areia", Vector3(44, 1, 42), 22],
			["escorpiao_areia", Vector3(-16, 1, -12), 22], ["escorpiao_areia", Vector3(30, 1, -8), 23],
			["mumia_guardia", Vector3(36, 1, -18), 22], ["mumia_guardia", Vector3(56, 1, -20), 23],
			["mumia_guardia", Vector3(46, 1, -44), 24], ["mumia_guardia", Vector3(-34, 1, -44), 23],
			["mumia_guardia", Vector3(18, 1, -36), 23],
			["verme_dunas", Vector3(-50, 1, -30), 23], ["verme_dunas", Vector3(-52, 1, 24), 22],
			["verme_dunas", Vector3(58, 1, 14), 23], ["verme_dunas", Vector3(-8, 1, -38), 24],
			["verme_dunas", Vector3(24, 1, -52), 25],
			["guardiao_sahr", Vector3(8, 1, -62), 25],
		]
		for entry in plan4:
			var enemy4 := Enemy.new()
			add_child(enemy4)
			enemy4.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor4Builder.OFFSET, int(entry[2]), 4)
			enemies.append(enemy4)
	if floor_id == 5:
		# Andar 5 — Pantano das Sombras (deslocado +2000 no X): niveis 26-30.
		var plan5 := [
			["sapo_venenoso", Vector3(-26, 1, 38), 26], ["sapo_venenoso", Vector3(24, 1, 36), 26],
			["sapo_venenoso", Vector3(-44, 1, 10), 27], ["sapo_venenoso", Vector3(36, 1, 44), 27],
			["sapo_venenoso", Vector3(-16, 1, -14), 27], ["sapo_venenoso", Vector3(28, 1, -12), 28],
			["espectro_pantano", Vector3(-52, 1, -36), 28], ["espectro_pantano", Vector3(38, 1, -22), 28],
			["espectro_pantano", Vector3(56, 1, -42), 29], ["espectro_pantano", Vector3(-36, 1, -46), 28],
			["espectro_pantano", Vector3(16, 1, -34), 29],
			["crocodilo_sombrio", Vector3(44, 1, 26), 27], ["crocodilo_sombrio", Vector3(52, 1, 18), 28],
			["crocodilo_sombrio", Vector3(-58, 1, -4), 28], ["crocodilo_sombrio", Vector3(60, 1, -8), 29],
			["crocodilo_sombrio", Vector3(-24, 1, -58), 29],
			["guardia_pantano", Vector3(8, 1, -62), 30],
		]
		for entry in plan5:
			var enemy5 := Enemy.new()
			add_child(enemy5)
			enemy5.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor5Builder.OFFSET, int(entry[2]), 5)
			enemies.append(enemy5)
	if floor_id == 6:
		# Andar 6 — Terras de Ignis (deslocado +2500 no X): niveis 31-35.
		var plan6 := [
			["salamandra_lava", Vector3(-26, 1, 38), 31], ["salamandra_lava", Vector3(24, 1, 36), 31],
			["salamandra_lava", Vector3(-44, 1, 10), 32], ["salamandra_lava", Vector3(36, 1, 44), 32],
			["salamandra_lava", Vector3(-16, 1, -14), 32], ["salamandra_lava", Vector3(28, 1, -12), 33],
			["golem_obsidiana", Vector3(46, 1, -24), 33], ["golem_obsidiana", Vector3(-52, 1, -38), 33],
			["golem_obsidiana", Vector3(56, 1, -42), 34], ["golem_obsidiana", Vector3(-36, 1, -46), 33],
			["golem_obsidiana", Vector3(16, 1, -36), 34],
			["harpia_cinzas", Vector3(-48, 1, -24), 32], ["harpia_cinzas", Vector3(52, 1, 14), 33],
			["harpia_cinzas", Vector3(-58, 1, -6), 33], ["harpia_cinzas", Vector3(60, 1, -10), 34],
			["harpia_cinzas", Vector3(-24, 1, -58), 34],
			["guardiao_ignis", Vector3(8, 1, -62), 35],
		]
		for entry in plan6:
			var enemy6 := Enemy.new()
			add_child(enemy6)
			enemy6.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor6Builder.OFFSET, int(entry[2]), 6)
			enemies.append(enemy6)

	if floor_id == 7:
		# Andar 7 — Arquipelago Celeste (+3000 no X): niveis 36-40,
		# espalhados pelas ilhas (vila segura, sem inimigos).
		var plan7 := [
			["harpia_celeste", Vector3(-52, 1, 20), 36],
			["harpia_celeste", Vector3(-42, 1, 10), 37],
			["harpia_celeste", Vector3(-8, 1, 18), 36],
			["harpia_celeste", Vector3(44, 1, -28), 38],
			["harpia_celeste", Vector3(54, 1, -38), 39],
			["harpia_celeste", Vector3(48, 1, -24), 38],
			["golem_nuvem", Vector3(8, 1, 10), 37],
			["golem_nuvem", Vector3(42, 1, 10), 37],
			["golem_nuvem", Vector3(54, 1, 22), 38],
			["golem_nuvem", Vector3(-42, 1, -30), 38],
			["golem_nuvem", Vector3(4, 1, -24), 39],
			["espirito_vento", Vector3(-48, 1, 24), 36],
			["espirito_vento", Vector3(48, 1, 26), 37],
			["espirito_vento", Vector3(-54, 1, -38), 38],
			["espirito_vento", Vector3(40, 1, -36), 38],
			["espirito_vento", Vector3(-6, 1, -32), 39],
			["guardiao_celeste", Vector3(8, 1, -64), 40],
		]
		for entry in plan7:
			var enemy7 := Enemy.new()
			add_child(enemy7)
			enemy7.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor7Builder.OFFSET,
				int(entry[2]), 7)
			enemies.append(enemy7)

	if floor_id == 8:
		# Andar 8 — Reino Esquecido (+3500 no X): niveis 41-45,
		# espalhados pelas ruas/zonas (praca segura, sem inimigos).
		var plan8 := [
			["cavaleiro_espectral", Vector3(-8, 1, 24), 41],
			["cavaleiro_espectral", Vector3(8, 1, 8), 42],
			["cavaleiro_espectral", Vector3(-30, 1, 16), 42],
			["cavaleiro_espectral", Vector3(30, 1, 16), 43],
			["cavaleiro_espectral", Vector3(-8, 1, -20), 43],
			["cavaleiro_espectral", Vector3(8, 1, -36), 44],
			["gargula_reino", Vector3(-44, 1, 6), 42],
			["gargula_reino", Vector3(44, 1, 6), 43],
			["gargula_reino", Vector3(50, 1, -18), 44],
			["gargula_reino", Vector3(-50, 1, -42), 44],
			["gargula_reino", Vector3(0, 1, -30), 43],
			["mago_caido", Vector3(-56, 1, 26), 42],
			["mago_caido", Vector3(56, 1, 26), 43],
			["mago_caido", Vector3(-42, 1, -24), 44],
			["mago_caido", Vector3(42, 1, -42), 44],
			["mago_caido", Vector3(-16, 1, -44), 44],
			["rei_esquecido", Vector3(0, 1, -58), 45],
		]
		for entry in plan8:
			var enemy8 := Enemy.new()
			add_child(enemy8)
			enemy8.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor8Builder.OFFSET,
				int(entry[2]), 8)
			enemies.append(enemy8)

	if floor_id == 9:
		# Andar 9 — Dominio Abissal (+4000 no X): niveis 46-50,
		# espalhados pelas fendas/zonas (vila iluminada, sem inimigos).
		var plan9 := [
			["devorador_vazio", Vector3(-8, 1, 24), 46],
			["devorador_vazio", Vector3(8, 1, 8), 47],
			["devorador_vazio", Vector3(-30, 1, 16), 47],
			["devorador_vazio", Vector3(30, 1, 16), 48],
			["devorador_vazio", Vector3(-8, 1, -20), 48],
			["devorador_vazio", Vector3(8, 1, -36), 49],
			["besta_abissal", Vector3(-44, 1, 6), 47],
			["besta_abissal", Vector3(44, 1, 6), 48],
			["besta_abissal", Vector3(50, 1, -18), 49],
			["besta_abissal", Vector3(-50, 1, -42), 49],
			["besta_abissal", Vector3(0, 1, -30), 48],
			["cultista_umbral", Vector3(-56, 1, 26), 47],
			["cultista_umbral", Vector3(56, 1, 26), 48],
			["cultista_umbral", Vector3(-42, 1, -24), 49],
			["cultista_umbral", Vector3(42, 1, -42), 49],
			["cultista_umbral", Vector3(-16, 1, -44), 49],
			["senhor_abissal", Vector3(0, 1, -58), 50],
		]
		for entry in plan9:
			var enemy9 := Enemy.new()
			add_child(enemy9)
			enemy9.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor9Builder.OFFSET,
				int(entry[2]), 9)
			enemies.append(enemy9)

	if floor_id == 10:
		# Andar 10 — Trono Celestial (+4500 no X): niveis 51-55,
		# espalhados pelas pontes/zonas (vila do amanhecer segura).
		var plan10 := [
			["sentinela_celestial", Vector3(-8, 1, 24), 51],
			["sentinela_celestial", Vector3(8, 1, 8), 52],
			["sentinela_celestial", Vector3(-30, 1, 16), 52],
			["sentinela_celestial", Vector3(30, 1, 16), 53],
			["sentinela_celestial", Vector3(-8, 1, -20), 53],
			["sentinela_celestial", Vector3(8, 1, -36), 54],
			["querubim_guardiao", Vector3(-44, 1, 6), 52],
			["querubim_guardiao", Vector3(44, 1, 6), 53],
			["querubim_guardiao", Vector3(50, 1, -18), 54],
			["querubim_guardiao", Vector3(-50, 1, -42), 54],
			["querubim_guardiao", Vector3(0, 1, -30), 53],
			["estrela_viva", Vector3(-56, 1, 26), 52],
			["estrela_viva", Vector3(56, 1, 26), 53],
			["estrela_viva", Vector3(-42, 1, -24), 54],
			["estrela_viva", Vector3(42, 1, -42), 54],
			["estrela_viva", Vector3(-16, 1, -44), 54],
			["supremo_guardiao_trono", Vector3(0, 1, -58), 55],
		]
		for entry in plan10:
			var enemy10 := Enemy.new()
			add_child(enemy10)
			enemy10.setup(GameData.enemy_by_id(entry[0]), self,
				(entry[1] as Vector3) + Floor10Builder.OFFSET,
				int(entry[2]), 10)
			enemies.append(enemy10)

func _spawn_chests(floor_id: int) -> void:
	var plan: Array = [CHEST_PLAN, CHEST_PLAN_F2, CHEST_PLAN_F3,
		CHEST_PLAN_F4, CHEST_PLAN_F5, CHEST_PLAN_F6,
		CHEST_PLAN_F7, CHEST_PLAN_F8, CHEST_PLAN_F9,
		CHEST_PLAN_F10][floor_id - 1]
	for entry in plan:
		var chest := Node3D.new()
		chest.name = str(entry[0])
		chest.position = entry[1]
		add_child(chest)
		Prim.box_m(chest, Vector3(0.95, 0.55, 0.65), Vector3(0, 0.28, 0),
			Prim.tex_mat("wood_planks", Color(0.85, 0.6, 0.35), Vector2(1.5, 1)))
		var lid := Prim.box_m(chest, Vector3(1.0, 0.28, 0.7), Vector3(0, 0.68, 0),
			Prim.tex_mat("wood_planks", Color(0.7, 0.45, 0.25), Vector2(1.5, 1)))
		lid.name = "Tampa"
		Prim.box_m(chest, Vector3(0.18, 0.3, 0.08), Vector3(0, 0.52, 0.36),
			Prim.gloss_mat(Color(0.95, 0.78, 0.3), 0.25, 0.7, 0.5))
		Prim.sphere(chest, 0.09, Vector3(0, 0.95, 0), Color(1, 0.85, 0.35), 0.9)
		Prim.soft_disc(chest, 0.65, Vector3(0, 0.03, 0), 0.24)
		Prim.label3d(chest, "Baú", Vector3(0, 1.45, 0), Color(1, 0.88, 0.5), 44)
		chests.append({"id": str(entry[0]), "node": chest, "lid": lid,
			"moedas": int(entry[2]),
			"andar": 10 if str(entry[0]).begins_with("bau_f10") \
				else 9 if str(entry[0]).begins_with("bau_f9") \
				else 8 if str(entry[0]).begins_with("bau_f8") \
				else 7 if str(entry[0]).begins_with("bau_f7") \
				else 6 if str(entry[0]).begins_with("bau_f6") \
				else 5 if str(entry[0]).begins_with("bau_f5") \
				else 4 if str(entry[0]).begins_with("bau_f4") \
				else 3 if str(entry[0]).begins_with("bau_f3") \
				else 2 if str(entry[0]).begins_with("bau_f2") else 1})

func _refresh_chests() -> void:
	if player == null:
		return
	var opened: Array = player.state.get("baus_abertos", [])
	for chest in chests:
		var is_open := str(chest["id"]) in opened
		(chest["lid"] as Node3D).rotation.x = deg_to_rad(-62) if is_open else 0.0
		(chest["lid"] as Node3D).position.y = 0.82 if is_open else 0.68

## Nos de coleta (v0.8.0 a v0.14.0): rochas/arvores/ervas/cristais/
## cactos/cogumelos/obsidiana/nuvens organizados por zona (1-7).
const GATHER_PLAN := [
	["rocha", Vector3(-24, 0, -18), 1], ["rocha", Vector3(34, 0, 26), 1],
	["rocha", Vector3(58, 0, -44), 1], ["rocha", Vector3(-52, 0, -46), 1],
	["arvore", Vector3(-58, 0, 14), 1], ["arvore", Vector3(-70, 0, -6), 1],
	["arvore", Vector3(66, 0, 18), 1], ["arvore", Vector3(18, 0, 66), 1],
	["erva", Vector3(-14, 0, 34), 1], ["erva", Vector3(26, 0, 48), 1],
	["erva", Vector3(-64, 0, -34), 1], ["erva", Vector3(52, 0, -18), 1],
	["erva", Vector3(8, 0, -20), 1],
	["rocha", Vector3(462, 0, -48), 2], ["rocha", Vector3(556, 0, -30), 2],
	["arvore_lumen", Vector3(474, 0, 22), 2], ["arvore_lumen", Vector3(532, 0, 34), 2],
	["arvore_lumen", Vector3(486, 0, -22), 2],
	["erva_lumen", Vector3(492, 0, 44), 2], ["erva_lumen", Vector3(452, 0, -28), 2],
	["erva_lumen", Vector3(544, 0, 6), 2], ["erva_lumen", Vector3(512, 0, -40), 2],
	["rocha_drakmor", Vector3(1054, 0, 26), 3], ["rocha_drakmor", Vector3(972, 0, 24), 3],
	["rocha_drakmor", Vector3(1026, 0, -18), 3], ["rocha_drakmor", Vector3(1062, 0, -34), 3],
	["cristal_drakmor_no", Vector3(948, 0, -24), 3],
	["cristal_drakmor_no", Vector3(952, 0, -36), 3],
	["cristal_drakmor_no", Vector3(982, 0, -56), 3],
	["pinheiro_neve", Vector3(966, 0, 40), 3], ["pinheiro_neve", Vector3(1032, 0, 44), 3],
	["pinheiro_neve", Vector3(978, 0, -12), 3], ["pinheiro_neve", Vector3(1018, 0, -52), 3],
	["erva_montanha", Vector3(988, 0, 36), 3], ["erva_montanha", Vector3(1012, 0, 8), 3],
	["erva_montanha", Vector3(964, 0, -38), 3], ["erva_montanha", Vector3(1040, 0, -30), 3],
	["cacto_sahr", Vector3(1488, 0, 38), 4], ["cacto_sahr", Vector3(1526, 0, 24), 4],
	["cacto_sahr", Vector3(1464, 0, -2), 4], ["cacto_sahr", Vector3(1538, 0, -44), 4],
	["cristal_sahr_no", Vector3(1448, 0, -24), 4],
	["cristal_sahr_no", Vector3(1454, 0, -42), 4],
	["cristal_sahr_no", Vector3(1498, 0, -54), 4],
	["erva_deserto_no", Vector3(1512, 0, 40), 4], ["erva_deserto_no", Vector3(1476, 0, -44), 4],
	["erva_deserto_no", Vector3(1540, 0, 6), 4], ["erva_deserto_no", Vector3(1484, 0, 8), 4],
	["palmeira_sahr", Vector3(1536, 0, 36), 4], ["palmeira_sahr", Vector3(1554, 0, 24), 4],
	["palmeira_sahr", Vector3(1474, 0, 48), 4], ["palmeira_sahr", Vector3(1520, 0, 52), 4],
	["cogumelo_pantano_no", Vector3(1950, 0, 26), 5],
	["cogumelo_pantano_no", Vector3(1966, 0, 6), 5],
	["cogumelo_pantano_no", Vector3(2034, 0, -44), 5],
	["erva_pantano_no", Vector3(2014, 0, 42), 5],
	["erva_pantano_no", Vector3(1976, 0, -40), 5],
	["erva_pantano_no", Vector3(2042, 0, 8), 5],
	["erva_pantano_no", Vector3(1984, 0, 12), 5],
	["lotus_negra_no", Vector3(2038, 0, 30), 5],
	["lotus_negra_no", Vector3(2052, 0, 22), 5],
	["lotus_negra_no", Vector3(1996, 0, -54), 5],
	["arvore_brejo", Vector3(1962, 0, 38), 5],
	["arvore_brejo", Vector3(2056, 0, 40), 5],
	["arvore_brejo", Vector3(1970, 0, -18), 5],
	["arvore_brejo", Vector3(2026, 0, -52), 5],
	["obsidiana_no", Vector3(2540, 0, -26), 6],
	["obsidiana_no", Vector3(2556, 0, -38), 6],
	["obsidiana_no", Vector3(2526, 0, -18), 6],
	["cristal_brasa_no", Vector3(2550, 0, -24), 6],
	["cristal_brasa_no", Vector3(2462, 0, 30), 6],
	["cristal_brasa_no", Vector3(2496, 0, -54), 6],
	["erva_cinza_no", Vector3(2452, 0, 28), 6],
	["erva_cinza_no", Vector3(2476, 0, -40), 6],
	["erva_cinza_no", Vector3(2542, 0, 8), 6],
	["erva_cinza_no", Vector3(2484, 0, 12), 6],
	["arvore_carbonizada", Vector3(2462, 0, 38), 6],
	["arvore_carbonizada", Vector3(2556, 0, 40), 6],
	["arvore_carbonizada", Vector3(2470, 0, -18), 6],
	["arvore_carbonizada", Vector3(2526, 0, -52), 6],
	["cristal_celeste_no", Vector3(2948, 0, -28), 7],
	["cristal_celeste_no", Vector3(2956, 0, -40), 7],
	["cristal_celeste_no", Vector3(3054, 0, 22), 7],
	["cristal_celeste_no", Vector3(3006, 0, -34), 7],
	["erva_celeste_no", Vector3(2946, 0, 22), 7],
	["erva_celeste_no", Vector3(2958, 0, 8), 7],
	["erva_celeste_no", Vector3(2986, 0, 48), 7],
	["erva_celeste_no", Vector3(2990, 0, 20), 7],
	["arvore_celeste", Vector3(2944, 0, 10), 7],
	["arvore_celeste", Vector3(2960, 0, 24), 7],
	["arvore_celeste", Vector3(3015, 0, 50), 7],
	["arvore_celeste", Vector3(3056, 0, -26), 7],
	["nuvem_no", Vector3(3010, 0, 8), 7],
	["nuvem_no", Vector3(3042, 0, -40), 7],
	["nuvem_no", Vector3(3000, 0, -56), 7],
	["nuvem_no", Vector3(2952, 0, 28), 7],
	["cristal_espectral_no", Vector3(3444, 0, -22), 8],
	["cristal_espectral_no", Vector3(3556, 0, -40), 8],
	["cristal_espectral_no", Vector3(3512, 0, -46), 8],
	["cristal_espectral_no", Vector3(3488, 0, -46), 8],
	["erva_memorial_no", Vector3(3542, 0, 24), 8],
	["erva_memorial_no", Vector3(3558, 0, 10), 8],
	["erva_memorial_no", Vector3(3486, 0, 42), 8],
	["erva_memorial_no", Vector3(3490, 0, -8), 8],
	["arvore_morta", Vector3(3440, 0, 12), 8],
	["arvore_morta", Vector3(3560, 0, 28), 8],
	["arvore_morta", Vector3(3514, 0, 44), 8],
	["arvore_morta", Vector3(3544, 0, -44), 8],
	["estatua_reino_no", Vector3(3550, 0, -14), 8],
	["estatua_reino_no", Vector3(3450, 0, -14), 8],
	["estatua_reino_no", Vector3(3508, 0, 28), 8],
	["estatua_reino_no", Vector3(3492, 0, -28), 8],
	["cristal_violeta_no", Vector3(3944, 0, -22), 9],
	["cristal_violeta_no", Vector3(4056, 0, -40), 9],
	["cristal_violeta_no", Vector3(4012, 0, -46), 9],
	["cristal_violeta_no", Vector3(3988, 0, -46), 9],
	["erva_umbral_no", Vector3(4042, 0, 24), 9],
	["erva_umbral_no", Vector3(4058, 0, 10), 9],
	["erva_umbral_no", Vector3(3986, 0, 42), 9],
	["erva_umbral_no", Vector3(3990, 0, -8), 9],
	["arvore_sombra", Vector3(3940, 0, 12), 9],
	["arvore_sombra", Vector3(4060, 0, 28), 9],
	["arvore_sombra", Vector3(4014, 0, 44), 9],
	["arvore_sombra", Vector3(4044, 0, -44), 9],
	["veio_abissal_no", Vector3(4050, 0, -14), 9],
	["veio_abissal_no", Vector3(3950, 0, -14), 9],
	["veio_abissal_no", Vector3(4008, 0, 28), 9],
	["veio_abissal_no", Vector3(3992, 0, -28), 9],
	["cristal_aurora_no", Vector3(4444, 0, -22), 10],
	["cristal_aurora_no", Vector3(4556, 0, -40), 10],
	["cristal_aurora_no", Vector3(4512, 0, -46), 10],
	["cristal_aurora_no", Vector3(4488, 0, -46), 10],
	["erva_amanhecer_no", Vector3(4542, 0, 24), 10],
	["erva_amanhecer_no", Vector3(4558, 0, 10), 10],
	["erva_amanhecer_no", Vector3(4486, 0, 42), 10],
	["erva_amanhecer_no", Vector3(4490, 0, -8), 10],
	["arvore_aurora", Vector3(4440, 0, 12), 10],
	["arvore_aurora", Vector3(4560, 0, 28), 10],
	["arvore_aurora", Vector3(4514, 0, 44), 10],
	["arvore_aurora", Vector3(4544, 0, -44), 10],
	["veio_ouro_no", Vector3(4550, 0, -14), 10],
	["veio_ouro_no", Vector3(4450, 0, -14), 10],
	["veio_ouro_no", Vector3(4508, 0, 28), 10],
	["veio_ouro_no", Vector3(4492, 0, -28), 10],
]

func _spawn_gather_nodes(floor_id: int) -> void:
	for i in range(GATHER_PLAN.size()):
		var entry: Array = GATHER_PLAN[i]
		if int(entry[2]) != floor_id:
			continue
		var node := GatherNodes.build(self, str(entry[0]), entry[1])
		gather_nodes.append({"id": "coleta_%d" % i, "tipo": str(entry[0]),
			"node": node, "andar": int(entry[2]), "pronto_em": 0})

func _update_gather_nodes() -> void:
	var now := Time.get_ticks_msec()
	for entry in gather_nodes:
		var node: Node3D = entry["node"]
		var ready := now >= int(entry["pronto_em"])
		node.visible = ready and int(entry["andar"]) == current_floor

func active_world_info() -> Dictionary:
	match current_floor:
		10:
			return floor10_info
		9:
			return floor9_info
		8:
			return floor8_info
		7:
			return floor7_info
		6:
			return floor6_info
		5:
			return floor5_info
		4:
			return floor4_info
		3:
			return floor3_info
		2:
			return floor2_info
		_:
			return world_info

func floor_name(floor_id: int) -> String:
	match floor_id:
		10:
			return "Trono Celestial"
		9:
			return "Domínio Abissal"
		8:
			return "Reino Esquecido"
		7:
			return "Arquipélago Celeste"
		6:
			return "Terras de Ignis"
		5:
			return "Pântano das Sombras"
		4:
			return "Deserto de Sahr"
		3:
			return "Montanhas de Drakmor"
		2:
			return "Floresta de Lúmen"
		_:
			return "Vale do Despertar"

func _travel_plan() -> Array:
	match current_floor:
		10:
			return TRAVEL_POINTS_F10
		9:
			return TRAVEL_POINTS_F9
		8:
			return TRAVEL_POINTS_F8
		7:
			return TRAVEL_POINTS_F7
		6:
			return TRAVEL_POINTS_F6
		5:
			return TRAVEL_POINTS_F5
		4:
			return TRAVEL_POINTS_F4
		3:
			return TRAVEL_POINTS_F3
		2:
			return TRAVEL_POINTS_F2
		_:
			return TRAVEL_POINTS

## Mostra so o andar atual (render + processo) — orcamento de
## desempenho: o outro andar nao desenha nem simula.
func _apply_floor_visibility() -> void:
	for floor_id in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]:
		var root_node: Node3D = floor_roots.get(floor_id, null)
		if root_node:
			var active: bool = floor_id == current_floor
			root_node.visible = active
			root_node.process_mode = Node.PROCESS_MODE_INHERIT if active \
				else Node.PROCESS_MODE_DISABLED
	for e in enemies:
		var active_enemy: bool = int(e.floor_id) == current_floor
		e.visible = active_enemy and not e.dead
		e.set_physics_process(active_enemy)
	for chest in chests:
		(chest["node"] as Node3D).visible = int(chest.get("andar", 1)) == current_floor
	_update_gather_nodes()

func set_floor(floor_id: int, pos: Vector3) -> void:
	_ensure_floor(floor_id)
	current_floor = floor_id
	if player:
		player.state["andar"] = floor_id
		player.global_position = pos
		player.velocity = Vector3.ZERO
	if weather:
		weather.set_floor(floor_id)
		weather.follow(pos)
	if day_cycle:
		day_cycle.set_floor_fog(floor_id)
	poison_timer = 0.0
	_poison_warned = false
	_lava_warned = false
	_radiant_warned = false
	_dawn_warned = false
	_gust_timer = 0.0
	_gust_push = Vector3.ZERO
	_wind_warned = false
	_ghost_tick = 0.0
	_ghost_warned = false
	_void_tick = 0.0
	_void_warned = false
	_lit_warned = false
	_dark_warned = false
	if player:
		player.external_push = Vector3.ZERO
	_clear_dynamic_pools()
	_clear_boss_minions()
	_apply_floor_visibility()
	_refresh_chests()

# ---------------------------------------------------------------- titulo

## Margens da area segura da tela (notch/camera/cantos/gesture bar), em
## unidades da viewport — regra: sempre ajustar a tela dos celulares.
func _safe_margins() -> Vector4:
	var visible := get_viewport().get_visible_rect().size
	var win := DisplayServer.window_get_size()
	if win.x <= 0 or win.y <= 0:
		return Vector4.ZERO
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4.ZERO
	var sx := visible.x / float(win.x)
	var sy := visible.y / float(win.y)
	return Vector4(
		clampf(safe.position.x * sx, 0.0, 90.0),
		clampf(safe.position.y * sy, 0.0, 60.0),
		clampf(visible.x - float(safe.position.x + safe.size.x) * sx, 0.0, 90.0),
		clampf(visible.y - float(safe.position.y + safe.size.y) * sy, 0.0, 60.0))

func _apply_safe_area(c: Control) -> void:
	var m := _safe_margins()
	c.offset_left = m.x
	c.offset_top = m.y
	c.offset_right = -m.z
	c.offset_bottom = -m.w

func _art_background(alpha := 0.0) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = ArtAssets.TITLE_ART
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if alpha > 0.0:
		var dim := ColorRect.new()
		dim.color = Color.html("#0B1D2E") * Color(1, 1, 1, alpha)
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg.add_child(dim)
	return bg

func _show_title() -> void:
	if title_layer:
		title_layer.queue_free()
	title_layer = CanvasLayer.new()
	title_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(title_layer)
	# Arte de titulo aprovada (Canva): torre a direita, ceu livre a esquerda.
	# Cover-fit sem distorcer em 16:9, 19.5:9 e 20:9; conteudo na area segura.
	title_layer.add_child(_art_background(0.10))
	# Veu navy suave a esquerda p/ leitura do logo (hierarquia limpa).
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.07, 0.14, 0.55))
	grad.set_color(1, Color(0.02, 0.07, 0.14, 0.0))
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0, 0.5)
	grad_tex.fill_to = Vector2(1, 0.5)
	grad_tex.width = 256
	grad_tex.height = 4
	shade.texture = grad_tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	shade.offset_right = 1020
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_layer.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_apply_safe_area(margin)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_bottom", 28)
	title_layer.add_child(margin)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)
	var emblem := TextureRect.new()
	emblem.texture = ArtAssets.EMBLEM
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.custom_minimum_size = Vector2(168, 168)
	emblem.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(emblem)
	var logo := Label.new()
	logo.text = "ETHERIA"
	logo.add_theme_font_size_override("font_size", 108)
	logo.add_theme_color_override("font_outline_color", Color(0.35, 0.2, 0.02, 0.9))
	logo.add_theme_constant_override("outline_size", 10)
	logo.add_theme_color_override("font_color", Color.html("#F6D98A"))
	logo.add_theme_color_override("font_shadow_color", Color(0.02, 0.08, 0.14, 0.9))
	logo.add_theme_constant_override("shadow_offset_x", 3)
	logo.add_theme_constant_override("shadow_offset_y", 3)
	box.add_child(logo)
	var sub := Label.new()
	sub.text = "RPG de ação e aventura — a torre de dez andares
v0.17.0 · Torre completa — Andares 1–10 jogáveis 👑"
	sub.add_theme_font_size_override("font_size", 25)
	sub.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	sub.add_theme_color_override("font_shadow_color", Color(0.02, 0.08, 0.14, 0.9))
	sub.add_theme_constant_override("shadow_offset_x", 2)
	sub.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(sub)
	var ornament := Label.new()
	ornament.text = "✦ ─── ◆ ─── ✦"
	ornament.add_theme_font_size_override("font_size", 22)
	ornament.add_theme_color_override("font_color", Color.html("#E8B84B"))
	box.add_child(ornament)
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color.html("#102A3F") * Color(1, 1, 1, 0.72)
	ps.border_color = Color.html("#E8B84B") * Color(1, 1, 1, 0.75)
	ps.set_border_width_all(2)
	ps.set_corner_radius_all(18)
	ps.content_margin_left = 18; ps.content_margin_right = 18
	ps.content_margin_top = 16; ps.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", _polish_style(ps))
	box.add_child(panel)
	_fade_in(box)
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	panel.add_child(buttons)
	if SaveSystem.has_save():
		var cont := _menu_button("Continuar aventura")
		cont.pressed.connect(func() -> void: start_game(SaveSystem.load_game()))
		buttons.add_child(cont)
	var new_btn := _menu_button("Novo personagem")
	new_btn.pressed.connect(_show_creation)
	buttons.add_child(new_btn)
	var credits_btn := _menu_button("🎬 Créditos")
	credits_btn.pressed.connect(show_credits)
	buttons.add_child(credits_btn)
	var note := Label.new()
	note.text = "Offline · progresso salvo no aparelho · dia do jogo = 24h reais"
	note.add_theme_font_size_override("font_size", 18)
	note.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	note.add_theme_color_override("font_shadow_color", Color(0.02, 0.08, 0.14, 0.9))
	note.add_theme_constant_override("shadow_offset_x", 1)
	note.add_theme_constant_override("shadow_offset_y", 1)
	box.add_child(note)

func _polish_style(style: StyleBoxFlat) -> StyleBoxFlat:
	# Sombra suave + anti-aliasing: paineis/botoes com profundidade limpa.
	style.shadow_color = Color(0.01, 0.04, 0.09, 0.45)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	style.anti_aliasing = true
	return style

func _press_feedback(b: Button) -> void:
	# Feedback tactil: botao encolhe levemente ao tocar e volta com mola.
	b.resized.connect(func() -> void: b.pivot_offset = b.size / 2.0)
	b.button_down.connect(func() -> void:
		b.pivot_offset = b.size / 2.0
		create_tween().tween_property(b, "scale", Vector2(0.96, 0.96), 0.07))
	b.button_up.connect(func() -> void:
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.16)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))

func _fade_in(c: Control) -> void:
	c.modulate.a = 0.0
	create_tween().tween_property(c, "modulate:a", 1.0, 0.35)

func _menu_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(460, 68)
	b.add_theme_font_size_override("font_size", 28)
	b.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	b.add_theme_color_override("font_hover_color", Color.html("#FFF6E0"))
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	for state_name in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color.html("#0E7490") * Color(1, 1, 1, 0.92)
		if state_name == "hover":
			style.bg_color = Color.html("#14B8A6") * Color(1, 1, 1, 0.92)
		elif state_name == "pressed":
			style.bg_color = Color.html("#0B1D2E") * Color(1, 1, 1, 0.98)
		style.border_color = Color.html("#E8B84B")
		style.set_border_width_all(2)
		style.set_corner_radius_all(16)
		b.add_theme_stylebox_override(state_name, _polish_style(style))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_press_feedback(b)
	return b

func _choice_button(text: String, icon: Texture2D, min_size: Vector2,
		font_size: int, icon_on_top: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.icon = icon
	b.expand_icon = true
	b.toggle_mode = true
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	b.add_theme_color_override("font_hover_color", Color.html("#FFF6E0"))
	b.add_theme_color_override("font_pressed_color", Color.html("#F6D98A"))
	if icon_on_top:
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	else:
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for state_name in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color.html("#102A3F") * Color(1, 1, 1, 0.88)
		style.border_color = Color.html("#E8B84B") * Color(1, 1, 1, 0.45)
		style.set_border_width_all(2)
		if state_name == "hover":
			style.bg_color = Color.html("#0E7490") * Color(1, 1, 1, 0.92)
		elif state_name == "pressed":
			# Selecionado: destaque dourado forte + fundo teal.
			style.bg_color = Color.html("#0E7490") * Color(1, 1, 1, 0.96)
			style.border_color = Color.html("#E8B84B")
			style.set_border_width_all(4)
		style.set_corner_radius_all(14)
		style.content_margin_left = 8; style.content_margin_right = 8
		style.content_margin_top = 6; style.content_margin_bottom = 6
		b.add_theme_stylebox_override(state_name, _polish_style(style))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_press_feedback(b)
	return b

func _section_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 21)
	l.add_theme_color_override("font_color", Color.html("#F6D98A"))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	return l

func _show_creation() -> void:
	for child in title_layer.get_children():
		child.queue_free()
	# Mesma arte do titulo, mais escurecida p/ leitura; area segura aplicada.
	title_layer.add_child(_art_background(0.62))
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_apply_safe_area(center)
	title_layer.add_child(center)
	# Painel unico organizado: tudo agrupado, margens consistentes.
	var outer := PanelContainer.new()
	var os := StyleBoxFlat.new()
	os.bg_color = Color.html("#0B1D2E") * Color(1, 1, 1, 0.78)
	os.border_color = Color.html("#E8B84B") * Color(1, 1, 1, 0.8)
	os.set_border_width_all(2)
	os.set_corner_radius_all(24)
	os.content_margin_left = 30; os.content_margin_right = 30
	os.content_margin_top = 20; os.content_margin_bottom = 20
	outer.add_theme_stylebox_override("panel", _polish_style(os))
	center.add_child(outer)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	outer.add_child(box)
	_fade_in(outer)
	var title := Label.new()
	title.text = "✦ Criação de personagem ✦"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(title)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Nome do personagem"
	name_edit.max_length = 18
	name_edit.custom_minimum_size = Vector2(560, 52)
	name_edit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	name_edit.add_theme_font_size_override("font_size", 27)
	name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_edit.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	name_edit.add_theme_color_override("font_placeholder_color", Color.html("#B9D6E4"))
	name_edit.add_theme_color_override("caret_color", Color.html("#E8B84B"))
	for state_name in ["normal", "focus"]:
		var ns := StyleBoxFlat.new()
		ns.bg_color = Color.html("#102A3F") * Color(1, 1, 1, 0.92)
		ns.border_color = Color.html("#E8B84B") if state_name == "focus" else Color.html("#14B8A6")
		ns.set_border_width_all(2 if state_name == "focus" else 1)
		ns.set_corner_radius_all(14)
		ns.content_margin_left = 18; ns.content_margin_right = 18
		name_edit.add_theme_stylebox_override(state_name, _polish_style(ns))
	box.add_child(name_edit)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 26)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(columns)
	# Coluna das racas: retratos aprovados em grade 4x2.
	var race_col := VBoxContainer.new()
	race_col.add_theme_constant_override("separation", 6)
	columns.add_child(race_col)
	race_col.add_child(_section_label("Raça — todas combinam com todas as classes"))
	var race_grid := GridContainer.new()
	race_grid.columns = 4
	race_grid.add_theme_constant_override("h_separation", 8)
	race_grid.add_theme_constant_override("v_separation", 8)
	race_col.add_child(race_grid)
	race_buttons.clear()
	for r in GameData.races():
		var rid := str(r["id"])
		var rb := _choice_button(str(r["nome"]), ArtAssets.portrait(rid),
			Vector2(152, 150), 20, true)
		rb.pressed.connect(func() -> void: _select_race(rid))
		race_grid.add_child(rb)
		race_buttons[rid] = rb
	# Coluna das classes: icones aprovados em grade 2x4.
	var class_col := VBoxContainer.new()
	class_col.add_theme_constant_override("separation", 6)
	columns.add_child(class_col)
	class_col.add_child(_section_label("Classe inicial"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	class_col.add_child(grid)
	class_buttons.clear()
	for c in GameData.classes():
		var cid := str(c["id"])
		var b := _choice_button(str(c["nome"]), ArtAssets.class_icon(cid),
			Vector2(238, 70), 21, false)
		b.pressed.connect(func() -> void: _select_class(cid))
		grid.add_child(b)
		class_buttons[cid] = b
	var desc_panel := PanelContainer.new()
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color.html("#102A3F") * Color(1, 1, 1, 0.72)
	ds.border_color = Color.html("#14B8A6") * Color(1, 1, 1, 0.65)
	ds.set_border_width_all(1)
	ds.set_corner_radius_all(14)
	ds.content_margin_left = 18; ds.content_margin_right = 18
	ds.content_margin_top = 8; ds.content_margin_bottom = 8
	desc_panel.add_theme_stylebox_override("panel", ds)
	box.add_child(desc_panel)
	class_desc = Label.new()
	class_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	class_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	class_desc.custom_minimum_size = Vector2(1044, 62)
	class_desc.add_theme_font_size_override("font_size", 20)
	class_desc.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	class_desc.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	class_desc.add_theme_constant_override("shadow_offset_x", 1)
	class_desc.add_theme_constant_override("shadow_offset_y", 1)
	desc_panel.add_child(class_desc)
	_select_race(selected_race_id)
	_select_class(selected_class_id)
	var buttons_row := HBoxContainer.new()
	buttons_row.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons_row.add_theme_constant_override("separation", 12)
	box.add_child(buttons_row)
	var start := _menu_button("Começar no Vale do Despertar")
	start.custom_minimum_size = Vector2(520, 62)
	start.pressed.connect(_create_and_start)
	buttons_row.add_child(start)
	var back := _menu_button("Voltar")
	back.custom_minimum_size = Vector2(220, 62)
	back.pressed.connect(_show_title)
	buttons_row.add_child(back)

func _select_race(rid: String) -> void:
	selected_race_id = rid
	for id in race_buttons.keys():
		(race_buttons[id] as Button).button_pressed = id == rid
	_refresh_creation_desc()

func _select_class(cid: String) -> void:
	selected_class_id = cid
	for id in class_buttons.keys():
		(class_buttons[id] as Button).button_pressed = id == cid
	_refresh_creation_desc()

func _refresh_creation_desc() -> void:
	if class_desc == null:
		return
	var c := GameData.class_by_id(selected_class_id)
	var r := GameData.race_by_id(selected_race_id)
	class_desc.text = "%s %s — %s.\nEspecializações: %s · Armas: %s · Habilidade: %s\nHabilidades raciais: %s" % [
		str(r["nome"]), str(c["nome"]), str(r["identidade"]),
		", ".join(c["especializacoes"]), ", ".join(c["armas_permitidas"]).replace("_", " "),
		str(c["habilidade"]["nome"]), ", ".join(r.get("habilidades_raciais", r.get("habilidades_raciais_propostas", [])))]

func _create_and_start() -> void:
	var char_name := name_edit.text.strip_edges()
	if char_name.is_empty():
		char_name = "Aventureiro"
	var c := GameData.class_by_id(selected_class_id)
	var attrs: Dictionary = {}
	for key in Progression.ATTRIBUTES:
		attrs[key] = int(c["atributos_base"][key])
	var state := {
		"nome": char_name, "classe": selected_class_id, "raca": selected_race_id,
		"progressao_racial": {"nivel": 1, "xp": 0, "etapa": 0, "progresso": 0, "missoes_origem": [], "habilidades_desbloqueadas": [], "despertar": false},
		"level": 1, "xp": 0,
		"attrs": attrs, "unspent": 0, "moedas": 20, "pocoes_hp": 5, "pocoes_mp": 3,
		"slimes_derrotados": 0,
		"materiais": {}, "pos": [world_info["spawn"].x, world_info["spawn"].y, world_info["spawn"].z],
		"guardiao_derrotado": false, "abates": 0, "dominio": {selected_class_id: 1},
		"inventario": [], "equipamentos": {},
		"profissoes": {}, "profissao_ativa": "",
		"destino_cacada": {"contador": 0, "meta": 25, "recompensas": 0},
		"andar": 1, "versao_save": 1,
	}
	start_game(state)

# ---------------------------------------------------------------- jogo
func start_game(state: Dictionary) -> void:
	# Compatibilidade de save: campos novos da v0.2 ganham padrao sem
	# apagar progresso de saves da v0.1/v0.1.1.
	if not state.has("pocoes_mp"):
		state["pocoes_mp"] = 3
	if not state.has("pocoes_hp"):
		state["pocoes_hp"] = 5
	if not state.has("slimes_derrotados"):
		state["slimes_derrotados"] = 0
	# v0.4.0: mochila/equipamentos; save antigo ganha itens iniciais
	# (incl. cajado dos magos) sem perder progresso.
	ItemSystem.ensure_state(state)
	SkillSystem.ensure_state(state)
	QuestSystem.ensure_state(state)
	ProfessionSystem.ensure_state(state)
	RacialSystem.ensure_state(state)  # v0.9.0: migra save antigo
	if not state.has("viagem") or not (state["viagem"] is Array):
		state["viagem"] = ["vila"]
	if not state.has("baus_abertos") or not (state["baus_abertos"] is Array):
		state["baus_abertos"] = []
	# v0.11.0: flags dos guardioes por andar (save antigo ganha padrao;
	# guardiao_derrotado continua sendo o do Vale, Andar 1).
	for flag in ["guardiao_derrotado", "guardiao_floresta_derrotado",
			"guardiao_drakmor_derrotado", "guardiao_sahr_derrotado",
			"guardia_pantano_derrotada", "guardiao_ignis_derrotado",
			"guardiao_celeste_derrotado", "rei_esquecido_derrotado",
			"senhor_abissal_derrotado", "supremo_guardiao_derrotado",
			"torre_concluida", "titulo_conquistador",
			"ng_plus_desbloqueado", "ng_plus_ativo"]:
		if not state.has(flag):
			state[flag] = false
	if not state.has("ng_plus_ciclos"):
		state["ng_plus_ciclos"] = 0
	# Save com o final ja concluido: garante titulo/NG+ (v0.17.0).
	if QuestSystem.is_done(state, "f10_supremo"):
		state["torre_concluida"] = true
		state["titulo_conquistador"] = true
		state["ng_plus_desbloqueado"] = true
	# v0.13.0: montarias (save antigo ganha padrao vazio, sem perder
	# progresso; posse/selecao persistem no save).
	# v0.15.0: tabuas de memoria lidas (save antigo ganha padrao).
	if not state.has("tabuas_lidas") or not (state["tabuas_lidas"] is Array):
		state["tabuas_lidas"] = []
	ensure_mount_state(state)
	mount_cast_timer = 0.0
	mount_cooldown = 0.0
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	if player:
		player.queue_free()
	player = Player.new()
	add_child(player)
	player.setup(state, self)
	current_floor = clampi(int(state.get("andar", 1)), 1, 10)
	_ensure_floor(current_floor)
	if weather:
		weather.set_floor(current_floor)
		weather.follow(player.global_position)
	if day_cycle:
		day_cycle.set_floor_fog(current_floor)
	poison_timer = 0.0
	_poison_warned = false
	_lava_warned = false
	_radiant_warned = false
	_dawn_warned = false
	_gust_timer = 0.0
	_gust_push = Vector3.ZERO
	_wind_warned = false
	_ghost_tick = 0.0
	_ghost_warned = false
	_void_tick = 0.0
	_void_warned = false
	_lit_warned = false
	_dark_warned = false
	_clear_dynamic_pools()
	_clear_boss_minions()
	var pos: Array = state.get("pos", [0, 1, 14])
	player.global_position = Vector3(float(pos[0]), float(pos[1]) + 0.5, float(pos[2]))
	_apply_floor_visibility()
	player.facing_yaw = PI
	player_dead = false
	if hud:
		hud.queue_free()
	hud = HUD.new()
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud)
	hud.build(self)
	# Inimigos escalam (parcialmente) com o nivel de quem entra.
	for e in enemies:
		if not e.dead:
			e.rescale(int(state.get("level", 1)), true)
	_refresh_chests()
	cam_yaw = 0.0
	save_now(false)
	toast("Bem-vindo(a) %s, %s!" % [
		{"1": "ao Vale do Despertar", "2": "à Floresta de Lúmen",
			"3": "às Montanhas de Drakmor",
			"4": "ao Deserto de Sahr",
			"5": "ao Pântano das Sombras",
			"6": "às Terras de Ignis",
			"7": "ao Arquipélago Celeste",
			"8": "ao Reino Esquecido",
			"9": "ao Domínio Abissal",
			"10": "ao Trono Celestial"}[str(current_floor)],
		str(state["nome"])])

func back_to_title() -> void:
	save_now(false)
	inventory_open = false
	professions_open = false
	racial_open = false
	paused_game = false
	get_tree().paused = false
	if hud:
		hud.queue_free()
		hud = null
	if player:
		player.queue_free()
		player = null
	_show_title()
	camera.position = Vector3(10, 6, 30)
	camera.look_at(Vector3(0, 2, 0))

func save_now(notify: bool) -> void:
	if player == null:
		return
	player.state["pos"] = [player.global_position.x, player.global_position.y, player.global_position.z]
	player.state["andar"] = current_floor
	if weather:
		player.state["clima"] = weather.current_weather
	player.state["pos_andar%d" % current_floor] = player.state["pos"]
	if SaveSystem.save_game(player.state) and notify:
		toast("Jogo salvo.")

func toast(text: String) -> void:
	if hud:
		hud.toast(text)

func _process(delta: float) -> void:
	time_since_combat += delta
	if portal_ring:
		var pulse := 1.0 + sin(Time.get_ticks_msec() / 600.0) * 0.03
		portal_ring.scale = Vector3(pulse, pulse, pulse)
	if player == null or paused_game:
		return
	autosave_timer += delta
	if autosave_timer > 30.0:
		autosave_timer = 0.0
		save_now(false)
	# Entrada de movimento: joystick + teclado
	var input_vec := Vector2.ZERO
	if hud and hud.joystick:
		input_vec = hud.joystick.value
	var key_vec := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		key_vec.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		key_vec.x += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		key_vec.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		key_vec.y += 1
	if key_vec.length() > 0.0:
		input_vec = key_vec.normalized()
	player.move_input = input_vec
	player.cam_yaw = cam_yaw
	if weather:
		weather.follow(player.global_position)
	_update_camera(delta)
	# Botao de interacao perto de NPC, portal ou bau fechado
	if hud:
		var target := _nearest_interactable()
		hud.interact_button.visible = not target.is_empty() \
			and not hud.dialogue_panel.visible
		if not target.is_empty():
			hud.interact_button.text = str(target["rotulo"])
	_update_gather_nodes()
	_update_poison(delta)
	_update_lava(delta)
	_update_celeste(delta)
	_update_ghost(delta)
	_update_abyss(delta)
	_update_throne(delta)
	_update_mount(delta)
	_check_discovery()

func _physics_process(delta: float) -> void:
	# Projetis em passo fisico fixo: magia/flecha nao somem nem atravessam
	# o alvo em quedas de FPS.
	if player != null and not paused_game:
		_update_projectiles(minf(delta, 0.05))

func _update_camera(delta: float) -> void:
	# Trava suave: em combate, a camera se alinha atras do jogador rumo ao alvo.
	if time_since_combat < 3.0:
		var target := nearest_enemy(player.global_position, 11.0)
		if target:
			var to := target.global_position - player.global_position
			var desired := atan2(to.x, to.z) + PI
			cam_yaw = lerp_angle(cam_yaw, desired, delta * 1.1)
	var target_pos := player.global_position + Vector3(0, 2.0, 0)
	var offset := Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch)) * cam_dist
	camera.global_position = target_pos + offset
	if shake_timer > 0.0:
		shake_timer -= delta
		camera.global_position += Vector3(randf_range(-1, 1),
			randf_range(-1, 1), randf_range(-1, 1)) * shake_timer * 0.35
	camera.look_at(target_pos + Vector3(0, 0.4, 0))

func shake_camera(amount: float) -> void:
	shake_timer = maxf(shake_timer, amount)

func on_boss_phase2(enemy: Node3D) -> void:
	on_boss_phase(enemy, 2)

func on_boss_phase(enemy: Node3D, phase: int) -> void:
	if str(enemy.data.get("id", "")) == "supremo_guardiao_trono":
		toast("👑 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"Guardas e zonas radiantes vêm mais rápido!" if phase == 2
			else "FÚRIA FINAL do amanhecer: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 3.2, 0),
			Color(1, 0.88, 0.52, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "senhor_abissal":
		toast("👁 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"Os servos do vazio vêm mais rápido!" if phase == 2
			else "Fúria do abismo: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 3.2, 0),
			Color(0.9, 0.55, 1, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "rei_esquecido":
		toast("👑 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"A guarda espectral vem mais rápido!" if phase == 2
			else "Fúria do rei esquecido: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 3.0, 0),
			Color(0.82, 0.72, 1, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "guardiao_celeste":
		toast("🌟 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"Os redemoinhos vêm mais rápido!" if phase == 2
			else "Fúria do céu: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 3.2, 0),
			Color(0.98, 0.9, 0.6, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "guardiao_ignis":
		toast("🐲 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"As poças de lava vêm mais rápido!" if phase == 2
			else "Fúria de Ignis: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 2.4, 0),
			Color(1, 0.62, 0.28, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "guardia_pantano":
		toast("🐸 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"As poças de veneno vêm mais rápido!" if phase == 2
			else "Fúria do brejo: muito mais rápida e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 2.2, 0),
			Color(0.62, 1, 0.68, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "guardiao_sahr":
		toast("🌞 %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"A tempestade de areia vem mais rápido!" if phase == 2
			else "Fúria do sol: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 2.2, 0),
			Color(1, 0.82, 0.45, 0.98), 52, 5.4)
	elif str(enemy.data.get("id", "")) == "guardiao_drakmor":
		toast("❄ %s — fase %d! %s" % [str(enemy.data["nome"]), phase,
			"O sopro gelado vem mais rápido!" if phase == 2
			else "Fúria do inverno: muito mais rápido e forte!"])
		spawn_burst(enemy.global_position + Vector3(0, 2.2, 0),
			Color(0.6, 0.9, 1, 0.98), 52, 5.4)
	else:
		toast("🔥 %s enfureceu! Mais rápido e mais forte!" % str(enemy.data["nome"]))
		spawn_burst(enemy.global_position + Vector3(0, 1.6, 0),
			Color(1, 0.45, 0.25, 0.98), 44, 5.0)
	shake_camera(0.4)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).physical_keycode
		if k == KEY_ESCAPE or k == KEY_P:
			if inventory_open:
				toggle_inventory(false)
			elif skills_open:
				toggle_skills(false)
			elif professions_open:
				toggle_professions(false)
			elif racial_open:
				toggle_racial(false)
			elif village_open:
				toggle_village(false)
			elif player:
				toggle_pause()
			return
		if k == KEY_I or k == KEY_B:
			if player:
				toggle_inventory(not inventory_open)
			return
		if k == KEY_O:
			if player:
				toggle_professions(not professions_open)
			return
		if k == KEY_U:
			if player:
				toggle_racial(not racial_open)
			return
		if player == null or paused_game:
			return
		match k:
			KEY_SPACE: press_jump()
			KEY_SHIFT, KEY_CTRL: press_dodge()
			KEY_J: press_attack()
			KEY_K: press_skill()
			KEY_1: press_skill_slot(0)
			KEY_2: press_skill_slot(1)
			KEY_3: press_skill_slot(2)
			KEY_4: press_skill_slot(3)
			KEY_5: press_skill_slot(4)
			KEY_6: press_skill_slot(5)
			KEY_F: press_racial()
			KEY_G: press_awakening()
			KEY_Q: press_potion()
			KEY_R: press_mp_potion()
			KEY_E: press_interact()
			KEY_M: press_mount()
	if player == null or paused_game:
		return
	if event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.position.x > get_viewport().get_visible_rect().size.x * 0.35:
			cam_yaw -= drag.relative.x * 0.006
			cam_pitch = clampf(cam_pitch + drag.relative.y * 0.005, 0.08, 1.15)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			cam_yaw -= mm.relative.x * 0.006
			cam_pitch = clampf(cam_pitch + mm.relative.y * 0.005, 0.08, 1.15)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			press_attack()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_dist = clampf(cam_dist - 0.8, 5.0, 14.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_dist = clampf(cam_dist + 0.8, 5.0, 14.0)

# ---------------------------------------------------------------- acoes
func press_attack() -> void:
	if player and not paused_game:
		dismount("⚔ Você desmontou para lutar.")
		player.try_attack()

func press_skill() -> void:
	press_skill_slot(0)

func press_skill_slot(slot: int) -> void:
	if player and not paused_game:
		dismount("✦ Você desmontou para usar a habilidade.")
		player.try_skill_slot(slot)

func press_dodge() -> void:
	if player and not paused_game:
		dismount("➤ Você desmontou para esquivar.")
		player.try_dodge()

func press_jump() -> void:
	if player and not paused_game:
		player.try_jump()

func press_racial() -> void:
	if player and not paused_game:
		dismount("🧬 Você desmontou.")
		player.try_racial()

func press_awakening() -> void:
	if player and not paused_game:
		dismount("🌟 Você desmontou.")
		player.try_awakening()

func press_potion() -> void:
	if player and not paused_game:
		player.use_potion()

func press_mp_potion() -> void:
	if player and not paused_game:
		player.use_mp_potion()

func _nearest_interactable() -> Dictionary:
	if player == null:
		return {}
	var best: Dictionary = {}
	var best_d := 999.0
	var info := active_world_info()
	var npcs: Dictionary = info.get("npcs", {})
	for npc_id in npcs.keys():
		var d := player.global_position.distance_to(npcs[npc_id])
		if d < 3.6 and d < best_d:
			best_d = d
			best = {"tipo": "npc", "id": str(npc_id), "rotulo": "Falar"}
	for portal in info.get("portals", [{"id": "portal",
			"pos": info["portal_pos"], "rotulo": "Portal"}]):
		var portal_d := player.global_position.distance_to(portal["pos"])
		if portal_d < 6.0 and portal_d < best_d:
			best_d = portal_d
			best = {"tipo": "portal", "id": str(portal["id"]),
				"rotulo": str(portal.get("rotulo", "Portal"))}
	var now := Time.get_ticks_msec()
	for entry in gather_nodes:
		if int(entry["andar"]) != current_floor or now < int(entry["pronto_em"]):
			continue
		var gd := player.global_position.distance_to(
			(entry["node"] as Node3D).global_position)
		if gd < 3.6 and gd < best_d:
			best_d = gd
			best = {"tipo": "coleta", "id": str(entry["id"]),
				"rotulo": str(ProfessionSystem.gather_info(
					str(entry["tipo"])).get("rotulo", "Coletar"))}
	for tablet in info.get("tablets", []):
		var td := player.global_position.distance_to(tablet["pos"])
		if td < 3.8 and td < best_d:
			best_d = td
			best = {"tipo": "tabua", "id": str(tablet["id"]),
				"rotulo": "Ler tábua"}
	var opened: Array = player.state.get("baus_abertos", [])
	for chest in chests:
		if str(chest["id"]) in opened or int(chest.get("andar", 1)) != current_floor:
			continue
		var d := player.global_position.distance_to(
			(chest["node"] as Node3D).global_position)
		if d < 3.2 and d < best_d:
			best_d = d
			best = {"tipo": "bau", "id": str(chest["id"]), "rotulo": "Abrir baú"}
	return best

func press_interact() -> void:
	if player == null or hud == null:
		return
	var target := _nearest_interactable()
	if target.is_empty():
		return
	dismount("")  # interagir/portal sempre a pe
	match str(target["tipo"]):
		"npc":
			_talk_npc(str(target["id"]))
		"portal":
			_use_portal(str(target["id"]))
		"bau":
			_open_chest(str(target["id"]))
		"coleta":
			_gather_node(str(target["id"]))
		"tabua":
			_read_tablet(str(target["id"]))

## Tabuas de Memoria (v0.15.0): lore coletavel do Reino Esquecido.
## Primeira leitura registra no save, conta para a missao secundaria
## e mostra o progresso; reler mostra o texto de novo sem recontar.
func _read_tablet(tablet_id: String) -> void:
	var tablet: Dictionary = {}
	for entry in active_world_info().get("tablets", []):
		if str(entry["id"]) == tablet_id:
			tablet = entry
	if tablet.is_empty():
		return
	var read_list: Array = player.state.get("tabuas_lidas", [])
	var first := tablet_id not in read_list
	if first:
		read_list.append(tablet_id)
		player.state["tabuas_lidas"] = read_list
		_quest_event("tabua", "")
		spawn_burst((tablet["pos"] as Vector3) + Vector3(0, 1.8, 0),
			Color(0.82, 0.72, 1, 0.98), 36, 4.4)
		toast("📜 Tábua de Memória lida! (%d/6)" % read_list.size())
	hud.show_dialogue(str(tablet["texto"]), str(tablet["titulo"]), [])
	save_now(false)

func _talk_npc(npc_id: String) -> void:
	var info: Dictionary = NPC_INFO.get(npc_id, NPC_INFO["mira"])
	var lines: Array = info["linhas"]
	var line: String = lines[dialogue_index % lines.size()]
	if npc_id == "mira" and bool(player.state.get("guardiao_derrotado", false)):
		line = "Você derrotou o Guardião do Vale! O portal reconhece sua força — a Floresta de Lúmen aguarda."
	if npc_id == "orun" and not owned_mounts().is_empty():
		line = "Olha só quem voltou! Cavalo e Lobo Gigante estão ótimos. Troque o favorito no menu de pausa e toque em Montar no HUD."
	dialogue_index += 1
	var actions: Array = []
	# Missao racial v0.9.0: o NPC da origem conta a historia da raca.
	var racial_mission := RacialSystem.mission(player.state)
	if RacialSystem.stage(player.state) == 0 \
			and npc_id == str(racial_mission.get("npc", "")):
		line = "🧬 %s — %s" % [str(racial_mission.get("titulo", "")),
			str(racial_mission.get("intro", ""))]
		actions.append(["🧬 Missão racial", func() -> void: toggle_racial(true)])
	match npc_id:
		"breno", "borin", "karim", "bento", "torin", "icaro", "aldric", "morvain", "aurelio":
			actions.append(["🔨 Aprimorar", func() -> void: toggle_village(true, "ferreiro")])
		"lina", "sanna", "yasmin", "nina", "cica", "mila", "luma", "morgana", "umbra", "celina":
			actions.append(["🪙 Loja", func() -> void: toggle_village(true, "loja")])
		"tomas", "dalia", "amira", "lira", "vera", "aurora", "lysandra", "vesper", "serena":
			actions.append(["🧭 Viagem rápida", func() -> void: toggle_village(true, "viagem")])
		"orun":
			actions.append(["🐴 Montarias (pausa)", func() -> void: toggle_pause()])
	actions.append(["📜 Missões", func() -> void: toggle_village(true, "missoes")])
	hud.show_dialogue(line, str(info["nome"]), actions)
	_quest_event("falar", npc_id)
	_quest_event("entrega", npc_id)
	_quest_event("coleta", "")
	_racial_event("falar", npc_id)

## Portais entre andares. Subir exige derrotar o guardiao do andar
## (missao principal); descer e sempre livre.
func _use_portal(portal_id := "") -> void:
	match portal_id:
		"portal_f2_retorno":
			_ensure_floor(1)
			_travel_floor(1, world_info["portal_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou ao Vale do Despertar (Andar 1).")
		"portal_f3_retorno":
			_ensure_floor(2)
			_travel_floor(2, floor2_info["portal3_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou à Floresta de Lúmen (Andar 2).")
		"portal_f4_retorno":
			_ensure_floor(3)
			_travel_floor(3, floor3_info["portal4_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou às Montanhas de Drakmor (Andar 3).")
		"portal_f3_f4":
			if QuestSystem.is_done(player.state, "f3_guardiao") \
					or bool(player.state.get("guardiao_drakmor_derrotado", false)):
				_ensure_floor(4)
				_travel_floor(4, floor4_info["spawn"] + Vector3(0, 0.6, 0),
					"🏜 Deserto de Sahr — Andar 4! Fale com Amira na vila do oásis.")
			else:
				toast("🔒 Portal selado. Conclua a missão \"O Guardião de Drakmor\" (elite do pico) para abrir a passagem a Sahr.")
		"portal_f4_f5":
			if QuestSystem.is_done(player.state, "f4_guardiao") \
					or bool(player.state.get("guardiao_sahr_derrotado", false)):
				_ensure_floor(5)
				_travel_floor(5, floor5_info["spawn"] + Vector3(0, 0.6, 0),
					"🐸 Pântano das Sombras — Andar 5! Fale com Lira na vila das palafitas.")
			else:
				toast("🔒 Portal selado. Derrote o Guardião de Sahr (Elite Nv. 25) na arena ao norte para despertar a passagem.")
		"portal_f5_retorno":
			_ensure_floor(4)
			_travel_floor(4, floor4_info["portal5_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou ao Deserto de Sahr (Andar 4).")
		"portal_f5_f6":
			if QuestSystem.is_done(player.state, "f5_guardia") \
					or bool(player.state.get("guardia_pantano_derrotada", false)):
				_ensure_floor(6)
				_travel_floor(6, floor6_info["spawn"] + Vector3(0, 0.6, 0),
					"🌋 Terras de Ignis — Andar 6! Fale com Vera na cidade de obsidiana.")
			else:
				toast("🔒 Portal selado. Derrote a Guardiã do Pântano (Elite Nv. 30) na arena ao norte para despertar a passagem.")
		"portal_f6_retorno":
			_ensure_floor(5)
			_travel_floor(5, floor5_info["portal6_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou ao Pântano das Sombras (Andar 5).")
		"portal_f6_f7":
			if QuestSystem.is_done(player.state, "f6_guardiao") \
					or bool(player.state.get("guardiao_ignis_derrotado", false)):
				_ensure_floor(7)
				_travel_floor(7, floor7_info["spawn"] + Vector3(0, 0.6, 0),
					"☁ Arquipélago Celeste — Andar 7! Fale com Aurora na Vila Celeste.")
			else:
				toast("🔒 Portal selado. Derrote o Guardião de Ignis (Elite Nv. 35) na arena ao norte para despertar a passagem.")
		"portal_f7_retorno":
			_ensure_floor(6)
			_travel_floor(6, floor6_info["portal7_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou às Terras de Ignis (Andar 6).")
		"portal_f7_f8":
			if QuestSystem.is_done(player.state, "f7_guardiao") \
					or bool(player.state.get("guardiao_celeste_derrotado", false)):
				_ensure_floor(8)
				_travel_floor(8, floor8_info["spawn"] + Vector3(0, 0.6, 0),
					"👻 Reino Esquecido — Andar 8! Fale com Lysandra na Praça da Fonte.")
			else:
				toast("🔒 Portal selado. Derrote o Guardião Celeste (Elite Nv. 40) na arena ao norte para despertar a passagem.")
		"portal_f8_retorno":
			_ensure_floor(7)
			_travel_floor(7, floor7_info["portal8_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou ao Arquipélago Celeste (Andar 7).")
		"portal_f8_f9":
			if QuestSystem.is_done(player.state, "f8_rei") \
					or bool(player.state.get("rei_esquecido_derrotado", false)):
				_ensure_floor(9)
				_travel_floor(9, floor9_info["spawn"] + Vector3(0, 0.6, 0),
					"🏮 Domínio Abissal — Andar 9! Sua lanterna acendeu. Fale com Vesper na Vila das Sombras.")
			else:
				toast("🔒 Portal selado. Derrote o Rei Esquecido (Elite Nv. 45) nas ruínas do trono para despertar a passagem.")
		"portal_f9_retorno":
			_ensure_floor(8)
			_travel_floor(8, floor8_info["portal9_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou ao Reino Esquecido (Andar 8).")
		"portal_f9_f10":
			if QuestSystem.is_done(player.state, "f9_senhor") \
					or bool(player.state.get("senhor_abissal_derrotado", false)):
				_ensure_floor(10)
				_travel_floor(10, floor10_info["spawn"] + Vector3(0, 0.6, 0),
					"🌅 Trono Celestial — Andar 10! Fale com Serena na Vila do Amanhecer.")
			else:
				toast("🔒 Portal selado. Derrote o Senhor Abissal (Elite Nv. 50) na arena para despertar a passagem.")
		"portal_f10_retorno":
			_ensure_floor(9)
			_travel_floor(9, floor9_info["portal10_pos"] + Vector3(0, 1.0, 5),
				"🌀 Você voltou ao Domínio Abissal (Andar 9) — o retorno é sempre livre.")
		"portal_f2_f3":
			if QuestSystem.is_done(player.state, "f2_guardiao") \
					or bool(player.state.get("guardiao_floresta_derrotado", false)):
				_ensure_floor(3)
				_travel_floor(3, floor3_info["spawn"] + Vector3(0, 0.6, 0),
					"🏔 Montanhas de Drakmor — Andar 3! Fale com Dalia no acampamento da mina.")
			else:
				toast("🔒 Portal selado. Conclua a missão \"O Guardião da Floresta\" (elite da clareira) para abrir a passagem a Drakmor.")
		_:  # portal_f1_f2 (e compatibilidade com o id antigo "portal")
			if bool(player.state.get("guardiao_derrotado", false)):
				_quest_event("portal", "portal")
				_ensure_floor(2)
				_travel_floor(2, floor2_info["spawn"] + Vector3(0, 0.6, 0),
					"🌲 Floresta de Lúmen — Andar 2! Fale com Lia no acampamento.")
			else:
				toast("🔒 O portal está selado. Derrote o Guardião do Vale (Elite Nv. 8) para liberar a passagem.")

func _travel_floor(floor_id: int, pos: Vector3, message: String) -> void:
	dismount("")  # portal sempre a pe; remonte no outro andar
	spawn_burst(player.global_position + Vector3(0, 1.4, 0),
		Color(0.6, 0.92, 1, 0.98), 44, 5.0)
	set_floor(floor_id, pos)
	toast(message)
	save_now(false)

func _open_chest(chest_id: String) -> void:
	var opened: Array = player.state.get("baus_abertos", [])
	if chest_id in opened:
		return
	opened.append(chest_id)
	player.state["baus_abertos"] = opened
	var coins := 50
	var chest_node: Node3D = null
	for chest in chests:
		if str(chest["id"]) == chest_id:
			coins = int(chest["moedas"])
			chest_node = chest["node"]
	player.state["moedas"] = int(player.state["moedas"]) + coins
	var bonus := ""
	if _rng.randf() < 0.6:
		var rarity: String = ["incomum", "raro", "epico"][_rng.randi_range(0, 2)]
		var pool := ["anel_vigor", "capa_cerejeira", "cinto_aventureiro",
			"colar_lumen", "anel_precisao", "luvas_vale", "ombreiras_vale"]
		if current_floor == 3:
			pool = ["manto_drakmor", "amuleto_drakmor", "elmo_drakmor",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 4:
			pool = ["manto_sahr", "amuleto_sahr", "elmo_sahr",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 5:
			pool = ["manto_pantano", "amuleto_pantano", "elmo_pantano",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 6:
			pool = ["manto_ignis", "amuleto_ignis", "elmo_ignis",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 7:
			pool = ["manto_celeste", "amuleto_celeste", "elmo_celeste",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 8:
			pool = ["manto_reino", "amuleto_reino", "elmo_reino",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 9:
			pool = ["manto_abissal", "amuleto_abissal", "elmo_abissal",
				"anel_precisao", "colar_lumen"]
		elif current_floor == 10:
			pool = ["manto_trono", "amuleto_trono", "elmo_trono",
				"anel_precisao", "colar_lumen"]
		var inst := ItemSystem.make_instance(
			pool[_rng.randi_range(0, pool.size() - 1)], rarity, 1, _rng)
		if ItemSystem.add_item(player.state, inst):
			bonus = " + %s (%s)" % [ItemSystem.display_name(inst),
				str(ItemSystem.rarity_info(rarity)["nome"])]
	_refresh_chests()
	if chest_node:
		spawn_burst(chest_node.global_position + Vector3(0, 1.0, 0),
			Color(1, 0.85, 0.35, 0.98), 36, 4.2)
	toast("🎁 Baú aberto! +%d moedas%s" % [coins, bonus])
	save_now(false)

func _gather_node(node_id: String) -> void:
	for entry in gather_nodes:
		if str(entry["id"]) != node_id:
			continue
		var result := ProfessionSystem.gather(player.state,
			str(entry["tipo"]), _rng,
			1 if player.buff_value("coleta") > 0.0 else 0)
		if not bool(result["ok"]):
			toast(str(result["mensagem"]))
			return
		for inst in result["itens"]:
			if not ItemSystem.add_item(player.state, inst):
				toast("Mochila cheia! Libere espaço para coletar.")
		var info := ProfessionSystem.gather_info(str(entry["tipo"]))
		entry["pronto_em"] = Time.get_ticks_msec() \
			+ int(info.get("respawn", 60)) * 1000
		_update_gather_nodes()
		spawn_burst((entry["node"] as Node3D).global_position
			+ Vector3(0, 1.2, 0), Color(0.55, 1, 0.65, 0.95), 26, 3.2)
		toast(str(result["mensagem"]))
		_quest_event("coleta", "")
		RacialSystem.gain_xp(player.state, 1)
		_racial_event("coleta", str(entry["tipo"]))
		save_now(false)
		return

func toggle_professions(open: bool) -> void:
	if player == null or hud == null:
		return
	professions_open = open
	paused_game = open
	get_tree().paused = open
	hud.set_professions_visible(open)
	if open:
		hud.professions_panel.refresh()
	else:
		save_now(false)

func toggle_racial(open: bool) -> void:
	if player == null or hud == null:
		return
	racial_open = open
	paused_game = open
	get_tree().paused = open
	hud.set_racial_visible(open)
	if open:
		hud.racial_panel.refresh()
	else:
		save_now(false)

func learn_profession(profession_id: String) -> void:
	var result := ProfessionSystem.learn(player.state, profession_id)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		spawn_burst(player.global_position + Vector3(0, 1.6, 0),
			Color(1, 0.85, 0.35, 0.98), 36, 4.0)
		save_now(false)

func set_active_profession(profession_id: String) -> void:
	var result := ProfessionSystem.set_active(player.state, profession_id)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		save_now(false)

func craft_recipe(recipe_id: String) -> Dictionary:
	var result := ProfessionSystem.craft(player.state, recipe_id, _rng)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		spawn_burst(player.global_position + Vector3(0, 1.6, 0),
			Color(1, 0.72, 0.3, 0.98), 34, 3.8)
		save_now(false)
	return result

func socket_stone(equip_uid: String, stone_id: String) -> Dictionary:
	var result := ProfessionSystem.socket_stone(player.state, equip_uid, stone_id)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_equipment()
		save_now(false)
	return result

func remove_stone(equip_uid: String, index: int) -> Dictionary:
	var result := ProfessionSystem.remove_stone(player.state, equip_uid, index)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_equipment()
		save_now(false)
	return result

## Usa consumivel da mochila (comida/elixir com buff, ou pocao fabricada).
func use_consumable(uid: String) -> void:
	var inst := ItemSystem.find_instance(player.state, uid)
	if inst.is_empty():
		return
	var def := ItemSystem.def_by_id(str(inst["id"]))
	if str(def.get("tipo", "")) != "consumivel":
		return
	var quality_mult := ItemSystem.quality_mult(str(inst.get("qualidade", "")))
	if str(inst["id"]) == "antidoto_pantano":
		# Antidoto da Vo Cica: cura o veneno na hora + HP leve.
		var was_poisoned := poison_timer > 0.0
		poison_timer = 0.0
		_poison_warned = false
		player.hp = minf(player.max_hp(), player.hp + player.max_hp() * 0.15)
		toast("🧴 Antídoto usado: %s" % ("veneno curado!" if was_poisoned
			else "+15% de HP."))
		spawn_burst(player.global_position + Vector3(0, 1.5, 0),
			Color(0.62, 1, 0.7, 0.95), 28, 3.0)
	elif def.has("buff"):
		var buff: Dictionary = def["buff"]
		player.buffs[str(buff["stat"])] = {
			"valor": float(buff["valor"]) * quality_mult,
			"tempo": float(buff["duracao"]) * quality_mult}
		toast("%s %s (%s): bônus ativo por %d min!" % [
			str(def.get("icone", "✦")), str(def["nome"]),
			ItemSystem.quality_name(str(inst.get("qualidade", ""))) \
				if str(inst.get("qualidade", "")) != "" else "caseiro",
			int(round(float(buff["duracao"]) * quality_mult / 60.0))])
		spawn_burst(player.global_position + Vector3(0, 1.5, 0),
			Color(0.55, 1, 0.7, 0.95), 28, 3.0)
	elif str(inst["id"]) == "pocao_hp":
		player.hp = minf(player.max_hp(), player.hp + player.max_hp() * 0.4)
		toast("Poção de HP usada.")
	elif str(inst["id"]) == "pocao_mp":
		player.mp = minf(player.max_mp(), player.mp + player.max_mp() * 0.4)
		toast("Poção de MP usada.")
	ItemSystem.consume_material(player.state, str(inst["id"]), 1)
	save_now(false)


## Veneno do Pantano (v0.12.0): mecanica leve e legivel. Pocos
## borbulhantes (fixos do mapa e os marcados pela Guardia) aplicam
## DoT curto com aviso; sair encerra apos poucos segundos; antidoto,
## comida e pocoes seguem funcionando. Nunca mata sozinho de uma vez:
## dano por segundo proporcional ao HP maximo (teto suave).
func apply_poison(duration: float) -> void:
	if player == null or player_dead:
		return
	poison_timer = maxf(poison_timer, duration)
	if not _poison_warned:
		_poison_warned = true
		toast("☠ Envenenado! Saia da poça ou tome um antídoto.")

func cure_poison() -> void:
	poison_timer = 0.0
	_poison_warned = false

func _in_poison_pool() -> bool:
	if current_floor != 5 or player == null:
		return false
	for pool in floor5_info.get("poison_pools", []):
		var d := Vector2(player.global_position.x - (pool["pos"] as Vector3).x,
			player.global_position.z - (pool["pos"] as Vector3).z).length()
		if d < float(pool["raio"]):
			return true
	for pool in dynamic_pools:
		if str(pool.get("tipo", "veneno")) != "veneno":
			continue
		var d := Vector2(player.global_position.x - (pool["pos"] as Vector3).x,
			player.global_position.z - (pool["pos"] as Vector3).z).length()
		if d < float(pool["raio"]):
			return true
	return false

## Poca temporaria marcada pela Guardia (visual + dano igual as fixas).
func spawn_poison_pool(pos: Vector3, radius: float, duration: float) -> void:
	var node := Node3D.new()
	node.position = Vector3(pos.x, 0.1, pos.z)
	add_child(node)
	var disc := Prim.cylinder(node, radius, radius + 0.3, 0.14,
		Vector3.ZERO, Color(0.45, 0.95, 0.36))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(node, radius + 0.1, radius + 0.45,
		Vector3(0, 0.08, 0), Color(0.85, 1, 0.4), 1.1)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	Prim.ambient_particles(node, "BolhasGuardia", Vector3(0, 0.4, 0),
		Vector3(radius * 0.8, 0.4, radius * 0.8),
		Color(0.62, 1, 0.48, 0.9), 18, 1.4,
		Vector3(0.15, 0.85, 0), Vector3.ZERO, 0.07, true, 24.0)
	Prim.label3d(node, "☠", Vector3(0, 1.9, 0), Color(0.78, 1, 0.5), 68)
	dynamic_pools.append({"pos": Vector3(pos.x, 0, pos.z), "raio": radius,
		"ate": Time.get_ticks_msec() + int(duration * 1000.0), "node": node,
		"tipo": "veneno"})
	spawn_burst(Vector3(pos.x, 0.7, pos.z), Color(0.62, 1, 0.5, 0.95), 34, 4.4)

func _clear_dynamic_pools() -> void:
	for pool in dynamic_pools:
		if is_instance_valid(pool.get("node")):
			(pool["node"] as Node).queue_free()
	dynamic_pools = []

func _update_poison(delta: float) -> void:
	if player == null or player_dead:
		return
	# Expira pocas temporarias da Guardia.
	var now := Time.get_ticks_msec()
	var alive: Array = []
	for pool in dynamic_pools:
		if now < int(pool["ate"]):
			alive.append(pool)
		elif is_instance_valid(pool.get("node")):
			(pool["node"] as Node).queue_free()
	dynamic_pools = alive
	if _in_poison_pool():
		apply_poison(2.5)  # dentro da poca: renova; sair encerra logo
	if poison_timer <= 0.0:
		_poison_warned = false
		return
	poison_timer -= delta
	_poison_tick += delta
	if _poison_tick >= 1.0:
		_poison_tick = 0.0
		# DoT leve: ~1,2% do HP maximo por segundo (minimo 2).
		var dmg := maxf(2.0, player.max_hp() * 0.012)
		player.hp = maxf(1.0, player.hp - dmg)  # veneno nao mata sozinho
		spawn_damage_number(player.global_position + Vector3(0, 2.3, 0),
			int(round(dmg)), Color(0.62, 1, 0.5), "☠ -")
		spawn_burst(player.global_position + Vector3(0, 1.2, 0),
			Color(0.62, 1, 0.55, 0.9), 10, 2.2)

## Lava de Ignis (v0.13.0): rio e pocas marcadas com anel luminoso
## aplicam dano leve periodico (nunca morte instantanea: o HP para
## em 1, como o veneno). Pontes de basalto sao faixa segura.
func _in_lava() -> bool:
	if current_floor != 6 or player == null:
		return false
	var p := player.global_position
	# Pontes: faixa segura sobre o rio.
	for bridge_x in floor6_info.get("lava_bridges", []):
		if absf(p.x - float(bridge_x)) < 3.1 and absf(p.z - 2.0) < 8.5:
			return false
	for zone in floor6_info.get("lava_zones", []):
		var d := Vector2(p.x - (zone["pos"] as Vector3).x,
			p.z - (zone["pos"] as Vector3).z).length()
		if d < float(zone["raio"]):
			return true
	for pool in dynamic_pools:
		if str(pool.get("tipo", "")) != "lava":
			continue
		var d := Vector2(p.x - (pool["pos"] as Vector3).x,
			p.z - (pool["pos"] as Vector3).z).length()
		if d < float(pool["raio"]):
			return true
	return false

## Poca de lava temporaria (salamandra/Guardiao de Ignis).
func spawn_lava_pool(pos: Vector3, radius: float, duration: float) -> void:
	var node := Node3D.new()
	node.position = Vector3(pos.x, 0.1, pos.z)
	add_child(node)
	var disc := Prim.cylinder(node, radius, radius + 0.3, 0.14,
		Vector3.ZERO, Color(1, 0.46, 0.14))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(node, radius + 0.1, radius + 0.45,
		Vector3(0, 0.08, 0), Color(1, 0.78, 0.24), 1.15)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	Prim.ambient_particles(node, "BrasasPocaLava", Vector3(0, 0.45, 0),
		Vector3(radius * 0.8, 0.45, radius * 0.8),
		Color(1, 0.7, 0.34, 0.92), 16, 1.4,
		Vector3(0.2, 0.9, 0), Vector3.ZERO, 0.06, true, 24.0)
	Prim.label3d(node, "🔥", Vector3(0, 1.9, 0), Color(1, 0.8, 0.4), 68)
	dynamic_pools.append({"pos": Vector3(pos.x, 0, pos.z), "raio": radius,
		"ate": Time.get_ticks_msec() + int(duration * 1000.0), "node": node,
		"tipo": "lava"})
	spawn_burst(Vector3(pos.x, 0.7, pos.z), Color(1, 0.62, 0.28, 0.95), 32, 4.4)

func _update_lava(delta: float) -> void:
	if player == null or player_dead:
		return
	if not _in_lava():
		_lava_warned = false
		_lava_tick = 0.0
		return
	if not _lava_warned:
		_lava_warned = true
		toast("🔥 Lava! Saia da área marcada ou use as pontes.")
	_lava_tick += delta
	if _lava_tick >= 0.6:
		_lava_tick = 0.0
		# Dano leve: ~1,6% do HP maximo a cada 0,6s (minimo 3);
		# a lava sozinha nao mata (HP para em 1).
		var dmg := maxf(3.0, player.max_hp() * 0.016)
		player.hp = maxf(1.0, player.hp - dmg)
		spawn_damage_number(player.global_position + Vector3(0, 2.3, 0),
			int(round(dmg)), Color(1, 0.62, 0.28), "🔥 -")
		spawn_burst(player.global_position + Vector3(0, 1.0, 0),
			Color(1, 0.62, 0.28, 0.92), 10, 2.4)

## Arquipelago Celeste (v0.14.0): correntes de vento nas pontes
## empurram de leve a favor do caminho, rajadas de inimigos empurram
## por instantes e cair da ilha devolve o jogador ao ponto seguro
## mais proximo (centro de ilha ou meio de ponte), sem dano e sem
## perder progresso — o vento e gentil, nao punitivo.
func apply_gust(push: Vector3, duration: float) -> void:
	_gust_push = push
	_gust_timer = maxf(_gust_timer, duration)

## Empurrao das correntes fixas num ponto (0 fora das zonas).
func _wind_push_at(pos: Vector3) -> Vector3:
	if current_floor != 7:
		return Vector3.ZERO
	for zone in floor7_info.get("wind_zones", []):
		var d := Vector2(pos.x - (zone["pos"] as Vector3).x,
			pos.z - (zone["pos"] as Vector3).z).length()
		if d < float(zone["raio"]):
			return (zone["dir"] as Vector3) * float(zone["forca"])
	return Vector3.ZERO

## Redemoinho temporario do Guardiao Celeste: empurra para fora do
## circulo enquanto durar (sem dano; sair do circulo encerra).
func spawn_wind_pool(pos: Vector3, radius: float, duration: float) -> void:
	var node := Node3D.new()
	node.position = Vector3(pos.x, 0.1, pos.z)
	add_child(node)
	var disc := Prim.cylinder(node, radius, radius + 0.3, 0.14,
		Vector3.ZERO, Color(0.72, 0.92, 1))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(node, radius + 0.1, radius + 0.45,
		Vector3(0, 0.08, 0), Color(0.9, 0.97, 1), 1.15)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	Prim.ambient_particles(node, "RedemoinhoGuardiao", Vector3(0, 0.7, 0),
		Vector3(radius * 0.75, 0.7, radius * 0.75),
		Color(0.88, 0.96, 1, 0.92), 22, 1.3,
		Vector3(1.6, 1.1, 0), Vector3.ZERO, 0.07, true, 40.0)
	Prim.label3d(node, "💨", Vector3(0, 2.1, 0), Color(0.85, 0.96, 1), 68)
	dynamic_pools.append({"pos": Vector3(pos.x, 0, pos.z), "raio": radius,
		"ate": Time.get_ticks_msec() + int(duration * 1000.0), "node": node,
		"tipo": "vento"})
	spawn_burst(Vector3(pos.x, 0.7, pos.z), Color(0.85, 0.96, 1, 0.95),
		32, 4.4)

## Ponto seguro mais proximo (ilha/ponte) para a protecao de queda.
func _nearest_safe_point(pos: Vector3) -> Vector3:
	var best: Vector3 = floor7_info.get("spawn", pos)
	var best_d := 1e9
	for point in floor7_info.get("safe_points", []):
		var d := Vector2(pos.x - (point as Vector3).x,
			pos.z - (point as Vector3).z).length()
		if d < best_d:
			best_d = d
			best = point
	return best

func _update_celeste(delta: float) -> void:
	if player == null or player_dead:
		return
	if _gust_timer > 0.0:
		_gust_timer -= delta
		if _gust_timer <= 0.0:
			_gust_push = Vector3.ZERO
	if current_floor != 7:
		player.external_push = _gust_push
		return
	# Protecao de queda: abaixo das ilhas, o vento devolve o jogador
	# ao ponto seguro mais proximo, sem dano nem perda de progresso.
	if player.global_position.y < -6.0:
		var safe := _nearest_safe_point(player.global_position)
		dismount("")
		player.global_position = safe + Vector3(0, 0.6, 0)
		player.velocity = Vector3.ZERO
		_gust_timer = 0.0
		_gust_push = Vector3.ZERO
		player.external_push = Vector3.ZERO
		spawn_burst(player.global_position + Vector3(0, 1.2, 0),
			Color(0.85, 0.96, 1, 0.95), 36, 4.2)
		toast("💨 O vento te devolveu à ilha — sem perder nada!")
		save_now(false)
		return
	var push := _wind_push_at(player.global_position)
	if push.length() > 0.01 and not _wind_warned:
		_wind_warned = true
		toast("💨 Corrente de vento: ela empurra a favor da ponte.")
	elif push.length() <= 0.01:
		_wind_warned = false
	# Redemoinhos do Guardiao empurram para fora do circulo.
	for pool in dynamic_pools:
		if str(pool.get("tipo", "")) != "vento":
			continue
		var away := player.global_position - (pool["pos"] as Vector3)
		away.y = 0
		if away.length() > 0.05 and away.length() < float(pool["raio"]):
			push += away.normalized() * 2.4
	player.external_push = push + _gust_push

## Reino Esquecido (v0.15.0): circulos de almas marcados pelo Rei
## Esquecido (telegrafados) causam dano leve periodico e empurram
## para fora; sair encerra. HP para em 1, como veneno/lava.
func spawn_ghost_pool(pos: Vector3, radius: float, duration: float) -> void:
	var node := Node3D.new()
	node.position = Vector3(pos.x, 0.1, pos.z)
	add_child(node)
	var disc := Prim.cylinder(node, radius, radius + 0.3, 0.14,
		Vector3.ZERO, Color(0.62, 0.54, 0.96))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(node, radius + 0.1, radius + 0.45,
		Vector3(0, 0.08, 0), Color(0.88, 0.8, 1), 1.15)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	Prim.ambient_particles(node, "AlmasCirculoRei", Vector3(0, 0.6, 0),
		Vector3(radius * 0.75, 0.7, radius * 0.75),
		Color(0.82, 0.76, 1, 0.92), 20, 1.5,
		Vector3(0.25, 0.9, 0), Vector3.ZERO, 0.06, true, 30.0)
	Prim.label3d(node, "👻", Vector3(0, 2.0, 0), Color(0.85, 0.8, 1), 68)
	dynamic_pools.append({"pos": Vector3(pos.x, 0, pos.z), "raio": radius,
		"ate": Time.get_ticks_msec() + int(duration * 1000.0), "node": node,
		"tipo": "espectral"})
	spawn_burst(Vector3(pos.x, 0.7, pos.z), Color(0.82, 0.74, 1, 0.95),
		32, 4.4)

func _update_ghost(delta: float) -> void:
	if player == null or player_dead:
		return
	var inside := false
	for pool in dynamic_pools:
		if str(pool.get("tipo", "")) != "espectral":
			continue
		var away := player.global_position - (pool["pos"] as Vector3)
		away.y = 0
		if away.length() < float(pool["raio"]):
			inside = true
			# Empurra para fora do circulo (o vento e gentil, as almas nem tanto).
			if away.length() > 0.05 and current_floor == 8:
				player.external_push = away.normalized() * 2.2
	if current_floor == 8 and not inside:
		player.external_push = Vector3.ZERO
	if not inside:
		_ghost_warned = false
		_ghost_tick = 0.0
		return
	if not _ghost_warned:
		_ghost_warned = true
		toast("👻 Círculo de almas! Saia da área marcada.")
	_ghost_tick += delta
	if _ghost_tick >= 0.6:
		_ghost_tick = 0.0
		var dmg := maxf(3.0, player.max_hp() * 0.016)
		player.hp = maxf(1.0, player.hp - dmg)  # almas nao matam sozinhas
		spawn_damage_number(player.global_position + Vector3(0, 2.3, 0),
			int(round(dmg)), Color(0.82, 0.74, 1), "👻 -")
		spawn_burst(player.global_position + Vector3(0, 1.0, 0),
			Color(0.82, 0.74, 1, 0.92), 10, 2.4)

## Dominio Abissal (v0.16.0): mecanica de luz leve e legivel.
## A lanterna do jogador ilumina um raio quente ao redor (so no
## Andar 9); as zonas iluminadas (vila, santuario, cristais,
## cachoeiras, pontes, portais) regeneram HP/MP devagar. Fora
## delas o andar continua legivel — escuridao bonita, nunca breu.
const LANTERN_RADIUS := 15.0

func _ensure_lantern() -> void:
	if _lantern != null and is_instance_valid(_lantern):
		return
	_lantern = Node3D.new()
	_lantern.name = "LanternaJogador"
	add_child(_lantern)
	# Lanterna flutuante ao lado do jogador + anel do raio no chao.
	Prim.box_m(_lantern, Vector3(0.34, 0.44, 0.34), Vector3(0.85, 1.75, 0.25),
		Prim.tex_mat("wood_planks", Color(0.36, 0.3, 0.48), Vector2(1.2, 1)))
	Prim.sphere(_lantern, 0.17, Vector3(0.85, 1.75, 0.25),
		Color(1, 0.82, 0.45), 2.0, 0.95)
	Prim.cone_m(_lantern, 0.32, 0.3, Vector3(0.85, 2.12, 0.25),
		Prim.tex_mat("roof_tiles", Color(0.46, 0.32, 0.78), Vector2(1.6, 1)))
	Prim.ambient_particles(_lantern, "MotasLanterna", Vector3(0.85, 1.8, 0.25),
		Vector3(0.35, 0.4, 0.35), Color(1, 0.85, 0.55, 0.92),
		12, 1.4, Vector3(0.15, 0.55, 0), Vector3.ZERO, 0.04)
	var ring := Prim.torus(_lantern, 5.7, 6.0, Vector3(0, 0.12, 0),
		Color(1, 0.82, 0.48), 0.9)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.18)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lantern_light = OmniLight3D.new()
	_lantern_light.position = Vector3(0, 2.4, 0)
	_lantern_light.light_color = Color(1, 0.8, 0.48)
	_lantern_light.omni_range = LANTERN_RADIUS
	_lantern_light.light_energy = 1.35
	_lantern.add_child(_lantern_light)
	_lantern.visible = false

## True se o jogador esta numa zona iluminada segura do Andar 9.
func _in_lit_zone() -> bool:
	if current_floor != 9 or player == null:
		return false
	for zone in floor9_info.get("lit_zones", []):
		var d := Vector2(player.global_position.x - (zone["pos"] as Vector3).x,
			player.global_position.z - (zone["pos"] as Vector3).z).length()
		if d < float(zone["raio"]):
			return true
	return false

## Zona do vazio marcada pelo Senhor Abissal (telegrafada): puxa
## para o centro e causa dano leve periodico; sair encerra.
## HP para em 1, como veneno/lava/almas.
func spawn_void_pool(pos: Vector3, radius: float, duration: float) -> void:
	var node := Node3D.new()
	node.position = Vector3(pos.x, 0.1, pos.z)
	add_child(node)
	var disc := Prim.cylinder(node, radius, radius + 0.3, 0.14,
		Vector3.ZERO, Color(0.3, 0.14, 0.55))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(node, radius + 0.1, radius + 0.45,
		Vector3(0, 0.08, 0), Color(0.92, 0.6, 1), 1.4)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	Prim.ambient_particles(node, "MotasZonaVazio", Vector3(0, 0.6, 0),
		Vector3(radius * 0.75, 0.7, radius * 0.75),
		Color(0.92, 0.64, 1, 0.92), 20, 1.5,
		Vector3(0.25, 0.9, 0), Vector3.ZERO, 0.06, true, 30.0)
	Prim.label3d(node, "🌀", Vector3(0, 2.0, 0), Color(0.94, 0.72, 1), 68)
	dynamic_pools.append({"pos": Vector3(pos.x, 0, pos.z), "raio": radius,
		"ate": Time.get_ticks_msec() + int(duration * 1000.0), "node": node,
		"tipo": "vazio"})
	spawn_burst(Vector3(pos.x, 0.7, pos.z), Color(0.9, 0.6, 1, 0.95), 32, 4.4)

func _update_abyss(delta: float) -> void:
	if player == null or player_dead:
		if _lantern:
			_lantern.visible = false
		return
	_ensure_lantern()
	var on_abyss := current_floor == 9
	_lantern.visible = on_abyss
	if on_abyss:
		_lantern.global_position = player.global_position
		# Respiracao suave da chama (sem piscar a ponto de cansar).
		_lantern_light.light_energy = 1.35 \
			+ sin(Time.get_ticks_msec() / 420.0) * 0.08
	# Zonas iluminadas: regeneracao leve + avisos de leitura.
	if on_abyss and _in_lit_zone():
		if not _lit_warned:
			_lit_warned = true
			_dark_warned = false
			toast("🏮 Zona iluminada: HP e MP se recuperam devagar.")
		player.hp = minf(player.max_hp(),
			player.hp + player.max_hp() * 0.008 * delta)
		player.mp = minf(player.max_mp(),
			player.mp + player.max_mp() * 0.01 * delta)
	elif on_abyss:
		_lit_warned = false
		if not _dark_warned:
			_dark_warned = true
			toast("🌌 Escuridão: sua lanterna mostra o caminho.")
	# Zonas do vazio: puxam para o centro e ferem de leve.
	var inside := false
	for pool in dynamic_pools:
		if str(pool.get("tipo", "")) != "vazio":
			continue
		var to_center := (pool["pos"] as Vector3) - player.global_position
		to_center.y = 0
		if to_center.length() < float(pool["raio"]):
			inside = true
			if to_center.length() > 0.4 and on_abyss:
				player.external_push = to_center.normalized() * 2.0
	if on_abyss and not inside:
		player.external_push = Vector3.ZERO
	if not inside:
		_void_warned = false
		_void_tick = 0.0
		return
	if not _void_warned:
		_void_warned = true
		toast("🌀 Zona do vazio! Ela puxa para o centro — saia da área marcada.")
	_void_tick += delta
	if _void_tick >= 0.6:
		_void_tick = 0.0
		var dmg := maxf(3.0, player.max_hp() * 0.016)
		player.hp = maxf(1.0, player.hp - dmg)  # o vazio nao mata sozinho
		spawn_damage_number(player.global_position + Vector3(0, 2.3, 0),
			int(round(dmg)), Color(0.92, 0.64, 1), "🌀 -")
		spawn_burst(player.global_position + Vector3(0, 1.0, 0),
			Color(0.9, 0.6, 1, 0.92), 10, 2.4)

## Servos invocados pelo chefe (Rei: guarda espectral; Senhor:
## servos do vazio; Supremo: guardas celestiais): ate 3 (teto). Sao
## temporarios: nao dao XP, moedas, drops nem credito de missao, e
## se dissolvem quando o chefe cai ou o jogador troca de andar.
func spawn_boss_minions(boss: Node3D) -> void:
	var alive := 0
	for e in enemies:
		if e.summoned and not e.dead:
			alive += 1
	var want := mini(2, 3 - alive)
	if want <= 0:
		return
	for i in range(want):
		var ang := randf_range(0.0, TAU)
		var pos := boss.global_position \
			+ Vector3(sin(ang) * 5.0, 0.4, cos(ang) * 5.0)
		var abyss := str(boss.data.get("id", "")) == "senhor_abissal"
		var supreme := str(boss.data.get("id", "")) == "supremo_guardiao_trono"
		var minion := Enemy.new()
		add_child(minion)
		minion.setup(GameData.enemy_by_id(
			("sentinela_celestial" if i % 2 == 0 else "querubim_guardiao")
				if supreme else
			("devorador_vazio" if i % 2 == 0 else "cultista_umbral")
				if abyss else
			("cavaleiro_espectral" if i % 2 == 0 else "gargula_reino")),
			self, pos, 53 if supreme else 48 if abyss else 43,
			10 if supreme else 9 if abyss else 8)
		minion.summoned = true
		minion.rescale(int(player.state.get("level", 1)), true)
		enemies.append(minion)
		spawn_burst(pos + Vector3(0, 1.6, 0),
			Color(1, 0.88, 0.58, 0.98) if supreme
			else Color(0.82, 0.74, 1, 0.98), 36, 4.4)
	toast("🌅 O Supremo Guardião invoca guardas celestiais!"
		if str(boss.data.get("id", "")) == "supremo_guardiao_trono"
		else "👁 O Senhor Abissal invoca servos do vazio!"
		if str(boss.data.get("id", "")) == "senhor_abissal"
		else "👑 O Rei Esquecido invoca a guarda espectral!")

func _clear_boss_minions() -> void:
	var kept: Array = []
	for e in enemies:
		if e.summoned:
			spawn_burst(e.global_position + Vector3(0, 1.4, 0),
				Color(0.82, 0.74, 1, 0.9), 24, 3.6)
			e.queue_free()
		else:
			kept.append(e)
	enemies = kept

## Montarias (v0.13.0): transporte basico aprovado. Posse/selecao no
## save; invocar tem cast curto + recarga; nao monta em combate;
## desmonta ao lutar/interagir/usar portal; funciona em todos os
## andares; sem vantagem de combate (so +60% de velocidade).
static func ensure_mount_state(state: Dictionary) -> void:
	if not state.has("montarias") or not (state["montarias"] is Dictionary):
		state["montarias"] = {"possuidas": [], "selecionada": ""}
	var m: Dictionary = state["montarias"]
	if not m.has("possuidas") or not (m["possuidas"] is Array):
		m["possuidas"] = []
	if not m.has("selecionada"):
		m["selecionada"] = ""
	if str(m["selecionada"]) != "" and str(m["selecionada"]) not in m["possuidas"]:
		m["selecionada"] = str(m["possuidas"][0]) if not m["possuidas"].is_empty() else ""
	state["montarias"] = m

func owned_mounts() -> Array:
	if player == null:
		return []
	ensure_mount_state(player.state)
	return player.state["montarias"]["possuidas"]

func selected_mount() -> String:
	if player == null:
		return ""
	ensure_mount_state(player.state)
	return str(player.state["montarias"].get("selecionada", ""))

func grant_mount(mount_id: String) -> void:
	if player == null or not MOUNT_INFO.has(mount_id):
		return
	ensure_mount_state(player.state)
	var owned: Array = player.state["montarias"]["possuidas"]
	if mount_id not in owned:
		owned.append(mount_id)
		player.state["montarias"]["possuidas"] = owned
	if selected_mount() == "":
		player.state["montarias"]["selecionada"] = mount_id

func select_mount(mount_id: String) -> void:
	if player == null or mount_id not in owned_mounts():
		return
	player.state["montarias"]["selecionada"] = mount_id
	if player.mounted and player.mount_id != mount_id:
		player.set_mount_visual(mount_id)
		spawn_burst(player.global_position + Vector3(0, 1.4, 0),
			Color(0.85, 0.95, 1, 0.95), 30, 3.8)
	toast("%s Montaria selecionada: %s" % [
		str(MOUNT_INFO[mount_id]["icone"]), str(MOUNT_INFO[mount_id]["nome"])])
	if hud and hud.pause_panel.visible:
		hud.refresh_pause()
	save_now(false)

func in_combat() -> bool:
	if time_since_combat < 4.0:
		return true
	if player:
		for e in enemies:
			if not e.dead and int(e.floor_id) == current_floor \
					and str(e.state) == "chase" \
					and e.global_position.distance_to(
						player.global_position) < 10.0:
				return true
	return false

## Botao Montar/Descer do HUD (e tecla M).
func press_mount() -> void:
	if player == null or paused_game or player_dead:
		return
	if player.mounted:
		dismount("🐴 Você desmontou.")
		return
	if mount_cast_timer > 0.0:
		return
	if owned_mounts().is_empty():
		toast("🐴 Sem montaria ainda: conclua \"Selas para a jornada\" com Orun, nas Terras de Ignis (Andar 6).")
		return
	if mount_cooldown > 0.0:
		toast("🐴 Montaria descansando… %.0fs" % ceilf(mount_cooldown))
		return
	if in_combat():
		toast("⚔ Não dá para montar em combate!")
		return
	mount_cast_timer = MOUNT_CAST_TIME
	toast("%s Chamando %s…" % [str(MOUNT_INFO[selected_mount()]["icone"]),
		str(MOUNT_INFO[selected_mount()]["nome"])])

func _finish_mount_cast() -> void:
	var mount_id := selected_mount()
	if mount_id == "" or player == null or player_dead:
		return
	player.set_mount_visual(mount_id)
	mount_cooldown = MOUNT_COOLDOWN_TIME
	spawn_burst(player.global_position + Vector3(0, 1.2, 0),
		Color(0.85, 0.95, 1, 0.95), 36, 4.2)
	toast("%s Montado em %s! +60%% de velocidade (desmonta em combate)." % [
		str(MOUNT_INFO[mount_id]["icone"]), str(MOUNT_INFO[mount_id]["nome"])])
	save_now(false)

func dismount(reason := "") -> void:
	mount_cast_timer = 0.0
	if player == null or not player.mounted:
		return
	player.set_mount_visual("")
	mount_cooldown = maxf(mount_cooldown, 1.0)
	spawn_burst(player.global_position + Vector3(0, 1.0, 0),
		Color(0.85, 0.92, 1, 0.9), 22, 3.2)
	if reason != "":
		toast(reason)

func _update_mount(delta: float) -> void:
	mount_cooldown = maxf(0.0, mount_cooldown - delta)
	if mount_cast_timer > 0.0:
		if in_combat():
			mount_cast_timer = 0.0
			toast("⚔ Invocação interrompida pelo combate!")
		else:
			mount_cast_timer -= delta
			if mount_cast_timer <= 0.0:
				_finish_mount_cast()
	# Inimigo perseguindo de perto = combate: desmonta sozinho.
	if player and player.mounted:
		for e in enemies:
			if not e.dead and int(e.floor_id) == current_floor \
					and str(e.state) == "chase" \
					and e.global_position.distance_to(
						player.global_position) < 7.0:
				dismount("⚔ Combate! Você desmontou.")
				break

func _check_discovery() -> void:
	if player == null:
		return
	var discovered: Array = player.state.get("viagem", ["vila"])
	for point in _travel_plan():
		var point_id := str(point[0])
		if point_id in discovered:
			continue
		if player.global_position.distance_to(point[4]) < 16.0:
			discovered.append(point_id)
			player.state["viagem"] = discovered
			toast("🧭 Ponto de viagem descoberto: %s" % str(point[2]))
			save_now(false)
	# Missoes de exploracao (Ruinas Antigas, Caverna de Cristal...).
	for spec in EXPLORE_POINTS:
		if QuestSystem.is_active(player.state, str(spec[0])) \
				and player.global_position.distance_to(spec[2]) < float(spec[3]):
			_quest_event("explorar", str(spec[1]))

func travel_points() -> Array:
	var discovered: Array = []
	if player:
		discovered = player.state.get("viagem", ["vila"])
	var out: Array = []
	for point in _travel_plan():
		out.append({"id": str(point[0]), "icone": str(point[1]),
			"nome": str(point[2]), "descricao": str(point[3]),
			"pos": point[4], "descoberto": str(point[0]) in discovered})
	return out

func fast_travel(point_id: String) -> void:
	for point in travel_points():
		if str(point["id"]) == point_id and bool(point["descoberto"]):
			dismount("")
			toggle_village(false)
			player.global_position = (point["pos"] as Vector3) + Vector3(0, 0.6, 0)
			player.velocity = Vector3.ZERO
			spawn_burst(player.global_position + Vector3(0, 1.2, 0),
				Color(0.5, 0.95, 1, 0.95), 30, 3.6)
			toast("🧭 Você viajou para %s." % str(point["nome"]))
			save_now(false)
			return

func toggle_village(open: bool, mode := "missoes") -> void:
	if player == null or hud == null:
		return
	village_open = open
	paused_game = open
	get_tree().paused = open
	if open:
		hud.village_panel.mode = mode
	hud.set_village_visible(open)
	if open:
		hud.village_panel.refresh()
	else:
		save_now(false)

func accept_quest(quest_id: String) -> void:
	var result := QuestSystem.accept_side(player.state, quest_id)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		save_now(false)

func shop_buy(item_id: String, price: int) -> void:
	# Comerciante (v0.8.0): desconto conforme o nivel.
	price = maxi(1, int(round(float(price)
		* (1.0 - ProfessionSystem.merchant_buy_discount(player.state)))))
	if int(player.state["moedas"]) < price:
		toast("Moedas insuficientes.")
		return
	if item_id == "pocao_hp":
		player.state["pocoes_hp"] = int(player.state.get("pocoes_hp", 0)) + 1
	elif item_id == "pocao_mp":
		player.state["pocoes_mp"] = int(player.state.get("pocoes_mp", 0)) + 1
	elif not ItemSystem.add_item(player.state, ItemSystem.make_instance(item_id)):
		toast("Mochila cheia!")
		return
	player.state["moedas"] = int(player.state["moedas"]) - price
	if ProfessionSystem.is_learned(player.state, "comerciante"):
		ProfessionSystem.gain_xp(player.state, "comerciante", 4)
	toast("🪙 Comprou %s por %d moedas." % [
		str(ItemSystem.def_by_id(item_id).get("nome", item_id)), price])
	_quest_event("coleta", "")
	save_now(false)

func sell_price(inst: Dictionary) -> int:
	var def := ItemSystem.def_by_id(str(inst["id"]))
	var base := 8
	match str(def.get("tipo", "")):
		"equipamento":
			base = 45 + ItemSystem.rarity_rank(str(inst.get("raridade", "comum"))) * 55 \
				+ int(inst.get("aprimoramento", 0)) * 12
		"material":
			base = 7
		"pedra":
			base = 60
		"consumivel":
			base = 18
	var total := base * int(inst.get("qtd", 1))
	# Comerciante (v0.8.0): bonus de venda conforme o nivel.
	if player:
		total = int(round(float(total)
			* (1.0 + ProfessionSystem.merchant_sell_bonus(player.state))))
	return total

func shop_sell(uid: String) -> void:
	var inv: Array = player.state.get("inventario", [])
	for i in range(inv.size()):
		if str(inv[i].get("uid", "")) == uid:
			var price: int = sell_price(inv[i])
			var name := ItemSystem.display_name(inv[i])
			inv.remove_at(i)
			player.state["moedas"] = int(player.state["moedas"]) + price
			if ProfessionSystem.is_learned(player.state, "comerciante"):
				ProfessionSystem.gain_xp(player.state, "comerciante", 4)
			ItemSystem.sync_legacy_materials(player.state)
			toast("🪙 Vendeu %s por %d moedas." % [name, price])
			save_now(false)
			return

## Evento de missao: conclui, aplica recompensas e avisa.
func _quest_event(event: String, target: String) -> void:
	if player == null:
		return
	var completed := QuestSystem.record_event(player.state, event, target)
	for quest_id in completed:
		var quest := QuestSystem.by_id(str(quest_id))
		var reward: Dictionary = quest.get("recompensa", {})
		var parts: Array = []
		if int(reward.get("moedas", 0)) > 0:
			player.state["moedas"] = int(player.state["moedas"]) + int(reward["moedas"])
			parts.append("+%d moedas" % int(reward["moedas"]))
		if int(reward.get("pocao_hp", 0)) > 0:
			player.state["pocoes_hp"] = int(player.state.get("pocoes_hp", 0)) + int(reward["pocao_hp"])
			parts.append("+%d poção HP" % int(reward["pocao_hp"]))
		if int(reward.get("pocao_mp", 0)) > 0:
			player.state["pocoes_mp"] = int(player.state.get("pocoes_mp", 0)) + int(reward["pocao_mp"])
			parts.append("+%d poção MP" % int(reward["pocao_mp"]))
		if bool(reward.get("montaria", false)):
			grant_mount("cavalo")
			grant_mount("lobo_gigante")
			parts.append("🐴🐺 Montarias: Cavalo e Lobo Gigante! Toque em Montar no HUD")
		if reward.has("item"):
			var inst := ItemSystem.make_instance(str(reward["item"]),
				str(reward.get("raridade", "comum")), 1, _rng)
			if ItemSystem.add_item(player.state, inst):
				parts.append(ItemSystem.display_name(inst))
		toast("📜 Missão concluída: %s! %s" % [str(quest["nome"]),
			" · ".join(parts)])
		spawn_burst(player.global_position + Vector3(0, 1.6, 0),
			Color(1, 0.88, 0.4, 0.98), 36, 4.2)
		if int(reward.get("xp", 0)) > 0:
			_gain_xp_with_panel(int(reward["xp"]))
	if not completed.is_empty():
		save_now(false)

func toggle_pause() -> void:
	if player == null or hud == null or inventory_open or professions_open or racial_open:
		return
	paused_game = not paused_game
	get_tree().paused = paused_game
	hud.pause_panel.visible = paused_game
	if paused_game:
		hud.refresh_pause()
	else:
		save_now(false)

func toggle_inventory(open: bool) -> void:
	if player == null or hud == null:
		return
	inventory_open = open
	paused_game = open
	get_tree().paused = open
	hud.set_inventory_visible(open)
	if open:
		hud.inventory_panel.refresh()
	else:
		save_now(false)

func equip_item(uid: String) -> void:
	var result := ItemSystem.equip(player.state, uid)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_equipment()
		save_now(false)

func unequip_item(slot: String) -> void:
	var result := ItemSystem.unequip(player.state, slot)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_equipment()
		save_now(false)

func enhance_item(uid: String) -> void:
	var result := ItemSystem.try_enhance(player.state, uid, _rng, -1.0,
		ProfessionSystem.blacksmith_coin_discount(player.state),
		ProfessionSystem.blacksmith_chance_bonus(player.state))
	if bool(result["ok"]) and ProfessionSystem.is_learned(player.state, "ferreiro"):
		ProfessionSystem.gain_xp(player.state, "ferreiro", 6)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_equipment()
		if bool(result.get("sucesso", false)):
			spawn_burst(player.global_position + Vector3(0, 1.6, 0),
				Color(1, 0.85, 0.35, 0.98), 30, 3.6)
		save_now(false)

var skills_open := false

func toggle_skills(open: bool) -> void:
	if player == null or hud == null:
		return
	skills_open = open
	paused_game = open
	get_tree().paused = open
	hud.set_skills_visible(open)
	if open:
		hud.skills_panel.refresh()
	else:
		save_now(false)

func learn_skill(skill_id: String) -> void:
	var result := SkillSystem.learn(player.state, skill_id)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_skills()
		hud.refresh_skill_slots()
		save_now(false)

func respec_skills() -> void:
	var result := SkillSystem.respec(player.state, time_since_combat < 4.0)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_skills()
		hud.refresh_skill_slots()
		save_now(false)

func assign_skill_slot(skill_id: String, slot: int) -> void:
	var result := SkillSystem.assign_slot(player.state, skill_id, slot)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		hud.refresh_skill_slots()
		save_now(false)

func choose_specialization(spec_id: String) -> void:
	var result := SkillSystem.choose_specialization(player.state, spec_id)
	toast(str(result["mensagem"]))
	if bool(result["ok"]):
		player.refresh_skills()
		hud.refresh_skill_slots()
		spawn_burst(player.global_position + Vector3(0, 1.6, 0),
			Color(1, 0.85, 0.35, 0.98), 44, 4.6)
		save_now(false)

func toggle_shadows() -> void:
	shadows_on = not shadows_on
	day_cycle.set_shadows(shadows_on)
	toast("Sombras " + ("ligadas." if shadows_on else "desligadas (mais desempenho)."))

func spend_attribute(key: String) -> void:
	if player == null or int(player.state["unspent"]) <= 0:
		return
	player.state["unspent"] = int(player.state["unspent"]) - 1
	player.state["attrs"][key] = int(player.state["attrs"][key]) + 1
	player.hp = minf(player.max_hp(), player.hp + 10.0)
	hud.refresh_pause()
	save_now(false)

# ---------------------------------------------------------------- combate
func nearest_enemy(from: Vector3, max_dist: float) -> Node3D:
	var best: Node3D = null
	var best_d := max_dist
	for e in enemies:
		if e.dead or int(e.floor_id) != current_floor:
			continue
		var d := from.distance_to(e.global_position)
		if d < best_d:
			best_d = d
			best = e
	return best

func melee_hit(_attacker: Node3D, reach: float, mult: float, heavy: bool) -> void:
	time_since_combat = 0.0
	var facing := Vector3(sin(player.facing_yaw), 0, cos(player.facing_yaw))
	var hit_any := false
	for e in enemies:
		if e.dead:
			continue
		var to: Vector3 = e.global_position - player.global_position
		to.y = 0
		if to.length() <= reach + 0.5 * float(e.data.get("escala", 1.0)):
			if to.length() < 0.8 or facing.angle_to(to.normalized()) < deg_to_rad(75):
				_deal_damage(e, mult, heavy)
				hit_any = true
	if hit_any:
		_slash_effect(player.global_position + facing * 1.6 + Vector3(0, 1.3, 0), Color.html(str(player.class_data["cor"])))

## mult = combo (1/1.1/1.45) ou multiplicador da habilidade. O dano
## final sai das formulas v0.4.1: poder (nivel+atributos+equipamentos)
## x mult x variacao x critico - defesa fisica/magica do alvo.
func _deal_damage(enemy: Node3D, mult: float, heavy: bool) -> void:
	var crit := _rng.randf() < player.crit_chance()
	var magic := player.is_magic_class()
	var target_def := float(enemy.scaled.get("def_mag" if magic else "def_fis", 0.0))
	var result := Combat.resolve_damage(player.attack_power(), mult, crit,
		player.crit_multiplier(),
		_rng.randf_range(Combat.VARIANCE_MIN, Combat.VARIANCE_MAX),
		target_def, enemy.level())
	enemy.take_damage(float(result["dano"]), player.global_position, crit)
	# Roubo de vida da Furia Primal (feral, v0.9.0).
	if player.buff_value("lifesteal") > 0.0 and not player.dead:
		player.hp = minf(player.max_hp(), player.hp
			+ float(result["dano"]) * player.buff_value("lifesteal"))
	spawn_burst(enemy.global_position + Vector3(0, 1.1, 0),
		Color(1, 0.85, 0.4, 0.95) if crit else Color(1, 0.95, 0.8, 0.9),
		22 if crit else 12, 3.8 if crit else 2.8)
	if heavy:
		time_since_combat = 0.0

## Ataque basico a distancia (correcao v0.4.0): magos soltam magia de
## verdade — projetil com viagem, mira no alvo travado e impacto.
## Sem custo de MP; combo varia elemento/cor e forca.
func ranged_attack(_attacker: Node3D, mult: float, combo_step: int) -> void:
	time_since_combat = 0.0
	var class_id := str(player.state.get("classe", ""))
	var dir := Vector3(sin(player.facing_yaw), 0, cos(player.facing_yaw))
	var target := nearest_enemy(player.global_position, 17.0)
	var origin := player.global_position + Vector3(0, 1.55, 0) + dir * 0.7
	if target:
		dir = (target.global_position + Vector3(0, 1.0, 0) - origin).normalized()
	var color := Color.html(str(player.class_data["cor"]))
	var label := ""
	match class_id:
		"mago_elemental":
			color = [Color(1, 0.5, 0.16), Color(0.55, 0.85, 1), Color(1, 0.9, 0.3)][combo_step - 1]
			label = ["Fogo", "Gelo", "Raio"][combo_step - 1]
		"mago_arcano":
			color = Color(0.66, 0.42, 1)
			label = "Arcano"
		"arqueiro":
			color = Color(0.55, 0.95, 0.55)
		"clerigo":
			color = Color(1, 0.92, 0.55)
			label = "Luz"
		"invocador":
			color = Color(0.35, 0.95, 0.85)
			label = "Espírito"
	var orb := Node3D.new()
	orb.name = "ProjetilBasico"
	orb.position = origin
	add_child(orb)
	if class_id == "arqueiro":
		var shaft := Prim.cylinder(orb, 0.02, 0.02, 0.78, Vector3.ZERO, Color(0.75, 0.58, 0.36))
		shaft.rotation.x = deg_to_rad(90)
		Prim.cone(orb, 0.05, 0.16, Vector3(0, 0, 0.46), Color(0.88, 0.9, 0.94)).rotation.x = deg_to_rad(90)
		Prim.box(orb, Vector3(0.02, 0.14, 0.18), Vector3(0, 0, -0.34), color)
		orb.look_at(origin + dir)
	else:
		Prim.sphere(orb, 0.2, Vector3.ZERO, color, 1.5)
		Prim.sphere(orb, 0.11, Vector3.ZERO, Color.WHITE, 1.3)
		if class_id == "mago_arcano":
			var ring := Prim.torus(orb, 0.24, 0.3, Vector3.ZERO, Color(0.85, 0.7, 1), 1.0)
			ring.rotation.x = deg_to_rad(65)
		Prim.ambient_particles(orb, "RastroMagia", Vector3.ZERO, Vector3(0.07, 0.07, 0.07),
			Color(color.r, color.g, color.b, 0.95), 30, 0.42,
			Vector3(0, 0.3, 0), Vector3.ZERO, 0.065)
	projectiles.append({"node": orb, "vel": dir * 21.0, "mult": mult,
		"life": 1.4, "cor": color, "rotulo": label, "alvo": target})

func cast_skill(_caster: Node3D, skill: Dictionary) -> void:
	time_since_combat = 0.0
	var damage := float(skill.get("dano_mult", 1.0))  # multiplicador (v0.4.1)
	var accent := Color.html(str(player.class_data["cor"]))
	var efeito: Dictionary = skill.get("efeito", {})
	var tipo := str(efeito.get("tipo", skill.get("tipo", "")))
	match tipo:
		"dano_dash", "dash":
			var dir := Vector3(sin(player.facing_yaw), 0, cos(player.facing_yaw))
			var target := nearest_enemy(player.global_position, 9.0)
			if target:
				var to := target.global_position - player.global_position
				to.y = 0
				dir = to.normalized()
				player.facing_yaw = atan2(dir.x, dir.z)
			player.dodge_dir = dir
			player.dodge_timer = 0.22
			_slash_effect(player.global_position + dir * 2.0 + Vector3(0, 1.3, 0), accent)
			for e in enemies:
				if not e.dead and e.global_position.distance_to(player.global_position + dir * 3.0) < 3.2:
					_deal_damage(e, damage, true)
		"dano_projetil", "projetil":
			var dir := Vector3(sin(player.facing_yaw), 0, cos(player.facing_yaw))
			var target := nearest_enemy(player.global_position, 16.0)
			if target:
				player.facing_yaw = atan2(target.global_position.x - player.global_position.x,
					target.global_position.z - player.global_position.z)
				dir = (target.global_position + Vector3(0, 0.8, 0) - (player.global_position + Vector3(0, 1.5, 0))).normalized()
			var orb := Node3D.new()
			orb.position = player.global_position + Vector3(0, 1.5, 0) + dir * 0.8
			add_child(orb)
			Prim.sphere(orb, 0.26, Vector3.ZERO, accent, 1.4)
			Prim.sphere(orb, 0.15, Vector3.ZERO, Color.WHITE, 1.2)
			Prim.ambient_particles(orb, "Rastro", Vector3.ZERO, Vector3(0.08, 0.08, 0.08),
				Color(accent.r, accent.g, accent.b, 0.9), 26, 0.45,
				Vector3(0, 0.4, 0), Vector3.ZERO, 0.07)
			projectiles.append({"node": orb, "vel": dir * 20.0, "mult": damage, "life": 1.6, "alvo": target})
		"dano_aoe", "aoe":
			var ring := Prim.torus(self, 3.4, 3.9, player.global_position + Vector3(0, 0.5, 0), accent, 1.2)
			ring.rotation.x = deg_to_rad(90)
			ring.scale = Vector3(0.2, 0.2, 0.2)
			var tw := create_tween()
			tw.tween_property(ring, "scale", Vector3.ONE, 0.35)
			tw.tween_callback(ring.queue_free)
			spawn_burst(player.global_position + Vector3(0, 0.9, 0),
				Color(accent.r, accent.g, accent.b, 0.95), 34, 5.2)
			for e in enemies:
				if not e.dead and e.global_position.distance_to(player.global_position) < 4.6:
					_deal_damage(e, damage, true)
		"escudo":
			player.shield = player.max_hp() * float(efeito.get("valor", 0.25))
			spawn_damage_number(player.global_position + Vector3(0, 2.4, 0),
				int(player.shield), Color(0.55, 0.85, 1), "🛡 +")
			_slash_effect(player.global_position + Vector3(0, 1.4, 0), Color(0.55, 0.85, 1))
			spawn_burst(player.global_position + Vector3(0, 1.2, 0), Color(0.55, 0.85, 1, 0.95), 26, 2.6)
		"buff":
			player.buffs[str(efeito.get("stat", "dano"))] = {
				"valor": float(efeito.get("valor", 0.2)),
				"tempo": float(efeito.get("duracao", 8.0))}
			_slash_effect(player.global_position + Vector3(0, 1.4, 0), accent)
			spawn_burst(player.global_position + Vector3(0, 1.2, 0),
				Color(accent.r, accent.g, accent.b, 0.95), 26, 2.6)
		"cura":
			var healed := Combat.heal_amount(player.max_hp(), player.attrs()) \
				* float(efeito.get("valor", 1.0)) \
				* (1.0 + float(player.passives.get("cura_pct", 0.0)))
			player.hp = minf(player.max_hp(), player.hp + healed)
			spawn_damage_number(player.global_position + Vector3(0, 2.4, 0), int(healed), Color(0.5, 1, 0.6), "+")
			_slash_effect(player.global_position + Vector3(0, 1.4, 0), Color(0.6, 1, 0.7))
			spawn_burst(player.global_position + Vector3(0, 1.2, 0), Color(0.55, 1, 0.65, 0.95), 26, 2.6)
	toast(str(skill.get("icone", "✦")) + " " + str(skill["nome"]) + "!")

## Evento da cadeia de missao racial (v0.9.0): aplica recompensas,
## anuncia etapa/despertar e salva. Recompensas do RacialSystem.
func _racial_event(event: String, target: String, elite := false) -> void:
	if player == null:
		return
	var result := RacialSystem.record_event(player.state, event, target, elite)
	if not bool(result["avancou"]) or int(result["etapa_concluida"]) < 0:
		return
	var reward: Dictionary = result["recompensa"]
	if int(reward.get("moedas", 0)) > 0:
		player.state["moedas"] = int(player.state["moedas"]) + int(reward["moedas"])
	if int(reward.get("pocao_hp", 0)) > 0:
		player.state["pocoes_hp"] = int(player.state.get("pocoes_hp", 0)) \
			+ int(reward["pocao_hp"])
	var levels := RacialSystem.gain_xp(player.state,
		int(reward.get("xp_racial", 0)))
	if levels > 0:
		player.refresh_skills()
	toast(str(result["mensagem"]))
	var color := Color.html(str(RacialSystem.info(
		RacialSystem.race_of(player.state)).get("cor", "#F59E0B")))
	spawn_burst(player.global_position + Vector3(0, 1.6, 0),
		Color(color.r, color.g, color.b, 0.98),
		64 if bool(result["despertar"]) else 36,
		6.0 if bool(result["despertar"]) else 4.2)
	_racial_ring(color, 5.5 if bool(result["despertar"]) else 3.2)
	if bool(result["despertar"]):
		shake_camera(0.35)
		_racial_wings(color, 4.0)
	if int(reward.get("xp", 0)) > 0:
		_gain_xp_with_panel(int(reward["xp"]))
	save_now(false)

func _racial_ring(color: Color, radius: float) -> void:
	var ring := Prim.torus(self, radius * 0.88, radius,
		player.global_position + Vector3(0, 0.5, 0), color, 1.3)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(0.15, 0.15, 0.15)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3.ONE, 0.45)
	tw.tween_property(ring, "position:y",
		player.global_position.y + 1.6, 0.45)
	tw.chain().tween_callback(ring.queue_free)

## Asas temporarias do despertar (draconiano/celestial): primitivas
## originais em camadas, somem sozinhas. Planar celestial e so queda
## lenta nesta versao; voo completo segue pendente (docs/racas.md).
func _racial_wings(color: Color, duration: float) -> void:
	var wings := Node3D.new()
	wings.position = Vector3(0, 1.55, -0.3)
	player.body_root.add_child(wings)
	for sx in [-1.0, 1.0]:
		for i in range(4):
			var feather := Prim.box(wings,
				Vector3(1.25 - i * 0.18, 0.3, 0.05),
				Vector3(sx * (0.82 + i * 0.14), 0.34 - i * 0.3, -i * 0.05),
				color.lightened(0.1 * i) if i % 2 == 0
					else color.darkened(0.18), 0.7)
			feather.rotation.z = deg_to_rad(sx * (42 - i * 15))
			feather.rotation.y = deg_to_rad(-sx * 20)
	wings.scale = Vector3(0.2, 0.2, 0.2)
	var tw := create_tween()
	tw.tween_property(wings, "scale", Vector3.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(maxf(duration - 0.8, 0.1))
	tw.tween_property(wings, "scale", Vector3(0.05, 0.05, 0.05), 0.4)
	tw.tween_callback(wings.queue_free)

func _racial_aoe(radius: float, mult: float, color: Color) -> int:
	_racial_ring(color, radius)
	spawn_burst(player.global_position + Vector3(0, 1.1, 0),
		Color(color.r, color.g, color.b, 0.97), 48, 5.6)
	var hits := 0
	for e in enemies:
		if e.dead or int(e.floor_id) != current_floor:
			continue
		if e.global_position.distance_to(player.global_position) < radius:
			_deal_damage(e, mult, true)
			hits += 1
	return hits

func _racial_heal(fraction: float, color: Color) -> void:
	var healed := player.max_hp() * fraction \
		* (1.0 + float(player.passives.get("cura_pct", 0.0)))
	player.hp = minf(player.max_hp(), player.hp + healed)
	spawn_damage_number(player.global_position + Vector3(0, 2.4, 0),
		int(healed), Color(0.5, 1, 0.6), "+")
	spawn_burst(player.global_position + Vector3(0, 1.2, 0),
		Color(color.r, color.g, color.b, 0.95), 30, 2.8)

func _racial_shield(fraction: float, color: Color) -> void:
	player.shield = maxf(player.shield, player.max_hp() * fraction)
	spawn_damage_number(player.global_position + Vector3(0, 2.4, 0),
		int(player.shield), color, "🛡 +")
	_racial_ring(color, 1.5)

func _racial_buff(stat: String, value: float, duration: float) -> void:
	player.buffs[stat] = {"valor": value, "tempo": duration}

## Ativa racial e despertar (v0.9.0): efeitos por raca reutilizando
## formulas de dano v0.4.1, escudo/cura/buffs e projeteis existentes.
func cast_racial(_caster: Node3D, ability: Dictionary,
		awakening: bool) -> void:
	time_since_combat = 0.0
	var race_id := RacialSystem.race_of(player.state)
	var color := Color.html(str(RacialSystem.info(race_id).get("cor", "#F59E0B")))
	var mult := float(ability.get("dano_mult", 0.0))
	var facing := Vector3(sin(player.facing_yaw), 0, cos(player.facing_yaw))
	_slash_effect(player.global_position + Vector3(0, 1.4, 0), color)
	if not awakening:
		match race_id:
			"humano":
				_racial_shield(0.25, color)
				_racial_buff("velocidade", 0.10, 6.0)
				player.unstoppable_timer = 6.0
			"elfo":
				_racial_heal(0.22, color)
				_racial_buff("regen", 0.012, 8.0)
			"anao":
				_racial_shield(0.12, color)
				_racial_buff("defesa", 0.15, 25.0)
				_racial_buff("coleta", 1.0, 25.0)
			"draconiano":
				# Sopro elemental em cone.
				for i in range(5):
					spawn_burst(player.global_position + Vector3(0, 1.4, 0)
						+ facing * (1.2 + i * 1.3),
						Color(1, 0.55, 0.2, 0.95), 18, 3.4)
				for e in enemies:
					if e.dead or int(e.floor_id) != current_floor:
						continue
					var to: Vector3 = e.global_position - player.global_position
					to.y = 0
					if to.length() < 7.5 and to.length() > 0.1 \
							and facing.angle_to(to.normalized()) < deg_to_rad(42):
						_deal_damage(e, mult, true)
			"feral":
				var target := nearest_enemy(player.global_position, 10.0)
				var dir := facing
				if target:
					var to := target.global_position - player.global_position
					to.y = 0
					dir = to.normalized()
					player.facing_yaw = atan2(dir.x, dir.z)
				player.dodge_dir = dir
				player.dodge_timer = 0.24
				_racial_buff("dano", 0.15, 8.0)
				_racial_buff("critico", 0.10, 8.0)
				if target:
					_deal_damage(target, mult, true)
			"etereo":
				player.dodge_dir = facing
				player.dodge_timer = 0.3
				player.phase_timer = 0.7
				_racial_aoe(2.8, mult, color)
			"umbrano":
				var target := nearest_enemy(player.global_position, 12.0)
				spawn_burst(player.global_position + Vector3(0, 1.1, 0),
					Color(0.35, 0.2, 0.6, 0.95), 30, 3.2)
				if target:
					var to := target.global_position - player.global_position
					to.y = 0
					var dir := to.normalized()
					player.global_position = target.global_position - dir * 1.5 \
						+ Vector3(0, 0.2, 0)
					player.facing_yaw = atan2(dir.x, dir.z)
					player.rotation.y = player.facing_yaw
					_deal_damage(target, mult, true)
				else:
					player.global_position += facing * 4.0
				spawn_burst(player.global_position + Vector3(0, 1.1, 0),
					Color(0.55, 0.35, 0.95, 0.95), 30, 3.2)
				_racial_buff("critico", 0.12, 6.0)
			"celestial":
				_racial_heal(0.25, color)
				_racial_shield(0.15, color)
	else:
		shake_camera(0.3)
		match race_id:
			"humano":
				_racial_aoe(5.0, mult, color)
				_racial_buff("dano", 0.25, 10.0)
				_racial_buff("velocidade", 0.15, 10.0)
				player.unstoppable_timer = 10.0
			"elfo":
				# Salva ancestral: projeteis teleguiados + area ao redor.
				var targets: Array = []
				for e in enemies:
					if not e.dead and int(e.floor_id) == current_floor \
							and e.global_position.distance_to(
								player.global_position) < 16.0:
						targets.append(e)
				targets.sort_custom(func(a: Node3D, b: Node3D) -> bool:
					return a.global_position.distance_to(player.global_position) \
						< b.global_position.distance_to(player.global_position))
				for i in range(mini(5, targets.size())):
					var t: Node3D = targets[i]
					var origin := player.global_position + Vector3(0, 2.6, 0)
					var orb := Node3D.new()
					orb.position = origin
					add_child(orb)
					Prim.sphere(orb, 0.2, Vector3.ZERO, color, 1.5)
					Prim.sphere(orb, 0.1, Vector3.ZERO, Color.WHITE, 1.3)
					var dir := (t.global_position + Vector3(0, 1.0, 0)
						- origin).normalized()
					projectiles.append({"node": orb, "vel": dir * 19.0,
						"mult": mult * 0.55, "life": 1.6, "cor": color,
						"rotulo": "Ancestral", "alvo": t})
				_racial_aoe(4.0, mult * 0.6, color)
			"anao":
				_racial_shield(0.35, color)
				_racial_buff("defesa", 0.20, 10.0)
				_racial_aoe(5.5, mult, Color.html("#B45309"))
			"draconiano":
				_racial_wings(color, 10.0)
				_racial_buff("dano", 0.20, 10.0)
				_racial_buff("defesa", 0.15, 10.0)
				_racial_aoe(6.0, mult, Color(1, 0.55, 0.2))
			"feral":
				_racial_buff("dano", 0.30, 10.0)
				_racial_buff("velocidade_ataque", 0.30, 10.0)
				_racial_buff("lifesteal", 0.18, 10.0)
				_racial_buff("velocidade", 0.15, 10.0)
				_racial_aoe(4.5, mult, color)
			"etereo":
				player.phase_timer = 1.2
				_racial_buff("velocidade", 0.10, 8.0)
				_racial_aoe(6.5, mult, color)
			"umbrano":
				_racial_buff("critico", 0.15, 10.0)
				_racial_buff("dano", 0.15, 10.0)
				_racial_aoe(6.0, mult, Color.html("#7C3AED"))
			"celestial":
				_racial_wings(Color.html("#FDE68A"), 12.0)
				player.glide_timer = 12.0
				_racial_heal(0.30, color)
				_racial_buff("regen", 0.01, 12.0)
				_racial_aoe(6.0, mult, Color.html("#FACC15"))
	toast("%s %s!" % [str(ability.get("icone", "🧬")), str(ability["nome"])])
	save_now(false)

func _update_projectiles(delta: float) -> void:
	var alive: Array = []
	for p in projectiles:
		p["life"] = float(p["life"]) - delta
		var node: Node3D = p["node"]
		# Mira assistida suave no alvo travado (magia/flecha nao erra por
		# movimento lateral pequeno do monstro).
		var alvo: Variant = p.get("alvo", null)
		if alvo != null and is_instance_valid(alvo) and not alvo.dead:
			var desired: Vector3 = (alvo.global_position + Vector3(0, 1.0, 0) - node.position).normalized() * (p["vel"] as Vector3).length()
			p["vel"] = (p["vel"] as Vector3).lerp(desired, clampf(delta * 7.0, 0.0, 1.0))
		node.position += (p["vel"] as Vector3) * delta
		var hit := false
		for e in enemies:
			if not e.dead and e.global_position.distance_to(node.position) < 1.6 * float(e.data.get("escala", 1.0)):
				_deal_damage(e, float(p.get("mult", 1.0)), true)
				hit = true
				break
		if hit or float(p["life"]) <= 0.0 or node.position.y < 0.1:
			var hit_color: Color = p.get("cor", Color(1, 0.8, 0.4))
			_slash_effect(node.position, hit_color)
			spawn_burst(node.position, Color(hit_color.r, hit_color.g, hit_color.b, 0.95), 16, 3.2)
			node.queue_free()
		else:
			alive.append(p)
	projectiles = alive

func spawn_burst(pos: Vector3, color: Color, amount := 16, speed := 3.2) -> void:
	Prim.burst(self, pos, color, amount, speed)

func _slash_effect(pos: Vector3, color: Color) -> void:
	# Arco duplo (cor da classe + nucleo branco) e faiscas — golpe com suco.
	for spec in [[0.7, 0.95, color, 1.0], [0.55, 0.72, Color.WHITE, 1.3]]:
		var arc := Prim.torus(self, spec[0], spec[1], pos, spec[2], spec[3])
		arc.rotation.y = player.facing_yaw if player else 0.0
		arc.scale = Vector3(0.4, 0.4, 0.4)
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(arc, "scale", Vector3(1.6, 1.6, 1.6), 0.24)
		tw.tween_property(arc, "rotation:z", deg_to_rad(150), 0.24)
		tw.chain().tween_callback(arc.queue_free)
	spawn_burst(pos, Color(color.r, color.g, color.b, 0.95), 14, 3.4)

func spawn_damage_number(pos: Vector3, amount: int, color: Color, prefix := "") -> void:
	var label := Label3D.new()
	label.text = prefix + (str(amount) if amount != 0 else "")
	label.position = pos
	label.font_size = 72
	label.modulate = color
	label.outline_size = 14
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	add_child(label)
	label.scale = Vector3.ONE * 0.55
	var pop := create_tween()
	pop.tween_property(label, "scale", Vector3.ONE * 1.12, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(label, "scale", Vector3.ONE, 0.1)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(label, "position:y", pos.y + 1.1, 0.85)
	tw.tween_property(label, "modulate:a", 0.0, 0.85)
	tw.chain().tween_callback(label.queue_free)

func damage_player(amount: float, _from: Node3D, magic := false) -> void:
	if player == null or player_dead:
		return
	dismount("⚔ Combate! Você desmontou.")
	player.take_damage(amount, magic)

func _stat_snapshot() -> Dictionary:
	var b := player.attack_breakdown()
	return {"hp": player.max_hp(), "mp": player.max_mp(),
		"vigor": player.max_vigor(), "dano_min": float(b["minimo"]),
		"dano_max": float(b["maximo"]),
		"reducao": float(player.defenses()["reducao_fisica"])}

func on_enemy_killed(enemy: Node3D, coins: int) -> void:
	time_since_combat = 0.0
	if enemy.summoned:
		# Guarda invocada: dissolve sem XP/moedas/drops/missao.
		spawn_burst(enemy.global_position + Vector3(0, 1.4, 0),
			Color(0.82, 0.74, 1, 0.95), 30, 4.0)
		toast("🌅 O guarda celestial se dissolveu em luz." if int(enemy.floor_id) == 10
			else "🌀 O servo do vazio se dissolveu." if int(enemy.floor_id) == 9
			else "👻 A guarda espectral se dissolveu.")
		enemies.erase(enemy)
		enemy.queue_free()
		save_now(false)
		return
	player.state["moedas"] = int(player.state["moedas"]) + coins
	player.state["abates"] = int(player.state.get("abates", 0)) + 1
	if str(enemy.data.get("id", "")) == "slime":
		player.state["slimes_derrotados"] = int(player.state.get("slimes_derrotados", 0)) + 1
	# Drops por criatura (Doc 05): materiais, pocoes e equipamentos com
	# raridade/atributos aleatorios; armas adaptadas a classe.
	var drops := ItemSystem.roll_drops(str(enemy.data.get("id", "")),
		str(player.state.get("classe", "")), _rng)
	# Destino da Cacada (v0.8.0): sem raro ate a meta, garante raro.
	var got_rare := false
	for drop in drops:
		if str(ItemSystem.def_by_id(str(drop["id"])).get("tipo", "")) == "equipamento" \
				and ItemSystem.rarity_rank(str(drop.get("raridade", "comum"))) >= 2:
			got_rare = true
	var destino_guaranteed := false
	if not got_rare and ProfessionSystem.destino_will_guarantee(player.state):
		var bonus_drops := ItemSystem.roll_drops("guardiao_vale",
			str(player.state.get("classe", "")), _rng)
		for drop in bonus_drops:
			if str(ItemSystem.def_by_id(str(drop["id"])).get("tipo", "")) == "equipamento":
				drop["raridade"] = "raro"
				drops.append(drop)
				got_rare = true
				destino_guaranteed = true
				break
	ProfessionSystem.destino_register(player.state, got_rare)
	if destino_guaranteed:
		toast("🎯 Destino da Caçada: recompensa rara garantida!")
	var loot_names: Array = []
	for inst in drops:
		var def := ItemSystem.def_by_id(str(inst["id"]))
		if str(inst["id"]) == "pocao_hp":
			player.state["pocoes_hp"] = int(player.state.get("pocoes_hp", 0)) + int(inst.get("qtd", 1))
			loot_names.append("Poção de HP")
		elif str(inst["id"]) == "pocao_mp":
			player.state["pocoes_mp"] = int(player.state.get("pocoes_mp", 0)) + int(inst.get("qtd", 1))
			loot_names.append("Poção de MP")
		elif ItemSystem.add_item(player.state, inst):
			var label := ItemSystem.display_name(inst)
			if int(inst.get("qtd", 1)) > 1:
				label += " ×%d" % int(inst["qtd"])
			if str(def.get("tipo", "")) == "equipamento":
				label += " (%s)" % str(ItemSystem.rarity_info(str(inst["raridade"]))["nome"])
			loot_names.append(label)
		else:
			loot_names.append("Mochila cheia!")
	var xp := int(enemy.scaled.get("xp", enemy.data["xp"]))
	toast("+%d XP · +%d moedas%s" % [xp, coins,
		" · " + ", ".join(loot_names) if not loot_names.is_empty() else ""])
	if bool(enemy.data.get("elite", false)):
		# Flag por guardiao/andar (v0.11.0): cada portal tem sua trava.
		match str(enemy.data.get("id", "")):
			"guardiao_vale":
				player.state["guardiao_derrotado"] = true
				toast("Guardião do Vale derrotado! O portal para a Floresta de Lúmen se abriu. (Ele renasce em 90s para novos desafios.)")
			"guardiao_floresta":
				player.state["guardiao_floresta_derrotado"] = true
				toast("Guardião da Floresta derrotado! O portal ao norte da clareira, para as Montanhas de Drakmor, se abriu. (Ele renasce em 120s.)")
			"guardiao_drakmor":
				player.state["guardiao_drakmor_derrotado"] = true
				toast("🏆 Guardião de Drakmor derrotado! O portal ao norte do pico, para o Deserto de Sahr, se abriu. (Ele renasce em 180s.)")
			"guardiao_sahr":
				player.state["guardiao_sahr_derrotado"] = true
				toast("🏆 Guardião de Sahr derrotado! O portal ao norte da arena, para o Pântano das Sombras, se abriu. (Ele renasce em 210s.)")
			"guardia_pantano":
				player.state["guardia_pantano_derrotada"] = true
				toast("🏆 Guardiã do Pântano derrotada! O portal ao norte da arena, para as Terras de Ignis, se abriu. (Ela renasce em 240s.)")
			"guardiao_ignis":
				player.state["guardiao_ignis_derrotado"] = true
				toast("🏆 Guardião de Ignis derrotado! O portal ao norte da arena, para o Arquipélago Celeste, se abriu. (Ele renasce em 270s.)")
			"guardiao_celeste":
				player.state["guardiao_celeste_derrotado"] = true
				toast("🏆 Guardião Celeste derrotado! O portal ao norte da arena, para o Reino Esquecido, se abriu. (Ele renasce em 300s.)")
			"rei_esquecido":
				player.state["rei_esquecido_derrotado"] = true
				_clear_boss_minions()
				toast("🏆 Rei Esquecido derrotado! O portal ao norte do trono, para o Domínio Abissal, se abriu. (Ele renasce em 330s.)")
			"senhor_abissal":
				player.state["senhor_abissal_derrotado"] = true
				_clear_boss_minions()
				toast("🏆 Senhor Abissal derrotado! O portal do amanhecer ao norte da arena abriu o Trono Celestial (Andar 10). (Ele renasce em 360s.)")
			"supremo_guardiao_trono":
				player.state["supremo_guardiao_derrotado"] = true
				_clear_boss_minions()
				toast("👑 Supremo Guardião do Trono derrotado! A torre inteira celebra! (Ele renasce em 390s.)")
	_gain_xp_with_panel(xp)
	_quest_event("cacada", str(enemy.data.get("id", "")))
	# Final da torre (v0.17.0): celebracao + titulo + New Game+.
	if str(enemy.data.get("id", "")) == "supremo_guardiao_trono" \
			and not bool(player.state.get("torre_concluida", false)):
		_ending_celebration()
	_quest_event("coleta", "")
	var racial_levels := RacialSystem.gain_xp(player.state, 2)
	if racial_levels > 0:
		player.refresh_skills()
		toast("🧬 Nível racial %d! Passiva mais forte." % RacialSystem.level_of(player.state))
	_racial_event("cacada", str(enemy.data.get("id", "")),
		bool(enemy.data.get("elite", false)))
	save_now(false)

func _gain_xp_with_panel(xp: int) -> void:
	# Espirito Adaptavel (humano, v0.9.0): bonus de XP da passiva.
	xp = int(round(float(xp)
		* (1.0 + float(player.passives.get("xp_pct", 0.0)))))
	var before := _stat_snapshot()
	var levels := Progression.gain_xp(player.state, xp)
	if levels > 0:
		player.hp = player.max_hp()
		player.mp = player.max_mp()
		_slash_effect(player.global_position + Vector3(0, 1.6, 0), Color(1, 0.85, 0.3))
		spawn_burst(player.global_position + Vector3(0, 1.5, 0), Color(1, 0.88, 0.4, 0.98), 44, 4.6)
		var after := _stat_snapshot()
		var gains := "Nível %d!  +%d pontos de atributo\nHP máx +%d · MP máx +%d · Vigor +%d\nDano %d–%d (era %d–%d) · Defesa −%d%%" % [
			int(player.state["level"]), levels * 5,
			int(round(float(after["hp"]) - float(before["hp"]))),
			int(round(float(after["mp"]) - float(before["mp"]))),
			int(round(float(after["vigor"]) - float(before["vigor"]))),
			int(round(float(after["dano_min"]))), int(round(float(after["dano_max"]))),
			int(round(float(before["dano_min"]))), int(round(float(before["dano_max"]))),
			int(round(float(after["reducao"]) * 100.0))]
		if hud:
			hud.show_level_up(gains)
		toast("Nível %d! +%d pontos de atributo (menu de pausa)." % [int(player.state["level"]), levels * 5])
	save_now(false)

func on_player_died() -> void:
	player_dead = true
	if hud:
		hud.death_panel.visible = true

func respawn_player() -> void:
	if hud:
		hud.death_panel.visible = false
	player_dead = false
	player.respawn(active_world_info()["spawn"] + Vector3(0, 0.5, 0))
	dismount("")
	toast("Você despertou %s com Exaustão temporária." % [
		"na vila", "no acampamento de Lúmen",
		"no acampamento da mina", "na vila do oásis",
		"na vila das palafitas", "na cidade de obsidiana",
		"na Vila Celeste", "na Praça da Fonte",
		"na Vila das Sombras", "na Vila do Amanhecer"][current_floor - 1])
	save_now(false)

## Trono Celestial (v0.17.0): zonas do amanhecer regeneram HP/MP
## devagar; zonas radiantes marcadas pelo Supremo ferem de leve
## (HP para em 1, como veneno/lava/vazio; sair encerra).
func _in_dawn_zone() -> bool:
	if current_floor != 10 or player == null:
		return false
	for zone in floor10_info.get("dawn_zones", []):
		var d := Vector2(player.global_position.x - (zone["pos"] as Vector3).x,
			player.global_position.z - (zone["pos"] as Vector3).z).length()
		if d < float(zone["raio"]):
			return true
	return false

## Zona radiante telegrafada do Supremo (teto: 3 ativas).
func spawn_radiant_pool(pos: Vector3, radius: float, duration: float) -> void:
	var radiant: Array = []
	for pool in dynamic_pools:
		if str(pool.get("tipo", "")) == "radiante":
			radiant.append(pool)
	while radiant.size() >= 3:
		var oldest: Dictionary = radiant.pop_front()
		if is_instance_valid(oldest["node"]):
			(oldest["node"] as Node3D).queue_free()
		dynamic_pools.erase(oldest)
	var node := Node3D.new()
	node.position = Vector3(pos.x, 0.1, pos.z)
	add_child(node)
	var disc := Prim.cylinder(node, radius, radius + 0.3, 0.14,
		Vector3.ZERO, Color(0.98, 0.78, 0.42))
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := Prim.torus(node, radius + 0.1, radius + 0.45,
		Vector3(0, 0.08, 0), Color(1, 0.92, 0.58), 1.5)
	ring.rotation.x = deg_to_rad(90)
	ring.scale = Vector3(1, 1, 0.24)
	Prim.ambient_particles(node, "EstrelasZonaRadiante", Vector3(0, 0.6, 0),
		Vector3(radius * 0.75, 0.7, radius * 0.75),
		Color(1, 0.88, 0.55, 0.95), 20, 1.5,
		Vector3(0.25, 0.9, 0), Vector3.ZERO, 0.06, true, 30.0)
	Prim.label3d(node, "☀", Vector3(0, 2.0, 0), Color(1, 0.92, 0.6), 68)
	dynamic_pools.append({"pos": Vector3(pos.x, 0, pos.z), "raio": radius,
		"ate": Time.get_ticks_msec() + int(duration * 1000.0), "node": node,
		"tipo": "radiante"})
	spawn_burst(Vector3(pos.x, 0.7, pos.z), Color(1, 0.88, 0.55, 0.95), 32, 4.4)

func _update_throne(delta: float) -> void:
	if player == null or player_dead or current_floor != 10:
		return
	if _in_dawn_zone():
		if not _dawn_warned:
			_dawn_warned = true
			toast("🌅 Zona do amanhecer: HP e MP se recuperam devagar.")
		player.hp = minf(player.max_hp(),
			player.hp + player.max_hp() * 0.008 * delta)
		player.mp = minf(player.max_mp(),
			player.mp + player.max_mp() * 0.01 * delta)
	else:
		_dawn_warned = false
	var inside := false
	for pool in dynamic_pools:
		if str(pool.get("tipo", "")) != "radiante":
			continue
		var to_center := (pool["pos"] as Vector3) - player.global_position
		to_center.y = 0
		if to_center.length() < float(pool["raio"]):
			inside = true
	if not inside:
		_radiant_warned = false
		_radiant_tick = 0.0
		return
	if not _radiant_warned:
		_radiant_warned = true
		toast("☀ Zona radiante! A luz queima — saia da área marcada.")
	_radiant_tick += delta
	if _radiant_tick >= 0.6:
		_radiant_tick = 0.0
		var dmg := maxf(3.0, player.max_hp() * 0.016)
		player.hp = maxf(1.0, player.hp - dmg)  # a luz nao mata sozinha
		spawn_damage_number(player.global_position + Vector3(0, 2.3, 0),
			int(round(dmg)), Color(1, 0.88, 0.52), "☀ -")
		spawn_burst(player.global_position + Vector3(0, 1.0, 0),
			Color(1, 0.88, 0.55, 0.92), 10, 2.4)

## Final da torre (v0.17.0): ao cair o Supremo pela primeira vez,
## celebracao + titulo salvo + New Game+ desbloqueado (cutscene-lite
## em dialogo, sem travar o jogador).
func _ending_celebration() -> void:
	player.state["torre_concluida"] = true
	player.state["titulo_conquistador"] = true
	player.state["ng_plus_desbloqueado"] = true
	shake_camera(0.35)
	for i in range(5):
		var ang := TAU * float(i) / 5.0
		spawn_burst(player.global_position
			+ Vector3(sin(ang) * 3.2, 2.6 + i * 0.5, cos(ang) * 3.2),
			Color(1, 0.88, 0.52, 0.98), 44, 5.2)
	spawn_burst(player.global_position + Vector3(0, 3.2, 0),
		Color(1, 0.78, 0.85, 0.98), 64, 6.0)
	toast("👑 Título conquistado: Conquistador da Torre! Torre completa 10/10!")
	if hud:
		hud.show_dialogue(
			"O Supremo Guardião baixa o espadão e sorri: “A torre reconhece você.”\n\n"
			+ "Serena e todo o amanhecer celebram: os dez andares estão em paz, "
			+ "do Vale do Despertar ao Trono Celestial.\n\n"
			+ "👑 Título salvo: Conquistador da Torre (HUD e perfil).\n"
			+ "🌅 New Game+ na pausa: inimigos +5 níveis, recompensas maiores, "
			+ "personagem preservado — liga e desliga quando quiser.",
			"👑 Conquistador da Torre — Final",
			[["🎬 Créditos", func() -> void: show_credits()],
			["🌅 New Game+ (pausa)", func() -> void: toggle_pause()],
			["Continuar explorando", func() -> void: pass]])
	save_now(false)

## New Game+ basico (v0.17.0): alterna inimigos +5 niveis sem
## apagar personagem/itens/missoes/titulo. So apos o final.
func toggle_ng_plus() -> void:
	if player == null:
		return
	if not bool(player.state.get("ng_plus_desbloqueado", false)):
		toast("🔒 New Game+ desbloqueia ao concluir a torre (Andar 10).")
		return
	var active := not bool(player.state.get("ng_plus_ativo", false))
	player.state["ng_plus_ativo"] = active
	if active:
		player.state["ng_plus_ciclos"] = int(player.state.get("ng_plus_ciclos", 0)) + 1
	for e in enemies:
		if not e.dead:
			e.rescale(int(player.state.get("level", 1)), false)
	toast("🌅 New Game+ ATIVO: inimigos +5 níveis e recompensas maiores. Personagem preservado!"
		if active else
		"🌅 New Game+ desligado: inimigos de volta ao normal.")
	save_now(false)

## Creditos (v0.17.0): acessiveis do titulo, da pausa e do final.
func show_credits() -> void:
	if credits_layer and is_instance_valid(credits_layer):
		return
	credits_layer = CanvasLayer.new()
	credits_layer.layer = 60
	credits_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(credits_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.05, 0.1, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	credits_layer.add_child(dim)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -430
	panel.offset_right = 430
	panel.offset_top = -295
	panel.offset_bottom = 295
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color.html("#102A3F") * Color(1, 1, 1, 0.96)
	ps.border_color = Color.html("#E8B84B")
	ps.set_border_width_all(2)
	ps.set_corner_radius_all(18)
	ps.content_margin_left = 26
	ps.content_margin_right = 26
	ps.content_margin_top = 20
	ps.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", _polish_style(ps))
	credits_layer.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title := Label.new()
	title.text = "🎬 ETHERIA — Créditos"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color.html("#F6D98A"))
	box.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var body := Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("font_size", 23)
	body.add_theme_color_override("font_color", Color.html("#FFF6E0"))
	body.text = "👑 Torre completa — 10/10 andares\n"
	body.text += "Vale do Despertar · Floresta de Lúmen · Montanhas de Drakmor\n"
	body.text += "Deserto de Sahr · Pântano das Sombras · Terras de Ignis\n"
	body.text += "Arquipélago Celeste · Reino Esquecido · Domínio Abissal\n"
	body.text += "Trono Celestial\n\n"
	body.text += "Direção e mundo: Leon\n"
	body.text += "Desenvolvimento técnico: Muse (Muse Spark)\n"
	body.text += "Motor: Godot 4 (Compatibility/OpenGL) · Android\n"
	body.text += "Arte original do protótipo, inspirada em RPGs clássicos\n"
	body.text += "de aventura — sem assets de terceiros.\n\n"
	body.text += "Obrigado por subir a torre inteira, Conquistador(a)! 🌅\n"
	body.text += "New Game+ e exploração livre continuam na pausa."
	scroll.add_child(body)
	var close := _menu_button("Fechar")
	close.pressed.connect(close_credits)
	box.add_child(close)

func close_credits() -> void:
	if credits_layer and is_instance_valid(credits_layer):
		credits_layer.queue_free()
	credits_layer = null
