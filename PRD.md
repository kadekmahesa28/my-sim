# PRD — Simulasi Ujian Teori SIM (Flutter)

> Dokumen ini adalah konteks lengkap untuk agent/developer yang akan membangun aplikasi.
> Ikuti dokumen ini secara harfiah. Jika ada yang tidak tercakup, pilih solusi paling sederhana yang tetap memenuhi syarat teknis UAS.

---

## 0. Identitas Proyek

| Item | Nilai |
|---|---|
| Mata kuliah | Pemrograman Mobile (IF23P1903) — Kelas TI PAGI1 |
| Dosen | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| Nama aplikasi | **SimTeori** — Simulasi Ujian Teori SIM |
| Package name | `com.<namamahasiswa>.simteori` (ganti sesuai nama) |
| Platform target | Android (APK release) |
| Bahasa UI | Bahasa Indonesia |
| Flutter / Dart | Flutter stable terbaru (per Desember 2026: **3.50**, Dart **3.14**). Jalankan `flutter --version` dan pakai yang terpasang selama masih channel stable & Dart 3. |
| Pengerjaan | Individu |

Placeholder yang WAJIB diisi mahasiswa sebelum dikumpulkan: `NAMA`, `NIM`, link repo, screenshot.

---

## 1. Ringkasan Produk

Aplikasi latihan ujian teori SIM yang bekerja **offline**. Pengguna bisa mengelola bank soal (CRUD), menjalankan simulasi ujian 30 soal acak dengan timer 30 menit, melihat skor + status lulus, membaca pembahasan tiap soal, dan melihat riwayat skor. Bonus: mode latihan per kategori tanpa timer.

Kategori soal ada tiga: **Rambu**, **Etika**, **Prioritas**.

Catatan domain (untuk konten soal): ujian teori SIM resmi dari Korlantas memakai format Persepsi Bahaya / Wawasan / Pengetahuan. Aplikasi ini **tidak** meniru format resmi itu; ia mengikuti kategori yang ditetapkan dosen (rambu, etika, prioritas). Konten soal seed harus **ditulis sendiri** (bukan disalin dari buku/website), berdasar aturan umum lalu lintas Indonesia (UU No. 22 Tahun 2009 tentang LLAJ dan rambu standar).

---

## 2. Aturan Bisnis (SUMBER KEBENARAN)

Semua angka di bawah HARUS didefinisikan di SATU file: `lib/logic/exam_rules.dart`, supaya saat demo dosen meminta "ganti batas waktu / jumlah soal / nilai lulus", cukup ubah satu konstanta lalu jalankan `flutter test`.

```dart
// lib/logic/exam_rules.dart
class ExamRules {
  ExamRules._();
  static const int questionsPerCategory = 10;     // 10 soal per kategori
  static const int durationMinutes = 30;          // waktu ujian
  static const int passPercent = 70;              // batas lulus dalam persen

  static int get totalQuestions => questionsPerCategory * QuestionCategory.values.length; // 30
  static Duration get duration => const Duration(minutes: durationMinutes);

  /// Jumlah benar minimal untuk lulus. Integer math, tanpa floating point.
  /// ceil(total * passPercent / 100) → 30 * 70 / 100 = 21
  static int minCorrectToPass(int total) => (total * passPercent + 99) ~/ 100;
}
```

| ID | Aturan |
|---|---|
| BR-1 | Satu simulasi berisi **30 soal**: tepat **10 soal dari tiap kategori**, dipilih acak, **tanpa soal duplikat** (unik berdasarkan `id`). |
| BR-2 | Simulasi **tidak bisa dimulai** jika jumlah soal di salah satu kategori < 10. Aplikasi harus menyebutkan kategori mana yang kurang dan kurang berapa. |
| BR-3 | Waktu ujian **30 menit**. Jika waktu habis, ujian **selesai otomatis** dan hasil disimpan. |
| BR-4 | Soal yang **tidak dijawab dihitung salah**. Penyebut skor selalu total soal (30), bukan jumlah soal yang dijawab. |
| BR-5 | **Lulus jika benar ≥ 21** (70%). Penentuan lulus memakai perbandingan **integer** jumlah benar (`correct >= minCorrectToPass(total)`), BUKAN membandingkan persen float. |
| BR-6 | Skor persen = `correct / total × 100`, dibulatkan 2 desimal. Ditampilkan dengan format Indonesia (koma desimal), mis. `66,67%`. |
| BR-7 | Pengacakan menerima `Random` dari luar (dependency injection). Di aplikasi: `Random()`. Di unit test: `Random(42)` (seed tetap) → hasil deterministik. |
| BR-8 | Urutan 30 soal hasil gabungan juga diacak (bukan 10 rambu dulu, lalu 10 etika, dst.). Urutan pilihan jawaban (A–D) **tidak** diacak. |

### Contoh uji wajib (harus ada persis di unit test)

| # | Input | Output yang diharapkan |
|---|---|---|
| T1 | 30 soal, benar 21 | skor `70.00`, **lulus** |
| T2 | 30 soal, benar 20 | skor `66.67`, **tidak lulus** |
| T3 | 30 soal, hanya 25 dijawab, 19 benar | skor `63.33`, **tidak lulus** (5 kosong dihitung salah) |
| T4 | Bank soal: rambu 8, etika 10, prioritas 10 | simulasi **tidak bisa dimulai**, kategori rambu kurang 2 |

---

## 3. Arsitektur & Teknologi

| Kebutuhan | Pilihan | Alasan |
|---|---|---|
| State management | **Provider** (`ChangeNotifier`) | Paling sederhana untuk dijelaskan saat tanya jawab |
| Penyimpanan | **sqflite** + `path` | Data relasional (soal, hasil, jawaban), tetap ada setelah app ditutup |
| Navigasi | `Navigator` + named routes (`onGenerateRoute`) | Tanpa dependency tambahan, mudah dijelaskan |
| Format angka/tanggal | `intl` | Format `66,67%` dan tanggal `11 Des 2026, 13:05` |
| Test | `flutter_test` (bawaan) | Unit test logika murni Dart |

Tambahkan dependency dengan `flutter pub add provider sqflite path intl` (jangan menulis versi dari ingatan; biarkan pub memilih versi terbaru yang kompatibel).

### Prinsip arsitektur
1. **`lib/logic/` adalah Dart murni** — tidak boleh `import 'package:flutter/...'` dan tidak boleh menyentuh sqflite. Semua aturan bisnis ada di sini dan diuji unit test.
2. **`lib/services/`** hanya urusan database/repository (I/O).
3. **`lib/providers/`** menghubungkan services + logic ke UI.
4. **`lib/screens/`** hanya UI dan memanggil provider. Tidak ada perhitungan skor/pengacakan di widget.
5. **`lib/widgets/`** komponen UI reusable.

### Struktur folder

```
lib/
├── main.dart                     # MultiProvider + MaterialApp + routes
├── app_routes.dart               # konstanta nama route + onGenerateRoute
├── models/
│   ├── question.dart             # Question + QuestionCategory (enum)
│   ├── exam_result.dart          # ExamResult (ringkasan 1 sesi)
│   └── answer_record.dart        # AnswerRecord (snapshot soal + jawaban user)
├── logic/
│   ├── exam_rules.dart           # SEMUA konstanta aturan bisnis
│   ├── exam_generator.dart       # cek kesiapan + pilih 30 soal acak
│   ├── score_calculator.dart     # hitung benar/salah/kosong, skor, lulus
│   ├── exam_timer_logic.dart     # sisa waktu & status habis (berbasis jam, bukan counter)
│   ├── question_validator.dart   # validasi form soal (dipakai TextFormField.validator)
│   └── formatters.dart           # format persen & durasi (mm:ss)
├── services/
│   ├── database_service.dart     # open db, onCreate, migrasi, seed awal
│   ├── question_repository.dart  # CRUD soal
│   ├── result_repository.dart    # simpan/baca/hapus riwayat + jawaban
│   └── seed_questions.dart       # data soal awal (≥12 per kategori)
├── providers/
│   ├── question_provider.dart    # list soal, filter, CRUD, status loading/error
│   ├── exam_provider.dart        # sesi ujian aktif + Timer.periodic
│   ├── history_provider.dart     # riwayat skor
│   └── practice_provider.dart    # (bonus) mode latihan
├── screens/
│   ├── home_screen.dart
│   ├── question_bank_screen.dart
│   ├── question_detail_screen.dart
│   ├── question_form_screen.dart
│   ├── exam_intro_screen.dart
│   ├── exam_screen.dart
│   ├── result_screen.dart
│   ├── review_screen.dart
│   ├── history_screen.dart
│   └── practice_screen.dart      # bonus
└── widgets/
    ├── state_views.dart          # LoadingView, EmptyView, ErrorView (dengan tombol Coba lagi)
    ├── category_chip.dart
    ├── question_card.dart
    ├── option_tile.dart
    ├── timer_badge.dart
    ├── question_navigator_grid.dart
    ├── score_summary_card.dart
    └── confirm_dialog.dart
test/
├── score_calculator_test.dart
├── exam_generator_test.dart
├── exam_timer_logic_test.dart
├── question_validator_test.dart
├── models_test.dart
└── helpers/fake_questions.dart   # builder bank soal palsu untuk test
```

---

## 4. Model Data

Semua model punya `toMap()`, `factory fromMap(Map<String, Object?>)`, dan `copyWith()`. Enum disimpan sebagai `String` (`category.name`).

### 4.1 `QuestionCategory`
```dart
enum QuestionCategory {
  rambu('Rambu'),
  etika('Etika'),
  prioritas('Prioritas');
  const QuestionCategory(this.label);
  final String label;
  static QuestionCategory fromName(String name) =>
      QuestionCategory.values.firstWhere((c) => c.name == name);
}
```

### 4.2 `Question`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | `int?` | null sebelum disimpan |
| `text` | `String` | pertanyaan |
| `options` | `List<String>` | **tepat 4** pilihan (A–D) |
| `correctIndex` | `int` | 0..3 |
| `category` | `QuestionCategory` | |
| `explanation` | `String` | pembahasan (dipakai di layar pembahasan) |
| `createdAt` / `updatedAt` | `DateTime` | disimpan sebagai ISO-8601 string |

`toMap` menyimpan pilihan sebagai kolom `option_a`..`option_d` (lebih mudah dibaca di DB dan dijelaskan saat demo).

### 4.3 `ExamResult`
| Field | Tipe | Keterangan |
|---|---|---|
| `id` | `int?` | |
| `mode` | `String` | `'simulasi'` (atau `'latihan'` jika bonus disimpan; default tidak disimpan) |
| `startedAt`, `finishedAt` | `DateTime` | |
| `durationSeconds` | `int` | waktu terpakai |
| `totalQuestions` | `int` | 30 |
| `answeredCount` | `int` | |
| `correctCount` | `int` | |
| `scorePercent` | `double` | 2 desimal |
| `passed` | `bool` | disimpan `INTEGER 0/1` |
| `timedOut` | `bool` | true jika selesai karena waktu habis |

### 4.4 `AnswerRecord` (snapshot)
Menyimpan **salinan** soal saat ujian, supaya pembahasan di riwayat tetap benar walaupun soal asli nanti diedit/dihapus.

| Field | Tipe |
|---|---|
| `id` | `int?` |
| `resultId` | `int` |
| `orderNo` | `int` (1..30) |
| `questionId` | `int?` (boleh null jika soal sudah dihapus) |
| `questionText`, `options`, `correctIndex`, `category`, `explanation` | snapshot |
| `selectedIndex` | `int?` (null = tidak dijawab) |
| getter `isCorrect` | `selectedIndex == correctIndex` |

### 4.5 Skema SQLite (versi 1)
```sql
CREATE TABLE questions(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  text TEXT NOT NULL,
  option_a TEXT NOT NULL, option_b TEXT NOT NULL,
  option_c TEXT NOT NULL, option_d TEXT NOT NULL,
  correct_index INTEGER NOT NULL CHECK(correct_index BETWEEN 0 AND 3),
  category TEXT NOT NULL,
  explanation TEXT NOT NULL,
  created_at TEXT NOT NULL, updated_at TEXT NOT NULL
);
CREATE TABLE exam_results(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mode TEXT NOT NULL,
  started_at TEXT NOT NULL, finished_at TEXT NOT NULL,
  duration_seconds INTEGER NOT NULL,
  total_questions INTEGER NOT NULL,
  answered_count INTEGER NOT NULL,
  correct_count INTEGER NOT NULL,
  score_percent REAL NOT NULL,
  passed INTEGER NOT NULL,
  timed_out INTEGER NOT NULL
);
CREATE TABLE exam_answers(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  result_id INTEGER NOT NULL REFERENCES exam_results(id) ON DELETE CASCADE,
  order_no INTEGER NOT NULL,
  question_id INTEGER,
  question_text TEXT NOT NULL,
  options_json TEXT NOT NULL,
  correct_index INTEGER NOT NULL,
  category TEXT NOT NULL,
  explanation TEXT NOT NULL,
  selected_index INTEGER
);
```
- Aktifkan foreign key: `onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON')`.
- Simpan hasil + 30 jawaban dalam **satu `transaction`**.
- `onCreate` memasukkan data seed (lihat §8).

---

## 5. Logika Bisnis (lib/logic) — Spesifikasi Fungsi

### 5.1 `exam_generator.dart`
```dart
class ReadinessResult {
  final Map<QuestionCategory, int> counts;      // jumlah soal per kategori
  final Map<QuestionCategory, int> shortages;   // kategori yang kurang → kurang berapa
  bool get canStart => shortages.isEmpty;
}

class InsufficientQuestionsException implements Exception {
  final Map<QuestionCategory, int> shortages;
  // toString(): "Soal kategori Rambu kurang 2 (ada 8, butuh 10)."
}

class ExamGenerator {
  static ReadinessResult checkReadiness(List<Question> bank);
  /// Melempar InsufficientQuestionsException jika !canStart.
  /// Langkah: dedupe by id → per kategori: copy list, shuffle(random), take(10)
  /// → gabung 30 → shuffle(random) lagi → return.
  static List<Question> generate(List<Question> bank, {Random? random});
}
```
Hitungan kesiapan memakai soal **unik berdasarkan id** (soal duplikat tidak menambah hitungan).

### 5.2 `score_calculator.dart`
```dart
class ScoreSummary {
  final int total, answered, correct;
  int get wrong => answered - correct;          // dijawab tapi salah
  int get unanswered => total - answered;
  int get incorrectTotal => total - correct;    // salah + kosong
  final double scorePercent;                    // 2 desimal
  final bool passed;
}

class ScoreCalculator {
  /// answers: key = index soal (0..n-1), value = index pilihan; soal tanpa key = tidak dijawab.
  static ScoreSummary evaluate(List<Question> questions, Map<int, int> answers);
  /// Dipakai test T1/T2 secara langsung.
  static ScoreSummary fromCounts({required int total, required int answered, required int correct});
  static double percent(int correct, int total) => (correct * 10000 / total).round() / 100;
  static bool isPassed(int correct, int total) => correct >= ExamRules.minCorrectToPass(total);
}
```
Validasi: `total > 0`, `0 ≤ correct ≤ answered ≤ total`, kalau tidak → `ArgumentError`.

### 5.3 `exam_timer_logic.dart`
Timer dihitung dari **jam (DateTime)**, bukan dari mengurangi counter tiap detik, supaya tetap akurat jika app di-background atau frame tersendat.
```dart
class ExamTimerLogic {
  final DateTime startedAt;
  final Duration duration;
  DateTime get endsAt => startedAt.add(duration);
  Duration remaining(DateTime now);   // tidak pernah negatif (clamp ke Duration.zero)
  bool isExpired(DateTime now);       // now >= endsAt
  Duration elapsed(DateTime now);     // clamp ke duration
}
```

### 5.4 `question_validator.dart`
Fungsi yang mengembalikan `String?` (null = valid), langsung dipakai `TextFormField.validator`:
| Fungsi | Aturan & pesan error |
|---|---|
| `validateQuestionText(v)` | kosong → "Pertanyaan wajib diisi"; < 10 karakter (setelah trim) → "Pertanyaan minimal 10 karakter" |
| `validateOption(v, label)` | kosong → "Pilihan {label} wajib diisi" |
| `validateOptionsUnique(List<String>)` | ada yang sama (case-insensitive, trim) → "Pilihan jawaban tidak boleh sama" |
| `validateCorrectIndex(int?)` | null → "Pilih kunci jawaban" |
| `validateCategory(QuestionCategory?)` | null → "Pilih kategori" |
| `validateExplanation(v)` | kosong → "Pembahasan wajib diisi" |

### 5.5 `formatters.dart`
- `formatPercent(double)` → `"66,67%"` (pakai `NumberFormat('#,##0.00', 'id_ID')` atau manual replace titik→koma; harus deterministik di test; panggil `initializeDateFormatting('id_ID')` di `main` bila pakai `DateFormat` id).
- `formatMmSs(Duration)` → `"29:59"`.

---

## 6. State Management (Provider)

Semua provider punya status `enum LoadState { idle, loading, loaded, error }` + `String? errorMessage`.

### `QuestionProvider`
- `List<Question> questions`, `QuestionCategory? filter`, `String query`.
- `load()`, `add(Question)`, `update(Question)`, `delete(int id)`.
- getter `filtered`, getter `readiness` (memanggil `ExamGenerator.checkReadiness`).

### `ExamProvider` (sesi ujian)
- State: `List<Question> questions`, `Map<int,int> answers`, `int currentIndex`, `ExamTimerLogic? timer`, `Duration remaining`, `bool isFinished`, `ExamResult? lastResult`, `List<AnswerRecord> lastAnswers`.
- `start(List<Question> bank, {Random? random})` → panggil `ExamGenerator.generate`, set `startedAt = DateTime.now()`, jalankan `Timer.periodic(1 detik)` yang memperbarui `remaining`; jika `isExpired` → `finish(timedOut: true)`.
- `selectAnswer(int optionIndex)`, `goTo(int index)`, `next()`, `prev()`, `clearAnswer()`.
- `finish({bool timedOut = false})`: **idempotent** — guard `if (isFinished) return;` (cegah double submit saat timer habis bersamaan dengan tombol Selesai). Batalkan timer, hitung `ScoreCalculator.evaluate`, simpan ke `ResultRepository` dalam transaksi, isi `lastResult`.
- Inject `DateTime Function() clock` (default `DateTime.now`) agar mudah diuji.
- `dispose()` membatalkan `Timer`.

### `HistoryProvider`
- `load()`, `delete(int id)`, `clearAll()`, `loadAnswers(int resultId)`.
- getter statistik: jumlah percobaan, skor terbaik, rata-rata, jumlah lulus.

### `PracticeProvider` (bonus)
- `start(QuestionCategory)` → semua soal kategori itu diacak, tanpa timer; jawab → langsung tampil benar/salah + pembahasan; skor akhir sesi ditampilkan (tidak wajib disimpan).

---

## 7. Daftar Layar (9 layar wajib + 1 bonus)

Navigasi utama: `HomeScreen` sebagai hub. Route names didefinisikan di `app_routes.dart`.

```
Home ──► Bank Soal ──► Detail Soal ──► Form Soal (edit)
  │          └────────► Form Soal (tambah)
  ├──► Persiapan Ujian ──► Ujian ──► Hasil ──► Pembahasan
  ├──► Riwayat ──► Hasil (mode riwayat) ──► Pembahasan
  └──► Latihan per Kategori (bonus)
```

### S1. Beranda (`/`) — `HomeScreen`
- Header nama app + ringkasan aturan ("30 soal · 30 menit · lulus ≥ 21 benar").
- 3 kartu kategori: jumlah soal + indikator ✓ siap (≥10) atau ⚠ kurang N.
- Kartu "Skor terakhir" (dari riwayat) + status lulus. Jika belum ada → teks kosong yang ramah.
- Tombol: **Mulai Simulasi** (→ S5), **Bank Soal** (→ S2), **Riwayat** (→ S9), **Latihan per Kategori** (→ S10, bonus).
- State: loading (shimmer/progress) saat DB dibuka, error view jika DB gagal.

### S2. Bank Soal (`/questions`) — `QuestionBankScreen`
- `ChoiceChip` filter: Semua / Rambu / Etika / Prioritas, dengan jumlah per kategori.
- Search bar (cari teks pertanyaan).
- `ListView` kartu soal (potongan teks 2 baris + chip kategori). Tap → S3.
- Swipe/long-press hapus dengan **dialog konfirmasi** + SnackBar "Soal dihapus".
- FAB "+" → S4 (mode tambah).
- **Empty state**: "Belum ada soal di kategori ini" + tombol Tambah Soal. Loading & error state.

### S3. Detail Soal (`/questions/detail`) — `QuestionDetailScreen`
- Teks soal, 4 pilihan dengan kunci jawaban disorot hijau, kategori, pembahasan, tanggal dibuat/diubah.
- AppBar actions: Edit (→ S4 mode edit), Hapus (konfirmasi → kembali ke S2).

### S4. Form Soal (`/questions/form`) — `QuestionFormScreen` (tambah & edit)
- `Form` + `GlobalKey<FormState>`; field: pertanyaan (multiline), pilihan A–D, kunci jawaban (`RadioListTile`/`SegmentedButton` A–D), kategori (`DropdownButtonFormField`), pembahasan (multiline).
- Semua validator dari `question_validator.dart`; pesan error tampil di bawah field. `autovalidateMode: onUserInteraction` setelah submit pertama.
- Tombol Simpan: disable + spinner saat menyimpan; sukses → pop + SnackBar; gagal → SnackBar error.
- Jika ada perubahan belum disimpan dan user menekan back → dialog "Buang perubahan?" (`PopScope`).

### S5. Persiapan Ujian (`/exam/intro`) — `ExamIntroScreen`
- Daftar aturan ujian (diambil dari `ExamRules`, bukan teks hard-code, supaya ikut berubah saat demo).
- Tabel kesiapan per kategori (ada / butuh).
- Jika **tidak siap**: tombol Mulai disabled + kartu peringatan merah: "Simulasi tidak bisa dimulai. Soal kategori Rambu kurang 2 (ada 8, butuh 10)." + tombol "Tambah soal" (→ S4 dengan kategori terpilih).
- Jika siap: tombol **Mulai Ujian** → `ExamProvider.start` → `pushReplacement` ke S6.

### S6. Ujian (`/exam`) — `ExamScreen`
- AppBar: "Soal 7/30" + `TimerBadge` (mm:ss; berubah merah saat < 5 menit).
- Chip kategori + teks soal + 4 `OptionTile` (pilihan terpilih disorot; bisa ganti jawaban).
- Tombol Sebelumnya / Berikutnya; tombol **Daftar Soal** membuka bottom sheet `QuestionNavigatorGrid` (30 kotak: terjawab = terisi, belum = kosong, aktif = outline).
- Tombol **Selesai**: dialog konfirmasi yang menyebut jumlah belum dijawab ("Masih ada 5 soal belum dijawab dan akan dihitung salah. Selesaikan?").
- Waktu habis → `finish(timedOut: true)` otomatis → dialog info "Waktu habis" → ke S7.
- Back/keluar → `PopScope` dialog "Keluar dari ujian? Jawaban tidak disimpan." (ujian dibatalkan, tidak masuk riwayat).
- Tidak menampilkan kunci jawaban selama ujian.

### S7. Hasil (`/exam/result`) — `ResultScreen`
- Badge besar **LULUS** (hijau) / **TIDAK LULUS** (merah), skor `70,00%`, "21 dari 30 benar".
- Rincian: benar, salah, tidak dijawab, waktu terpakai, label "Selesai otomatis (waktu habis)" jika `timedOut`.
- Rincian per kategori (benar x/10) — dihitung di logic, bukan di widget.
- Tombol: **Lihat Pembahasan** (→ S8), **Ulangi Simulasi** (→ S5), **Ke Beranda** (`popUntil` root).
- Bisa dibuka dari S9 dengan `resultId` (mode riwayat).

### S8. Pembahasan (`/exam/review`) — `ReviewScreen`
- Filter chip: Semua / Salah / Tidak dijawab / Benar.
- List kartu per soal: nomor, kategori, teks soal, 4 pilihan dengan penanda: kunci (hijau ✓), jawaban user salah (merah ✗), "Tidak dijawab" (abu-abu), lalu teks pembahasan.
- Sumber data: `AnswerRecord` snapshot dari DB.
- Empty state untuk filter tanpa hasil ("Tidak ada soal yang salah. Mantap!").

### S9. Riwayat (`/history`) — `HistoryScreen`
- Ringkasan atas: jumlah percobaan, skor terbaik, rata-rata, jumlah lulus.
- List terbaru di atas: tanggal-jam, skor, badge lulus/tidak, ikon jam jika timed out. Tap → S7 (mode riwayat).
- Hapus satu (swipe + konfirmasi) dan "Hapus semua" (menu AppBar + konfirmasi).
- Empty: "Belum ada riwayat. Coba simulasi pertamamu!" + tombol Mulai.

### S10. Latihan per Kategori (`/practice`) — `PracticeScreen` **[BONUS]**
- Langkah 1: pilih kategori (3 kartu; kategori tanpa soal disabled).
- Langkah 2: soal satu per satu **tanpa timer**; setelah memilih jawaban langsung tampil benar/salah + pembahasan; tombol Lanjut.
- Akhir: ringkasan skor latihan + tombol ulang / beranda.

### Pemetaan ke syarat UAS
| Syarat | Dipenuhi oleh |
|---|---|
| ≥4 layar + navigasi | 9 layar wajib (S1–S9) + bonus S10 |
| Model + fromMap/toMap | `Question`, `ExamResult`, `AnswerRecord` |
| Data persisten | sqflite (3 tabel) |
| CRUD entitas utama | Soal: Create S4, Read S2/S3, Update S4, Delete S2/S3 (+ hapus riwayat) |
| Validasi form | S4 dengan `question_validator.dart` |
| State management | Provider |
| Pemisahan folder | models / logic / services / providers / screens / widgets |
| Aturan bisnis + ≥5 unit test | `lib/logic/*` + §9 |
| Empty / loading / error | `state_views.dart` dipakai di S1, S2, S8, S9 (dan S3/S7 saat load by id) |
| `flutter analyze` bersih | §11 |

---

## 8. Data Seed

- Saat database pertama kali dibuat (`onCreate`), masukkan **minimal 12 soal per kategori (≥36 total)** dari `seed_questions.dart`. Lebih dari 10 per kategori supaya pengacakan terlihat nyata.
- Soal **ditulis sendiri**, akurat, berbahasa Indonesia baku, masing-masing dengan pembahasan 1–2 kalimat. Jangan menyalin dari buku/website.
- Topik yang disarankan:
  - **Rambu**: arti bentuk & warna (larangan: lingkaran merah; perintah: lingkaran biru; peringatan: belah ketupat kuning; petunjuk: persegi hijau/biru), marka garis utuh vs putus, APILL (lampu merah/kuning/hijau), rambu dilarang parkir vs dilarang berhenti.
  - **Etika**: menyalakan lampu sein sebelum berbelok, jarak aman, tidak memakai ponsel saat berkendara, menggunakan helm SNI / sabuk keselamatan, sikap saat diklakson, tidak menerobos bahu jalan, menyalakan lampu utama sepeda motor.
  - **Prioritas**: urutan kendaraan yang mendapat hak utama (UU 22/2009 Pasal 134: pemadam kebakaran yang sedang bertugas, ambulans mengangkut orang sakit, kendaraan untuk pertolongan kecelakaan, kendaraan pimpinan lembaga negara, dst.), prioritas di persimpangan tanpa APILL, bundaran, pejalan kaki di zebra cross, perlintasan kereta api (kereta api didahulukan).
- Contoh format satu soal seed:
```dart
Question(
  text: 'Rambu berbentuk lingkaran dengan warna dasar biru dan lambang putih termasuk jenis rambu apa?',
  options: ['Rambu larangan', 'Rambu perintah', 'Rambu peringatan', 'Rambu petunjuk'],
  correctIndex: 1,
  category: QuestionCategory.rambu,
  explanation: 'Rambu perintah umumnya berbentuk lingkaran berwarna dasar biru dengan lambang putih, dan wajib dipatuhi pengguna jalan.',
  ...
)
```
- Untuk demo BR-2 (T4): pengguna menghapus soal rambu sampai tersisa 8 → S5 menampilkan peringatan.

---

## 9. Unit Test (folder `test/`, minimal 5 — target ±15)

Semua test hanya menguji `lib/logic` dan `lib/models` (Dart murni, tanpa sqflite, tanpa widget). Gunakan helper `buildBank({int rambu = 10, int etika = 10, int prioritas = 10})` yang membuat `Question` palsu dengan id unik.

### `score_calculator_test.dart` (wajib T1–T3)
1. **T1** `fromCounts(total:30, answered:30, correct:21)` → `scorePercent == 70.0`, `passed == true`.
2. **T2** `correct:20` → `scorePercent == 66.67`, `passed == false`.
3. **T3** `evaluate` dengan 30 soal, map jawaban berisi 25 entri (19 benar, 6 salah) → `correct 19`, `unanswered 5`, `incorrectTotal 11`, `scorePercent == 63.33`, `passed == false`.
4. Tidak ada yang dijawab → skor 0, tidak lulus.
5. `minCorrectToPass(30) == 21`.
6. Input tidak valid (`correct > answered`) → `throwsArgumentError`.

### `exam_generator_test.dart` (wajib T4)
7. **T4** bank rambu 8 / etika 10 / prioritas 10 → `checkReadiness(...).canStart == false`, `shortages == {rambu: 2}`; `generate(...)` → `throwsA(isA<InsufficientQuestionsException>())`.
8. Bank 15/15/15 + `Random(42)` → panjang 30, tepat 10 per kategori, semua id unik.
9. Dua kali `generate` dengan `Random(42)` → urutan id **identik** (deterministik).
10. `Random(1)` vs `Random(2)` → urutan berbeda (bukan sekadar urutan input).
11. Bank berisi soal dengan id duplikat → tetap tidak ada id ganda di hasil.

### `exam_timer_logic_test.dart`
12. `startedAt = t`, now = t + 10 menit → `remaining == 20 menit`, belum expired.
13. now = t + 30 menit → `isExpired == true`, `remaining == Duration.zero`; now = t + 31 menit → remaining tetap 0.

### `question_validator_test.dart`
14. Pertanyaan kosong → pesan "Pertanyaan wajib diisi"; pilihan duplikat → "Pilihan jawaban tidak boleh sama"; input valid → `null`.

### `models_test.dart`
15. `Question.fromMap(q.toMap())` sama dengan `q` (round-trip), termasuk enum kategori; `ExamResult` round-trip `passed`/`timedOut` bool ↔ int.

### Uji format
16. `formatPercent(66.67) == '66,67%'`.

> Saat demo: ubah mis. `durationMinutes = 45` atau `passPercent = 80` di `exam_rules.dart` → jalankan `flutter test`. Test yang memakai angka contoh dosen (T1–T3) sengaja menulis angka literal (`70.0`, `66.67`) sehingga **akan gagal bila aturan lulus diubah** — itu justru menunjukkan test bekerja. Test lain (generator, timer) memakai `ExamRules.*` agar tetap lulus.

---

## 10. UI/UX

- Material 3, `ColorScheme.fromSeed(seedColor: Colors.indigo)`; mendukung light & dark mode.
- Warna status konsisten: hijau = benar/lulus, merah = salah/tidak lulus, abu = tidak dijawab.
- Font & target sentuh nyaman (min 48dp), teks soal minimal 16sp.
- Semua aksi destruktif memakai dialog konfirmasi; semua aksi berhasil memberi SnackBar.
- `state_views.dart`:
  - `LoadingView` — `CircularProgressIndicator` + teks "Memuat…".
  - `EmptyView(icon, title, message, actionLabel?, onAction?)`.
  - `ErrorView(message, onRetry)` — ikon error + tombol "Coba lagi".
- Ikon aplikasi & nama label Android: "SimTeori" (opsional: `flutter_launcher_icons` sebagai dev dependency).

---

## 11. Kualitas Kode

- `analysis_options.yaml` memakai `flutter_lints` (bawaan template) — `flutter analyze` **0 error** (usahakan 0 warning juga).
- Tidak ada `print` (pakai `debugPrint` bila perlu).
- Widget `const` di mana memungkinkan; `BuildContext` tidak dipakai setelah `await` tanpa cek `context.mounted`.
- Penamaan file `snake_case`, kelas `PascalCase`.
- Komentar singkat di setiap fungsi `lib/logic` menjelaskan aturan bisnis mana yang diimplementasikan (BR-x), membantu saat tanya jawab.

---

## 12. Urutan Pengerjaan (untuk agent)

1. `flutter create --org com.<nama> simteori` → tambah dependency (§3).
2. `lib/logic/exam_rules.dart` + models + **unit test logika dulu** (TDD): §5 & §9 → `flutter test` hijau.
3. `database_service.dart` + repositories + seed.
4. Providers.
5. Widgets reusable (`state_views`, `option_tile`, dll.).
6. Screens S1 → S9, lalu S10 (bonus).
7. `flutter analyze` → perbaiki semua.
8. Uji manual alur di §13.
9. `flutter build apk --release` → file di `build/app/outputs/flutter-apk/app-release.apk`. (Template baru menandatangani release dengan debug key — cukup untuk pengumpulan; keystore sendiri opsional.)
10. README + screenshot.

---

## 13. Skenario Uji Manual (juga naskah video demo 3–5 menit)

1. Buka app → Beranda menampilkan 3 kategori siap.
2. Bank Soal → filter Rambu → tambah soal dengan form kosong (tunjukkan pesan error) → isi benar → simpan.
3. Buka detail → edit → simpan → hapus soal (konfirmasi).
4. Mulai simulasi → jawab beberapa soal, pakai grid navigasi, biarkan beberapa kosong → Selesai (dialog menyebut jumlah kosong).
5. Hasil → Pembahasan (filter Salah & Tidak dijawab).
6. Riwayat → buka hasil lama → hapus satu riwayat.
7. Tutup app sepenuhnya → buka lagi → soal & riwayat masih ada.
8. Hapus soal rambu sampai 8 → Persiapan Ujian menolak mulai.
9. (Demo waktu habis cepat) ubah sementara `durationMinutes` atau jelaskan; tunjukkan auto-finish.
10. Mode latihan per kategori (bonus).
11. Terminal: `flutter test` dan `flutter analyze`.

---

## 14. README.md (wajib dibuat)

Isi minimal:
- Nama, NIM, kelas, judul aplikasi.
- Deskripsi singkat & daftar fitur (wajib + bonus).
- Aturan bisnis (tabel §2) & lokasi file `lib/logic/exam_rules.dart`.
- Cara menjalankan: `flutter pub get`, `flutter run`, `flutter test`, `flutter analyze`, `flutter build apk --release`.
- Struktur folder.
- Minimal 4 screenshot (`docs/screenshots/*.png`): Beranda, Ujian (dengan timer), Hasil, Pembahasan (+ Bank Soal/Form, Riwayat).
- Link APK (GitHub Releases) & video demo.

---

## 15. Di Luar Lingkup

- Login/akun, sinkronisasi cloud, gambar rambu (soal berbasis teks; opsional menambah ikon Material bila sederhana), audio/video persepsi bahaya, iOS build, iklan.

---

## 16. Definition of Done

- [ ] Semua layar S1–S9 berfungsi dan saling terhubung.
- [ ] CRUD soal berjalan dan data tetap ada setelah app ditutup.
- [ ] Simulasi: 30 soal, 10/kategori, acak, unik; ditolak bila kategori < 10.
- [ ] Timer 30 menit, auto-finish, soal kosong dihitung salah, lulus ≥ 21.
- [ ] Hasil, pembahasan, riwayat tersimpan.
- [ ] Empty/loading/error state ada.
- [ ] `flutter test` hijau (≥5 test, T1–T4 termasuk).
- [ ] `flutter analyze` tanpa error.
- [ ] APK release ter-build; README lengkap dengan ≥4 screenshot.
