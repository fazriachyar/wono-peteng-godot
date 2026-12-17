# Wono Peteng (Godot 4.3+ Compatibility / GLES3)

Game 3D Survival Horror berlatar hutan Indonesia (**Chapter 1: Pos Sektor IV** & **Chapter 2: Hutan Larangan**) yang ditulis ulang ke **Godot 4.3+ Compatibility Renderer (OpenGL ES 3.0)** agar stabil dan lancar di semua GPU Android (Adreno, Mali, PowerVR) maupun PC.

## Fitur Utama
- **Chapter 1 & Chapter 2 Playable Penuh** dengan alur cerita berurutan, *voice line* Bahasa Indonesia, sistem simpan progres JSON, dan *foraging* item hutan (Berry, Jamur, Herbal, Madu, Air Bambu, Getah Pinus).
- **Hutan Lebat Ramah Mobile:** `MultiMeshInstance3D` per *chunk* `24m x 24m` dengan *frustum culling* & *distance culling*, rumput/pakis poligon solid tanpa *alpha discard* (menjaga *Early-Z* Mali/PowerVR), serta kanopi pohon dengan `ALPHA_SCISSOR_THRESHOLD = 0.5`.
- **Dual-Mode Kontrol:** Keyboard/Mouse (*pointer lock*) di PC dan *Multi-Touch Virtual Joystick + Touch Look* + tombol ikon putih transparan di Android.
- **Auto-Build APK di GitHub Actions:** Workflow `.github/workflows/android-apk.yml` otomatis melakukan *import* aset, validasi GDScript, dan mengekspor `WonoPeteng.apk` (`com.fazriachyar.wonopeteng`).

## Build APK Otomatis (GitHub Actions)
Push proyek ini ke repositori GitHub Anda (branch `main`), lalu buka tab **Actions -> Build Wono Peteng Android APK** untuk mengunduh artifact `WonoPeteng-Android-APK`.
