#!/usr/bin/env bash
# h.sh sonrası düzeltme + durum raporu (root)
set -uo pipefail

echo "== Sure kalıntıları =="
for c in $(docker ps -aq 2>/dev/null); do docker rm -f "$c" >/dev/null; done
for v in $(docker volume ls -q 2>/dev/null | grep -i sure); do docker volume rm -f "$v"; done
docker system prune -af --volumes >/dev/null 2>&1 || true
echo "konteyner: $(docker ps -aq | wc -l)  volume: $(docker volume ls -q | wc -l)  /opt/sure: $([ -d /opt/sure ] && echo VAR || echo yok)"

echo "== claude kullanıcısı ayarları =="
sudo -u claude -H bash -lc 'cd ~/projeler && ( [ -d claude-ekip ] || git clone -q https://github.com/mirefox/claude-ekip.git ) && bash claude-ekip/scripts/ayarlari-uygula.sh'

echo "== Durum =="
echo "node: $(node -v 2>/dev/null || echo YOK)"
echo "gh: $(gh --version 2>/dev/null | head -1 || echo YOK)"
echo "tmux: $(tmux -V 2>/dev/null || echo YOK)"
echo "claude: $(sudo -u claude -H bash -lc '~/.local/bin/claude --version' 2>/dev/null || echo YOK)"
echo "servis dosyası: $([ -f /etc/systemd/system/claude-rc.service ] && echo VAR || echo YOK)"
echo "başlatıcı: $([ -x /home/claude/rc-baslat.sh ] && echo VAR || echo YOK)"
free -h | head -2
echo "== TAMAM =="
