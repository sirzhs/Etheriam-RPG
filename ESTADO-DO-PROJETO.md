# ETHERIA — Estado do projeto (guardado em 2026-12-23)

Leon pediu para guardar o projeto e retomar futuramente em novo chat. Ele ainda NÃO testou a v0.13.1/v0.17.0 no Samsung A36.

## Onde paramos
- Versão atual: **v0.17.0 (versionCode 23)** — torre completa 10/10 andares.
- APK: `~/workspace/your_files/ETHERIA-prototipo.apk` (35.662.202 bytes, SHA-256 fce7a193c3174339e9a6097be399f672a98f76750a9e4536e23e7443cec8ac28), pacote br.etheria.game, instala por cima mantendo save.
- Projeto Godot 4.8: `~/workspace/etheria/project/`; backups de cada versão em `~/workspace/etheria/backups/` (projeto zip + APK); capturas em `~/workspace/etheria/screenshots/`; arte Canva em `~/workspace/etheria/art-canva/`.
- Goal: goal_2cbae5ce4ec4. Design/memória: `~/memory/topics/etheria.md`.

## Implementado
8 raças × 8 classes, criação, combate com combo/esquiva/habilidades (72 skills, 24 especializações, maestria), inventário/equipamentos (conjuntos 2/4/6, aprimoramento +20 protegido, pedras mágicas), dano escalando com nível+atributos (regra do Leon), profissões (7) e fabricação garantida, habilidades raciais com despertar, montarias, missões/NPCs/lojas/ferreiros, clima por andar, fase da lua, andares 1–10 com chefes, título Conquistador da Torre, New Game+ básico, créditos, save local, HUD adaptado ao celular.

## Regras técnicas que NÃO podem regredir
- Renderer Compatibility/OpenGL (Vulkan fechava no A36 dele).
- Export com template DEBUG (a v0.13.0 em release fechava na hora ao abrir; v0.13.1 corrigiu).
- Boot leve: só Andar 1 na abertura; andares 2–10 sob demanda (lazy).
- Rodar `tools/fix_apk_themed_icon.sh` em toda exportação; aapt2 zero warnings.
- Visual: bonito e organizado, inspiração Ragnarok com arte original; UI sempre adaptada à tela do celular com safe areas.
- Preservar decisões aprovadas (Docs 01–04; Doc 05 em consolidação); valores numéricos provisórios aguardando aprovação do Leon.

## Primeiro passo ao retomar
Perguntar/testar se a v0.17.0 abre e roda lisa no A36 do Leon (abertura, desempenho, controles). Se fechar na hora: sintoma exato (antes de imagem / emblema e fecha / pisca título) e bissecar com build mínimo.
Depois: estações/festivais, voo celestial completo, HUD personalizável, Doc 05 avançado, balanceamento/modelos finais, preparação multiplayer.
