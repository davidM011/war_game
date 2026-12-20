# Auditoria técnica · Fase 0 · 20/12/2026

Base 459a80a e artefatos locais do Ciclo 01. Inspeção estática, revisão das cinco capturas e [execução](TESTING.md). Severidade aqui expressa impacto sobre a próxima decisão. Hipóteses exigem medição.

## Achados confirmados

| ID e prioridade | Evidência | Consequência e ação recomendada |
|---|---|---|
| A1 alta | [Abertura](BALANCING.md), Main.mobilize e Main.check_win. Quatro rotas vencem antes de uma defesa pronta. | Uma parte do conteúdo pode ser evitada. Medir atrasos antes de ajustar parâmetros. |
| A2 alta | [IA](AI_DESIGN.md). Paz em IDs 3 e 12, teste de quatro unidades sem incluir pedidos, decisão só a cada 200 passos. | Desenvolvimento assimétrico. Registrar forças e filas no momento da decisão. |
| A3 alta para testes | [Main](../core/Main.gd) tem 438 linhas e mistura cena, economia e regras. A prova concreta de acoplamento é Trial._ready replicar estoques, HUD e nós auxiliares. | Duas inicializações podem divergir. Comparar estados na cena completa antes de extrair funções. |
| A4 média | GameHUD.refresh e Main.mobilize repetem limiares. Smoke e Preview usam cenários próprios. Preview e Dossie/Capturas repetem a montagem com diferenças de câmera e mobilização. | Risco de deriva. Preservar diferenças intencionais e verificar paridade antes de compartilhar código. |
| A5 média | Province e ArmyStack guardam nós visuais. Main.step libera marcadores, escreve mensagens e chama a tela final. | Testes independentes e persistência exigem cuidado. Separar dados apenas quando houver caso de teste. |
| A6 média | [Economia](ECONOMY.md) zera estoques negativos. A marcha e o dano não consultam o estoque para aplicar penalidade. | O efeito de escassez concentra-se na compra. Verificar se é intencional. |
| A7 média | [Logística](LOGISTICS.md). O multiplicador permanece local. O movimento do caminhão não mede entregas. | Risco de interpretação. Pedir ao jogador que explique a mecânica. |
| A8 média | Main.render e _process chamam project. Combat.engage percorre pares e SimpleAI pontua destinos percorrendo tropas. | Trabalho repetido demonstrável. Custo perceptível ainda não medido. [Plano](PERFORMANCE.md). |
| A9 média | Testes Preview e Opening e roteiro Capturas escrevem em caminhos do projeto. Jogar.cmd tenta um caminho Windows específico antes do PATH. | Proteger saídas e testar portabilidade. Não assumir que a execução em outra máquina é idêntica. |
| A10 alta antes de distribuir | [Inventário](ASSET_PIPELINE.md). Referências Tripo presentes, sem documento de autorização comercial localizado. | Obter documentação da malha e da textura antes de distribuir. Situação jurídica não determinada. |

## Hipóteses e verificações

- [Patrol.gd](../visual/Patrol.gd) define fly. Não foi encontrada referência ao script no fluxo principal. Pode ser reserva de trabalho. Confirmar intenção antes de tratá-lo como obsoleto.
- Grupos com artilharia andam mais devagar. Custos, quantidades e velocidades variam juntos no ensaio. Valor marginal da artilharia segue aberto.
- O terreno visual tem relevo, mas ArmyStack.advance usa centros 2D. Diferenças de rota e posição existem. Não foi demonstrado que a elevação afete diretamente combate ou deslocamento.
- Risco de acúmulo de passos em máquinas lentas, seleção difícil em cidades e leitura de texto exigem profiler e pessoas. Não há evidência de travamento em uso normal.
- [Dossiê inicial](../Dossie/Analise.md) sugeria vantagem de esperar. O controle sem compras enfraquece essa explicação. Recrutar e esperar são variáveis distintas.

## O que preservar
Passo fixo, regras de dano simultâneo, grafo com semente, custos centralizados, importação com alternativa procedural, MultiMesh, roteiros gráficos e cenários de vitória de ambos os lados. O custo de uma reescrita ampla não se justifica pelos dados atuais.
