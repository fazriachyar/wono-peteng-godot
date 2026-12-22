# Wono Peteng (v1.0.1)

Game **3D Survival Horror** berlatar hutan Indonesia yang dibangun dengan **Godot Engine 4.8 (GL Compatibility / OpenGL ES 3.0)** agar stabil dan ramah suhu di perangkat Android (Adreno, Mali, PowerVR) maupun PC/macOS.

Kamu berperan sebagai **Bima**, petugas Polisi Kehutanan (Polhut) yang ditugaskan menggantikan Pak Darma di **Pos Pengawasan Sektor IV, Wono Peteng**—dan terseret ke dalam misteri perjanjian kuno, kabut gelap, serta sosok Penunggu Hutan.

## Daftar Chapter (7 Chapter Playable)
1. **Chapter 1 — Pos Pengawasan Sektor IV:** Rutinitas jaga hutan, komunikasi Radio HT, perbaikan antena, suplai darurat, dan awal kejanggalan malam hari.
2. **Chapter 2 — Hutan Larangan:** Menembus kabut pekat (Rimba Pembalak, Jurang Akar, Rawa Lembah Kabut) saat sinyal GPS terputus dan ancaman mata merah di kegelapan.
3. **Chapter 3 — Desa Kosong Dukuh Sela:** Menemukan para penyintas (Sari & Jaka), menghadapi Pak Darma, dan menyaksikan runtuhnya Gapura Dukuh Sela.
4. **Chapter 4 — Stasiun Loko Tua:** Sesi pelarian menegangkan dari Penunggu Hutan, bersembunyi bersama penyintas, memeriksa mobil dinas, mengatur tuas wesel rel, dan mendobrak terowongan utara.
5. **Chapter 5 — Pos Induk Kehutanan (Kantor Pusat):** Menjelajahi gedung kantor era 80-an, membuka arsip lama 1966, dan menentukan nasib Pak Hendra.
6. **Chapter 6 — Rawa Paku Bumi:** Menentukan nasib tiga patok segel kuno di tengah rawa berkabut sambil menghindari kejaran Pak Darma.
7. **Chapter 7 — Jantung Wono Peteng:** Pertarungan klimaks melawan **Wujud Asli Penunggu Wono Peteng** dengan mekanik tebasan kapak, *3D healthbar*, regenerasi nyawa boss, serta beberapa jalur *ending*.

## Fitur Utama
- **Cerita Sinematik & Voiceline Bahasa Indonesia:** Cutscene penuh suara Bahasa Indonesia, sistem jurnal/objektif dinamis, dan sistem *save/load* JSON otomatis.
- **Equipment First-Person Realistis:** Senter, Kapak Polhut, Radio HT, dan Handphone (GPS, Pesan, Jurnal) berbasis rig karakter 3D yang *steady* saat menoleh atau *swipe* kamera.
- **Mekanik Survival & Pertarungan Boss:** Manajemen stamina, baterai senter, *foraging* item hutan, *stealth/sneak*, hingga pertarungan kapak + senter melawan Boss Akhir yang bisa memulihkan nyawanya (*recover*).
- **Optimasi Mobile & Anti-Thermal (GLES3):** `MultiMeshInstance3D` per *chunk*, *frustum/distance culling*, preload shader/aset di layar *loading*, dan profil grafis adaptif untuk Android.
- **Kontrol Dual-Mode:** Keyboard & Mouse (*pointer lock*) di PC/macOS serta *Multi-Touch Virtual Joystick*, *Touch Look*, dan tombol aksi kontekstual di Android.

## Unduh & Build APK Android
- **Unduh Langsung (GitHub Releases):** Buka halaman **Releases** pada repositori ini lalu unduh **`WonoPeteng.apk`** (`com.fazriachyar.wonopeteng`, versi **1.0.1** / `versionCode 174`).
- **Build Otomatis (GitHub Actions):** Setiap *push* ke branch `main` otomatis menjalankan workflow `.github/workflows/android-apk.yml` untuk *headless import*, validasi GDScript, ekspor APK Godot 4.8, dan publikasi ke **Releases**.

## Menjalankan di PC / Editor
1. Pasang **Godot Engine 4.8 (Standard)**.
2. Clone repositori ini dan buka `project.godot` di Godot Editor (atau jalankan via CLI: `godot --path .`).
3. Tekan **F5** untuk memainkan dari awal, atau gunakan menu *Debug Chapter Skip* di layar utama untuk pengujian per chapter.

## Sorotan Pembaruan v1.0.0
- **UI/UX Clean Monochrome Glass:** Unifikasi penuh Main Menu bergaya PC, Options Hub 5 tab, HUD gameplay, logbook, dan Peta GPS Taktis tanpa aksen amber.
- **Benchmark 11 Skenario & Monitor Termal Android:** Suite benchmark otomatis mencakup seluruh bab (Bab 1 sampai Bab 7 + Desa Kalirejo & Malam Hujan) lengkap dengan pembacaan suhu perangkat dan persentase baterai real-time di Android.
- **Optimasi 60 FPS Android GLES3:** Cap skala render 1080p HiDPI, AABB culling terpadu di seluruh bab, pemangkasan chunk hutan pada bab berkabut pekat, penghapusan alokasi `StyleBoxFlat` per frame di HUD, serta caching raycast, audio, NPC `AnimationPlayer`, dan sleep `_process` untuk `NpcMarker` tersembunyi.
- **Stabilitas Save/Load & Audit Penuh 1.0.0:** Perbaikan kompatibilitas slot simpanan Bab 2B (`Jembatan Gantung`) serta audit statis menyeluruh pada seluruh skrip game.
