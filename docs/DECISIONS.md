# Registro de decisões

## D-0001 · 2026-12-20 · aprovada e vigente

- **Contexto e problema.** Materiais locais e histórico publicado divergiam. Era necessário transmitir contexto entre proprietário, ChatGPT e Codex.
- **Alternativas avaliadas nesta auditoria.** Depender apenas do histórico de chat ou manter referência versionada com relatórios e decisão explícita.
- **Decisão do proprietário.** Adotar GitHub como fonte oficial, revisão consultiva do ChatGPT e edição oficial pelo Codex sob autoridade do proprietário. Fase 0 exclusivamente local e documental até revisão.
- **Justificativa.** Preservar trabalho existente, distinguir recomendações de requisitos e tornar os ciclos verificáveis.
- **Consequências.** Sem alterações funcionais ou remotas neste ciclo. Material local deve ser identificado até publicação. Responsável pela aprovação de escopo e envio é o proprietário.

## D-0002 · 2026-12-20 · proposta sem aprovação

- **Contexto e problema.** O ataque rápido evita a defesa nos cenários medidos. Não se sabe se o jogador reproduz a mesma abertura.
- **Alternativas.** Mudar vitória, antecipar defesa ou medir atrasos e entendimento do HUD primeiro.
- **Recomendação do Codex.** Medir primeiro. Evita combinar causas e permite escolher um único ajuste posterior.
- **Consequência e responsável.** Preservar a referência funcional até decisão do proprietário. Nenhum ajuste autorizado.

## Fluxo GitHub proposto

Manter main estável. Separar docs/project-foundation de test/opening-balance, com commits pequenos e revisões independentes. Antes de publicar conferir status, índice, histórico, ignorados, informações sensíveis, branch, URL e permissões no destino. Conferir novamente divergência com main. Nenhuma permissão remota foi inferida nesta auditoria.

Com autorização, abrir issues para itens do backlog com evidência, reprodução, critério de aceite e dependências. Usar uma área como gameplay, ai, architecture ou testing e estado needs-review. Reservar approved para aprovação explícita. Agrupar por marco do roadmap validado. Cada PR deve registrar resumo, justificativa, limites, riscos, testes, reprodução e ponto de recuperação. Revisão do proprietário antes de merge. Não publicar dados privados de sessões humanas.

## D-0003 · 2026-12-20 · autorização limitada

O proprietário autorizou publicar a documentação em docs/project-foundation e as três evidências originais em test/opening-balance-cycle01, com dois PRs em rascunho contra main. A separação permite auditar as entregas de forma independente e mantém a referência funcional. Em vez de integrar os resultados à documentação, usar links fixados no commit de evidências. Nenhum merge, ajuste funcional ou início da Fase 1 autorizado. Aguardar revisão conjunta.
