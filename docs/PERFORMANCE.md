# Desempenho e escala

Não foram medidos FPS, memória ou orçamento de quadro. Inicializar em uma GTX 1660 SUPER comprova execução naquele ambiente.

| Candidato observável | Como verificar antes de otimizar |
|---|---|
| Main._process projeta na pausa. Main.render volta a projetar após passos. | No profiler comparar pausa com câmera fixa, câmera móvel e velocidade 1×. Medir tempo de project e refresh. |
| Combat.engage compara pares antes e depois de avançar e após dano. SimpleAI percorre grupos por alvo e força. | Registrar grupos, províncias e tempo de script em 1× e 10×. Comparar grupos dispersos e concentrados. |
| Clock.pending consome passos em laço. Cada disparo cria efeitos e tweens. | Registrar picos durante combate, atraso do relógio e contagem de nós após cessarem disparos. |
| Geração de terreno, colisão e vegetação no início. | Separar primeira importação de inicialização com cache. Registrar memória, chamadas de desenho e duração. |

Protocolo proposto — mesma máquina, resolução, seed, câmera e cenário. Medir janelas de duração fixa após aquecimento, mediana e percentil 95 do tempo de quadro e separar CPU de GPU. Repetir no hardware mínimo quando definido. Preservar passo fixo, MultiMesh e atualização por assinatura de modelos salvo evidência em contrário.
