#!/usr/bin/env bash
# Remote Control sunucusunu tmux içinde, düşerse yeniden başlatarak çalıştırır.
# Ağ ~10 dk koparsa claude remote-control kapanır; bu döngü onu geri getirir
# (4 saat içinde açılırsa eski oturumlar da geri gelir).
export PATH="$HOME/.local/bin:$PATH"
cd "$HOME/projeler"

while true; do
  claude remote-control --spawn same-dir --permission-mode default
  echo "[$(date)] remote-control kapandı, 15 sn sonra yeniden başlıyor..."
  sleep 15
done
