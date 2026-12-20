# Validação reproduzível

Godot 4.8.stable.official.6b1d9928d em Windows com projeto já importado. Rodar na raiz com executável no PATH. Usar build com assert ativo. Conferir log, marcadores finais e código de saída. Um limite de quadros pode encerrar um roteiro antes das verificações.

**Antes de executar**, conferir o Git e preservar individualmente todas as saídas existentes, inclusive arquivos ainda sem commit. Preview grava overview.png, cidade.png, closeup.png e caminhao.png na raiz. Opening substitui Dossie/Ciclo01.jsonl. O roteiro independente Dossie/Capturas.gd substitui as cinco imagens do dossiê. Não executar em paralelo com edição dessas saídas.

~~~sh
godot --version
godot --path . --quit-after 8
godot --headless --path . --script res://tests/Smoke.gd
godot --path . --script res://tests/Preview.gd --quit-after 180
~~~

Se o teste local do Ciclo 01 estiver disponível, executar também

~~~sh
godot --headless --path . --script res://tests/Opening.gd --quit-after 110
~~~

| Prova de 20/12/2026 | Resultado |
|---|---|
| Cena real | Inicialização gráfica por oito quadros, saída 0 em OpenGL 3.3, GTX 1660 SUPER |
| [Smoke](../tests/Smoke.gd) | Saída 0. Elevação, painel, compras, mobilização, entrada, captura, marcha, pausa, filas, combate e artilharia. Vencedores 1 no dia 1 às 09h36 e 2 no dia 2 às 02h24 |
| [Preview](../tests/Preview.gd) | Saída 0, Tripo GLB true e OK 3D combat. Imagens da raiz recuperadas das cópias locais |
| Opening | Saída 0, OK strategic trials 84. Conferidas 84 chaves distintas e agregados. SHA-256 anterior e posterior 09F13540FDB08F099CAC97DD629A513E747F46459CA45FB65B8F0A106E941230 |

[Limites da matriz](BALANCING.md). Smoke injeta quartéis e forças em parte dos cenários. Preview valida propriedades e efeitos, sem comparação automática dos pixels. Opening usa uma subclasse com montagem simplificada. Ainda faltam teste humano, paridade interativa, máquina limpa, exportação, desempenho, acessibilidade e ensaio prolongado. As provas acima valem para a versão funcional de referência.
