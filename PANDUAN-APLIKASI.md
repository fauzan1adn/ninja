# Ninja Saga Mission Runner v3.3 — aplikasi Windows

## Pemantau redeem terpisah

Persiapan redeem Discord berada di [redeem/README.md](redeem/README.md), terpisah dari aplikasi mission Windows ini. Browser Ubuntu **headless** dan pemantau sudah aktif; login Discord, channel codes dan sesi game terverifikasi pada mode tersebut. Sampel RAM browser sekitar 567 MiB, turun sekitar 21% dari mode desktop. Desktop/VNC hanya diaktifkan saat perlu bantuan login/CAPTCHA. Pemakaian CPU/RAM tetap dibatasi dan tab game tidak dibiarkan memuat saat idle. reCAPTCHA server masih bisa meminta tantangan lanjutan. Timer kesehatan mendeteksi proses mati/macet; laporan layanan aktif/tidak aktif dikirim **setiap hari 00.30 WIB** melalui webhook Discord privat yang sudah dikonfigurasi dan berhasil dites. Login game diverifikasi sebelum klaim, bukan oleh laporan harian; lihat panduan redeem untuk batas pemeriksaan dan pengaturan notifikasi. Jika Ubuntu/internet mati total, perlu pemantau eksternal. Belum ada klaim dari Ubuntu. PC Windows boleh sleep karena proses browser berjalan di server, tetapi klaim otomatis penuh belum terverifikasi. Launcher `02-Start.bat` tetap membuka Mission Runner.

## Cara membuka

**Jika sudah memakai folder `D:/NH/ninjasaga-api-investigation`:** tutup aplikasi lama dan jalankan **02-Start.bat** dari folder yang sama. Tidak perlu ekstrak ZIP ulang. Judul jendela terbaru adalah **Ninja Saga · Mission Runner v3.3**.

Untuk instalasi baru:

1. Ekstrak seluruh ZIP ke satu folder, misalnya Desktop\NinjaSagaMissionRunner. Jangan jalankan BAT dari dalam ZIP.
2. Klik dua kali **01-Install.bat**. Script memeriksa Python 64-bit, Tkinter, pip, serta dependency. Jika Python yang sesuai belum ada, script mengunduh installer resmi Python 3.11.9 dari python.org, memvalidasi tanda tangan Python Software Foundation, lalu memasangnya untuk user Windows saat ini. Dependency dipasang dalam `.runtime` milik aplikasi.
3. Klik dua kali **02-Start.bat**. GUI desktop terbuka tanpa browser. Launcher memanggil setup jika kebutuhan belum tersedia.
4. Masukkan username/email dan password. Password tidak disimpan atau ditampilkan di log; kolomnya dikosongkan setelah dikirim ke proses login. Mission tidak mulai otomatis setelah login.
5. Pilih karakter, kategori (`C`/`B`/`A`/`S`/`Special`/`Daily`/dll. atau event `Christmas`/`Thanksgiving`). Untuk event, pilih **Jenis** (`Battle` atau `Minigame`) lalu target/boss event, kemudian pilih **Loop 3x**, **Loop 10x**, atau **Until Stop**. Pilihan loop saling eksklusif; mengklik pilihan yang sama tetap mempertahankan pilihan tersebut.
6. Klik **Start**. Klik **Stop** untuk meminta berhenti. Tombol/loading tetap pending sampai mission/event aktif dan verifikasi akhirnya selesai. Menutup jendela saat berjalan juga meminta Stop dan menunggu.

Windows 10/11 64-bit dan internet diperlukan. Python tidak harus ada di PATH. Instalasi memakai PowerShell bawaan Windows dan tidak meminta administrator jika folder tujuan dapat ditulis.

## Ujian Chunin dan Jounin

Pilih **Kategori → Chunin** pada karakter **level 20 ke atas dengan rank Genin**, atau **Kategori → Jounin** pada karakter **level 40 ke atas dengan rank Chunin/Tensai Chunin**. Level saja tidak cukup apabila rank sebelumnya belum diperoleh. Ujian ini sekarang mempunyai kategori sendiri, terpisah dari `Lainnya`/`Special`.

| Kategori | Lima tahap |
| --- | --- |
| Chunin | Written Test, Scroll War, Arena, Team Battle, Final |
| Jounin | Hand Seals, Shinobi Tower, The Kekkai, The Elements, The Orochi |

Tahap yang sudah selesai atau belum memenuhi prasyarat ditampilkan abu-abu dengan alasan. Hanya tahap berikutnya sesuai catatan server yang dapat dijalankan. Klik **Start** untuk satu tahap; setelah clear, aplikasi membaca profil penuh dan membuka tahap berikutnya. **Semua pilihan loop berhenti setelah satu tahap ujian** agar ujian yang sudah selesai tidak diulang. Pilih tahap berikutnya lalu Start kembali. Stop menunggu penyimpanan dan pemeriksaan profil selesai.

Tes tertulis, Hand Seals dan Kekkai memakai jalur penyelesaian mission tanpa battle/animasi Flash, sesuai SWF yang tidak mempunyai RPC jawaban tersendiri. Tahap battle menjalankan simulasi lokal terlebih dahulu: Scroll War mencakup dua kelompok penjaga untuk dua scroll, Arena tiga lawan berurutan, Tower tiga ninja dan salinan karakter (HP/CP x5, profil Hokage), The Elements rotasi atribut/damage, serta Orochi dua fase. Fase pertama Orochi berhenti saat HP mencapai 50%; fase kedua cukup mengalahkan Orochi tanpa wajib mengalahkan dua pendampingnya.

Battle memakai karakter solo; aplikasi tidak merekrut atau mengganti tim otomatis. Kekuatan karakter tetap menentukan hasil simulasi. Salinan Tower memakai profil Hokage dari server: jutsu non-elemental atau efek yang belum dimodelkan ditolak dengan alasan sebelum hasil dikirim. Batas pet, bloodline, senjutsu dan gear khusus tetap berlaku untuk tahap battle; tahap tanpa battle tidak memerlukan kesiapan gear.

Final Chunin mengikuti request `CharacterDAO.rankup` setelah preflight menang dan sebelum `CharacterService.updateCharacter`. Aplikasi tidak mengubah rank hanya berdasarkan nilai lokal: catatan clear dan rank hasil akhir harus muncul pada profil server. Hasil yang tidak pasti menghentikan sesi dan tidak dikirim ulang. Final Jounin juga memerlukan rank Jounin/Tensai Jounin terkonfirmasi setelah hasil disimpan.

**Belum ada ujian atau kenaikan rank yang diuji live.** Konfigurasi, simulasi, request dan UI diuji lokal/mock; penerimaan server masih perlu dibuktikan saat penggunaan. Mission Event/Senjutsu/Lainnya yang belum memiliki konfigurasi tetap terkunci; pembaruan ujian ini mencakup sepuluh tahap Chunin/Jounin.

## Mission dan syarat level

Seluruh **81 mission dalam katalog C/B/A/S** sudah memiliki konfigurasi dan jalur eksekusi:

| Grade | Jumlah | Rentang level mission |
| --- | ---: | --- |
| C | 37 | 1–20 |
| B | 20 | 20–39 |
| A | 19 | 42–78 |
| S | 5 | 80–84 |

Setiap mission mengikuti level minimum yang tercantum pada dropdown. Pada level 15, semua mission level 1–15 dapat dipilih; mission di atasnya abu-abu. Saat level bertambah, pilihan diperbarui. Grade C/B/A mengikuti array Mission Room klien; label E lama pada sebagian metadata tidak digunakan.

Runner mengikuti musuh, kelompok battle, tahap/map, koleksi item, boss dan encounter acak milik mission yang dipilih. Beberapa musuh dalam satu encounter diselesaikan dalam satu battle. HP/CP dibawa ke encounter berikutnya dan cooldown battle direset sesuai alur klien.

Grade C/B/A mengirim hasil melalui layanan mission biasa dengan ID, reward, state dan proof mission terpilih. Grade S memakai layanan start/finish tersendiri, nonce dari server dan pembacaan ulang reward/profil; nominal reward S dapat berbeda dari angka katalog. Grade S mengikuti energy serta prasyarat server. Jika server menolak, loop berhenti dengan error server; aplikasi tidak membeli energy otomatis.

## Kesiapan Start dan battle

Karakter GUI didukung pada level **1–100**, tanpa kunci nama/ID SaSule atau batas lama level 20. Perlengkapan dasar dibaca dari data publik, sehingga tidak wajib memakai Sai, back687 atau set7. Bonus damage flat pada back item didukung, dan set perlengkapan gabungan (`relate_set`) tetap diizinkan memakai stat dasarnya. Senjata `wpn1501` (akurasi dan blood feed) serta pet aktif Leiko (`snake_1`, skill 0–2) sudah didukung; pet tidak perlu dilepas. XP pet diperbarui dari reward terkonfirmasi setiap clear, dan profil server dicocokkan saat loop selesai agar cooldown pemilihan karakter tidak memperlambat setiap battle. Efek perlengkapan khusus lain, pet/skill lain, dan bloodline/senjutsu belum dimodelkan; jika ada, alasan spesifik muncul di bawah pemilihan mission.

Katalog Mission Room memuat **232 ID** (`C`, `B`, `A`, `S`, `Special`, `Daily`, `TP`, `Event`, `Senjutsu`, `Lainnya`). Mission yang sudah selesai sekali (`Special`), sudah selesai hari ini (`Daily`), butuh prasyarat quest, butuh Premium, atau belum memiliki konfigurasi battle otomatis dinonaktifkan di dropdown beserta alasannya. Mission `Special`, `Daily`, dan `TP` otomatis berhenti setelah 1 clear.

**v3.4:** ditambahkan 39 konfigurasi battle Special/Daily dan 7 puzzle lokal (Daily `msn224`/`msn225`, TP `msn170`–`msn174`). Seluruh 17 Daily dan 5 TP di katalog kini mempunyai alur runner; level, Premium, penawaran TP dari server, serta batas harian tetap diperiksa. Puzzle tidak membutuhkan simulasi battle atau perlengkapan tempur. Verifikasi Daily/TP mencocokkan jumlah sukses/gagal tanpa menganggap tanggal penyelesaian sebagai penghitung clear. Sebagian Special dengan mekanik khusus belum dimodelkan dan tetap ditandai belum didukung di dropdown. Perubahan ini lolos 106 tes lokal, termasuk GUI, simulasi battle, mock RPC puzzle, batas satu clear, penawaran TP, dan reset Daily; belum diuji lewat clear live.

## Event Christmas & Thanksgiving (Battle & Minigame)

Kategori `Christmas` dan `Thanksgiving` menyediakan dropdown **Jenis** (`Battle` / `Minigame`) dengan kontrol **Start / Stop / Loop** yang sama:

- **Christmas Battle:** Area 1–5 Normal (`x1`) dan Hard (`x2`) untuk `enemy386` (Takeda), `enemy382` (Jin), `enemy383` (Hanzo), `enemy384` (Suzune), `enemy385` (Shin'ichi), serta Boss `enemy387` (Vengeful Fury Jin, butuh `Secret Key`). Area yang belum terbuka atau kekurangan key dinonaktifkan di dropdown.
- **Christmas Minigame:** menjalankan `ChristmasEvent2015.startMiniGame` dan `finishMiniGame` (1 Christmas Stocking / heart event).
- **Thanksgiving Battle:** Boss 1–5 (`enemy477` Giant Rainbow Turkey s.d. `enemy481` Giant Corn Humanoid).
- **Thanksgiving Minigame:** menjalankan `Thanksgiving2015.startMiniGame` dan `finishMiniGame` (1 Bullet / heart event).

Untuk Battle event, runner menjalankan simulasi lokal terhadap model musuh (`120` musuh dalam `combat_data.json`, termasuk 14 efek boss event) sebelum memanggil `startBattle` yang memakai heart, lalu mengirim `ItemDAO.getBossReward` dengan proof `_br` dan `_zrb(z9t, z9f)`. Sisa heart/key ditampilkan di bawah pilihan event, loop berhenti otomatis saat heart habis, dan aplikasi tidak membeli heart atau key secara otomatis. Reward item (jika ada) ditampilkan di kolom misi pada tabel log.

Ada **171 jutsu damage elemental biasa**, termasuk **Fire Whirl / skill75**. Hanya jutsu yang terpasang, chakra cukup dan cooldown siap yang digunakan. Jika tidak ada jutsu yang dapat digunakan, runner memakai senjata. Tidak wajib memasang salah satu dari enam jutsu lama. Jutsu dengan efek tambahan yang belum didukung tidak dipilih.

Start aktif ketika level, sesi, mode loop dan konfigurasi karakter siap. Alasan seperti **Butuh level …**, **Sesi perlu login ulang**, state Grade S belum tersedia, atau efek perlengkapan yang belum didukung ditampilkan secara spesifik. Pilihan dropdown tetap mengikuti level.

Battle dapat kalah jika karakter belum cukup kuat. Kalah dalam simulasi lokal tidak dikirim sebagai kemenangan. Untuk Grade S, pemeriksaan battle lokal dilakukan sebelum request start yang memakai energy. Respons hasil yang tidak pasti tidak dikirim ulang.

**Genin level 20:** mission dapat terus diulang untuk gold dengan **Sisa 0 XP · Menunggu ujian**. XP aktual, termasuk +0 XP atau pemotongan saat transisi 19→20, dicatat dari server. Payload mission biasa tetap menandatangani reward nominal seperti klien resmi. Rank/ujian tidak diubah otomatis.

## Stop dan hasil

Stop menunggu mission aktif serta verifikasi akhir selesai, lalu tidak memulai mission berikutnya. Gangguan pembaruan tampilan meminta Stop dan pemrosesan hasil worker tetap dilanjutkan. Request jaringan memiliki timeout 30 detik per request; countdown pemilihan karakter dari server juga ditunggu.

Untuk C/B/A, profil akhir memeriksa XP, gold dan pertambahan catatan mission yang dipilih. Untuk S, aplikasi memerlukan konfirmasi layanan reward, membaca ulang profil setiap clear dan mencocokkan profil akhir dengan hasil yang terakhir dibaca; catatan mission biasa dapat tetap sama karena S memakai layanan terpisah.

Jika koneksi terputus ketika hasil dikirim, aplikasi berhenti. Masuk ulang untuk membaca kondisi akun sebelum memulai loop baru. Pending Stop berakhir sebagai error jika hasil tidak dapat dipastikan.

## Log per mission

Tabel GUI mencatat setiap clear yang terkonfirmasi selama aplikasi terbuka. Pembuatan file log CSV otomatis di akhir mission dinonaktifkan pada GUI agar proses selesai lebih cepat.

Klik **Buka folder log** untuk membukanya. Kolom mencakup waktu selesai menurut zona waktu komputer, mission, urutan clear, durasi API, reward aktual, level, total XP, `xpRemaining`, dan saldo gold. Durasi mencakup simulasi battle sampai hasil/level terkonfirmasi, di luar login dan animasi game. Gold mission biasa dapat berasal dari cache respons; saldo dilacak dan diverifikasi ulang pada profil akhir. Grade S membaca perubahan saldo langsung dari profil setelah setiap hasil.

## Validasi dan batas pengujian

**92 tes otomatis lulus**, termasuk 12 tes ujian: level/rank/prasyarat 10 tahap, konfigurasi sumber, model musuh asli, routing RPC, rankup setelah preflight, penolakan hasil/rank yang belum terkonfirmasi, jutsu salinan yang belum didukung, batas satu tahap per Start, dan GUI Chunin/Jounin. Combat data sekarang memuat **134 model musuh**. Tidak ada eksekusi ujian atau perubahan rank live dalam pengujian ini.

Pengujian sebelumnya **80 tes** meliputi konfigurasi/level lock seluruh 81 mission dan 232 entri Mission Room, kelompok musuh dan fase, koleksi item, pemilihan boss S, **120 model musuh** dan **171 jutsu**, Fire Whirl dan fallback senjata, cooldown/efek (termasuk 14 efek boss event), proof S dan event (`_br`/`_zrb`) pembanding JavaScript, request start/finish yang tidak diulang setelah hasil tidak pasti, mock RPC Battle & Minigame Christmas/Thanksgiving, serta GUI Tk untuk seluruh grade, event, dan Stop/restart. Sebagian tes sengaja menonaktifkan damage musuh untuk memeriksa seluruh jalur; hasilnya bukan klaim kemenangan dengan perlengkapan pengguna.

Escort pernah diverifikasi live, dan log pengguna memperlihatkan clear `msn44`, `msn60`, serta `msn152`. **Battle dan Minigame event Christmas/Thanksgiving serta Grade B/A/S belum diuji melalui eksekusi live pada akun; pembaruan v3.2 hanya melakukan cek status read-only sebelumnya tanpa battle atau pembelian baru pada akun.** Penerimaan server dan prasyarat akun tetap perlu dibuktikan pada penggunaan nyata.

Paket memakai allowlist **16 file**, tanpa runtime, kredensial, token, log akun atau executable game asli. Isi ZIP dicocokkan dengan sumber folder utama dan import/GUI paket diperiksa. Pengujian aplikasi memakai profil fixture.

Setup sebelumnya diuji pada Windows dengan Python tersedia: membuat runtime baru, memasang requirement dan pemeriksaan ulang tanpa instalasi ulang. Cabang instalasi pada komputer yang benar-benar belum memiliki Python belum diuji end-to-end. Sumber installer resmi dan tanda tangan wajib valid; BAT tetap menampilkan error jika setup gagal.

LSP Python (`ty`/`ruff`) tidak tersedia di lingkungan pengembangan; pasang server tersebut atau perbarui perintahnya di `pi-lsp.json` untuk pemeriksaan LSP. Pengujian unittest dan import runtime tetap dijalankan.

Katalog dan combat data merupakan snapshot source publik dari `data_library_en.swf`, `code_library.swf`, serta mission/enemy SWF. Hash source mission disertakan pada katalog. Perubahan protokol/data game memerlukan pembaruan aplikasi.
