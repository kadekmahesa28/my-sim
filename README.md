<div align="center">

<h1>SimTeori</h1>

<p><b>Simulasi Ujian Teori SIM</b> — latihan offline dengan bank soal, timer, pembahasan, dan riwayat skor.</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.50.1" />
  <img src="https://img.shields.io/badge/Dart-3.14.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.14.0" />
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/State%20Management-Provider-6E56CF?style=for-the-badge" alt="Provider" />
  <img src="https://img.shields.io/badge/Storage-sqflite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="sqflite" />
  <img src="https://img.shields.io/badge/Version-1.0.0%2B1-4F5BD5?style=for-the-badge" alt="Versi 1.0.0+1" />
</p>

<p>
  <a href="https://github.com/kadekmahesa28/my-sim/releases/download/v1.0.0/SimTeori-1.0.0-release.apk">
    <img src="https://img.shields.io/badge/Download%20APK-v1.0.0-4F5BD5?style=for-the-badge&logo=android&logoColor=white" alt="Download APK SimTeori v1.0.0" />
  </a>
  <a href="#video-demo">
    <img src="https://img.shields.io/badge/Video%20Demo-Segera%20Hadir-9E9E9E?style=for-the-badge&logo=youtube&logoColor=white" alt="Video Demo" />
  </a>
</p>

</div>

**SimTeori** adalah aplikasi latihan ujian teori SIM yang bekerja **sepenuhnya offline**. Pengguna dapat mengelola bank soal, menjalankan simulasi 30 soal dengan timer 30 menit, membaca pembahasan tiap soal, dan memantau riwayat skor. Tersedia pula mode latihan per kategori tanpa timer, tema terang/gelap, serta halaman Pengaturan.

## Identitas

| Item | Keterangan |
|---|---|
| **Nama** | Kadek Mahesa Wira Darma |
| **NIM** | 2401020006 |
| **Kelas** | TI PAGI1 |
| **Mata kuliah** | Pemrograman Mobile (IF23P1903) |
| **Dosen** | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| **Platform** | Android (APK/AAB) |
| **Package** | `com.simteori.app` |
| **Versi** | 1.0.0+1 |

## Daftar Isi

- [Fitur](#fitur)
- [Aturan Bisnis](#aturan-bisnis)
- [Teknologi](#teknologi)
- [Menjalankan Aplikasi](#menjalankan-aplikasi)
- [Struktur Folder](#struktur-folder)
- [Data Seed](#data-seed)
- [Screenshot](#screenshot)
- [Video Demo](#video-demo)
- [Tautan](#tautan)
- [Lisensi Aset](#lisensi-aset)

## Fitur

### Wajib

- [x] **Bank soal (CRUD)** — tambah, lihat detail, edit, dan hapus soal, dilengkapi pencarian dan filter kategori.
- [x] **Validasi form soal** — pertanyaan, 4 pilihan, kunci jawaban, kategori, dan pembahasan dengan pesan error yang jelas.
- [x] **Simulasi ujian** — 30 soal acak (10 Rambu, 10 Etika, 10 Prioritas) tanpa duplikat.
- [x] **Timer 30 menit** — berbasis jam dinding, ujian selesai otomatis saat waktu habis.
- [x] **Penilaian** — soal kosong dihitung salah; lulus jika minimal 21 benar (70%).
- [x] **Hasil ujian** — skor, status lulus, rincian benar/salah/kosong, dan capaian per kategori.
- [x] **Pembahasan tiap soal** — dengan filter Semua / Salah / Kosong / Benar.
- [x] **Riwayat skor** — tersimpan permanen di perangkat, lengkap dengan statistik percobaan, skor terbaik, rata-rata, dan jumlah lulus.
- [x] **Empty, loading, dan error state** — ditambah dialog konfirmasi dan SnackBar.
- [x] **State management Provider** dan pemisahan logika dari tampilan.

### Bonus

- [x] **Mode latihan per kategori** — tanpa timer, pembahasan muncul langsung setelah menjawab.
- [x] **Halaman Pengaturan** — tema Sistem/Terang/Gelap, versi aplikasi, ringkasan aturan, info penyimpanan offline, dan hapus semua riwayat.
- [x] **Tema neumorphism** terang & gelap, dengan toggle cepat di Beranda yang tersimpan permanen.
- [x] **Bottom navigation melayang** — Beranda, Bank Soal, Latihan, Riwayat, Pengaturan.
- [x] **Shortcut Tambah Soal** di Beranda untuk membuat soal baru langsung dari halaman utama.

## Aturan Bisnis

Seluruh konstanta aturan berada di [`lib/logic/exam_rules.dart`](lib/logic/exam_rules.dart), sedangkan logikanya berupa Dart murni (tanpa widget) di folder [`lib/logic/`](lib/logic).

| Kode | Aturan |
|---|---|
| **BR-1** | Satu simulasi berisi **30 soal**: tepat 10 soal dari tiap kategori (Rambu, Etika, Prioritas), diambil acak tanpa soal yang sama. |
| **BR-2** | Simulasi **tidak bisa dimulai** jika salah satu kategori kurang dari 10 soal; aplikasi menyebut kategori dan jumlah kekurangannya. |
| **BR-3** | Waktu pengerjaan **30 menit**; saat habis, ujian selesai otomatis dan hasilnya disimpan. |
| **BR-4** | Soal yang tidak dijawab dihitung salah; penyebut skor selalu total soal (30). |
| **BR-5** | Lulus jika `correct >= minCorrectToPass(total)` (perhitungan integer), yaitu minimal **21 dari 30** benar. |
| **BR-6** | Skor = `correct / total × 100`, dibulatkan 2 desimal dengan format Indonesia (koma). |
| **BR-7** | Pengacakan menerima `Random` dari luar; aplikasi memakai `Random()`, unit test memakai seed tetap. |
| **BR-8** | Urutan 30 soal diacak; urutan pilihan A–D tidak diacak. |

### Contoh Uji Wajib

| Contoh uji | Hasil yang diharapkan | Lokasi test |
|---|---|---|
| 21 benar dari 30 soal | Skor 70%, **lulus** | [`score_calculator_test.dart`](test/score_calculator_test.dart) — T1 |
| 20 benar dari 30 soal | Skor 66,67%, **tidak lulus** | [`score_calculator_test.dart`](test/score_calculator_test.dart) — T2 |
| 25 soal dijawab, 19 benar | Skor 63,33%, **tidak lulus** | [`score_calculator_test.dart`](test/score_calculator_test.dart) — T3 |
| Kategori Rambu hanya 8 soal | Simulasi **tidak bisa dimulai** | [`exam_generator_test.dart`](test/exam_generator_test.dart) — T4 |

> [!TIP]
> Saat demo, ubah `durationMinutes` atau `passPercent` di [`exam_rules.dart`](lib/logic/exam_rules.dart) lalu jalankan `flutter test`. Test T1–T2 memakai angka contoh UAS (21 benar → lulus, 20 benar → tidak lulus), jadi sesuaikan ekspektasinya bila `passPercent` diubah.

## Teknologi

| Komponen | Pilihan |
|---|---|
| Framework | Flutter 3.50.1 (stable) · Dart 3.14.0 |
| State management | [`provider`](https://pub.dev/packages/provider) (`ChangeNotifier`) |
| Penyimpanan lokal | [`sqflite`](https://pub.dev/packages/sqflite) (soal, hasil ujian, jawaban) + [`shared_preferences`](https://pub.dev/packages/shared_preferences) (tema) |
| UI | `material_ui`, font Plus Jakarta Sans, tema neumorphism terang & gelap |
| Utilitas | `intl`, `package_info_plus`, `path` |
| Pengujian | `flutter_test`, `sqflite_common_ffi` |

## Menjalankan Aplikasi

**Prasyarat:** Flutter versi stable terbaru dengan Dart 3 (proyek ini menargetkan `sdk: ^3.14.0`) serta perangkat atau emulator Android.

```bash
flutter pub get

flutter run                        # jalankan di perangkat Android
flutter test                       # unit test + widget test
flutter analyze                    # analisis statis (target 0 issue)

flutter build apk --release        # APK siap pasang
flutter build appbundle --release  # AAB untuk Play Store
```

| Build | Lokasi output |
|---|---|
| APK release | `build/app/outputs/flutter-apk/app-release.apk` |
| AAB release | `build/app/outputs/bundle/release/app-release.aab` |

APK siap pasang juga tersedia di [GitHub Releases v1.0.0](https://github.com/kadekmahesa28/my-sim/releases/download/v1.0.0/SimTeori-1.0.0-release.apk) dan salinan lokal `dist/SimTeori-1.0.0-release.apk`.

> [!NOTE]
> **Tentang signing:** build release di repo ini memakai debug key agar APK bisa langsung diuji di HP (bukan untuk diunggah ke Play Store). Untuk signing Play Store, siapkan `android/key.properties` (gitignored) mengikuti panduan di [`docs/PLAYSTORE.md`](docs/PLAYSTORE.md).

## Struktur Folder

```text
lib/
├── main.dart          # entry point: MultiProvider, MaterialApp, tema, lokalisasi
├── app_routes.dart    # named routes + onGenerateRoute
├── models/            # Question, ExamResult, AnswerRecord (fromMap/toMap), argumen rute
├── logic/             # Dart murni: aturan, generator soal, penilaian, timer, validator
├── services/          # DatabaseService (sqflite), repository, seed 38 soal
├── providers/         # state management: question, exam, history, practice, theme, navigation
├── screens/           # 12 layar: beranda, bank soal, form, ujian, hasil, pembahasan, riwayat, dll.
├── widgets/           # state views, floating nav, komponen neumorphism
└── theme/             # palet warna, bayangan, radius, spasi, tipografi, tema
test/                  # unit test logika, database, provider, dan widget test
```

## Data Seed

Saat database pertama kali dibuat, aplikasi mengisi **38 soal orisinal** yang masing-masing memiliki 4 pilihan dan pembahasan.

| Kategori | Jumlah soal |
|---|---|
| Rambu | 12 |
| Etika | 14 |
| Prioritas | 12 |
| **Total** | **38** |

Soal ditulis sendiri berdasarkan aturan umum lalu lintas Indonesia (UU No. 22 Tahun 2009 tentang LLAJ).

## Screenshot

Tampilan aplikasi (1080×1920) dalam mode terang:

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/beranda-light.png" width="220" alt="Beranda" /><br />
      <sub><b>Beranda</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/bank-soal-light.png" width="220" alt="Bank Soal" /><br />
      <sub><b>Bank Soal</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/form-soal-light.png" width="220" alt="Form Soal" /><br />
      <sub><b>Form Soal</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/ujian-light.png" width="220" alt="Ujian" /><br />
      <sub><b>Ujian</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/hasil-light.png" width="220" alt="Hasil Ujian" /><br />
      <sub><b>Hasil Ujian</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/pembahasan-light.png" width="220" alt="Pembahasan" /><br />
      <sub><b>Pembahasan</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/riwayat-light.png" width="220" alt="Riwayat Skor" /><br />
      <sub><b>Riwayat Skor</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/latihan-light.png" width="220" alt="Latihan per Kategori" /><br />
      <sub><b>Latihan per Kategori</b></sub>
    </td>
  </tr>
</table>

<details>
<summary><b>Mode gelap</b> (klik untuk membuka)</summary>
<br />

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/beranda-dark.png" width="200" alt="Beranda mode gelap" /><br />
      <sub><b>Beranda</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/bank-soal-dark.png" width="200" alt="Bank Soal mode gelap" /><br />
      <sub><b>Bank Soal</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/ujian-dark.png" width="200" alt="Ujian mode gelap" /><br />
      <sub><b>Ujian</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/hasil-dark.png" width="200" alt="Hasil Ujian mode gelap" /><br />
      <sub><b>Hasil Ujian</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/pembahasan-dark.png" width="200" alt="Pembahasan mode gelap" /><br />
      <sub><b>Pembahasan</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/riwayat-dark.png" width="200" alt="Riwayat Skor mode gelap" /><br />
      <sub><b>Riwayat Skor</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/latihan-dark.png" width="200" alt="Latihan mode gelap" /><br />
      <sub><b>Latihan per Kategori</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/pengaturan-dark.png" width="200" alt="Pengaturan mode gelap" /><br />
      <sub><b>Pengaturan</b></sub>
    </td>
  </tr>
</table>
</details>

Bottom sheet daftar soal: [mode terang](docs/screenshots/daftar-soal-light.png) · [mode gelap](docs/screenshots/daftar-soal-dark.png). Seluruh screenshot tersedia di [`docs/screenshots/`](docs/screenshots), dan checklist visual lengkap ada di [`DESIGN.md`](DESIGN.md) §13.

## Video Demo

> [!IMPORTANT]
> **Link video demo (3–5 menit): _menyusul_.**
> Bagian ini akan diperbarui setelah video diunggah.

<!-- Ganti baris "Link video demo" di atas dengan tautan video, lalu hapus komentar ini.
     Contoh: https://youtu.be/xxxxxxxxxxx -->

Video demo memperlihatkan alur aplikasi dari awal sampai akhir:

1. **Bank soal** — tambah, lihat, edit, dan hapus soal, termasuk pesan error validasi form.
2. **Aturan kesiapan** — simulasi tidak bisa dimulai saat salah satu kategori kurang dari 10 soal.
3. **Simulasi ujian** — 30 soal acak, timer 30 menit berjalan, dan jawaban dapat diubah lewat daftar soal.
4. **Hasil dan pembahasan** — skor, status lulus, rincian per kategori, serta pembahasan tiap soal.
5. **Riwayat skor** — data tetap tersimpan setelah aplikasi ditutup dan dibuka kembali.
6. **Fitur bonus** — latihan per kategori dan halaman Pengaturan.

## Tautan

- **APK release:** [SimTeori-1.0.0-release.apk](https://github.com/kadekmahesa28/my-sim/releases/download/v1.0.0/SimTeori-1.0.0-release.apk)
- **Repositori:** [github.com/kadekmahesa28/my-sim](https://github.com/kadekmahesa28/my-sim)
- **Video demo:** _menyusul_
- **Kebijakan privasi:** [`docs/privacy-policy.md`](docs/privacy-policy.md)
- **Panduan Play Store:** [`docs/PLAYSTORE.md`](docs/PLAYSTORE.md)
- **Desain & PRD:** [`DESIGN.md`](DESIGN.md) · [`PRD.md`](PRD.md)

## Lisensi Aset

Font **Plus Jakarta Sans** © Tokotype, lisensi SIL Open Font License 1.1 ([`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)).

---

<div align="center">
  <sub>Dibuat oleh <b>Kadek Mahesa Wira Darma</b> (2401020006) · UAS Pemrograman Mobile IF23P1903 · TI PAGI1</sub>
</div>
