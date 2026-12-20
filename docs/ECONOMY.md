# Economia vigente

[Main](../core/Main.gd) inicia cada lado com 1.200 em dinheiro, 850 suprimentos, 500 petróleo e 500 mão de obra. O estoque é nacional. Cada província controlada soma sua base multiplicada pelo [fator local](../map/Province.gd).

Por segundo, dinheiro vale 2 em cidade e 1,2 fora dela. Suprimentos valem 1, mão de obra 0,65 e petróleo 1,4 na fileira central ou 0,5 nas demais. O HUD converte para hora de jogo multiplicando por 2,5.

Fator = controle × caminhão × (1 + 0,5 × nível industrial). Controle natal vale 1. Fora dele vale 0,25 + 0,005 × moral. Após conquista a moral é 35 e o controle vale 0,425. Com caminhão e indústria de nível 1 a base passa a 1,02 vezes em território recém-conquistado contra 2,4 vezes no natal. Moral cresce por dia até 100.

Main.can_buy exige cidade própria, capacidade, requisitos e recursos. Até cinco itens por cidade, pagamento ao entrar, trabalho no primeiro item e produção paralela entre cidades. Conquista limpa a fila. [Custos e limites](../data/GameDefs.gd) são a referência.

Cada unidade consome 0,08 de dinheiro e 0,05 de suprimentos por segundo. Tanques também consomem 0,08 de petróleo. O estoque tem piso zero. Investigar futuramente a capacidade de financiar exércitos grandes sem escassez perceptível.
