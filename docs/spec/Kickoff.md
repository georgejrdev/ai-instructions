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
