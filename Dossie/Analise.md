# Fronteira Boreal — revisão de desenvolvimento

Base analisada em [5b0f168](https://github.com/davidM011/war_game/tree/5b0f168). [Abrir galeria e instruções](../README.md).

## Qual decisão merece o próximo ciclo?

**Testar se vale a pena declarar guerra assim que possível ou esperar por reforços.** O jogador escolhe quando encerrar a paz. Uma cidade a mais decide a partida. Isso cria uma pergunta estratégica que dá para investigar com o mapa atual. Se esperar sempre compensar, o início pode virar uma sequência automática de compras.

Há um motivo concreto para investigar. Durante a paz, a [IA](../ai/SimpleAI.gd) segue uma sequência em duas cidades fixas e só pede infantaria quando tem menos de quatro unidades. Ordens já enfileiradas podem ultrapassar esse valor. O jogador pode continuar se preparando. Isso sugere uma vantagem por esperar, ainda sem medição.

## Leitura das imagens

| Evidência visual | Hipótese para testar | Mudança pequena |
|---|---|---|
| [Mapa](overview.png) mostra percentuais em várias províncias e placar 2/4 para ambos | Um iniciante pode interpretar 4 como meta de vitória | Mostrar “Controle 3 cidades” junto do placar desde a abertura. Pedir que o jogador explique como vencer antes do primeiro clique. |
| [Cedro](cidade.png) separa os botões de compra e a fila em lados opostos | A confirmação de compra pode passar despercebida | Mostrar tempo restante ao lado da opção escolhida e realçar a nova entrada na fila. |
| [Distrito](closeup.png) e [combate](combate.png) concentram veículos, marcadores e edifícios no centro | Pode ser difícil selecionar uma força quando os dois lados ocupam a cidade | Testar deslocamento dos marcadores em tela e realce da unidade sob o cursor. |
| [Caminhão](caminhao.png) aparece na estrada | O jogador pode esperar entregas dependentes de rota | Explicar o bônus local no painel e exibir a produção antes e depois da compra. |

## O que o código faz hoje

- **Economia.** Em [Province.factor](../map/Province.gd), indústria nível 1 e caminhão multiplicam a produção de uma cidade natal por 1,5 × 1,6 = **2,4**. Na captura, a moral vai a 35 e a fila é limpa. Em uma cidade estrangeira com essa moral, o fator de controle é 0,425. Com os mesmos bônus, a produção chega a 1,02 vezes a base. O bônus do caminhão depende de um booleano local, sem cálculo da distância percorrida. Antes de criar abastecimento por rotas, testar se os jogadores entendem esse multiplicador.
- **Tempo.** O [relógio](../core/SimulationClock.gd) usa passos de 0,05 segundo. A [simulação](../core/Main.gd#L386) chama a IA a cada 200 passos, equivalentes a 10 segundos de simulação ou quatro horas no mostrador. Verificar se declarar guerra imediatamente antes ou depois desse intervalo muda muito o resultado.
- **IA em guerra.** A pontuação combina tipo de alvo, distância em linha reta e vida inimiga no destino. A vitória depende de cidades, mas uma província neutra começa com 210 pontos e uma cidade inimiga com 180. Registrar o destino escolhido antes de mudar os pesos. Comparar também o custo da rota no [grafo](../map/MapManager.gd) com a distância direta.
- **Manutenção.** [Main.gd](../core/Main.gd) coordena entrada, produção, economia, vitória e apresentação. [CombatResolver](../core/CombatResolver.gd) já separa parte das regras. A próxima extração útil seria o cálculo de rendas e manutenção, recebendo províncias e tropas e retornando taxas sem acessar a interface. Cobrir os fatores acima com testes antes de mover o código.
- **Desempenho.** A projeção e a atualização visual continuam durante a pausa. Medir no profiler com câmera parada e em movimento, em paz e em batalha. Registrar tempo de quadro e quantidade de exércitos. As capturas não medem desempenho.

## Plano sugerido em três etapas

1. **Medir a abertura.** Criar um cenário automatizado que declare guerra na primeira oportunidade e outro que espere um dia do jogo. Manter o alvo e a estratégia de marcha iguais. Registrar tropas dos dois lados, estoques, hora da declaração, primeira conquista e vencedor. Variar Cedro/Lago e os dois alvos. Repetições idênticas de uma simulação determinística não são amostras independentes.
2. **Testar compreensão.** Observar cinco pessoas jogando sem orientação. Anotar o primeiro bloqueio, o tempo até a primeira compra e se conseguem explicar a vitória e o caminhão. Meta proposta de quatro em cinco conseguirem mobilizar sem ajuda. Comparar com uma versão que destaque meta e fila.
3. **Escolher a mudança pelos resultados.** Se esperar dominar os cenários, experimentar uma IA que ajuste a preparação à força adversária. Se o problema principal for localizar comandos, priorizar o painel. Se ambos funcionarem, prototipar uma única estrada interrompível e medir se ela muda o alvo escolhido. Adiar novos mapas até saber qual decisão vale repetir.

## Evidência e limites

O [teste de simulação](../tests/Smoke.gd) passou no Godot 4.8, incluindo elevação das estradas, industrialização, logística, mobilização, entrada, grafo, economia, captura, fila, combate e artilharia. Nos dois cenários programados, o lado 1 venceu no dia 1 às 09h36 e o lado 2 no dia 2 às 02h24. Esses resultados verificam regressões específicas. Não estimam a taxa de vitória de jogadores.

A execução gráfica confirmou a carga do GLB do caminhão e as verificações de recuo, torre, efeitos e fumaça. As imagens foram geradas em 1440 × 900 com OpenGL Compatibility em uma GTX 1660 SUPER. Ainda faltam sessões com jogadores e medições de desempenho.

## Pedido de revisão

> Atue como designer de jogos de estratégia e desenvolvedor Godot. Leia o README, abra as cinco imagens e confira Main.gd, SimpleAI.gd, Province.gd e Smoke.gd. Indique quais arquivos e imagens conseguiu acessar. Separe observações, hipóteses e propostas. Qual é a decisão mais interessante da partida hoje? Compare três prioridades para um desenvolvedor solo — clareza da interface, comportamento da IA e logística por rotas. Escolha uma para as próximas duas semanas, justifique com evidências do projeto e proponha tarefas por arquivo, riscos, critérios de aceitação e um experimento que poderia mudar sua recomendação. Aponte também o que deixar de fora.
