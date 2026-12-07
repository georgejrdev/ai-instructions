[README](../../../README.md) | Português | [English](../en/README.md)

# AI Instructions

Um pacote versionado de instruções para agentes de código. Ele instala as mesmas regras em todo repositório em que você trabalha, registra a versão instalada e um hash SHA-256 por arquivo, e informa quando uma cópia local divergiu. Em vez de copiar Markdown à mão, você instala, verifica e atualiza com uma CLI.

## O que o pacote contém

- [Commits e branches](../../../core/commits-and-branches.md) — formato de commit, nomes de branch, estratégia de merge, fluxo de trabalho e pull requests.
- [Testes escritos](../../../core/written-tests.md) — seleção de testes, cobertura, convenções de projeto, mocks e definição de pronto.
- [CI/CD](../../../core/ci-cd.md) — workflows do GitHub Actions, releases por tag, permissões e segurança.
- [Documentação](../../../core/documentation.md) — layout bilíngue, seletor de idioma e paridade de tradução.
- [Módulo Java](../../../languages/java/INSTRUCTIONS.md) — groupId, ferramenta de build e versão do Java.

## Requisitos

- Linux e um `sh` POSIX.
- `git`, `sha256sum` e `diff` no `PATH`.
- `bats`, `shellcheck` e `shfmt` apenas para rodar os testes e o lint do próprio pacote.

## Instalação

```sh
git clone <repository-url> ~/Projects/ai-instructions
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
```

`aii init` grava `~/.config/aii/config` (ou `$XDG_CONFIG_HOME/aii/config`) com o caminho do pacote e as raízes varridas por `aii status`.

## Início rápido

```sh
aii install ~/Projects/my-service --version v1.0.0 --lang java
aii check ~/Projects/my-service
```

`install` copia o conjunto gerenciado para `.ai-instructions/`, grava `.ai-instructions.lock` e adiciona um bloco gerenciado em `AGENTS.md`, `CLAUDE.md` e `.cursorrules`.

## Para agentes de IA

As instruções ficam em [core/README.md](../../../core/README.md). Leia esse arquivo primeiro e depois os documentos para os quais ele aponta. As cópias instaladas apontam para `.ai-instructions/core/README.md`.

## Documentação

- [Instalação](installation.md)
- [Uso](usage.md)
- [CI](ci.md)
- [README raiz](../../../README.md)
