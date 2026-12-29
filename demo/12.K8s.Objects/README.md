# 12. Kubernetes — объекты, Istio, Gateway API. Отчёт по занятию

Что делали на занятии и что должно получиться у вас. Домашка — в вики,
здесь только ход демо и манифесты, которые были на экране.

С 11-го занятия у вас есть доступ к двум кластерам и `kubectl` на рабочей
машине. Сегодня начали писать манифесты руками: Pod и пробы, Deployment и
rollout, Service, потом вход снаружи через Istio. Третья часть, Gateway API, —
на самостоятельный разбор: ход работы в разделе 6, задание 3 — в вики.

Все команды выполняются с рабочей машины, в контексте `k8s` (кроме раздела 6,
он для `k3s`):

```bash
kubectl config use-context k8s
```

## Адреса

Номер студента `N` — тот же, что в терраформе шестого занятия.

| Что | Адрес |
| --- | --- |
| k8s node1 (control plane) | `192.168.208.<2N-1>` |
| k8s node2 | `192.168.208.<2N>` |
| имена для Istio | `app.k8s-<2N-1>.sa` и `app.k8s-<2N>.sa` |
| k3s | `192.168.203.<N>` |
| имя для Gateway API | `app.k3s-<N>.sa` |

У преподавателя `N = 5`: ноды `192.168.208.9` и `192.168.208.10`, имена
`app.k8s-9.sa` и `app.k8s-10.sa`. В командах ниже стоят его адреса,
подставляйте свои.

В манифестах имена хостов оставлены как `app.k8s-XX.sa` и `app.k8s-YY.sa`, а в
файлах для k3s — `app.k3s-XX.sa`. Подставьте свои, причём в **обоих** файлах
Istio:

```bash
cd 02.k8s_istio_demo
sed -i 's/app.k8s-XX.sa/app.k8s-9.sa/; s/app.k8s-YY.sa/app.k8s-10.sa/' istio-gw-vs.yaml istio-canary.yaml
```

На macOS у `sed -i` обязателен аргумент — `sed -i '' 's/.../.../' файл`.

## Файлы

| Файл | Что показывает |
| --- | --- |
| `01.k8s_objects_demo/pod_exec.yaml` | жизненный цикл пода: `Pending → Running → Succeeded` |
| `01.k8s_objects_demo/pod_live.yaml` | liveness: контейнер жив, но завис — kubelet его перезапускает |
| `01.k8s_objects_demo/pod_probes.yaml` | три пробы в одном поде: startup, readiness, liveness |
| `01.k8s_objects_demo/deployment.yaml` | Deployment, стратегия обновления, rollout |
| `01.k8s_objects_demo/app.yaml` | Deployment + Service перед ним |
| `02.k8s_istio_demo/istio-gw-vs.yaml` | Gateway + VirtualService — вход снаружи |
| `02.k8s_istio_demo/app-v2.yaml` | вторая версия приложения, тот же Service |
| `02.k8s_istio_demo/istio-canary.yaml` | DestinationRule + веса 90/10 |
| `03.k8s_gateway_demo/app.yaml`, `app-next.yaml` | две версии приложения для k3s |
| `03.k8s_gateway_demo/gateway.yaml` | NginxProxy + Gateway + HTTPRoute на классе `nginx` |
| `03.k8s_gateway_demo/gateway-split.yaml` | тот же маршрут с весами 90/10 |
| `03.k8s_gateway_demo/gateway-istio.yaml` | тот же маршрут на классе `istio`, для `k8s` |

## 1. Pod: три разных вопроса к контейнеру

### 1.1. Pod, который заканчивается

```bash
kubectl apply -f pod_exec.yaml
kubectl get pods
kubectl logs pod-exec
kubectl delete -f pod_exec.yaml
```

Под отработал и ушёл в `Succeeded`. Никто его не перезапустил и не поднял
заново: Pod — разовый объект, за перезапуск отвечает контроллер, которого у
голого пода нет.

В логах видно и то, ради чего он написан: переменные окружения с адресами
сервисов и `nslookup kubernetes.default.svc.cluster.local` — внутренний DNS
кластера.

### 1.2. Liveness — контейнер жив, но завис

```bash
kubectl apply -f pod_live.yaml
kubectl get pods -w        # смотреть на RESTARTS
kubectl describe pod liveness-exec | tail -20
kubectl delete -f pod_live.yaml
```

Первые 30 секунд файл `/tmp/healthy` есть, потом контейнер его удаляет. Проба
начинает падать, в событиях появляется `Liveness probe failed`, и `RESTARTS`
растёт. Процесс при этом живой — именно это liveness и ловит.

### 1.3. Три пробы в одном поде

```bash
kubectl apply -f pod_probes.yaml
kubectl get pods -o wide
kubectl exec probes-demo -- rm /usr/share/nginx/html/ready.html
kubectl get pods
kubectl delete -f pod_probes.yaml
```

Пути у проб разные специально: readiness ходит в `/ready.html`, liveness — в
`/`. Удаляем `ready.html` — падает только readiness: под остаётся `Running`,
`RESTARTS` не растёт, но в колонке `READY` становится `0/1` и под пропадает из
эндпойнтов сервиса. Трафик к нему не идёт, перезапуска нет.

| Проба | Что спрашивает | Что делает при отказе |
| --- | --- | --- |
| `startupProbe` | приложение вообще поднялось? | пока не прошла — две другие не работают |
| `readinessProbe` | готов принимать трафик? | снимает под с эндпойнтов |
| `livenessProbe` | жив или завис? | перезапускает контейнер |

## 2. Deployment: масштабирование и rollout

```bash
kubectl apply -f deployment.yaml
kubectl get deploy,rs,pods -o wide        # поды разъехались по обеим нодам
kubectl delete pod <имя-любого>           # ReplicaSet поднимает новый
```

На занятии правили `deployment.yaml` в `vim` и применяли заново. Ниже то же
самое отдельными командами — так лучше видно, что именно вызывает rollout:

```bash
kubectl scale deploy/webserver --replicas=6
kubectl get rs                            # ReplicaSet тот же, rollout не было
```

```bash
kubectl set image deploy/webserver web=nginx:1.29-alpine
kubectl rollout status deploy/webserver   # появился второй ReplicaSet
kubectl rollout history deploy/webserver
kubectl rollout undo deploy/webserver     # старый ReplicaSet снова поднят
```

`replicas` не входит в шаблон пода — значит это не изменение шаблона и rollout
не запускается. Смена тега образа шаблон меняет, поэтому появляется второй
ReplicaSet, поды заменяются по одному, а старый RS уходит в ноль, но остаётся —
из него и разворачивается `undo`.

```bash
kubectl delete -f deployment.yaml
```

## 3. Service

```bash
kubectl apply -f app.yaml
kubectl get svc,endpointslices
```

Service — стабильное имя и стабильный виртуальный адрес перед меняющимся
набором подов. Поды он находит **по меткам**: `spec.selector` сервиса должен
совпадать с `spec.template.metadata.labels` подов. Ошибётесь — ничего не
сломается явно: сервис создан, адрес есть, DNS резолвится, а запросы ни до
кого не доходят.
Проверка одна:

```bash
kubectl get endpointslices
```

Пустой список адресов — селектор не совпал. `kubectl get endpoints` с 1.33
помечен устаревшим, смотрим `endpointslices`.

### Три типа Service

| Тип | Откуда достучаться |
| --- | --- |
| `ClusterIP` | только изнутри кластера, по умолчанию |
| `NodePort` | то же плюс порт 30000–32767 **на каждой** ноде |
| `LoadBalancer` | NodePort плюс внешний адрес от провайдера |

На bare-metal внешний адрес выдавать некому, поэтому `LoadBalancer` навсегда
остаётся в `<pending>`. Запомните это: ровно по этой причине ingress-gateway
Istio в следующем разделе дёргается как `http://192.168.208.9:30001` — это
NodePort под сервисом, у которого `EXTERNAL-IP` так и не появился.

Проверить DNS изнутри кластера:

```bash
kubectl run -it --rm busy --image=busybox --restart=Never -- \
  wget -qO- simple-web-service.default.svc.cluster.local
```

Короткое имя `simple-web-service` резолвится только из того же namespace.

## 4. Istio: вход снаружи

### 4.1. istioctl

```bash
cd ~
curl -L https://istio.io/downloadIstio | sh -
sudo install -m 0755 istio-*/bin/istioctl /usr/local/bin/istioctl
istioctl version
```

Скачивайте в домашнюю папку, а не в папку с манифестами: рядом появится
каталог `istio-<версия>`, и в репозитории он не нужен.

Пока Istio не стоит в кластере, `istioctl version` честно скажет
`Istio is not present in the cluster` и покажет только версию клиента.

### 4.2. Istio в кластер

```bash
istioctl x precheck
istioctl install -y --set profile=demo
kubectl get pods -n istio-system
istioctl verify-install
```

Профиль `demo` ставит istiod, ingress gateway и egress gateway — для занятия
этого достаточно, namespace `istio-system` создастся сам. Все три пода должны
быть `1/1 Running`.

У преподавателя Istio в кластере уже стоял с прошлого прогона, поэтому на
занятии этот шаг пропущен — у вас он нужен.

### 4.3. Порт 30001

Бастион проксирует на порт **30001**, значит `istio-ingressgateway` должен
слушать именно его, а Istio по умолчанию выдаёт случайный из диапазона.

```bash
kubectl -n istio-system get svc istio-ingressgateway
```

```text
NAME                   TYPE           CLUSTER-IP     EXTERNAL-IP   PORT(S)
istio-ingressgateway   LoadBalancer   10.233.48.85   <pending>     15021:32071/TCP,80:31234/TCP,...
```

Вот она, живая иллюстрация к разделу 3: тип `LoadBalancer`, а `EXTERNAL-IP`
навсегда `<pending>` — раздавать внешние адреса на bare-metal некому. Работает
NodePort под ним, и его мы сейчас и поправим (порт `http2`, индекс 1):

```bash
kubectl -n istio-system patch svc istio-ingressgateway --type=json \
  -p='[{"op":"replace","path":"/spec/ports/1/nodePort","value":30001}]'
kubectl -n istio-system get svc istio-ingressgateway
# PORT(S)  15021:31081/TCP,80:30001/TCP,443:31178/TCP,...
```

### 4.4. Инъекция сайдкаров

```bash
kubectl get pods                  # сейчас 1/1
kubectl label ns default istio-injection=enabled --overwrite
kubectl get pods                  # всё ещё 1/1 — и это правильно
kubectl rollout restart deploy/webserver-app
kubectl get pods                  # стало 2/2
```

Метка на namespace **не трогает уже запущенные поды**. Sidecar приезжает
вместе с новым подом, поэтому нужен `rollout restart`. `2/2` — это ваш
контейнер плюс Envoy рядом с ним:

```bash
kubectl get pod -l app=simple-web -o jsonpath='{.items[0].spec.containers[*].name}'
# web istio-proxy
```

### 4.5. Gateway и VirtualService

```bash
cd 02.k8s_istio_demo              # хосты уже подставлены, см. «Адреса»
kubectl apply -f istio-gw-vs.yaml
kubectl get gateways.networking.istio.io,virtualservice
```

Имя группы в `get` обязательно. Короткое `kubectl get gateway` вернёт
`No resources found`: после установки Gateway API это имя резолвится в
`gateway.networking.k8s.io`, а наш Gateway лежит в `networking.istio.io`.

Два объекта с разными владельцами:

- **Gateway** — точка входа: какой под-шлюз, какой порт, какие `Host`
  принимаем. Сам никуда не маршрутизирует.
- **VirtualService** — правила: для этого хоста и этого пути отправить в
  такой-то Service.

Проверяем — обязательно с заголовком `Host`, Gateway матчит именно его:

```bash
curl -s -H "Host: app.k8s-9.sa"  http://192.168.208.9:30001/    # 200, v1
curl -s -H "Host: app.k8s-9.sa"  http://192.168.208.10:30001/   # 200, v1
curl -s -o /dev/null -w '%{http_code}\n' -H "Host: foo.bar" http://192.168.208.9:30001/
curl -s -o /dev/null -w '%{http_code}\n' http://192.168.208.9:30001/
```

Отвечают **обе** ноды: NodePort открыт на каждой, а Envoy внутри кластера сам
доводит запрос до нужного пода. С чужим хостом и вовсе без хоста — 404.

Из браузера — `http://app.k8s-9.sa/`, заголовок проставит бастион.

### 4.6. Канарейка на весах

```bash
kubectl apply -f app-v2.yaml
kubectl get pods -l app=simple-web --show-labels
for i in $(seq 1 40); do curl -s -H "Host: app.k8s-9.sa" http://192.168.208.9:30001/; done | sort | uniq -c
```

Пока правил нет — трафик размазался по обеим версиям примерно поровну: у подов
v2 тот же label `app: simple-web`, значит Service видит их наравне.

```bash
kubectl apply -f istio-canary.yaml
for i in $(seq 1 40); do curl -s -H "Host: app.k8s-9.sa" http://192.168.208.9:30001/; done | sort | uniq -c
```

Теперь примерно 90/10. **DestinationRule** режет поды сервиса на subsets по
метке `version`, **VirtualService** раскидывает между ними проценты. То, ради
чего в ingress-nginx городят аннотации `canary-*`, здесь два поля спецификации.

Веса — вероятность на запрос, а не квота: на прогоне сорок запросов дали 34/6,
а следующие сорок — 39/1. Так и должно быть.

VirtualService в обоих файлах называется одинаково, `simple-web-vs`, поэтому
`istio-canary.yaml` **заменяет** маршрут из `istio-gw-vs.yaml`, а не добавляется
к нему. Работает и в обратную сторону: примените `istio-gw-vs.yaml` ещё раз —
веса исчезнут, и трафик снова пойдёт примерно пополам, пока жива v2. Чтобы
отдать всё на v1, поставьте веса 100 и 0.

## 5. Убрать за собой

```bash
kubectl delete -f istio-canary.yaml -f istio-gw-vs.yaml -f app-v2.yaml
kubectl delete -f ../01.k8s_objects_demo/app.yaml
kubectl label ns default istio-injection-
```

Если хотите попробовать 6.8 — `app.yaml` не удаляйте, маршрут ведёт в тот же
`simple-web-service`. `nodePort` 30001 у `istio-ingressgateway` тоже не трогаем:
на него смотрит бастион.

## 6. Gateway API — самостоятельно, на k3s

На занятии до этой части не дошли, поэтому она уходит на самостоятельный
разбор: прочитать здесь, сделать по заданию 3 из вики. Istio остаётся на `k8s`,
Gateway API ставим на `k3s`. Бастион сам выбирает кластер по имени:

| Имя | Куда ведёт | Кто отвечает |
| --- | --- | --- |
| `*.k8s-<N>.sa` | `192.168.208.<N>:30001` | Istio |
| `*.k3s-<N>.sa` | `192.168.203.<N>:30001` | Gateway API |

`<N>` здесь — последнее число в адресе ноды. У преподавателя k3s —
`192.168.203.5`, имя — `app.k3s-5.sa`.

### 6.1. Зачем это, если есть Ingress

`Ingress` из кластера никуда не делся, но развитие остановлено: новых полей в
нём не будет. В самом объекте есть только хост и путь, всё остальное живёт в
аннотациях конкретного контроллера:

```
nginx.ingress.kubernetes.io/rewrite-target: /
nginx.ingress.kubernetes.io/canary-weight: "10"
```

Такой манифест привязан к nginx, и никакая валидация об этом не скажет.

Gateway API разносит это на три объекта с разными владельцами:

| Объект | Кто владеет | Что описывает |
| --- | --- | --- |
| `GatewayClass` | администратор кластера | какая реализация обслуживает шлюзы |
| `Gateway` | администратор платформы | точка входа: порты, протоколы, домены, TLS |
| `HTTPRoute` | команда приложения | правила маршрутизации до своих сервисов |

Параллель с разделом 4 прямая: `Gateway` занял место Gateway Istio,
`HTTPRoute` — место VirtualService. Разница в том, что эти объекты понимает не
только Istio, но и NGINX Gateway Fabric, Envoy Gateway, Traefik и другие.

### 6.2. Что уже есть в k3s

```bash
kubectl --context k3s get crd | grep gateway.networking.k8s.io
kubectl --context k3s get gatewayclass
```

Первая команда покажет десяток CRD: k3s с версии 1.37 ставит их сам. Вторая
ответит `No resources found`. Это и есть устройство Gateway API: CRD — только
словарь, а понимать его должна реализация, и её пока нет.

Если и первый список пуст, у вас k3s старше 1.37: поставьте CRD командой из
6.8, только с `--context k3s`.

### 6.3. Ставим реализацию

```bash
NGF=https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.9.2/deploy
kubectl --context k3s apply --server-side -f $NGF/crds.yaml
kubectl --context k3s apply -f $NGF/nodeport/deploy.yaml
kubectl --context k3s -n nginx-gateway rollout status deploy
kubectl --context k3s get gatewayclass
```

```
NAME    CONTROLLER                                   ACCEPTED   AGE
nginx   gateway.nginx.org/nginx-gateway-controller   True       2m26s
```

У преподавателя это заняло две с половиной минуты, почти половина ушла на образ.
Образ есть и под amd64, и под arm64. Пока идёт установка, в событиях мелькнёт
`secret "server-tls" not found` — секрет создаёт соседняя задача, ждать.

`--server-side` в первой строке обязателен. Обычный `apply` хранит копию
манифеста в аннотации, а один из CRD туда не помещается:

```
The CustomResourceDefinition "nginxproxies.gateway.nginx.org" is invalid:
metadata.annotations: Too long: may not be more than 262144 bytes
```

### 6.4. Приложение и маршрут

```bash
cd ../03.k8s_gateway_demo
sed -i 's/app.k3s-XX.sa/app.k3s-5.sa/' gateway.yaml gateway-split.yaml
kubectl --context k3s create ns workshop
kubectl --context k3s -n workshop apply -f app.yaml -f app-next.yaml -f gateway.yaml
kubectl --context k3s -n workshop get gateway,httproute,deploy,svc
```

```
NAME                                            CLASS   ADDRESS       PROGRAMMED   AGE
gateway.gateway.networking.k8s.io/workshop-gw   nginx   10.43.5.167   True         30s

NAME                                TYPE       CLUSTER-IP    PORT(S)        AGE
service/workshop-gw-nginx           NodePort   10.43.5.167   80:30001/TCP   30s
```

`workshop-gw-nginx` вы не писали: контроллер на каждый `Gateway` сам поднимает
Deployment с nginx и Service. Тип сервиса и порт 30001 задаёт объект
`NginxProxy` из `gateway.yaml`. Это уже не стандарт, а настройка конкретной
реализации.

```bash
curl -s -H "Host: app.k3s-5.sa" http://192.168.203.5:30001/ | grep title
curl -s -o /dev/null -w '%{http_code}\n' -H "Host: other.sa" http://192.168.203.5:30001/
```

Свой `Host` отвечает 200, чужой — 404. Если прописать имя в `/etc/hosts` на
адрес бастиона, `http://app.k3s-5.sa` откроется и в браузере.

### 6.5. Веса

```bash
kubectl --context k3s apply -f gateway-split.yaml
for i in $(seq 100); do
  curl -s -H "Host: app.k3s-5.sa" http://192.168.203.5:30001/ | grep -o "version next" || echo base
done | sort | uniq -c
```

На прогоне вышло 94 к 6 при весах 90 и 10. Отдельного DestinationRule, как в
Istio, не нужно: веса стоят прямо на `backendRefs`.

### 6.6. Где искать причину, если не работает

Не в логах, а в `status` самого маршрута:

```bash
kubectl --context k3s -n workshop describe httproute web
```

Два условия отвечают на два вопроса. `Accepted` — принял ли маршрут шлюз,
подходит ли ему имя хоста. `ResolvedRefs` — нашлось ли то, на что маршрут
ссылается. В задании 3 нужно сломать и то, и другое и записать, что ответит
клиенту nginx.

### 6.7. Убрать за собой

Сначала шлюз, потом контроллер:

```bash
kubectl --context k3s delete ns workshop
kubectl --context k3s delete -f $NGF/nodeport/deploy.yaml
kubectl --context k3s delete -f $NGF/crds.yaml
```

CRD из `gateway.networking.k8s.io` не удаляйте, они принадлежат самому k3s.

### 6.8. То же на Istio, если интересно

`gateway-istio.yaml` — тот же маршрут, но с `gatewayClassName: istio`, для
кластера `k8s` и приложения из раздела 3. CRD там надо поставить самому,
kubespray их не приносит, а класс `istio` появится сразу после них:

```bash
kubectl --context k8s apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.1/standard-install.yaml
sed -i 's/app.k8s-XX.sa/app.k8s-9.sa/' gateway-istio.yaml
kubectl --context k8s apply -f gateway-istio.yaml
NP=$(kubectl --context k8s get svc web-gw-istio -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
curl -s -H "Host: app.k8s-9.sa" http://192.168.208.9:$NP/
```

Порт здесь случайный, не 30001: Istio тоже поднимает под каждый `Gateway` свой
Service, а 30001 уже занят `istio-ingressgateway`, на который смотрит бастион.

## Грабли

**Поды без сайдкара.** Метка `istio-injection=enabled` действует на поды,
которые создаются **после** неё. Уже работающие надо пересоздать, иначе
`READY` останется `1/1`: приложение отвечать будет, но Envoy рядом с ним нет.

**`app.k8s-XX.sa` в манифесте.** Это плейсхолдер, а не имя хоста. Istio
проглотит его молча и будет отвечать 404. Gateway API проверяет имена:
`Gateway` создастся, а `HTTPRoute` будет отвергнут с `Invalid value`. Частый
случай — подставили в `istio-gw-vs.yaml`, забыли в `istio-canary.yaml`, и после
канарейки всё сломалось.

**Curl без заголовка Host.** `curl http://192.168.208.9:30001/` вернёт 404 и
это правильно: Gateway принимает только перечисленные в нём имена. Запрос
должен идти с `-H "Host: ..."` или через бастион, который этот заголовок
проставляет сам.

**`EXTERNAL-IP` у istio-ingressgateway — `<pending>`.** Так и будет всегда, ждать
нечего. Работает NodePort под этим сервисом.

**Пустой `endpointslices`.** Service создан, адрес есть, DNS отвечает, а
приложение нет — ищите расхождение между `spec.selector` сервиса и метками подов.

**Веса не дают ровно 90/10.** Это вероятность на каждый запрос. На сорока
запросах разброс нормален, гонитесь за процентами на тысяче.

## История команд с занятия

```
cd 12.K8s.Objects/01.k8s_objects_demo/
kubectl get pods -A
vim pod_exec.yaml
kubectl apply -f pod_exec.yaml
kubectl delete -f pod_exec.yaml
vim pod_live.yaml
kubectl apply -f pod_live.yaml
kubectl delete -f pod_live.yaml
vim pod_probes.yaml
kubectl apply -f pod_probes.yaml
kubectl exec probes-demo -- rm /usr/share/nginx/html/ready.html
kubectl get pods
kubectl delete -f pod_probes.yaml
vim deployment.yaml
kubectl apply -f deployment.yaml
vim deployment.yaml
kubectl apply -f deployment.yaml
vim deployment.yaml
kubectl apply -f deployment.yaml
kubectl delete -f deployment.yaml
vim app.yaml
kubectl apply -f app.yaml
vim app.yaml
kubectl apply -f app.yaml
vim app.yaml
kubectl apply -f app.yaml
curl -L https://istio.io/downloadIstio | sh -
cd ../02.k8s_istio_demo/
istioctl version
istioctl x precheck
kubectl get pods -n istio-system
kubectl label ns default istio-injection=enabled --overwrite
vim istio-gw-vs.yaml
kubectl apply -f istio-gw-vs.yaml
curl -s -H "Host: app.k8s-9.sa" http://192.168.208.9:30001/
vim app-v2.yaml
kubectl apply -f app-v2.yaml
vim istio-canary.yaml
kubectl apply -f istio-canary.yaml
kubectl apply -f istio-gw-vs.yaml
```
