# Regras e estados de design

| Estado | Aplicação |
|---|---|
| Implementado | Comportamento executável descrito abaixo. |
| Aprovado | Protocolo e auditoria da Fase 0. Nenhuma mudança de mecânica aprovada neste ciclo. |
| Proposto | Identidade de fronteira industrial e comparação de alternativas defensivas. |
| Em avaliação | Clareza do objetivo, janela sem defesa, importância das rotas e duração desejada. |
| Rejeitado | Nenhuma decisão de rejeição de design comunicada. Fora de escopo não equivale a rejeição. |

## Partida vigente
Em um mapa de 14 províncias, Azul e Rubra têm cinco cada e quatro ficam neutras. Cedro e Lago enfrentam Serra e Ferro. Cada uma das quatro cidades vale um ponto. Pausa, 1×, 3× e 10× operam sobre passos fixos de 0,05 s. Um dia dura 60 s de simulação.

1. Na paz o jogador pode produzir em cidades próprias e marchar dentro do território. Precisa de uma indústria, um caminhão e duas unidades no total. A interface oferece declarar guerra. A IA não inicia a guerra.
2. Produção local e estoques nacionais financiam a mobilização. [Economia](ECONOMY.md) e [logística](LOGISTICS.md).
3. Na guerra, grupos seguem caminhos e podem combater e ocupar províncias. [Combate](COMBAT.md) e [IA](AI_DESIGN.md).
4. Três cidades dão vitória imediata. A passagem de duas para três na primeira conquista urbana reduz o tempo para recuperar uma frente. O resultado desejado precisa de decisão de produto.

A sequência sugerida pela interface não é obrigatória. Ver [balanceamento](BALANCING.md) e [experiência](UI_UX.md).
