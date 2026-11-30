#!/bin/sh
# Runs ON THE VPS, called by .github/workflows/deploy-site.yml (wesolutions-landing-pages repo), after the files were copied to
# /root/wesales-landing/incoming:   sh /root/wesales-landing/deploy/deploy.sh
# 1. swaps the new site in with one move (the old one is kept as site.prev for a quick roll back)
# 2. starts or refreshes the nginx container (nothing else on the server is touched)
# 3. checks the page answers; if not, the previous site is put back and this script fails
set -eu
ROOT=/root/wesales-landing
log() { echo "[deploy-landing] $*"; }
[ -f "$ROOT/incoming/index.html" ] || { log "no $ROOT/incoming/index.html: nothing to deploy"; exit 1; }

rm -rf "$ROOT/site.prev"
[ -d "$ROOT/site" ] && mv "$ROOT/site" "$ROOT/site.prev"
mv "$ROOT/incoming" "$ROOT/site"
log "site swapped in"

# --force-recreate: the container's bind mount follows the directory it was started on, not the name. After the swap that is
# site.prev (deleted at the next deploy: nginx then answers 403, 2026-11-28), so the container is made again on the new "site".
docker compose -f "$ROOT/deploy/docker-compose.yml" -p wesales-landing up -d --remove-orphans --force-recreate

ok=""
for i in 1 2 3 4 5 6 7 8 9 10; do
  if curl -fsS -o /dev/null http://127.0.0.1:18660/healthz && curl -fsS http://127.0.0.1:18660/ | grep -q 'wesales'; then ok=1; break; fi
  sleep 2
done
if [ -z "$ok" ]; then
  log "the page did not answer: putting the previous site back"
  if [ -d "$ROOT/site.prev" ]; then rm -rf "$ROOT/site"; mv "$ROOT/site.prev" "$ROOT/site"; fi
  docker compose -f "$ROOT/deploy/docker-compose.yml" -p wesales-landing up -d --force-recreate || true   # on the restored site
  exit 1
fi
log "live at https://wesales.wesolutions.tech"
