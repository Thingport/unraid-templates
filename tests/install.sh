#!/usr/bin/env bash
# Installs the template with the command Unraid itself would make of it, then registers an account and checks that it
# can still sign in after a restart, and after a change to the template's other tag. Doesn't cover Unraid's pages or
# its /mnt/user file system: see "Test on an Unraid server" in the README.
#
# For CI: it uses the template's real folders and container name, so it stops if either is there already.
set -euo pipefail

# Raise this now and then, to test with a newer Unraid.
webgui=ab7da55df462f34e94c4a7f1f0e347fe1894bf3b
root=$(cd "$(dirname "$0")/.." && pwd)
template=$root/templates/thingport.xml
appdata=/mnt/user/appdata/thingport
account='{"displayName":"Template test","email":"template-test@example.com","password":"template-test-password"}'
work=$(mktemp -d)

ok() {
  echo "ok: $*"
}

fail() {
  echo "FAIL: $*" >&2
  docker logs --tail 100 "$name" >&2 || true
  exit 1
}

field() {
  python3 -c 'import sys, xml.etree.ElementTree as ET; print(ET.parse(sys.argv[1]).findtext(sys.argv[2]))' "$template" "$1"
}

name=$(field Name)
image=$(field Repository)
other=${image%:*}:$(field Branch/Tag)
port=$(python3 -c 'import sys, xml.etree.ElementTree as ET
print(next(c.text for c in ET.parse(sys.argv[1]).findall("Config") if c.get("Type") == "Port"))' "$template")
base=http://127.0.0.1:$port

if [ -e "$appdata" ] || docker container inspect "$name" > /dev/null 2>&1; then
  echo "FAIL: $appdata or a container named $name is there already; this test would change it" >&2
  exit 1
fi

# Unraid runs docker through a wrapper of its own, which picks CPU cores; plain docker stands in for it.
mkdir -p "$work/plugins/dynamix.docker.manager/scripts"
printf '#!/bin/sh\nexec docker "$@"\n' > "$work/plugins/dynamix.docker.manager/scripts/docker"
chmod +x "$work/plugins/dynamix.docker.manager/scripts/docker"
curl -fsSL --retry 3 -o "$work/Helpers.php" \
  "https://raw.githubusercontent.com/unraid/webgui/$webgui/emhttp/plugins/dynamix.docker.manager/include/Helpers.php"

# Creates and starts the container from a template file, as Unraid's Apply does, and waits for Thingport to answer.
install() {
  local command
  # As root, as on Unraid, to make the folders.
  command=$(sudo php -d short_open_tag=1 "$root/tests/unraid-command.php" "$work/Helpers.php" "$1" "$work")
  echo "$command"
  docker pull -q "$2"
  bash -c "$command" > /dev/null || fail "docker refused the template's command"
  [ "$(docker inspect -f '{{.Config.Image}}' "$name")" = "$2" ] || fail "the container isn't on $2"
  docker start "$name" > /dev/null || fail "the container didn't start"
  wait_until_up
}

wait_until_up() {
  for _ in $(seq 120); do
    [ "$(docker inspect -f '{{.State.Running}}' "$name")" = true ] || fail "the container stopped while starting"
    if curl -fsS -m 5 "$base/api/health" 2> /dev/null | grep -q '"ok":true'; then return; fi
    sleep 1
  done
  fail "Thingport didn't answer on port $port within 2 minutes"
}

post() {
  curl -sS -m 20 -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d "$account" "$base$1"
}

echo "1. Installed on $image"
install "$template" "$image"
curl -fsS "$base/" | grep -q 'id="root"' || fail "the web page isn't served"
[ "$(post /api/register)" = 200 ] || fail "registering failed"
ok "the page opens on port $port, and the first account registered"
[ "$(sudo stat -c %u:%g "$appdata/data/postgres")" = 99:100 ] || fail "the database's folder isn't nobody:users"
ok "the database is in $appdata/data, owned by nobody:users"
label() {
  docker inspect -f "{{index .Config.Labels \"net.unraid.docker.$1\"}}" "$name"
}
[ "$(label webui)" = 'http://[IP]:[PORT:8080]/' ] || fail "the WebUI button's address is: $(label webui)"
curl -fsSL --retry 3 -o /dev/null -w '%{content_type}' "$(label icon)" | grep -q '^image/' || fail "the icon isn't a picture"
ok "the WebUI button has its address, and the icon loads"

echo "2. Restarted"
docker restart "$name" > /dev/null
wait_until_up
[ "$(post /api/login)" = 200 ] || fail "the account can't sign in after a restart"
ok "the account signs in"

echo "3. Changed to $other"
docker stop "$name" > /dev/null
[ "$(docker inspect -f '{{.State.ExitCode}}' "$name")" = 0 ] || fail "the stop wasn't clean"
docker rm "$name" > /dev/null
sed "s|<Repository>$image</Repository>|<Repository>$other</Repository>|" "$template" > "$work/other.xml"
install "$work/other.xml" "$other"
[ "$(post /api/login)" = 200 ] || fail "the account can't sign in on $other"
ok "the account signs in"

docker rm -f "$name" > /dev/null
echo "All checks passed."
