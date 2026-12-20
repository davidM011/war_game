# Logística atual e interpretação

A indústria habilita um caminhão por cidade. A compra consome dinheiro, petróleo e mão de obra. O veículo conta para a mobilização e aumenta todas as receitas locais em 60%. A regra é [Province.factor](../map/Province.gd).

[Convoy.set_route](../visual/Convoy.gd) prefere a direção de um vizinho aliado, usa parte da estrada e amostra a superfície visual. Main.render cria o percurso se vazio. A produção não espera uma chegada. Ordens militares usam outro mecanismo, o grafo de MapManager.

A [imagem do veículo](../Dossie/caminhao.png) pode sugerir transporte entre cidades. Antes de propor interrupções, pedir que jogadores antecipem o resultado de perder a província vizinha. Se esperarem bloqueio, comparar explicação do bônus atual e protótipo de rota somente após aprovação. Não existe nesta versão uma rede de cargas com estoque em trânsito.
