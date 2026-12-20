# Fronteira Boreal

## Desenvolvimento colaborativo

[Estado atual](docs/DEVELOPMENT_STATUS.md) · [Auditoria](docs/TECHNICAL_AUDIT.md) · [Próxima sessão](docs/collaboration/NEXT_SESSION.md) · [Relatório do Codex](docs/collaboration/CODEX_REPORT.md)

- **Produto** — [Visão](docs/PROJECT_VISION.md), [regras](docs/GAME_DESIGN.md), [balanceamento](docs/BALANCING.md), [interface](docs/UI_UX.md).
- **Sistemas** — [Economia](docs/ECONOMY.md), [logística](docs/LOGISTICS.md), [combate](docs/COMBAT.md), [IA](docs/AI_DESIGN.md).
- **Engenharia** — [Arquitetura](docs/ARCHITECTURE.md), [testes](docs/TESTING.md), [desempenho](docs/PERFORMANCE.md), [arte](docs/ART_DIRECTION.md), [recursos e licenças](docs/ASSET_PIPELINE.md).
- **Planejamento** — [Roadmap proposto](docs/ROADMAP.md), [backlog](docs/BACKLOG.md), [decisões](docs/DECISIONS.md), [revisão externa](docs/collaboration/CHATGPT_REVIEW.md).
- **Continuidade** — [Protocolo](AGENTS.md) e [histórico](CHANGELOG.md).

## Protótipo

Protótipo de estratégia em tempo real com pausa, desenvolvido em Godot 4.8 e GDScript. A Aliança Azul e a Liga Rubra começam com duas cidades cada. **Vence quem controlar três das quatro cidades.**

[Análise técnica e plano de desenvolvimento](Dossie/Analise.md) · [Perguntas para revisão com o ChatGPT](Dossie/Analise.md#pedido-de-revisão) · [Testes](tests/Smoke.gd)

## A primeira partida

![Mapa estratégico com as quatro cidades e a rede de estradas](Dossie/overview.png)

Abra Cedro ou Lago para construir uma indústria. Prepare um caminhão e duas unidades militares. A barra superior acompanha esses três requisitos. Quando estiver pronto, declare guerra e escolha qual cidade adversária atacar. A perda de uma cidade própria também pode encerrar a partida.

### Administração de Cedro

![Cedro no começo da partida com custos, tempos e opções de construção](Dossie/cidade.png)

À esquerda aparecem a produção local e a fila. À direita, escolha entre construir, melhorar e recrutar. Use o botão Mapa ou Esc para voltar.

### Cidade industrializada

![Distrito com fábrica, guindaste, tropas e estradas](Dossie/closeup.png)

### Logística

![Caminhão na estrada de Cedro](Dossie/caminhao.png)

### Combate urbano

![Confronto entre os exércitos azul e vermelho em Cedro](Dossie/combate.png)

As duas primeiras imagens mostram a abertura da partida. As três últimas usam um [cenário preparado](Dossie/Capturas.gd) para mostrar edifícios, veículos e combate sem esperar pela produção. O relógio pausado e a posição dos adversários foram definidos para a captura.

## Executar e reproduzir

Importe **project.godot** no Godot 4.8 e pressione F5. Use WASD para deslocar a câmera, Q/E para girar, a roda para aproximar, clique esquerdo para selecionar e direito para marchar.

Com o executável godot no PATH, rode na raiz do projeto. O segundo comando abre a janela gráfica e substitui os cinco PNGs do dossiê.

~~~sh
godot --headless --path . --script res://tests/Smoke.gd
godot --path . --resolution 1440x900 --script res://Dossie/Capturas.gd --quit-after 180
~~~
