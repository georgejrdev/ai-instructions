# AI Instructions — Especificação

**Status:** aprovado (ciclo v3)
**Versão especificada:** 2.1.0
**Última atualização:** 2026-12-07

## 1. Problema

Instruções para agentes de código são copiadas manualmente de projeto para projeto. As cópias derivam: cada repositório fica com uma versão diferente, correções não chegam aos demais e não há como saber qual versão está instalada. Quando alguém edita uma cópia local, a alteração se perde na próxima atualização ou permanece invisível para os outros projetos.

Hoje este diretório é um conjunto de documentos Markdown sem versionamento, sem instalação e sem verificação de divergência.

Além da distribuição, os projetos não compartilham um padrão mínimo de documentação, licença e disciplina de mudança. Cada repositório decide sozinho onde fica a documentação de design, qual licença usar, como tratar `.env` e se pode alterar um teste para a suíte passar. O agente redescobre o padrão a cada projeto e, quando erra, o erro é caro: teste afrouxado, contrato quebrado sem aviso, licença ausente.

Por fim, a única forma de verificar uma mudança no pipeline é enviá-la ao GitHub. Um YAML inválido, um step renomeado ou um `apt-get install` que falha só aparecem depois do push, no log do runner, e cada iteração custa um commit no histórico. O `act` já resolve isso no Fit.me — o workflow real é reproduzido em container antes do push —, mas o pacote não publica a prática, não tem uma implementação de referência para si mesmo e o Fit.me ficou com a prática no projeto, não na regra.

## 2. Usuários e casos de uso

**Usuário primário:** um desenvolvedor solo que trabalha em 5–15 repositórios locais com agentes de código, em Linux, principalmente em Java.

Casos de uso do pacote:
- Instalar o pacote em um repositório novo com um comando, sem copiar arquivos à mão.
- Descobrir quais repositórios têm cópia, em qual versão e se algum arquivo foi alterado.
- Ver o diff de um arquivo alterado contra a versão que foi instalada.
- Resolver a alteração: restaurar do pacote, promover ao pacote ou ignorar naquela execução.
- Atualizar um repositório para uma versão explícita, sem perder trabalho local.
- Adicionar as regras de Java sem carregar regras de outras linguagens.

Casos de uso das regras de projeto (v2):
- Encontrar a documentação de design e o guia humano de qualquer projeto no mesmo caminho.
- Registrar um link do Figma no mesmo change em que ele foi recebido, sem depender da memória.
- Saber, sem perguntar, qual licença o projeto usa e onde ela está.
- Recusar uma alteração de teste ou de contrato sem confirmação explícita do programador.

Casos de uso do CI/CD (v3):
- Validar uma mudança em `.github/workflows` sem push, executando o mesmo arquivo de workflow em container.
- Saber qual comando usar, o que ele exige e o que ele não reproduz (cache, branch protection, release).
- Distinguir falha real do pipeline de limitação do ambiente local.

## 3. Objetivos

- Instalar e atualizar com um comando, sem edição manual.
- Detectar divergência por hash e explicá-la com diff contra a base instalada.
- Permitir três decisões explícitas: restaurar, promover ou ignorar.
- Manter o núcleo agnóstico de stack e carregar o módulo Java apenas quando declarado.
- Preservar a descoberta: um agente que abre o repositório encontra as instruções em um clone normal.
- Tornar previsível o layout de documentação, o log de design e a licença de todo projeto.
- Dar a cada regra um único documento dono, sem repetição entre documentos.
- Impedir, por instrução explícita, alteração de teste ou de contrato sem confirmação.
- Permitir validar um change de workflow sem push, com um comando e o mesmo arquivo que o GitHub executa.
- Publicar a prática no núcleo, para todo consumidor herdar a regra e o critério de pronto.
- Deixar explícito o que o replay local não prova, para não confundir espelho com gate.

## 4. Não-objetivos

- Não é runtime, plugin, extensão ou system prompt de agente.
- Não substitui linter, formatador, testes ou CI do repositório consumidor.
- Não gerencia credenciais, segredos ou permissões.
- Não hospeda a documentação de produto dos repositórios consumidores.
- Não migra cópias já existentes em outros projetos.
- Não publica em registry público nem mantém changelog público como requisito.
- Não faz merge automático de conteúdo Markdown.
- Não mantém registro global de repositórios instalados.
- Não valida o conteúdo de `DESIGN.md`, a autoria de um link do Figma ou a conformidade das regras por ferramenta.
- Não decide questões jurídicas nem substitui aconselhamento legal sobre licença.
- Não substitui o GitHub Actions como gate autoritativo: branch protection, required checks, cache do GitHub e `services:` não são reproduzidos.
- Não cobre Podman ou Docker rootless, macOS ou Windows.
- Não roda `act` dentro do CI nem faz do replay um job do pipeline.
- Não adiciona `actionlint` ao pipeline neste ciclo; ele continua opcional, quando disponível.
- Não altera `bin/aii`, o conjunto gerenciado nem o formato do lock.
- Não distribui o script de replay aos consumidores: a regra e o padrão documentado são o que viaja.
- Não reproduz workflows de release ou deploy que publiquem, assinem ou exijam segredo.

## 5. Escopo

### MVP (v1.0.0)
- Repositório git próprio com `main` e tags `vX.Y.Z`.
- Núcleo de instruções mantido (commits/branches, testes, CI/CD, documentação).
- Módulo Java inicial.
- CLI `bin/aii` em shell POSIX, inteiramente em inglês, com `init`, `install`, `update`, `check`, `diff`, `promote` e `status`, além de `--ignore` para suprimir divergência.
- Conteúdo vendorizado em `.ai-instructions/` e bloco gerenciado em `AGENTS.md`.
- Conjunto gerenciado no consumidor: `core/` (incluindo `core/README.md`) e os módulos declarados; `bin/`, `VERSION`, `docs/`, `tests/` e o `README.md` humano ficam no pacote.
- Documentação do pacote em inglês e `pt-BR` (`README.md` + `docs/human_guide`, após a renomeação da v2).
- Lock com versão, origem, módulos e hash por arquivo, em formato de linhas.
- Diff de três vias e as três resoluções.
- Descoberta de cópias por varredura de raízes configuradas.
- Testes de shell, lint, CI e processo de release por tag.

### v2.0.0 — Regras de projeto

Quatro documentos novos e um template no núcleo, mais a reescrita de dois documentos existentes. Nenhuma mudança no CLI: o conjunto gerenciado já inclui qualquer `core/*.md` plano.

| Arquivo | Papel |
| --- | --- |
| `core/design.md` | Early return, SOLID com exceção negociada, DIP/DI e ausência de obsessão por primitivos. |
| `core/environment.md` | `.env`, `.env.example`, segredos, rotação e secrets de CI. |
| `core/licensing.md` | AGPL-3.0-or-later, cópia do template, seção no README e metadata por stack. |
| `core/change-control.md` | Confirmação para alteração de teste e de contrato; processo e registro. |
| `core/LICENSE.md` | Texto canônico da AGPL v3 com a linha de copyright; copiado para `LICENSE` na raiz. |
| `core/documentation.md` | Reescrito: `docs/design`, `docs/human_guide`, `docs/spec` e a regra do `DESIGN.md`. |
| `core/written-tests.md` | Perde a exceção restrita a testes legados e aponta para `change-control.md`. |
| `core/commits-and-branches.md` | Aponta `.env` para `environment.md` e contrato para `change-control.md`, sem repetir a regra. |
| `core/README.md` | Índice com DOCUMENTS e TEMPLATES, mais o registro da isenção E1. |

Conteúdo mínimo de `core/documentation.md`:
- `docs/` é o único lar da documentação de projeto.
- Obrigatórios: `docs/design/DESIGN.md` e `docs/human_guide/{en,pt-BR}/`.
- `docs/spec/` existe apenas depois de um kickoff; nenhuma outra subpasta sem pedido explícito.
- `DESIGN.md` contém primeiro os links do Figma e depois as decisões; cada decisão tem data, contexto, decisão, justificativa, alternativas e status; links são append-only; sem links, a seção declara `none`.
- `DESIGN.md` é arquivo único em inglês e fica fora da paridade `en`/`pt-BR`; `human_guide` mantém a paridade e o switcher.
- `docs/for_peoples` deixa de existir; o nome canônico é `human_guide`, sem alias.

Conteúdo mínimo de `core/design.md`:
- Early return com guard clause; proibido `else` depois de `return`/`throw`/`continue`; no máximo dois níveis de aninhamento; acima disso, extrair função.
- SOLID não é regra máxima: desvio exige parada antes do código, apresentação de conflito, opções e trade-off, "sim" explícito e registro datado em `DESIGN.md`.
- DIP: módulo de alto nível depende de interface, nunca de módulo de baixo nível concreto. DI: dependência recebida por construtor. Domínio não instancia infraestrutura; composição acontece na borda; service locator e singleton estático são proibidos.
- `ComplexType<T>` no domínio e nas assinaturas públicas do domínio; primitivo permitido na borda, convertido uma única vez na entrada.

Conteúdo mínimo de `languages/java/INSTRUCTIONS.md` (além das três regras atuais):
```java
public interface ComplexType<T> {
    T value();
    ComplexType<T> withValue(T value);
    void validate();
    boolean isValid();
}
```
- Construção por fábrica ou construtor que valida e recusa valor inválido; sem setter público; `equals`, `hashCode` e `toString` derivam do valor.
- Exemplo `Email` com validação, no lugar de `String`.
- Toda implementação tem teste de valor válido, valor inválido e rejeição na construção.

Conteúdo mínimo de `core/licensing.md`:
- Todo projeto usa `AGPL-3.0-or-later`.
- `LICENSE` na raiz é cópia literal de `core/LICENSE.md`, sem edição.
- Seção License no README em inglês e no `human_guide` em `en` e `pt-BR`, com o aviso "either version 3 of the License, or (at your option) any later version".
- Metadata por stack com o identificador SPDX (exemplos: `<licenses>` no `pom.xml`, `"license"` no `package.json`, `license` no `pyproject.toml`).
- Sem cabeçalho SPDX por arquivo.
- Mudar a licença de um projeto é mudança de contrato (ver `change-control.md`).

Conteúdo mínimo de `core/change-control.md`:
- Confirmação explícita significa mensagem do programador que nomeia a mudança; o registro vai no corpo do commit (`Approved-by: <nome>, <data>`) e, quando for contrato, na SPEC do ciclo.
- Teste: qualquer edição em teste existente exige confirmação prévia — asserção, nome, estrutura, fixture, snapshot, `skip`/`only` ou remoção. Criar teste novo não exige. Configuração de teste que altere execução ou cobertura conta como teste. Uma confirmação pode cobrir um contrato e as edições de teste nomeadas.
- Contrato: lista fechada — API HTTP (rota, payload, status); CLI (comando, flag, saída, exit code); API pública de biblioteca; formato de arquivo próprio; schema de banco e migrações; eventos/mensagens; chaves de configuração e variáveis de ambiente.
- Processo: diff do contrato, impacto, plano de migração, "sim" explícito, registro na SPEC, `!` e rodapé `BREAKING CHANGE`; projeto publicado ganha bump SemVer e nota de migração no `human_guide`.

Conteúdo mínimo de `core/environment.md`:
- `.env` é local, ignorado pelo git e nunca versionado.
- `.env.example` é versionado, sem valores reais, e mantido em sincronia com as chaves usadas.
- `.gitignore` cobre `.env*`, exceto `.env.example`.
- O agente nunca imprime, loga ou commita valores; pode ler `.env.example` e listar nomes de chave.
- Segredo exposto exige rotação, não apenas remoção do histórico.
- CI usa secrets do provedor; testes usam fixtures, nunca credenciais reais.
- Ordem de carregamento e exemplo por stack (Java/Spring, Node, Python).

### v2.1.0 — Replay local da pipeline com `act`

Uma regra nova no núcleo e uma implementação de referência no próprio pacote. Nenhuma mudança em `bin/aii`.

| Arquivo | Papel |
| --- | --- |
| `core/ci-cd.md` | Nova seção `LOCAL REPLAY (ACT)`, um item na Definition of Done (CI/CD) e um em WHAT NOT TO DO; o primeiro princípio geral passa a apontar para a seção. |
| `scripts/ci-local.sh` | Implementação de referência: pré-checagem, replay do `ci.yml` com `act`, limpeza no `trap`. |
| `Makefile` | `ci-local` chama o script; `lint` passa a cobrir `scripts/*.sh` em `shellcheck` e `shfmt`. |
| `tests/ci-local.bats` | Autocontido, com `act` e `docker` falsos no `PATH`: pré-requisitos, argv exato, propagação de exit e limpeza. Não usa Docker nem rede. |
| `docs/human_guide/{en,pt-BR}/ci.md` | Procedimento, dependências, flags, storage, diferenças do runner hospedado e evidência. |
| `core/README.md` | Descrição de `ci-cd.md` passa a mencionar o replay local com `act`. |
| `README.md` e `docs/human_guide/{en,pt-BR}/README.md` | Link para a página nova; a seção Stack do README raiz lista Docker e `act` como dependências opcionais de `make ci-local`. |
| `VERSION` + tag anotada `v2.1.0` | Release minor. |

Conteúdo mínimo da seção `LOCAL REPLAY (ACT)` em `core/ci-cd.md`:
- Todo change em `.github/workflows` é reproduzido localmente com `act` antes do push, quando Docker e `act` estão disponíveis.
- O replay usa o workflow do repositório, nunca uma cópia editada, e roda todos os jobs do `ci.yml`.
- Um único comando documentado (`make ci-local` como padrão) faz pré-checagem, replay e limpeza; a saída do `act` é a saída do comando.
- Quando o replay não for possível, o agente nomeia o pré-requisito ausente e não afirma que o workflow foi verificado.
- Workflows de release e deploy ficam fora, com o motivo registrado no projeto (publicam, assinam ou exigem segredo).
- O replay local não substitui o GitHub Actions: branch protection, cache do GitHub e `services:` não são reproduzidos.
- `actionlint` continua recomendado quando disponível, como validação estática complementar.
- As limitações e o tempo medido ficam documentados no projeto.

Comportamento de `scripts/ci-local.sh`:
O script é POSIX `sh` (`#!/bin/sh`, `set -eu`), sem arrays e sem `pipefail`; o `bash` do Fit.me é referência de comportamento, não de dialeto.
1. Falha com exit 1 e mensagem `ci-local: ...` quando `act` não está no `PATH`, quando `docker info` falha ou quando a imagem não pode ser obtida.
2. Puxa a imagem uma única vez quando ela está ausente; não puxa quando já existe.
3. Executa `act push -W .github/workflows/ci.yml -P ubuntu-latest="${ACT_IMAGE}" --pull=false --container-architecture linux/amd64`, sem `-j`, sem artifact server, sem volumes e sem `--container-options`; `ACT_IMAGE` tem padrão `catthehacker/ubuntu:act-latest`.
4. Propaga o exit code do `act` sem tradução.
5. Em `EXIT`, `INT` e `TERM`, remove containers e volumes cujo nome começa com `act-CI-`, preservando `act-toolcache`.
6. Não aceita argumentos: `make ci-local` sempre roda todos os jobs, sem subset e sem timeout próprio.

Regra de teste deste ciclo: `tests/ci-local.bats` é arquivo novo e autocontido; nenhum teste existente é editado. Se a implementação precisar tocar um teste existente, o `build` para e pede autorização (D56).

### Estrutura do repositório

```text
/
├── README.md              # índice para humanos
├── VERSION                # 2.1.0
├── AGENTS.md              # descoberta do próprio pacote
├── bin/aii                # CLI em shell POSIX
├── scripts/ci-local.sh    # replay local do ci.yml com act
├── core/
│   ├── README.md
│   ├── commits-and-branches.md
│   ├── written-tests.md
│   ├── ci-cd.md
│   ├── documentation.md
│   ├── design.md
│   ├── environment.md
│   ├── licensing.md
│   ├── change-control.md
│   └── LICENSE.md         # template; copiado para LICENSE no consumidor
├── languages/
│   └── java/INSTRUCTIONS.md
├── docs/
│   ├── human_guide/{en,pt-BR}/
│   └── spec/
└── tests/                 # testes de shell; ci-local.bats usa stubs, sem Docker
```

### Isenção E1 — o pacote

O pacote é a única exceção às regras que publica:
- Não tem `LICENSE`: é ferramenta privada; o texto legal que distribui é template para os consumidores.
- Não tem `docs/design/DESIGN.md`: não tem interface visual; suas decisões de design estão na SPEC e no `Kickoff.md`.

A isenção é registrada em `core/README.md` e termina se o pacote for publicado ou distribuído como produto. Nenhum documento novo pode exigir `LICENSE` ou `DESIGN.md` do próprio pacote.

### Módulo Java

Mantém as três regras do MVP:

1. Todo projeto Java usa o groupId padrão `dev.georgejr`.
2. Todo projeto Java usa Maven; Gradle não é usado.
3. Java 21 é a versão padrão do projeto.

A detecção continua considerando apenas `pom.xml`.

### Depois
- Módulos para outras linguagens, com a variante de tipo complexo de cada uma.
- Verificação mecânica opcional (comando `doctor`) se a conformidade derivar na prática.
- Página de licença própria no `human_guide`, se a seção no README se mostrar insuficiente.
- Replay local do `release.yml` limitado à validação de tag, se um projeto com release assinado precisar.
- Piso mínimo de versão do `act` e pin da imagem por digest, se a deriva do runner aparecer na prática.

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
| R15 | Exigir `docs/design/DESIGN.md` e `docs/human_guide/{en,pt-BR}/`; `docs/spec/` só após kickoff | must |
| R16 | Registrar todo link do Figma em `DESIGN.md`, antes das decisões, no mesmo change | must |
| R17 | Definir early return, SOLID com exceção negociada, DIP/DI e `ComplexType` em `core/design.md` | must |
| R18 | Definir o contrato imutável de `ComplexType<T>` e o exemplo `Email` no módulo Java | must |
| R19 | Exigir `AGPL-3.0-or-later`, com `LICENSE` copiado do template, seção no README e metadata | must |
| R20 | Exigir confirmação prévia para qualquer edição em teste existente | must |
| R21 | Exigir confirmação, registro e `BREAKING CHANGE` para mudança de contrato | must |
| R22 | Definir o fluxo de `.env` e `.env.example` em `core/environment.md` | must |
| R23 | Indexar os novos documentos e o template em `core/README.md`, separando regras de artefato | must |
| R24 | Renomear `docs/for_peoples` para `docs/human_guide` em regra, pacote, README e testes | must |
| R25 | Reproduzir `ci.yml` localmente com um comando (`make ci-local`) quando Docker e `act` estiverem disponíveis | must |
| R26 | Verificar `act`, o daemon Docker e a imagem antes de rodar; baixar a imagem só quando ausente | must |
| R27 | Executar todos os jobs do `ci.yml` no arquivo do repositório, nunca em cópia | must |
| R28 | Remover containers e volumes `act-CI-*` ao final, preservando o `act-toolcache` | must |
| R29 | Propagar a saída do `act` e falhar nomeando o pré-requisito ausente | must |
| R30 | Publicar a regra de replay local em `core/ci-cd.md`, com Definition of Done e proibição | must |
| R31 | Documentar o procedimento em `docs/human_guide/{en,pt-BR}/ci.md`, com paridade e links | must |
| R32 | Cobrir o script novo com `shellcheck`/`shfmt` e testes de stub sem Docker nem rede | must |
| R33 | Aceitar `ACT_IMAGE` para trocar a imagem, com padrão `catthehacker/ubuntu:act-latest` | must |
| R34 | Sair com 1 em pré-requisito ausente e propagar o código do `act` | must |
| R35 | Não aceitar filtro de job, subset ou timeout próprio em `make ci-local` | must |
| R36 | Manter o script em POSIX `sh` (`#!/bin/sh`, `set -eu`), sem arrays nem `pipefail` | must |
| R37 | Atualizar o índice de `core/README.md` e a seção Stack do `README.md` raiz para refletir a regra e as dependências | must |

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
- Documentos de `core/` são planos: `core/*.md`. O template `core/LICENSE.md` é o único arquivo não instrutivo do núcleo.
- Adicionar regra em `core/*.md` não muda o CLI: entra no conjunto gerenciado automaticamente.
- `docs/human_guide` mantém paridade `en`/`pt-BR`; `docs/design/DESIGN.md` e `docs/spec` ficam fora da paridade.
- A licença é entregue offline: o texto vem do template e é idêntico em todo projeto.
- Confirmações exigidas por `change-control.md` ficam registradas em artefato durável, nunca só na conversa.
- O pacote é isento de `LICENSE` e `docs/design` (E1); nenhuma regra pode sinalizar essa isenção como violação.
- Cada regra tem um único documento dono; documentos que a citam apenas apontam para o dono.
- `make ci-local` exige Docker Engine e `act`; a ausência é erro explícito, nunca degradação silenciosa.
- O replay não usa segredos: nenhum job do `ci.yml` lê `secrets.*` e o `GITHUB_TOKEN` do `act` é fictício.
- O disco extra é a imagem do runner (~2,4 GB) e o `act-toolcache`; não há volume de build dedicado neste pacote.
- A primeira execução baixa a imagem e as actions do workflow; execuções seguintes não dependem de rede se o cache do `act` estiver presente.
- `make ci-local` não roda no CI e não bloqueia a release; o GitHub Actions continua sendo o gate autoritativo.
- O pacote continua Linux-only; o replay herda a restrição e não documenta macOS ou Windows.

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
- [ ] AC-21: `languages/java/INSTRUCTIONS.md` mantém as três regras de stack: groupId `dev.georgejr`, Maven e Java 21.
- [ ] AC-22: `core/documentation.md` não menciona `for_peoples` e exige `docs/design/DESIGN.md` e `docs/human_guide/{en,pt-BR}/`, tratando `docs/spec/` como opcional.
- [ ] AC-23: `docs/human_guide/{en,pt-BR}` do pacote existem, com paridade e switcher resolvendo; `tests/docs-check.sh` valida `human_guide` e `make test` fica verde com `core/LICENSE.md` presente.
- [ ] AC-24: `core/design.md`, `core/environment.md`, `core/licensing.md`, `core/change-control.md` e `core/LICENSE.md` existem; `core/README.md` lista os quatro em DOCUMENTS e o template em TEMPLATES com a instrução de cópia.
- [ ] AC-25: `aii install` de `v2.0.0` instala os dez arquivos de `core/` e o lock os lista com hash; nenhum arquivo de `bin/` mudou nesta release.
- [ ] AC-26: `core/design.md` define early return com limite de dois níveis e proibição de `else` após saída, DIP como dependência de interface e DI por construtor, e desvio de SOLID com parada e registro em `DESIGN.md`.
- [ ] AC-27: `languages/java/INSTRUCTIONS.md` mantém groupId, Maven e Java 21 e adiciona `ComplexType<T>` com `value`, `withValue`, `validate`, `isValid`, `toString`, fábrica que rejeita valor inválido, ausência de setter e exemplo `Email`.
- [ ] AC-28: `core/licensing.md` manda copiar `core/LICENSE.md` para `LICENSE` sem editar, exige seção License em inglês e em `pt-BR`, exige metadata por stack e proíbe cabeçalho por arquivo.
- [ ] AC-29: `core/change-control.md` exige confirmação prévia para qualquer edição de teste existente, libera teste novo e registra `Approved-by` no corpo do commit.
- [ ] AC-30: `core/change-control.md` lista os contratos de D57 e o processo de D58, incluindo `!` e `BREAKING CHANGE`.
- [ ] AC-31: `core/written-tests.md` não restringe mais a proibição a testes legados, referencia `change-control.md` e mantém a regra de que código novo é culpado quando um teste pré-existente quebra.
- [ ] AC-32: `core/environment.md` exige `.env` ignorado, `.env.example` versionado e sincronizado, proibição de imprimir valores, rotação de segredo exposto e secrets de CI.
- [ ] AC-33: `core/README.md` registra a isenção E1 e o pacote permanece sem `LICENSE` e sem `docs/design/`.
- [ ] AC-34: `VERSION` = `2.0.0`, tag anotada `v2.0.0` igual a `VERSION`, `release.yml` verde; `v1.0.0` continua instalável.
- [x] AC-35: em máquina com Docker e `act`, `make ci-local` reproduz `ci.yml` e termina com exit 0, com os jobs `Lint`, `Test` e `Docs` verdes, sem container nem volume `act-CI-*` residual. — verificado em 2026-12-07: exit 0, 27 s, três jobs verdes, filtros `act-CI-*` vazios.
- [x] AC-36: sem `act` no `PATH` ou com o daemon Docker inacessível, `make ci-local` sai 1 com mensagem que nomeia o pré-requisito, sem chamar o `act`. — coberto por `tests/ci-local.bats`.
- [x] AC-37: o script passa ao `act` o evento `push`, `-W .github/workflows/ci.yml`, `-P ubuntu-latest=<imagem>`, `--pull=false` e `--container-architecture linux/amd64`, sem `-j`, e o teste de stub verifica esses argumentos. — coberto por `tests/ci-local.bats` e confirmado no log da execução real.
- [x] AC-38: `tests/ci-local.bats` passa sem Docker e sem rede, e nenhum teste existente foi editado. — 8/8 verdes; 59 testes na suíte completa; nenhum teste existente alterado.
- [x] AC-39: `make lint` cobre `scripts/ci-local.sh` com `shellcheck` e `shfmt -d -i 2 -ci`, e fica verde. — `make lint` verde.
- [x] AC-40: `core/ci-cd.md` contém a seção `LOCAL REPLAY (ACT)` com os oito pontos, um item novo na Definition of Done e um em WHAT NOT TO DO; `core/README.md` continua listando o documento. — conferido no arquivo.
- [x] AC-41: `docs/human_guide/{en,pt-BR}/ci.md` existem com paridade e switcher, os três READMEs linkam para elas e `make docs` fica verde. — `make docs` verde.
- [x] AC-42: a página `ci.md` registra o que o replay não cobre (branch protection, cache do GitHub, `services:`, release/deploy) e o tempo medido da primeira execução e de uma execução quente. — 27 s na primeira e 28 s na segunda, registrados nas duas páginas.
- [ ] AC-43: `VERSION` = `2.1.0`, tag anotada `v2.1.0` igual a `VERSION`, `release.yml` verde, e `aii install` de `v2.1.0` instala o `core/ci-cd.md` novo com hash no lock. — `VERSION` já é `2.1.0`; tag, `release.yml` e instalação por versão dependem de pedido explícito e continuam pendentes.
- [x] AC-44: com `ACT_IMAGE` definido, o script usa esse valor em `-P ubuntu-latest=` e na verificação e no pull da imagem. — coberto por `tests/ci-local.bats`.
- [x] AC-45: quando o `act` termina com código 7, `make ci-local` termina com 7, sem tradução. — coberto por `tests/ci-local.bats`.
- [x] AC-46: com a imagem presente, nenhum `docker pull` é chamado; ausente, exatamente um é chamado. — coberto por `tests/ci-local.bats`; na execução real a imagem já existia e não houve pull.
- [x] AC-47: `scripts/ci-local.sh` começa com `#!/bin/sh`, usa `set -eu`, não contém `pipefail` nem arrays, e passa em `shellcheck` e `shfmt`. — `make lint` verde.
- [x] AC-48: `core/README.md` menciona o replay local com `act` na descrição de `ci-cd.md`, e o `README.md` raiz lista Docker e `act` como dependências opcionais de `make ci-local`. — conferido nos dois arquivos.

## 9. Restrições

- Um único mantenedor, sem prazo duro e sem orçamento.
- Repositórios consumidores são locais, já são repositórios git e estão em uma única máquina Linux.
- O clone local do pacote é pré-requisito para `diff` e `promote`.
- Cada documento do núcleo deve ser curto e acionável; o núcleo cresce apenas quando há uma regra distinta, nunca por duplicação.
- Não há verificação mecânica de conformidade das regras de projeto neste ciclo (D49); a garantia é instrução, revisão e CI do projeto.
- O módulo Java é texto de instrução; o pacote não compila nem executa código Java.
- Configuração em `~/.config/aii/config` (ou `XDG_CONFIG_HOME`), com `pack_path` e `roots`.
- Módulo Java limitado a groupId `dev.georgejr`, Maven, Java 21 e o contrato de `ComplexType`.
- GitHub como host de git, CI e releases.
- O pacote é isento de `LICENSE` e `docs/design` (E1).
- Nenhuma migração automática de `docs/for_peoples` nos consumidores.
- Docker Engine e `act` são dependências de desenvolvimento do pacote; a regra publicada só vale quando ambos existirem na máquina.
- Nenhum job do `ci.yml` usa segredo, artefato, cache ou serviço; o replay é simples por construção.
- A imagem do runner é externa e pode derivar do `ubuntu-latest` do GitHub; o GitHub continua autoritativo.
- `docs/human_guide/{en,pt-BR}` continua sem arquivo novo fora de `ci.md` neste ciclo.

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
| D43 | Índice gerenciado é `core/README.md`; `README.md` da raiz é humano | Mantém links relativos resolvendo e o consumidor enxuto |
| D44 | `v1.0.0` fica leve; de `v1.1.0` em diante, tag anotada e `git push origin vX.Y.Z` | Evita reescrever tag publicada e as armadilhas de `--follow-tags` |
| D45 | `docs/` contém `design/DESIGN.md` e `human_guide/{en,pt-BR}` obrigatórios; `spec/` só após kickoff; sem outra subpasta sem pedido | Layout previsível sem obrigar projeto pequeno a fabricar spec |
| D46 | `for_peoples` vira `human_guide` em regra, pacote, README e testes; sem alias e sem script | Um nome canônico evita deriva; migração no próximo toque |
| D47 | `DESIGN.md` registra Figma primeiro e decisões depois, incluindo desvios de SOLID; append-only; `none` quando vazio | Um registro durável para tudo que é design |
| D48 | `DESIGN.md` é arquivo único em inglês, fora da paridade | Duas cópias divergem; a paridade já protege o `human_guide` |
| D49 | Sem verificação mecânica nova: sem comando e sem mudança no `check` | O CLI não valida conteúdo nem autoria de link; conformidade fica na instrução e no CI do projeto |
| D50 | `core/design.md` para princípios; contrato concreto no módulo Java | Princípio é agnóstico de stack; interface e setter são idioma Java |
| D51 | `ComplexType<T>` imutável, construção validada, sem setter, com testes de validação | Só construção validada mais imutabilidade garantem "válido e seguro" |
| D52 | Nome `ComplexType<T>` | Descreve o problema e é reconhecível; `ValueObject` fica como equivalente |
| D53 | Early return com dois níveis, sem `else` após saída | Legível e auditável em review |
| D54 | Desvio de SOLID para o agente antes do código e registra em `DESIGN.md` | SOLID não é regra máxima; sem registro a exceção se perde |
| D55 | DIP = depender de interface; DI = construtor; borda compõe; sem service locator | Definição do usuário; torna a regra testável sem rede |
| D56 | Qualquer edição de teste existente exige confirmação prévia; novo teste não | Fecha o caminho de afrouxar o teste até passar |
| D57 | Contrato tem lista fechada (HTTP, CLI, biblioteca, formato, schema, eventos, config/env) | Lista verificável; "tudo observável" não delimita |
| D58 | Contrato exige diff, impacto, migração, sim explícito, registro na SPEC e `!`/`BREAKING CHANGE` | O consumidor precisa de registro que sobreviva à conversa |
| D59 | `core/environment.md` com `.env` local, `.env.example` versionado, rotação e secrets de CI | O pacote já proíbe commitar `.env` mas não ensina a trabalhar com ele |
| D60 | `ComplexType` no domínio; primitivo na borda, convertido na entrada | Protege invariantes sem cerimônia em DTO |
| D61 | `AGPL-3.0-or-later`, aviso e metadata, sem cabeçalho por arquivo | Recomendação da FSF, sem churn em cada diff |
| D62 | Titular George da Silva de Oliveira Júnior; ano de primeira publicação | Um titular único, registrado uma vez |
| D63 | `core/LICENSE.md` é o texto canônico; cópia literal para `LICENSE` | Entrega determinística e offline, sem variação do texto legal |
| D64 | E1: o pacote não tem `LICENSE` nem `docs/design`; isenção registrada em `core/README.md` | Ferramenta privada; o template legal não tem efeito dentro do próprio pacote |
| D65 | Release `v2.0.0` com tag anotada | Renomear regra e tornar docs/licença obrigatórios é breaking pela D38 |
| D66 | Quatro documentos novos + template; um dono por regra; `written-tests` e `commits` apontam para o dono | Evita contradição e permite atualizar uma regra sem caçar cópias |
| D67 | `core/README.md` separa DOCUMENTS de TEMPLATES | O agente sabe o que interpretar e o que copiar |
| D69 | Ciclo entrega regra em `core/ci-cd.md` + implementação de referência no pacote; sem template distribuído nem mudança no CLI | Normatiza prática comprovada; script varia por stack; arquivo gerenciado novo é contrato caro |
| D70 | Replay obrigatório para change de workflow quando Docker e `act` existirem; impossibilidade é relatada | Garante a verificação sem exigir Docker de toda máquina nem abrir caminho para mascarar |
| D71 | Replay cobre só `ci.yml` (todos os jobs); release/deploy ficam fora com motivo | Replay sem token não prova publicação; fatiar workflow violaria a regra |
| D72 | Script não é distribuído; o human guide documenta o padrão | Cada stack precisa de mounts e caches próprios; script gerenciado engessa |
| D73 | Procedimento em `docs/human_guide/{en,pt-BR}/ci.md`; sem `docs/ci.md` avulso | O guia é o lugar do humano; paridade já é verificada e o layout de `docs/` não muda |
| D74 | `v2.1.0` minor com tag anotada e `VERSION` | Regra nova é minor (D38); nada removido ou renomeado |
| D75 | `scripts/ci-local.sh` + `make ci-local`; lint cobre `scripts/*.sh` | Pré-checagem e `trap` ficam legíveis e cobertos por lint |
| D76 | Verificado = exit 0, todos os jobs verdes, mesmo arquivo, sem resíduo; `actionlint` fora do ciclo | Exit 0 sozinho não distingue job pulado de verde |
| D77 | Não-objetivos: Podman, macOS/Windows, `act` no CI, `actionlint` no pipeline, CLI/lock, branch protection/cache/`services:`, script distribuído | Portas adjacentes que diluem o ciclo |
| D78 | Sucesso = change validado sem push, um comando, tempo medido registrado, sem orçamento rígido | O custo é o push; prazo duro gera pressão para mascarar |
| D79 | Imagem padrão `catthehacker/ubuntu:act-latest`, sobrescrevível por `ACT_IMAGE` | Imagem já validada, com `sudo`, `curl` e `git`; imagem mínima exigiria reconstruir o runner |
| D80 | `act push -W .github/workflows/ci.yml -P ubuntu-latest=<imagem> --pull=false --container-architecture linux/amd64`, sem `-j`, artifact server, volumes ou `--container-options` | `-W` mantém o `release.yml` fora; o workflow não tem artefato nem mount a reproduzir |
| D81 | Pré-checagem exige `act`, `docker info` e imagem; pull só quando ausente; sem piso de versão | Erro claro antes de qualquer job; parse de versão criaria falso negativo |
| D82 | `trap` remove containers e volumes `act-CI-*`, preservando `act-toolcache` | Falha não deixa resíduo e o cache de actions continua útil |
| D83 | `tests/ci-local.bats` novo e autocontido, com stubs de `act`/`docker` | Prova pré-requisito, argv, exit e limpeza sem 2,4 GB nem minutos |
| D84 | `make lint` cobre `scripts/*.sh` | Script novo não pode entrar sem `shellcheck`/`shfmt` |
| D85 | Página `ci.md` em `en`/`pt-BR` com a estrutura do Fit.me adaptada, switcher e três links | Procedimento onde o humano procura; paridade verificada por `make docs` |
| D86 | Regra em seção própria entre EFFICIENCY e AGENT RULES, com um item na DoD e um em WHAT NOT TO DO | O procedimento fica junto dos agentes e a DoD é lida antes de encerrar |
| D87 | Pré-requisito ausente sai 1 com `ci-local: ...`; exit do `act` é propagado | Traduzir código do `act` esconderia a causa; D25 é do `aii` |
| D88 | `make ci-local` sem argumentos: todos os jobs, sem subset e sem timeout próprio; só `ACT_IMAGE` varia | Menos caminhos de teste; o `timeout-minutes` do workflow vale dentro do `act` |
| D89 | Script em POSIX `sh`, sem arrays e sem `pipefail` | Mantém a stack anunciada; o script não precisa de nada exclusivo de bash |
| D90 | Descrição de `ci-cd.md` no índice do núcleo menciona replay local | Seção nova fora do índice fica invisível para quem começa por ele |
| D91 | README raiz lista Docker e `act` como dependências opcionais de `make ci-local` | A seção Stack ficaria incompleta para quem for rodar o replay |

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
| Renomeação de docs quebrar links em consumidores | Alto | Nota de migração na release, migração no próximo toque e `docs-check` no CI do projeto |
| `DESIGN.md` virar cerimônia vazia | Médio | Decisões de software também entram; `none` explícito quando não há Figma; revisão no PR |
| Regra de teste bloquear trabalho legítimo | Médio | Uma confirmação pode cobrir contrato e edições nomeadas; registro no commit |
| Regra de contrato ignorada por pressa | Alto | Registro obrigatório na SPEC e `!` visível no histórico; revisão no merge |
| Template legal copiado com ano ou titular errado | Médio | Linha única no template; revisão do `LICENSE` no primeiro install |
| Núcleo crescer além do acionável | Médio | Um dono por regra, sem duplicação; revisão a cada release |
| `.env.example` derivar das chaves reais | Médio | Regra de sincronia e revisão; verificação mecânica adiada (D49) |
| Isenção E1 ser lida como violação por um agente | Baixo | Registro explícito em `core/README.md` |
| Imagem `act-latest` flutuar e divergir do `ubuntu-latest` | Médio | `ACT_IMAGE` configurável, divergência documentada, pin por digest como questão em aberto |
| Replay dar verde e o GitHub falhar (ou o contrário) | Médio | GitHub continua autoritativo; limitações documentadas; não é gate |
| Consumo de disco (~2,4 GB) e primeira execução lenta | Baixo | Storage e limpeza documentados; cache do `act` preservado |
| Falha do `act` ser confundida com falha do CI e levar a "consertar" o que não quebrou | Médio | Mensagens separam pré-requisito de falha de job; diferenças documentadas |
| Script de referência crescer e virar projeto paralelo | Médio | Escopo mínimo (sem mounts, artefatos, volumes) e script não distribuído |
| Regra ser lida como obrigatória em máquina sem Docker | Baixo | Texto condicional e relato da impossibilidade |
| Stub aprovar um argv que o `act` real rejeita | Baixo | AC-35 exige uma execução real registrada; o stub cobre só a montagem |

## 12. Questões em aberto

| Questão | Por que importa | Dono | Necessário até |
| --- | --- | --- | --- |
| Metadata de licença para stacks ainda não usados (Go, Rust, C#) | A regra só entra em vigor quando o primeiro projeto dessa stack existir | usuário | primeiro projeto da stack |
| `human_guide` ganha página `license.md` por idioma ou mantém seção no README? | A regra aceita seção; a página é mais descobrível, porém cria mais um arquivo a manter em paridade | usuário | primeira aplicação real |
| Ordem e prazo de migração dos repositórios existentes | Nenhum script migra `for_peoples`; cada repositório precisa de um toque | usuário | próximo toque em cada repositório |
| Variante de tipo complexo para TypeScript e Go | `ComplexType<T>` é Java; branded types e structs resolvem o mesmo problema de outra forma | usuário | primeiro módulo não-Java |
| Pinar a imagem por digest no `ACT_IMAGE` padrão? | Reproduzir exige pin, mas o digest envelhece e precisa de manutenção | usuário | próxima revisão do pipeline |
| Piso mínimo de versão do `act` (0.2.99 é a testada)? | Flags e comportamento mudam entre versões | usuário | primeiro consumidor que adotar a regra |
| Replay do `release.yml` limitado à validação de tag? | Pode ajudar em projeto com release assinado; ficou fora por publicar | usuário | primeiro projeto com release complexo |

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
| 2026-11-29 | Emenda D44 sobre tag leve `v1.0.0` e tags anotadas a partir de `v1.1.0` | Tag já publicada não deve ser reescrita |
| 2026-11-30 | Ciclo v2: layout de `docs/`, `DESIGN.md`, padrões de projeto, licença, `.env`, testes e contratos | Novas regras pedidas pelo usuário |
| 2026-11-30 | Status volta a "em aprovação" até o aceite do ciclo v2 | Ciclo novo exige aprovação explícita |
| 2026-11-30 | Aprovação do usuário; status alterado para aprovado (v2.0.0) | Fim do kickoff do ciclo v2 |
| 2026-11-30 | AC-21 corrigido: o módulo Java mantém as três regras de stack e adiciona `ComplexType` (AC-27) | Remover contradição entre AC-21 e AC-27 |
| 2026-12-06 | Ciclo v3: replay local da pipeline com `act`, regra em `core/ci-cd.md`, script de referência, testes e página do human guide | Pedido do usuário; prática comprovada no Fit.me |
| 2026-12-06 | Status volta a "em aprovação" até o aceite do ciclo v3 | Ciclo novo exige aprovação explícita |
| 2026-12-07 | Rodada 2: imagem, flags, pré-checagem, limpeza, testes de stub, lint, documentação e exit codes | Detalhes de implementação acordados |
| 2026-12-07 | Rodada 2b: dialeto POSIX `sh`, descrição no índice do núcleo e Stack do README | Convenções que faltavam explicitar |
| 2026-12-07 | Aprovação do usuário; status alterado para aprovado (v2.1.0) | Fim do kickoff do ciclo v3 |
