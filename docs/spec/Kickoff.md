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
