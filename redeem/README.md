# Discord → Ninja Saga gift card di Ubuntu

Target channel: https://discord.com/channels/1400623256909905931/1400874428652589187

Folder server: `/home/admins/apps/ns-redeem`, akun Linux `admins`.
Folder lokal ini adalah sumber script. Password SSH tidak disimpan dalam script atau konfigurasi proyek.

## Cara kerja

Browser Chromium khusus berjalan **headless** di Ubuntu secara default. Desktop virtual/VNC hanya dijalankan saat mode bantuan diaktifkan. PC Windows boleh sleep; layanan Ubuntu tidak bergantung pada jendela browser Windows atau koneksi SSH yang terus terbuka. Login game dan Discord dilakukan pada browser server dan disimpan di profil privat server, tanpa menyalin sesi dari Chrome lokal. Saat idle hanya tab Discord yang dimuat; sesudah klaim sukses, tab game kembali ke halaman kosong agar game tidak terus memakai CPU/RAM.

`watch_codes.py` membaca pesan yang sedang dimuat dari channel Discord terpilih, menangkap gift card `XXXX-XXXX-XXXX-XXXX`, lalu mengisi form resmi `https://ninjasaga.cc/redeem`. Kode stamina seperti `NSCCFREE100ROLLS` tidak diproses. Ini memakai browser Discord, bukan bot Discord resmi atau token akun pribadi.

Browser Ubuntu dan pemantau **sudah aktif**. Discord sudah login, channel codes dan 10 pesan berhasil dibaca, serta kode lama sudah dicatat tanpa klaim ulang. Game sebelumnya berhasil login sebagai `fauzan1adn`; halaman game tidak dibiarkan terbuka ketika menunggu kode. reCAPTCHA Ubuntu dapat meminta tantangan lanjutan. Status live test dicatat di bawah.

## Akses browser server saat perlu bantuan

Mode normal headless tidak membuka port VNC/web viewer. Untuk login ulang atau CAPTCHA, masuk ke Ubuntu lewat SSH dan aktifkan mode desktop:

```bash
systemctl --user stop ns-redeem-watcher
systemctl --user set-environment NS_BROWSER_DESKTOP=1
systemctl --user restart ns-redeem-browser
```

Mode ini menggunakan profil login yang sama. Jangan mengirim ulang kode yang sudah dicatat oleh pemantau. Setelah desktop siap, di PowerShell Windows jalankan:

```powershell
ssh -N -L 6085:127.0.0.1:6085 admins@10.5.7.249
```

Biarkan terminal itu terbuka saat ingin melihat/mengoperasikan browser. Buka:

http://localhost:6085/vnc.html?autoconnect=true&resize=scale

Desktop web/VNC dan port kontrol browser hanya mendengarkan pada loopback Ubuntu; tidak dipublikasikan ke jaringan. Login Discord langsung di tab Discord browser server (bisa lewat fitur QR Discord resmi). Tidak perlu mengirim password Discord ke chat atau memasukkan token akun pribadi ke `.env`.

Gunakan Ctrl+Tab di desktop web untuk berpindah tab. Setelah bantuan selesai, kembali ke headless dari SSH:

```bash
systemctl --user unset-environment NS_BROWSER_DESKTOP
systemctl --user restart ns-redeem-browser
```

Tunggu channel Discord selesai dimuat (cold start dapat memerlukan sekitar 1–2 menit pada batas CPU ini), lalu jalankan `systemctl --user start ns-redeem-watcher`. Jika pemantau sudah berstatus pause atau memiliki klaim `attempting`, periksa hasilnya dulu; mengganti mode tidak menghapus perlindungan tersebut.

Terminal tunnel boleh ditutup dan PC boleh sleep. Browser Ubuntu tetap berjalan. Alternatif ketika menjalankan launcher manual: `server_browser.py --desktop`; tanpa argumen memakai headless.

## Kredensial game

Salin `.env.example` menjadi `.env` dan isi `NS_USERNAME`, `NS_PASSWORD`. `.env` diabaikan oleh Git. Di Ubuntu izinnya `600`, folder dan profilnya privat. Username harus cocok dengan akun yang benar-benar login pada halaman redeem; pemantau memeriksanya sebelum mengirim klaim. Password tidak digunakan untuk login ulang otomatis ketika sesi habis.

`probe_browser.py --login` dapat dipakai untuk satu percobaan login game setelah form diverifikasi; probe memblokir request `/api/giftcards/redeem`, sehingga tidak dapat mengklaim kode. Jangan jalankan probe bersamaan dengan layanan browser karena keduanya memakai profil yang sama.

## Layanan

```bash
systemctl --user status ns-redeem-browser
systemctl --user start ns-redeem-browser
# Setelah login game/Discord dan channel terlihat:
systemctl --user start ns-redeem-watcher
journalctl --user -u ns-redeem-watcher -f
# Menghentikan pemantauan:
systemctl --user stop ns-redeem-watcher
```

Layanan browser memakai user lingering agar tetap berjalan setelah SSH putus. Browser dibatasi CPU 75% dari satu core (server memiliki 2 core), MemoryHigh 1 GiB dan MemoryMax 1400 MiB. Pemantau dibatasi CPU 20% dari satu core dan RAM 256 MiB. Proses Chromium telah diperiksa berada dalam cgroup layanan browser sehingga batasnya benar-benar berlaku; koneksi D-Bus desktop dinonaktifkan hanya untuk browser ini agar prosesnya tidak pindah ke scope terpisah. Melewati batas RAM dapat mematikan browser/pemantau; ini mengurangi risiko browser menghabiskan seluruh RAM server, bukan jaminan server selalu bebas gangguan. Pemantau tidak restart otomatis ketika login bermasalah atau satu klaim gagal. Mulai pemantau setelah browser siap. Auto-start pemantau saat boot belum diaktifkan.

## Pemeriksaan kesehatan dan notifikasi

`ns-redeem-health.timer` berjalan setiap sekitar 1 menit, terpisah dari browser/pemantau. Ia memeriksa status kedua layanan dan heartbeat `health.json`, sehingga proses yang crash/OOM/macet tetap dapat terdeteksi. Pemantau memperbarui heartbeat sekitar 15 detik; tanpa kabar selama 120 detik (180 detik saat startup/check login/klaim) dianggap macet. Ini menambah waktu deteksi untuk kasus macet.

Discord keluar dari channel/logout terdeteksi oleh loop pemantau. Login game diverifikasi ketika kode akan diklaim, dengan menunggu kontrol akun resmi selesai dimuat; halaman login yang muncul sementara saat auto-login tidak langsung dianggap logout. Login tidak terkonfirmasi/akun salah menghentikan klaim dan menghasilkan alert. **Laporan harian tidak memeriksa ulang sesi game**, dan login ulang tidak dijalankan otomatis oleh script.

Alert Discord mencakup browser/pemantau mati, heartbeat macet, kebutuhan login/CAPTCHA, klaim ditolak/hasil tidak pasti, dan pemulihan. Alert yang sama tidak dikirim lagi setelah delivery sukses. Jika pengiriman gagal, pemeriksaan berikutnya dapat mencoba mengirim alert lagi; ini tidak mengulang klaim. URL webhook dan password tidak dimasukkan ke pesan atau log error pengiriman.

**Webhook pengguna sudah dikonfigurasi secara privat di `.env`, dan satu pesan tes berhasil dikirim.** `ns-redeem-daily.timer` mengirim laporan aktif/tidak aktif **setiap hari pukul 00.30 WIB (Asia/Jakarta)**, termasuk ketika layanan sehat. Jadwal diverifikasi setara pukul 17.30 UTC hari sebelumnya; timer memakai `Persistent=true` sehingga laporan yang terlewat ketika server mati dapat dikirim setelah server kembali menyala. Browser/pemantau dan umur heartbeat diperiksa; ini tidak menjamin klaim atau sesi game pasti valid.

Untuk mengganti webhook atau mengulangi tes secara sengaja:

```bash
nano /home/admins/apps/ns-redeem/.env
# Isi DISCORD_WEBHOOK_URL dengan URL webhook resmi Discord.
cd /home/admins/apps/ns-redeem
.venv/bin/python health_check.py --test
systemctl --user start ns-redeem-health.service
journalctl --user -u ns-redeem-health.service -n 10
```

Webhook dibaca ulang tiap pemeriksaan; tidak perlu restart browser. Aktifkan notifikasi channel Discord itu di aplikasi HP. `alert-state.json` menyimpan status `unconfigured`, `ready`, `failed`, atau `sent`; laporan harian dikirim terpisah dari deduplikasi alert gangguan. `systemctl --user list-timers ns-redeem-daily.timer` menampilkan jadwal berikutnya. Respons webhook telah mengonfirmasi pengiriman tes, tetapi pengaturan push HP tetap diatur pengguna.

Ketika maintenance sengaja menghentikan browser/pemantau, health check juga melihatnya sebagai berhenti. Hentikan timer sementara bila tidak ingin alert maintenance, lalu aktifkan kembali setelah selesai. Timer dibatasi CPU 10% satu core, RAM 96 MiB dan timeout 45 detik; ia hanya berjalan sebentar tiap menit.

Jika seluruh Ubuntu mati atau internetnya putus total, pemeriksa pada server yang sama tidak dapat mengirim notifikasi. Kondisi ini memerlukan pemantau eksternal; belum dipasang. Alert lewat Discord juga bergantung pada ketersediaan Discord/jaringan dan pengaturan notifikasi HP.

## Batas percobaan dan CAPTCHA

- Pemindaian pertama pada instalasi/akun baru hanya mencatat kode yang sudah ada. Setelah baseline disimpan, restart memproses kode yang belum tercatat dan masih terlihat di channel, termasuk yang muncul ketika pemantau sempat mati. Migrasi instalasi lama mempertahankan baseline yang sudah ada. Kode yang tidak termuat oleh Discord atau sudah kehabisan kuota tetap dapat terlewat.
- SQLite `redeem.sqlite3` mencatat niat klaim **sebelum** pengiriman. Kode yang sama tidak dikirim ulang setelah restart, termasuk jika respons tidak pasti.
- Satu klik submit per kode. Jika satu klaim ditolak, CAPTCHA perlu bantuan manusia, atau hasil tidak pasti, pemantau berhenti dan menyimpan status pause. Tidak mengirim klaim berikutnya secara otomatis.
- CAPTCHA hanya melalui checkbox resmi. Tantangan gambar tidak diselesaikan otomatis atau dilewati. Buka desktop server untuk menanganinya; jangan klik Redeem manual tanpa terlebih dahulu memeriksa catatan percobaan.
- Setelah pause, periksa browser, respons dan ledger terlebih dahulu. Jangan hapus ledger atau status pause hanya untuk mengulang kode. Status `attempting` berarti hasil belum pasti dan memblokir restart pemantau sampai diselidiki.
- Klaim otomatis penuh tidak dapat dijamin: login Discord/game bisa habis, CAPTCHA bisa meminta manusia, tampilan situs bisa berubah, dan kode memiliki kuota.
- Otomasi akun Discord melalui browser dapat dibatasi oleh Discord; bot resmi dengan izin baca channel adalah alternatif jika pengelola server mengizinkannya.

## Uji live lokal 4 Desember 2026

Akun `fauzan1adn`, kode `GCDV-2CJM-GR3Y-X8M5`. Checkbox reCAPTCHA lolos lewat interaksi normal. Tepat satu request klaim dikirim dari Chrome lokal, bukan Ubuntu.

Endpoint teramati: `POST https://8630da35-7.b-cdn.net/api/giftcards/redeem`.
HTTP 400:

```json
{"success":false,"fails_left":2,"locked":false,"message":"This code has already been used, 2 attempts left."}
```

Klaim ditolak dan tidak diulang. Saldo yang terlihat tetap $0.00 gift card / $0.00 promo. Server tidak menjelaskan apakah penggunaan sebelumnya atau kuota kode yang menjadi penyebab. Kode tersebut diabaikan permanen oleh pemantau. Pengguna menyatakan tiga kegagalan menyebabkan cooldown satu jam.

## Instalasi manual / pemeriksaan

Python dan paket sistem Chromium diperlukan. File unit layanan berasumsi folder `%h/apps/ns-redeem`.

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python -m playwright install chromium
sudo .venv/bin/python -m playwright install-deps chromium
sudo apt-get install -y --no-install-recommends x11vnc novnc websockify
mkdir -p ~/.config/systemd/user
cp ns-redeem-*.service ns-redeem-*.timer ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now ns-redeem-health.timer ns-redeem-daily.timer
sudo loginctl enable-linger "$USER"
.venv/bin/python -m unittest test_watch_codes test_browser_claim test_server_browser test_health_check -v
```

Tes browser mengintersep seluruh trafik dan memakai respons mock; tidak menghubungi API game. Tes tersebut membuktikan satu pengiriman saat sukses/ditolak dan nol pengiriman untuk akun yang salah, bukan keberhasilan klaim live dari Ubuntu.

## Status Ubuntu

Diverifikasi 4 Desember 2026:

- Chromium/Playwright terpasang pada Ubuntu; `ns-redeem-browser` aktif dalam **headless** dan diaktifkan saat boot, user lingering aktif. Xvfb, x11vnc dan noVNC tetap terpasang untuk mode bantuan tetapi tidak berjalan saat headless.
- Dalam headless hanya port kontrol 9225 yang mendengarkan di loopback. Mode desktop sebelumnya teruji noVNC HTTP 200 dan handshake VNC lewat SSH, port 5905/6085 juga loopback-only. Kedua mode memakai profil login yang sama.
- Satu login game dari browser Ubuntu berhasil; username dikonfirmasi `fauzan1adn`, saldo gift/promo $0.00. Seluruh request redeem diblokir dalam probe login. Setelah layanan browser direstart, login game tetap tersimpan dan dikonfirmasi ulang tanpa login tambahan.
- Pengguna sudah login Discord melalui desktop server. Login bertahan setelah restart browser, channel yang benar terbuka dan selector pesan terverifikasi live: 10 pesan, 3 gift code.
- Checkbox reCAPTCHA di browser Ubuntu diklik sekali lewat alur resmi. Checkbox tetap belum terverifikasi dan muncul iframe tantangan lanjutan. Tidak mencoba memecahkan/melewati tantangan tersebut.
- **Tidak ada request klaim dari Ubuntu**, dan kode lama tidak diulang. Keberhasilan API redeem langsung dari Ubuntu belum dibuktikan; endpoint resmi yang teramati tetap terkait alur CAPTCHA browser.
- **25 tes lulus pada Ubuntu**, mencakup mode browser, parser, deduplikasi/pause/baseline persisten, catch-up setelah restart, satu request klaim mock, probe login tanpa klaim, deteksi layanan/heartbeat, deduplikasi/recovery alert, URL webhook, mention protection dan kerahasiaan error. Tidak ada notifikasi nyata dikirim dalam tes. Kompilasi Python dan verifikasi unit systemd juga lulus. LSP `ty`/`ruff` tidak tersedia pada lingkungan lokal; pasang executable tersebut atau perbarui perintah pada `pi-lsp.json` jika pemeriksaan LSP diperlukan.
- `ns-redeem-watcher` **aktif** sejak 09:14 UTC / 16:14 WIB. Ledger berisi 2 kode `existing_at_start` dan 1 kode lama `previously_rejected`, tanpa `attempting`/klaim baru dan tanpa pause. Otomasi sudah membaca DOM Discord live; kedatangan kode baru dan klaim sukses live dari Ubuntu belum teruji.
- Headless terverifikasi lewat user agent `HeadlessChrome`, Discord 10 pesan dan username game `fauzan1adn`. Pemeriksaan game memblokir route redeem dan menutup tab setelah selesai; tidak mengirim klaim.
- Sebelum perubahan ini browser desktop terukur sekitar 716 MiB; sampel headless setelah channel selesai dimuat dan tab game ditutup sekitar 567 MiB, hemat sekitar 149 MiB / 21%. Pemantau sekitar 88–90 MiB; Chromium/Discord tetap membutuhkan RAM walau headless. Ini sampel sesaat, bukan benchmark jangka panjang.
- Restart dengan tunnel aktif juga diperbaiki: pemeriksaan port mengizinkan socket TIME_WAIT sambil tetap menolak listener lain.
- Timer kesehatan dan laporan harian aktif serta diaktifkan saat boot. Satu tes webhook nyata berhasil dikirim; jadwal berikutnya 5 Desember 2026 pukul 00.30 WIB (4 Desember 17.30 UTC). Tidak ada klaim dalam tes ini.
- Pemeriksaan live mengungkap race: form login sementara terlihat sebelum auto-login menyelesaikan pemuatan akun. Guard diperbaiki untuk menunggu kontrol akun resmi, dengan regresi browser yang memodelkan login tertunda. Pemeriksaan sesi berkala yang sempat dicoba tidak dipasang pada loop pemantau; laporan harian memeriksa layanan/heartbeat, dan akun game divalidasi sebelum klaim. Login sempat dipulihkan manual selama investigasi; kode redeem tidak dikirim ulang.

Pemantau sekarang menunggu kode baru; PC Windows boleh sleep. Aktifkan mode desktop dan buka tunnel bila perlu inspeksi login atau CAPTCHA. Setelah reboot server, mulai pemantau secara manual sesudah browser dan channel siap; pemantau sengaja tidak auto-start/auto-retry. CAPTCHA memerlukan bantuan pengguna jika tantangan lanjutan muncul. Jangan menganggap klaim otomatis penuh telah terbukti.
