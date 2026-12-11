#!/usr/bin/env bash
# Claude Code Remote Control - VPS kurulumu
# Kullanım (VPS'e root olarak SSH ile bağlanıp):
#   git clone https://github.com/mirefox/claude-ekip.git /opt/claude-ekip
#   sudo bash /opt/claude-ekip/scripts/kurulum-vps.sh
set -euo pipefail

CLAUDE_USER="claude"
PROJE_DIZIN="/home/${CLAUDE_USER}/projeler"

if [[ $EUID -ne 0 ]]; then echo "Root olarak çalıştır: sudo bash $0"; exit 1; fi

echo "==> 1/5 Paketler kuruluyor (git, tmux, curl, gh)"
apt-get update -y
apt-get install -y git tmux curl ca-certificates gnupg
if ! command -v gh >/dev/null; then
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    -o /usr/share/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    > /etc/apt/sources.list.d/github-cli.list
  apt-get update -y && apt-get install -y gh
fi

echo "==> 2/5 Node.js 22 (Expo için)"
if ! command -v node >/dev/null || [[ $(node -v | cut -d. -f1 | tr -d v) -lt 20 ]]; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
  apt-get install -y nodejs
fi

echo "==> 3/5 '${CLAUDE_USER}' kullanıcısı (sudo YETKİSİZ — güvenlik için)"
if ! id "$CLAUDE_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$CLAUDE_USER"
fi
mkdir -p "$PROJE_DIZIN"
chown -R "$CLAUDE_USER:$CLAUDE_USER" "/home/${CLAUDE_USER}"

echo "==> 4/5 Claude Code kuruluyor"
sudo -iu "$CLAUDE_USER" bash -c 'curl -fsSL https://claude.ai/install.sh | bash'
sudo -iu "$CLAUDE_USER" bash -c 'grep -q ".local/bin" ~/.bashrc || echo "export PATH=\$HOME/.local/bin:\$PATH" >> ~/.bashrc'

echo "==> 5/5 Başlatıcı ve systemd servisi"
install -m 755 -o "$CLAUDE_USER" "$(dirname "$0")/rc-baslat.sh" "/home/${CLAUDE_USER}/rc-baslat.sh"
install -m 644 "$(dirname "$0")/../systemd/claude-rc.service" /etc/systemd/system/claude-rc.service
systemctl daemon-reload

cat <<EOF

✅ Kurulum bitti. Şimdi TEK SEFERLİK 3 adım (senin yapman gereken tek kısım):

  sudo -iu ${CLAUDE_USER}
  gh auth login                 # GitHub → HTTPS → tarayıcıda kodu onayla
  cd ${PROJE_DIZIN} && gh repo clone mirefox/claude-ekip
  bash claude-ekip/scripts/ayarlari-uygula.sh
  claude                        # /login yaz, tarayıcıda onayla, sonra /exit
  cd ${PROJE_DIZIN} && claude remote-control   # 'y' ile onayla, sonra Ctrl+C
  exit

Sonra root olarak servisi aç:
  systemctl enable --now claude-rc
  systemctl status claude-rc

Artık telefondaki Claude uygulamasında Code sekmesinden ya da claude.ai/code'dan bağlanabilirsin.
EOF
