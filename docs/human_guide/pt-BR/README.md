[README](../../../README.md) | Português | [English](../en/README.md)

# AI Instructions

> Um pacote versionado de instruções para agentes de código. Ele instala as mesmas regras em todo repositório em que você trabalha e informa quando uma cópia local divergiu.
>
> A CLI instala, verifica e atualiza as regras; este guia explica como usá-la e o que o pacote contém.

## Instalação

Pré-requisitos: Linux, um `sh` POSIX e `git`, `sha256sum` e `diff` no `PATH`. `bats`, `shellcheck` e `shfmt` são necessários apenas para desenvolver o próprio pacote; Docker e `act` são opcionais, apenas para `make ci-local`.

```sh
git clone <repository-url> ~/Projects/ai-instructions
mkdir -p ~/.local/bin
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
aii install ~/Projects/my-service --version v2.0.0 --lang java
aii check ~/Projects/my-service
```

`aii init` grava `~/.config/aii/config` (ou `$XDG_CONFIG_HOME/aii/config`) com o caminho do pacote e as raízes varridas por `aii status`. `install` copia o conjunto gerenciado para `.ai-instructions/`, grava `.ai-instructions.lock` e adiciona um bloco gerenciado em `AGENTS.md`, `CLAUDE.md` e `.cursorrules`. O pacote não se instala em si mesmo: este clone é a fonte, não um consumidor. Passo a passo completo: [Instalação](installation.md).

## Stack

- Apenas Linux.
- `sh` POSIX.
- Dependências de runtime: `git`, `sha256sum` e `diff`.
- Dependências de desenvolvimento: `bats`, `shellcheck` e `shfmt`.
- Opcional: Docker e `act`, apenas para `make ci-local`.

## Contribuindo

### Pré-requisitos

- Linux, `git` e um `sh` POSIX.
- `bats`, `shellcheck` e `shfmt` para rodar os testes e o lint.
- Docker e `act` são opcionais, apenas para `make ci-local`.
- Leia [core/README.md](../../../core/README.md) primeiro.

### Normas do projeto

- Testes: rode `make test`; um teste existente só é editado com aprovação explícita.
- Documentação bilíngue: o inglês é a fonte e o `pt-BR` o espelha com a mesma ordem de títulos; `make docs` verifica a paridade e os links relativos.
- CI/CD: `ci.yml` valida e `release.yml` publica em uma tag; reproduza o workflow localmente com `make ci-local`.
- Normas completas: [core/README.md](../../../core/README.md).

## Documentação

- [Instalação](installation.md)
- [Uso](usage.md)
- [CI](ci.md)
- [README raiz](../../../README.md)

## O que o pacote contém

- [Commits e branches](../../../core/commits-and-branches.md) — formato de commit, nomes de branch, estratégia de merge, fluxo de trabalho e pull requests.
- [Testes escritos](../../../core/written-tests.md) — seleção de testes, cobertura, convenções de projeto, mocks e definição de pronto.
- [CI/CD](../../../core/ci-cd.md) — workflows do GitHub Actions, releases por tag, permissões e segurança.
- [Documentação](../../../core/documentation.md) — layout bilíngue, seletor de idioma, modelo do README raiz e paridade de tradução.
- [Módulo Java](../../../languages/java/INSTRUCTIONS.md) — groupId, ferramenta de build e versão do Java.
