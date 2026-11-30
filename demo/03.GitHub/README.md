# Занятие 03 — GitHub Actions

Файлы с занятия. Workflow кладутся в репозиторий в `.github/workflows/` —
GitHub подхватывает их оттуда сам, регистрировать пайплайн нигде не нужно.

| Файл | Что показывает |
|---|---|
| `workflows/1.yaml` | первый workflow, артефакт |
| `workflows/2.yaml` | `matrix` — три хоста параллельно |
| `workflows/3.yaml` | `workflow_dispatch` — ручной запуск с параметром |
| `workflows/4.yaml` | секрет и уведомление в Slack |
| `add_runner.sh` | подключение своего self-hosted раннера |

## Как повторить у себя

```bash
mkdir -p .github/workflows
cp workflows/1.yaml .github/workflows/1.yaml
git add --all && git commit -m "Add first github action" && git push
```

Дальше смотреть вкладку **Actions**.

Две вещи, на которых обычно спотыкаются:

- **Кнопка Run workflow** (для `3.yaml`) появляется только после того, как
  файл с `workflow_dispatch` попал в **дефолтную ветку**. В обычной ветке
  файл есть, а кнопки нет.
- **Имена артефактов в матрице** должны быть разными. На
  `upload-artifact@v4` одинаковые имена падают с ошибкой, хотя на `@v3`
  молча склеивались.

Для `4.yaml` нужно завести секрет: **Settings → Secrets and variables →
Actions → New repository secret**, имя `SLACK_WEBHOOK`, значение — полный
URL вебхука. И поправить `SLACK_CHANNEL` на канал своей группы.

## Свой раннер

`1.yaml` стоит на `runs-on: [my_runner]`, то есть ждёт self-hosted раннера
и до его появления висит в очереди. Подключается так:

```bash
REPO=<owner>/<repo> TOKEN=<токен> ./add_runner.sh
```

Токен берётся в **Settings → Actions → Runners → New self-hosted runner**,
он одноразовый и живёт около часа.

Редактировать скрипт не нужно — всё через переменные. Обязательных две,
`REPO` и `TOKEN`; при желании задаются `NAME`, `LABELS`, `DIR`, `VERSION`.
Раннер ставится systemd-сервисом, то есть переживает reboot и не умирает
вместе с SSH-сессией.

Снять:

```bash
cd ~/actions-runner
sudo ./svc.sh stop && sudo ./svc.sh uninstall
./config.sh remove --token <новый токен из UI>
```

Разбор теории — в основном репозитории курса, папка `03.1.GitHub.Actions/`.

## History

```bash
  154  cat ~/.ssh/id_ed25519.pub
  155  git remote rename origin origin-gitlab
  156  git remote add origin https://github.com/pluhin/md-sa2-37-26.git
  157  git remote remove origin
  158  git remote add origin git@github.com:pluhin/md-sa2-37-26.git
  159  git push -u origin --all
  160  mkdir -p .github/workflows
  161  vim .github/workflows/1.yaml
  162  git add --all
  163  git commit -m "Add first github action"
  164  git push --set-upstream origin master
  165  git pus
  166  git push
  167  ls
  168  ls -la
  169  mv .github ~
  170  git add --all
  171  git commit -m "Clean"
  172  git checkout master
  173  mv ~/.github/ .
  174  ls -la
  175  git add --all
  176  git commit -m "Add first github action"
  177  git push
  178  vim .github/workflows/2.yaml
  179  git add --all
  180  git commit -m "Add matrix github action"
  181  git push
  182  vim .github/workflows/3.yaml
  183  git add --all
  184  git commit -m "Add dispatch github action"
  185  git push
  186  vim .github/workflows/3.yaml
  187  cd ../
  188  vim
  189  vim add_runner.sh
  190  chmod +x add_runner.sh
  191  REPO=pluhin/md-sa2-37-26 TOKEN=XXXXXXXX ./add_runner.sh
  192  vim add_runner.sh
  193  ю/add_runner.sh
  194  ./add_runner.sh
  195  vim add_runner.sh
  196  REPO=pluhin/md-sa2-37-26 TOKEN=XXX ./add_runner.sh
  197  vim add_runner.sh
  198  REPO=pluhin/md-sa2-37-26 TOKEN=XXX ./add_runner.sh
  199  vim add_runner.sh
  200  cd 02.Git/
  201  vim .github/workflows/1
  202  vim .github/workflows/1.yaml
  203  git add --all
  204  git commit -m "Add runner"
  205  git push
  206  vim .github/workflows/4.yaml
  207  git add --all
  208  git commit -m "Add secret for action"
  209  git push
  210  history
```
