# 07. Ansible. Введение — код демо

Здесь лежит то, что мы разбирали на занятии: инвентарь, конфиг, два плейбука
и переменные группы. Это не домашка — домашка в вики. Это слепок демо, чтобы
можно было повторить у себя.

## Файлы

| Файл | Зачем |
|---|---|
| `ansible.cfg` | Конфиг проекта. Поднимается только если лежит рядом с местом запуска |
| `inv.yaml` | Инвентарь: группа `all_workers` и бастион |
| `config` | Заготовка для `~/.ssh/config` — ходить через бастион средствами ssh |
| `group_vars/all_workers/vars.yaml` | `ProxyCommand` для группы |
| `first.yaml` | Переменные, факты, теги, `pre_tasks` |
| `user.yaml` | Заведение и удаление пользователя, `register` и `debug` |

`group_vars/all_workers/vault.yaml` сюда не попал — это зашифрованный файл
с моим паролем. Свой создаёшь сам: `ansible-vault create group_vars/all_workers/vault.yaml`.

## Хосты

Берём те же контейнеры, что подняли на шестом занятии: `sa-<n>` и `sa-<n+1>`,
где `n = id*2-1`, адреса `192.168.202.<n>` и `192.168.202.<n+1>`.

В `inv.yaml` вместо `hostXX`/`hostYY` подставь свои номера. В `config`
и `group_vars/all_workers/vars.yaml` вместо `<бастион>` и `<порт>` — адрес
и порт бастиона, которые давали на занятии.

## Порядок, в котором показывали

1. `ansible-inventory -i inv.yaml --graph` — что ansible вообще увидел
2. `ansible-inventory -i inv.yaml --host host09` — переменные одного хоста
3. `ansible -i inv.yaml -m ping all_workers -u root` — первый контакт
4. `ansible.cfg` рядом: `host_key_checking`, `forks`, `callbacks_enabled`
5. `ansible -i inv.yaml -m authorized_key -a "user=root key=\"{{ lookup('file', '~/.ssh/id_rsa.pub') }}\"" all_workers -u root` — раскидали ключ
6. Бастион: `group_vars/all_workers/vars.yaml` с `ProxyCommand`, потом `ping` уже без `-u root`
7. `ansible-vault create group_vars/all_workers/vault.yaml`, дальше всё с `--ask-vault-pass`
8. `first.yaml` — переменные, факты, теги; `user.yaml` — `register`, `debug`, удаление

## На чём спотыкались

**`--host` хочет имя хоста, а не номер.** Перебрали `--host09`, `--host=09`,
`--host 09` — работает только `--host host09`, ровно так, как хост назван в инвентаре.

**`ansible.cfg` подхватывается из текущего каталога.** Запустил из другого места —
конфиг молча проигнорирован, и `host_key_checking` снова включён.

**`authorized_key` ходит на хост, а значит ему нужен `-u root`.** Без него
ansible идёт под локальным пользователем и упирается в отказ.

**`ansible-vault --create` — не команда.** Подкоманда пишется без дефисов:
`ansible-vault create`.

**Появился `vault.yaml` — все последующие запуски требуют `--ask-vault-pass`**,
включая обычный `ping`, который к секретам не обращается. Ansible расшифровывает
весь `group_vars` до того, как решит, что ему нужно.

**Установка на Ubuntu 24.04+ через `pip3` падает** с `externally-managed-environment`
(PEP 668). Ставим `pipx install --include-deps ansible`.

**`CryptographyDeprecationWarning` про DSA** печатается перед выводом любой команды.
Косметика, вывод верный. Гасится `export PYTHONWARNINGS=ignore::UserWarning`
(`ignore::DeprecationWarning` не поможет — класс наследуется от `UserWarning`).

**Факты берём из `ansible_facts`**, а не из переменных верхнего уровня:
`ansible_facts['distribution']`. Старый вид `ansible_distribution` объявлен
устаревшим и уедет в 2.24.

**`state: absent` у модуля `user` не трогает домашний каталог.** Нужен `remove: true`,
иначе `/home/<user>` остаётся висеть.

**В vim выделение мышью уходит в Visual.** `defaults.vim` включает `set mouse=a`.
Лечится `set mouse=` в `~/.vimrc` либо Shift при выделении.

## Проверено вживую

10.12.2026, на `sa-9` и `sa-10`.

## History

```
  331  mkdir 07.Ansible
  332  cd 07.Ansible/
  333  ls
  334  vim inv.yaml
  335  ansible-inventory -i inv.yaml --graph
  336  ansible-inventory -i inv.yaml --host09
  337  ansible-inventory -i inv.yaml --host=09
  338  ansible-inventory -i inv.yaml --host 09
  339  ansible-inventory -i inv.yaml --host host09
  340  ansible-inventory -i inv.yaml --host bastion
  341  ansible -i inv.yaml -m ping all_workers -u root
  342  vim ansible.cfg
  343  ansible -i inv.yaml -m ping all_workers -u root
  344  vim inv.yaml
  345  ansible -i inv.yaml -m ping all_workers -u root
  346  vim inv.yaml
  347  ansible -i inv.yaml -m ping all_workers -u root
  348  ansible -i inv.yaml -m authorized_key -a "user=root key=\"{{ lookup('file', '~/.ssh/id_rsa.pub') }}\"" all_workers
  349  ansible -i inv.yaml -m authorized_key -a "user=root key=\"{{ lookup('file', '~/.ssh/id_rsa.pub') }}\"" all_workers - u root
  350  ansible -i inv.yaml -m authorized_key -a "user=root key=\"{{ lookup('file', '~/.ssh/id_rsa.pub') }}\"" all_workers -u root
  351  ansible -i inv.yaml -m ping bastion
  352  vim inv.yaml
  353  ansible -i inv.yaml -m ping bastion
  354  vim inv.yaml
  355  mkdir -p group_vars/all_workers
  356  vim group_vars/all_workers/vars.yaml
  357  ansible -i inv.yaml -m ping all_workers
  358  vim group_vars/all_workers/vars.yaml
  359  ansible -i inv.yaml -m ping all_workers
  360  vim group_vars/all_workers/vars.yaml
  361  ansible-vault --create  group_vars/all_workers/vault.yaml
  362  ansible-vault create  group_vars/all_workers/vault.yaml
  363  cat  group_vars/all_workers/vault.yaml
  364  ansible -i inv.yaml -m ping all_workers
  365  ansible -i inv.yaml -m ping all_workers --ask-vault-pass
  366  ansible-vault edit group_vars/all_workers/vault.yaml
  367  vim first.yaml
  368  ansible-playbook -i inv.yaml first.yaml --ask-vault-pass
  369  vim first.yaml
  370  vim user.yaml
  371  ansible-playbook -i inv.yaml user.yaml -e group=all_workers -e user_to_add=plu --ask-vault-pass
  372  history
  373  vim user.yaml
  374  history
```
