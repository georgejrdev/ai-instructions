# Uso

## Visão geral dos comandos

| Comando | Propósito |
| --- | --- |
| `init` | Grava a configuração da CLI |
| `install` | Instala o pacote em um repositório |
| `update` | Move uma instalação para outra versão |
| `check` | Compara os arquivos instalados com o lock |
| `diff` | Mostra a diferença contra a versão instalada |
| `promote` | Copia alterações locais de volta para o pacote |
| `status` | Lista repositórios instalados e o estado deles |

Rode `aii --help` para a forma curta.

## init

```sh
aii init [--pack-path P] [--roots R]...
```

Grava `${XDG_CONFIG_HOME:-$HOME/.config}/aii/config` com `pack_path` e uma linha `roots` por raiz. O comando é idempotente: raízes repetidas são removidas e o arquivo é reescrito.

## install

```sh
aii install <repo> [--version vX] [--module L]... [--adopt] [--force]
```

Instala o conjunto gerenciado, grava o lock e garante os blocos.

- Sem lock: faz uma instalação nova.
- Mesma versão do lock, sem `--module` e sem `--force`: não altera nada e garante os blocos de novo.
- Mesma versão com `--module`: adiciona os módulos pedidos, como `update`.
- Mesma versão com `--force`: restaura todo arquivo gerenciado a partir da tag, grava `<file>.bak` para cada arquivo sobrescrito e recria arquivos ausentes. Este é o caminho de restauração.
- Versão diferente: comporta-se como `update`.
- `.ai-instructions/` existe sem lock: sai com 3 e não altera nada. `--adopt` grava o lock a partir do manifesto da tag, copia apenas arquivos ausentes, nunca sobrescreve e imprime os arquivos diferentes como `modified: <path>`.

## update

```sh
aii update <repo> [--version vX] [--module L]... [--force]
```

Move a instalação para `--version` (padrão: tag local mais recente). Se um arquivo gerenciado difere do lock, imprime `conflict: <path>` para cada um, não altera nada e sai com 3. Com `--force`, grava `<file>.bak` antes de sobrescrever. Arquivos presentes no lock antigo e ausentes no alvo são removidos apenas se não tiverem sido modificados. Módulos são aditivos.

## check

```sh
aii check [repo] [--ignore PATH]...
```

Imprime `ok`, `modified: <path>` ou `missing: <path>`. Sai com 0 quando está intacto e 1 em divergência. `--ignore` suprime um caminho apenas naquela execução; o próximo `check` o reporta de novo. Imprime `outdated: vA -> vB` quando existe uma tag local mais nova, sem alterar o código de saída. Sai com 4 quando a configuração ou o lock não existe.

## diff

```sh
aii diff [PATH] [repo]
```

Imprime um diff unificado entre o conteúdo da tag e o arquivo local. Sem `PATH`, compara todos os arquivos gerenciados modificados. Sai com 0 quando o conteúdo é idêntico, 1 quando difere e 4 em ambiente inválido.

## promote

```sh
aii promote [PATH]... [repo] [--branch B] [--include-new]
```

Copia arquivos gerenciados modificados para o clone local do pacote, cria um branch e commita apenas esses caminhos.

- Branch: `docs/promote-<repo-basename>-<UTC YYYYmmdd-HHMMSS>`, ou `--branch B`.
- Commit: `docs: promote changes from <repo-basename>`.
- Exige um pacote limpo; uma árvore de trabalho suja sai com 3.
- Nunca toca em `main` e nunca faz push.
- Em caso de sucesso, o clone do pacote fica no novo branch; revise e faça o merge nele.
- Arquivos novos exigem `--include-new` e precisam ficar em `core/` ou `modules/`.
- Sem nada modificado, imprime `Nothing to promote.` e sai com 0.

## status

```sh
aii status [--root R]... [--ignore PATH]...
```

Varre as raízes configuradas (ou os valores de `--root`) em busca de arquivos `.ai-instructions.lock` até quatro níveis de profundidade, ignorando `.git`. Imprime uma linha por repositório:

```text
/home/you/Projects/my-service  v1.0.0  ok
```

O estado é `ok`, `modified`, `missing` ou `outdated`. Sai com 0 quando todo repositório está `ok`, senão 1.

## Códigos de saída

| Código | Significado |
| --- | --- |
| 0 | Sucesso |
| 1 | Divergência |
| 2 | Erro de uso |
| 3 | Conflito ou operação abortada |
| 4 | Ambiente inválido |
| 5 | Falha de integridade ou rede |

## Resolver divergência

`check` reporta um arquivo gerenciado que não confere mais com o lock. Existem três decisões explícitas:

1. Restaurar a partir do pacote:

   ```sh
   aii install <repo> --force
   ```

   Na mesma versão, isso restaura todo arquivo gerenciado e grava `.bak` para os que sobrescreve. Para restaurar mudando de versão, use `aii update <repo> --version vX --force`.

2. Promover a alteração local para o pacote:

   ```sh
   aii diff <path> <repo>
   aii promote <path> <repo>
   ```

   Revise o branch no pacote e faça o merge pelo processo normal de branch e release.

3. Ignorar a divergência em uma execução:

   ```sh
   aii check <repo> --ignore <path>
   ```

   O próximo `check` reporta o arquivo de novo. Ignorar não altera o lock.

## Módulos

Um módulo adiciona regras para uma stack. Apenas módulos registrados em `.ai-instructions.lock` se aplicam.

```sh
aii install <repo> --version v1.0.0 --module java
```

Isso instala `modules/java/INSTRUCTIONS.md` e lista `java` no bloco gerenciado. Sem `--module`, nenhum módulo é instalado. Adicionar um módulo depois é um `update` aditivo.

`--lang` foi removido em 3.0.0; use `--module`. Um repositório instalado por uma versão anterior migra no primeiro `aii update`, sem reinstalar; um arquivo legado modificado localmente bloqueia o update e pede `--force` ou uma restauração.

## Fluxo típico

```sh
aii status
aii check ~/Projects/my-service
aii diff ~/Projects/my-service
```

Depois escolha uma opção:

```sh
aii install ~/Projects/my-service --force
```

```sh
aii promote ~/Projects/my-service
```

Para ir a um novo release:

```sh
aii update ~/Projects/my-service --version v1.1.0
aii check ~/Projects/my-service
```
