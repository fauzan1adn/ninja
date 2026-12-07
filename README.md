# Investigasi API mission Ninja Saga

Tanggal: 2026-12-04. Target: https://ninjasaga.cc/.

## Redeem Discord di Ubuntu

Folder terpisah [redeem](redeem/README.md) menjalankan Chromium **headless** dan pemantau gift code di Ubuntu, dengan profil login persisten dan ledger SQLite. Kedua layanan aktif; Discord 10 pesan dan login game sudah diverifikasi memakai profil yang sama dalam headless, tanpa klaim tambahan. Sampel RAM browser turun dari 716 ke 567 MiB (sekitar 21%); pemantau sekitar 88–90 MiB. CPU/RAM tetap dibatasi. Desktop web hanya diaktifkan saat butuh login/CAPTCHA, lewat mode bantuan dan SSH. **reCAPTCHA Ubuntu dapat meminta tantangan lanjutan; klaim sukses otomatis belum terbukti.** 25 tes mode/parser/ledger/browser/health mock lulus. Timer kesehatan memeriksa crash/heartbeat tiap menit, dan laporan aktif/tidak aktif dikirim **setiap hari 00.30 WIB** ke webhook privat yang sudah dikonfigurasi; satu tes pengiriman berhasil. Laporan memeriksa layanan/heartbeat, sedangkan akun game diverifikasi sebelum klaim. Guard menunggu auto-login selesai agar form login sementara tidak menghasilkan alarm palsu. Restart memproses kode belum tercatat yang masih terlihat di channel. Server/jaringan mati total membutuhkan pemantau eksternal. Satu klaim sebelumnya di Chrome lokal ditolak sebagai kode sudah digunakan, dengan dua percobaan tersisa dan belum terkunci; kode itu tidak diulang. PC Windows boleh sleep ketika layanan berjalan di Ubuntu.

## Aplikasi desktop + installer BAT

Folder utama sudah diperbarui ke **Mission Runner v3.3**: tutup aplikasi lama, lalu jalankan `02-Start.bat` di folder proyek yang sama; tidak perlu ekstrak ZIP ulang. Untuk instalasi baru, ekstrak `release/NinjaSagaMissionRunner.zip`, jalankan `01-Install.bat`, lalu `02-Start.bat`. Panduan lengkap: [PANDUAN-APLIKASI.md](PANDUAN-APLIKASI.md).

**Mission Runner v3.4:** menambahkan 39 battle Special/Daily dan 7 puzzle lokal, sehingga seluruh 17 Daily dan 5 TP dalam katalog memiliki alur runner. Puzzle melewati validasi gear tempur, dan verifikasi Daily/TP menerima tanggal server pada kolom progres terakhir. Special dengan mekanik yang belum dimodelkan masih terkunci. **106 tes lokal lulus**, termasuk GUI ketiga kategori dan mock penyimpanan/verifikasi puzzle; belum ada clear live untuk perubahan ini. Regenerasi tambahan: `python -m tools.export_extra_missions <cache-SWF>` setelah exporter room/combat/ujian.

**Mission Runner v3.3:** kategori **Chunin** (level minimum 20, Genin/rank 1) dan **Jounin** (level minimum 40, Chunin/rank 2–3) sekarang memuat masing-masing **5 tahap ujian**. Tahap hanya terbuka setelah prasyarat sebelumnya tersimpan di server; tahap selesai dan rank yang sudah diperoleh dikunci. Sepuluh konfigurasi ujian diambil dari SWF publik, termasuk dua scroll Chunin, tiga arena, tes tertulis/hand seals/kekkai, salinan karakter dengan profil Hokage, rotasi atribut The Elements, dan dua fase Orochi (fase pertama sampai HP 50%, fase kedua mengalahkan Orochi). Kategori `Lainnya` tidak lagi menampung ujian ini. Entri Mission Room tetap 232, dengan 97 konfigurasi yang telah diperiksa, dan combat data memuat 134 model musuh.

Ujian memakai Start/Stop yang sama dan **berhenti setelah satu tahap**, termasuk pada Loop 3x/10x/Until Stop. Profil penuh dibaca ulang untuk mengonfirmasi clear sebelum tahap berikutnya terbuka. Chunin final memanggil `CharacterDAO.rankup` setelah simulasi battle menang dan sebelum menyimpan mission, mengikuti source; hasil akhir wajib membuktikan rank Chunin/Jounin di server. Request tulis tidak diulang saat hasil tidak pasti. Battle berjalan solo; aplikasi tidak merekrut atau mengganti tim otomatis. Salinan Tower dengan jutsu non-elemental/efek yang belum dimodelkan ditolak sebelum pengiriman hasil.

**92 tes otomatis lulus**, termasuk batas level/rank/progres seluruh 10 tahap, routing RPC dan rankup, gagal simulasi sebelum rankup, penolakan profil/rank yang tidak cocok, model battle asli, salinan Tower, rotasi elemen, fase Orochi, dan GUI. **Ujian Chunin/Jounin belum dijalankan live; tidak ada kenaikan rank, battle akun, atau pembelian pada pembaruan ini.** Model lokal dan mock RPC belum membuktikan penerimaan server.

Regenerasi data ujian setelah exporter combat/room: `python -m tools.export_exam_data` (memerlukan cache dekompilasi publik `ns-missions` dan `ns-code`). Exporter tersebut menambahkan konfigurasi ujian dan model legacy yang tidak tercakup exporter umum.

**Mission Runner v3.2:** menambahkan otomasi event **Christmas** dan **Thanksgiving** (**Battle** dan **Minigame**) dalam launcher dan kontrol **Start / Stop / Loop (3x / 10x / Until Stop)** yang sama. Memilih kategori `Christmas` atau `Thanksgiving` memunculkan dropdown **Jenis** (`Battle` / `Minigame`) dan sub-opsi target/boss (Christmas Area 1–5 Normal/Hard serta Boss `Vengeful Fury Jin`, Thanksgiving Boss 1–5 `ene_477`–`ene_481`, serta Minigame masing-masing). `combat_data.json` bertambah ke **120 musuh** (termasuk `ene_382`–`387` dan `ene_477`–`481`) dan **171 jutsu**, dan `battle_engine.py` memodelkan 14 efek boss event (`bunny_frenzy`, `reactive_force`, `among_rocks`, `add_cooldown`, `burn_hp`, `clear_buff_no_random`, `colliding_wave`, `dark_curse`, `dodge_reduction`, `drain_hp`, `ecstatic_sound`, `meridians_seal`, `pet_burn`, `pet_weaken`).

Alur event memeriksa status server (`getBattleStatus` / `getMiniGameStatus`), heart/energi, area terbuka, `Secret Key` (untuk Christmas Boss), serta state `z9t`/`z9f`, melakukan preflight battle lokal sebelum `startBattle` yang memakai heart, dan menandatangani `ItemDAO.getBossReward` (`_br`, `_zrb`) serta `finishMiniGame`. Request `start` maupun `finish` tidak diulang jika respons tidak pasti, dan loop otomatis berhenti saat heart event habis.

**80 tes otomatis lulus**, mencakup seluruh 72 tes sebelumnya ditambah uji proof `_br`/`_zrb` pembanding JavaScript, 11 musuh/efek event, ketersediaan/kunci/heart event, mock RPC Battle & Minigame Christmas/Thanksgiving, dan kontrol UI event. Pengujian event ini bersifat lokal/mock; **write Battle dan Minigame event serta Grade B/A/S belum diverifikasi melalui eksekusi live pada akun.**

**Mission Runner v3.1:** katalog Mission Room diperluas ke **232 ID** (`C`, `B`, `A`, `S`, `Special`, `Daily`, `TP`, `Event`, `Senjutsu`, `Lainnya`). Dropdown otomatis menonaktifkan mission yang sudah selesai sekali (`Special`), sudah selesai hari ini atau belum terkonfirmasi reset server (`Daily`), butuh prasyarat quest, butuh Premium, belum ditawarkan, atau belum punya konfigurasi battle. Mission `Special` dan `Daily` otomatis berhenti setelah 1 clear. Set perlengkapan gabungan (`relate_set`) tetap diizinkan memakai stat dasarnya, dan GUI tidak lagi membuat file log CSV otomatis di akhir mission.

GUI menyediakan login tanpa penyimpanan password/token, pemilihan karakter, katalog 81 mission dengan grade C/B/A/S dan level lock, pilihan loop 3x/10x/Until Stop, log per clear, serta pending Stop yang menunggu mission aktif/verifikasi akhir. Semua request jaringan berjalan di thread worker; UI tetap responsif.

**Mission Runner v3:** konfigurasi dan jalur eksekusi tersedia untuk **seluruh 81 mission: C 37, B 20, A 19, S 5**. Dropdown mengikuti syarat level masing-masing mission dan diperbarui setelah level naik. Runner menangani beberapa map, kelompok musuh bersamaan, encounter acak, koleksi item, boss, cooldown dan efek musuh yang digunakan konfigurasi tersebut. Grade S memakai `SLevelMission.startMission` dan `finishMission`, nonce server, serta reward/profil aktual; C/B/A tetap memakai `CharacterService.updateCharacter` dengan ID, reward, state hash dan proof mission terpilih. Request hasil yang tidak pasti tidak diulang.

Karakter GUI didukung pada level **1–100**. Perlengkapan dasar dibaca dari data publik dan tidak lagi dikunci ke Sai/back687/set7. Ada **171 jutsu damage elemental biasa**, termasuk Fire Whirl; tanpa jutsu yang siap, runner memakai serangan biasa. Senjata `wpn1501` mendukung efek akurasi dan blood feed. Pet aktif **Leiko (`snake_1`, skill 0–2)** didukung, termasuk giliran ATB, cooldown, poison, ID/level pet dalam hasil mission, dan pembaruan XP pet dari reward terkonfirmasi setiap clear. Profil pet dicocokkan lagi saat loop selesai; karakter tidak dipilih ulang di antara clear agar tidak memicu cooldown server. Pet/skill lain, efek perlengkapan khusus lain, bloodline/senjutsu dan bonus set gabungan tertentu masih dibatasi; alasannya ditampilkan secara spesifik. Mode loop yang sudah dipilih tidak dapat terhapus dengan mengklik checkbox yang sama. Sesi yang tidak dapat dipakai meminta login ulang.

**70 tes otomatis lulus**, mencakup konfigurasi dan pemilihan endpoint seluruh 81 mission, source encounter/musuh, proof Grade S pembanding JavaScript, efek musuh, GUI seluruh grade, Stop, batas rank dan ketidakpastian request. Ini merupakan pengujian lokal/fixture. Escort pernah diverifikasi live; log pengguna juga menunjukkan clear Grade C `msn44`. **Grade B/A/S belum diverifikasi melalui battle live.** Tidak ada battle atau pembelian baru yang dilakukan untuk perubahan v3.

Genin level 20 tetap dapat mengulang mission untuk gold: sisa XP **0**, sementara XP aktual (termasuk +0), gold, state, level, dan catatan clear diverifikasi. Transisi 19→20 menangani pemotongan XP di batas rank. Stop menunggu mission/verifikasi selesai; error tampilan tidak lagi mematikan pemrosesan hasil worker. Perbaikan batas rank dan Stop diuji dengan fixture, tanpa battle tambahan pada akun.

Pengemasan: `python tools/package_app.py` hanya memasukkan 16 file sumber/data/installer yang diizinkan, tanpa runtime, akun, password, token, log gameplay, atau executable game asli.

## Hasil terbaru: SaSule mencapai level 15 lewat API (2026-12-03)

Permintaan lanjut setelah tiga kemenangan awal sudah selesai. Runner berhenti begitu server mengonfirmasi level 15, lalu membaca ulang profil untuk memastikan level, XP, gold, dan jumlah kemenangan.

| Data | Awal permintaan lanjut | Akhir |
| --- | ---: | ---: |
| Level | 10 | 15 |
| XP | 12.465 | 30.220 |
| Gold | 25.165 | 33.115 |
| Kemenangan `msn28` | 3 | 56 |
| Kekalahan `msn28` | 0 | 0 |

Sebanyak **53 mission tambahan**, mendapat **17.755 XP dan 7.950 gold**. Tidak ada mission berikutnya setelah level 15.

### Log durasi, reward, saldo, dan sisa target

`mission-log.csv` berisi **49 clear** mulai kemenangan total #8 sampai #56; empat clear sebelumnya pada permintaan lanjut belum mencatat durasi, sehingga tidak dibuatkan angka perkiraan. Kolom: waktu selesai WIB, mission, total kemenangan, level sebelum/sesudah, durasi clear API dalam detik, XP/gold didapat, total XP/gold, sisa XP menuju level 15, dan perkiraan mission tersisa.

Durasi dihitung dari mulai simulasi battle lokal hingga hasil update dan level terverifikasi lewat API. Waktu login/pemilihan karakter awal tidak termasuk; ini bukan durasi animasi pada aplikasi Flash. Dari 49 baris: rata-rata **1,481 detik**, minimum **0,812**, maksimum **4,313**, total durasi clear **72,578 detik**. Baris terakhir: level 14→15, 0,891 detik, +335 XP, +150 gold, XP 30.220, gold 33.115, sisa XP 0, sisa mission 0.

Respons `update_inventory.xp` berisi XP terbaru, sedangkan `update_inventory.gold` dapat berisi saldo cache sebelum reward. Runner melacak penambahan gold yang diterima dan mencocokkan saldo akhir terhadap profil server; saldo akhir tersebut sudah terverifikasi. `level15-progress.jsonl` menyimpan diagnostik dan hasil final, tanpa password/token. Satu event berhenti awal menunjukkan pengecekan gold yang terlalu ketat; pembacaan profil mengonfirmasi reward tersimpan, dan request penyelesaian tersebut tidak dikirim ulang.

Jalankan `python level15.py` untuk melanjutkan Escort the Merchant sampai level 15 dengan log CSV yang ditambahkan setiap clear. Akun yang sudah level 15 tidak menjalankan mission lagi. Password diminta tersembunyi. Loop memakai XP/gold dan state `csf` dari respons server, sequence berurutan, serta verifikasi level di daftar karakter setiap mission dan profil lengkap saat selesai. Tidak membelanjakan gold/token atau mengalokasikan atribut.

Validasi terbaru **26/26 tes lulus**, termasuk batas berhenti, pergantian state/sequence, respons gold cache, serta log CSV yang bertambah tanpa menimpa baris lama atau menyimpan kredensial.

## Hasil sebelumnya: Escort the Merchant selesai 3/3 lewat API

Target pengguna sudah terpenuhi, tanpa browser, EXE, atau screenshot. `CharacterService.updateCharacter` berhasil tiga kali; catatan mission dibaca ulang dari server setelah setiap hasil, bukan hanya mengandalkan status 1.

| Data SaSule | Sebelum | Sesudah |
| --- | ---: | ---: |
| Level | 10 | 10 |
| XP | 11.460 | 12.465 |
| Gold | 24.715 | 25.165 |
| Kemenangan `msn28` | 0 | 3 |
| Kekalahan `msn28` | 0 | 0 |

Total bertambah **1.005 XP dan 450 gold**. Record server berturut-turut `28:1:0:1`, `28:2:0:2`, dan `28:3:0:3` (success:fail:time menurut parser klien; field terakhir server ini bernilai 1/2/3, tidak ditafsirkan sebagai timestamp). Run terakhir memakai `skill53` / Pillar of Flame di ketiga encounter, chakra 460→350→240→130 dan HP akhir 437/460. Chakra masih cukup sehingga fallback attack tidak terpakai pada run terakhir.

Server memberlakukan cooldown **20 detik** untuk pemilihan karakter (`cd` pada respons sukses, `cooldown` jika terlalu cepat). Dua pembacaan verifikasi awal ditolak karena cooldown; hasil mission tidak dikirim ulang. Pembacaan setelah cooldown mengonfirmasi kemenangan pertama dan kedua. Runner sekarang menunggu countdown eksplisit untuk pembacaan karakter; request penyelesaian battle tetap tidak diulang otomatis.

`mission28.py` menjalankan tiga mission pada setiap invocation, memakai jutsu damage yang terpasang saat chakra cukup dan cooldown siap, lalu attack biasa jika tidak ada yang bisa dipakai. CLI ini tetap dibatasi ke SaSule level 10–19. Data perlengkapan dan jutsu mengikuti runner bersama; efek khusus yang belum didukung ditolak sebelum mengirim hasil. Password dan token tetap hanya di memori. Pengujian lokal terakhir **22/22 lulus**, termasuk vektor proof pembanding JavaScript, pemakaian chakra/cooldown, rekaman HP, pembacaan ulang hasil, dan countdown pemilihan karakter.

## Login API terverifikasi

- Kredensial yang sama menerima HTTP 401 lewat `urllib`, tetapi HTTP 200 / `success: true` lewat `curl_cffi` dengan profil Chrome dan bootstrap homepage. Ini membuktikan kredensial valid. Pengaruh TLS, header/User-Agent, dan bootstrap belum diisolasi satu per satu.
- `check_login.py` sekarang memakai transport yang berhasil tersebut. Tidak ada password atau token yang disimpan ke file; request gagal tidak diulang otomatis.
- `amf_client.py` mengirim AMF3 dengan Py3AMF. Live `SystemService.snsLogin` menghasilkan status 1; `CharacterDAO.getCharactersList` dan `CharacterDAO.getCharacterById` juga menghasilkan status 1.
- `inspect_character.py` mengonfirmasi karakter `SaSule`, level 10, ID `00087712`, tanpa membuka aplikasi atau browser. Script ini hanya login dan membaca/memilih karakter; tidak menjalankan mission.
- Data library publik terbaru mengonfirmasi **Escort the Merchant = `msn28`**, level 10, XP 335, gold 150. SWF `mission_28` berisi tiga encounter terpisah: `Ene_04`, `Ene_05`, `Ene_05`. Target pengguna adalah tiga penyelesaian mission, jadi sembilan kemenangan encounter jika semua encounter wajib dilalui.
- Battle berjalan di klien dan hasilnya disimpan melalui `CharacterService.updateCharacter`. `mission28.py` mengimplementasikan jalur khusus mission ini dari kode klien publik: simulasi turn/ATB, HP/CP, jutsu/attack, cooldown, dodge/critical, combustion, bonus back item, state hash, dan proof hasil; hasil live tercantum di atas.

Instal dependensi dengan `python -m pip install -r requirements.txt`. Jalankan `python check_login.py` untuk cek login, atau `python inspect_character.py` untuk memastikan akun dapat mengakses SaSule melalui AMF. Keduanya meminta password secara tersembunyi.

Validasi terbaru: **26 pengujian lulus** (`python -m unittest discover -s . -p 'test_*.py' -v`), serta login JSON, login gameplay AMF, daftar karakter, dan pemilihan SaSule diuji live. LSP Python tidak tersedia; pasang/konfigurasikan `ty` atau `ruff` di konfigurasi LSP jika diperlukan. Py3AMF mengeluarkan satu peringatan deprecation dari dependensinya, tanpa kegagalan tes.

## Arsip temuan awal sebelum perbaikan transport

Bagian-bagian di bawah adalah catatan historis investigasi. Status dan hasil terbaru tercantum di bagian atas.

- Situs memakai login JSON `POST https://api.ninjasaga.cc/login` dengan field `username`, `password`, `minimal: 0`, `air: 0` pada klien Puffin publik.
- Percobaan login langsung mengembalikan HTTP 401 / Invalid credentials. Penyebab belum dipastikan. Sesi browser yang sudah ada dikenali sebagai akun yang dimaksud; ini bukan bukti percobaan password API berhasil.
- `POST https://api.ninjasaga.cc/session/check` teramati HTTP 200; halaman menampilkan navigasi akun yang sudah login.
- Gameplay memakai AMF RPC pada `POST https://amf.ninjasaga.cc/`. Dua request teramati HTTP 200 dengan MIME `application/x-amf`; isi biner tidak tersedia pada perekam browser ini. Status 200 belum membuktikan login gameplay sukses.
- Klien utama publik: `https://cdn.ninjasaga.cc/cdn/swf/latest/ninja_saga.swf`.
- Library logika publik: `https://cdn.ninjasaga.cc/cdn/swf/latest/swf/library/code_library.swf`.
- Kode diperiksa melalui JPEXS FFDec 26.6.0, tanpa memodifikasi klien atau mengirim reward.

## Method dari kode klien (belum diuji sebagai script)

| Fungsi | Method |
| --- | --- |
| Login tahap awal | SystemService.requireLogin |
| Login gameplay | SystemService.snsLogin |
| Menyimpan hasil mission biasa C/B/A | CharacterService.updateCharacter |
| Menyelesaikan Grade S | SLevelMission.finishMission |
| Menyelesaikan SS training | SSTraining.finishSSMission |
| Event lama yang dirujuk kode | HalloweenEvent2015.finishBattle; Anni7th.finishBattle |

Keberadaan method event dalam kode tidak membuktikan event masih aktif atau dapat diakses akun.

## Alur mission biasa

`Mission.completeMission()` menghitung XP/gold dari data mission, menerapkan aturan bonus/penalty, kemudian memanggil `Character.updateDB(...)`. Method tersebut mengirim `CharacterService.updateCharacter` dengan 20 argumen:

1. Session key gameplay
2. Character ID
3. Level karakter
4. XP yang terkumpul
5. Gold yang terkumpul
6. Item yang digunakan
7. Pet ID
8. Pet level
9. Mission ID
10. Hash array data hasil
11. Sequence request
12. Flag hasil dari caller
13. Hash state mission
14. Versi battle flow log
15. Battle log
16. Battle ID
17. JSON battle flow log
18. Hash battle flow
19. Validasi hasil tambahan dari klien
20. Validasi sesi/state tambahan dari klien

Sumber: `ninjasaga/Mission.as`, fungsi `completeMission`; `ninjasaga/Character.as`, fungsi `updateDB`, pada library yang didekompilasi. Penomoran dan nama deskriptif di atas mengikuti susunan argumen kode, bukan dokumentasi resmi server.

Mission tidak terbukti memiliki satu endpoint start yang generik. Kode awal membentuk state mission dan battle ID di klien. Jangan mengarang endpoint `/mission/start` atau `/mission/finish`.

## Pemeriksaan login langsung

Jalankan `python D:/NH/ninjasaga-api-investigation/check_login.py`. Masukkan username dan password saat diminta; password tidak ditampilkan atau disimpan. Program ini hanya memeriksa login dan bukan auto-mission. Data sesi yang berhasil diterima hanya berada di memori.

Format request dicocokkan juga dengan submit handler `login-form` dan wrapper `api_call` pada JavaScript web utama melalui eksekusi offline memakai nilai fixture. Submit handler memakai format klien Puffin, tetapi wrapper menambahkan `uuid` pada body dan `credentials: include` pada fetch. Script awal belum menyertakan UUID; sekarang sudah menambah UUID v4. Pengujian email login dari pengguna, dengan dan tanpa UUID, tetap HTTP 401. Upaya bootstrap cookie memakai urllib pada homepage menerima HTTP 403 sebelum login; kesetaraan konteks browser/cookie belum terverifikasi. Jangan menafsirkan sesi browser yang sudah login sebagai bukti password tersebut diterima pada login baru. Penyebab HTTP 401 belum dapat dipastikan.

Validasi lokal: `python -m unittest discover -s D:/NH/ninjasaga-api-investigation -p 'test_*.py' -v` (4 pengujian lulus). Mencakup password peka huruf besar, HTTP 401 tidak diulang, status HTTP 200 tanpa success=true ditolak, serta input kosong tidak mengirim request. LSP Python tidak tersedia pada konfigurasi lingkungan saat pengujian.

## Temuan lanjutan: target mission C pertama (2026-12-03)

- Screenshot `desktop-screen.png` memperlihatkan halaman Wishing Tree dalam EXE. Ini mendukung bahwa klien desktop sudah masuk game; tidak membuktikan script `check_login.py` berhasil login secara mandiri.
- `Data.GRADE_C_MISSION_ARR` pada code library dimulai dengan `msn2`, disusul `msn3`, `msn4`, `msn7`. Kandidat mission C pertama adalah `msn2`; urutan menu, nama, syarat level, dan akses karakter aktif belum dikonfirmasi dari data runtime.
- `Mission.start()` mereset battle flow dan memanggil `settime()` untuk mission biasa. `settime()` membentuk `startBattleId` acak dan battle log dari state gameplay, lalu menjalankan event mission. Tidak ditemukan request start generik pada jalur ini.
- `Mission.completeMission()` memanggil `updateDB(xp + xpBonus, baseMissionGold + goldBonus, [], curMissionID, 0, Mission, stateHash)` untuk mission biasa C/B/A.
- `Character.updateDB()` mengirim `CharacterService.updateCharacter` dengan 20 argumen seperti tabel di atas; validasi tambahan bergantung pada state gameplay (`egv`, `cfn`), sesi, hasil mission, dan battle ID.
- Target pengguna: hanya mission C pertama, tepat 3 penyelesaian. Belum ada mission yang dieksekusi melalui script. Runner belum dibuat karena login gameplay mandiri dan pembentukan battle yang valid belum tersedia; loop atas request hasil yang ditebak tidak memverifikasi penyelesaian mission.
- Sumber yang diperiksa masih tersedia di direktori temporer Windows `ns-code/scripts/ninjasaga/`: `data/Data.as` (daftar grade C), `Mission.as` (`start`, `settime`, `completeMission`), `Character.as` (`updateDB`). File temporer dapat dihapus sistem.
- Pengujian ulang: 4 pengujian login lokal lulus. Pengujian ini tidak melakukan login live atau menjalankan mission.

## Temuan sesi desktop dan peralihan ke API (2026-12-03)

- Klien EXE yang sudah login memperlihatkan karakter `SaSule`, level 10, dan Grade C `Escort the Merchant`, level 10, XP 335, gold 150. Detail mission menampilkan `Completed: 0` sebelum dimulai.
- Mission dipilih dan dialog awal Kaiza dilewati. Belum ada kemenangan atau penyelesaian yang terverifikasi. Pengguna kemudian meminta seluruh proses berikutnya melalui API, tanpa aplikasi atau screenshot ke chat.
- `AMFConnector.as` library saat ini men-stub `SystemService.requireLogin`, `SystemService.checkAmf`, `SystemData.get`, dan `ReportService.reportFriendError` secara lokal. Khusus `requireLogin`, callback menerima `{status: 1, result: ""}` tanpa request server. Temuan ini menggantikan asumsi bahwa handshake tersebut harus selalu dikirim.
- `NinjaSaga.requireLoginResponse()` tetap membentuk hash login dari challenge kosong, UID, tipe aplikasi, build, dan `codeLibrary.codec`, lalu memanggil `SystemService.snsLogin` dengan identitas serta data autentikasi dari login web/mobile. Format AMF, hash, dan autentikasi harus diikuti sebelum menjalankan battle API.
- Implementasi API saat ini masih sebatas `check_login.py`; belum ada runner battle atau tiga penyelesaian API yang berhasil. Sesi desktop aktif tidak membuktikan login API mandiri berhasil.

## Batas hasil investigasi browser awal

Emulator pada jendela otomatisasi awalnya putih. Setelah reload dan interaksi bantuan, request AMF mulai terlihat, tetapi screenshot berikutnya timeout. Daftar karakter, level, mission yang terbuka, dan hasil battle belum berhasil diverifikasi. Tidak ada mission yang sengaja dimulai/diselesaikan, dan belum ada script auto-mission yang teruji.

Langkah implementasi berikutnya: selesaikan login API yang dapat direproduksi tanpa browser; decode AMF; baca profil dan data mission; jalankan simulasi battle sesuai aturan klien; validasi satu mission secara end-to-end sebelum menambah pengulangan. Hash/state dan log tidak boleh diganti payload reward karangan.

Tidak ada password, cookie, session key, atau URL berisi token dalam dokumen ini.
