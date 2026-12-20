# Política da Liga Rubra

[SimpleAI.think](../ai/SimpleAI.gd) é chamada a cada 10 segundos de simulação. Em paz usa Serra e Ferro por ID. Com fila livre tenta indústria, caminhão, quartel e infantaria enquanto houver menos de quatro unidades prontas. O teste considera a força existente. Pedidos pendentes podem coincidir. O pico efetivamente medido foi quatro.

Em guerra procura cidades próprias disponíveis. Prioriza quartel, tenta fábrica em Serra e depois tanque ou infantaria. Para cada força livre, avalia destinos não aliados. Neutro recebe 210 pontos, cidade inimiga 180 e demais alvos zero. Subtrai 0,55 vezes a distância direta e vida inimiga no alvo. Em cidade própria só despacha com pelo menos três unidades e conserva uma.

A condição de vitória usa cidades. O cálculo não atribui explicitamente valor ao ponto decisivo nem estima chegada pelo caminho real. Das 104 ordens registradas, 65 miraram neutros e 39 território azul. A maioria das partidas rápidas terminou antes de qualquer despacho. Ajustar os pesos não alcançaria essas partidas.

Proposta de investigação — comparar origem, instante da primeira unidade, decisão de manter guarnição, destinos rejeitados e tempo de chegada, antes de escolher entre ajustar preparação ou seleção de alvos.
