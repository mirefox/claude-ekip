#!/usr/bin/env bash
# VPS hazırlık: Sure'u tamamen kaldırır, sonra Claude Code kurulumunu çalıştırır.
# Konsolda kullanım (root):  curl -sL raw.githubusercontent.com/mirefox/claude-ekip/main/scripts/h.sh -o h.sh && bash h.sh
set -uo pipefail
LOG=/root/vps-hazirla.log
exec > >(tee -a "$LOG") 2>&1

echo "==== 1) Sure kaldırılıyor ===="
if [[ -d /opt/sure ]]; then
  (cd /opt/sure && docker compose down -v --remove-orphans --rmi all) || true
fi
for v in $(docker volume ls -q 2>/dev/null | grep -i '^sure'); do docker volume rm -f "$v"; done
for c in $(docker ps -aq --filter "name=sure" 2>/dev/null); do docker rm -f "$c"; done
rm -rf /opt/sure
rm -f /etc/cron.d/sureupdate
# Sure ile ilgili diğer cron/systemd/betik kalıntıları
grep -ril 'sure' /etc/cron.d /etc/cron.daily /etc/cron.weekly 2>/dev/null | grep -v -e e2scrub -e sysstat -e sendmail | xargs -r rm -f
for u in $(systemctl list-unit-files --no-legend 2>/dev/null | awk '{print $1}' | grep -i sure); do
  systemctl disable --now "$u" || true; rm -f "/etc/systemd/system/$u"
done
rm -f /usr/local/bin/sure* /usr/local/bin/*sure-*
systemctl daemon-reload
# Caddy (finans.tahsincan.com HTTPS) — sistem servisiyse kapat
if systemctl list-unit-files 2>/dev/null | grep -q '^caddy'; then
  systemctl disable --now caddy || true
fi
docker system prune -af --volumes >/dev/null 2>&1 || true
echo "Kalan konteynerler:"; docker ps -a
echo "Kalan volume'ler:"; docker volume ls

echo "==== 2) Claude Code kurulumu ===="
rm -rf /opt/claude-ekip
git clone https://github.com/mirefox/claude-ekip.git /opt/claude-ekip
bash /opt/claude-ekip/scripts/kurulum-vps.sh

# Kurulum betiğinin istediği repo klonlarını ve ayarları 'claude' kullanıcısı için şimdiden hazırla
sudo -u claude -H bash -lc 'cd ~/projeler && ( [ -d claude-ekip ] || git clone -q https://github.com/mirefox/claude-ekip.git ) && bash claude-ekip/scripts/ayarlari-uygula.sh'
echo
echo "==== BİTTİ ==== Günlük: $LOG"
free -h
