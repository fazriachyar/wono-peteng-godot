# Wono Peteng (v0.77.0)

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
- **Unduh Langsung (GitHub Releases):** Buka halaman **Releases** pada repositori ini lalu unduh **`WonoPeteng.apk`** (`com.fazriachyar.wonopeteng`, versi **0.77.0** / `versionCode 150`).
- **Build Otomatis (GitHub Actions):** Setiap *push* ke branch `main` otomatis menjalankan workflow `.github/workflows/android-apk.yml` untuk *headless import*, validasi GDScript, ekspor APK Godot 4.8, dan publikasi ke **Releases**.

## Menjalankan di PC / Editor
1. Pasang **Godot Engine 4.8 (Standard)**.
2. Clone repositori ini dan buka `project.godot` di Godot Editor (atau jalankan via CLI: `godot --path .`).
3. Tekan **F5** untuk memainkan dari awal, atau gunakan menu *Debug Chapter Skip* di layar utama untuk pengujian per chapter.

## Sorotan Pembaruan v0.13.0
- Ikon aplikasi baru bertema realistis (Radio HT & Senter Tua di meja kayu jati Pos Sektor IV, 432×432 PNG).
- Kalibrasi ulang *look-sway* & sinkronisasi render-frame pada rig tangan agar senter/kapak tetap *steady* saat menoleh atau *swipe* kamera.
- Upgrade aset 3D Blender & tekstur detail pada Stasiun Loko Tua (Chapter 4) dan Kantor Pusat (Chapter 5), penghapusan plang instruksi non-diegetik, serta penambahan mekanik pertarungan Boss Chapter 7 (tebasan kapak + 3D healthbar + regenerasi HP).
