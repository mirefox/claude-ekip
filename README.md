# claude-ekip

Tahsin'in VPS'inde 7/24 çalışan Claude Code kurulumu. PC kapalıyken bile telefondan/tarayıcıdan yönetilir.

## Mimari
```
 Telefon (Claude app → Code)  ─┐
 Herhangi bir tarayıcı         ├──►  Anthropic  ◄── (sadece giden HTTPS) ──  VPS
 (claude.ai/code)             ─┘                                            └─ claude remote-control
                                                                               ├─ projeler/claude-ekip   (bu repo: ayarlar)
                                                                               └─ projeler/<mobil-app>   (uygulama + ajanlar)
                                                                                     │
                                                                                     └──► GitHub (private repolar)
```
- VPS'te **gelen port açılmaz**; sunucu Anthropic'e kendisi bağlanır. Firewall değişikliği gerekmez.
- `--spawn same-dir`: Oturumlar `~/projeler` klasöründe açılır; her iş için ilgili repoya (ör. `mobil-app`) girip ayrı bir dalda çalışılır.
- İzin istekleri telefonuna **push bildirimi** olarak gelir (Claude Code'da `/config` → *Push when actions required*).

## Dosyalar
| Dosya | Ne işe yarar |
|---|---|
| `scripts/kurulum-vps.sh` | VPS'e her şeyi kurar (root ile bir kez) |
| `scripts/rc-baslat.sh` | Remote Control'ü düşerse yeniden başlatan döngü |
| `systemd/claude-rc.service` | Sunucu açılınca otomatik başlatır |
| `ayarlar/settings.json` | İzin kuralları: neye sormadan, neye sorarak, neye asla |
| `ayarlar/CLAUDE.md` | Tüm projelerde geçerli genel kurallar |

## İzin politikası
- ✅ **Sormadan:** dosya okuma, arama, `git status/diff/log`, test ve tip kontrolü
- ❓ **Sorarak:** dosya düzenleme, paket kurma, commit, push, web'den veri çekme
- ⛔ **Asla:** `.env` ve SSH anahtarlarını okuma, force push, `rm -rf`, `sudo`, `docker`

## Günlük kullanım
1. Telefonda Claude uygulaması → **Code** → VPS'teki oturumu seç (adı sunucunun hostname'i ile başlar).
2. Yeni iş için yeni oturum aç: *"mobil-app reposunda giriş ekranını yap"*.
3. Bildirim gelince onayla/reddet.

## Bakım
```bash
ssh root@tahsincan.com
systemctl status claude-rc          # çalışıyor mu?
sudo -iu claude tmux attach -t claude-rc   # canlı ekran (çıkmak: Ctrl+B sonra D)
sudo -iu claude claude update       # Claude Code güncelle
```
