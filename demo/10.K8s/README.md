# 10. Kubernetes — установка. Отчёт по занятию

Что делали на занятии и что должно получиться у вас. Домашка — в вики,
здесь только ход демо.

Прошли два пути установки: **minikube** — пощупать `kubectl` за минуту на
одной машине, и **kubespray** — настоящий кластер из двух нод на ваших
виртуалках из занятия 06.

## Файлы

| Файл | Что это |
| --- | --- |
| `inventory.ini` | инвентарь kubespray, подставьте свои адреса вместо `XX` и `YY` |

## 1. Minikube

Сначала проверяем, что процессор умеет аппаратную виртуализацию:

```bash
grep -E --color 'vmx|svm' /proc/cpuinfo
```

`vmx` — Intel, `svm` — AMD. Если не нашлось, minikube поднимется на docker-драйвере.

Ставим:

```bash
curl -Lo minikube https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64 \
  && chmod +x minikube
sudo install minikube /usr/local/bin/

minikube start --help
minikube start
minikube kubectl -- get pods -A
```

Свой `kubectl` ставить не обязательно: `minikube kubectl --` подсовывает
версию, совпадающую с кластером. Два минуса на каждый день — длинно печатать
и не работает с другими кластерами.

### Аддоны

```bash
minikube addons list
minikube addons enable dashboard
minikube addons enable metrics-server
minikube kubectl -- get pods -A
```

После каждого `enable` смотрим `get pods -A` — видно, как в namespace
`kubernetes-dashboard` появляются новые поды. Это удобная иллюстрация того,
что «аддон» в Kubernetes — это просто ещё одни поды, а не магия.

### Дашборд снаружи

Дашборд живёт внутри кластера, напрямую из браузера он недоступен. Открываем
прокси к API и пробрасываем порт на свою машину:

```bash
minikube kubectl -- proxy --address='0.0.0.0' --disable-filter=true
```

В другом терминале, со своей машины:

```bash
ssh -L 8001:127.0.0.1:8001 user@192.168.204.85 -f -N
```

`192.168.204.85` — демо-хост преподавателя; подставьте адрес машины, на
которой у вас запущен minikube. Дальше в браузере:

```
http://127.0.0.1:8001/api/v1/namespaces/kubernetes-dashboard/services/kubernetes-dashboard:/proxy/#
```

> ⚠️ `--disable-filter=true` выключает защиту `kubectl proxy` от посторонних
> запросов, а `--address=0.0.0.0` открывает прокси на все интерфейсы. Вместе
> это означает, что любой, кто дотянется до порта 8001, получит полный доступ
> к API кластера без аутентификации. На учебном стенде так можно, в проде —
> никогда. Правильный путь наружу — Ingress с нормальной аутентификацией.

### Уборка

```bash
minikube stop      # остановить, данные остаются
minikube delete    # снести кластер совсем
```

## 2. Kubespray

Настоящий kubeadm-кластер на двух ваших виртуалках в `192.168.208.0/16`.
Управляющая машина — та, с которой запускаете ansible.

Сам kubespray — обычный git-репозиторий, его надо клонировать. Каталог
`~/10.K8s.Install` — просто рабочее место, назвать можно как угодно:

```bash
mkdir -p ~/10.K8s.Install && cd ~/10.K8s.Install
git clone https://github.com/kubernetes-sigs/kubespray.git
cd kubespray
```

Дальше внутри клона собираем окружение:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -U pip setuptools wheel
pip install -U -r requirements.txt
cat requirements.txt
```

Venv обязателен: kubespray прибит к своей версии ansible, системный почти
наверняка не подойдёт. На занятии встала связка ansible 14.7.0 /
ansible-core 2.21.7, kubespray v2.32.0.

Если возвращаетесь к уже собранному окружению — клонировать и ставить
заново не нужно, достаточно `cd ~/10.K8s.Install/kubespray` и
`source .venv/bin/activate`.

### Инвентарь

```bash
cp -rfp inventory/sample inventory/plu
vim inventory/plu/inventory.ini
```

Содержимое — в `inventory.ini` рядом с этим файлом. Главное: ходим под
пользователем `student`, а не под root, и поднимаем права через `become`.
Пароль не нужен ни на входе, ни на sudo — ключ положил cloud-init, sudo
беспарольный.

### Проверка связи — до того, как что-то ставить

```bash
ansible -i inventory/plu/inventory.ini all -m ping
ansible -i inventory/plu/inventory.ini all -b -m command -a 'id -un'
```

Ждём два `SUCCESS` и ни одного запроса пароля, а вторая команда должна
вернуть `root` на обеих нодах. Если пароль спрашивают — ключ не доехал в
машину, разбираемся с этим, а не запускаем установку.

### Установка

```bash
ansible-playbook -i inventory/plu/inventory.ini cluster.yml
```

## Что должно получиться

**Первая установка идёт около получаса**, большую часть времени занимает
выкачивание образов. Не жмите Ctrl+C на десятой минуте. Нормальный финал:

```
PLAY RECAP *******************************************************************
node1  : ok=598  changed=140  unreachable=0  failed=0  skipped=734  ignored=4
node2  : ok=413  changed=92   unreachable=0  failed=0  skipped=396  ignored=0
```

**В логе первой установки будут четыре строки `fatal:` — это нормально.**
Kubespray опрашивает то, чего ещё нет: `etcd --version` до установки etcd и
`calicoctl get` по `felixconfig`, `ippool` и `bgpconfig` до их создания. Все
четыре попадают в `ignored=4`, а не в `failed`. Смотреть надо на `failed=` в
PLAY RECAP.

Если запустить `cluster.yml` **второй раз** по уже готовому кластеру, он
отработает за пять минут и покажет совсем другие цифры — playbook
идемпотентен и переделывает только то, что разъехалось:

```
PLAY RECAP *******************************************************************
node1  : ok=562  changed=23   unreachable=0  failed=0  skipped=728  ignored=0
node2  : ok=389  changed=10   unreachable=0  failed=0  skipped=391  ignored=0
```

Обратите внимание: `changed` упал со 140 до 23, `ignored` стал нулём — этих
проверок уже нет, потому что etcd и calico на месте. Так и должен выглядеть
повторный запуск ansible-кода; если второй прогон даёт столько же `changed`,
сколько первый, это повод искать неидемпотентную задачу.

### Проверка кластера

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get --raw='/readyz?verbose'
```

Обе ноды должны быть `Ready`, в `kube-system` около четырнадцати подов:
calico, coredns, nodelocaldns, kube-proxy и компоненты control plane.
Если нода `NotReady` — почти всегда CNI, смотрите
`kubectl -n kube-system get pods | grep calico` и `kubectl describe node`.

### Kubeconfig

`kubeadm` кладёт `/etc/kubernetes/admin.conf` под `root:root 600`. Чтобы
`kubectl` заработал от `student`:

```bash
ssh student@192.168.208.XX 'mkdir -p ~/.kube \
  && sudo cp /etc/kubernetes/admin.conf ~/.kube/config \
  && sudo chown student:student ~/.kube/config \
  && chmod 600 ~/.kube/config'
```

> `admin.conf` — это клиентский сертификат с правами `cluster-admin`. Кто
> получил файл, тот получил кластер целиком, и отозвать его нельзя иначе как
> перевыпуском CA. Поэтому он и лежит под root.

## На что обратить внимание

**`minikube destroy` не существует.** Есть `minikube stop` и
`minikube delete`; на занятии `destroy` честно отработал ошибкой.

**`ansible` берётся из venv.** После `source .venv/bin/activate` в приглашении
появляется `(.venv)`. Если его нет — вы запускаете системный ansible, и
kubespray упадёт на несовместимой версии.

**`--disable-filter=true` у прокси** — см. предупреждение выше. Флаг нужен,
чтобы дашборд открылся через проброшенный порт, но он же снимает защиту.

## History

```
  471  grep -E --color 'vmx|svm' /proc/cpuinfo
  472  cat /proc/cpuinfo
  473  grep -E --color 'vmx|svm' /proc/cpuinfo
  474  cat /proc/cpuinfo
  475  curl -Lo minikube https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64   && chmod +x minikube
  476  sudo install minikube /usr/local/bin/
  477  minikube
  478  minikube strt --help
  479  minikube start --help
  480  minikube start
  481  minikube kubectl -- get pods -A
  482  minikube addons list
  483  minikube addons enable dashboard
  484  minikube kubectl -- get pods -A
  485  minikube addons enable metrics-server
  486  minikube kubectl -- get pods -A
  487  minikube kubectl -- proxy --address='0.0.0.0' --disable-filter=true
  488  ps aux | grep 8001
  489  minikube stop
  490  minikube destroy
  491  minikube delete
  492  cd 10.K8s.Install/
  493  ls
  494  cd  kubespray/
  495  ls
  496  vim inventory/plu/inventory.ini
  497  ssh student@192.168.208.9
  498  vim inventory/plu/inventory.ini
  499  vim inventory/sample/inventory.ini
  500  vim inventory/plu/inventory.ini
  501  python3 -m venv .venv
  502  source .venv/bin/activate
  503  python -m pip install -U pip setuptools wheel
  504  pip install -U -r requirements.txt
  505  cat requirements.txt
  506  ansible -i inventory/plu/inventory.ini all -m ping
  507  ansible -i inventory/plu/inventory.ini all -b -m command -a 'id -un'
  508  ssh student@192.168.208.9
  509  ansible-playbook -i inventory/plu/inventory.ini cluster.yml
  510  history
```
