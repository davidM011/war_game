# Movimento, batalha e controle

[ArmyStack](../entities/ArmyStack.gd) usa o caminho de MapManager e mantém o trecho iniciado ao trocar destino. O grupo avança à velocidade de sua unidade mais lenta. A divisão exige grupo próprio parado, sem combate e com duas ou mais unidades.

[CombatResolver](../core/CombatResolver.gd) verifica encontro no ponto, em sentidos opostos no mesmo trecho ou por proximidade no mesmo sentido. Na guerra, a cada 60 passos, cada grupo seleciona o primeiro adversário elegível na iteração. À distância só artilharia contribui contra grupo em ponto vizinho. No contato, o ataque depende da blindagem predominante do alvo e da vida proporcional dos atacantes.

Somam-se até dez maiores contribuições e aplica-se variação de 0,85 a 1,15. Defensor em ponto próprio recebe redução de 25% por nível de bunker. O dano é acumulado antes da aplicação e consome unidades pela ordem interna. Main remove grupos vazios, verifica ocupação sem combate e reavalia vitória.

Hipóteses para ensaio controlado — inverter a ordem de criação dos grupos e a ordem interna das unidades. Medir se prioridade de alvo ou absorção de dano muda o resultado sem mudar orçamento.
