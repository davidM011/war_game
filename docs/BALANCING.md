# Evidência da abertura

[Análise inicial](../Dossie/Analise.md) → hipótese de espera vantajosa → controle com e sem compras. A reexecução de 20/12/2026 reproduziu os mesmos bytes do Ciclo 01. A entrega separada inclui Dossie/Ciclo01.md, Dossie/Ciclo01.jsonl e tests/Opening.gd. Referências fixas na proposta abaixo. Esta síntese permite revisar a conclusão sem esses arquivos.

Duas origens militares × dois alvos × sete políticas = 28 combinações. Sementes 41, 73 e 109 para variação de dano. São 84 execuções relacionadas. O grupo azul marcha inteiro, sem novos comandos ou compras depois da declaração. A IA usa o comportamento vigente.

| Preparação | Contingente azul / rubro | Resultado observado |
|---|---|---|
| 42 s, ataque imediato | 2 / 0 | Todas as quatro rotas venceram sem baixas entre 54,5 e 62,1 s totais |
| 102 s, espera sem compra | 2 / 2 | Derrota nas quatro rotas com as três sementes |
| 102 s, infantaria ou mista | 6 ou 5 / 2 | Vitória em todas as rotas |
| 162 s, espera sem compra | 2 / 4 | Uma vitória em Cedro → Serra com semente 109. Outras 11 derrotas |
| 162 s, infantaria ou mista | 10 ou 8 / 4 | Vitória em todas as rotas |

**Conclusão restrita.** Atacar cedo minimizou tempo e perdas nessa matriz. A espera com compras também venceu. O controle sem compras mostra que o tempo extra sozinho não explica vantagem. Duas cidades trabalhando em paralelo alcançam prontidão em 42 s, com quartel e duas infantarias em uma e indústria e caminhão em 29 s na outra. A IA ainda prepara sua infraestrutura. A rota Lago → Ferro exigiu só 12,5 s de marcha. Não há prova de estratégia universal, sequência ótima entre todas as construções ou rejogabilidade humana.

**Próximo ensaio proposto.** Cruzar quatro rotas, abertura sequencial ou paralela e atrasos de 0, 5, 10 e 20 s após prontidão. Manter o restante constante e depois testar separadamente atraso de compra. Medir instante da primeira defesa, contato, conquista, baixas e vitória. Distinguir defesa enfileirada de unidade pronta. Registrar o que diverge na cena real. Separar variantes com ou sem combate antes de discutir guarnição e meta de vitória.

## Proposta de Fase 1

**Somente planejamento.** Referência funcional [459a80a](https://github.com/davidM011/war_game/tree/459a80a1aa09d9d9d9818357b29327b491a14919). Evidências congeladas no [relatório](https://github.com/davidM011/war_game/blob/284e1a81873dc78b277dd6c7b2bb06428019371e/Dossie/Ciclo01.md), [JSONL](https://github.com/davidM011/war_game/blob/284e1a81873dc78b277dd6c7b2bb06428019371e/Dossie/Ciclo01.jsonl) e [roteiro](https://github.com/davidM011/war_game/blob/284e1a81873dc78b277dd6c7b2bb06428019371e/tests/Opening.gd). Não substituir a série original.

### Controles e comparação

1. Antes de interpretar resultados, comparar a cena completa e Trial com os mesmos comandos nos mesmos passos. Conferir mapa, donos, estoque, taxas, relógio, filas, efetivos, caminho e prontidão no início, em cada compra, na mobilização e na primeira decisão rubra posterior. Comparar tempos em passos inteiros e declarar tolerância numérica para recursos. Registrar a primeira divergência e suspender inferência causal se ela afetar o resultado.
2. Cruzar Cedro e Lago com Serra e Ferro. Na linha paralela reproduzir quartel e duas infantarias na origem, indústria e caminhão na outra cidade. Na sequencial, usar a mesma distribuição, mas iniciar o quartel somente após terminar o caminhão. Manter ordens, compras e forças iniciais comparáveis. O tempo adicional muda renda e fase do relógio da IA. Registrar ambos.
3. Após prontidão, esperar 0, 5, 10 ou 20 segundos simulados sem compras extras. Declarar e ordenar marcha no mesmo passo. São 32 células. Atraso de compra ou de marcha seria outro experimento. Confrontar apenas as quatro células paralelas sem atraso com seus equivalentes exatos do Ciclo 01. Usar os controles de 1 e 2 dias como contexto.
4. Parear sementes 41, 73 e 109. Verificar se houve sorteio relevante para dano, qual foi a primeira divergência e se mudou o resultado. Mesma semente não garante mesma sequência quando o número de chamadas varia. Preservar trajetórias equivalentes como um resultado por célula, sem tratá-las como amostras independentes. Separar tempo simulado e duração real observada.

### Viabilidade das medições

| Sinal | Definição proposta e limite |
|---|---|
| Ameaça e percepção | Registrar momento da ordem azul e primeira avaliação da IA com aquela ameaça presente. A IA não expõe estado explícito de percepção. Separar exposição de reconhecimento. |
| Primeira decisão militar | Registrar primeira decisão de produção militar em paz e primeira avaliação em guerra, inclusive manter guarnição. Requer observação dos ramos internos. |
| Ordem e defesa | Registrar emissão, destino, aceitação e início do movimento separadamente. Registrar defesa já presente, primeiro reforço produzido e primeira chegada ao alvo ameaçado. A intenção defensiva exige evidência. |
| Combate e vitória | Registrar primeiro contato e primeiro dano positivo separadamente, conquista urbana, vencedor e passo final. Ausência de evento recebe valor ausente, nunca zero. |
| Oportunidade real | Entre declaração e fim, contar avaliações, força livre, guarnição mínima, caminho válido e tempo de chegada estimado. Separar poder decidir de conseguir chegar antes da queda. |
| Investimentos | Por cidade, registrar pagamento, conclusão, uso antes do fim e tempo ativo. Separar produção adicional estimada, unidade usada e obra inconclusa. Não atribuir causalidade a um bônus sem controle. |
| Recursos e perdas | Por lado e recurso, reconciliar saldo inicial + produção bruta − compras − manutenção + ajuste de piso = saldo final. Por tipo, conciliar estoque militar inicial + recrutamentos concluídos − sobreviventes. Dividir grupo não é perda. |

### Diagnóstico e critério de revisão

Revisitar os 54 casos sem despacho. O JSONL anterior registra ordens observadas e não documenta todas as alternativas rejeitadas. Primeiro verificar cobertura comparando emissão com o observador. Classificar por eventos verificáveis — término antes de avaliação, força indisponível, guarnição retida, marcha impedida, ausência de caminho, chegada tardia ou ordem omitida pelo observador. Admitir múltiplas causas ou evidência insuficiente. Só avaliar erro de decisão quando existia alternativa viável. Não deduzir falha de percepção de um registro vazio.

Propor como entrega uma tabela por célula com diferenças entre sementes, cobertura de eventos, comparação dos controles, exceções e casos inconclusivos. Manter limite de cinco dias após declaração e distinguir tempo esgotado de derrota. Observar jogadores em etapa separada. Nenhum teste novo ou ajuste de regra foi executado nesta fase.
