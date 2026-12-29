# 11. Kubernetes — доступ к кластерам. Отчёт по занятию

Что делали на занятии и что должно получиться у вас. Домашка — в вики,
здесь только ход демо.

Занятие про доступ, а не про объекты. К этому моменту с занятия 10 у вас
есть kubeadm-кластер из двух нод. Сегодня рядом с ним появился k3s, оба
конфига переехали на рабочую машину, развелись по контекстам, и `kubectl`
научился переключаться между кластерами одной командой. Pod, Deployment,
Service — следующее занятие.

## Адреса

Номер студента `N` — тот же, что в терраформе шестого занятия.

| Что | Адрес |
| --- | --- |
| k8s node1 (control plane) | `192.168.208.<2N-1>` |
| k8s node2 | `192.168.208.<2N>` |
| k3s | `192.168.203.<N>` |

У преподавателя `N = 5`: k8s — `192.168.208.9` и `192.168.208.10`, k3s —
`192.168.203.5`. В командах ниже стоят его адреса, подставляйте свои.

## 0. Кластер с прошлого занятия доустановлен?

```bash
ssh student@192.168.208.9
sudo kubectl --kubeconfig /etc/kubernetes/admin.conf get nodes
sudo kubectl --kubeconfig /etc/kubernetes/admin.conf get pods -A
```

Обе ноды `Ready`, поды в `kube-system` `Running`. Если нода `NotReady` —
дальше идти смысла нет, сначала чиним установку.

## 1. Ставим k3s

На машине `192.168.203.<N>`:

```bash
curl -fL https://get.k3s.io | sh -s - --write-kubeconfig-mode 644 --disable traefik --disable servicelb
sudo systemctl status k3s
sudo k3s kubectl get pods -A
```

Про флаги:

- `--disable traefik` — k3s по умолчанию тащит свой ingress-контроллер.
  Сейчас он мешает: контроллеры входа будем разбирать отдельно и осознанно.
- `--disable servicelb` — то же про встроенный балансировщик.
- `--write-kubeconfig-mode 644` — иначе `/etc/rancher/k3s/k3s.yaml` читает
  только root и его не забрать обычным `scp`.

Последнее — удобство для лаборатории, не норма. В файле лежат админские
ключи от кластера, и `644` означает, что их прочитает любой пользователь
машины.

Установка занимает около минуты (у нас 72 секунды) — контраст с получасом
kubespray заметен. За счёт чего: один бинарь, sqlite вместо etcd, всё в одном процессе.

Про архитектуру здесь думать не надо: `get.k3s.io` — shell-скрипт, он сам
смотрит `uname -m` и тянет сборку под amd64 или arm64.

## 2. kubectl на рабочей машине

Рабочая машина — та, с которой вы работаете: свой ноутбук, машина внутри
образовательного центра или ваша виртуалка.

### Сначала — какая у вас архитектура

В группе машины разные: x86 и arm. Скачать бинарь «как у соседа» не выйдет,
он просто не запустится, и сообщение будет невнятным:
`cannot execute binary file: Exec format error`.

```bash
uname -sm
```

| Что вывело | Что качаем |
| --- | --- |
| `Linux x86_64` | `linux` / `amd64` |
| `Linux aarch64` | `linux` / `arm64` |
| `Darwin x86_64` | `darwin` / `amd64` — Mac на Intel |
| `Darwin arm64` | `darwin` / `arm64` — Mac на Apple Silicon |

Имена не совпадают: ядро говорит `x86_64` и `aarch64`, а в ссылках на
скачивание те же архитектуры называются `amd64` и `arm64`. Это наследство
Go, на котором написана почти вся экосистема, и половина ошибок
«не скачивается» именно отсюда.

### Ставим

x86:

```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client
```

arm:

```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/arm64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client
```

Если не хочется выбирать руками — пусть подставит шелл:

```bash
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m | sed -e 's/x86_64/amd64/' -e 's/aarch64/arm64/')
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/${OS}/${ARCH}/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

На macOS команда `install` с `-g root` упадёт: группы `root` там нет, она
называется `wheel`. Берите `sudo install -m 0755 kubectl /usr/local/bin/kubectl`,
а лучше вообще `brew install kubectl k9s kubectx` — brew сам разберётся с
архитектурой.

Версию kubectl жёстко к версии кластера подгонять не нужно: он совместим на
одну минорную версию в каждую сторону. У нас кластеры 1.37, kubectl 1.36 —
это в пределах нормы.

## 3. Забираем два конфига

Сначала создаём каталог — на свежей машине его нет, `kubectl` сам его не
делает:

```bash
mkdir -p ~/.kube
```

Без этого и `scp`, и перенаправление вывода упадут с
`No such file or directory`. У `scp` в тексте будет `open local` — это про
вашу сторону, а не про сервер.

k3s отдаётся просто, файл читаемый:

```bash
scp student@192.168.203.5:/etc/rancher/k3s/k3s.yaml ~/.kube/config-k3s
```

С k8s так не выйдет: `/root/.kube/config` лежит с правами `600 root root`,
а в `/root` пользователь `student` заглянуть не может. `scp` при этом
отвечает `No such file or directory`, хотя файл на месте. Через sudo:

```bash
ssh student@192.168.208.9 "sudo cat /root/.kube/config" > ~/.kube/config-k8s
```

Проверяем и закрываем права:

```bash
ls -l ~/.kube/
chmod 600 ~/.kube/config-k8s ~/.kube/config-k3s
```

### Если между вами и кластерами бастион

Те же две команды, но через прыжок. У `scp` для этого есть `-J`, ровно как
у `ssh`:

```bash
scp -J jump_sa@178.124.206.53:32511 \
  student@192.168.203.5:/etc/rancher/k3s/k3s.yaml ~/.kube/config-k3s

ssh -J jump_sa@178.124.206.53:32511 \
  student@192.168.208.9 "sudo cat /root/.kube/config" > ~/.kube/config-k8s
```

Порт `32511` пишется в адресе прыжка — это порт бастиона, а не целевой
машины. Зайти на сами машины — так же:

```bash
ssh -J jump_sa@178.124.206.53:32511 student@192.168.208.9
ssh -J jump_sa@178.124.206.53:32511 student@192.168.203.5
```

`-J` — сокращение для `ProxyJump`. Бастион при этом работает только как
транспорт: ssh открывает через него туннель и аутентифицируется уже на
целевой машине, ключ остаётся у вас. Если заходить в два прыжка
(`ssh бастион`, потом оттуда `ssh student@...`), второй ssh запускается **на
бастионе**, и ключ придётся либо класть туда, либо пробрасывать агент.
Ни то, ни другое делать не надо.

На OpenSSH старше 8.0 флага `-J` нет, там через `ProxyCommand`:

```bash
scp -o ProxyCommand="ssh -W %h:%p -p 32511 jump_sa@178.124.206.53" \
  student@192.168.203.5:/etc/rancher/k3s/k3s.yaml ~/.kube/config-k3s
```

### Чтобы не набирать это каждый раз

Один раз описываем хосты в `~/.ssh/config`:

```text
Host bastion
  HostName 178.124.206.53
  Port 32511
  User jump_sa

Host k8s-node
  HostName 192.168.208.9
  User student
  ProxyJump bastion

Host k3s-node
  HostName 192.168.203.5
  User student
  ProxyJump bastion
```

И дальше короткими командами: `ssh k8s-node`,
`scp k3s-node:/etc/rancher/k3s/k3s.yaml ~/.kube/config-k3s`.

## 4. Куда смотрит конфиг: два случая

Смотрим, что приехало:

```bash
egrep -n "server:|name:|current-context" ~/.kube/config-k8s
egrep -n "server:|name:|current-context" ~/.kube/config-k3s
```

Дальше всё зависит от одного: **есть ли между рабочей машиной и кластерами
бастион.** Это главная развилка занятия.

### Случай 1: вы в той же сети, бастиона нет

Никаких туннелей и никакой возни с портами. В конфиг прописываем реальные
адреса и обычный порт:

```yaml
# config-k8s
server: https://192.168.208.9:6443
# config-k3s
server: https://192.168.203.5:6443
```

Порт у обоих 6443, и это нормально: машины разные, конфликта нет.

У k8s при этом править чаще всего нечего — kubespray 2.32 уже записал туда
адрес ноды. В старых версиях там был `127.0.0.1`, его меняли руками. А вот
у k3s `127.0.0.1` всегда: это адрес относительно самой ноды, снаружи он
ведёт в никуда.

### Случай 2: между вами бастион

Прямого маршрута к `192.168.20x.x` нет, правка адреса не спасёт — нужен
туннель. Туннель идёт через бастион на мастер, а на мастере пробрасывается
на его собственный `127.0.0.1:6443`:

```bash
ssh -J jump_sa@178.124.206.53:32511 -L 6443:127.0.0.1:6443 student@192.168.208.9 -f -N
ssh -J jump_sa@178.124.206.53:32511 -L 6444:127.0.0.1:6443 student@192.168.203.5 -f -N
```

И тогда в конфигах:

```yaml
# config-k8s
server: https://127.0.0.1:6443
# config-k3s
server: https://127.0.0.1:6444
```

**Вот здесь порты обязаны быть разными.** В записи `-L A:B:C` левое число —
порт на вашей машине, правое — порт с точки зрения мастера. Правые у обоих
6443, и это нормально: это разные машины. А левые оба садятся на один и тот
же localhost, и занять один порт дважды нельзя. Второй туннель не
поднимется с `Address already in use`, а выглядеть это будет как сломанный
кластер.

Проверить, что туннели живы:

```bash
ps aux | grep "ssh -" | grep -v grep
```

`-f -N` уводит ssh в фон без шелла: он не показывает ошибок и молча умирает
вместе с обрывом сети.

### Почему вообще работают оба варианта

Сертификат api-server выписан на список имён и адресов (SAN), и
подключаться можно только по тому, что в нём есть:

```bash
sudo openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -text | grep -A2 "Alternative Name"
```

На наших кластерах там и адрес ноды, и `127.0.0.1`:

```text
k8s:  DNS:kubernetes, DNS:localhost, DNS:node1, IP:10.233.0.1, IP:192.168.208.9, IP:127.0.0.1
k3s:  DNS:kubernetes, DNS:localhost, DNS:k3s-5, IP:127.0.0.1, IP:192.168.203.5, IP:10.43.0.1
```

Поэтому прямое подключение по адресу ноды работает, и туннель на
`127.0.0.1` тоже. А если придумать третий адрес — например, повесить на
кластер доменное имя и не добавить его в SAN — будет ошибка TLS.

## 5. Разводим имена контекстов

У k3s всё называется `default`, у k8s кластер `cluster.local`, пользователь
`kubernetes-admin`, контекст `kubernetes-admin@cluster.local`. Имена разные,
поэтому наша пара объединится и так, но по таким именам не видно, где какой
кластер. Даём короткие:

```bash
kubectl --kubeconfig ~/.kube/config-k3s config rename-context default k3s
kubectl --kubeconfig ~/.kube/config-k8s config rename-context kubernetes-admin@cluster.local k8s
```

`rename-context` меняет только имя контекста. Если у двух файлов совпадают
имена кластера или пользователя (например, это два k3s), их надо править
отдельно — `clusters[].name`, `users[].name` и ссылки на них в контексте.
Иначе контекстов будет два, а вести они будут в один кластер.

Проверяем:

```bash
egrep -n "k8s|server" ~/.kube/config-k8s
egrep -n "k3s|server" ~/.kube/config-k3s
```

## 6. Объединяем два конфига

`kubectl` умеет читать несколько файлов сразу — перечисляются через
двоеточие в `KUBECONFIG`:

```bash
export KUBECONFIG=$HOME/.kube/config-k8s:$HOME/.kube/config-k3s
kubectl config get-contexts
```

Чтобы не набирать каждый раз, строка уезжает в `~/.bashrc`:

```bash
vim ~/.bashrc
source ~/.bashrc
env | grep KUBE
```

`source` и проверку через `env` не пропускайте: без них переменная появится
только в следующем терминале, и вы будете искать, почему `get-contexts`
показывает один кластер.

Это не склейка файлов, а слияние в памяти при каждом запуске: файлы
остаются раздельными, а при совпадении имён молча побеждает тот, что левее.

У кого свой локальный кластер уже лежит в `~/.kube/config` (minikube,
Docker Desktop, kind) — просто добавьте его в тот же список:

```bash
export KUBECONFIG=$HOME/.kube/config:$HOME/.kube/config-k3s
```

Если хочется именно один файл вместо трёх — так тоже можно:

```bash
export KUBECONFIG=$HOME/.kube/config-k8s:$HOME/.kube/config-k3s
kubectl config view --merge --flatten > ~/.kube/config
unset KUBECONFIG
chmod 600 ~/.kube/config
```

`--flatten` вшивает сертификаты внутрь файла, иначе получатся ссылки на
файлы, которых на другой машине не будет.

## 7. Переключаемся

```bash
kubectl config get-contexts
kubectl get nodes --context k8s
kubectl get nodes --context k3s
kubectl config use-context k8s
kubectl get nodes
```

Как это выглядело на демо:

```
user@sa2-demo:~$ kubectl get nodes --context k8s
NAME    STATUS   ROLES           AGE     VERSION
node1   Ready    control-plane   5d22h   v1.37.4
node2   Ready    <none>          5d22h   v1.37.4

user@sa2-demo:~$ kubectl get nodes --context k3s
NAME    STATUS   ROLES           AGE     VERSION
k3s-5   Ready    control-plane   5d22h   v1.37.4+k3s1
```

Разница видна сразу: в k8s две ноды и `v1.37.4`, в k3s одна и
`v1.37.4+k3s1`.

Набирать `config use-context` долго, поэтому kubectx:

```bash
wget https://github.com/ahmetb/kubectx/releases/download/v0.9.5/kubectx
chmod +x kubectx
sudo mv kubectx /usr/local/bin/
kubectx
kubectx k3s
kubectx -
```

`kubectx -` возвращает на предыдущий контекст, как `cd -`. Про архитектуру
тут думать не надо: ассет `kubectx` — обычный shell-скрипт поверх
`kubectl config`, одинаковый для всех платформ. Рядом в релизе лежит
`kubens` — то же для namespace.

## 8. k9s

x86:

```bash
wget https://github.com/derailed/k9s/releases/download/v0.60.0/k9s_linux_amd64.deb
sudo dpkg -i k9s_linux_amd64.deb
k9s
```

arm:

```bash
wget https://github.com/derailed/k9s/releases/download/v0.60.0/k9s_linux_arm64.deb
sudo dpkg -i k9s_linux_arm64.deb
k9s
```

Или пусть архитектуру подставит сам dpkg — он выдаёт ровно то имя, которое
стоит в названии пакета:

```bash
ARCH=$(dpkg --print-architecture)
wget https://github.com/derailed/k9s/releases/download/v0.60.0/k9s_linux_${ARCH}.deb
sudo dpkg -i k9s_linux_${ARCH}.deb
```

Не deb-система (в том числе мак) — тарболл. Осторожно с именами: у
тарболлов ОС с заглавной буквы, у пакетов со строчной.

```bash
OS=$(uname -s)
ARCH=$(uname -m | sed -e 's/x86_64/amd64/' -e 's/aarch64/arm64/')
curl -L -o k9s.tar.gz \
  https://github.com/derailed/k9s/releases/download/v0.60.0/k9s_${OS}_${ARCH}.tar.gz
tar xzf k9s.tar.gz k9s
sudo install -m 0755 k9s /usr/local/bin/k9s
```

Внутри k9s: `:ctx` — переключение контекста, `:ns` — namespace, `0` — все
namespace, `d` — describe, `l` — логи, `Ctrl-d` — удалить, `:q` — выход.
Это тот же API, просто другой интерфейс.

## 9. Тестовые поды

Проверяем, что кластеры действительно рабочие, а не просто отвечают на
`get nodes`:

```bash
kubectl --context k8s create deployment web --image=nginx --replicas=2
kubectl --context k8s get pods -o wide

kubectl --context k3s run test --image=nginx
kubectl --context k3s get pods
```

В k8s поды разъедутся по двум нодам — видно в колонке `NODE`. В k3s нода
одна. Убираем за собой:

```bash
kubectl --context k8s delete deployment web
kubectl --context k3s delete pod test
```

## Грабли

**Архитектура.** В группе и x86, и arm. `uname -m` говорит `x86_64` /
`aarch64`, в ссылках то же самое называется `amd64` / `arm64`. Скачанный не
под свою архитектуру бинарь падает с `Exec format error`, и с архитектурой
это связывают далеко не сразу.

**Каталога `~/.kube` на свежей машине нет.** `scp` отвечает
`open local … No such file or directory`: слово local и есть подсказка.

**`/root/.kube/config` недоступен для scp.** Права `600 root root`, а ответ
сбивает с толку: `No such file or directory`. Забирать через
`ssh "sudo cat"` или ансиблом.

**Одинаковые имена при объединении пропадают молча.** Наша пара разная, а
два k3s приезжают одинаковыми: второй кластер просто не появится в списке
контекстов, и это выглядит как «scp не сработал».

**`KUBECONFIG` — слияние, а не склейка.** Файлы не меняются, kubectl читает
их при каждом запуске. При конфликте имён выигрывает первый в списке, молча.
После правки `.bashrc` нужен `source`.

**Разные порты нужны только при туннелях.** Без бастиона порт у обоих 6443,
менять нечего. Путаница тут стоит дорого: меняешь порт там, где не надо, и
получаешь отказ соединения.

**`-f -N` уходит в фон молча.** И умирает тоже молча, вместе с обрывом сети.
Проверять через `ps`.

**Сертификат выписан на конкретные адреса.** Подключаться можно только по
тому, что есть в SAN. У нас там и адрес ноды, и `127.0.0.1`, поэтому
работают оба варианта.

**`--write-kubeconfig-mode 644` — удобство, не норма.** В файле админские
ключи от кластера.

## История команд с занятия

```
ssh student@192.168.203.5
cat ~/.ssh/config
scp student@192.168.203.5:/etc/rancher/k3s/k3s.yaml ~/.kube/config-k3s
ssh student@192.168.208.9 "sudo cat /root/.kube/config" > ~/.kube/config-k8s
ls -l ~/.kube/
ssh -J jump_sa@178.124.206.53:32511 -L 6443:127.0.0.1:6443 student@192.168.208.9 -f -N
ssh -J jump_sa@178.124.206.53:32511 -L 6444:127.0.0.1:6443 student@192.168.203.5 -f -N
vim ~/.kube/config-k3s
kubectl --kubeconfig ~/.kube/config-k3s config rename-context default k3s
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
ls -la kubectl
vim ~/.kube/config-k8s
cat ~/.kube/config-k8s | grep conte
kubectl --kubeconfig ~/.kube/config-k8s config rename-context kubernetes-admin@cluster.local k8s
vim ~/.bashrc
cat ~/.bashrc | grep KUBE
source ~/.bashrc
env | grep KUBE
cat /etc/os-release
egrep -n "k8s|server" ~/.kube/config-k8s
egrep -n "k3s|server" ~/.kube/config-k3s
kubectl config get-contexts
kubectl get nodes --context k8s
kubectl get nodes --context k3s
kubectl config use-context k8s
kubectl get nodes
k9s
kubectl --context k8s create deployment web --image=nginx --replicas=2
kubectl --context k8s get pods -o wide
kubectl --context k3s run test --image=nginx
kubectl --context k3s get pods
kubectl --context k8s delete deployment web
kubectl --context k3s delete pod test
```
