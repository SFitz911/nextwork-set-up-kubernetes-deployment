#!/usr/bin/env bash
set -euo pipefail
REG=localhost:5050
docker ps --format '{{.Names}}' | grep -qx nextwork-registry || docker run -d --rm -p 5050:5000 --name nextwork-registry registry:2 >/dev/null
docker build -q -t nextwork-flask-backend backend
echo "Smoke test:"
docker rm -f nfb-smoke >/dev/null 2>&1 || true
docker run -d --rm --name nfb-smoke -p 18080:8080 nextwork-flask-backend >/dev/null
for i in $(seq 20); do curl -sf localhost:18080/healthz >/dev/null && break; sleep 1; done
curl -s localhost:18080/healthz; echo
n=$(curl -s localhost:18080/contents/kubernetes | python3 -c 'import sys,json;print(len(json.load(sys.stdin)["outcome"]))')
echo "GET /contents/kubernetes -> $n stories"; [ "$n" -gt 0 ]
docker rm -f nfb-smoke >/dev/null
docker tag nextwork-flask-backend $REG/nextwork-flask-backend:latest
docker push -q $REG/nextwork-flask-backend:latest
echo "Registry catalog:"; curl -s $REG/v2/_catalog; echo
curl -s $REG/v2/nextwork-flask-backend/tags/list; echo
docker rm -f nextwork-registry >/dev/null
echo "PASS: image built, tested and pushed"
