#!/usr/bin/env bash
# 영상 도구 묶음 설치(묶음 안에 함께 들어간다). 인터넷에서 받지 않고 이 폴더의 파일만 쓴다. 하나라도 안 되면 1 로 끝내 부른 쪽이 예전 방식으로 돌아간다.
set -u
D=$(cd "$(dirname "$0")" && pwd)
t0=$(date +%s)
sudo DEBIAN_FRONTEND=noninteractive timeout 120 dpkg -i --force-confold "$D"/debs/*.deb > /tmp/dpkg.log 2>&1 || { tail -5 /tmp/dpkg.log; exit 1; }
echo "[묶음] 프로그램·글꼴 $(( $(date +%s)-t0 ))초"
timeout 120 python -m pip install -q --no-index --find-links "$D/wheels" -r "$D/video_requirements.txt" || exit 1
echo "[묶음] 파이썬 $(( $(date +%s)-t0 ))초"
mkdir -p ~/.cache/ms-playwright && cp -a "$D"/ms-playwright/. ~/.cache/ms-playwright/ || exit 1
command -v ffmpeg >/dev/null && fc-list | grep -qi cjk || exit 1
timeout 40 python - <<'P' || exit 1
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b = p.chromium.launch(); g = b.new_page(); g.set_content("<canvas>"); assert g.screenshot(); b.close()
P
echo "[묶음] 끝 $(( $(date +%s)-t0 ))초"
