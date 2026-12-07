# Занятие 06 — IaC Workshop: OpenTofu + Terragrunt на Proxmox

Код с воркшопа. Один модуль поднимает **шесть машин** на ноде `pve`: три
LXC-контейнера и три виртуалки. Это не одноразовый стенд — на этих машинах
дальше живут занятия **08 (Ansible)** и **11 (Kubernetes)**.

> **Работаем через OpenTofu (`tofu`), а не `terraform`.** Домены HashiCorp из
> сети ОЦ недоступны: ни бинарь не поставить (`releases.hashicorp.com`), ни
> `init` не сделать (`registry.terraform.io`). У OpenTofu свой реестр, в нём
> `bpg/proxmox` есть. Синтаксис `.tf` одинаковый, меняется только имя команды.
> Terragrunt 1.x по умолчанию зовёт `tofu`, но на всякий случай
> `export TG_TF_PATH=tofu`.

## Что лежит

```
modules/proxmox-hosts/   модуль: 3 контейнера + 3 ВМ, вся логика здесь
terraform/               обычный корень — tofu apply -var student_id=NN
live/                    то же самое через Terragrunt
  root.hcl               общий кусок: provider и node_name
  groups/example/        образец юнитов на двух студентов
```

Разница между двумя студентами — только `student_id` и `pool_id`. Всё
остальное модуль считает сам.

## Что создаётся

| Ресурс | Имя | VMID | IP | Дальше нужен в |
| --- | --- | --- | --- | --- |
| LXC | `ws-<id>` | `200<id>` | `192.168.201.<id>` | 08. Ansible |
| LXC | `sa-<n>` / `sa-<n+1>` | `300<n>` / `300<n+1>` | `192.168.202.<n>` / `.<n+1>` | 08. Ansible |
| ВМ | `k3s-<id>` | `130<id>` | `192.168.203.<id>` | 11. Kubernetes (k3s) |
| ВМ | `k8s-<n>` / `k8s-<n+1>` | `180<n>` / `180<n+1>` | `192.168.208.<n>` / `.<n+1>` | 11. Kubernetes (kubespray) |

`<id>` — ваш `student_id`, `<n> = student_id * 2 - 1`. VMID собирается
приписыванием индекса к префиксу, а не арифметикой: у `student_id = 7` это
`2007`, `30013`/`30014`, `1307`, `18013`/`18014`. Префикс сети `/16`, шлюз
`192.168.37.1`.

Контейнеры ставятся из шаблона и получают адрес сразу. Виртуалки — **полные
клоны** шаблона `710` с cloud-init: адрес объявлен в коде, а не берётся по
DHCP, поэтому все три клона стартуют параллельно.

## Что нужно до старта

```bash
mkdir -p ~/bin && export PATH="$HOME/bin:$PATH"

TOFU_URL=$(curl -fsSL https://api.github.com/repos/opentofu/opentofu/releases/latest \
  | grep -o 'https://[^"]*tofu_[^"]*linux_amd64\.zip' | head -1)
curl -fsSL -o /tmp/tofu.zip "$TOFU_URL" && unzip -oq /tmp/tofu.zip -d /tmp/tofu_x
install -m755 /tmp/tofu_x/tofu ~/bin/tofu && rm -rf /tmp/tofu.zip /tmp/tofu_x

curl -fsSL -o ~/bin/terragrunt \
  https://github.com/gruntwork-io/terragrunt/releases/latest/download/terragrunt_linux_amd64
chmod +x ~/bin/terragrunt
```

Креды берём из окружения — в код они не попадают никогда:

```bash
export PROXMOX_VE_ENDPOINT='https://<адрес-ноды>:8006/'
export PROXMOX_VE_API_TOKEN='studentNN@pve!tf=<uuid>'
export PROXMOX_VE_INSECURE=true
export TG_TF_PATH=tofu
```

> Кавычки **одинарные**: в токене есть `!`, в двойных кавычках bash попробует
> раскрыть его как историю и ответит `event not found`.

Нужен ssh-ключ — модуль кладёт публичную часть в каждую машину:

```bash
[ -f ~/.ssh/id_rsa ] || ssh-keygen -t rsa -b 4096 -N "" -f ~/.ssh/id_rsa
```

И машина, с которой видно лабораторную сеть `192.168.0.0/16`.

## Как повторить: обычный OpenTofu

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # вписать свои student_id и pool_id
tofu init
tofu plan
tofu apply
tofu output
```

Обе переменные обязательны: дефолтов у них нет, а токен имеет права только на
свой пул. Второй `apply` подряд должен сказать `0 added, 0 changed,
0 destroyed` — это и есть идемпотентность.

Проверка, что всё поднялось:

```bash
ssh root@192.168.201.<id>       # контейнер ws,  пароль QwertY_13
ssh root@192.168.202.<n>        # контейнер sa
ssh student@192.168.203.<id>    # виртуалка k3s, пользователь cloud-init
```

## Как повторить: Terragrunt

Свой юнит — папка с одним `terragrunt.hcl` по образцу
`live/groups/example/student-01/`:

```bash
cd live/groups/<группа>/student-NN
terragrunt init
terragrunt plan
terragrunt apply
```

`include` подтягивает `root.hcl` с общим `provider`, `terraform.source`
указывает на тот же модуль. Преподаватель одной командой катает всю группу:

```bash
cd live/groups/<группа>
terragrunt run --all plan
```

Стейт у обычного корня и у Terragrunt **разный**, поэтому если машины уже
созданы через `terraform/`, план в Terragrunt не будет пустым — он не знает о
чужом стейте и захочет создать всё заново.

## ⛔ Машины не удаляем

`tofu destroy` / `terragrunt destroy` на этом воркшопе — только у
преподавателя, в конце курса. Контейнеры нужны на занятии **08**, виртуалки —
на **11**. Снесёте — поднимать заново перед теми занятиями.

Отдельно: Proxmox снимает права на VMID вместе с удалением гостя, так что после
`destroy` слушателю нужно заново выдать ACL, иначе `apply` упрётся в `403`.
