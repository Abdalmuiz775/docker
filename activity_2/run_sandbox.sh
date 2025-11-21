#!/bin/bash





docker network create sandbox-net 2>/dev/null || echo "   Network 'sandbox-net' already exists."


mkdir -p logs
chmod 777 logs



docker run -d \
  --rm \
  --name mitm-proxy \
  --network sandbox-net \
  -v "$(pwd)/logs:/home/mitmproxy/.mitmproxy" \
  -p 8080:8080 \
  mitmproxy/mitmproxy mitmdump -s /dev/null




docker run --rm \
  --name sandbox-browser \
  --network sandbox-net \
  --read-only \
  -v /dev/shm:/dev/shm \
  -e "http_proxy=http://mitm-proxy:8080" \
  -e "https_proxy=http://mitm-proxy:8080" \
  zenika/alpine-chrome \
  --no-sandbox \
  --dump-dom \
  https://www.google.com > logs/browser_output.html




docker stop mitm-proxy

