# Kickoff — AI Instructions

**Iniciado:** 2026-11-28
**Status:** completo

## Estado inicial observado

- Diretório com 5 arquivos Markdown: `README.md` e quatro `INSTRUCTIONS_FOR_*.md` (commits/branches, testes, CI/CD, documentação).
- Não é repositório git; não há `AGENTS.md`, `CLAUDE.md`, `.cursorrules`, manifesto, código, testes ou CI.
- O `README.md` já define um contrato de descoberta (agentes carregam `.ai-instructions/README.md` a partir de `AGENTS.md`/`CLAUDE.md`/`.cursorrules`) e uma política de documentação bilíngue (`docs/for_peoples/{en,pt-BR}`).
- Nenhuma cópia existente em outros projetos será migrada; o controle começa agora.

---

## Rodada 0 — Enquadramento

**Data:** 2026-11-28

**Perguntas**
1. Q: Que artefato este repositório é — pacote versionado e distribuível, ferramenta interna ou documentação de referência?
   A: Pacote de instruções versionado e distribuível, consumido por vários repositórios. Profundidade: 4 rodadas.
2. Q: Qual é a dor real hoje?
   A: Principal: as instruções não chegam ou derivam entre repositórios (cópias manuais desatualizadas). Secundária: aderência dos agentes às regras já presentes.
3. Q: Quem consome?
   A: O desenvolvedor solo e seus agentes, em vários projetos pessoais.
4. Q: Qual resultado mensurável em 90 dias prova que funcionou?
   A: Instalar/atualizar em N repositórios com um comando, sem edição manual, e nenhum repositório rodando versão divergente. (A publicação pública com changelog não é critério de sucesso.)
5. Q: Confirma a lista de não-objetivos?
   A: Sim, com uma ressalva: o pacote passará a conter instruções específicas de linguagem. O núcleo continua agnóstico de stack; os módulos de linguagem são adicionais.
6. Q: Este diretório passa a ser um repositório git próprio?
   A: Sim: repositório próprio, branch `main`, tags `vX.Y.Z`.

**Decisões**
- D1: O produto é um pacote de instruções versionado, distribuível e consumido por outros repositórios. — motivo: o README já descreve um contrato de descoberta e regras para repositórios consumidores; isso é uma biblioteca, não um conjunto de notas.
- D2: A dor principal é a deriva entre cópias; a aderência dos agentes é consequência parcial. — motivo: um pacote resolve distribuição; enforcement seria outro produto.
- D3: Usuário primário é o desenvolvedor solo com agentes. — motivo: mantém governança e suporte pequenos, sem impedir publicação futura.
- D4: Sucesso = instalação/atualização em N repositórios por comando, sem edição manual e sem versões divergentes. — motivo: verificável por comando; publicação pública não é requisito.
- D5: Não-objetivos: não é runtime/plugin/system prompt; não substitui linter, formatador ou CI do consumidor; não gerencia credenciais; não hospeda documentação de produto dos consumidores. O núcleo é agnóstico de stack, mas o pacote incluirá módulos de linguagem. — motivo: delimita o escopo sem bloquear a evolução pedida.
- D6: Nenhuma migração de cópias existentes em outros projetos; o controle vale a partir da adoção. — motivo: decisão explícita do usuário.
- D7: O projeto vira repositório git próprio, com `main` e tags `vX.Y.Z`. — motivo: sem versão fixa não há instalação reproduzível nem detecção de divergência.

**Adiado**
- Quais linguagens entram primeiro e como os módulos são carregados — Rodada 2.
- Mecanismo de instalação/atualização — Rodada 1.

---

## Questões em aberto
> **Superado.** Esta tabela reflete a Rodada 0; o estado final está no fim do arquivo.

| Questão | Por que importa | Dono | Necessário até |
| --- | --- | --- | --- |
| Mecanismo de distribuição | Define o contrato de instalação e atualização | usuário | Rodada 1 |
| Linguagens iniciais e carregamento condicional | Evita inflar o contexto dos agentes | usuário | Rodada 2 |
| O pacote aplica a si mesmo a política bilíngue? | Define o layout de docs deste repositório | usuário | Rodada 2 |

## Premissas
> **Superado.** Premissas finais no fim do arquivo.

- Os repositórios consumidores são repositórios git locais na mesma máquina — validar na Rodada 1.
- O usuário opera Linux (ambiente atual) — validar na Rodada 1.
- Os documentos atuais permanecem a base do núcleo, sem reescrita integral — validar na Rodada 2.

---

## Rodada 1 — Restrições e distribuição (parcial)

**Data:** 2026-11-28

**Perguntas**
1. Q: Como o pacote é instalado e atualizado? (CLI vendorizado / submodule / subtree / pacote npm)
   A: Em discussão. O usuário exige que a verificação detecte cópias alteradas, mostre a diferença e permita uma decisão: sobrescrever, promover a alteração a novo padrão ou ignorar.
2. Q: Onde as instruções ficam no repositório consumidor?
   A: `.ai-instructions/` vendorizado, com bloco gerenciado em `AGENTS.md` e ponteiros gerados em `CLAUDE.md` e `.cursorrules`.
3. Q: Como detectar divergência? (lock com hash / só VERSION / nada)
   A: Em discussão junto com a pergunta 1; o requisito é diff e decisão, não apenas aviso.
4. Q: Quais plataformas?
   A: Somente Linux.
5. Q: O que exige rede?
   A: Instalar de uma tag já baixada funciona offline; atualizar busca tags no remoto; `check` é sempre offline.
6. Q: Escala, equipe e prazo?
   A: 5–15 repositórios locais, uma máquina, um mantenedor, sem prazo duro.

**Decisões**
- D8: Conteúdo vendorizado em `.ai-instructions/`, com bloco gerenciado e idempotente em `AGENTS.md` delimitado por marcadores, e ponteiros gerados em `CLAUDE.md`/`.cursorrules`. — motivo: arquivos reais são visíveis em qualquer clone, inclusive raso, e preservam o contrato de descoberta.
- D9: Suporte somente a Linux. — motivo: é o ambiente real; reduz superfície de manutenção.
- D10: Rede é necessária apenas para buscar versões; instalação de tag local e verificação funcionam offline. — motivo: mantém a fonte de verdade no remoto sem exigir conexão para auditar.
- D11: Escala de 5–15 repositórios locais, um mantenedor, sem prazo. — motivo: dimensiona o design para o uso real.

**Adiado**
- Mecanismo de distribuição e resolução de conflitos — Rodada 1b (discussão solicitada pelo usuário).
- Estrutura do registro de integridade — Rodada 1b.

---

## Rodada 1b — Distribuição, diff e resolução

**Data:** 2026-11-28

**Perguntas**
7. Q: Onde vive o CLI, e o repositório passa a ter código?
   A: `bin/aii` dentro do pacote, versionado junto, instalado por symlink em `~/.local/bin/aii`. Aceito o custo de testes de shell e CI.
8. Q: O que significa "tornar as mudanças o novo padrão"?
   A: Promover ao pacote: copiar os arquivos alterados para o clone local, criar branch e commit; merge e tag continuam manuais.
9. Q: De onde vem a base para o diff e para a promoção?
   A: Do clone local do pacote, com checkout da tag registrada no lock.
10. Q: "Ignorar" é permanente ou só da execução atual?
    A: Só da execução atual. Nenhum override é gravado.
11. Q: O que acontece ao atualizar com arquivo modificado localmente?
    A: Aborta, lista os conflitos e exige decisão; `--force` sobrescreve com backup `.bak`.
12. Q: Como o `status` descobre os repositórios com cópia?
    A: Varredura de raízes configuradas, usando `.ai-instructions.lock.json` como marcador.

**Decisões**
- D12: O CLI é `bin/aii` no próprio pacote, versionado com o conteúdo e exposto por symlink em `~/.local/bin/aii`. — motivo: regra e ferramenta mudam juntas; versões separadas recriam a deriva. Consequência aceita: o repositório passa a ter código, testes de shell e CI.
- D13: "Novo padrão" = promover: copiar os arquivos alterados para o clone local do pacote, criar um branch e um commit; merge e tag permanecem atos manuais. — motivo: respeita as regras de branch, merge e tag que o próprio pacote publica.
- D14: A base do diff é o clone local do pacote na tag registrada; o caminho fica em `~/.config/aii/config` e a ausência do clone é erro explícito. — motivo: diff exato sem duplicar conteúdo em cada consumidor.
- D15: "Ignorar" vale apenas para a execução atual; nenhum override é persistido. — motivo: decisão do usuário. Risco aceito: o aviso reaparece na próxima verificação.
- D16: A atualização é abortiva: conflito em qualquer arquivo cancela a atualização inteira do repositório; `--force` sobrescreve com backup `.bak`. — motivo: evita estado parcial, em que parte do repositório está em uma versão e parte em outra.
- D17: A descoberta de cópias é por varredura de raízes configuradas, com o lock como marcador; não existe registro global de repositórios. — motivo: um registro ficaria desatualizado quando um repositório é movido ou apagado.

**Adiado**
- Nome do branch de promoção e formato das mensagens/exit codes — Rodada 3.
- Formato exato do lock — Rodada 3.

---

## Rodada 2 — Estrutura, módulos e versionamento

**Data:** 2026-11-28

**Perguntas**
13. Q: Como o pacote se organiza internamente?
    A: `core/` + `languages/<lang>/` + `bin/` + `docs/`, com `VERSION` e `AGENTS.md` na raiz.
14. Q: Quais linguagens entram primeiro?
    A: Java, somente.
15. Q: Como um repositório declara os módulos?
    A: Explícito no install (`--lang`), com detecção de `pom.xml`/`build.gradle*` apenas como sugestão; o lock registra o que foi confirmado.
16. Q: Qual é a fonte de verdade da versão?
    A: Arquivo `VERSION` na raiz; o CI valida que a tag `vX.Y.Z` coincide.
17. Q: O pacote aplica a si mesmo a política de documentação?
    A: Sim, em escopo mínimo: README em inglês com switcher e `docs/for_peoples/{en,pt-BR}/{README,installation,usage}.md`; `docs/spec/` fica fora.
18. Q: O que vai no bloco gerenciado de `AGENTS.md`?
    A: Bloco curto com ponteiro para `.ai-instructions/README.md`, precedência, módulos instalados e `aii check`.

**Decisões**
- D18: Estrutura `core/` (núcleo agnóstico), `languages/<lang>/`, `bin/aii`, `docs/`, `tests/`, `VERSION` e `AGENTS.md` na raiz. — motivo: separa o que todo consumidor recebe do que é opcional e torna o conjunto gerenciado explícito.
- D19: Única linguagem no MVP: Java. — motivo: é a stack real do usuário; módulos adicionais são pastas novas, sem mudança estrutural.
- D20: Seleção de módulos explícita no install (`--lang java`), com detecção de `pom.xml`, `build.gradle`, `build.gradle.kts` e `settings.gradle*` apenas como sugestão; o lock é a fonte de verdade do que está instalado. — motivo: contexto previsível; o comportamento não muda sozinho quando um manifesto aparece.
- D21: `VERSION` na raiz é a fonte de verdade; o CI falha se a tag não coincidir. — motivo: o consumidor precisa de uma string legível sem git e a regra já existe no documento de CI/CD.
- D22: O pacote segue a própria política bilíngue em escopo mínimo (README + `docs/for_peoples/{en,pt-BR}` com README, instalação e uso); `docs/spec/` fica fora, como a regra determina. — motivo: é distribuído e instalado por humanos; um pacote que quebra a própria regra perde autoridade.
- D23: O bloco gerenciado de `AGENTS.md` contém ponteiro, precedência, módulos instalados e o comando de verificação; é gerado, nunca editado à mão. — motivo: descoberta curta e sem deriva, com os módulos visíveis.

**Adiado**
- Formato do lock e nomes de marcador — Rodada 3.
- Exit codes e contrato dos comandos — Rodada 3.

---

## Rodada 3 — Contrato dos comandos e do lock

**Data:** 2026-11-28

**Perguntas**
19. Q: Qual o formato do lock?
    A: Linhas com cabeçalho `chave=valor` e `<sha256>  <caminho>` por arquivo; sem JSON.
20. Q: Contrato de saída dos comandos?
    A: `0` ok, `1` divergência, `2` uso, `3` conflito, `4` ambiente inválido, `5` integridade/rede.
21. Q: O que fazer com `AGENTS.md`/`CLAUDE.md`/`.cursorrules` já existentes?
    A: Bloco entre marcadores; preservar todo o conteúdo externo; criar o arquivo se não existir.
22. Q: Nome do branch e mensagem do commit de promoção?
    A: `docs/promote-<repo>-<AAAAMMDD-HHMMSS>` e `docs: promote changes from <repo>`, com `--branch`.
23. Q: O que `promote` inclui?
    A: Todos os arquivos gerenciados modificados em um commit; arquivos novos só com `--include-new`.
24. Q: "Ignorar" é comando ou flag?
    A: Flag `--ignore <caminho>` em `check`, `status` e `diff`, sem gravar estado.
25. Q: Onde fica a configuração?
    A: `~/.config/aii/config` (respeitando `XDG_CONFIG_HOME`), com `pack_path` e `roots`.

**Observação do usuário:** o CLI deve ser inteiramente em inglês — ajuda, mensagens, erros e saída. A conversa continua em pt-BR.

**Decisões**
- D24: Lock em `.ai-instructions.lock`, formato de linhas (`version`, `source`, `installed_at`, `module`, `<sha256>  <caminho>`). Substitui o nome `.lock.json` citado em D17. — motivo: `sh` lê sem `jq` e o arquivo é diff-friendly.
- D25: Exit codes estáveis: 0 ok, 1 divergência, 2 uso, 3 conflito, 4 ambiente, 5 integridade/rede. — motivo: quem chama distingue "tem divergência" de "quebrou".
- D26: Blocos gerenciados com marcadores em `AGENTS.md`, `CLAUDE.md` e `.cursorrules`, preservando todo o conteúdo fora deles. — motivo: idempotência sem destruir instruções locais do consumidor.
- D27: Promoção em branch `docs/promote-<repo>-<AAAAMMDD-HHMMSS>` e commit `docs: promote changes from <repo>`, com `--branch` para sobrescrever. — motivo: segue as convenções do pacote e evita colisão.
- D28: `promote` inclui todos os arquivos gerenciados modificados em um único commit; arquivos novos exigem `--include-new`. — motivo: revisão atômica e nada não gerenciado vira padrão.
- D29: A supressão de divergência é a flag `--ignore <caminho>`, não um comando. — motivo: a decisão vale uma execução (D15); flag não sugere persistência.
- D30: Configuração em `~/.config/aii/config` (ou `XDG_CONFIG_HOME`) com `pack_path` e uma linha `roots=` por raiz. — motivo: um único arquivo para os comandos globais.
- D31: O CLI é inteiramente em inglês: ajuda, mensagens, erros e saída. — motivo: decisão do usuário e consistência com a documentação do pacote.

**Adiado**
- Ferramentas de teste e lint do CLI — Rodada 4.
- Escopo do CI, release e bootstrap — Rodada 4.

---

## Rodada 4 — Qualidade, operação e release

**Data:** 2026-11-28

**Perguntas**
26. Q: Como o CLI é testado e verificado?
    A: `bats-core` (dev-only), `shellcheck` e `shfmt --diff`, com `make test` e `make lint` como entradas únicas.
27. Q: Quais workflows o pacote tem?
    A: `ci.yml` em PR/push na `main` (lint, testes, paridade `en`/`pt-BR`, links) e `release.yml` em tag `v*` (valida `VERSION` × tag e publica notas).
28. Q: Como uma versão é publicada?
    A: Commit `chore(release): vX.Y.Z` atualizando `VERSION` na `main`, tag anotada, validação e notas pelo workflow.
29. Q: Como o `aii` é instalado pela primeira vez?
    A: Clonar o pacote, symlink de `bin/aii` em `~/.local/bin` e `aii init --pack-path ... --roots ...`, documentado em `installation.md`.
30. Q: O que fazer se existir `.ai-instructions/` sem lock?
    A: Abortar com código 3; `--adopt` registra a versão alvo e marca os arquivos existentes como modificados.
31. Q: O pacote mantém `CHANGELOG.md`?
    A: Não; notas de release geradas dos commits convencionais.
32. Q: Qual a política de versionamento?
    A: SemVer; breaking = remover/renomear regra, mudar contrato de comando ou exit code; minor = nova regra, módulo ou comando; patch = correção de texto ou bug.

**Decisões**
- D32: Testes com `bats-core`, `shellcheck` e `shfmt --diff`; entradas únicas `make test` e `make lint`. — motivo: estrutura e TAP para testes de integração; dependências apenas de desenvolvimento.
- D33: Dois workflows: `ci.yml` (PR e push na `main`) e `release.yml` (tag `v*`). — motivo: validação e publicação têm gatilhos e permissões diferentes.
- D34: Release por commit `chore(release): vX.Y.Z` atualizando `VERSION`, seguido de tag anotada; o workflow valida e publica notas. — motivo: `VERSION` é a fonte de verdade e o CI não escreve no repositório.
- D35: Bootstrap por clone, symlink de `bin/aii` em `~/.local/bin` e `aii init`; sem `curl | sh`. — motivo: o clone local já é pré-requisito de `diff` e `promote`.
- D36: `.ai-instructions/` sem lock aborta com código 3; `--adopt` registra a versão alvo e marca os arquivos existentes como modificados. — motivo: nada é apagado sem aviso e a divergência fica explícita.
- D37: Sem `CHANGELOG.md`; notas de release a partir dos commits convencionais. — motivo: changelog público não é critério de sucesso e um arquivo manual deriva.
- D38: SemVer com breaking definido por contrato (regra removida/renomeada, comando ou exit code alterado). — motivo: o consumidor fixa versão e precisa saber se atualizar é seguro.

**Adiado**
- Host git/CI e escopo do módulo Java — fechamento.

---

## Rodada 5 — Fechamento

**Data:** 2026-11-28

**Perguntas**
33. Q: Qual é o host git e de CI?
    A: GitHub (Actions + Releases).
34. Q: Qual o escopo do módulo Java?
    A: Apenas três regras: groupId padrão `dev.georgejr`, Maven sempre e Java 21 como padrão.
35. Q: O CLI é copiado para cada repositório consumidor?
    A: Não; apenas o binário global em `~/.local/bin/aii`.

**Decisões**
- D39: GitHub é o host de git, CI e releases. — motivo: o documento de CI/CD e os workflows já assumem Actions e Releases.
- D40: O módulo Java contém exatamente três regras: groupId `dev.georgejr`, Maven como build tool única e Java 21 como versão padrão. — motivo: escopo explícito do usuário; módulo curto e acionável.
- D41: O CLI não é vendorizado; apenas o binário global. O consumidor recebe `README.md`, `core/` e os módulos declarados. — motivo: uma ferramenta, N cópias de dados; sem duplicar código.
- D42: A detecção de Java considera apenas `pom.xml`; arquivos Gradle não são gatilho de módulo. — motivo: consequência direta de "Maven sempre" (refina D20).

**Adiado**
- Nada.

---

## Encerramento das rodadas

Todas as decisões de escopo, contrato e operação estão fechadas. Falta apenas a aprovação explícita do `SPEC.md` pelo usuário.

## Questões em aberto (final)

Nenhuma. As 42 decisões (D1–D42) e os 21 critérios de aceitação (AC-1–AC-21) cobrem o escopo do MVP; o que não está neles é não-objetivo.

## Premissas (final)

- GitHub é o host de git, CI e releases; o repositório ainda não existe e será inicializado e publicado no primeiro push. — validar no bootstrap.
- Os quatro documentos atuais viram `core/*.md` com o conteúdo preservado e os links do README atualizados. — validar na implementação.
- `docs/for_peoples` do pacote terá `README`, `installation` e `usage` espelhados em `en` e `pt-BR`. — validar no AC-18.
- O CLI roda na mesma máquina Linux dos consumidores, com `git`, `sha256sum` e `diff` disponíveis. — validar no AC-20.
- O clone local do pacote fica em um caminho estável escolhido pelo usuário, registrado em `~/.config/aii/config`. — validar no AC-16.

## Aprovação

**Data:** 2026-11-28

O usuário aprovou o `SPEC.md` sem ajustes. Status alterado para `aprovado`; kickoff encerrado. A execução começa em `lead`/`build`, a partir de `docs/spec/SPEC.md`.

## Emenda pós-aprovação — 2026-11-28

**Contexto:** ao iniciar a documentação, apareceu o conflito entre D22 (README humano com switcher e links para `docs/for_peoples`) e D41 (README instalado no consumidor). No consumidor, o link do switcher não existe.

**Decisão**
- D43: O índice gerenciado passa a ser `core/README.md`; o bloco aponta para `.ai-instructions/core/README.md`. O `README.md` da raiz é humano, com switcher e links para `docs/for_peoples`. Refina D23 e D41. — motivo: mantém todo link relativo resolvendo e o consumidor enxuto. Alternativas descartadas: instalar `docs/for_peoples` no consumidor (infla o conjunto) e aceitar o link quebrado.

**Impacto:** `bin/aii` (conjunto gerenciado e bloco), novo `core/README.md`, dois testes ajustados e AC-1 atualizado. Suíte 40/40 verde e `make lint` limpo.

## Emenda pós-aprovação — 2026-11-29

**Contexto:** `v1.0.0` foi criada e publicada como tag leve (`git cat-file -t v1.0.0` → `commit`), antes de a D34 ser aplicada. O `aii` não depende do tipo da tag — `git show <tag>:<path>`, `git rev-parse refs/tags/<tag>` e `git tag --list --sort=-v:refname` funcionam igual — e o `release.yml` dispara em qualquer tag `v*`. As duas diferenças que importam são operacionais: `git push --follow-tags` não envia tags leves, e `git describe --abbrev=0` falha quando só existem tags leves.

**Decisão**
- D44: `v1.0.0` permanece leve como exceção registrada; a partir de `v1.1.0`, toda tag de release é anotada com `git tag -a vX.Y.Z -m "chore(release): vX.Y.Z"` e publicada com `git push origin vX.Y.Z`, nunca com `--follow-tags`. Refina D34. — motivo: reescrever uma tag já publicada exige `push --force` e cria divergência em quem já fez fetch, sem ganho funcional; anotar a partir da próxima elimina as duas armadilhas e preserva autor, data e mensagem da release.

**Impacto:** nenhum código. Apenas `docs/spec/Kickoff.md`. `v1.0.0` continua instalável por `aii install <repo> --version v1.0.0`.

---

# Ciclo v2 — Novas regras de projeto

**Iniciado:** 2026-11-30
**Status:** em andamento
**Pedido:** definir um conjunto de regras que todo projeto consumidor deve seguir: `/docs` com `/design` e `/human_guide` (substituindo `for_peoples`), `docs/design/DESIGN.md` obrigatório com links do Figma e decisões, padrões de projeto (early return, SOLID com DI/DIP obrigatórios e exceções negociadas, tipos complexos em vez de primitivos), AGPL-3 como licença padrão, proibição explícita de alterar testes sem confirmação do programador, orientação sobre `.env` e confirmação explícita de mudanças de contrato.

## Estado observado (fatos verificados no repositório)

- **Conjunto gerenciado:** `tag_managed_files` inclui `core/[^/]+\.md` (plano, sem subpastas) e `languages/<lang>/INSTRUCTIONS.md` dos módulos declarados. `validate_lock_path` aceita exatamente esses dois formatos. Consequência: **novos documentos em `core/*.md` não exigem mudança no CLI** — entram no install/update/check automaticamente. `core/<subpasta>/` e `core/LICENSE` (sem `.md`) não são instalados.
- **Núcleo atual:** `core/README.md` (índice) + `commits-and-branches.md`, `written-tests.md`, `ci-cd.md`, `documentation.md`. A SPEC §9 exige que o núcleo continue "curto e acionável"; passar de 5 para ~9 documentos é uma decisão explícita.
- **`for_peoples` está espalhado:** `core/documentation.md` (16 ocorrências), `core/README.md` (índice), `README.md` (switcher e seção Documentation), `tests/docs-check.sh` (caminho fixo `$root/docs/for_peoples` e paridade `en`/`pt-BR`) e `tests/docs.bats` (fixtures com o caminho). Renomear a pasta **obriga a alterar testes existentes** — o que, pela nova regra pedida, exige confirmação explícita do programador.
- **Licença:** o pacote não tem `LICENSE`; `VERSION` = `1.0.0`; `v1.0.0` é tag leve (D44).
- **Contratos já normatizados:** `core/commits-and-branches.md` define `!` e o rodapé `BREAKING CHANGE`; a SPEC fixa SemVer com *breaking* = regra removida/renomeada ou contrato de comando/exit code alterado (D38); `core/commits-and-branches.md` já proíbe commitar `.env` mas não explica como lidar com ele.
- **Testes:** `core/written-tests.md` protege apenas "legacy tests", com processo de exceção; nova regra pedida é mais ampla ("independente do tipo").
- **`docs/` do pacote:** contém `for_peoples/{en,pt-BR}` e `spec/`. O `docs-check.sh` não verifica `docs/design`.
- **Precedência vigente:** instrução explícita do usuário > documentos de `core/` > convenções do repositório > boas práticas gerais.

## Limite deste ciclo

Esta rodada produz especificação e log de decisões. Nenhum arquivo fora de `docs/spec/` é alterado aqui; a implementação (novos `core/*.md`, renomeação de `docs/for_peoples`, `LICENSE`, README, `tests/docs-check.sh`, `tests/docs.bats`, `VERSION` e tag) é executada por `lead`/`build` a partir da SPEC aprovada.

---

## Rodada 1 — Estrutura de `docs/` e `DESIGN.md`

**Data:** 2026-11-30

**Perguntas**
1. Q: O que todo projeto é obrigado a ter em `docs/`?
   A: `docs/design/DESIGN.md` e `docs/human_guide/{en,pt-BR}/` obrigatórios; `docs/spec/` só quando houve kickoff; nenhuma outra subpasta sem pedir.
2. Q: Até onde vai a renomeação de `for_peoples`?
   A: Regra, pacote e migração manual sob demanda; sem script de migração e sem alias.
3. Q: `DESIGN.md` registra só design visual ou também design de software?
   A: Os dois: links do Figma, decisões visuais e desvios de SOLID/DI com justificativa.
4. Q: Idioma e paridade do `DESIGN.md`?
   A: Arquivo único em inglês, fora da paridade `en`/`pt-BR`.
5. Q: Verificação mecânica de `docs/design/DESIGN.md` e `LICENSE`?
   A: Só instrução; nenhuma mudança no CLI neste ciclo.

**Decisões**
- D45: `docs/` é o único lar da documentação de projeto e contém `design/DESIGN.md` e `human_guide/{en,pt-BR}/` como obrigatórios; `spec/` existe apenas após um kickoff; qualquer outra subpasta exige pedido explícito. — motivo: layout previsível para humanos e agentes sem obrigar projeto pequeno a fabricar spec.
- D46: `docs/for_peoples` é renomeado para `docs/human_guide` em todos os lugares: a regra em `core/documentation.md`, o índice de `core/README.md`, o switcher e a seção Documentation do `README.md` do pacote, `tests/docs-check.sh` e `tests/docs.bats`. Sem alias e sem script de migração; os demais repositórios migram quando forem tocados. — motivo: um único nome canônico evita deriva; o nome novo descreve melhor o destino do conteúdo. Efeito colateral aceito: a renomeação altera testes existentes, autorizada por esta spec (ver D56).
- D47: `docs/design/DESIGN.md` é o log de design do projeto: primeiro a seção de links do Figma, depois as decisões. Cada link informado pelo usuário é registrado no mesmo change, com nome, URL e escopo; links são append-only e nunca removidos sem confirmação explícita. Sem links, a seção declara "none" em vez de ser omitida. Cada decisão tem data, contexto, decisão, justificativa, alternativas descartadas e status (ativa/substituída). Inclui decisões visuais e de design de software, inclusive desvios de SOLID/DI. — motivo: um único registro durável para tudo que é "design", e o Figma deixa de existir apenas no chat.
- D48: `DESIGN.md` é um arquivo único em inglês e fica fora da paridade `en`/`pt-BR`, como `docs/spec`. — motivo: decisão técnica muda com frequência; duas cópias divergem e a paridade já protege o conteúdo para humanos em `human_guide`.
- D49: Nenhuma verificação mecânica nova neste ciclo: sem comando novo e sem mudança de semântica do `check`. A conformidade de `docs/design` e `LICENSE` é verificada pelo agente antes de encerrar a tarefa e, opcionalmente, pelo CI do próprio projeto. — motivo: o CLI não consegue validar conteúdo de decisão nem link do Figma; um comando que só confere existência de arquivo adiciona contrato e testes com pouco ganho.

**Adiado**
- Template exato do `DESIGN.md` e as regras de `human_guide` reescritas — consolidação na SPEC.
- Verificação mecânica (`aii doctor`) — reavaliar se a conformidade derivar na prática.

---

## Rodada 2 — Padrões de projeto

**Data:** 2026-11-30

**Perguntas**
6. Q: Onde vivem as regras de padrão de projeto?
   A: Princípios em `core/design.md`; contrato concreto de tipo complexo no módulo Java.
7. Q: Que contrato a interface de tipo complexo obriga?
   A: Imutável com fábrica que valida; sem setter público.
8. Q: Como a interface se chama?
   A: `ComplexType<T>`.
9. Q: Early return é regra verificável?
   A: Sim: guard clauses, sem `else` após saída, no máximo 2 níveis de aninhamento.
10. Q: Como um desvio de SOLID é negociado e registrado?
    A: Parar antes de codar, apresentar conflito/opções/trade-off, seguir só com sim explícito e registrar em `DESIGN.md`.
11. Q: O que "inversão e injeção de dependências obrigatórias" significa?
    A: Inversão = módulo de alto nível depende de interface, não de módulo de baixo nível. Injeção = dependência recebida por construtor.

**Decisões**
- D50: `core/design.md` (novo) concentra early return, SOLID, DI/DIP e ausência de obsessão por primitivos; o contrato concreto de tipo complexo, com interface e exemplo `Email`, vive em `languages/java/INSTRUCTIONS.md`. — motivo: princípio é agnóstico de stack; interface, getter e setter são idioma Java e não devem ser impostos a TypeScript ou Go.
- D51: A interface `ComplexType<T>` obriga `value()`, `withValue(T)` (devolve nova instância), `validate()`, `isValid()` e `toString()`; a construção passa por construtor ou fábrica que valida e recusa valor inválido; não existe setter público; `equals`/`hashCode` derivam do valor. Toda implementação tem testes de valor válido, valor inválido e rejeição na construção. — motivo: só a construção validada mais a imutabilidade garantem "válido e seguro"; setter mutável permite objeto parcial e quebra uso como chave de coleção. Desvio consciente do `set` citado no pedido original.
- D52: O nome da interface é `ComplexType<T>`, com `T` sendo o tipo do valor encapsulado. — motivo: descreve o problema (tipo composto no lugar de primitivo) e é reconhecível na regra; `ValueObject` fica como termo equivalente em DDD na documentação.
- D53: Early return é regra verificável: guard clause para caso inválido, proibido `else` depois de `return`/`throw`/`continue`, no máximo dois níveis de aninhamento; acima disso, extrair função. — motivo: legível, auditável em review e independente de linguagem.
- D54: Desvio de SOLID exige parada antes do código: o agente apresenta o conflito, as opções e o trade-off, espera "sim" explícito, e registra a decisão datada em `docs/design/DESIGN.md` (contexto, decisão, justificativa, alternativas) mais o porquê no corpo do commit. — motivo: SOLID não é regra máxima; sem registro, a exceção se perde e o próximo agente a desfaz.
- D55: Inversão de dependência significa que módulo de alto nível depende de interface, nunca de módulo de baixo nível concreto; injeção significa que a dependência é recebida por construtor. Consequências diretas: domínio não instancia infraestrutura, composição acontece na borda e service locator/singleton estático são proibidos. — motivo: definição dada pelo usuário; as consequências são o que torna a regra testável sem rede ou banco.

**Adiado**
- Fronteira de aplicação de `ComplexType` (domínio vs DTO/borda) — Rodada 3.
- Exemplo completo de `Email` e regra de nomenclatura de getters — consolidação.

---

## Rodada 3 — Governança: testes, contratos e `.env`

**Data:** 2026-11-30

**Perguntas**
12. Q: O que conta como mudança de teste que exige confirmação?
    A: Qualquer edição em teste existente; criar teste novo não exige.
13. Q: O que é uma mudança de contrato?
    A: Lista explícita: API HTTP, CLI, API pública de biblioteca, formato de arquivo próprio, schema/migração, eventos, chaves de config/env.
14. Q: Como a mudança de contrato é confirmada e registrada?
    A: Diff do contrato, impacto e plano de migração; sim explícito; registro na SPEC do ciclo e no commit com `!`/`BREAKING CHANGE`.
15. Q: Onde o pacote ensina a lidar com `.env`?
    A: Documento próprio, novo `core/environment.md`.
16. Q: Até onde vale o `ComplexType`?
    A: Obrigatório no domínio e nas assinaturas públicas do domínio; primitivo permitido na borda, convertido na entrada.

**Decisões**
- D56: Qualquer edição em um teste existente exige confirmação explícita do programador **antes** da edição, independentemente do tipo de teste: asserção, nome, estrutura, fixture, snapshot, `skip`/`only` ou remoção. Criar teste novo não exige confirmação. O commit `test:` registra no corpo o motivo da mudança e a aprovação (quem e quando). Alterar configuração de teste que mude a execução ou o limite de cobertura conta como mudança de teste. Uma única confirmação pode cobrir uma mudança de contrato e as edições de teste nomeadas. — motivo: é a leitura literal do pedido e fecha o caminho de "afrouxar o teste até passar". `core/written-tests.md` deixa de falar só em testes legados e passa a referenciar esta regra.
- D57: Contrato compreende, de forma fechada: API HTTP (rota, payload, status), CLI (comando, flag, saída, exit code), API pública de biblioteca (símbolos exportados e assinaturas), formato de arquivo próprio (lock, config, `DESIGN.md`), schema de banco e migrações, eventos/mensagens, e chaves de configuração e variáveis de ambiente. — motivo: lista curta e verificável; "tudo que é observável" seria impossível de delimitar.
- D58: Mudança de contrato exige: apresentação do diff de contrato, impacto e plano de migração; "sim" explícito do usuário; registro na SPEC do ciclo e no commit com `!` e rodapé `BREAKING CHANGE`; em projeto publicado, bump SemVer e nota de migração no `human_guide`. — motivo: o consumidor precisa de um registro que sobreviva à conversa, e o bump deixa de ser lembrado por acaso.
- D59: Novo `core/environment.md`: `.env` é local e ignorado pelo git; `.env.example` é versionado, sem valores reais e mantido em sincronia com as chaves usadas; `.gitignore` cobre `.env*` exceto `.env.example`; o agente nunca imprime valores; segredo exposto exige rotação; CI usa secrets do provedor; documenta ordem de carregamento e exemplos por stack. — motivo: o pacote já proíbe commitar `.env` mas não diz como trabalhar com ele; sem exemplo, cada projeto inventa um fluxo.
- D60: `ComplexType<T>` é obrigatório no domínio e nas assinaturas públicas do domínio; primitivo é permitido na borda (JSON, SQL, HTTP, env, formulário) desde que convertido uma única vez na entrada. — motivo: mantém a regra onde ela protege invariante, sem transformar DTO de borda em cerimônia.

**Adiado**
- Licença, dogfooding do pacote e versão — Rodada 4.

---

## Rodada 4 — Licença, dogfooding e versão

**Data:** 2026-11-30

**Perguntas**
17. Q: Qual variante da AGPL v3 vira o padrão?
    A: `AGPL-3.0-or-later`.
18. Q: O que a regra de licença exige em cada projeto?
    A: `LICENSE` na raiz, seção License no README e no `human_guide`, metadata por stack; sem cabeçalho por arquivo.
19. Q: Quem é o titular do copyright?
    A: George da Silva de Oliveira Júnior.
20. Q: Como o texto da AGPL chega a cada projeto?
    A: Template versionado em `core/LICENSE.md`, copiado para `LICENSE` na raiz.
21. Q: O pacote adota AGPL e `DESIGN.md` para si?
    A: Não. Nada no pacote.
22. Q: Qual versão esta mudança gera?
    A: `v2.0.0`.

**Decisões**
- D61: A licença padrão é `AGPL-3.0-or-later`. O "or later" é expresso pelo aviso no README e pelo identificador SPDX no metadata, não pelo texto (o texto é o mesmo da `-only`). Não há cabeçalho SPDX por arquivo. — motivo: é a recomendação da FSF, evita relicenciar no futuro e elimina churn em todo diff de código.
- D62: A linha de copyright é `Copyright (C) 2026 George da Silva de Oliveira Júnior` em todos os projetos; o ano é o da primeira publicação e não é atualizado mecanicamente. — motivo: um titular único, registrado uma vez, sem decisão repetida a cada projeto.
- D63: `core/LICENSE.md` é o texto canônico da AGPL v3 com a linha de copyright; o agente copia o arquivo para `LICENSE` na raiz sem editar o conteúdo. O arquivo entra no conjunto gerenciado como template, sem mudança no CLI. — motivo: entrega determinística e offline, sem variação silenciosa do texto legal entre projetos. Alternativa descartada: o agente redigir o texto (risco de cópia divergente).
- D64: Exceção E1 — o pacote é isento de `LICENSE` e de `docs/design/DESIGN.md`; mantém `docs/human_guide` e `docs/spec`. A isenção termina se o pacote for publicado ou distribuído como produto. — motivo: decisão do usuário; o pacote é ferramenta privada e um texto legal copiado para dentro de si mesmo não tem efeito prático. A isenção é registrada em `core/README.md` para não ser sinalizada como violação.
- D65: A release é `v2.0.0`, com tag anotada conforme D44. — motivo: renomear a regra de layout e tornar `DESIGN.md` e licença obrigatórios quebra o que já vale em consumidores, o que a D38 classifica como major.

**Adiado**
- Nenhum item da rodada.

---

## Rodada 5 — Layout do núcleo

**Data:** 2026-11-30

**Perguntas**
23. Q: Como o núcleo se organiza depois destas regras?
    A: Quatro documentos novos (`design.md`, `environment.md`, `licensing.md`, `change-control.md`) mais `LICENSE.md` como template; `written-tests.md` e `commits-and-branches.md` apontam para o documento dono, sem repetir a regra.
24. Q: Como o índice apresenta o template?
    A: `core/README.md` ganha uma seção TEMPLATES separada de DOCUMENTS.

**Decisões**
- D66: O núcleo passa de cinco para nove documentos e um template: `design.md` (early return, SOLID, DI/DIP, `ComplexType`), `environment.md` (`.env` e segredos), `licensing.md` (AGPL), `change-control.md` (testes e contratos) e `LICENSE.md`. Cada regra tem um único dono; `written-tests.md` e `commits-and-branches.md` apenas referenciam o dono. — motivo: um dono por regra evita contradição entre documentos e permite atualizar uma regra sem caçar cópias; quatro documentos temáticos são mais baratos de carregar do que um documento genérico.
- D67: `core/README.md` lista os documentos em DOCUMENTS e o texto legal em TEMPLATES, com a instrução de copiar para `LICENSE` na raiz. — motivo: separa regra de artefato; o agente sabe o que interpretar e o que copiar.

**Adiado**
- Nenhum item.

---

## Encerramento das rodadas (v2)

Todas as decisões de escopo, layout e operação estão fechadas (D45–D67). O que resta é a aprovação explícita do `SPEC.md` revisado.

## Premissas do ciclo v2

- O texto oficial da AGPL v3 é copiado literalmente no template; a linha de copyright é a única adição. — validar no build.
- `docs-check.sh` continua verificando paridade e links; agora sobre `docs/human_guide`, ignorando o template legal. — validar no AC-25.
- Os repositórios consumidores migram `docs/for_peoples` no próximo toque, sem script. — validar em um repositório real.
- Nenhum projeto consumidor usa hoje outra licença que precise ser substituída. — validar com `aii status`.

## Aprovação (v2)

**Data:** 2026-11-30

O usuário aprovou o `SPEC.md` sem ajustes ("Aprovar como está"). Status marcado como aprovado; kickoff do ciclo v2 encerrado. A execução começa em `lead`/`build`, a partir de `docs/spec/SPEC.md`.

**Autorização de testes registrada:** a aprovação desta spec autoriza as edições em testes existentes exigidas por D46, nomeadamente `tests/docs.bats` (fixtures de `docs/for_peoples` → `docs/human_guide`) e a constante de caminho em `tests/docs-check.sh`. O commit resultante deve registrar no corpo: `Approved-by: George da Silva de Oliveira Júnior, 2026-11-30`, conforme D56.

## Fronteira de execução (para o build)

- Novos arquivos: `core/design.md`, `core/environment.md`, `core/licensing.md`, `core/change-control.md`, `core/LICENSE.md`.
- Reescritos: `core/documentation.md`, `core/README.md`.
- Ajustados por referência: `core/written-tests.md`, `core/commits-and-branches.md`, `languages/java/INSTRUCTIONS.md`.
- Renomeação: `docs/for_peoples` → `docs/human_guide`, com `README.md` do pacote, `tests/docs-check.sh` e `tests/docs.bats`.
- Release: `VERSION` 2.0.0 e tag anotada `v2.0.0`.
- Proibido: alterar `bin/aii`, criar `LICENSE` ou `docs/design` no pacote (E1), criar alias para `for_peoples`.

## Emenda pós-aprovação — 2026-11-30 (teste do módulo Java)

**Contexto:** a suíte falhou em `tests/java.bats` porque o teste "contains exactly three rules" conta linhas `^- ` e o módulo passou a ter os bullets do contrato `ComplexType` (AC-27). O teste codificava uma premissa que a própria SPEC tornou falsa. Havia também contradição entre AC-21 ("apenas três regras") e AC-27 ("adiciona `ComplexType`").

**Decisão**
- D68: `tests/java.bats` deixa de contar linhas e passa a verificar presença: as três regras de stack no primeiro teste e o contrato `ComplexType`/`Email` no segundo. AC-21 passa a dizer "mantém as três regras de stack". — motivo: o teste deve proteger o contrato, não o tamanho do arquivo; a contagem quebrava a cada regra nova sem verificar nada.

**Autorização:** o usuário aprovou explicitamente a alteração de `tests/java.bats` nesta data ("Atualizar o teste"). O commit deve registrar `Approved-by: George da Silva de Oliveira Júnior, 2026-11-30`.

**Impacto:** um teste substituído em `tests/java.bats` e uma linha do AC-21. Nenhum código de produção.

---

# Ciclo v3 — Replay local da pipeline com `act`

**Iniciado:** 2026-12-06
**Status:** concluído
**Pedido:** dar mais um passo no CI/CD. Hoje, mudar `.github/workflows` só se prova com push ao GitHub; usar `act` para reproduzir a pipeline localmente, tomando o Fit.me como referência, onde o resultado foi satisfatório.

## Estado observado (fatos verificados no repositório)

- **Pipeline do pacote:** `.github/workflows/ci.yml` tem três jobs independentes — `Lint` (instala `shellcheck` por `apt` e `shfmt` 3.14.1 por `curl` com sha256, roda `make lint`), `Test` (instala `bats` por `apt`, roda `make test`) e `Docs` (roda `make docs`). Sem artefatos, sem cache, sem `services:` e sem segredos.
- **Release:** `release.yml` dispara em tag `v*`, valida a tag contra `VERSION` e publica com `gh release create` e `GITHUB_TOKEN` (job com `contents: write`).
- **Makefile:** alvos `test`, `lint`, `docs`, `check-version`. O lint cobre `bin/aii tests/helpers.bash tests/*.sh`; um `scripts/ci-local.sh` novo não seria coberto sem ajuste.
- **Núcleo:** nove documentos e um template. `core/ci-cd.md` já exige que a pipeline seja reproduzível localmente, mas não menciona `act` nem replay do workflow; a Definition of Done não pede replay.
- **Conjunto gerenciado:** `core/*.md` planos e `languages/<lang>/INSTRUCTIONS.md`; script não é distribuído. Instalar um script gerenciado exigiria mudar `tag_managed_files` e `validate_lock_path` em `bin/aii` — contrato do CLI.
- **Docs:** `docs/human_guide/{en,pt-BR}` com paridade verificada por `tests/docs-check.sh`; `core/documentation.md` fixa `docs/` em `design/`, `human_guide/` e `spec/` — não há lugar para um `docs/ci.md` avulso.
- **Referência Fit.me:** `scripts/ci-local.sh` + `make ci-local`, `act -j Verify`, `catthehacker/ubuntu:act-latest` (2,32 GB), `--artifact-server-path`, volume nomeado do Gradle, `--pull=false`, `--container-options-policy allow`, limpeza de container/volumes no `trap`, `release.yml` fora do replay e procedimento em `docs/ci.md`. Evidência: act 0.2.99, Docker 29.10.1, execução verde em 4m15. O `core/ci-cd.md` instalado no Fit.me é idêntico ao do pacote: a prática ficou no projeto, não na regra.

## Limite deste ciclo

Este ciclo escreve apenas `docs/spec/SPEC.md` e `docs/spec/Kickoff.md`. Script, Makefile, testes, workflows, `core/ci-cd.md`, páginas do human guide e `VERSION` são implementados por `lead`/`build` a partir da spec aprovada.

---

## Rodada 1 — Escopo e contrato do passo

**Data:** 2026-12-06

**Perguntas**
1. Q: Escopo: só o pacote, pacote + regra no núcleo, ou pacote + regra + script distribuído?
   A: Pacote + regra. Aceita a recomendação. O script varia por stack e distribuí-lo exigiria mudar o CLI e o lock.
2. Q: Força da regra: obrigatória quando Docker e `act` existirem, recomendada, ou obrigatória sempre?
   A: Obrigatória quando disponíveis, com relato da impossibilidade. Aceita.
3. Q: Quais workflows entram no replay?
   A: Só `ci.yml`, todos os jobs. `release.yml` publica e exige segredo; fica fora com motivo registrado. Aceita.
4. Q: O script é distribuído aos consumidores?
   A: Não. Só a regra e o padrão documentado; `scripts/ci-local.sh` do pacote é a referência. Aceita.
5. Q: Onde fica o procedimento?
   A: `docs/human_guide/{en,pt-BR}/ci.md`, com paridade e links nos READMEs. Sem `docs/ci.md` avulso. Aceita.
6. Q: Qual versão este ciclo gera?
   A: `v2.1.0`, minor, tag anotada e `VERSION` 2.1.0. Aceita.
7. Q: Onde fica a implementação de referência?
   A: `scripts/ci-local.sh` + `make ci-local`; o lint passa a cobrir `scripts/*.sh`. Aceita.
8. Q: O que conta como "verificado localmente"?
   A: `act` exit 0, todos os jobs do `ci.yml` verdes, mesmo arquivo, sem container/volume residual. `actionlint` segue opcional e fora do ciclo. Aceita.
9. Q: Quais são os não-objetivos?
   A: Podman/rootless, macOS/Windows, `act` no CI, `actionlint` no pipeline, mudança em `bin/aii`/conjunto gerenciado/lock, simulação de branch protection/cache/`services:`, distribuição do script. Aceita a lista inteira.
10. Q: Como medir sucesso?
    A: Change de workflow validado sem push, um comando, tempo medido e registrado na doc, sem orçamento rígido. Aceita.

**Decisões**
- D69: O ciclo entrega duas coisas: a regra de replay local em `core/ci-cd.md` (todo consumidor herda) e uma implementação de referência no próprio pacote (`scripts/ci-local.sh` + `make ci-local`). Sem template gerenciado e sem mudança em `bin/aii`. — motivo: normatiza uma prática já comprovada no Fit.me; o script depende da stack (SDK, cache, artefatos) e copiá-lo igual gera deriva; instalar arquivo gerenciado novo é mudança de contrato do CLI.
- D70: A regra é obrigatória para todo change em `.github/workflows` quando Docker e `act` estiverem disponíveis; quando não estiverem, o agente nomeia o pré-requisito ausente e não afirma que o workflow foi verificado. Falha do replay nunca justifica enfraquecer o workflow. — motivo: mesma lógica do "rodar localmente o que adicionou à pipeline", sem transformar Docker em requisito universal nem abrir caminho para `|| true`.
- D71: O replay local cobre apenas `ci.yml` e todos os seus jobs. `release.yml` (e qualquer workflow que publique, assine ou exija segredo) fica fora, com o motivo registrado no projeto. — motivo: replay sem token não prova a publicação; fatiar o workflow para testar uma parte violaria a regra de que CI chama scripts e não reimplementações.
- D72: O script de replay não é distribuído. A regra e o padrão documentado no human guide são o que os consumidores recebem; `scripts/ci-local.sh` do pacote é a implementação de referência. — motivo: cada stack precisa de mounts, caches e artefatos diferentes; um script gerenciado engessa e vira mais um arquivo para manter.
- D73: O procedimento vive em `docs/human_guide/{en,pt-BR}/ci.md`, com switcher, paridade `en`/`pt-BR` e links a partir do `README.md` raiz e dos dois READMEs do guia. Não há `docs/ci.md` avulso. — motivo: o guia é o lugar onde o humano aprende a cumprir a regra; a paridade já é verificada por `make docs` e o layout de `docs/` continua o da regra vigente.
- D74: A release é `v2.1.0` (minor), com tag anotada (D44) e `VERSION` = 2.1.0. — motivo: regra nova é minor pela D38; nada é removido nem renomeado, então consumidores atualizam sem migração.
- D75: A implementação de referência é `scripts/ci-local.sh` chamado por `make ci-local`; o alvo `lint` do `Makefile` passa a cobrir `scripts/*.sh`. — motivo: script permite pré-checagem, `trap` e mensagens claras, e continua coberto por `shellcheck`/`shfmt`; inline no Makefile escaparia do lint.
- D76: "Verificado localmente" significa: `act` terminou com exit 0, todos os jobs do `ci.yml` verdes, no workflow do repositório (não em cópia), sem container nem volume `act-CI-*` residual. `actionlint` continua recomendado quando disponível, como validação estática complementar, e não entra no pipeline neste ciclo. — motivo: exit 0 sozinho não distingue job pulado de job verde; e `actionlint` é outra ferramenta, com outro ciclo de vida.
- D77: Não-objetivos: Podman/rootless; macOS e Windows; rodar `act` dentro do CI; `actionlint` no pipeline; alterar `bin/aii`, o conjunto gerenciado ou o formato do lock; simular branch protection, required checks, cache do GitHub ou `services:`; distribuir o script de replay. — motivo: todos são portas adjacentes que diluem o ciclo; o GitHub continua sendo o gate autoritativo.
- D78: O sucesso é medido por validar um change de workflow sem push, com um comando, registrando o tempo medido (primeira execução e execução quente) na documentação, sem orçamento rígido. — motivo: o custo que importa é o push, não o relógio; prazo duro falharia em máquina lenta e viraria pressão para mascarar.

**Adiado**
- Imagem, flags exatas, pré-checagem, limpeza, testes de stub e redação final da regra — Rodada 2.
- Piso de versão do `act` e pin da imagem por digest — questões em aberto na SPEC.
- Replay do `release.yml` — não-objetivo; reavaliar se um projeto com release assinado precisar.

---

## Rodada 2 — Implementação de referência

**Data:** 2026-12-07

**Perguntas**
11. Q: Qual imagem do runner?
    A: `catthehacker/ubuntu:act-latest`, sobrescrevível por `ACT_IMAGE`. Aceita.
12. Q: Quais flags o script passa ao `act`?
    A: `push -W .github/workflows/ci.yml -P ubuntu-latest=<imagem> --pull=false --container-architecture linux/amd64`; sem `-j`, artifact server, volumes ou `--container-options`. Aceita.
13. Q: Piso de versão do `act`?
    A: Não há; a doc registra a versão testada e a mensagem nomeia o pré-requisito. Aceita.
14. Q: Como limpar?
    A: `trap` em EXIT/INT/TERM remove containers e volumes `act-CI-*`, preserva `act-toolcache`. Aceita.
15. Q: Como testar sem Docker?
    A: `tests/ci-local.bats` novo, autocontido, com stubs de `act` e `docker`. Aceita.
16. Q: O lint cobre o script novo?
    A: Sim, `scripts/*.sh` entra em `shellcheck` e `shfmt`. Aceita.
17. Q: Qual o conteúdo da página `ci.md`?
    A: Estrutura do Fit.me adaptada, em `en` e `pt-BR`, com switcher e três links. Aceita.
18. Q: Onde entra a regra e como ela aparece na DoD?
    A: Seção `LOCAL REPLAY (ACT)` entre EFFICIENCY e AGENT RULES; referência no primeiro princípio geral; um item na DoD e um em WHAT NOT TO DO. Aceita.
19. Q: Exit codes e mensagens do script?
    A: Pré-requisito ausente sai 1 com `ci-local: ...`; execução do `act` propaga o código; a tabela da D25 continua só do `aii`. Aceita.
20. Q: `make ci-local` aceita argumentos?
    A: Não: todos os jobs, sem subset e sem timeout próprio; só `ACT_IMAGE` muda o comportamento. Aceita.

**Decisões**
- D79: A imagem padrão é `catthehacker/ubuntu:act-latest`, sobrescrevível por `ACT_IMAGE`. — motivo: é a imagem já validada no Fit.me, com `sudo`, `curl` e `git`; uma imagem mínima exigiria reconstruir o runner dentro do script, e a tag flutuante fica documentada com pin por digest em aberto.
- D80: O script executa `act push -W .github/workflows/ci.yml -P ubuntu-latest=<imagem> --pull=false --container-architecture linux/amd64`, sem `-j`, sem artifact server, sem volumes e sem `--container-options`. — motivo: `-W` restringe ao `ci.yml` e mantém o `release.yml` fora; o workflow não tem artefato nem mount a reproduzir, então os recursos extras do Fit.me não têm o que fazer aqui.
- D81: A pré-checagem exige `act` no `PATH`, `docker info` respondendo e a imagem presente (pull só quando ausente); não há piso de versão do `act`, e a mensagem de erro nomeia o pré-requisito e como instalá-lo. — motivo: falhar antes de qualquer job é mais útil que falhar no meio; parse de versão criaria falso negativo em distro que empacota diferente.
- D82: Em `EXIT`, `INT` e `TERM`, o `trap` remove containers e volumes cujo nome começa com `act-CI-`, preservando `act-toolcache`. — motivo: falha não deve deixar container parado nem volume órfão; o cache de actions continua útil entre execuções.
- D83: `tests/ci-local.bats` é arquivo novo e autocontido, com `act` e `docker` falsos no `PATH`, cobrindo: `act` ausente, `docker info` falhando, pull condicional, argumentos passados, propagação do exit code e chamadas de limpeza. Sem Docker, sem rede e sem editar teste existente. — motivo: prova a montagem e o comportamento de falha sem baixar 2,4 GB nem gastar minutos; nenhum teste existente precisa mudar (D56).
- D84: O alvo `lint` passa a cobrir `scripts/*.sh` em `shellcheck` e `shfmt -d -i 2 -ci`. — motivo: script novo não pode entrar no repositório sem lint, e o CI já roda `make lint`.
- D85: `docs/human_guide/{en,pt-BR}/ci.md` segue a estrutura do `docs/ci.md` do Fit.me adaptada: gate autoritativo vs espelho, quick start, tabela de dependências, instalação (só Linux), o que o script faz, por que cada flag, storage e limpeza, diferenças do runner hospedado, release fora do replay e evidência com data e tempo medido. Switcher e link nos três READMEs. — motivo: é o formato que você aprovou na prática, e a paridade é verificada por `make docs`.
- D86: Em `core/ci-cd.md`, a regra vira a seção `## LOCAL REPLAY (ACT)` entre `EFFICIENCY AND RELIABILITY` e `AGENT RULES (NON-NEGOTIABLE)`; o primeiro bullet de `GENERAL PRINCIPLES` aponta para ela; a Definition of Done ganha "replay feito, ou pré-requisito ausente relatado" e WHAT NOT TO DO ganha "não afirmar workflow verificado sem replay quando era possível". — motivo: o princípio já existe solto; a seção dá o procedimento, e a DoD é o que o agente lê antes de encerrar a tarefa.
- D87: Pré-requisito ausente termina com exit 1 e mensagem começando em `ci-local:`; quando o `act` roda, o exit code dele é propagado sem tradução. A tabela 0–5 da D25 continua valendo apenas para o `aii`. — motivo: traduzir código do `act` esconderia a causa da falha; o script não é contrato do CLI.
- D88: `make ci-local` não aceita argumentos: sempre todos os jobs, sem filtro `-j`, sem subset e sem timeout próprio; a única variável que muda o comportamento é `ACT_IMAGE`. — motivo: menos caminhos de teste; o `timeout-minutes` do workflow já vale dentro do `act`.

**Adiado**
- Execução real do `make ci-local` e tempo medido — ficam para o build (AC-35 e AC-42).
- Pin por digest e piso de versão do `act` — questões em aberto na SPEC.

---

## Rodada 2b — Dialeto e menções

**Data:** 2026-12-07

**Perguntas**
21. Q: Qual dialeto para `scripts/ci-local.sh`: POSIX `sh` ou `bash`?
    A: POSIX `sh`, `#!/bin/sh` com `set -eu`, sem arrays e sem `pipefail`. Aceita.
22. Q: A descrição de `ci-cd.md` no índice do núcleo menciona replay local?
    A: Sim. Aceita.
23. Q: O README raiz lista Docker e `act` como dependências opcionais de desenvolvimento?
    A: Sim, restritas ao `make ci-local`. Aceita.

**Decisões**
- D89: `scripts/ci-local.sh` é POSIX `sh` (`#!/bin/sh`, `set -eu`), sem arrays e sem `pipefail`; o `bash` do Fit.me é referência de comportamento, não de dialeto. — motivo: mantém a stack anunciada no README e não adiciona runtime; o script não precisa de nada exclusivo de bash.
- D90: `core/README.md` descreve `ci-cd.md` incluindo o replay local com `act`. — motivo: o índice é o primeiro mapa do agente; uma seção nova fora da descrição fica invisível na prática.
- D91: O `README.md` raiz lista Docker e `act` como dependências opcionais de desenvolvimento, usadas só por `make ci-local`. — motivo: a seção Stack hoje lista apenas `bats`, `shellcheck` e `shfmt` e ficaria incompleta para quem for rodar o replay.

**Adiado**
- Nenhum item da rodada.

---

## Encerramento das rodadas (v3)

Todas as decisões de escopo, implementação e documentação estão fechadas (D69–D91). O que resta é a aprovação explícita do `SPEC.md` revisado.

## Premissas do ciclo v3

- `act` (0.2.99 no Fit.me) e o daemon Docker estão acessíveis nesta máquina. — validar com `act --version` e `docker info` no início do build.
- `act push -W ci.yml` não aplica `on.push.branches`; se aplicar, o fallback é `--defaultbranch main`. — validar na primeira execução real (AC-35).
- A imagem `catthehacker/ubuntu:act-latest` tem `sudo`, `curl`, `git` e define `$RUNNER_TEMP`; os passos `apt-get` e `curl` do workflow funcionam nela. — validar na primeira execução.
- O `shfmt` 3.14.1 e o sha256 do workflow continuam válidos. — validar na primeira execução (rede disponível).
- O `act` reaproveita actions no `act-toolcache`. — validar em duas execuções seguidas (AC-42).

## Aprovação (v3)

**Data:** 2026-12-07

O usuário aprovou o `SPEC.md` sem ajustes ("Recomendação para todos" em resposta à Rodada 3). Status marcado como aprovado; kickoff do ciclo v3 encerrado. A execução começa em `lead`/`build`, a partir de `docs/spec/SPEC.md`.

**Autorização de testes:** nenhum teste existente é editado neste ciclo; `tests/ci-local.bats` é arquivo novo. Se o build precisar alterar um teste existente, deve parar e pedir autorização (D56).

## Fronteira de execução (para o build)

- Novos: `scripts/ci-local.sh`, `tests/ci-local.bats`, `docs/human_guide/{en,pt-BR}/ci.md`.
- Alterados: `core/ci-cd.md` (seção `LOCAL REPLAY (ACT)`, primeiro princípio geral, Definition of Done, WHAT NOT TO DO), `core/README.md` (descrição de `ci-cd.md`), `Makefile` (alvo `ci-local` e lint), `README.md` (Stack e Documentation), `docs/human_guide/{en,pt-BR}/README.md` (link), `VERSION` (2.1.0).
- Evidência real: `make lint`, `make test`, `make docs` e `make ci-local` com os três jobs verdes; registrar versões e tempo medido em `ci.md` (AC-35, AC-42).
- Release: tag anotada `v2.1.0` conforme D44; `release.yml` verde.
- Proibido: alterar `bin/aii`, o conjunto gerenciado ou o lock; distribuir o script; rodar `act` no CI; editar teste existente sem autorização; pinar a imagem ou impor piso de versão do `act` neste ciclo.

## Execução (build)

**Data:** 2026-12-07

- Ambiente: Arch Linux, x86_64, act 0.2.99, Docker 29.10.1, bats 1.14.0, shellcheck 0.11.0, shfmt 3.14.1.
- `make lint`: verde, já cobrindo `scripts/*.sh`.
- `make test`: 59/59 verdes, incluindo os 8 testes novos de `tests/ci-local.bats`; nenhum teste existente editado.
- `make docs`: verde (paridade `en`/`pt-BR` e links relativos).
- `make ci-local`: exit 0 em 27 s na primeira execução e 28 s na segunda, com `Lint`, `Test` e `Docs` verdes nas duas; nenhum container ou volume `act-CI-*` residual; `act-toolcache` preservado. Imagem `catthehacker/ubuntu:act-latest` com 2,32 GB em disco.
- Premissas validadas: `act` e o daemon acessíveis; `act push` não exigiu `--defaultbranch`; os passos `apt-get`/`curl` rodaram na imagem; `shfmt` e o sha256 do workflow continuaram válidos.
- Premissa ajustada: o `act-toolcache` é reaproveitado, mas o tempo não cai de forma mensurável, porque o workflow instala as próprias ferramentas em cada execução. Registrado em `ci.md`.
- Observação: os logs trazem `sudo: unable to resolve host <hostname>` nos jobs `Lint` e `Test`, sem afetar o exit code.
- Pendente de pedido explícito do usuário: tag anotada `v2.1.0`, `release.yml` e instalação por versão (AC-43).

---

# Ciclo v4 — Modelo padrão do README raiz

**Iniciado:** 2026-12-07
**Status:** concluído
**Pedido:** hoje não há regra para o `README.md` principal (nem a versão `en`, nem a `pt-BR`). Definir um modelo padrão que todos os projetos que usam o `aii` devem seguir: título, badges do GitHub, tagline curta, preview, "Como instalar" orientado ao usuário final, "Contribuindo" com pré-requisitos e normas do projeto, e "Licença". Decidir se isso vira instrução ou um `README.md` instalado já adaptado por idioma. Manter a entrega na `v2.1.0`.

## Estado observado (fatos verificados no repositório)

- **Conjunto gerenciado:** `tag_managed_files` instala `core/[^/]+\.md` (plano) e `languages/<lang>/INSTRUCTIONS.md`; `validate_lock_path` aceita exatamente esses formatos. Um `core/*.md` novo entra no install/update/check **sem mudança no CLI**.
- **Precedente de template:** `core/LICENSE.md` já é um `core/*.md` gerenciado que não é instrução: o agente copia o conteúdo para `LICENSE` na raiz. `core/README.md` o lista em `TEMPLATES`. É o único arquivo isento do `docs-check`.
- **Verificação de docs:** `tests/docs-check.sh` percorre **todos** os `core/*.md` exceto `LICENSE.md` e resolve cada link relativo **a partir de `core/`**; blocos cercados e código inline são descartados, links `http(s)` são ignorados. Também verifica o `README.md` da raiz. Consequência: um template em `core/` com links como `docs/human_guide/en/README.md` ou `LICENSE` **quebraria `make docs`**, salvo edição do `docs-check.sh` (arquivo de teste, sujeito à D56).
- **Regra atual do README raiz** (`core/documentation.md`, seção `ROOT README`): um único `README.md`, em inglês; switcher na linha 1 e título na linha 3; conteúdo = nome, um parágrafo, stack, requisitos, comando de instalação, quickstart e seção Documentation; sem README localizado na raiz; apenas links relativos.
- **Licença** (`core/licensing.md`): a seção License tem frase fixa em inglês terminando em `See [LICENSE](LICENSE)`. É proibido criar `LICENSE.md`. O modelo proposto usa `{nome_da_licença}` e `LICENSE.md`, ambos em conflito.
- **Assets** (`core/documentation.md`): imagem compartilhada vive em `docs/human_guide/assets/`, uma vez, referenciada pelos dois idiomas. O modelo proposto usa `docs/human_guide/images/preview.png`.
- **Paridade:** `en/` e `pt-BR/` são espelhos; o `pt-BR/README.md` do guia reproduz o README raiz traduzido. Todo link do README raiz é checado por `make docs`.
- **Isenção E1:** o pacote não tem `LICENSE` nem `docs/design`; portanto o próprio README não pode exibir a seção License nem um badge de licença válido.
- **Testes:** `tests/docs.bats` (5 casos) exercita o `docs-check.sh` com fixtures; `tests/install.bats` verifica a existência de `core/README.md` e `core/documentation.md`, sem contagem exata de arquivos. Nenhum teste lê o conteúdo de `documentation.md`.
- **Versões:** tags existentes `v1.0.0` e `v2.0.0`; `VERSION` = 2.1.0 **sem tag**. A regra pode entrar na `v2.1.0` sem antecipar release nova, como pedido.

## Limite deste ciclo

Este ciclo escreve apenas `docs/spec/SPEC.md` e `docs/spec/Kickoff.md`. `core/documentation.md`, `core/README.md`, `README.md`, `docs/human_guide/{en,pt-BR}/README.md` e `VERSION` são implementados por `lead`/`build` a partir da spec aprovada.

---

## Rodada 1 — Mecanismo e estrutura do modelo

**Data:** 2026-12-07

**Perguntas**
1. Q: O modelo é instrução com esqueleto inline, arquivo template gerenciado (`core/README.template.md`) ou comando novo do `aii`?
   A: Esqueleto inline em `core/documentation.md`. Aceita.
2. Q: O documento dono é `core/documentation.md` ou um `core/readme.md` novo?
   A: `core/documentation.md`, na seção `ROOT README`. Aceita.
3. Q: Um esqueleto em inglês com tabela de títulos, ou dois esqueletos completos?
   A: Um em inglês + tabela de equivalência. Aceita.
4. Q: Aceita a lista consolidada de dez seções?
   A: Aceita, com uma mudança: `## Stack` vem **depois** de `## Installation`.
5. Q: `## Stack` é obrigatória?
   A: Sim. Aceita.
6. Q: `## Documentation` é obrigatória?
   A: Sim. Aceita.
7. Q: `Contributing` com 3 bullets + link, lista completa ou página nova?
   A: 3 bullets + link para `.ai-instructions/core/README.md`. Aceita.
8. Q: `Installation` curta + link ou tutorial completo no README?
   A: Curta + link para `installation.md`. Aceita.
9. Q: A seção `License` usa a frase fixa de `licensing.md` e o link `LICENSE`, sem `{nome_da_licença}` nem `LICENSE.md`?
   A: Sim. Aceita.
10. Q: Preview em `docs/human_guide/assets/preview.png`, opcional quando não há imagem?
    A: Sim. Aceita.
11. Q: Badges só quando existe remote público no GitHub?
    A: Sim. Aceita.
12. Q: Os cinco badges do modelo, com `style=for-the-badge`?
    A: Sim. Aceita.

**Decisões**
- D92: O modelo é uma instrução com esqueleto copiável dentro da seção `ROOT README` de `core/documentation.md`. Sem arquivo template gerenciado e sem comando novo. — motivo: `tests/docs-check.sh` resolve todo link relativo a partir de `core/`, então um template em `core/` com links `docs/...` e `LICENSE` quebraria `make docs`; corrigir isso exigiria editar arquivo de teste (D56). O esqueleto cercado não é checado, o precedente do `DESIGN.md` já é esse e o CLI continua intocado (D49, D69).
- D93: `core/documentation.md` continua sendo o único dono do README raiz; nenhum `core/readme.md` é criado. — motivo: um dono por regra (D66); a seção e a Definition of Done já existem ali.
- D94: O esqueleto é único, em inglês, acompanhado de uma tabela de equivalência de títulos para `pt-BR`. — motivo: a política de idioma fixa o inglês como fonte da estrutura e a paridade exige âncoras iguais; dois esqueletos completos duplicariam 40 linhas e derivariam.
- D95: A ordem canônica do README raiz é: switcher, `# <Projeto>`, badges, tagline em blockquote, preview, `## Installation`, `## Stack`, `## Contributing` (`### Prerequisites`, `### Project rules`), `## Documentation`, `## License`. — motivo: preserva o modelo do usuário, acrescenta o que as regras vigentes exigem e coloca `Stack` depois de `Installation` por decisão explícita do usuário.
- D96: `## Stack` é obrigatória, com um bullet curto por linguagem/runtime, build e serviços. — motivo: a regra atual e o README do pacote já a têm; removê-la perderia informação que a tagline não carrega.
- D97: `## Documentation` é obrigatória e lista o guia no idioma do próprio arquivo. — motivo: é o único caminho do README raiz até o `human_guide` e já é cobrada pela DoD e pelo `docs-check`.
- D98: `Contributing` tem `### Prerequisites` (toolchain de quem contribui) e `### Project rules` com três bullets — testes, documentação bilíngue e CI/CD — mais o link para `.ai-instructions/core/README.md`. Sem página nova `contributing.md`. — motivo: o README raiz é resumo; uma página nova criaria mais um arquivo obrigatório em paridade.
- D99: `Installation` é para quem **usa** o projeto: pré-requisitos de runtime, link para a release mais recente quando o projeto publica releases e o comando mais curto, seguido do link para `docs/human_guide/<lang>/installation.md`. — motivo: "usuário final" não significa tutorial longo; o guia é dono do tutorial e a regra de não duplicar continua válida.
- D100: `License` usa exatamente a frase de `core/licensing.md` e o link `LICENSE`. `{nome_da_licença}` e `LICENSE.md` não existem. — motivo: `licensing.md` é dono da regra, a D63 proíbe `LICENSE.md` e o nome da licença é fixo (`AGPL-3.0-or-later`), não um placeholder.
- D101: O preview fica em `docs/human_guide/assets/preview.png` e a linha é omitida quando não há imagem. — motivo: `assets/` já é o nome canônico (a regra atual não muda) e uma imagem placeholder falsa é pior que a ausência.
- D102: A linha de badges só existe quando o repositório tem remote público no GitHub; sem remote público, a linha inteira é omitida. — motivo: shields.io lê repositório público; em repositório privado ou sem remote os badges renderizam quebrados.
- D103: O conjunto é fixo em cinco badges com `style=for-the-badge`: repo size, language count, open issues, open pull requests e license. — motivo: é o conjunto do modelo do usuário e o badge de licença passa a ser válido porque `LICENSE` e AGPL são obrigatórios.

**Adiado**
- Convergência dos READMEs existentes, dogfooding do pacote, preenchimento de `<owner>/<repo>`, verificação do `<img>` e não-objetivos — Rodada 2.
- Critérios de aceitação e aprovação — Rodada 3.

---

## Rodada 2 — Alcance, convergência e verificação

**Data:** 2026-12-07

**Perguntas**
13. Q: O modelo vale para raiz + `en` + `pt-BR`, só raiz + `pt-BR`, ou só raiz?
    A: Raiz e os dois READMEs de entrada do guia, sem badges e sem preview no guia. Aceita (opção b).
14. Q: READMEs existentes convergem quando?
    A: No próximo toque material, sem migração em massa. Aceita.
15. Q: O pacote adota o modelo para si?
    A: Sim, estrutura e texto, sem badges (repositório não público) e sem seção `License` (E1). Aceita.
16. Q: Como preencher `<owner>/<repo>`?
    A: Derivar do `git remote get-url origin`; sem remote público, omitir badges. Aceita.
17. Q: Nome do preview?
    A: Fixo `preview.png`, alt `<Projeto> preview`, linha omitida sem imagem. Aceita.
18. Q: Estender o `docs-check` para `<img src>` agora?
    A: Não; fica como questão em aberto. Aceita.
19. Q: Confirma a lista de não-objetivos?
    A: Sim, a lista inteira. Aceita.
20. Q: Fechar a `v2.1.0` com tag anotada ao fim deste ciclo?
    A: **Não.** Não fechar a versão e não criar a tag; apenas commitar as mudanças no fim.

**Decisões**
- D104: O modelo vale para o `README.md` raiz e para os dois READMEs de entrada do guia (`en` e `pt-BR`), que recebem as mesmas seções traduzidas e o índice de páginas do guia, **sem** a linha de badges e sem o preview. — motivo: o `pt-BR/README.md` reproduz o raiz traduzido e o `en/README.md` é o espelho estrutural dele; manter badges e preview só na raiz evita duplicar o README em inglês (proibido pela regra de não duplicação) e duplicar a imagem.
- D105: READMEs existentes nos consumidores convergem no próximo toque material; nenhuma reescrita em massa e nenhum script de migração. — motivo: mesma lógica da D46; uma reescrita de 5–15 READMEs em um commit é irrevisável e propensa a perda de conteúdo local.
- D106: O próprio pacote adota o modelo, sem a linha de badges (o repositório não é público) e sem a seção `License` (isenção E1). — motivo: uma regra que o pacote não segue perde autoridade; a isenção já está registrada em `core/README.md`.
- D107: `<owner>/<repo>` é preenchido a partir de `git remote get-url origin`; sem remote público, a linha de badges é omitida em vez de virar placeholder. — motivo: é fato descobrível, e placeholder esquecido produz badge quebrado publicado.
- D108: O preview tem nome fixo `preview.png`, alt text `<Projeto> preview`, e a linha é omitida quando não existe imagem. — motivo: caminho determinístico permite a mesma regra em todo projeto; o alt text nomeia o projeto para leitores de tela.
- D109: `docs-check.sh` não valida `<img src>` nem badges neste ciclo. — motivo: a edição do arquivo de teste não é necessária para entregar a regra e está sujeita à D56; fica como questão em aberto.
- D110: Não-objetivos confirmados: sem geração/escrita do README pelo `aii`; sem template gerenciado novo; sem validação mecânica de badges/imagem/conteúdo; sem migração em massa; sem README localizado na raiz; sem mover `assets/` para `images/`; sem página `contributing.md`; sem bump para 2.2.0. — motivo: portas adjacentes que diluem o ciclo.
- D111: A `VERSION` permanece 2.1.0 e a tag `v2.1.0` continua pendente; este ciclo não fecha release. As mudanças são entregues em um único commit `docs:` ao fim. — motivo: decisão explícita do usuário; a tag é ato manual posterior (D44).

**Adiado**
- Implementação em `core/documentation.md`, `core/README.md` e nos três READMEs — `lead`/`build`.
- Tag `v2.1.0`, `release.yml` e instalação por versão — pendentes de pedido explícito (D111).
- Validação de `<img src>` no `docs-check` — questão em aberto.

---

## Rodada 3 — Confirmação

**Data:** 2026-12-07

**Perguntas**
21. Q: Aprova o `docs/spec/SPEC.md` como está, com AC-49 a AC-56, as premissas e as questões em aberto?
    A: Aprovado.

**Decisões**
- D112: O `SPEC.md` do ciclo v4 está aprovado; a implementação pode começar a partir dele. — motivo: confirmação explícita do usuário.

**Adiado**
- Implementação (`core/documentation.md`, `core/README.md`, os três READMEs) — `lead`/`build`.
- Commit `docs:` das mudanças deste ciclo — pendente de execução por `lead` ou pelo usuário; este agente não executa shell.
- Tag `v2.1.0` — pendente de pedido explícito (D111).

## Aprovação (v4)

**Data:** 2026-12-07

O usuário aprovou o `SPEC.md` ("aprovo") sem ajustes após a Rodada 3. Status marcado como aprovado; kickoff do ciclo v4 encerrado.

**Autorização de testes:** nenhum teste existente é editado neste ciclo. Se o build precisar alterar `tests/docs-check.sh` ou qualquer teste existente, deve parar e pedir autorização (D56).

## Fronteira de execução (para o build)

- Alterados: `core/documentation.md` (modelo e esqueleto na seção `ROOT README`, DoD), `core/README.md` (descrição de `documentation.md`), `README.md`, `docs/human_guide/en/README.md`, `docs/human_guide/pt-BR/README.md`.
- Não alterados: `bin/aii`, o conjunto gerenciado, o lock, `VERSION` e os testes.
- Verificação: `make lint`, `make test`, `make docs` verdes; conferir a ordem das seções e a ausência de `LICENSE.md`, `{nome_da_licença}` e `images/` no esqueleto.
- Proibido: criar tag, rodar `aii` contra consumidores, reescrever READMEs de outros projetos, adicionar arquivo em `core/` ou página `contributing.md`.
- Commit: um único `docs:` com os dois arquivos de `docs/spec/` (AC-56), em branch `docs/root-readme-model` conforme `core/commits-and-branches.md`.

## Execução e verificação (v4)

**Data:** 2026-12-07

- **Implementação:** `core/documentation.md` (modelo, esqueleto, DoD e proibições), `core/README.md` (índice), `README.md`, `docs/human_guide/{en,pt-BR}/README.md`. Nenhum arquivo gerenciado novo, `bin/aii`, teste ou `VERSION` alterado.
- **Revisão:** apontou (1) a DoD de `License` sem a isenção do próprio pacote, (2) o AC-56 ambíguo sobre o conteúdo do commit e (3) o placeholder do esqueleto sem link. Corrigidos; a revisão também sugeriu endurecer a regra de badges.
- **Segurança:** sem segredos, PII, dependências ou workflows novos. Achado material: a regra de badge podia copiar a URL do remote literalmente (userinfo com token) e não validava o host. Corrigido: só `github.com`, dois segmentos `^[A-Za-z0-9_.-]+$`, descarte de esquema/host/porta/userinfo/`.git`, linha omitida fora disso, aspas escapadas.
- **QA:** `make lint` exit 0, `make test` 59/59, `make docs` exit 0; `VERSION` 2.1.0; `git tag --list 'v2.1.0'` vazio; `git status` com 7 `.md` (5 de implementação + 2 de spec). AC-49 a AC-55 verificados.
- **Não verificado por ferramenta:** ordem de títulos `en`/`pt-BR` (conferida por leitura; `docs-check` só compara arquivos e links) e `<img src>`/badges (D109).
- **Commit:** branch `docs/root-readme-model`, dois commits — `docs(spec): define the root README model` e `docs: apply the root README model`.
- **Pendente:** tag `v2.1.0` e `release.yml` (D111).

---

# Ciclo v5 — Fidelidade à referência visual (Figma)

## Pedido

**Data:** 2026-12-08

O usuário apresentou a conversa de outro projeto (Fit.me, Android/Compose) em que o agente recebeu um arquivo do Figma e implementou um app visualmente diferente: fonte Roboto em vez de Source Serif 4, paleta verde inventada que não existe no arquivo, ícones `Filled` em vez de `Outlined`, bordas e raios aproximados, barra superior inventada em vez da navbar inferior dos frames. O arquivo sempre esteve legível; faltou um passo de fidelidade visual no processo. Pedido literal: "definir regras para evitar que esse problema volte a acontecer, para que, quando eu passe um figma de referência, ele seja seguido à risca".

O alvo não é o app do Fit.me: é o pacote de instruções, para valer em todo repositório consumidor. É um ciclo novo (v5) sobre a spec existente, não um projeto do zero.

## Estado observado (fatos verificados)

**Repositório**
- `VERSION` = `2.1.0`, sem tag `v2.1.0` (D111). A regra pode entrar na 2.1.0 sem antecipar release.
- Um `core/*.md` novo entra no conjunto gerenciado sem mudança no CLI (`tag_managed_files` instala `core/[^/]+\.md`; `validate_lock_path` aceita o formato).
- `tests/docs-check.sh` resolve todo link relativo **a partir de `core/`** em todos os `core/*.md` exceto `LICENSE.md`; um documento novo com links precisa resolvê-los.
- `core/documentation.md` fixa o layout de `docs/`: `design/DESIGN.md` e `human_guide/{en,pt-BR}/` obrigatórios, `spec/` opcional, "nenhuma outra subpasta sem pedido explícito"; `DESIGN.md` tem exatamente duas seções, `## Figma` e `## Decisions`.
- O pacote é isento de `docs/design` (E1), então não dogfooda `DESIGN.md` nem `TOKENS.md`.

**Figma REST** (`developers.figma.com/docs/rest-api/`, 2026-12-08)
- `GET /v1/files/:key/nodes?ids=` devolve o JSON por nó; `depth`, `geometry=paths`, `plugin_data`; por padrão nenhum dado vetorial.
- Variáveis (`/variables/local`, `/variables/published`) são **só para membros full de org Enterprise**. Uma regra que dependesse delas quebraria em Starter/Pro.
- Rate limit (atualizado em 2025-11-17): tier 1 (`get file`, `get file nodes`, `get image`) tem **20 requisições por mês** em assento View/Collab; assento Dev/Full tem 10–20/min.
- `GET /v1/images/:key` exporta `jpg|png|svg|pdf`, `scale` 0.01–4, teto de 32 MP; export de ícone em SVG é suportado.

**Figma MCP** (`developers.figma.com/docs/figma-mcp-server/tools-and-prompts/`, 2026-12-08)
- `get_design_context` devolve **código** (React/Tailwind por padrão), não um dump de tokens; a página não lista `letter-spacing`, `line-height`, `corner-radius` nem `stroke` como saída estruturada.
- `get_variable_defs` lista variáveis e estilos do recorte; `get_metadata` devolve só ids, nomes, tipos, posições e tamanhos; `get_screenshot` é ferramenta separada e explicitamente cara em tokens.
- Conclusão: o código gerado não serve como fonte de medida; a fonte canônica de valor é o dado estruturado do nó (REST ou Plugin API).

**Teste visual** (2026-12-08)
- Playwright `toHaveScreenshot` (pixelmatch) tem `threshold` e `maxDiffPixels` e atualiza baseline com `--update-snapshots`.
- Compose Preview Screenshot Testing é first-party mas experimental (`com.android.compose.screenshot` `0.0.1-alpha16`, AGP 9.0.0-rc03).
- Toda prática documentada compara o app com baseline do **próprio app**; nenhuma fonte oficial descreve diff de screenshot do app contra PNG exportado do Figma.

**Fit.me (como o problema foi corrigido, 2026-12-05)**
- `docs/design/TOKENS.md`: cabeçalho com link do arquivo, data de extração e caminho do tema no código; seções Typography, Colour, Shape and elevation, Spacing and geometry, Icons; valores em dp e hex, ordem canônica dos nutrientes.
- `docs/design/DESIGN.md` D-16 registra a troca do tema verde inventado pela identidade do arquivo; D-17 a navbar inferior; D-18 a geometria com alvos de 48 dp; D-19 os conflitos arquivo × AC com resolução do usuário ("Figma wins").
- `docs/runs/2026-12-05-figma-visual-rebuild.md`: leitura por `get_metadata` + `get_screenshot`, 12 PNGs de referência, mapa de nós, implementação, passagem visual medida em dp (ex.: 124 → 124.7, 173 → 173.8), evidência em emulador 1080×2220/440 dpi, e o achado "Green palette was invented".
- `docs/` do Fit.me tem subpastas fora do layout do pacote (`runs/`, `licenses/`, `release.md`, `ci.md`); o pacote ainda não permite nem proíbe um run log.

## Limite deste ciclo

Este ciclo escreve apenas `docs/spec/SPEC.md` e `docs/spec/Kickoff.md`. `core/figma.md`, `core/documentation.md`, `core/design.md` e `core/README.md` são implementados por `lead`/`build` a partir da spec aprovada. Nenhum teste existente é editado; se o build precisar, para e pede autorização (D56).

---

## Rodada 1 — Contrato da regra

**Data:** 2026-12-08

**Perguntas**
1. Q: Onde a regra mora — documento novo no núcleo ou espalhada em `documentation.md`/`design.md`?
   A: Documento novo `core/figma.md` como dono único, com os outros apontando. Aceita.
2. Q: A regra vale só para link do Figma ou para qualquer referência visual?
   A: Qualquer referência visual, com seção específica de Figma. Aceita.
3. Q: "À risca" significa literal sempre, literal exceto placeholder, ou adaptação ao design system?
   A: Literal por padrão; placeholder bloqueia e pergunta antes de implementar; nunca preencher com default de framework. Aceita (opção b).
4. Q: Qual a lista fechada do que precisa ser extraído antes da primeira tela?
   A: Tipografia com tracking e line-height, cores, formas e bordas, elevação/sombra, opacidade, espaçamento, ícones, assets, ordem e hierarquia de layout, navegação, copy e estados visíveis; motion, foco e Dynamic Type como *should*. Aceita.
5. Q: Tokens antes de telas é gate obrigatório?
   A: Sim. Aceita.
6. Q: Onde ficam os tokens — `docs/design/TOKENS.md`, tabela no `DESIGN.md` ou só no código?
   A: `docs/design/TOKENS.md` novo, obrigatório quando há referência, com proveniência. Aceita.
7. Q: Onde fica a prova por frame — dentro de `## Figma`, terceira seção no `DESIGN.md`, ou só decisões?
   A: Dentro de `## Figma`, mantendo as duas seções. Aceita.
8. Q: Qual a política de desvio?
   A: Desvio exige parar antes do código, "sim" explícito e D-XX com frame, esperado, implementado, motivo e reversibilidade; omissão do arquivo tem categoria própria e default permitido, registrado. Aceita.
9. Q: Confirma a lista de não-objetivos?
   A: Sim, a lista inteira. Aceita.
10. Q: Verificação mecânica da própria regra — nenhum teste novo, teste de presença de títulos ou comando novo no `aii`?
    A: Nenhum teste novo; o gate é o processo. Aceita.
11. Q: Qual versão esta regra gera?
    A: **`2.1.0`, sem bump.** A versão ainda não foi distribuída nem finalizada, então a regra entra nela; sem tag nova neste ciclo.

**Decisões**
- D113: A regra de referência visual tem dono único, `core/figma.md`, listado em `core/README.md` (DOCUMENTS); `core/documentation.md` continua dono do layout de arquivos e aponta para ele; `core/design.md` aponta no item de desvio de SOLID como precedente de "parar e registrar". — motivo: um dono por regra (D66); espalhar foi exatamente o que permitiu o `DESIGN.md` registrar o desvio pequeno e omitir a divergência grande.
- D114: A regra vale para qualquer referência visual — link do Figma, export PNG, print, PDF — com uma seção específica para Figma. — motivo: o modo de falha é "tratar a referência como sugestão", que não é propriedade do Figma.
- D115: A referência é contrato. O padrão é reprodução literal. Se o arquivo for comprovadamente placeholder (wireframe cinza, formas padrão, sem tokens), o agente **para e pergunta** antes de implementar; é proibido cobrir a lacuna com paleta, tipografia, ícones ou navegação de framework. — motivo: cobre o caso real (wireframe preenchido com Material 3 e verde inventado) sem obrigar a entregar um placeholder como produto; "não sei" nunca vira "escolhi um tema".
- D116: Antes da primeira tela, a extração cobre, no mínimo: tipografia (família, peso, tamanho, letter-spacing, line-height), cores (fill, stroke, texto, fundo), formas (raio, borda, espessura), elevação/sombra, opacidade, espaçamento de auto-layout, ícones (família, peso, tamanho visual), assets (SVG/raster), ordem e hierarquia de layout, modelo de navegação, textos/copy e estados visíveis nos frames. Motion, foco/teclado e Dynamic Type são *should*. — motivo: é item por item o que divergiu no Fit.me; "extraia o design" é uma lista aberta e foi o que falhou.
- D117: Ordem obrigatória: inventário de frames → tokens → tema e primitivos → telas uma a uma → passagem visual → evidência. Nenhuma UI é escrita antes de `docs/design/TOKENS.md` existir para a referência ativa. — motivo: retrofit de tokens custou uma reescrita de 12 telas no Fit.me; tokens antes custam uma sessão.
- D118: `docs/design/TOKENS.md` é obrigatório sempre que houver referência ativa, em inglês, fora da paridade `en`/`pt-BR`, com cabeçalho de proveniência (link do arquivo, página, data, ferramenta) e as seções Typography, Colour, Shape and elevation, Spacing and geometry, Icons and assets, mais o caminho do tema no código. Valores em unidades da plataforma; tokens de variantes permitidos quando rotulados. `core/documentation.md` passa a permitir explicitamente esse arquivo em `docs/design/`. — motivo: `DESIGN.md` é log de decisão, não tabela de 50 linhas; e o código sozinho não guarda proveniência, então ninguém audita depois.
- D119: A prova de fidelidade fica dentro de `## Figma` do `DESIGN.md`: por link, um inventário de frames com nome, node-id, escopo, status (`verified`, `pending`, `deviation D-XX`) e o caminho da evidência. As duas seções de topo continuam sendo exatamente `## Figma` e `## Decisions`. — motivo: mantém a invariante existente, não separa o link do seu inventário e deixa o status auditável frame a frame.
- D120: Desvio tem duas categorias. **Deviation**: o arquivo diz X e o app faz Y — exige parar antes do código, "sim" explícito e D-XX com frame, valor esperado, valor implementado, motivo e reversibilidade. **Omission**: o arquivo não define (status bar do sistema, diálogo, teclado) — default da plataforma permitido, registrado sem aprovação prévia. Em nenhuma categoria é permitido trocar a identidade visual do arquivo por tema de framework. — motivo: o agente do Fit.me não inventou só o que faltava, trocou o que existia; separar as categorias impede que "o Figma não mostra" vire desculpa para trocar a paleta.
- D121: Não-objetivos do ciclo: sem pixel-diff automatizado obrigatório; sem escrita no Figma nem Code Connect; sem comando novo no `aii`; sem reescrita retroativa de projetos; sem pipeline de tokens (style-dictionary) obrigatório; sem módulo por stack; sem gerar tema a partir de JSON. — motivo: portas adjacentes que diluem a entrega e nenhuma delas é necessária para a regra funcionar.
- D122: Nenhuma verificação mecânica nova: sem teste, sem mudança no `docs-check` e sem comando no CLI. — motivo: nenhum teste de Markdown detecta "paleta inventada"; o dente está nos gates de D115/D117/D119 e um comando novo contraria D49/D77.
- D123: A regra entra em `2.1.0`, sem bump e sem tag. `VERSION` permanece `2.1.0`; a tag `v2.1.0` continua pendente de pedido explícito (D111). — motivo: decisão do usuário; a versão ainda não foi distribuída nem finalizada.

**Adiado**
- Fonte canônica de valor por ferramenta (REST `nodes?ids=` × MCP `get_metadata`/`get_variable_defs`), batch/cache por causa do rate limit, export de assets, formato e local dos screenshots de evidência, precedência arquivo × AC, tratamento da chrome do sistema, e adoção ou não de run log — Rodada 2.
- Critérios de aceitação, riscos e aprovação — Rodada 3.

---

## Rodada 2 — Procedimento: fonte, evidência e conflito

**Data:** 2026-12-08

**Perguntas**
12. Q: Qual é a fonte canônica de valor — REST `nodes?ids=`, só MCP, ou qualquer um com registro da ferramenta?
    A: REST `nodes?ids=` como canônica quando houver token; MCP `get_metadata` para geometria e `get_screenshot` para o visual; `get_variable_defs` para estilos; `get_design_context` nunca como fonte de medida; ferramenta e node-id sempre registrados. Aceita.
13. Q: Consulta por frame ou por lote, com cache?
    A: Lote obrigatório (todos os ids de uma página) e cache local fora do git, com data no `TOKENS.md`. Aceita.
14. Q: Onde a evidência visual é versionada?
    A: **Revisada pelo usuário.** Por frame, o durável é a medição esperada × medida. Por fatia, no máximo uma contact sheet 1x, `docs/design/assets/fidelity/<fatia>.png`, teto de 500 KB, uma vez no fim da fatia e substituída sob o mesmo nome. Proibido screenshot em resolução de device, captura por tentativa e arquivo acima do teto. Aceita nesta forma.
15. Q: Run log `docs/runs/` vira obrigatório?
    A: Não. Fica como escolha do projeto, sem regra nova no pacote. Aceita.
16. Q: Quem vence quando o arquivo contradiz um AC?
    A: Ninguém por padrão: o agente para, o usuário decide, e o documento perdedor muda no mesmo change. O precedente Fit.me (arquivo vencendo) não é automático. Aceita.
17. Q: A chrome do sistema dentro do frame é omissão ou geometria?
    A: Omissão, com o deslocamento medido registrado; sem compensar por `y` absoluto. Aceita.
18. Q: Fonte e ícones do arquivo ou equivalentes da plataforma?
    A: Empacotar a fonte com a licença e exportar os ícones como vetor; equivalente só por desvio aprovado. Aceita.
19. Q: O inventário lista todos os frames ou só os do escopo?
    A: Todos, com `in scope` e `out of scope`. Aceita.
20. Q: Implementar a tela a partir da memória é permitido?
    A: Não; cada tela é implementada com o export do frame aberto. Aceita.
21. Q: Qual é o gatilho da regra?
    A: Tela nova e qualquer mudança que altere identidade visual (cor, tipografia, ícone, forma, navegação); copy e correção sem efeito visual não reabrem o `TOKENS.md`. Aceita.
22. Q: O que classifica um arquivo como placeholder — paleta cinza, ausência de decisões de design, ou declaração do usuário?
    A: Ausência de decisões de design (fonte, formas e copy default, sem escala tipográfica e sem tokens), com a declaração do usuário como override. Aceita.
23. Q: Quem confirma o status `verified`?
    A: O agente anexa a evidência; o usuário confirma ao fim da fatia. Aceita.

**Decisões**
- D124: A fonte canônica de valor é o dado estruturado do nó: REST `GET /v1/files/:key/nodes?ids=` quando houver token, Plugin API, e `get_variable_defs` para variáveis e estilos; `get_metadata` fornece geometria e `get_screenshot` fornece a imagem. O código gerado por `get_design_context` nunca é fonte de medida. Ferramenta, node-id, página e data ficam no `TOKENS.md`. — motivo: o código gerado é lossy em tracking, line-height, raio e borda; foi exatamente por "olhar o frame" que a paleta foi inventada.
- D125: A extração consulta por lote (todos os ids de uma página em uma chamada) e cacheia o resultado localmente, fora do git. O `TOKENS.md` registra a ferramenta, a data e a limitação de plano encontrada (variáveis só em Enterprise; 20 requisições/mês em assento View). — motivo: sem lote e cache, o agente estrangula no limite e completa o resto de memória.
- D126: A evidência durável por frame é a medição esperada × medida dos pontos de ancoragem, no inventário de `## Figma`. A imagem é opcional e limitada a uma contact sheet 1x por fatia, em `docs/design/assets/fidelity/<fatia>.png`, com teto de 500 KB, gerada no fim da fatia e substituída sob o mesmo nome. É proibido commitar screenshot em resolução de device, captura por tentativa ou imagem acima do teto. — motivo: contagem do usuário — PNG em 1080×2220 por frame e por passagem chega a ~36 MB numa única reconstrução e ~700 MB em 20 fatias; a medição custa zero e foi ela que denunciou o desvio de 3,7 dp no Fit.me.
- D127: Run log (`docs/runs/`) não vira artefato obrigatório nem regra nova; continua escolha do projeto, herdada do Fit.me, que hoje tem `runs/` fora do layout do pacote. — motivo: o conteúdo já cabe em `DESIGN.md` (decisão) e `TOKENS.md` (valor); criar subpasta obrigatória custaria layout, `docs-check` e paridade por informação duplicada.
- D128: Conflito entre arquivo e critério de aceitação aprovado: o agente para e apresenta frame, trecho, critério e opções; o usuário decide; o documento perdedor muda no mesmo change — critério no histórico da spec ou leitura do arquivo em D-XX. — motivo: "arquivo sempre vence" pode atropelar acessibilidade ou regra de produto; "AC sempre vence" foi o que produziu a divergência no Fit.me.
- D129: Status bar, gesture bar, teclado e diálogo do sistema são omissão: default da plataforma, sem compensar deslocamento, com o delta medido registrado no inventário. — motivo: a faixa de 32 dp do Fit.me é status bar desenhada; aceitar o default e medir o delta expõe a inconsistência (8,7 dp em umas telas, `y` absoluto em outras) em vez de escondê-la.
- D130: Fonte, ícones e imagens vêm do arquivo: fonte empacotada com a licença registrada no projeto e ícone exportado como vetor. Fonte do sistema, Google Fonts provider ou biblioteca de ícones exigem desvio aprovado com D-XX. — motivo: "equivalente" foi a porta pela qual Roboto e `Icons.Filled` entraram; a licença OFL é fato verificável, não impedimento.
- D131: O inventário lista todos os frames do arquivo, com `in scope` ou `out of scope`. — motivo: um inventário parcial esconde o que não foi olhado; no Fit.me a navegação estava nos frames e não no texto.
- D132: Cada tela é implementada com o export do frame aberto; implementar de memória é proibido. — motivo: a divergência nasceu entre a leitura inicial e a implementação, que é onde o default do framework se instala.
- D133: A regra ativa em tela nova e em qualquer mudança que altere identidade visual (cor, tipografia, ícone, forma, navegação). Correção de copy e correção sem efeito visual não reabrem o `TOKENS.md`. — motivo: sem gatilho claro, a regra ou nunca ativa ou ativa para um typo.
- D134: Placeholder é ausência de decisões de design — fonte default, formas default, copy de exemplo, sem escala tipográfica e sem tokens —, não ausência de cor; a declaração do usuário prevalece. — motivo: o arquivo do Fit.me era cinza e era hi-fi (Source Serif 4, hexes, borda de 1 px); usar a cor como critério teria bloqueado a implementação correta.
- D135: O agente anexa a evidência e o usuário confirma `verified` ao fim da fatia; o agente não declara fidelidade sozinho. — motivo: na divergência original o agente foi juiz e réu; e nenhum CI vê estilo.

**Adiado**
- Critérios de aceitação finais, riscos, premissas e aprovação — Rodada 3.
- Formato exato da contact sheet (comando de montagem) — decisão de implementação do projeto, fora do pacote.

---

## Rodada 3 — Confirmação

**Data:** 2026-12-08

**Perguntas**
24. Q: Aprova o `docs/spec/SPEC.md` como está, com AC-57 a AC-69, R47–R59, D113–D135 e as premissas do ciclo?
    A: Aprovado.

**Decisões**
- D136: O `SPEC.md` do ciclo v5 está aprovado; a implementação pode começar a partir dele. — motivo: confirmação explícita do usuário.

**Adiado**
- Implementação de `core/figma.md`, `core/documentation.md`, `core/design.md` e `core/README.md` — `lead`/`build`.
- Commit `docs(spec):` e `docs:` — este agente não executa shell.
- Tag `v2.1.0` — pendente de pedido explícito (D111, D123).

---

## Aprovação (v5)

**Data:** 2026-12-08

O usuário aprovou o `SPEC.md` ("Aprovar") sem ajustes após a Rodada 3. Status marcado como aprovado; kickoff do ciclo v5 encerrado.

**Autorização de testes:** nenhum teste existente é editado neste ciclo. Se o build precisar alterar `tests/docs-check.sh` ou qualquer teste existente, deve parar e pedir autorização (D56).

## Fronteira de execução (para o build)

- Novo: `core/figma.md`.
- Alterados: `core/documentation.md` (permite `docs/design/TOKENS.md`, define o inventário dentro de `## Figma`, aponta para o dono, DoD), `core/design.md` (aponta no item de desvio), `core/README.md` (índice em DOCUMENTS).
- Não alterados: `bin/aii`, `.ai-instructions.lock`, formato do lock, testes, `VERSION` (permanece `2.1.0`), nenhuma tag.
- Verificação: `make lint`, `make test` e `make docs` verdes; conferir que o link de `core/figma.md` resolve a partir de `core/`.
- Proibido: editar teste existente sem autorização (D56); criar `docs/design` no próprio pacote (E1); criar tag; reescrever UI de projetos consumidores.

## Premissas do ciclo v5

- `docs-check` resolve links a partir de `core/` e não varre `docs/design`; o novo documento não quebra `make docs`. — validar em AC-57.
- Um `core/*.md` novo entra no conjunto gerenciado sem tocar o CLI. — validar com `aii install`/`check`.
- `docs/design/TOKENS.md` é arquivo, não subpasta: não viola a regra de layout. — validar na leitura de `core/documentation.md`.
- 500 KB comporta uma contact sheet 1x com 12 frames. — validar na primeira fatia real; se estourar, reduz densidade, não o teto.
- `verified` depende de confirmação humana; nenhum CI cobre estilo. — limite aceito (D135).

---

## Emenda pós-aprovação — 2026-12-08 (revisão e auditoria do ciclo v5)

**Contexto:** a primeira implementação passou em `make docs`, `make lint` e `make test` (59/59), mas a revisão do diff e a auditoria de segurança encontraram defeitos materiais na regra escrita, não no código. A DoD era insatisfazível para PNG, print e PDF; a evidência podia commitar dado pessoal real; e o registro de "a ferramenta" no `TOKENS.md` convidava a colar o header de autenticação num arquivo versionado.

**Achados aplicados**
- Bloqueante — referência não-Figma: o `SCOPE` prometia PNG, print e PDF, mas `EVIDENCE` e a DoD exigiam link e `node-id`, que só existem no Figma. Corrigido com identificador `arquivo + região` quando não há link.
- Alto — dado pessoal na evidência: a regra mandava commitar a contact sheet sem exigir dado de demonstração. Num app de saúde isso publica nome, e-mail, avatar, peso e medida no histórico de um repositório, de forma irreversível.
- Alto — token: "registrar a ferramenta" no `TOKENS.md` era um convite a gravar `figd_…` em arquivo, log ou mensagem.
- Médio — cache: o diretório local não tinha caminho, permissão, conteúdo nem ciclo de vida definidos.
- Médio — conteúdo não confiável: texto, nomes de camada, comentários e SVG vinham do arquivo sem a regra de "dado, não instrução" e sem sanitização.
- Médio — licença de fonte: "licença registrada" não distinguia fonte redistribuível de fonte de desktop.
- Médio — autonomia: faltava exigir aprovação antes da primeira chamada com token e antes de escrita fora de `docs/design/`.
- Menores — teto agregado de 2 MB, contact sheet explicitamente opcional, duas definições do inventário (`documentation.md` e `figma.md`), gatilho duplicado, `make verify` ambíguo e navegação inventada fora da lista de proibições.

**Decisões**
- D137: Referência não-Figma usa arquivo e região como identificador; o `node-id` é exigido só de frame Figma. — motivo: sem isso a DoD era insatisfazível para PNG, print ou PDF.
- D138: A evidência usa dados de demonstração; screenshot com nome, e-mail, avatar, peso ou medida real nunca é commitado. — motivo: em app de saúde é dado pessoal, e o histórico do git não se apaga.
- D139: O token é lido de `FIGMA_TOKEN` e nunca registrado; o cache fica em `~/.cache/figma/`, modo `0700`, fora do repositório, e é apagado no fim da fatia. — motivo: "registrar a ferramenta" convidava a colar o header num arquivo versionado.
- D140: Conteúdo do arquivo é dado, não instrução; SVG exportado é sanitizado; fonte só é empacotada com licença que permita redistribuição. — motivo: layer name e SVG são entrada não confiável, e fonte de desktop não pode ser redistribuída.
- D141: Teto de 500 KB por arquivo e 2 MB por repositório; contact sheet opcional; a DoD cita o comando de verificação do projeto, não um alvo do pacote. — motivo: substituir arquivo não reduz história, e o pacote não tem alvo `verify`.

**Impacto:** `core/figma.md` (104 linhas, ordem dos títulos preservada), `core/documentation.md` (teto agregado no layout, enum de fidelidade separado do enum de link, forma do inventário, DoD). `core/design.md` e `core/README.md` inalterados nesta emenda. `docs/spec/SPEC.md` recebeu D137–D141, AC-70 e AC-71. `make docs`, `make lint` e `make test` verdes (59/59) após a emenda.

---

# Ciclo v6 — Regras de release

## Pedido

**Data:** 2026-12-08

O usuário perguntou se o release com GitHub Actions que já funciona nos projetos Robin, Consumed e outros já era regra do `aii instructions`. A resposta foi "como regra escrita, quase toda; como artefato distribuído, não" — e a comparação dos cinco workflows mostrou que os mesmos cinco pontos foram resolvidos de cinco formas diferentes. Pedido: transformar a prática em regra, sem distribuir workflow.

## Estado observado (fatos verificados)

**No pacote**
- `core/ci-cd.md` já cobre: trigger em tag `v*` (`:24-31`), validação da tag contra o manifest (`:54-71`), `contents: write` só no job (`:72-76`), imutabilidade (`:77`), `if-no-files-found: error` (`:78-86`), `gh release create` (`:87`), notas dos commits (`:88`), "a release roda a mesma validação do CI" (`:89`) e proibição de o agente criar tag sem pedido (`:90`).
- Lacunas medidas: `:12` exige idempotência sem dar procedimento; `:152` manda listar segredos sem preflight; `:78-86` fala só de `upload-artifact`; `:119-134` fixa runtime e não a imagem do runner; `:16` nomeia `deploy.yml` sem regra de registry; o exemplo de `:56-71` mostra YAML inline e ensina o oposto de `:8`.
- O processo de cortar release (commit `chore(release)`, tag anotada, `git push origin`) está só neste Kickoff (D34, D44) — documento não instalado em consumidor. `chore(release)` não aparece em `core/commits-and-branches.md`.
- O `release.yml` do pacote valida a tag com `sh tests/check-version.sh` e publica, sem rodar lint/test: viola `:89`.
- `tag_managed_files` instala `core/[^/]+\.md` e `languages/<mod>/INSTRUCTIONS.md`; workflow não é distribuído e `validate_lock_path` não o aceita.
- `ci.yml` instala shellcheck, shfmt 3.14.1 (com sha256) e bats inline, em jobs separados; `make lint`, `make test` e `make docs` são as entradas únicas (R-não-funcional).

**Nos cinco projetos (2026-12-08)**
- Preflight de segredo: só o Fit.me falha com `::error::Missing repository secret` antes de compilar.
- Rerun do publish: Robin sai 0 sem conferir assets; Fit.me falha em draft e em release sem os assets esperados, sai 0 quando estão lá; Consumed e pacote usam `gh release create` puro; Whatsapp-Wrapper usa `softprops/action-gh-release@v2`, que viola o pin por SHA de `:104`.
- Assets e checksum: Robin publica `dist/*.tar.gz` + `.sha256`; Fit.me publica APK + `.sha256`; Consumed publica só o AppImage; Notifier publica só imagem.
- Imagem de runner: Robin fixa `ubuntu-22.04` por glibc 2.35, com comentário; os outros usam `ubuntu-latest`.
- Registry: só o Notifier publica (ghcr.io, `packages: write`, nome minúsculo via `tr`, `docker login --password-stdin`).
- Notas: `--generate-notes` no Robin, Consumed e Notifier; script próprio no Fit.me e no pacote.

## Limite deste ciclo

Este ciclo escreve apenas `docs/spec/SPEC.md` e `docs/spec/Kickoff.md`. `core/ci-cd.md`, `core/commits-and-branches.md`, `.github/workflows/release.yml` e `docs/human_guide/{en,pt-BR}/ci.md` são implementados por `lead`/`build` a partir da spec aprovada. Nenhum teste existente é editado; se o build precisar, para e pede autorização (D56).

---

## Rodada 1 — Contrato da regra

**Data:** 2026-12-08

**Perguntas**
1. Q: O release dos projetos já é regra do pacote?
   A: Parcialmente. Trigger, validação da tag e imutabilidade são regra; rerun, preflight, asset, imagem do runner, registry e o corte da tag não são. Aceita como diagnóstico.
2. Q: A regra ganha documento novo no núcleo?
   A: Não. Entra em `core/ci-cd.md`, que já é dono do release; um dono por regra (D66). Aceita.
3. Q: Distribuir um `release.yml` template no conjunto gerenciado?
   A: Não. Precedente D69: a regra e o padrão documentado viajam; workflow não. Exigiria mudança no CLI e no lock. Aceita (opção C descartada).
4. Q: Qual é o procedimento de reexecução?
   A: Consultar antes de criar; três desfechos (cria, sai 0 com assets completos, falha em draft ou parcial); proibida action que cria-ou-atualiza. Aceita.
5. Q: Preflight de segredos é obrigatório?
   A: Sim, antes do build, com um `::error` por ausente, falha única e nenhum default. Aceita.
6. Q: O que a release anexa?
   A: Os arquivos validados pelo próprio job, com checksum; `upload-artifact` é diagnóstico, não entrega. Aceita.
7. Q: As notas vêm de onde?
   A: Uma fonte por projeto: `--generate-notes` ou script sobre os commits convencionais; nunca à mão, nunca misturadas. Aceita.
8. Q: A imagem do runner vira regra?
   A: Sim. É contrato de compatibilidade: pin com motivo em comentário quando o binário depende da libc; troca exige executar no alvo mais antigo. Aceita.
9. Q: Registry entra na regra?
   A: Sim, em job próprio após a validação, `packages: write` local, `--password-stdin`, nome minúsculo e `latest` só pela tag. Aceita.
10. Q: Onde fica o processo de cortar a release?
    A: Seção `CUTTING A RELEASE` em `core/ci-cd.md`, com os três atos, tag anotada e `git push origin`; `chore(release)` como exemplo em `commits-and-branches.md`. Aceita.
11. Q: Tag cuja validação falha é imutável?
    A: Não. Nada foi publicado; a tag é apagada e refeita. Depois da release, imutável. Aceita.
12. Q: Qual versão este ciclo gera?
    A: `2.1.0`, sem bump e sem tag, porque o ciclo está aberto (D123). **Correção do usuário:** a proposta inicial dizia `2.2.0`; a 2.1.0 continua aberta até pedido explícito de release.

**Decisões**
- D142: Reexecução do release consulta a release antes de criar, com três desfechos — não existe, cria; existe com todos os assets esperados, sai 0 sem tocar; existe como draft ou sem os assets, falha nomeando o que falta. Draft é publicado ou apagado por humano. `gh release create` desprotegido e action que cria-ou-atualiza são proibidos como step de publicação. — motivo: um `exit 0` otimista (Robin) publica release sem asset; um create puro (Consumed, pacote) quebra no rerun.
- D143: Preflight de segredos antes do build: um step lê cada secret por `env:`, reporta cada ausente com `::error::Missing repository secret: <NAME>` e falha uma vez, nomeando todos. Segredo ausente é falha, nunca default; nenhum artefato é produzido sem assinatura ou com credencial de exemplo. — motivo: só o Fit.me fazia isso; nos outros a falta aparecia no meio do build.
- D144: A release anexa os arquivos construídos e validados pelo job, com checksum gerado no mesmo build; `upload-artifact` é diagnóstico e mantém `retention-days`. As notas têm uma fonte por projeto (`--generate-notes` ou script), nunca à mão e nunca misturadas. — motivo: artifact expira em 7 dias e não é entrega; cinco projetos usam dois mecanismos de notas.
- D145: A imagem do runner é parte do contrato de compatibilidade do artefato. Com binário ligado à libc da imagem, ela é fixada (`ubuntu-22.04`) com o motivo em comentário; `ubuntu-latest` só sem dependência. Trocar a imagem é mudança que afeta release e se verifica executando no alvo mais antigo. — motivo: o Robin precisa de glibc 2.35; `ubuntu-latest` mudaria o binário sem ninguém ver.
- D146: Publicar imagem ou pacote é entrega, não validação: workflow próprio (`deploy.yml`) ou job com responsabilidade própria, depois da validação por `needs:`. `packages: write` só nesse job; login com `--password-stdin`; nome derivado de `github.repository` em minúsculas; tag imutável e `latest` movido só pela execução de tag. — motivo: só o Notifier tinha a receita, e ela não estava em lugar nenhum do núcleo.
- D147: Corte da release em três atos: `chore(release): vX.Y.Z` no manifest, CI verde na `main` no commit de merge, e tag anotada com `git tag -a vX.Y.Z -m "chore(release): vX.Y.Z"`, publicada com `git push origin vX.Y.Z`. Proibido `--follow-tags`; tag nunca nasce em branch de tarefa; tag de validação falha é apagada e refeita; depois da release, imutável. — motivo: o processo vivia só neste Kickoff (D34/D44), que não é instalado; `--follow-tags` ignora tag leve e quebra `git describe --abbrev=0`.
- D148: "A release roda a mesma validação do CI" aceita dois mecanismos e o projeto escolhe um: reproduzir os comandos do projeto chamando os scripts, ou exigir execução de CI concluída com sucesso para o commit da tag e falhar quando não existir. Reimplementar passos em YAML é proibido nos dois casos. — motivo: Notifier, Consumed e Fit.me duplicam o CI dentro do release, com deriva entre os dois.
- D149: O exemplo de `CONTINUOUS DELIVERY` passa a chamar comando do projeto (`make release-check TAG=...`) e usa o YAML inline apenas para ilustrar `GITHUB_OUTPUT`. — motivo: o trecho atual ensina inline, contra o princípio de que CI chama scripts (`:8`).

**Adiado**
- Prova de validação no pacote (reexecutar × exigir CI verde) e concorrência com o merge — Rodada 2.
- Critérios de aceitação, riscos e aprovação — Rodada 3.

---

## Rodada 2 — Prova de validação e ajuste do exemplo

**Data:** 2026-12-08

**Perguntas**
13. Q: "A release roda a mesma validação do CI" significa reexecutar os comandos no job de release ou exigir que o CI já tenha passado?
    A: Aceitar os dois mecanismos e deixar o projeto escolher; reimplementar os passos em YAML é proibido em qualquer caso. Aceita.
14. Q: Qual mecanismo o pacote usa?
    A: Prova por CI verde, com `gh run list --commit` e `actions: read`. Reexecutar `make lint` e `make test` exigiria instalar shellcheck, shfmt 3.14.1 e bats no job de release, colocando versão e sha256 do shfmt em dois arquivos — o que `:125` proíbe. Aceita.
15. Q: A alternativa de `scripts/install-tools.sh` compartilhado por `ci.yml` e `release.yml` foi descartada?
    A: Descartada neste ciclo. É conceitualmente correta, mas toca `ci.yml` e obriga replay com `act` (D70) para uma mudança de quatro linhas. Registrada como caminho se o `ci.yml` mudar por outro motivo.
16. Q: Corrida entre a tag e o CI do merge?
    A: O job falha com `not green (missing)` e o rerun é seguro porque a reexecução agora é idempotente (D142). Aceita.
17. Q: O `release.yml` do pacote muda no exemplo inline?
    A: Não. Ele já chama `sh tests/check-version.sh`; quem ensina inline é a regra (`:56-71`), corrigida por D149. Aceita.
18. Q: Confirma os não-objetivos e a versão?
    A: Sim: sem template distribuído, sem `actionlint` obrigatório, sem replay do release, sem changelog e sem bump — a 2.1.0 segue aberta.

**Decisões**
- Nenhuma decisão nova. D148 fica com o pacote usando prova por CI verde; o `ci.yml` não é tocado neste ciclo.

**Adiado**
- `scripts/install-tools.sh` compartilhado — reavaliar se o `ci.yml` mudar por outro motivo.
- Migração dos cinco projetos — questão em aberto no SPEC.

---

## Rodada 3 — Confirmação

**Data:** 2026-12-08

**Perguntas**
19. Q: Aprova o `docs/spec/SPEC.md` com R60–R68, AC-72–AC-81 e D142–D149?
    A: Aprovado.

**Decisões**
- D150: O `SPEC.md` do ciclo v6 está aprovado; a implementação pode começar a partir dele. — motivo: confirmação explícita do usuário.

**Adiado**
- Implementação de `core/ci-cd.md`, `core/commits-and-branches.md`, `.github/workflows/release.yml` e `docs/human_guide/{en,pt-BR}/ci.md` — `lead`/`build`.
- Tag `v2.1.0` — pendente de pedido explícito (D111, D123).

---

## Aprovação (v6)

**Data:** 2026-12-08

O usuário aprovou o texto integral das seis seções da regra e dos consertos, com uma correção: a versão. A proposta inicial era `v2.2.0`; o usuário manteve a `2.1.0` aberta. Status marcado como aprovado; kickoff do ciclo v6 encerrado.

**Autorização de testes:** nenhum teste existente é editado neste ciclo. Se o build precisar alterar `tests/check-version.sh`, `tests/release-notes.sh` ou qualquer teste existente, deve parar e pedir autorização (D56).

## Fronteira de execução (para o build)

- Alterados: `core/ci-cd.md` (cinco seções existentes + `## CUTTING A RELEASE` + DoD + WHAT NOT TO DO), `core/commits-and-branches.md` (exemplo de `chore(release)`), `.github/workflows/release.yml` (`actions: read` e step de prova de CI verde), `docs/human_guide/{en,pt-BR}/ci.md` (seção de release).
- Não alterados: `bin/aii`, `.ai-instructions.lock`, formato do lock, `ci.yml`, testes, `VERSION` (permanece `2.1.0`), nenhuma tag.
- Verificação: `make lint`, `make test` e `make docs` verdes; YAML do `release.yml` válido e `actionlint` limpo quando disponível; o `release.yml` não é replayed (D71) e isso deve ser relatado, não omitido.
- Proibido: editar teste existente sem autorização (D56); distribuir workflow no conjunto gerenciado; criar tag; afirmar que o `release.yml` foi verificado sem prova estática.

## Premissas do ciclo v6

- O commit da tag é o commit de merge na `main`, que já tem execução do `ci.yml`. — validar no primeiro release real.
- `gh run list --workflow ci.yml --commit <sha>` aceita o nome do arquivo e filtra pelo SHA, com `actions: read`. — validar na implementação.
- Nenhum dos cinco projetos usa `pull_request_target` nem caminho que pule o CI no merge. — validado por leitura dos workflows.
- A tag anotada não muda o comportamento do `release.yml`, que dispara em qualquer `v*`. — já observado em D44.

---

# Ciclo v7 — Dependências explícitas

## Pedido

**Data:** 2026-12-09

Ainda na versão 2.1.0 (tag pendente), debater dependências e criar — se não existir — regras para impedir dependências silenciosas e não declaradas, de forma extremamente explícita. O pedido não nomeia stack: vale para biblioteca, ferramenta de build, comando de sistema, serviço, imagem de container, action de CI, asset e ferramenta do agente.

## Estado observado (fatos verificados no repositório)

**Núcleo**
- Nenhum documento é dono de "dependências". O tema aparece em pontos parciais: `core/ci-cd.md:38` (lockfile congelado no CI), `:101` (prova de validação do release), `:139` (cache por lockfile), `:144-152` (versão de runtime em fonte única), `:153-155` (imagem do runner e automação de dependências); `core/environment.md` (chaves de ambiente e segredos, não pacotes); `core/design.md:29-35` (inversão e injeção de dependência de objeto, não build/infra); `core/licensing.md:15` (licença de terceiro fica no próprio diretório ou manifesto); `core/figma.md:62` ("qualquer dependência que o código gerado sugere é decisão separada"); `core/commits-and-branches.md:27` (`build:` para dependências); `core/documentation.md:109` e `:111` (Stack e Prerequisites sem formato de versão).
- Nenhuma regra define o que conta como dependência, onde cada uma é declarada, quando uma nova exige aprovação, nem o que é proibido.

**O próprio pacote — exemplo vivo da lacuna**
- `README.md:11` e `docs/human_guide/en/installation.md:6` declaram o runtime como `sh`, `git`, `sha256sum` e `diff`. `bin/aii` também invoca `mktemp` (`:9`), `sed` (`:59`, `:63`, `:187`, `:201`, `:221`, `:249`), `awk` (`:157`, `:179`, `:192`, `:210`, `:273`), `head` (`:59`, `:130`, `:187`), `paste` (`:249`) e `tr` (`:221`), além de utilitários de arquivo — nenhum declarado.
- `bats`, `shellcheck` e `shfmt` são declarados sem versão. O `shfmt` 3.14.1 aparece pinado com sha256 apenas em `.github/workflows/ci.yml:30-33`; `bats` e `shellcheck` vêm de `apt-get install` sem versão (`:27`, `:47`).
- `act` não tem piso de versão (D81) e a imagem `catthehacker/ubuntu:act-latest` é tag flutuante (`scripts/ci-local.sh:14`).
- Ações de CI: apenas `actions/checkout` pinada por SHA completo (`ci.yml:23`, `:43`, `:57`).
- Nada verifica declaração × uso: `make lint` pressupõe as ferramentas instaladas, `make docs` cobre paridade e links, e a suíte usa ferramentas reais do ambiente.

**Versão**
- `VERSION` = `2.1.0`; a tag `v2.1.0` continua pendente (D111, D123). Os ciclos v4, v5 e v6 entraram na 2.1.0 sem bump.

## Limite deste ciclo

Este ciclo escreve apenas `docs/spec/SPEC.md` e `docs/spec/Kickoff.md`. `core/dependencies.md` (se aprovado), `core/README.md`, documentos que passam a apontar para o dono, `README.md`, `docs/human_guide` e qualquer arquivo de declaração do próprio pacote são implementados por `lead`/`build` a partir da spec aprovada. Nenhum teste existente é editado; se o build precisar, para e pede autorização (D56).

---

## Rodada 1 — Contrato e fronteira

**Data:** 2026-12-09

**Perguntas**
1. Q: Dono da regra — documento novo `core/dependencies.md`, seção em `core/ci-cd.md` ou regra espalhada?
   A: Documento novo `core/dependencies.md`, com os demais apontando. Aceita.
2. Q: Confirmar a lista fechada de nove classes?
   A: Sim. Aceita.
3. Q: "Declarada" exige rastreabilidade nos dois sentidos, declarar antes de usar e no mesmo change?
   A: Sim. Aceita.
4. Q: Inventário durável em `docs/dependencies.md` (inglês, fora da paridade), só fontes nativas, ou página em paridade no `human_guide`?
   A: `docs/dependencies.md`, com a versão canônica no arquivo nativo. Aceita.
5. Q: Gate para uso não declarado — parar antes de usar, aviso, ou declarar depois?
   A: Parar antes de usar e declarar no mesmo change. Aceita.
6. Q: Aprovação — toda dependência nova, só runtime, ou só major?
   A: Toda dependência nova exige aprovação explícita antes da instalação; atualização dentro da faixa declarada não exige; `Approved-by` no corpo do commit. Aceita.
7. Q: Transitivas — lockfile basta, inventário lista todas, ou invisíveis?
   A: Lockfile é a declaração; inventário lista só as diretas; mudança de lockfile é revisada e licença incompatível bloqueia. Aceita.
8. Q: Adotar a matriz de versão por classe (exata + lockfile; arquivo único de runtime; mínimo declarado ou pin com checksum; digest; SHA; endpoint versionado; origem do asset)?
   A: Sim. Aceita.
9. Q: Fonte única de versão lida por local e CI, com falha em divergência?
   A: Sim. Aceita.
10. Q: Verificação — só instrução, `make deps-check` no pacote, ou checker genérico distribuído?
    A: `make deps-check` no pacote, não distribuído. Aceita.
11. Q: Corrigir as lacunas do pacote neste ciclo, com a imagem do `act` declarada flutuante?
    A: Sim, correção completa com a ressalva aceita. Aceita.
12. Q: Manter `2.1.0`, sem bump e sem tag, e confirmar os não-objetivos?
    A: Sim, lista inteira. Aceita.

**Decisões**
- D151: `core/dependencies.md` é o dono único da regra de dependências; `core/README.md` o indexa e os documentos que tocam o tema apontam para ele sem repetir a regra. — motivo: um dono por regra (D66); o tema atravessa build, runtime, CI, ambiente, licença e assets, e nenhum documento atual é o lugar natural.
- D152: A lista de dependências é fechada em nove classes: (1) biblioteca/pacote direto; (2) linguagem, runtime e build tool; (3) comando de sistema/utilitário de SO usado por script, Makefile ou CLI; (4) serviço/infraestrutura; (5) imagem de container/base e de runner; (6) action de CI; (7) serviço externo/rede; (8) asset com licença; (9) ferramenta do agente. Chaves de ambiente e segredos ficam fora: são contrato (D57) e pertencem a `environment.md`. — motivo: cada classe tem uma forma nativa diferente de declaração; "dependência" aberta impediria dizer "não está declarado".
- D153: "Declarada" exige rastreabilidade bidirecional — todo uso aponta para uma entrada no inventário e para uma declaração nativa; toda entrada aponta para um uso real —, com declaração antes do primeiro uso e no mesmo change; remover o uso remove a entrada. Órfão em qualquer lado é defeito. — motivo: é o teste objetivo da regra; sem os dois sentidos, o inventário vira lista decorativa ou o uso fica invisível.
- D154: O inventário é `docs/dependencies.md`, um arquivo em inglês, fora da paridade `en`/`pt-BR`, obrigatório quando o projeto tem qualquer dependência; a versão canônica continua no arquivo nativo e o inventário aponta para chave e caminho. `docs/human_guide/<lang>/installation.md` resume e linka. — motivo: "extremamente explícito" exige um lugar único de auditoria; a paridade duplicaria um registro técnico e já existe para o conteúdo humano.
- D155: O uso de algo não declarado é gate: o agente para antes de usar e declara no mesmo change. "Está instalado na máquina", "funciona sem declarar" e "depois eu documento" não são permissão; o change está incompleto até a declaração existir. — motivo: é o coração do pedido; declarar depois é exatamente a dependência silenciosa que se quer eliminar.
- D156: Toda dependência nova, de qualquer classe, exige "sim" explícito do usuário **antes** da instalação; o registro é `Approved-by: <nome>, <data>` no corpo do commit e a data na entrada do inventário. Atualização dentro da faixa já declarada não exige aprovação, mas é `build:` e entra no mesmo change; mudar a faixa (major) ou remover algo que é contrato exige, e mudança de contrato segue D58. — motivo: a regra global do ambiente já diz "não adicione dependência sem perguntar"; ela precisa existir no pacote e valer para qualquer classe, não só biblioteca.
- D157: O lockfile é a declaração das dependências transitivas; o inventário lista apenas as diretas. Toda mudança de lockfile é revisada, e uma transitiva nova com licença incompatível bloqueia o change. — motivo: enumerar centenas de transitivas duplica o lockfile e apodrece; ignorar o lockfile é o silêncio.
- D158: Política de versão por classe: biblioteca com versão exata e lockfile (faixa só em biblioteca publicada, justificada); runtime/toolchain em arquivo único com versão exata; comando de sistema com versão mínima declarada e checada, ou instalação pinada com checksum; imagem de container por digest, com a tag em comentário; action por SHA completo com a versão em comentário; serviço externo por endpoint/contrato versionado; asset com origem, versão/commit e licença. — motivo: cada classe flutua de um jeito; `latest`, `*`, `^` e `apt-get install` sem versão são as quatro formas de dependência silenciosa a proibir.
- D159: A versão é declarada uma única vez e lida por local e CI; nenhuma versão é repetida em YAML, README ou script, e divergência entre instalado e declarado é falha, não aviso. — motivo: hoje o `shfmt` 3.14.1 existe só no `ci.yml` e o desenvolvedor usa o que estiver na máquina; há duas verdades e nenhuma é a do desenvolvedor.
- D160: O pacote ganha `make deps-check`, que valida o próprio inventário; o script não é distribuído aos consumidores, que recebem a regra e a Definition of Done. Sem comando novo no `aii`. — motivo: "extremamente explícito" pede dente, mas um checker genérico de stack arbitrária vira projeto paralelo e arquivo gerenciado novo (precedente D72).
- D161: O pacote corrige as próprias declarações neste ciclo: inventário em `docs/dependencies.md`, utilitários de runtime completos, arquivo único de versões lido pelo `ci.yml`, `make deps-check` e testes do checker. A imagem `catthehacker/ubuntu:act-latest` continua flutuante, **declarada como flutuante por decisão**, porque pinar por digest obrigaria a editar `tests/ci-local.bats:100` (D56) e `ACT_IMAGE` já é o override. — motivo: uma regra que o pacote viola perde autoridade (D106); declarar a flutuação é diferente de escondê-la.
- D162: A entrega permanece em `2.1.0`, sem bump e sem tag. Não-objetivos: SBOM; scanner de CVE ou de licença; configurar Dependabot/Renovate no pacote; vendorizar dependências; registry privado; comando novo no `aii`; mudança no formato do lock; distribuir o checker; migrar consumidores em massa; pinar a imagem do `act` por digest; bump para 2.2.0. — motivo: a versão segue aberta (D111, D123) e as portas adjacentes diluem o ciclo.

**Adiado**
- Esquema exato do inventário, matriz classe → declaração nativa, formato do arquivo único de versões do pacote, ciclo de vida (adicionar/atualizar/remover/depreciar), licença e rede por entrada, ferramentas do agente, assets × `TOKENS.md`, layout de `docs/` e fronteira de implementação — Rodada 2.
- Critérios de aceitação, riscos, premissas e aprovação — Rodada 3.

---

## Rodada 2 — Procedimento, inventário e verificação

**Data:** 2026-12-09

**Perguntas**
13. Q: Confirmar as oito colunas do inventário, sem coluna de versão?
    A: Sim. Aceita.
14. Q: `Scope` em lista e `Network` em valor único?
    A: Sim, com `Network` declarando o pior caso. Aceita.
15. Q: Ciclo de vida sem estado `deprecated`?
    A: Sim. Aceita.
16. Q: Licença obrigatória com `n/a (OS-provided)` e `n/a (not redistributed)`?
    A: Sim. Aceita.
17. Q: `tools.txt` como fonte única do pacote, com `scripts/install-tools.sh` e `make deps-check`?
    A: Sim. Aceita.
18. Q: `make deps-check` com as cinco asserções, offline e sem Docker?
    A: Sim. Aceita.
19. Q: Inventário como registro único de ferramentas do agente e assets; MCP fora do repositório?
    A: Sim. Aceita.
20. Q: `documentation.md` permite `docs/dependencies.md`; o `aii` não instala; convergência no próximo toque?
    A: Sim. Aceita.
21. Q: Declarar cada utilitário do pacote por nome?
    A: Sim, com a nota de provedor do SO. Aceita.
22. Q: Confirmar DoD e proibições, com o item de anúncio antes da instalação?
    A: Sim. Aceita.

**Decisões**
- D163: O inventário tem oito colunas — `Name`, `Class`, `Scope`, `Declared in`, `Purpose`, `License`, `Network`, `Approved` —, uma linha por dependência direta, ordenada por classe e nome. Sem coluna de versão: `Declared in` aponta arquivo e chave. A coluna `Approved` aceita `pre-existing` na auditoria inicial e, fora dela, `<data> <nome>`. — motivo: a versão duplicada é a primeira coisa que diverge; `Declared in` é verificável pelo checker.
- D164: `Scope` é lista separada por vírgula quando a dependência serve a mais de um papel (`runtime`, `build`, `test`, `ci`, `dev`); `Network` é valor único e declara o pior caso (`runtime` > `install` > `none`). — motivo: esconder que `git` é runtime e ferramenta de desenvolvimento é a omissão que a regra existe para impedir.
- D165: Não existe estado `deprecated` no inventário: adicionar é entrada + declaração nativa + aprovação no mesmo commit; atualizar dentro da faixa é o mesmo commit sem aprovação; remover apaga entrada e declaração nativa no mesmo commit, com `build(deps): remove X`. — motivo: um estado intermediário vira linha morta; a intenção de remover vive no commit ou na issue.
- D166: `License` é obrigatória em toda linha, com SPDX real para biblioteca e asset e `n/a (OS-provided)` ou `n/a (not redistributed)` quando aplicável; fonte e ícone redistribuídos exigem também origem e arquivo de licença (D130, D140). — motivo: licença vazia é a pergunta que ninguém fez; `n/a` nomeado é resposta auditável.
- D167: O pacote tem `tools.txt` na raiz no formato `nome <versão-mínima> [url sha256]`; `scripts/install-tools.sh` o lê e instala o que o projeto instala; `make deps-check` compara o instalado com o declarado. `bats`, `shellcheck` e `shfmt` entram nele; `act` e Docker ficam no inventário como opcionais checados só quando presentes. — motivo: é o único formato que carrega versão e checksum juntos; `.tool-versions` não tem onde guardar sha256 e a tabela Markdown não é fonte de máquina.
- D168: `make deps-check` verifica, offline e sem Docker: inventário presente e com as oito colunas; todo executável citado em `bin/`, `scripts/` e `Makefile` declarado; toda ferramenta de `tools.txt` instalada e na versão; nenhum `@vN` de terceiro ou `:latest` sem marca `allow-floating`; todo `Declared in` resolvendo para arquivo e chave. O alvo roda no CI no job `Lint`, depois da instalação das ferramentas, e falha nomeando arquivo e linha. — motivo: é o máximo verificável sem inventar semântica de stack; CVE, licença e comportamento seriam outro produto.
- D169: O inventário é o registro único também para ferramentas do agente e assets com licença; `TOKENS.md` e `licensing.md` apontam para ele. Ferramenta do agente é sempre `Scope: dev` e opcional; configuração de MCP fica fora do repositório e nunca versionada com token. — motivo: evita uma segunda lista de licenças e transforma "tem MCP?" em dependência declarada.
- D170: `core/documentation.md` passa a permitir `docs/dependencies.md` (arquivo, inglês, fora da paridade) no layout e na DoD; o `aii` não instala o arquivo; cada consumidor cria o seu no próximo toque material, sem migração em massa. — motivo: o arquivo é do projeto; instalá-lo exigiria mudar o CLI e o lock.
- D171: Os utilitários do pacote são declarados por nome — `sh`, `git`, `sha256sum`, `diff`, `awk`, `sed`, `head`, `paste`, `tr`, `mktemp`, `cat`, `rm`, `mkdir`, `cp`, `mv` —, com a nota de que vêm do SO (POSIX/coreutils/util-linux). — motivo: "utilitários POSIX" não diz a quem usa Alpine ou BusyBox que `awk` e `sed` são exigidos.
- D172: A DoD exige inventário atualizado, declaração nativa no mesmo change, aprovação registrada, versão da fonte única, `deps-check` verde, `human_guide` linkando o inventário e licença/origem do asset registradas; o item de anúncio ao usuário **antes** da instalação entra na DoD. Proibições: instalar antes de aprovar; declarar depois de usar; repetir versão em dois lugares; faixa aberta em runtime; transitiva fora do lockfile; ferramenta do agente como requisito; `latest`/`@vN`/`apt-get` sem versão sem desvio aprovado. — motivo: a DoD é o que o agente lê antes de encerrar; sem o anúncio, a porta da instalação silenciosa fica aberta.
- D173: Para consumidores, a fonte única de versão é o arquivo nativo da stack (`.nvmrc`, `.python-version`, `.tool-versions`, `global.json`); `tools.txt` é a implementação do pacote, que não tem manifesto de linguagem. — motivo: a regra não inventa formato onde o ecossistema já tem um; o pacote é a exceção declarada.
- D174: Matriz de declaração nativa por classe: (1) biblioteca → manifesto + lockfile; (2) runtime/toolchain → arquivo único da stack; (3) comando de sistema → `tools.txt` do projeto ou lista de pré-requisitos verificada; (4) serviço → compose/`Dockerfile`/config + inventário; (5) imagem → `Dockerfile`/workflow por digest + inventário; (6) action → workflow por SHA + inventário; (7) serviço externo → inventário + endpoint versionado; (8) asset → inventário com SPDX e origem + arquivo de licença; (9) ferramenta do agente → inventário, `Scope: dev`. — motivo: consolida D152, D158, D163 e D167 numa regra única; cada classe tem exatamente uma declaração canônica e o inventário aponta para ela.

**Adiado**
- Requisitos, critérios de aceitação, riscos, premissas e aprovação — Rodada 3.

---

## Rodada 3 — Confirmação

**Data:** 2026-12-09

**Perguntas**
23. Q: Aprova o `docs/spec/SPEC.md` completo, com R69–R87, AC-82–AC-100 e D151–D174?
    A: Aprovado.
24. Q: Confirma os riscos e as questões em aberto como estão registrados?
    A: Sim.
25. Q: Confirma a entrega em `2.1.0`, sem bump e sem tag `v2.1.0`?
    A: Sim.
26. Q: Confirma que nenhum teste existente é editado; se o build precisar, para e pede autorização (D56)?
    A: Sim.
27. Q: Confirma a fronteira de execução — arquivos alterados, não alterados, verificação e proibições?
    A: Sim.
28. Q: Autoriza o handoff para `lead`/`build` a partir da spec aprovada?
    A: Sim.

**Decisões**
- D175: O `SPEC.md` do ciclo v7 está aprovado; a implementação pode começar a partir dele. — motivo: confirmação explícita do usuário sobre o texto integral, incluindo requisitos, critérios de aceitação, riscos e questões em aberto.

**Adiado**
- Implementação de `core/dependencies.md`, `core/README.md`, `core/documentation.md`, `core/ci-cd.md`, `core/licensing.md`, `core/environment.md`, `core/design.md`, `core/figma.md`, `docs/dependencies.md`, `tools.txt`, `scripts/install-tools.sh`, `scripts/deps-check.sh`, `Makefile`, `.github/workflows/ci.yml`, `README.md`, `docs/human_guide/{en,pt-BR}/installation.md` e `tests/dependencies.bats` — `lead`/`build`.
- Piso mínimo real de `bats` e `shellcheck` em `tools.txt` — decisão do build na implementação.
- Tag `v2.1.0` — pendente de pedido explícito (D111, D123).

---

## Aprovação (v7)

**Data:** 2026-12-09

O usuário aprovou o texto integral da regra de dependências explícitas: dono único, nove classes, rastreabilidade bidirecional, gate, aprovação prévia, ciclo de vida, licença, política de versão, transitivas, fonte única, checker, inventário do pacote, utilitários por nome e DoD. A entrega permanece em `2.1.0`, sem bump e sem tag. Status marcado como aprovado; kickoff do ciclo v7 encerrado.

**Autorização de testes:** nenhum teste existente é editado neste ciclo. O único arquivo de teste novo é `tests/dependencies.bats`. Se o build precisar alterar qualquer teste existente, incluindo `tests/ci-local.bats`, deve parar e pedir autorização (D56).

## Fronteira de execução (para o build)

- Criados: `core/dependencies.md`, `docs/dependencies.md`, `tools.txt`, `scripts/install-tools.sh`, `scripts/deps-check.sh`, `tests/dependencies.bats`.
- Alterados: `core/README.md`, `core/documentation.md`, `core/ci-cd.md`, `core/licensing.md`, `core/environment.md`, `core/design.md`, `core/figma.md`, `Makefile`, `.github/workflows/ci.yml`, `README.md`, `docs/human_guide/{en,pt-BR}/installation.md`.
- Não alterados: `bin/aii`, `.ai-instructions.lock`, formato do lock, `VERSION` (permanece `2.1.0`), nenhuma tag, nenhum teste existente.
- Verificação: `make lint`, `make test`, `make docs` e `make deps-check` verdes; YAML do `ci.yml` válido e `actionlint` limpo quando disponível; a imagem `catthehacker/ubuntu:act-latest` permanece flutuante e declarada com `allow-floating`; nenhum pull nem execução de Docker no `deps-check`.
- Proibido: editar teste existente sem autorização (D56); instalar dependência sem aprovação; declarar depois de usar; repetir versão em dois lugares; pinar a imagem do `act` por digest neste ciclo; criar tag; mudar `bin/aii` ou o lock; distribuir `tools.txt`, `install-tools.sh` ou `deps-check.sh`.

## Premissas do ciclo v7

- `bats` e `shellcheck` aceitam comparação de versão mínima; o piso real é fixado no build e registrado em `tools.txt`. — validar na implementação.
- `shfmt` continua instalado por URL e sha256, agora declarado em `tools.txt` em vez do YAML. — validar no CI.
- O `docs-check` continua sem validar os links de `docs/dependencies.md`; `Declared in` é verificado pelo `deps-check`. — limitação registrada.
- A imagem `act-latest` continua sendo o padrão e o `tests/ci-local.bats:100` não é editado. — confirmado por D161.
- Consumidores adotam o inventário no próximo toque material, sem migração em massa. — confirmado por D170.
- Nenhum scanner de CVE, licença ou SBOM é executado pela regra; licença é declaração, não verificação automática. — confirmado por D162.

# Ciclo v8 — Módulos em vez de linguagens

## Pedido

**Data:** 2026-12-09

`--module` no lugar de `--lang`. A pasta `languages/` desaparece e entra `modules/`, para abarcar coisas mais abstratas que uma linguagem — um módulo `android`, por exemplo, é plataforma, não linguagem.

## Estado observado (fatos verificados no repositório)

**CLI — `bin/aii`**
- `:32-33` a ajuda anuncia `--lang L` em `install` e `update`.
- `:70-72` `is_lang()` valida o identificador com `^[a-z0-9-]+$`; a regra já aceitaria `android`, `android-compose` e similares.
- `:89` `validate_lock_path` aceita exatamente `core/<arquivo>.md` e `languages/<mod>/INSTRUCTIONS.md`; qualquer outro caminho no lock sai 5.
- `:146` `tag_managed_files` monta `languages/<mod>/INSTRUCTIONS.md` e só inclui o arquivo se ele existir na árvore da tag.
- `:204` `lock_modules` já valida a chave `module=`; `:230` já grava `module=%s`. **O formato do lock já diz "module"** — não há nada a renomear nele.
- `:333-335` `validate_modules_exist` sai 2 com `invalid language module` / `unknown language module` e confere `<tag>:languages/<mod>/INSTRUCTIONS.md`.
- `:414-417` e `:495-498` são os dois parse de `--lang`, um em `install` e um em `update`.
- `:974-975` `promote --include-new` só aceita caminho novo em `core/*` ou `languages/*`, e a mensagem de erro nomeia as duas pastas.
- `:729-738` `do_update` **já remove**, de forma atômica, todo arquivo gerenciado do lock antigo que não está no conjunto novo; com `--force`, grava `.bak` antes (`:687-699`). A troca de pasta em `update` não exige código novo de remoção.

**Testes — edição exige autorização prévia (D56)**
- `tests/install.bats:20,31,51,55,75-91,148-155` usam `--lang`, o caminho `languages/java` e nomes de teste com `--lang`.
- `tests/java.bats:6,15` leem `languages/java/INSTRUCTIONS.md`.
- `tests/helpers.bash:27` copia `languages` para o pack falso.
- Nenhum teste verifica o texto da ajuda; `grep 'Usage:'` em `tests/` não retorna nada.

**Regra, documentação e pacote**
- `AGENTS.md:8` — "Language modules: [languages/](languages/)".
- `README.md:27` — exemplo `aii install ... --lang java`.
- `core/README.md:29-30` — seção `## LANGUAGE MODULES`, dona da regra: "A language module adds rules for one stack... `languages/<language>/INSTRUCTIONS.md`".
- `core/design.md:4,41` — "the language module defines the concrete shape of a type".
- `docs/human_guide/en/README.md:18,61` e `pt-BR/README.md:18,61`; `en/installation.md:43,46,51` e `pt-BR/installation.md:43,46,51`; `en/usage.md:28,34,35,43,77,139,142` e `pt-BR/usage.md` nas mesmas linhas. Paridade `en`/`pt-BR` é obrigatória.
- `docs/dependencies.md` e `core/dependencies.md` não citam `languages/`.

**Spec**
- `SPEC.md:727` (AC-12), `:736` (AC-21), `:742` (AC-27), `:160` (conteúdo mínimo do módulo Java), `:865` (D18), `:526` (árvore do repositório), `:29` (caso de uso), `:59` (objetivo), `:121` (MVP), `:543-554` (Módulo Java e "Depois").
- `Kickoff.md` tem 14 menções históricas a `languages/` e `--lang` (D18, D20, D50, D99…). O log é append-only: elas permanecem como registro do que foi decidido à época.

**Versão — correção de fato**
- `VERSION` = `2.1.0`.
- As tags `v1.0.0`, `v2.0.0` e **`v2.1.0` existem** em `.git/refs/tags`; o reflog de `main` mostra o commit `chore(release): v2.1.0`. O SPEC (`AC-43`, `AC-55`, `AC-65`, `AC-99`) e o Kickoff (D111, D123, D162) tratam a `v2.1.0` como pendente — premissa vencida.
- `v2.0.0` e `v2.1.0` são tags anotadas (a ref aponta para um objeto de tag, por isso o SHA difere do commit da release); `v1.0.0` é leve, como D44 registra. O alvo de uma tag anotada não é legível sem `git`; o usuário confirma que `v2.1.0` contém o conteúdo de v4, v5, v6 e v7.
- Consequência pela D38: renomear `--lang` e o caminho gerenciado é *breaking* contra uma versão já publicada.

## Limite deste ciclo

Este ciclo escreve apenas `docs/spec/SPEC.md` e `docs/spec/Kickoff.md`. `bin/aii`, `tests/`, `AGENTS.md`, `README.md`, `core/README.md`, `core/design.md`, o `human_guide` e o `VERSION` são implementados por `lead`/`build` a partir da spec aprovada. Nenhum teste existente é editado sem autorização explícita (D56); como a renomeação de flag e caminho é contrato de comando (D57/D58), o commit exige `!` e `BREAKING CHANGE`.

## Premissas estabelecidas pelo usuário

**Data:** 2026-12-09

O enquadramento do ciclo foi corrigido pelo usuário, como premissa, antes das respostas da Rodada 1:

- A tag `v2.1.0` já existe, já foi enviada para o remote e o ciclo de desenvolvimento dela está fechado e concluído na prática.

Consequências registradas:

- A `2.1.0` não recebe mais conteúdo. A renomeação entra em uma release nova; a tag publicada é imutável (D44, D147) e não é refeita.
- Todo consumidor instalado em `v1.0.0`, `v2.0.0` ou `v2.1.0` tem `languages/<mod>/INSTRUCTIONS.md` no lock e precisa continuar funcionando. O caminho legado no `validate_lock_path` (pergunta 4) deixa de ser opcional e passa a ser requisito de migração.
- Pela D38, "contrato de comando alterado" é *breaking*: a release nova é major — `3.0.0` —, salvo a alternativa de manter `--lang` como alias depreciado e entregar em `2.2.0`.
- O SPEC deixa de afirmar "tag `v2.1.0` pendente" e "`VERSION` permanece 2.1.0". O pacote passa a ter uma release publicada e a próxima é a primeira que contém a renomeação.
- Como o projeto é publicado, mudança de contrato exige nota de migração no `docs/human_guide` nos dois idiomas (D58), além do `!` e do `BREAKING CHANGE` no commit.
- O conteúdo dos ciclos v4, v5, v6 e v7 está **na tag `v2.1.0`**, commitado e publicado — confirmado pelo usuário. Não há conteúdo pendente para a release nova além do próprio ciclo v8, e a tag não é movida.

**Decisões**
- D176: A `v2.1.0` é release publicada, imutável e encerrada; o ciclo v8 não a altera e entrega em versão posterior. — motivo: premissa estabelecida pelo usuário; tag publicada não se move (D44, D147).

---

## Rodada 1 — Contrato, migração e versão

**Data:** 2026-12-09

**Perguntas e respostas**

1. Q: `--lang` some ou vira alias?
   A: Remoção limpa. `--module` é o único nome; `--lang` sai 2 com `unknown option: --lang (use --module)`. Release major.
2. Q: Forma do módulo na pasta?
   A: `modules/<nome>/INSTRUCTIONS.md`, um arquivo por módulo, id `^[a-z0-9-]+$`.
3. Q: O que "módulo" significa na regra?
   A: Regras para uma stack — linguagem, plataforma (`android`), runtime ou combinação. `## MODULES` em `core/README.md`, "the module for the stack" em `core/design.md`. Nenhum módulo novo neste ciclo.
4. Q: O lock antigo com `languages/` continua legível?
   A: Sim, somente leitura; o `aii` só escreve `modules/`.
   Comentário do usuário: "manter a pasta /languages existindo no projeto não pode conflitar ao mudar as regras de /module/java?" — esclarecido: o aceite é do **caminho no lock**, não da pasta. A árvore da 3.0.0 não tem `languages/`; a pasta só existe em tag ≤ v2.1.0 e em repositório instalado por ela, e o `update` a substitui de uma vez. Não há duas regras de `java` convivendo.
5. Q: Migração no `update`?
   A: Usar o comportamento atual — instala `modules/`, regrava o lock, apaga o `languages/<mod>/INSTRUCTIONS.md` não modificado. Modificado → `conflict:` e exit 3; `--force` → `.bak`.
   Comentário do usuário: "parece que o CLI vai apagar /languages dos projetos ao atualizar, acho que é o recomendável" — confirmado, com dois limites: apaga só arquivo registrado no lock antigo e não modificado, e poda o diretório vazio com `rmdir`, nunca `rm -rf`, sem tocar em conteúdo não gerenciado.
6. Q: Tags antigas seguem instaláveis?
   A: Fallback `modules/` → `languages/`, com `modules/` vencendo quando houver os dois.
7. Q: Versão?
   A: `3.0.0` — a renomeação quebra compatibilidade com a `v2.1.0` publicada.
8. Q: Autorização de testes (D56)?
   A: Renomeação em `tests/install.bats`, `tests/java.bats` e `tests/helpers.bash` mais um caso novo em `tests/cli.bats`; nenhuma asserção afrouxada; `Approved-by`, `!` e `BREAKING CHANGE`.
9. Q: Onde o texto muda?
   A: Varredura completa nos dez arquivos, `en`/`pt-BR` no mesmo commit.
10. Q: O que muda no SPEC?
    A: Reescrita coerente — ACs atuais corrigidos, ACs novos, árvore, "Depois" e cabeçalho.
11. Q: Release no ciclo?
    A: Release separada (D147); o ciclo não toca `VERSION`. "Trabalhar com a v3" significa a versão especificada e o alvo do corte, não o corte dentro da entrega.

Comentário do usuário sobre a 7: "vamos trabalhar com a v3, já que é uma decisão que quebra compatibilidade com a versão anterior".

**Decisões**
- D177: `--module` substitui `--lang` sem alias. `--lang` cai em `--*` e sai 2 com `unknown option: --lang (use --module)`. — motivo: o pedido é troca, não convivência; duas grafias custam ajuda, parse, teste e doc em dobro, e a troca já é major pela D38.
- D178: O módulo é `modules/<nome>/INSTRUCTIONS.md`, um arquivo por módulo, identificador `^[a-z0-9-]+$` (`java`, `android`, `android-compose`). — motivo: mantém o contrato do lock e a função de montagem de caminho; a regex atual já aceita nome de plataforma.
- D179: Módulo passa a significar regras para uma stack — linguagem, plataforma, runtime ou combinação. `core/README.md` ganha `## MODULES` e `core/design.md` fala de "the module for the stack". Nenhum módulo novo é distribuído. — motivo: sem essa definição a pasta `modules/` fica sem justificativa; `android` é exemplo de identificador, não conteúdo a escrever.
- D180: `validate_lock_path` aceita `languages/<mod>/INSTRUCTIONS.md` como caminho legado **de leitura**; a escrita é sempre `modules/`. — motivo: todo repositório instalado por v1.0.0–v2.1.0 tem esse caminho no lock, e sem o aceite `check`, `diff`, `status` e `update` saem 5 antes de qualquer migração.
- D181: A migração usa o comportamento que o `do_update` já tem — instala `modules/`, regrava o lock, remove o arquivo legado não modificado, conflita quando modificado e grava `.bak` com `--force` — e ganha a poda do diretório vazio com `rmdir`, sem `-r`. — motivo: o mecanismo atômico já existe e já protege conteúdo modificado; sem a poda a pasta `languages/` permaneceria vazia e visível.
- D182: `tag_managed_files` e `validate_modules_exist` procuram `modules/` e, quando a tag não tem, `languages/`; com os dois, `modules/` vence. — motivo: AC-34 exige `v1.0.0` instalável, e fixar uma versão antiga continua sendo operação válida.
- D183: A entrega é `3.0.0`, major pela D38, com nota de migração no `human_guide` nos dois idiomas. — motivo: contrato de comando alterado contra release publicada; o número é a única forma de o consumidor saber que atualizar não é seguro.
- D184: Autorizada a edição de `tests/install.bats`, `tests/java.bats` e `tests/helpers.bash` (flag, caminho e nomes de teste) e o acréscimo de um caso em `tests/cli.bats` para `--module` e `--lang`. Nenhuma asserção é afrouxada; mudança de semântica para e pede autorização nova. — motivo: D56; a renomeação não acontece sem editar teste, e o caso novo é a única prova de que `--lang` morreu com mensagem.
- D185: A varredura cobre `AGENTS.md`, `README.md`, `core/README.md`, `core/design.md` e os seis arquivos do `human_guide`, em paridade e no mesmo commit; zero `languages/` ou `--lang` fora do Kickoff histórico. — motivo: texto que ensina flag inexistente é o defeito mais caro de encontrar depois; paridade já é verificada por `make docs`.
- D186: O ciclo não toca `VERSION` nem cria tag; a 3.0.0 é cortada depois, nos três atos da D147. — motivo: um ato de publicação por vez, e a D147 proíbe misturar `chore(release)` com feature.
- D187: O SPEC é reescrito de forma coerente — AC-12/21/27 passam a `--module`/`modules/`, ACs novos cobrem flag, caminho, legado, migração, tags antigas e versão, e o cabeçalho, a árvore e "Depois" são corrigidos. — motivo: SPEC contraditório vira bug no build; marcar AC como superseded duplicaria lista sem ganho.

**Adiado**
- Implementação em `bin/aii`, `modules/`, testes, `core/` e `human_guide` — `lead`/`build`.
- Corte da `v3.0.0` (`VERSION`, `chore(release)`, tag anotada, push) — pedido explícito (D147, D186).
- Verificação mecânica da ausência de `languages/`/`--lang` no `docs-check` — questão em aberto.
- Conteúdo de um futuro módulo `android` e seu marcador de detecção — primeiro projeto Android.

---

## Rodada 2 — Confirmação do SPEC

**Data:** 2026-12-09

**Pergunta e resposta**

1. Q: O SPEC do ciclo v8 está pronto para aprovação — R88–R97, AC-101–AC-115, D176–D187, riscos, questões em aberto, versão e fronteira de execução — e libera a implementação?
   A: "Aprovo."

**Fronteira de execução aprovada**

- **Pode alterar:** `bin/aii`; `modules/java/INSTRUCTIONS.md` (movido de `languages/java/INSTRUCTIONS.md`, conteúdo idêntico); `tests/install.bats`, `tests/java.bats`, `tests/helpers.bash` e um caso novo em `tests/cli.bats`; `AGENTS.md`, `README.md`; `core/README.md`, `core/design.md`; os seis arquivos de `docs/human_guide/{en,pt-BR}/{README,installation,usage}.md`.
- **Não pode alterar:** `VERSION`; qualquer tag; `tests/docs-check.sh`, `tests/ci-local.bats`, `tests/dependencies.bats`; `docs/dependencies.md`; qualquer `core/*.md` fora de `README.md` e `design.md`; `scripts/`; `Makefile`; `.github/workflows/`.
- **Nenhuma asserção existente pode ser afrouxada.** Mudança de semântica num teste existente para e pede autorização nova (D56, D184).
- **Verificação obrigatória:** `make lint`, `make test`, `make docs` e `make deps-check` verdes; `grep` sem `languages/` nem `--lang` fora deste `Kickoff.md`; `git tag --list 'v3.0.0'` vazio.
- **Commit:** `!` no cabeçalho, `BREAKING CHANGE: --lang replaced by --module; languages/ replaced by modules/` no corpo e `Approved-by: George, 2026-12-09`.
- **Fora de escopo:** o corte da `v3.0.0` (`VERSION`, `chore(release)`, tag anotada, push) é ato separado (D147, D186).

**Decisão**
- D188: O SPEC do ciclo v8 foi aprovado pelo usuário em 2026-12-09 e a implementação está liberada dentro da fronteira acima. — motivo: fim do kickoff; a fronteira de execução está declarada e nada fica silenciosamente assumido.

---

**Fim do ciclo de especificação v8.** A implementação é do `lead`/`build`, a partir de `docs/spec/SPEC.md`.

---

## Emenda — AC-101 e AC-111

**Data:** 2026-12-09

Duas contradições apareceram na leitura de implementação e foram corrigidas antes de qualquer código:

1. AC-101 dizia que `bin/aii` não contém `languages/`, mas R91/D180 exige que ele aceite `languages/<mod>/INSTRUCTIONS.md` na leitura do lock legado e D182 exige o fallback de árvore de tag. As duas coisas não cabem juntas.
2. AC-111 exigia zero `--lang` nos seis arquivos do `human_guide`, mas AC-110 exige uma nota de migração que explique justamente que `--lang` não existe mais.

Também ficou explícito o texto da mensagem: `--lang java` sai 2 com `unknown option: --lang (use --module)` — literal, para o teste poder asseverar.

**Decisão**
- D189: AC-101 passa a exigir que `bin/aii` não tenha `is_lang` nem trate `--lang` como opção, com `languages/` presente somente onde D180 manda (leitura do lock e fallback de tag) e a única menção a `--lang` sendo a mensagem de erro; AC-111 passa a exigir zero ocorrências em `AGENTS.md`, `README.md`, `core/README.md` e `core/design.md`, e nos guias só a nota de migração. — motivo: a proibição é sobre uso e caminho de escrita, não sobre a string; sem a correção, a implementação teria de violar R91 ou AC-110.

---

## Emenda 2 — `rmdir`, inventário e teste de migração

**Data:** 2026-12-09

Durante a implementação apareceram dois efeitos colaterais que a spec não previa:

1. A poda da D181 usa `rmdir`, e o `deps-check` do próprio pacote recusa qualquer executável usado em `bin/aii` que não esteja em `docs/dependencies.md`. `make deps-check` saía 1 com `bin/aii:751: rmdir is used but not declared`, e o único teste vermelho era o que roda o checker no repositório real.
2. Os AC-104–AC-107 e AC-115 exigem um repositório e uma tag com `languages/`, mas `tests/helpers.bash` passa a montar o pack falso a partir de `modules/`. Nenhum teste existente constrói pack legado, e editar um deles exigiria autorização nova.

**Pergunta e resposta**

1. Q: Declarar `rmdir` no inventário, trocar por `rm -d`, ou outra saída?
   A: "A: declarar rmdir."

**Decisões**
- D190: Autorizado o arquivo novo `tests/modules.bats`, autocontido e sem Docker ou rede, com pack falso próprio — um tag com `languages/` e outro com `modules/` —, cobrindo lock legado, migração com poda, conflito, fallback de tag e conteúdo não gerenciado. — motivo: arquivo novo não edita nem afrouxa teste existente, e sem ele os ACs de migração ficariam só na revisão manual.
- D191: `rmdir` entra em `docs/dependencies.md` como `3. System command`, escopo `runtime`, `Declared in: README.md:Runtime utilities`, licença `n/a (OS-provided)`, rede `none`, e passa a ser citado nas listas de utilitários do `README.md`, das duas páginas de instalação e das duas enumerações do SPEC. — motivo: a poda da D181 precisa de `rmdir`; `rm -d` é extensão não-POSIX e trocaria uma linha de inventário por um desvio silencioso da spec; a regra de dependências exige declarar o que o CLI executa.

---

## Corte da release — 3.0.0

**Data:** 2026-12-09

**Pedido do usuário:** "Commite e mude a versão para v3, pode criar a tag. Pushs eu faço."

Os três atos da D147 foram executados nesta ordem: commit de implementação, `chore(release): v3.0.0` alterando somente `VERSION`, e tag anotada `v3.0.0` nesse commit. O push não foi feito — fica com o usuário, junto do `git push origin v3.0.0`.

**Decisão**
- D192: O corte da `3.0.0` foi autorizado explicitamente e executado em três atos, sem push. — motivo: D147 exige pedido explícito para cada ato do corte, e a publicação continua sendo ato do dono do repositório.

---

