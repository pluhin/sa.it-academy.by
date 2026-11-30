#!/usr/bin/env bash
# Подключение self-hosted раннера GitHub Actions.
#
# Запускать обычным пользователем с sudo, НЕ от root: config.sh откажется
# работать от root, а сервис должен крутиться под непривилегированным юзером.
#
# Обязательные параметры:
#   REPO    owner/repo, например pluhin/md-sa2-NN-NN
#   TOKEN   одноразовый токен регистрации:
#           Settings -> Actions -> Runners -> New self-hosted runner
#
# Необязательные:
#   NAME    имя раннера        (по умолчанию: имя хоста)
#   LABELS  метки через запятую (по умолчанию: linux,my_runner)
#   DIR     куда ставить        (по умолчанию: ~/actions-runner)
#   VERSION версия агента       (по умолчанию: последний релиз)
#
# Пример:
#   REPO=pluhin/md-sa2-NN-NN TOKEN=AXXXX ./add_runner.sh
#
# Скрипт идемпотентный: повторный запуск перерегистрирует раннера и
# перезапустит сервис.
#
# Снять раннера:
#   cd ~/actions-runner
#   sudo ./svc.sh stop && sudo ./svc.sh uninstall
#   ./config.sh remove --token <новый токен>

set -euo pipefail

: "${REPO:?укажи REPO=owner/repo}"
: "${TOKEN:?укажи TOKEN=... (Settings -> Actions -> Runners -> New self-hosted runner)}"

NAME="${NAME:-$(hostname -s)}"
LABELS="${LABELS:-linux,my_runner}"
DIR="${DIR:-$HOME/actions-runner}"

case "$(uname -m)" in
  x86_64)        ARCH=x64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "архитектура $(uname -m) не поддерживается" >&2; exit 1 ;;
esac

if ! command -v curl >/dev/null; then
  sudo apt-get update -qq && sudo apt-get install -y -qq curl
fi

if [ -z "${VERSION:-}" ]; then
  LATEST="$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
    https://github.com/actions/runner/releases/latest)"
  VERSION="${LATEST##*/tag/v}"
fi
case "$VERSION" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "не удалось определить версию агента, задай VERSION=2.x.y" >&2; exit 1 ;;
esac

echo "раннер $NAME ($ARCH, v$VERSION) -> $REPO, метки: $LABELS"

mkdir -p "$DIR"
cd "$DIR"
curl -fsSL -o runner.tar.gz \
  "https://github.com/actions/runner/releases/download/v${VERSION}/actions-runner-linux-${ARCH}-${VERSION}.tar.gz"
tar xzf runner.tar.gz
rm -f runner.tar.gz

./config.sh --unattended --replace \
  --url "https://github.com/${REPO}" \
  --token "$TOKEN" \
  --name "$NAME" \
  --labels "$LABELS" \
  --runnergroup default

sudo ./svc.sh stop      2>/dev/null || true
sudo ./svc.sh uninstall 2>/dev/null || true
sudo ./svc.sh install "$USER"
sudo ./svc.sh start
sudo ./svc.sh status
