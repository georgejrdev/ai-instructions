# AI Instructions — Especificação

**Status:** aprovado
**Última atualização:** 2026-11-28

## 1. Problema

Instruções para agentes de código são copiadas manualmente de projeto para projeto. As cópias derivam: cada repositório fica com uma versão diferente, correções não chegam aos demais e não há como saber qual versão está instalada. Quando alguém edita uma cópia local, a alteração se perde na próxima atualização ou permanece invisível para os outros projetos.

Hoje este diretório é um conjunto de documentos Markdown sem versionamento, sem instalação e sem verificação de divergência.

## 2. Usuários e casos de uso

**Usuário primário:** um desenvolvedor solo que trabalha em 5–15 repositórios locais com agentes de código, em Linux, principalmente em Java.

Casos de uso:
- Instalar o pacote em um repositório novo com um comando, sem copiar arquivos à mão.
- Descobrir quais repositórios têm cópia, em qual versão e se algum arquivo foi alterado.
- Ver o diff de um arquivo alterado contra a versão que foi instalada.
- Resolver a alteração: restaurar do pacote, promover ao pacote ou ignorar naquela execução.
- Atualizar um repositório para uma versão explícita, sem perder trabalho local.
- Adicionar as regras de Java sem carregar regras de outras linguagens.

## 3. Objetivos

- Instalar e atualizar com um comando, sem edição manual.
- Detectar divergência por hash e explicá-la com diff contra a base instalada.
- Permitir três decisões explícitas: restaurar, promover ou ignorar.
- Manter o núcleo agnóstico de stack e carregar o módulo Java apenas quando declarado.
- Preservar a descoberta: um agente que abre o repositório encontra as instruções em um clone normal.

## 4. Não-objetivos

- Não é runtime, plugin, extensão ou system prompt de agente.
- Não substitui linter, formatador, testes ou CI do repositório consumidor.
- Não gerencia credenciais, segredos ou permissões.
- Não hospeda a documentação de produto dos repositórios consumidores.
- Não migra cópias já existentes em outros projetos.
- Não publica em registry público nem mantém changelog público como requisito.
- Não faz merge automático de conteúdo Markdown.
- Não mantém registro global de repositórios instalados.

## 5. Escopo

### MVP
- Repositório git próprio com `main` e tags `vX.Y.Z`.
- Núcleo de instruções mantido (commits/branches, testes, CI/CD, documentação).
- Módulo Java inicial.
- CLI `bin/aii` em shell POSIX, inteiramente em inglês, com `init`, `install`, `update`, `check`, `diff`, `promote` e `status`, além de `--ignore` para suprimir divergência.
- Conteúdo vendorizado em `.ai-instructions/` e bloco gerenciado em `AGENTS.md`.
- Conjunto gerenciado no consumidor: `core/` (incluindo `core/README.md`) e os módulos declarados; `bin/`, `VERSION`, `docs/`, `tests/` e o `README.md` humano ficam no pacote.
- Documentação do pacote em inglês e `pt-BR` (`README.md` + `docs/for_peoples`).
- Lock com versão, origem, módulos e hash por arquivo, em formato de linhas.
- Diff de três vias e as três resoluções.
- Descoberta de cópias por varredura de raízes configuradas.
- Testes de shell, lint, CI e processo de release por tag.

### Estrutura do repositório

```text
/
├── README.md              # índice para agentes e humanos
├── VERSION                # 1.0.0
├── AGENTS.md              # descoberta do próprio pacote
├── bin/aii                # CLI em shell POSIX
├── core/
│   ├── README.md
│   ├── commits-and-branches.md
│   ├── written-tests.md
│   ├── ci-cd.md
│   └── documentation.md
├── languages/
│   └── java/INSTRUCTIONS.md
├── docs/
│   ├── for_peoples/{en,pt-BR}/
│   └── spec/
└── tests/                 # testes de shell
```

### Módulo Java

`languages/java/INSTRUCTIONS.md` contém exatamente três regras:

1. Todo projeto Java usa o groupId padrão `dev.georgejr`.
2. Todo projeto Java usa Maven; Gradle não é usado.
3. Java 21 é a versão padrão do projeto.

Nenhuma outra regra de stack entra no MVP. A detecção considera apenas `pom.xml`.

### Depois
- Módulos para outras linguagens.
- Regras adicionais de Java além das três do MVP.

## 6. Requisitos funcionais

| ID | Requisito | Prioridade |
| --- | --- | --- |
| R1 | Instalar o pacote em um repositório consumidor em um comando | must |
| R2 | Atualizar a instalação para uma versão explícita | must |
| R3 | Verificar por hash se os arquivos instalados divergem da versão registrada | must |
| R4 | Registrar versão, origem, módulos e hash de cada arquivo no consumidor | must |
| R5 | Expor as instruções por bloco gerenciado em `AGENTS.md`, sem edição manual | must |
| R6 | Mostrar diff unificado entre a base instalada e o arquivo local | must |
| R7 | Restaurar um arquivo alterado a partir da base | must |
| R8 | Promover arquivos alterados ao clone local do pacote, em branch e commit próprios | must |
| R9 | Suprimir a divergência apenas na execução corrente | must |
| R10 | Abortar a atualização inteira quando houver conflito, salvo `--force` com backup | must |
| R11 | Listar repositórios com cópia, versão e estado a partir de raízes configuradas | must |
| R12 | Instalar o módulo Java apenas quando declarado | must |
| R13 | Falhar com código de saída distinto por tipo de erro | must |
| R14 | Inicializar a configuração local com `pack_path` e `roots` | must |

## 7. Requisitos não-funcionais

- Linux, shell POSIX; sem dependência de runtime além de utilitários comuns (`sh`, `git`, `sha256sum`, `diff`).
- Instalação determinística: mesma versão e mesmos arquivos produzem o mesmo resultado.
- `check` e `diff` funcionam offline; apenas buscar versões novas exige rede.
- Instalar duas vezes a mesma versão não altera nenhum arquivo.
- Nenhum segredo, token ou credencial é gravado nos repositórios consumidores.
- Arquivos gerenciados não são editados no consumidor; o CLI é o único caminho de alteração.
- Atualização é atômica por repositório: ou todos os arquivos mudam, ou nenhum.
- Conteúdo do pacote em inglês; a conversa com o usuário segue o idioma dele.
- CLI, ajuda, mensagens de erro e saída em inglês.
- Lock em `.ai-instructions.lock`, legível por `sh` sem `jq`.
- Exit codes estáveis: 0 ok, 1 divergência, 2 uso, 3 conflito, 4 ambiente inválido, 5 integridade/rede.
- Nenhum comando destrutivo sem confirmação explícita: `--force` e `--adopt` são opt-in.
- SemVer: *breaking* = regra removida/renomeada, contrato de comando ou exit code alterado; *minor* = nova regra, módulo ou comando; *patch* = correção de texto ou bug.
- `make lint` e `make test` são as entradas únicas, executadas localmente e no CI.
- CI em pull request e push na `main`; release somente em tag `v*` validada contra `VERSION`.

## 8. Critérios de aceitação

- [ ] AC-1: `aii install <repo> --version vX` cria `.ai-instructions/core/README.md`, o lock e o bloco gerenciado em `AGENTS.md`.
- [ ] AC-2: repetir o mesmo `install` não altera nenhum arquivo e não duplica o bloco em `AGENTS.md`.
- [ ] AC-3: o lock contém versão, origem, módulos e `sha256` de cada arquivo instalado.
- [ ] AC-4: `aii check` sai com 0 quando os hashes conferem e 1 quando um arquivo foi alterado, nomeando o arquivo.
- [ ] AC-5: `aii diff` mostra diff unificado entre a base instalada e o arquivo local.
- [ ] AC-6: `aii promote` cria um branch e um commit no clone do pacote, sem tocar em `main`.
- [ ] AC-7: a supressão de divergência vale apenas naquela execução; o `check` seguinte volta a reportar o arquivo.
- [ ] AC-8: `aii update` com arquivo modificado aborta sem alterar nenhum arquivo; com `--force`, sobrescreve e grava `.bak`.
- [ ] AC-9: `aii status` a partir de uma raiz configurada lista todo repositório com lock, com versão e estado.
- [ ] AC-10: `aii update` de `vA` para `vB` troca arquivos, lock e bloco gerenciado, sem tocar em arquivos não gerenciados.
- [ ] AC-11: nenhum comando além de buscar versão nova acessa a rede.
- [ ] AC-12: `aii install --lang java` instala `languages/java/` e o lista no bloco; sem `--lang`, o módulo não é instalado.
- [ ] AC-13: `aii check` sai 0 em repositório intacto, 1 com divergência e 4 quando a configuração não existe.
- [ ] AC-14: `install` em repositório com `AGENTS.md` existente preserva todo o conteúdo fora dos marcadores.
- [ ] AC-15: `install` sobre `.ai-instructions/` sem lock aborta com código 3 sem alterar arquivos; `--adopt` registra a versão e reporta os arquivos existentes como modificados.
- [ ] AC-16: `aii init --pack-path P --roots R` grava `~/.config/aii/config` e repetir o comando não duplica entradas.
- [ ] AC-17: `make lint` e `make test` passam localmente e no CI.
- [ ] AC-18: o CI falha quando a paridade `en`/`pt-BR` quebra ou um link relativo não resolve.
- [ ] AC-19: `release.yml` falha quando a tag não coincide com `VERSION`.
- [ ] AC-20: o bootstrap documentado (clone, symlink, `aii init`) deixa `aii check` funcional em um repositório novo.
- [ ] AC-21: `languages/java/INSTRUCTIONS.md` declara apenas groupId `dev.georgejr`, Maven e Java 21.

## 9. Restrições

- Um único mantenedor, sem prazo duro e sem orçamento.
- Repositórios consumidores são locais, já são repositórios git e estão em uma única máquina Linux.
- O clone local do pacote é pré-requisito para `diff` e `promote`.
- O núcleo deve continuar curto e acionável: é lido por agentes, não por humanos em tempo de lazer.
- O módulo Java é texto de instrução; o pacote não compila nem executa código Java.
- Configuração em `~/.config/aii/config` (ou `XDG_CONFIG_HOME`), com `pack_path` e `roots`.
- Módulo Java limitado a groupId `dev.georgejr`, Maven e Java 21.
- GitHub como host de git, CI e releases.

## 10. Decisões

| # | Decisão | Justificativa |
| --- | --- | --- |
| D1 | Produto é um pacote versionado e distribuível | O README já define contrato de descoberta para outros repositórios |
| D2 | Dor principal é a deriva entre cópias | É o que um pacote resolve; aderência é problema distinto |
| D3 | Usuário primário é o desenvolvedor solo com agentes | Mantém governança pequena |
| D4 | Sucesso medido por instalação/atualização sem edição manual | Verificável por comando |
| D5 | Núcleo agnóstico de stack, com módulos de linguagem | Permite crescer sem inflar todo projeto |
| D6 | Sem migração de cópias existentes | Controle começa na adoção |
| D7 | Repositório git próprio com tags `vX.Y.Z` | Instalação reproduzível e detecção de divergência |
| D8 | Conteúdo vendorizado + bloco gerenciado em `AGENTS.md` | Arquivos reais visíveis em qualquer clone, inclusive raso |
| D9 | Somente Linux | Ambiente real; reduz manutenção |
| D10 | Rede só para buscar versões; verificação offline | Fonte de verdade remota sem exigir conexão para auditar |
| D11 | 5–15 repositórios, um mantenedor, sem prazo | Dimensiona o design para o uso real |
| D12 | CLI `bin/aii` no pacote, versionado junto | Regra e ferramenta evoluem juntas |
| D13 | "Novo padrão" = promover ao pacote em branch + commit | Respeita as regras de branch, merge e tag do próprio pacote |
| D14 | Base do diff = clone local na tag registrada | Diff exato sem duplicar conteúdo |
| D15 | "Ignorar" vale só na execução corrente | Decisão do usuário; risco de alerta repetido aceito |
| D16 | Atualização abortiva, com `--force` e backup | Evita estado parcial de versões |
| D17 | Descoberta por varredura, sem registro global | Registro ficaria desatualizado |
| D18 | `core/` + `languages/<lang>/` + `bin/` + `docs/` | Torna o conjunto gerenciado explícito |
| D19 | Java é a única linguagem do MVP | É a stack real; módulos novos são pastas novas |
| D20 | Módulos declarados no install, detecção só sugere | Contexto previsível e comportamento estável |
| D21 | `VERSION` na raiz, validado contra a tag | String instalável sem git; regra já existente |
| D22 | O pacote segue a própria política bilíngue, em escopo mínimo | Coerência com a regra que publica |
| D23 | Bloco de `AGENTS.md` gerado, curto e com módulos | Descoberta sem deriva |
| D24 | Lock em linhas, `.ai-instructions.lock` | Parseável em `sh` sem `jq`; diff-friendly |
| D25 | Exit codes 0–5 | Distingue divergência de falha |
| D26 | Blocos com marcadores em `AGENTS.md`, `CLAUDE.md` e `.cursorrules` | Idempotência sem destruir conteúdo local |
| D27 | Branch `docs/promote-<repo>-<timestamp>` + commit `docs: promote changes from <repo>` | Convenções do pacote e nomes únicos |
| D28 | Promoção atômica; arquivos novos só com `--include-new` | Revisão única e nada não gerenciado vira padrão |
| D29 | `--ignore <caminho>` em vez de comando | Semântica de uma execução |
| D30 | Config XDG com `pack_path` e `roots` | Um arquivo para os comandos globais |
| D31 | CLI inteiramente em inglês | Decisão do usuário; consistência com a documentação |
| D32 | `bats-core`, `shellcheck` e `shfmt` via `make test`/`make lint` | Estrutura e TAP sem dependências de runtime no consumidor |
| D33 | `ci.yml` + `release.yml` | Validação e publicação têm gatilhos e permissões diferentes |
| D34 | Release por commit `chore(release):` + tag anotada | `VERSION` é fonte de verdade; CI não escreve no repositório |
| D35 | Bootstrap por clone + symlink + `aii init` | Sem `curl \| sh`; o clone já é pré-requisito |
| D36 | Diretório sem lock aborta; `--adopt` marca como modificado | Nada é apagado sem aviso e a divergência fica explícita |
| D37 | Sem `CHANGELOG.md`; notas dos commits convencionais | Evita arquivo que deriva |
| D38 | SemVer com breaking definido por contrato | O consumidor precisa saber se atualizar é seguro |
| D39 | GitHub como host de git, CI e releases | Documento de CI/CD e workflows já assumem Actions |
| D40 | Módulo Java com três regras: groupId, Maven, Java 21 | Escopo explícito; módulo curto e acionável |
| D41 | CLI apenas global, não vendorizado | Uma ferramenta, N cópias de dados |
| D42 | Detecção de Java só por `pom.xml` | Consequência de "Maven sempre"; refina D20 |

## 11. Riscos

| Risco | Impacto | Mitigação |
| --- | --- | --- |
| Aviso de divergência se repete a cada `check` (D15) | Médio | `status` agrupa por repositório e o exit code separa "modificado" de "defasado"; reavaliar override persistente se virar ruído |
| Consumidor editar arquivos gerenciados e perder mudanças | Alto | Hash no lock, `diff` antes de atualizar, atualização abortiva |
| Promoção gerar commits ruins no pacote | Médio | Branch + commit, revisão e merge manuais |
| Módulo Java envelhecer em relação ao ecossistema | Médio | Revisão a cada release; o módulo é texto, sem dependência de ferramenta |
| Clone local do pacote ausente ou movido | Médio | Caminho em `~/.config/aii/config` e erro explícito |
| CLI em shell crescer até virar um projeto à parte | Médio | Escopo mínimo no MVP; testes de shell e `shellcheck` no CI |
| Ferramentas de desenvolvimento (`bats`, `shellcheck`, `shfmt`) ausentes na máquina | Baixo | Documentadas em `installation.md`; o consumidor não as recebe |
| Release esquecido ou tag divergente de `VERSION` | Baixo | `release.yml` valida e falha; a tag é o único gatilho |
| Módulo Java mínimo não cobrir o dia a dia | Médio | Adicionar regras conforme a necessidade real, em versão minor |

## 12. Questões em aberto

Nenhuma pendente. Todas as decisões de escopo e contrato estão fechadas; as premissas estão registradas em `Kickoff.md`.

## 13. Histórico de mudanças

| Data | Mudança | Motivo |
| --- | --- | --- |
| 2026-11-28 | Versão inicial a partir da Rodada 0 | Enquadramento aprovado |
| 2026-11-28 | Distribuição, diff e resolução de conflitos | Rodada 1 e 1b |
| 2026-11-28 | Estrutura, módulo Java, versionamento e docs bilíngues | Rodada 2 |
| 2026-11-28 | Contrato do lock, comandos, exit codes e configuração | Rodada 3 |
| 2026-11-28 | Testes, CI, release, bootstrap e versionamento | Rodada 4 |
| 2026-11-28 | Host, escopo do módulo Java e distribuição do CLI | Rodada 5 |
| 2026-11-28 | Aprovação do usuário; status alterado para aprovado | Fim do kickoff |
| 2026-11-28 | Índice gerenciado movido para `core/README.md`; `README.md` fica humano | Evitar link de switcher quebrado no consumidor (D43) |
