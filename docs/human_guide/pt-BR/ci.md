[README](README.md) | [English](../en/ci.md) | Português

# CI

O `.github/workflows/ci.yml` é o gate de validação. Ele tem três jobs independentes:

| Job | O que roda |
| --- | --- |
| `Lint` | Instala ShellCheck e shfmt 3.14.1, depois `make lint` |
| `Test` | Instala bats, depois `make test` |
| `Docs` | Roda `make docs` |

O workflow não tem artefato, cache, `services:` nem segredo.

O GitHub Actions é o gate autoritativo. O `act` é o espelho local usado antes do push: ele reproduz o mesmo arquivo de workflow, não uma cópia.

## Início rápido

Com Docker e `act` instalados:

```sh
make ci-local
```

O script confere os pré-requisitos, baixa a imagem do runner uma única vez, roda os três jobs e remove os containers e volumes que o act deixa para trás.

## Dependências

Medido em 2026-12-07 (Arch Linux, act 0.2.99):

| Componente | Tamanho | Usado por | Instalado por |
| --- | --- | --- | --- |
| `act` 0.2.99 | 22 MB | `make ci-local` | Desenvolvedor |
| Docker Engine 29.10.1 | não medido | `make ci-local` | Desenvolvedor |
| `catthehacker/ubuntu:act-latest` | 2,32 GB em disco | o container do job | Baixada na primeira execução |
| `act-toolcache` | cresce com as actions usadas | o replay | act |

A imagem do runner tem as ferramentas de que o workflow precisa; o host precisa apenas de Docker e `act`.

O `act` não substitui o GitHub Actions: ele reproduz o workflow em container e aproxima o runner hospedado.

## Instalando os pré-requisitos

Docker Engine da distribuição ou do repositório da Docker, para o daemon ser recente. O usuário precisa falar com o daemon (membro do grupo `docker`, após novo login).

O `act` é um binário único. Instale pelo gerenciador de pacotes quando houver, ou pelo script oficial:

```sh
curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
```

Alternativas: `brew install act`, a extensão `gh-act` do GitHub CLI, o repositório COPR no Fedora, o AUR no Arch, ou o tarball de release do GitHub.

Verifique:

```sh
act --version
docker info
make lint
make test
make docs
make ci-local
```

## O que o script faz

`scripts/ci-local.sh`:

1. Sai 1 quando o `act` não está no `PATH`, quando `docker info` falha ou quando o arquivo do workflow não existe.
2. Baixa a imagem do runner uma vez quando ela está ausente; nunca baixa quando já existe.
3. Roda `act push -W .github/workflows/ci.yml -P ubuntu-latest=<imagem> --pull=false --container-architecture linux/amd64`.
4. Propaga o exit code do `act` sem alteração.
5. Na saída, remove os containers e volumes cujo nome começa com `act-CI-`, preservando `act-toolcache`.
6. Não aceita argumentos; `ACT_IMAGE` é a única variável que muda o comportamento.

Por que cada flag importa:

- `-W .github/workflows/ci.yml` — reproduz só o workflow de CI; o `release.yml` nunca roda.
- `-P ubuntu-latest=...` — a imagem tem `sudo`, `curl` e `git`, que os passos de instalação do workflow precisam.
- `--pull=false` — a imagem já foi conferida ou baixada pelo script.
- `--container-architecture linux/amd64` — mantém a execução idêntica em host arm64.

## Armazenamento e limpeza

A imagem ocupa 2,32 GB em disco; o `act-toolcache` cresce com as actions que o workflow usa. Para limpar tudo:

```sh
docker rm -f $(docker ps -aq --filter name=act-CI-)
docker volume rm $(docker volume ls -q --filter name=act-CI-)
docker volume rm act-toolcache
docker image rm catthehacker/ubuntu:act-latest
```

## Workflow de release

O `.github/workflows/release.yml` roda só em tag `v*` e fica fora do replay (D71): ele publica com `GITHUB_TOKEN` e uma execução local não tem token real.

Ordem do job: valida que a tag corresponde ao `VERSION`, exige uma execução verde de CI que cubra o commit tagueado — uma execução no próprio commit da tag, ou uma execução na `main` cujo commit descenda dele — e só então publica as notas com `gh release create`. Execução ainda em andamento não é prova: o job nomeia o estado e continua seguro de reexecutar quando ela concluir.

Reexecutar é seguro: se a release já existe com o que ela deve conter, o job termina verde sem tocar nela; se existe como draft ou sem algum arquivo, o job falha dizendo o que falta. Release publicada é imutável — para corrigir, uma versão nova e uma tag nova.

O corte é manual e tem três atos: commit `chore(release): vX.Y.Z` atualizando o `VERSION`, CI verde na `main`, e tag anotada publicada com `git push origin vX.Y.Z` (nunca `--follow-tags`). Nenhuma tag é criada sem pedido explícito.

## Diferenças do runner hospedado

- A imagem aproxima o `ubuntu-latest`; versões pré-instaladas podem derivar das do GitHub.
- Os jobs Docker do act rodam como `linux/amd64`; em host arm64 isso significa emulação.
- O cache do GitHub e `services:` não são reproduzidos.
- A tag `act-latest` flutua; defina `ACT_IMAGE` com um digest para reproduzir uma execução específica.
- A primeira execução também baixa a imagem; as seguintes reaproveitam o `act-toolcache`, mas os passos de instalação do próprio workflow continuam baixando suas ferramentas a cada execução.

## Evidência

Medido em 2026-12-07 neste repositório (Arch Linux, x86_64, act 0.2.99, Docker 29.10.1, imagem `catthehacker/ubuntu:act-latest`, 2,32 GB em disco):

| Execução | Comando | Exit | Tempo de parede | Jobs |
| --- | --- | --- | --- | --- |
| Primeira (imagem baixada) | `make ci-local` | 0 | 27 s | `Lint`, `Test` e `Docs` verdes |
| Segunda (imagem e toolcache presentes) | `make ci-local` | 0 | 28 s | `Lint`, `Test` e `Docs` verdes |

Por job na primeira execução: `Docs` ~0,2 s, `Lint` ~12,5 s (quase tudo `apt-get` de ShellCheck e shfmt), `Test` ~26 s (quase tudo `apt-get` do bats, depois `make test` com 59 testes).

Depois das duas execuções, `docker ps -a --filter name=act-CI-` e `docker volume ls -q --filter name=act-CI-` vieram vazios; o `act-toolcache` permaneceu.

A segunda execução confirmou que o toolcache é reaproveitado, mas não encurta o tempo de forma mensurável: o workflow instala as próprias ferramentas toda vez, então o tempo é ditado pelos passos de instalação, não pelas actions.

Os logs contêm `sudo: unable to resolve host <hostname>: Name or service not known` nos jobs `Lint` e `Test`. O aviso vem da resolução de nome do container e não afeta o exit code: os dois jobs terminaram verdes.
