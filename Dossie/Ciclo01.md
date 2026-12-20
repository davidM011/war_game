# Fronteira Boreal | Ciclo 01

## Parecer

A abertura mais rápida explorou uma janela sem defesa. Com quartel e indústria em paralelo, a Azul declarou guerra aos 42 s e conquistou uma cidade antes de a Rubra completar a primeira unidade. Nas quatro rotas, o ataque imediato igualou o melhor resultado de vitória e perdas e terminou antes de qualquer declaração adiada. **Se o objetivo é vencer rápido e preservar unidades, atacar imediatamente foi a melhor opção na matriz.** Se importa apenas vencer, recrutar durante a espera também funcionou em todas as rotas. Não há evidência de domínio universal.

## Base e reprodução

Tag Git local ciclo01-base-459a80a no commit 459a80a1aa09d9d9d9818357b29327b491a14919, árvore inicialmente limpa. Para inspecionar a referência use git show ciclo01-base-459a80a. Adicionados apenas [teste](../tests/Opening.gd), [dados brutos](Ciclo01.jsonl) e este relatório. Nenhum arquivo de produção alterado.

Godot 4.8 estável, em modo de depuração, na raiz do projeto já importado. A última execução gráfica sobrescreve as quatro imagens na raiz. Neste ciclo elas foram restauradas da tag após o teste.

~~~sh
godot --headless --path . --script res://tests/Smoke.gd
godot --headless --path . --script res://tests/Opening.gd --quit-after 110
godot --path . --script res://tests/Preview.gd --quit-after 180
~~~

Antes e depois, Smoke passou em estradas, interface, economia, mobilização, entrada, captura, fila, combate e indústria. Mesmos vencedores e horários nos cenários programados, Azul dia 1 às 09h36 e Rubra dia 2 às 02h24. Preview confirmou GLB e combate 3D nas duas execuções. A matriz concluiu 84 execuções. Conferência adicional dos dados confirmou 84 chaves distintas, vencedores definidos, perdas não negativas e primeira conquista urbana coincidindo com o fim em todas. Nenhuma falha observada.

## Desenho do experimento

- [Relógio](../core/SimulationClock.gd) com passo de 0,05 s. Um dia equivale a 1.200 passos ou 60 s de simulação. Todos os tempos abaixo são de simulação desde a abertura, exceto onde indicado.
- Quartel na origem militar, indústria e caminhão na outra cidade. Duas infantarias sequenciais após o quartel levam 12 + 15 + 15 = 42 s. A linha civil leva 15 + 14 = 29 s. Mobilização no primeiro passo elegível ou exatamente 1 ou 2 dias depois.
- Cedro (1) ou Lago (10) contra Serra (3) ou Ferro (12). Na espera, parar as compras, continuar com infantaria ou alternar artilharia e infantaria começando por artilharia. Ao declarar, enviar todo o grupo ao destino sem novas ordens nem compras. A produção já paga pode terminar. A IA segue as regras normais.
- Quatro rotas × sete políticas de abertura = 28 cenários. Sementes 41, 73 e 109 exploram a variação de dano. Cada rota conta uma vez por política. Resultados iguais não aumentam a evidência. As rotas também compartilham mapa e economia. Sem inferência estatística.
- Limite de cinco dias após a declaração. Nenhum caso atingiu o limite. O teste emprega Main.step, mobilize, enqueue, produção, movimento, combate, IA e vitória originais. Substitui a inicialização gráfica por objetos mínimos e replica os estoques iniciais. Não executa cliques nem mede o tempo de reação humano.

## Resultados

I = infantaria, A = artilharia. Forças no instante da declaração. A coluna de vitória conta rotas em que a Azul venceu com todas as sementes. Perdas são unidades eliminadas, não pontos de vida. Primeira captura inclui território neutro e é medida desde a declaração.

| Espera e política | Preparo | Azul | Rubra | Vitórias consistentes | Primeira captura | Duração total |
|---|---:|---|---|---:|---:|---:|
| Imediata | 42 | 2I | 0 | 4/4 | 6,2–6,9 | 54,5–62,1 |
| 1 dia sem compras | 102 | 2I | 2I | 0/4 | 6,2–6,9 | 146,4–186,2 |
| 1 dia infantaria | 102 | 6I | 2I | 4/4 | 6,2–6,9 | 120–132 |
| 1 dia mista | 102 | 3I + 2A | 2I | 4/4 | 8,7–9,65 | 123–138 |
| 2 dias sem compras | 162 | 2I | 4I | 0/4 | 6,2–6,9 | 206,4–236,2 |
| 2 dias infantaria | 162 | 10I | 4I | 4/4 | 6,2–6,9 | 180–186 |
| 2 dias mista | 162 | 5I + 3A | 4I | 4/4 | 8,7–9,65 | 180–195 |

**Exceção** — Cedro → Serra, dois dias sem compras, semente 109. A Azul venceu aos 210 s. As outras duas sementes nessa rota deram vitória à Rubra. A espera sozinha não trouxe vantagem consistente. Os grupos de infantaria contínua não perderam unidades. A composição mista sofreu uma baixa azul em uma execução de um dia. A comparação inclui diferenças de custo, quantidade e velocidade, portanto não isola o valor da artilharia.

| Ataque imediato | Marcha até a vitória | Fim | Perdas Azul / Rubra |
|---|---:|---:|---:|
| Lago → Ferro | 12,5 | 54,5 | 0 / 0 |
| Cedro → Serra | 12,9 | 54,9 | 0 / 0 |
| Cedro → Ferro | 19,85 | 61,85 | 0 / 0 |
| Lago → Serra | 20,1 | 62,1 | 0 / 0 |

Estoques arredondados da Azul para a linha de infantaria, após os pagamentos e antes da marcha.

| Preparo | Dinheiro | Suprimentos | Petróleo | Mão de obra |
|---|---:|---:|---:|---:|
| 42 | 638 | 684 | 615 | 533 |
| 102 | 646 | 658 | 861 | 582 |
| 162 | 634 | 619 | 1.107 | 632 |

## Auditoria e diagnóstico

1. [README](../README.md), [análise anterior](Analise.md), [Main](../core/Main.gd) e [HUD](../ui/GameHUD.gd). A condição de três cidades confere. Como cada lado já tem duas, a primeira cidade tomada encerra o jogo. Na paz, o placar usa quatro como denominador e a orientação destaca mobilização. A meta explícita aparece na guerra. A interface limita a exibição dos requisitos a 1/1 e 2/2, sem limitar o recrutamento real. A taxa por hora usa corretamente 2,5 segundos de simulação por hora.
2. [IA](../ai/SimpleAI.gd) e [custos](../data/GameDefs.gd). A IA começa aos 10 s, prioriza indústria, caminhão e quartel nas duas cidades. Na abertura rápida está terminando os caminhões quando começa a guerra. Mesmo iniciando quartéis aos 50 s, só poderia ter infantaria aos 77 s ou depois. O ataque mais lento terminou aos 62,1 s. A instrução de preparar a economia é compatível com a mobilização, mas não garante defesa a tempo.
3. [Província](../map/Province.gd). Indústria e caminhão multiplicam a produção natal por 2,4. O estoque azul sustenta dez infantarias aos 162 s. A Rubra verifica menos de quatro unidades antes de pedir infantaria na paz, sem contar as filas. Pico observado de quatro. Ultrapassar quatro por pedidos simultâneos permanece hipótese. A paz depende da decisão humana e pode se prolongar indefinidamente sem declaração.
4. [Rotas](../map/MapManager.gd) e [marcha](../entities/ArmyStack.gd). Entre as 104 ordens rubras registradas, 65 apontaram para neutros e 39 para território azul. São contagens de eventos correlacionados, não probabilidades. Em 54 execuções não houve ordem rubra, inclusive em todas as imediatas. A IA parte de 210 para neutros e 180 para cidades inimigas, desconta distância direta e vida inimiga. Uma cidade exige ao menos três unidades locais para despachar um grupo. O viés de pontuação existe, mas não explica derrotas sem ordens. A rota Pinhais → Cedro foi 18,1% mais longa que a reta. O A* pondera a entrada em áreas rurais por 1,12, enquanto a marcha percorre segmentos geométricos à velocidade da unidade mais lenta. Não se demonstrou que trocar a métrica mudaria o vencedor.
5. [Combate](../core/CombatResolver.gd) e [Smoke](../tests/Smoke.gd). Dano aleatório entre 85% e 115%, com até dez contribuições por grupo. O Smoke prepara exércitos para suas vitórias programadas. Ele valida regressões, mas não detecta a janela inicial desguarnecida.

## Como ler os dados

Cada linha JSON representa uma execução. stock, losses e end_forces seguem a ordem Azul, Rubra. blue e red mostram composição inicial na guerra, red_peak o máximo em paz. losses usa recrutamentos concluídos menos sobreviventes. winner vale 1 para Azul, 2 para Rubra e 0 para limite. prep e total partem do início da partida. first_capture, first_city e eventos partem da declaração.

- captures contém tempo, província, dono anterior e novo dono.
- orders contém tempo, origem, destino, dono do destino, rota escolhida e rotas para as cidades azuis. São ordens efetivamente despachadas, sem registrar candidatos rejeitados. direct mede a reta, length soma os segmentos, astar aplica os pesos e path lista os destinos intermediários e final. Os identificadores seguem MapManager.NAMES.

## Próximo ciclo, sujeito a aprovação

1. Reproduzir a janela no jogo completo com atrasos de comando de 5, 10 e 20 s. Comparar a abertura paralela com a sequência de uma única cidade usada no Smoke. Medir se há contato militar antes da primeira vitória.
2. Se a janela persistir, comparar em experimento isolado uma guarnição antecipada da IA com a referência atual. Manter as mesmas quatro rotas e medir quanto cada opção altera tempo, baixas e possibilidade de defesa. Evitar mudar simultaneamente economia e pontuação de alvos.
3. Depois, testar seleção de alvo com forças iniciais equivalentes e registrar a classificação de todos os candidatos. Investigar estagnação em guerras longas e paz sem declaração separadamente.

Riscos técnicos incluem divergência futura dos estoques copiados, dependência da cadência de 200 passos para observar ordens e diferenças na sequência aleatória ao suprimir efeitos gráficos. As três sementes não cobrem eventos raros. Não foram testados tanques, reforços azuis após a declaração, defesa ativa, divisões de grupos ou jogadores humanos. Nenhuma mudança de regra, IA ou balanceamento foi implementada.
