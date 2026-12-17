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

## Вебка Proxmox

Машины видно не только в выводе `tofu`. Веб-интерфейс Proxmox:

```
https://<proxmox-host>:8006/
```

Логин `studentN@pve`, realm в выпадающем списке — **Proxmox VE authentication
server** (не Linux PAM), пароль у преподавателя. Сертификат самоподписанный,
браузер ругнётся — это нормально.

Токен из `PROXMOX_VE_API_TOKEN` в вебку не пускает: он только для API.

Внутри видно свой пул `student-NN` со своими гостями. Можно открыть консоль,
посмотреть конфиг, запустить и остановить машину, поглядеть вкладку Cloud-Init
у клона. Создавать и удалять гостей руками нельзя — и не нужно: всё, что
создано мимо кода, при следующем `apply` разъедется со стейтом.

Чужие пулы не показываются — прав на них нет.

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

## Добавить себе машин

Квота — **пять машин каждого типа**, базовый набор занимает только часть.
Остальное добирается счётчиками, код менять не надо. В своём
`terragrunt.hcl`:

```hcl
inputs = {
  student_id = 1
  pool_id    = "student-01"

  env_host_count = 4
  k3s_node_count = 2
  k8s_node_count = 3
}
```

и `terragrunt apply`. Без Terragrunt — то же самое через `-var`:

```bash
tofu apply -var student_id=1 -var pool_id=student-01 -var env_host_count=4
```

| Переменная | По умолчанию | Максимум | Что добавляет |
| --- | --- | --- | --- |
| `env_host_count` | 2 | 5 | контейнеры `sa-*`, `192.168.202.x` |
| `k3s_node_count` | 1 | 5 | виртуалки k3s, `192.168.203.x` |
| `k8s_node_count` | 2 | 5 | виртуалки k8s, `192.168.208.x` |

Второй `ws` добавить нельзя — он всегда один.

Выше пяти модуль не пустит: сработает `validation` и скажет, почему. Права на
запасные VMID выданы заранее, при онбординге, так что просить ничего не надо.

**Откуда берутся адреса.** Базовые машины занимают индексы `student_id` или
пару `id*2-1` / `id*2`, а всё сверх этого — запасную полосу со 101, по формуле
`100 + (id-1) * запасов_на_тип + i`. У первого студента третий контейнер это
`sa-101`, VMID `300101`, адрес `192.168.202.101`; у второго — `sa-104` и
`192.168.202.104`. Полосы у студентов не пересекаются, занять чужой адрес
счётчиком невозможно.

> ⚠️ **Понижать счётчик — значит удалять машину.** Proxmox снимает права на
> VMID вместе с гостем, и вернуть его потом сможет только преподаватель.
> Повышаем охотно, понижаем осознанно.

## ⛔ Машины не удаляем

`tofu destroy` / `terragrunt destroy` на этом воркшопе — только у
преподавателя, в конце курса. Контейнеры нужны на занятии **08**, виртуалки —
на **11**. Снесёте — поднимать заново перед теми занятиями.

Отдельно: Proxmox снимает права на VMID вместе с удалением гостя, так что после
`destroy` слушателю нужно заново выдать ACL, иначе `apply` упрётся в `403`.

- terraform apply
- ssh key copy to bastion

```bash
ssh-copy-id -o PubkeyAuthentication=no -i ~/.ssh/id_ed25519.pub -p <порт>
```

- setup ssh agent on local host

ssh config ~/.ssh/config
```
Host ec_bastion
  User jump_sa
  Port <порт>
  HostName <бастион>
Host 192.168.201.* 192.168.202.* 192.168.203.* 192.168.204.* 192.168.205.* 192.168.208.*
  ProxyJump ec_bastion
```

- connect (example)

```bash
user@sa2-demo:~/devops/06.Terraform.Workshop/terraform$ ssh student@192.168.208.9
** WARNING: connection is not using a post-quantum key exchange algorithm.
** This session may be vulnerable to "store now, decrypt later" attacks.
** The server may need to be upgraded. See https://openssh.com/pq.html
Linux k8s-9 6.1.0-53-cloud-amd64 #1 SMP PREEMPT_DYNAMIC Debian 6.1.187-1 (2026-09-07) x86_64

The programs included with the Debian GNU/Linux system are free software;
the exact distribution terms for each program are described in the
individual files in /usr/share/doc/*/copyright.

Debian GNU/Linux comes with ABSOLUTELY NO WARRANTY, to the extent
permitted by applicable law.
Last login: Mon Dec  7 17:42:40 2026 from 192.168.204.82
student@k8s-9:~$
```
## На чём спотыкались на занятии

- **Ноль в номере.** Пользователь без нуля, пул с нулём: токен
  `student1@pve!tf=…`, а `pool_id = "student-01"`. Перепутать легко, ответ
  будет `401`.
- **Кавычки.** Токен экспортировать только в **одинарных** кавычках: в двойных
  bash раскрывает `!tf` как историю и отвечает `event not found`. И если
  копируете команду из мессенджера, он подменяет `'` и `"` на типографские
  `‘’` `“”` — bash их за кавычки не считает, аргумент `-H` разваливается по
  пробелу, заголовок до сервера не доезжает. Набирайте руками или копируйте
  отсюда.
- **Лишний слеш.** `PROXMOX_VE_ENDPOINT` заканчивается слешем, поэтому
  `"$PROXMOX_VE_ENDPOINT/api2/json/version"` даёт `//api2/...`, а на двойной
  слеш Proxmox отвечает `500` независимо от токена. Пишите
  `"${PROXMOX_VE_ENDPOINT%/}/api2/json/version"`.
- **`401` без заголовка.** Запрос вообще без `Authorization` тоже даёт `401`,
  так что `401` сам по себе не означает «токен протух» — сначала проверьте
  форму переменной: `echo $PROXMOX_VE_API_TOKEN | cut -c1-16`.
- **`WARN: Systemd 249 detected. You may need to enable nesting.`** при создании
  контейнеров — косметика. Непривилегированный LXC с современным systemd, у
  Proxmox это предупреждение на всякий случай. Контейнеры поднимаются, юниты с
  `PrivateTmp` работают, nginx и apache на занятии 08 встанут нормально.

## History

```bash
  283  cd 06.Terraform.Workshop/
  284  ls
  285  tofu version
  286  history | grep set
  287  cd ../../
  288  cd devops/05.Terraform/
  289  ls -la
  290  cd ../../
  291  export PROXMOX_VE_ENDPOINT='https://<адрес-ноды>:8006/'
  292  export PROXMOX_VE_API_TOKEN='student5@pve!tf=<токен>'
  293  export PROXMOX_VE_INSECURE=true
  294  export TG_TF_PATH=tofu
  295  env | grep PROX
  296  clear
  297  ssh-copy-id -o PubkeyAuthentication=no -i~/.ssh/id_ed25519.pub -p <порт> jump_sa@<бастион>
  298  ssh-copy-id -o PubkeyAuthentication=no -i ~/.ssh/id_ed25519.pub -p <порт> jump_sa@<бастион>
  299  ssh -p <порт> jump_sa@<бастион>
  300  clear
  301  ls
  302  cd devops/
  303  06.Terraform.Workshop/
  304  cd 06.Terraform.Workshop/
  305  ls
  306  ls -la
  307  vim modules/proxmox-hosts/variables.tf
  308  vim modules/proxmox-hosts/containers.tf
  309  vim modules/proxmox-hosts/locals.tf
  310  vim modules/proxmox-hosts/variables.tf
  311  vim terraform/main.tf
  312  cd terraform/
  313  ls
  314  tofu
  315  tofu init
  316  tofu plan  -var student_id=5 -var pool_id=student-05
  317  tofu apply -var student_id=5 -var pool_id=student-05
  318  ssh root@192.168.208.9
  319  ssh root@192.168.208.10
  320  ssh student@192.168.208.10
  321  ssh root@192.168.201.1
  322  ssh root@192.168.201.5
  323  ssh student@192.168.208.9
  324  vim  ~/.ssh/config
  325  ssh student@192.168.208.9
  326  ssh student@192.168.208.9 -vvvv
  327  ssh student@192.168.208.9
  328  vim terraform.tfstate
  329  history
```
