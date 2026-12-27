#!/usr/bin/env python3
"""Gera data/skills.json (v0.5.0): 9 habilidades/classe (3 arvores x 3),
especializacoes 3/classe com passiva + habilidade assinatura.
Valores PROVISORIOS. A habilidade existente de cada classe (classes.json)
e migrada como primeira habilidade aprendida."""
import json, pathlib

# (sufixo, nome, arvore, tipo, icone, descricao, efeito, mp, vigor, recarga, mult)
# efeito: {"tipo": dano_dash|dano_projetil|dano_aoe|cura|escudo|buff, ...}
# passiva: {"passivo": {stat: valor}}
def A(suf, nome, arv, icone, desc, efeito, mp=10, vig=0, cd=5.0, mult=1.6):
    return (suf, nome, arv, "ativa", icone, desc, efeito, mp, vig, cd, mult)
def P(suf, nome, arv, icone, desc, passivo):
    return (suf, nome, arv, "passiva", icone, desc, {"passivo": passivo}, 0, 0, 0.0, 0.0)
DASH={"tipo":"dano_dash"}; PROJ={"tipo":"dano_projetil"}; AOE={"tipo":"dano_aoe"}
def BUFF(stat, valor, dur=8.0): return {"tipo":"buff","stat":stat,"valor":valor,"duracao":dur}
def ESC(v=0.25): return {"tipo":"escudo","valor":v}
def CURA(v=1.0): return {"tipo":"cura","valor":v}

CLASSES = {
"espadachim": [
 A("corte_relampago","Corte Relâmpago","ofensiva","⚡","Avança cortando o inimigo à frente.",DASH,10,0,4.0,1.8),
 A("lamina_giratoria","Lâmina Giratória","ofensiva","🌀","Gira a espada atingindo todos ao redor.",AOE,14,10,7.0,1.7),
 P("fio_perfeito","Fio Perfeito","ofensiva","🗡","+8% de dano.",{"dano_pct":0.08}),
 A("postura_guarda","Postura de Guarda","defensiva","🛡","Escudo que absorve 25% do HP máximo.",ESC(),12,0,16.0,0),
 P("corpo_treinado","Corpo Treinado","defensiva","💪","+10% de HP máximo.",{"hp_pct":0.10}),
 A("respiracao_guerreiro","Respiração do Guerreiro","defensiva","🌿","Regenera HP por 8s.",BUFF("regen",0.02),14,0,24.0,0),
 A("passo_vento","Passo do Vento","tecnica","💨","+30% de velocidade por 6s.",BUFF("velocidade",0.30,6.0),0,20,10.0,0),
 P("olho_certeiro","Olho Certeiro","tecnica","🎯","+4% de chance de crítico.",{"critico":0.04}),
 A("foco_letal","Foco Letal","tecnica","🔥","+25% de dano por 8s.",BUFF("dano",0.25),16,0,20.0,0),
],
"cavaleiro": [
 A("impacto_sagrado","Impacto Sagrado","ofensiva","✨","Golpe sagrado em área ao redor.",AOE,12,0,6.0,1.5),
 A("investida_lanca","Investida de Lança","ofensiva","🐎","Avança com a lança perfurando.",DASH,12,10,6.0,1.9),
 P("forca_juramento","Força do Juramento","ofensiva","⚔","+7% de dano.",{"dano_pct":0.07}),
 A("muralha_escudo","Muralha de Escudo","defensiva","🛡","Escudo que absorve 35% do HP máximo.",ESC(0.35),14,0,18.0,0),
 P("armadura_viva","Armadura Viva","defensiva","🏰","+12% de HP e +10% de defesa.",{"hp_pct":0.12,"defesa_pct":0.10}),
 A("luz_restauradora_cav","Luz do Juramento","defensiva","💛","Cura a si mesmo com luz sagrada.",CURA(0.8),18,0,20.0,0),
 A("grito_guerra","Grito de Guerra","tecnica","📣","+20% de dano e defesa por 8s.",BUFF("dano",0.20),10,15,18.0,0),
 P("passo_firme","Passo Firme","tecnica","🥾","+15% de Vigor máximo.",{"vigor_pct":0.15}),
 A("baluarte","Baluarte","tecnica","🧱","+40% de defesa por 8s.",BUFF("defesa",0.40),14,0,22.0,0),
],
"assassino": [
 A("passo_sombrio","Passo Sombrio","ofensiva","🌑","Surge nas sombras golpeando.",DASH,10,0,4.0,2.0),
 A("chuva_adagas","Chuva de Adagas","ofensiva","🗡","Adagas em área ao redor.",AOE,14,10,7.0,1.6),
 P("ponto_vital","Ponto Vital","ofensiva","🎯","+5% de crítico e +5% de dano.",{"critico":0.05,"dano_pct":0.05}),
 A("veu_sombra","Véu de Sombra","defensiva","👤","Escudo de sombras (20% do HP).",ESC(0.20),12,0,16.0,0),
 P("corpo_leve","Corpo Leve","defensiva","🪶","+12% de velocidade.",{"velocidade_pct":0.12}),
 A("segundo_folego","Segundo Fôlego","defensiva","🌿","Regenera HP por 8s.",BUFF("regen",0.02),14,0,24.0,0),
 A("danca_laminas","Dança das Lâminas","tecnica","💃","+30% de velocidade por 6s.",BUFF("velocidade",0.30,6.0),0,20,10.0,0),
 P("sede_sangue","Sede de Sangue","tecnica","🩸","+8% de dano.",{"dano_pct":0.08}),
 A("execucao","Execução","tecnica","☠","Golpe final devastador.",DASH,20,15,14.0,2.6),
],
"arqueiro": [
 A("flecha_perfurante","Flecha Perfurante","ofensiva","🏹","Flecha que atravessa o alvo.",PROJ,10,0,3.5,1.9),
 A("chuva_flechas","Chuva de Flechas","ofensiva","🌧","Flechas caem em área.",AOE,16,0,8.0,1.7),
 P("mira_fina","Mira Fina","ofensiva","🎯","+5% de crítico.",{"critico":0.05}),
 A("manto_folhas","Manto de Folhas","defensiva","🍃","Escudo natural (20% do HP).",ESC(0.20),12,0,16.0,0),
 P("pes_leves","Pés Leves","defensiva","👣","+10% de velocidade e Vigor.",{"velocidade_pct":0.10,"vigor_pct":0.10}),
 A("erva_cacador","Erva do Caçador","defensiva","🌿","Cura com ervas da floresta.",CURA(0.7),14,0,22.0,0),
 A("tiro_rapido","Tiro Rápido","tecnica","⚡","+25% de dano por 8s.",BUFF("dano",0.25),14,10,18.0,0),
 P("olho_aguia","Olho de Águia","tecnica","🦅","+6% de dano.",{"dano_pct":0.06}),
 A("flecha_celeste","Flecha Celeste","tecnica","🌟","Tiro lendário de dano massivo.",PROJ,22,0,14.0,2.7),
],
"mago_elemental": [
 A("bola_fogo","Bola de Fogo","ofensiva","🔥","Explosão de fogo no alvo.",PROJ,14,0,3.0,2.1),
 A("nova_geada","Nova de Geada","ofensiva","❄","Gelo em área ao redor.",AOE,18,0,8.0,1.8),
 P("afinidade_elemental","Afinidade Elemental","ofensiva","🌋","+9% de dano mágico.",{"dano_pct":0.09}),
 A("barreira_chamas","Barreira de Chamas","defensiva","🧱","Escudo de fogo (22% do HP).",ESC(0.22),14,0,16.0,0),
 P("mente_clara","Mente Clara","defensiva","💎","+15% de MP máximo.",{"mp_pct":0.15}),
 A("fonte_mana","Fonte de Mana","defensiva","💧","Regenera HP e foco por 8s.",BUFF("regen",0.018),16,0,24.0,0),
 A("sobrecarga","Sobrecarga","tecnica","⚡","+28% de dano por 8s.",BUFF("dano",0.28),18,0,20.0,0),
 P("critico_arcano_el","Faísca Crítica","tecnica","✨","+4% de crítico.",{"critico":0.04}),
 A("tempestade","Tempestade","tecnica","🌩","Raios em área devastadora.",AOE,26,0,15.0,2.5),
],
"mago_arcano": [
 A("nova_arcana","Nova Arcana","ofensiva","🔮","Explosão arcana em área.",AOE,16,0,6.0,1.8),
 A("lanca_arcana","Lança Arcana","ofensiva","💜","Projétil arcano perfurante.",PROJ,14,0,3.5,2.0),
 P("teoria_profunda","Teoria Profunda","ofensiva","📚","+9% de dano mágico.",{"dano_pct":0.09}),
 A("escudo_runico","Escudo Rúnico","defensiva","🛡","Escudo de runas (25% do HP).",ESC(0.25),14,0,16.0,0),
 P("reserva_arcana","Reserva Arcana","defensiva","💎","+18% de MP máximo.",{"mp_pct":0.18}),
 A("transmutacao","Transmutação Vital","defensiva","♻","Converte mana em cura.",CURA(0.8),20,0,22.0,0),
 A("dobra_espacial","Dobra Espacial","tecnica","🌀","+35% de velocidade por 5s.",BUFF("velocidade",0.35,5.0),16,0,12.0,0),
 P("selos_precisos","Selos Precisos","tecnica","🎯","+4% de crítico.",{"critico":0.04}),
 A("colapso_arcano","Colapso Arcano","tecnica","🌌","Colapso de mana em área.",AOE,28,0,16.0,2.6),
],
"clerigo": [
 A("luz_restauradora","Luz Restauradora","defensiva","💛","Cura poderosa com luz sagrada.",CURA(1.0),16,0,8.0,0),
 A("julgamento","Julgamento","ofensiva","⚖","Luz sagrada que fere o alvo.",PROJ,12,0,4.0,1.8),
 P("fe_inabalavel","Fé Inabalável","ofensiva","🕊","+8% de dano sagrado.",{"dano_pct":0.08}),
 A("egide_sagrada","Égide Sagrada","defensiva","🛡","Escudo sagrado (30% do HP).",ESC(0.30),14,0,16.0,0),
 P("coracao_sereno","Coração Sereno","defensiva","🤍","+12% de HP e +12% de MP.",{"hp_pct":0.12,"mp_pct":0.12}),
 A("bencao_renovacao","Bênção da Renovação","tecnica","🌿","Regenera HP por 10s.",BUFF("regen",0.025,10.0),16,0,24.0,0),
 A("ira_divina","Ira Divina","ofensiva","🔆","Luz em área contra inimigos.",AOE,18,0,9.0,1.9),
 P("maos_curandeiras","Mãos Curandeiras","tecnica","🙏","+20% de cura.",{"cura_pct":0.20}),
 A("milagre","Milagre","tecnica","🌟","Cura imensa e escudo.",CURA(1.8),30,0,30.0,0),
],
"invocador": [
 A("espirito_guardiao","Espírito Guardião","ofensiva","👻","Espírito ataca o alvo.",PROJ,14,0,5.0,1.7),
 A("enxame_espiritos","Enxame de Espíritos","ofensiva","🦋","Espíritos em área.",AOE,18,0,8.0,1.7),
 P("vinculo_espiritual","Vínculo Espiritual","ofensiva","🔗","+8% de dano.",{"dano_pct":0.08}),
 A("manto_espiritual","Manto Espiritual","defensiva","🧥","Escudo espiritual (22% do HP).",ESC(0.22),14,0,16.0,0),
 P("alma_ampla","Alma Ampla","defensiva","💎","+15% de MP e +8% de HP.",{"mp_pct":0.15,"hp_pct":0.08}),
 A("canto_restaurador","Canto Restaurador","defensiva","🎵","Regenera HP por 8s.",BUFF("regen",0.02),16,0,24.0,0),
 A("furia_ancestral","Fúria Ancestral","tecnica","🔥","+25% de dano por 8s.",BUFF("dano",0.25),18,0,20.0,0),
 P("sintonia","Sintonia","tecnica","🎯","+4% de crítico.",{"critico":0.04}),
 A("eidolon_supremo","Eidolon Supremo","tecnica","🐉","Invoca o eidolon em área.",AOE,28,0,16.0,2.6),
],
}

# Especializacoes: (assinatura, icone, efeito, mult, passiva, desc_passiva)
SPECS = {
"espadachim":[("Dança Final das Lâminas","💃",AOE,2.8,{"dano_pct":0.06},"+6% de dano"),
 ("Passo do Dançarino","🩰",BUFF("velocidade",0.4,6.0),0,{"velocidade_pct":0.08},"+8% de velocidade"),
 ("Lâmina Arcana Suprema","🔮",PROJ,2.7,{"critico":0.04},"+4% de crítico")],
"cavaleiro":[("Muralha Viva","🏰",ESC(0.5),0,{"hp_pct":0.10},"+10% de HP"),
 ("Luz do Templário","💛",CURA(1.4),0,{"cura_pct":0.15},"+15% de cura"),
 ("Carga de Guerra","🐎",DASH,2.8,{"dano_pct":0.06},"+6% de dano")],
"assassino":[("Golpe da Sombra","🌑",DASH,3.0,{"critico":0.05},"+5% de crítico"),
 ("Duelo Perfeito","🤺",BUFF("dano",0.35,8.0),0,{"dano_pct":0.05},"+5% de dano"),
 ("Veneno Mortal","☠",PROJ,2.6,{"dano_pct":0.06},"+6% de dano")],
"arqueiro":[("Tiro do Destino","🎯",PROJ,3.0,{"critico":0.05},"+5% de crítico"),
 ("Chamado da Floresta","🌲",AOE,2.7,{"hp_pct":0.08},"+8% de HP"),
 ("Flecha Elemental Suprema","🌈",PROJ,2.8,{"dano_pct":0.06},"+6% de dano")],
"mago_elemental":[("Inferno Primordial","🌋",AOE,3.0,{"dano_pct":0.07},"+7% de dano"),
 ("Zero Absoluto","🧊",AOE,2.8,{"defesa_pct":0.10},"+10% de defesa"),
 ("Olho da Tempestade","🌩",PROJ,2.9,{"critico":0.04},"+4% de crítico")],
"mago_arcano":[("Ruptura Espacial","🌀",AOE,2.9,{"dano_pct":0.06},"+6% de dano"),
 ("Grande Selo","🔏",ESC(0.45),0,{"mp_pct":0.12},"+12% de MP"),
 ("Apoteose Arcana","🌌",AOE,3.1,{"dano_pct":0.07},"+7% de dano")],
"clerigo":[("Graça Plena","🕊",CURA(2.0),0,{"cura_pct":0.20},"+20% de cura"),
 ("Martelo Sagrado","🔨",AOE,2.7,{"dano_pct":0.06},"+6% de dano"),
 ("Exorcismo Maior","✝",PROJ,2.8,{"critico":0.04},"+4% de crítico")],
"invocador":[("Fera Ancestral","🐺",AOE,2.8,{"dano_pct":0.06},"+6% de dano"),
 ("Coro Espiritual","🎶",BUFF("regen",0.03,10.0),0,{"mp_pct":0.12},"+12% de MP"),
 ("Eidolon Celestial","🐉",AOE,3.0,{"dano_pct":0.07},"+7% de dano")],
}

def main():
    root = pathlib.Path(__file__).resolve().parent.parent
    classes = json.loads((root/"data/classes.json").read_text())["classes"]
    out = {"_nota":"Habilidades v0.5.0 PROVISORIAS: 3 arvores (ofensiva/defensiva/tecnica) x 3 por classe, pontos por nivel+dominio, redistribuicao gratuita fora de combate, especializacao no dominio 10 (combinar depois).",
           "classes":{}}
    for c in classes:
        cid = c["id"]
        skills=[]; tier_count={}
        for (suf,nome,arv,tipo,icone,desc,efeito,mp,vig,cd,mult) in CLASSES[cid]:
            tier_count[arv]=tier_count.get(arv,0)+1
            tier=tier_count[arv]
            skills.append({"id":f"{cid}_{suf}","nome":nome,"arvore":arv,"tipo":tipo,
              "icone":icone,"descricao":desc,"efeito":efeito,"custo_mp":mp,
              "custo_vigor":vig,"recarga":cd,"dano_mult":mult,
              "nivel_req":[1,4,8][tier-1],"dominio_req":[1,4,10][tier-1],
              "custo_pontos":[1,1,2][tier-1]})
        specs=[]
        for i,(sig,icone,efeito,mult,passivo,pdesc) in enumerate(SPECS[cid]):
            nome=c["especializacoes"][i]
            specs.append({"id":f"{cid}_spec{i+1}","nome":nome,
              "passiva":passivo,"passiva_desc":pdesc,
              "assinatura":{"id":f"{cid}_spec{i+1}_assinatura","nome":sig,
                "arvore":"especializacao","tipo":"ativa","icone":icone,
                "descricao":f"Habilidade assinatura de {nome}.",
                "efeito":efeito,"custo_mp":24,"custo_vigor":0,
                "recarga":18.0,"dano_mult":mult,"nivel_req":1,
                "dominio_req":10,"custo_pontos":0}})
        # habilidade existente da classe = primeira aprendida (migracao)
        existing = c["habilidade"]["nome"]
        first = next(s["id"] for s in skills if s["nome"]==existing)
        out["classes"][cid]={"habilidades":skills,"especializacoes":specs,
                             "habilidade_inicial":first}
    (root/"data/skills.json").write_text(json.dumps(out,ensure_ascii=False,indent=1))
    print("skills.json:", sum(len(v["habilidades"]) for v in out["classes"].values()),"habilidades,",
          sum(len(v["especializacoes"]) for v in out["classes"].values()),"especializacoes")
if __name__=="__main__": main()
