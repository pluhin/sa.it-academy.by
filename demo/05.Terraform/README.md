# Занятие 05 — Terraform / Terragrunt

Файлы с занятия. Инфраструктуру катаем на **Proxmox** — это наш «учебный
облачный провайдер»: код реально создаёт LXC-контейнеры на ноде `pve`.
Провайдер — `bpg/proxmox` `0.111.1`.

> **В сети ОЦ работаем через OpenTofu (`tofu`), а не `terraform`.** Домены
> HashiCorp оттуда недоступны: нельзя ни поставить бинарь
> (`releases.hashicorp.com`), ни сделать `init` — провайдеры тянутся из
> `registry.terraform.io`, который тоже закрыт. У OpenTofu свой реестр
> (`registry.opentofu.org`), в нём `bpg/proxmox` есть. Синтаксис `.tf`
> одинаковый, флаги и вывод тоже — меняется только имя команды.

| Папка | Что показывает | Файлы |
|---|---|---|
| `terraform_demo_01_first_resource` | provider, первый ресурс, `init → plan → apply → destroy` | `main.tf`, `providers.tf`, `versions.tf` |
| `terraform_demo_02_variables_outputs` | `variables`, `outputs`, `tfvars`, идемпотентность | + `variables.tf`, `outputs.tf`, `terraform.tfvars.example` |
| `terraform_demo_03_module` | свой модуль и вызов его дважды (DRY) | `main.tf` + `modules/lab-host/` |
| `terraform_demo_04_terragrunt` | Terragrunt: `dev`/`prod` из одного модуля, `run --all` | `live/root.hcl`, `live/dev`, `live/prod` |
| `terraform_demo_05_cicd` | тот же код в пайплайне: `fmt → validate → plan → apply` | `.gitlab-ci.yml`, `workflows/terraform.yaml` |

## Что нужно до старта

Оба инструмента — статические бинарники, на учебных машинах ставим их в
`~/bin` без root (`sudo` там спрашивает пароль):

```bash
mkdir -p ~/bin && export PATH="$HOME/bin:$PATH"
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc

TOFU_VER=$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
  https://github.com/opentofu/opentofu/releases/latest)
TOFU_VER=${TOFU_VER##*/tag/v}
curl -fsSL -o /tmp/tofu.zip \
  "https://github.com/opentofu/opentofu/releases/download/v${TOFU_VER}/tofu_${TOFU_VER}_linux_amd64.zip"
unzip -oq /tmp/tofu.zip -d /tmp/tofu_x
install -m755 /tmp/tofu_x/tofu ~/bin/tofu && rm -rf /tmp/tofu.zip /tmp/tofu_x
tofu version

curl -fsSL -o ~/bin/terragrunt \
  https://github.com/gruntwork-io/terragrunt/releases/latest/download/terragrunt_linux_amd64
chmod +x ~/bin/terragrunt && terragrunt --version
```

Версию OpenTofu берём из редиректа `/releases/latest`, а не из GitHub API: у
API лимит на анонимные запросы, а на занятии все сидят за одним IP и упираются
в него на первой же минуте.

Ещё две вещи:

```bash
[ -f ~/.ssh/id_rsa ] || ssh-keygen -t rsa -b 4096 -N "" -f ~/.ssh/id_rsa
```

Ключ нужен не «на всякий случай»: он попадает в `user_account.keys`, а
provisioner по нему заходит в свежий контейнер.

Доступ к Proxmox — через переменные окружения, в код они не попадают:

```bash
export PROXMOX_VE_ENDPOINT='https://<адрес-ноды>:8006/'
export PROXMOX_VE_API_TOKEN='<user>@pve!<token>=<uuid>'
export PROXMOX_VE_INSECURE=true
```

Провайдер читает их сам — поэтому блок `provider "proxmox" {}` в коде пустой.
Удобнее держать их в отдельном файле вне git и подгружать перед каждым демо:

```bash
set -a && . ../../.env/secret && set +a
```

## Как повторить у себя

**Демо 1 — первый ресурс.**

```bash
cd terraform_demo_01_first_resource
tofu init
tofu plan      # "1 to add" — ничего ещё не создано
tofu apply     # контейнер 990001, hostname tf-demo
tofu apply     # "0 to add, 0 to change, 0 to destroy" — идемпотентность
ssh root@192.168.210.1
tofu destroy
```

На занятии между двумя `apply` правили `memory.dedicated` 512 → 1024: `plan`
показывает `1 to change`, `apply` меняет память на живом контейнере, не
пересоздавая его.

**Демо 2 — переменные и outputs.**

```bash
cd terraform_demo_02_variables_outputs
tofu init && tofu apply
tofu output                    # id / hostname / ip
tofu apply -var memory=1024    # точечный diff, update in-place
tofu apply -var demo_id=2      # другая машина (990002) из тех же файлов
tofu destroy -var demo_id=2 && tofu destroy
```

`terraform.tfvars.example` — шаблон: копируем в `terraform.tfvars` и правим под
себя. Пароль туда лучше не писать, а передавать через окружение:
`export TF_VAR_lxc_password='...'`.

**Демо 3 — модуль.**

```bash
cd terraform_demo_03_module
tofu init && tofu apply        # tf-web (990011) и tf-db (990012) из одного модуля
tofu output
tofu destroy
```

**Демо 4 — Terragrunt.**

```bash
cd terraform_demo_04_terragrunt/live
terragrunt run --all plan
terragrunt run --all apply     # dev (990021) + prod (990031) одной командой
terragrunt run --all destroy
```

Модуль лежит в одном месте (`terraform_demo_03_module/modules/lab-host`),
`live/dev` и `live/prod` только передают разные `inputs`. Провайдер приезжает
из `root.hcl` через `generate` — в юнитах его нет.

**Демо 5 — CI/CD.** Тот же код, но запускает его пайплайн. Файлы смотрим,
как устроены стадии: на MR/PR — `fmt → validate → plan`, `apply` — на
дефолтной ветке (GitHub) или по кнопке (GitLab).

## На чём спотыкаются

- **`destroy` после каждого демо.** VMID и IP у демок фиксированные
  (`9900xx`, `192.168.210.x`), второй запуск без `destroy` упрётся в занятый
  VMID.
- **`file()` считается на `plan`, а не на `apply`.** Если ключа
  `~/.ssh/id_rsa` нет, `plan` падает с `no file exists at "~/.ssh/id_rsa"` —
  ещё до всякого Proxmox. Поэтому в пайплайне есть отдельный шаг, который
  генерирует ключ.
- **Раннер для демо 5 — только self-hosted и только в лабораторной сети.** С
  `ubuntu-latest` API Proxmox ещё виден (у ноды публичный адрес), а адреса
  `192.168.x` уже нет, и provisioner до контейнера не достучится.
- **`workflows/terraform.yaml` сам по себе не запустится.** GitHub берёт
  workflow только из `.github/workflows/` в корне репозитория. Здесь файл
  лежит рядом с демо, чтобы его было видно; чтобы он поехал — скопировать в
  корень и поправить `working-directory` и ветку в `on.push` под свой
  репозиторий.
- **Terragrunt 1.x уже по умолчанию зовёт `tofu`**, экспортировать
  `TG_TF_PATH=tofu` не нужно. Это нужно только на старых версиях или если
  рядом лежит ещё и бинарь `terraform`.
- **Секреты в CI.** GitLab → Settings → CI/CD → Variables (Masked, Protected),
  GitHub → Settings → Secrets and variables → Actions. Имена те же:
  `PROXMOX_VE_ENDPOINT`, `PROXMOX_VE_API_TOKEN`, `PROXMOX_VE_INSECURE`.

Разбор теории и те же демки с комментариями — в основном репозитории курса,
папка `05.Terraform/`.

## History

```bash
  214  cd 05.Terraform/
  215  ls
  216  clear
  217  cd terraform_demo_01_first_resource/
  218  ls
  219  vim main.tf
  220  vim providers.tf
  221  set -a && . ../../.env/secret && set +a
  222  terraform
  223  tofu
  224  TG_TF_PATH=tofu
  225  terraform
  226  tofu init
  227  ls -la
  228  vim main.tf
  229  tofu plan
  230  tofu apply
  231  vim main.tf
  232  tofu plan
  233  tofu apply
  234  tofu destroy
  235  cd ../
  236  cd terraform_demo_02_variables_outputs/
  237  ls
  238  vim main.tf
  239  vim variables.tf
  240  tofu init
  241  tofu plan
  242  tofu apply
  243  vim variables.tf
  244  vim main.tf
  245  vim outputs.tf
  246  tofu output
  247  tofu apply -var memory=1024
  248  tofu destroy
  249  cd ../
  250  cd terraform_demo_03_module/
  251  ls
  252  vim modules/lab-host/main.tf
  253  vim modules/lab-host/versions.tf
  254  cat main.tf
  255  vim main.tf
  256  vim modules/lab-host/main.tf
  257  vim main.tf
  258  tofu init
  259  tofu plan
  260  tofu apply
  261  tofu output
  262  tofu destroy
  263  cd ../
  264  cd terraform_demo_04_terragrunt/
  265  ls
  266  vim live/root.hcl
  267  vim live/dev/terragrunt.hcl
  268  vim live/prod/terragrunt.hcl
  269  history | grep TG_
  270  cd live/dev/
  271  terragrunt init
  272  terragrunt plan
  273  terragrunt apply
  274  cd ../
  275  terragrunt run --all plan
  276  terragrunt run --all apply
  277  terragrunt run --all destroy
  278  history
```
