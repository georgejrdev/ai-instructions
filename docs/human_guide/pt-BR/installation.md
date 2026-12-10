# Instalação

## Requisitos

- Linux.
- Os utilitários de runtime fornecidos pelo sistema operacional (POSIX, coreutils, util-linux) no `PATH`: `sh`, `git`, `sha256sum`, `diff`, `awk`, `sed`, `head`, `paste`, `tr`, `mktemp`, `cat`, `rm`, `rmdir`, `mkdir`, `cp` e `mv`.
- Um clone local do pacote. `diff` e `promote` leem a versão instalada desse clone.
- `make`, `bats`, `shellcheck` e `shfmt` apenas para desenvolver o próprio pacote.
- A lista completa, com licenças e escopos, está no [inventário de dependências](../../dependencies.md).

## Bootstrap

Clone o pacote e crie um link para a CLI em um diretório que já esteja no `PATH`:

```sh
git clone <repository-url> ~/Projects/ai-instructions
ln -s ~/Projects/ai-instructions/bin/aii ~/.local/bin/aii
```

A CLI não é vendorizada nos repositórios consumidores. Existe uma ferramenta e muitas cópias instaladas dos dados dela.

## Configurar a CLI

```sh
aii init --pack-path ~/Projects/ai-instructions --roots ~/Projects
```

`init` grava `${XDG_CONFIG_HOME:-$HOME/.config}/aii/config`:

```text
pack_path=/home/you/Projects/ai-instructions
roots=/home/you/Projects
```

- `--pack-path` usa por padrão o pacote que contém o `bin/aii` em execução.
- `--roots` usa por padrão `$HOME/Projects` quando existe, senão `$HOME`.
- O caminho do pacote precisa ser um repositório git.
- Rodar `init` de novo reescreve o arquivo com raízes ordenadas e únicas; não duplica entradas.

## Instalar em um repositório

```sh
aii install ~/Projects/my-service --version v1.0.0 --module java
```

O alvo precisa ser um repositório git. `--version` usa por padrão a tag local mais recente. `--module` é aditivo e pode ser repetido.

`install` grava:

- `.ai-instructions/core/*.md` — os documentos do núcleo, incluindo `core/README.md`.
- `.ai-instructions/modules/<name>/INSTRUCTIONS.md` — um arquivo por módulo declarado.
- `.ai-instructions.lock` — versão, origem, módulos e um hash SHA-256 por arquivo gerenciado.
- Um bloco gerenciado em `AGENTS.md`, `CLAUDE.md` e `.cursorrules`.

Um arquivo inexistente é criado. Um arquivo existente mantém tudo o que está fora dos marcadores.

## Verificar a instalação

```sh
aii check ~/Projects/my-service
```

`check` imprime `ok` e sai com 0 quando todo hash confere. Imprime `modified: <path>` ou `missing: <path>` e sai com 1 quando um arquivo divergiu. Quando existe uma tag local mais nova, também imprime `outdated: vA -> vB` sem alterar o código de saída.

`check` nunca usa a rede.

## Atualizar o clone do pacote

A CLI não tem auto-update e nunca usa a rede. Versões novas chegam pelo git:

```sh
git -C ~/Projects/ai-instructions pull --tags
```

Depois disso, `aii update <repo>` pode mover um consumidor para a nova tag.

## Atualizar um repositório

```sh
aii update ~/Projects/my-service --version v1.1.0
```

`update` aborta com código 3 e não altera nada quando um arquivo gerenciado difere do lock. Com `--force`, copia cada arquivo sobrescrito para `<file>.bak` antes. O conteúdo novo é preparado e verificado antes de qualquer arquivo gerenciado ser substituído, então um arquivo do pacote ausente ou ilegível deixa a instalação intacta; se o sistema de arquivos falhar no meio da troca, `aii check` reporta o estado parcial.

## Migrando de 2.x

`--lang` foi removido em 3.0.0; use `--module`. Um repositório instalado por uma versão anterior migra no primeiro `aii update`, sem reinstalar: o `languages/<module>/INSTRUCTIONS.md` legado é substituído por `modules/<module>/INSTRUCTIONS.md` e o lock é regravado. Um arquivo legado modificado localmente bloqueia o update com `conflict:`; rode `aii update --force` para guardar um `.bak`, ou restaure o arquivo antes.

## O arquivo de lock

`.ai-instructions.lock` é um arquivo orientado a linhas, legível com `sh` e sem `jq`:

```text
# ai-instructions lock v1
version=1.0.0
source=https://github.com/you/ai-instructions.git
installed_at=2026-11-28T12:00:00Z
module=java
9e0c4e571db69ac28f334cf2d3423304e3459437ab8ee4371db145adf32c3ba9  core/written-tests.md
```

Os caminhos são relativos a `.ai-instructions/` e ordenados. `source` é a URL de `origin` do pacote quando existe, senão o caminho local.

## Blocos gerenciados

O bloco é inserido entre `<!-- ai-instructions:begin -->` e `<!-- ai-instructions:end -->`. O conteúdo fora dos marcadores nunca é tocado.

```markdown
<!-- ai-instructions:begin -->
## AI instructions

Follow the instructions in `.ai-instructions/core/README.md` and the documents it links to.

Precedence: explicit user instruction > `.ai-instructions/` > repository conventions > general practice.

Installed modules: java.

Verify with `aii check`.
<!-- ai-instructions:end -->
```

Sem módulos, a linha fica `Installed modules: none.`

## Solução de problemas

- `configuration not found`: rode `aii init`.
- `pack path not found` ou `pack is not a git repository`: corrija `pack_path` na configuração.
- `no .ai-instructions.lock found`: o caminho não é um repositório consumidor, ou a instalação não terminou.
- `tag not found in pack`: rode `git -C <pack> fetch --tags`.
- `directory .ai-instructions/ exists without a lock`: rode de novo com `--adopt` depois de revisar os arquivos existentes.
- `conflict: <path>` durante `update`: rode `aii diff` e escolha restaurar, promover ou ignorar. Use `--force` apenas quando a estratégia de `.bak` for aceitável.
- O workflow de release falha na tag: a tag precisa ser exatamente `v` mais o conteúdo de `VERSION`.
