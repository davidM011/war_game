# F0-01 · Auditoria e governança · 20/12/2026

**Referência funcional** 459a80a1aa09d9d9d9818357b29327b491a14919. **Base documental local** ae0b24c. Branch docs/project-foundation. Tag local fase0-base-459a80a. Cópias verificadas em .git/fase0-459a80a dos três arquivos não rastreados e quatro saídas de Preview. A tag não inclui esses arquivos. Não houve envio remoto.

## Objetivo e inventário

Avaliar o protótipo, instituir colaboração e preparar decisões sustentáveis para PC. Encontrados dois commits em main, nenhum AGENTS preexistente e três arquivos locais do Ciclo 01. Origem configurada para davidM011/war_game. Permissões remotas não consultadas nesta fase local.

Analisados README, .gitignore, histórico e ignorados, Jogar.cmd, project.godot, main.tscn, Dossie/Analise.md, Capturas.gd, cinco imagens, Ciclo01.md e dados JSONL. Revisados Main, SimulationClock, CombatResolver, SimpleAI, Province, MapManager, GameDefs, ArmyStack, GameHUD, Smoke, Preview, Opening e os dez scripts visuais da [arquitetura](../ARCHITECTURE.md) e [auditoria](../TECHNICAL_AUDIT.md), incluindo Patrol e os três shaders embutidos. Conferidos registro de origem, parâmetros de importação e uso do GLB. Não havia AGENTS.md na referência.

**Alterações** — README recebeu índice. Criados AGENTS.md, CHANGELOG.md, 18 guias em docs e três documentos em collaboration. Nenhuma mudança em scripts, cenas, configurações, arte ou dados do proprietário. O histórico anterior do dossiê continua acessível.

## Parecer independente

O ponto forte é poder ler a mesma cidade como centro econômico e posição militar. O jogo já resolve partidas completas com pausa e regras de produção acessíveis por dados. A abertura, porém, pode terminar antes de o oponente reunir forças. As duas cidades azuis usam a mesma base urbana. Sua posição no grafo muda a marcha. Não se demonstrou especialização econômica individual, importância estratégica do relevo ou incentivo suficiente à repetição.

Concordo com o protocolo recebido sobre escopo independente, evidência e preservação. Divergiria de uma execução estritamente linear das fases. Legibilidade e direitos de uso precisam de verificação cedo. A separação de sistemas só se justifica diante de custo demonstrável. Uma reescrita agora arriscaria a referência usada para comparar mudanças. A [visão](../PROJECT_VISION.md) e o [roadmap](../ROADMAP.md) são propostas do Codex.

## Evidência e limites

Inicialização gráfica, Smoke, Preview e Opening passaram. [Detalhes e hash](../TESTING.md). A primeira cidade encerrou as partidas medidas. Ataque imediato venceu quatro rotas sem baixas. Espera sem compras perdeu 23 de 24 execuções correlacionadas. As 84 execuções representam 28 combinações. Não inferir taxa de vitória humana. [Análise](../BALANCING.md).

Riscos principais — divergência de inicialização, seleção de tropas em áreas densas, manutenção duplicada dos limiares de mobilização, escalabilidade sem perfil e procedência comercial incompleta. Permanecem pendentes partidas humanas, exportação, testes de duração longa e hardware mínimo.

## Deliberação

Recomendo [B02 e preparação de B03](../BACKLOG.md), com aprovação prévia. O proprietário decide publicação das duas entregas separadamente, identidade proposta, duração desejada, valor de uma vitória sem combate e autorização do ensaio. [Perguntas de revisão](CHATGPT_REVIEW.md). [Continuidade](NEXT_SESSION.md).

## Texto para encaminhar ao ChatGPT

> Revise a Fase 0 de Fronteira Boreal. A base funcional é 459a80a. Consulte os anexos locais ou a branch publicada que eu indicar. Veja primeiro docs/TECHNICAL_AUDIT.md, BALANCING.md, PROJECT_VISION.md, ROADMAP.md e collaboration/CHATGPT_REVIEW.md dentro de docs, além das imagens em Dossie. Em 28 combinações e três sementes, a abertura paralela mobilizou em 42 s e venceu nas quatro rotas antes da defesa. Esperar sem recrutar perdeu 23 de 24 execuções relacionadas. Esperar recrutando também permitiu vencer. Avalie se a janela premia surpresa ou elimina decisões, se a primeira conquista urbana deve encerrar a partida e quais medições humanas devem preceder ajustes. Questione a sequência proposta e indique o que não conseguiu acessar.

## F0.1 · 20/12/2026 · publicação para revisão

Base funcional 459a80a e documentação anterior 5bc0af5. Objetivo autorizado em [D-0003](../DECISIONS.md). Conferidos histórico, permissões, origem, arquivos ignorados, tag de base e conteúdo das duas entregas. A e B compartilham a base e não dependem de merge entre si.

A preserva os dois commits de documentação. Atualizados governança, histórico, estado, decisões, planejamento de balanceamento e os três registros de colaboração. B contém exclusivamente os três arquivos anteriores em [284e1a8](https://github.com/davidM011/war_game/commit/284e1a81873dc78b277dd6c7b2bb06428019371e). Os blobs conferem byte a byte com as cópias de segurança. Conferidos 84 registros e 54 sem ordens. Não se repetiu a simulação que sobrescreve dados. Resultados de execução anteriores constam em [testes](../TESTING.md).

Risco principal — confundir ausência de registro com falha da IA. [GPT-REVIEW-001](CHATGPT_REVIEW.md) distingue parecer sobre o relatório e revisão pendente dos arquivos. Perguntas para a revisão — quais sinais comprovam oportunidade real e que divergências de inicialização invalidariam a matriz? Recomenda-se revisar [o desenho do ensaio](../BALANCING.md#proposta-de-fase-1) antes de decidir sobre execução. Nenhuma autorização para iniciar a Fase 1.
