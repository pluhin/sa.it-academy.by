# 09. Docker — код демо

То, что разбирали на занятии. Домашка — в вики, здесь только файлы демо
и порядок, в котором мы по ним шли.

## Файлы

| Файл | Что показывает |
|---|---|
| `01.Docker` | debian bookworm, пакеты как есть — отправная точка |
| `02.Docker` | то же на `-slim`, плюс непривилегированный пользователь |
| `03.Docker` | попытка убрать лишнее отдельным `RUN` |
| `04.Docker` | один `RUN`, `--no-install-recommends`, `purge`, чистка списков |
| `05.Docker` | alpine + nginx со своим конфигом |
| `06.Docker` | `ENTRYPOINT` вместо `CMD`: образ как команда |
| `Dockerfile` | multistage: сборочная стадия и финальная |
| `nginx.conf`, `index.html` | то, что уезжает внутрь `demo:5` |

## Порядок

1. `docker search nginx`, `docker pull nginx`, `docker images`
2. `docker run -d -p 81:80 --name webserver nginx`, `curl -I localhost:81`,
   `docker ps`, `docker container logs webserver`
3. Уборка: `docker stop $(docker ps -aq)`, `docker rm $(docker ps -aq)`
4. Multistage
5. Сборки `demo:1` … `demo:5`, после каждой `docker images demo`
6. `demo:nmap` и алиас

## Размеры

| образ | что в нём | размер |
|---|---|---|
| `demo:1` | debian bookworm, пакеты как есть | 803 MB |
| `demo:2` | bookworm-slim | 637 MB |
| `demo:3` | slim + `apt remove` лишнего | **638 MB** |
| `demo:4` | один `RUN` + `purge` + `rm -rf /var/lib/apt/lists` | 136 MB |
| `demo:5` | alpine + nginx | 23.7 MB |
| `nginx:latest` из хаба | для сравнения | 255 MB |

Третий образ **больше** второго, хотя пакеты из него удалены. Слой
с установкой остаётся в образе навсегда, а удаление добавляет сверху ещё
один слой. Уменьшить образ можно только не кладя лишнее с самого начала —
это и есть `04.Docker`: одна инструкция `RUN`, в ней и установка,
и удаление, и чистка кеша.

## Multistage

Обычная сборка и так даёт последнюю стадию — это образ, который уезжает
в прод. `--target` нужен, чтобы остановиться раньше и заглянуть в
сборочную стадию:

```bash
docker build -t first_image:zip .
docker build --target base -t first_image:base .
docker images first_image
```

Разница не только в размере:

```bash
docker run --rm first_image:base sh -c 'ls /test; apk info -e wget'
docker run --rm first_image:zip  sh -c 'ls /test; ls /tmp; apk info -e wget'
```

| | `base` 26.1 MB | `zip` 15.1 MB |
|---|---|---|
| `/test/test_speed.zip` | есть | нет |
| `/tmp/test_speed.zip` | нет | есть |
| пакет `wget` | установлен | не установлен |

В финальный образ уехал один файл, а `wget`, которым его качали, остался
в выброшенной стадии.

Две стадии **одной** командой собрать нельзя:

```bash
docker build --target base -t first_image:base --target zip -t first_image:zip .
```

Соберётся только последний `--target`, а оба тега повесятся на него.
В `docker images` будет две строки с одинаковым размером и одинаковым
image ID.

## Монтирование

```bash
mkdir html && echo '<h1>mount demo</h1>' > html/index.html
docker run -d -p 81:80 -v $(pwd)/html:/usr/share/nginx/html --name mountdemo nginx
curl -s localhost:81
```

Правим `html/index.html` на хосте — `curl` сразу отдаёт новое, без
пересборки и рестарта. В этом отличие от `COPY` в Dockerfile, где файл
впекается в образ.

Монтирование двустороннее, контейнер пишет в хостовую папку:

```bash
docker exec mountdemo sh -c 'echo test > /usr/share/nginx/html/probe.txt'
ls html/
```

Запретить — смонтировать только на чтение, добавив `:ro` к `-v`. Тогда
та же запись отвалится с `Read-only file system`, а чтение останется.

## Мелочи, на которых спотыкались

**`docker run -t demo:nmap -p 22 <ip>`** — всё, что идёт после имени
образа, уходит аргументами в `ENTRYPOINT`. Поэтому `-p` здесь флаг nmap,
а не докера.

**`which` врёт про установленные пакеты.** В alpine `/usr/bin/wget` есть
всегда, его даёт busybox. Проверять надо `apk info -e wget` или
`readlink -f $(which wget)`.

**`docker images ls`** — такой команды нет, список образов это просто
`docker images`.

## History

```
  421  cd 09.Docker/
  422  ls
  423  docker version
  424  docker search nginx
  425  docker pull nginx
  426  docker images ls
  427  docker images
  428  docker run -d -p 81:80 --name webserver nginx
  429  curl -I localhost:81
  430  docker ps
  431  docker container logs webserver
  432  docker stop 627e1c9155c2
  433  docker stop $(docker ps -aq)
  434  docker rm $(docker ps -aq)
  435  clear
  436  vim Dockerfile
  437  docker build -t first_image:zip .
  438  docker build --target base -t first_image:base .
  439  docker images first_image
  440  docker run --rm first_image:base sh -c 'ls /test; apk info -e wget'
  441  docker run --rm first_image:zip  sh -c 'ls /test; ls /tmp; apk info -e wget'
  442  cat Dockerfile
  443  docker run --rm first_image:zip  sh -c 'ls /test; ls /tmp; apk info -e wget'
  444  vim 01.Docker
  445  docker build -t demo:1 -f 01.Docker .
  446  docker images demo
  447  docker inspect demo:1
  448  vim 02.Docker
  449  docker build -t demo:2 -f 02.Docker .
  450  docker images demo
  451  docker run -it demo:1 bash
  452  docker run -it demo:2 bash
  453  vim 03.Docker
  454  docker build -t demo:3 -f 03.Docker .
  455  docker images demo
  456  docker inspect demo:3
  457  vim 04.Docker
  458  docker build -t demo:4 -f 04.Docker .
  459  docker images demo
  460  vim 05.Docker
  461  docker build -t demo:5 -f 05.Docker .
  462  docker images demo
  463  vim 06.Docker
  464  docker build -t demo:nmap -f 06.Docker .
  465  docker run -t demo:nmap -p 22 192.168.201.1
  466  docker run -t demo:nmap -p 3306 192.168.201.1
  467  nmap
  468  alias nmap="docker run -t demo:nmap"
  469  nmap  -p 3306 192.168.201.1
  470  history
```
