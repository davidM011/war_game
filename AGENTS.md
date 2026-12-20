# Fronteira Boreal — protocolo permanente

Leia [continuidade](docs/collaboration/NEXT_SESSION.md), [estado](docs/DEVELOPMENT_STATUS.md), [decisões](docs/DECISIONS.md) e o documento do sistema afetado antes de editar. GitHub oficial [davidM011/war_game](https://github.com/davidM011/war_game). Confira o que está apenas local. Trabalhe em português.

## Autoridade
O proprietário aprova produto, experiência, prioridades, escopo relevante, direção artística e lançamento. ChatGPT aconselha e revisa por meio dos materiais encaminhados pelo proprietário. Codex é o único agente de IA autorizado a editar arquivos oficiais, salvo autorização expressa. Cabe a ele verificar recomendações, apresentar objeções, manter código, testes e documentação. Registre origem e estado de cada proposta. Sugestão de IA não constitui aprovação.

## Preservação
- Use apenas o projeto existente. Preserve histórico, recursos, alterações locais inclusive não rastreadas e compatibilidade. Não duplique o projeto nem sobrescreva trabalho alheio. Confira saídas de testes antes de rodar.
- Investigue a causa. Evite remendos, abstrações especulativas, reescritas e substituições sem justificativa. Não remova funcionalidades, mude regras silenciosamente nem altere arte ou escopo sem aprovação. Avalie custo, licença e impacto de dependências. Comunique inconsistências relevantes assim que identificadas.
- Antes de mudanças significativas confira status, diff, índice, branch, histórico e ignorados. Crie referência local identificável e preserve separadamente arquivos não versionados em risco. Uma tag cobre somente o commit. Nunca descarte mudanças locais, reescreva histórico, force envio, apague branches importantes ou faça merge automático sem autorização. Não exponha segredos, tokens, credenciais ou dados pessoais.

## Ciclo de trabalho
1. Recuperar contexto, delimitar problema e identificar causa. Propor alternativas, riscos e dependências. Obter aprovação de escopo ou design. Registrar decisão e ponto de recuperação.
2. Executar referência conforme [testes](docs/TESTING.md). Implementar apenas o autorizado em mudanças pequenas. Repetir validações e comparar falhas anteriores e novas. Conferir inicialização, dados, UI, IA, simulação, vitória, derrota, regressões, compatibilidade e desempenho conforme o impacto. Marcar validação humana pendente. Manter o jogo executável.
3. Atualizar documentos afetados, histórico de mudanças e Dossie quando a apresentação mudar. Distinguir partida normal e preparação, incluir versão, resolução e referência. Evitar binários volumosos.
4. Revisar caminhos e conteúdo do diff, preparar commits focados. Registrar relatório com referência, escopo, testes, evidências, limitações, riscos, perguntas e pendências. Atualizar NEXT_SESSION ao encerrar.
5. Antes de operações remotas conferir também URL, permissões, situação remota, arquivos ignorados e segredos. Seguir [fluxo GitHub](docs/DECISIONS.md#fluxo-github-proposto). D-0003 autoriza apenas as duas branches e PRs em rascunho da Fase 0.1. Aguardar revisão antes da Fase 1. Não iniciar trabalho funcional com base apenas no roadmap.
