# Arquitetura observada

[project.godot](../project.godot) abre [main.tscn](../main.tscn), um Node3D com [Main.gd](../core/Main.gd). O script monta a árvore em execução. Não há cenas separadas para cada painel ou unidade no inventário da versão base.

| Módulo | Responsabilidade e dependência |
|---|---|
| [MapManager](../map/MapManager.gd) e [Province](../map/Province.gd) | Voronoi com semente 904, vizinhos e AStar2D. Província reúne dono, moral, produção, fila e referências a distrito e legenda. |
| [GameDefs](../data/GameDefs.gd) | Dicionários de requisitos, preços, atributos, nomes e duração consultados por produção, interface e combate. |
| [SimulationClock](../core/SimulationClock.gd) | Velocidade, passos, saldo de tempo e calendário. Main acumula delta e consome passos. |
| [ArmyStack](../entities/ArmyStack.gd) | Unidades, vida, movimento, dano e referências a modelo, marcador e linha. |
| [CombatResolver](../core/CombatResolver.gd) | Contato, cálculo e aplicação simultânea de dano. Callback opcional de disparo. |
| [SimpleAI](../ai/SimpleAI.gd) | Lê o jogo, chama enqueue, spawn e order e transfere unidades entre grupos. |
| [GameHUD](../ui/GameHUD.gd) | Cria controles, conecta ações, consulta estado e exibe fila, recursos, grupos e resultado. |
| visual/ | TacticalCamera3D projeta e seleciona. ProvinceTerrain3D cria superfície, colisores e cor. Environment3D e MapPropsGenerator montam ambiente e estradas. Kit agrega malhas. Building3D, Convoy, ArmyUnit3D e CombatVFX3D exibem produção e batalha. |

## Sequência
Entrada do mapa ou botão → Main valida e altera estado → relógio libera passos → economia → produção e moral → contato, movimento e novo contato → dano a cada 60 passos na guerra e remoção → captura → vitória → IA a cada 200 passos se a partida continuar. Depois do lote, render sincroniza distrito, modelo, projeção e HUD. Câmera e projeção também são atualizadas antes de testar pausa.

A visualização não é uma fronteira isolada. A captura escreve no HUD, a vitória chama finish e a remoção libera nós de cena. O teste de abertura substitui renderização e montagem, mas ainda instancia nós.

## Direção proposta, condicionada
Antes de abstrair, demonstrar paridade da abertura com a cena completa. Se divergirem estoques ou inicialização, centralizar somente esses valores. Se o custo de testar economia persistir, extrair primeiro o cálculo de taxas com testes de entrada e saída. Depois avaliar separar estado de referências visuais e unificar validação de comandos de IA e jogador. Persistência dependeria de IDs estáveis, relógio, filas, ordens, RNG e restauração testada. Áudio poderia consumir eventos de apresentação. Nenhuma dessas alterações foi iniciada.
