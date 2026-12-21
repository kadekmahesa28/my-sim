# SimTeori — Simulasi Ujian Teori SIM

<p align="center">
  <a href="https://github.com/kadekmahesa28/my-sim/releases/download/v1.0.0/SimTeori-1.0.0-release.apk">
    <img src="https://img.shields.io/badge/Download%20APK-v1.0.0-4F5BD5?style=for-the-badge&logo=android&logoColor=white" alt="Download APK SimTeori v1.0.0">
  </a>
</p>

Aplikasi latihan ujian teori SIM yang bekerja **offline**. Pengguna dapat mengelola
bank soal, menjalankan simulasi 30 soal dengan timer 30 menit, membaca pembahasan,
dan melihat riwayat skor. Tersedia mode latihan per kategori tanpa timer, bottom
navigation melayang, serta halaman Pengaturan (tema, versi, aturan, hapus riwayat).

| Item | Nilai |
|---|---|
| Nama | `<NAMA MAHASISWA>` |
| NIM | `<NIM>` |
| Kelas | TI PAGI1 |
| Mata kuliah | Pemrograman Mobile (IF23P1903) |
| Dosen | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| Platform | Android (APK/AAB) |
| Package | `com.simteori.app` |
| Versi | 1.0.0+1 |

> Isi placeholder `<NAMA MAHASISWA>`, `<NIM>`, dan `<link video>` sebelum
> dikumpulkan.

## Fitur

**Wajib**
- Bank soal CRUD (tambah, lihat, edit, hapus) dengan pencarian dan filter kategori.
- Shortcut Tambah Soal di Beranda untuk membuat soal baru langsung dari halaman utama.
- Validasi form soal: pertanyaan, 4 pilihan, kunci jawaban, kategori, pembahasan.
- Simulasi ujian: **30 soal** (10 Rambu, 10 Etika, 10 Prioritas), acak, tanpa duplikat.
- Timer **30 menit** berbasis jam dinding, auto-finish saat waktu habis.
- Soal kosong dihitung salah, lulus jika **≥ 21 benar** (integer).
- Hasil ujian: ring skor, status lulus, rincian benar/salah/kosong, per kategori.
- Pembahasan tiap soal dengan filter Semua/Salah/Kosong/Benar.
- Riwayat skor persisten + statistik (percobaan, skor terbaik, rata-rata, lulus).
- Empty/loading/error state, dialog konfirmasi, SnackBar.
- Light & dark mode dengan tema neumorphism.
- Bottom navigation melayang: Beranda, Bank Soal, Latihan (tombol utama menonjol),
  Riwayat, Pengaturan.

**Bonus**
- Latihan per kategori tanpa timer, pembahasan langsung setelah menjawab.
- Halaman Pengaturan: pilihan tema (Sistem/Terang/Gelap), versi aplikasi, aturan
  simulasi, info penyimpanan offline, dan hapus semua riwayat skor.
- Toggle tema cepat di Beranda dan tema tersimpan permanen.

## Aturan Bisnis

Semua angka berada di **`lib/logic/exam_rules.dart`**:

| ID | Aturan |
|---|---|
| BR-1 | Satu simulasi berisi 30 soal: tepat 10 soal per kategori, acak, unik berdasarkan id. |
| BR-2 | Simulasi tidak bisa dimulai jika salah satu kategori < 10 soal; aplikasi menyebut kategori dan kekurangannya. |
| BR-3 | Waktu 30 menit; saat habis ujian selesai otomatis dan hasil disimpan. |
| BR-4 | Soal tidak dijawab dihitung salah; penyebut skor selalu 30. |
| BR-5 | Lulus jika `correct >= minCorrectToPass(total)` (integer), yaitu ≥ 21 dari 30. |
| BR-6 | Skor = `correct / total × 100`, dibulatkan 2 desimal, format Indonesia (koma). |
| BR-7 | Pengacakan menerima `Random` dari luar; aplikasi memakai `Random()`, test memakai seed. |
| BR-8 | Urutan 30 soal diacak; urutan pilihan A–D tidak diacak. |

Saat demo, ubah `durationMinutes` atau `passPercent` di `exam_rules.dart`, lalu
jalankan `flutter test`. Test T1–T3 memakai angka literal sehingga sengaja gagal
bila aturan lulus diubah; test generator/timer memakai `ExamRules.*` agar tetap
lulus.

## Menjalankan

```bash
flutter pub get
flutter run                     # perangkat Android terhubung
flutter test                    # unit + widget test
flutter analyze                 # target: 0 issue
flutter build apk --release     # APK untuk dibagikan/diuji
flutter build appbundle --release  # AAB untuk Play Store (setelah keystore disiapkan)
```

Output APK: `build/app/outputs/flutter-apk/app-release.apk`
APK uji siap pasang: [GitHub Releases v1.0.0](https://github.com/kadekmahesa28/my-sim/releases/download/v1.0.0/SimTeori-1.0.0-release.apk)
(salinan lokal: `dist/SimTeori-1.0.0-release.apk`; debug-signed, untuk pengujian
di HP — bukan untuk diunggah ke Play Store).
Output AAB: `build/app/outputs/bundle/release/app-release.aab`

Signing Play Store dibaca dari `android/key.properties` (gitignored). Tanpa file
itu, build release memakai debug key agar tetap bisa diuji di HP. Ikuti
`docs/PLAYSTORE.md` untuk membuat upload keystore dan mempublikasikan.

## Struktur Folder

```
lib/
├── main.dart                 # MultiProvider + MaterialApp + tema + lokalisasi
├── app_routes.dart           # named routes + onGenerateRoute
├── models/                   # Question, ExamResult, AnswerRecord, argumen rute
├── logic/                    # Dart murni: aturan, generator, skor, timer, validator
├── services/                 # sqflite, repository, seed 38 soal
├── providers/                # question, exam, history, practice, theme, navigation
├── screens/                  # main shell + S1–S10 + Pengaturan
├── widgets/                  # state views, kategori, floating nav, komponen neu
└── theme/                    # palet, bayangan, radius, spasi, teks, tema
test/                         # test logic/model + provider + smoke test layar
```

## Data Seed

Saat database pertama kali dibuat, aplikasi mengisi **38 soal orisinal**:
12 Rambu, 14 Etika, 12 Prioritas, masing-masing dengan 4 pilihan dan pembahasan.
Soal ditulis sendiri berdasarkan aturan umum lalu lintas Indonesia
(UU No. 22 Tahun 2009 tentang LLAJ).

## Screenshot

Semua screenshot diambil dari UI aplikasi (1080×1920), light & dark.

| Beranda | Bank Soal |
|---|---|
| ![Beranda](docs/screenshots/beranda-light.png) | ![Bank Soal](docs/screenshots/bank-soal-light.png) |
| **Ujian** | **Hasil** |
| ![Ujian](docs/screenshots/ujian-light.png) | ![Hasil](docs/screenshots/hasil-light.png) |
| **Pembahasan** | **Riwayat** |
| ![Pembahasan](docs/screenshots/pembahasan-light.png) | ![Riwayat](docs/screenshots/riwayat-light.png) |
| **Form Soal** | **Latihan per Kategori** |
| ![Form Soal](docs/screenshots/form-soal-light.png) | ![Latihan](docs/screenshots/latihan-light.png) |
| **Pengaturan** | **Beranda (mode gelap)** |
| ![Pengaturan](docs/screenshots/pengaturan-light.png) | ![Beranda gelap](docs/screenshots/beranda-dark.png) |

Bottom sheet daftar soal: [light](docs/screenshots/daftar-soal-light.png) ·
[dark](docs/screenshots/daftar-soal-dark.png). Semua versi gelap tersedia di
`docs/screenshots/*-dark.png`. Checklist visual lengkap ada di `DESIGN.md` §13.

## Tautan

- APK release: [SimTeori-1.0.0-release.apk](https://github.com/kadekmahesa28/my-sim/releases/download/v1.0.0/SimTeori-1.0.0-release.apk)
- Repositori: [github.com/kadekmahesa28/my-sim](https://github.com/kadekmahesa28/my-sim)
- Video demo: `<link video>`
- Kebijakan privasi: `docs/privacy-policy.md`
- Panduan Play Store: `docs/PLAYSTORE.md`

## Lisensi Aset

Font **Plus Jakarta Sans** © Tokotype, lisensi SIL Open Font License 1.1
(`assets/fonts/OFL.txt`).
