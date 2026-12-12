# DESIGN.md — Sistem Desain Neumorphism "SimTeori"

> Pendamping `PRD.md`. Dokumen ini adalah satu-satunya acuan visual. Semua angka (warna, bayangan, radius, jarak) WAJIB diambil dari token di `lib/theme/`, tidak boleh di-hard-code di screen/widget.
> Target: Flutter (Material 3 sebagai dasar), Android, light & dark mode.

---

## 1. Konsep & Prinsip

**Neumorphism (soft UI)**: elemen terlihat seperti "dicetak" dari permukaan yang sama, dibentuk hanya oleh dua bayangan, yaitu terang dari kiri-atas dan gelap dari kanan-bawah. Latar dan elemen memakai **warna yang sama**.

**Kesan yang dituju**: tenang, fokus, rapi, seperti alat latihan yang nyaman dipakai 30 menit tanpa melelahkan mata.

### Prinsip wajib
1. **Satu sumber cahaya**: selalu dari **kiri-atas**. Bayangan terang di offset negatif (−x, −y), bayangan gelap di offset positif (+x, +y). Jangan pernah dibalik di satu layar.
2. **Timbul = bisa disentuh / berisi konten; Cekung (inset) = sedang aktif / tempat input.** Ini bahasa interaksi utama:
   - Tombol diam → *raised* (timbul).
   - Tombol ditekan / pilihan terpilih → *pressed* (cekung).
   - TextField, search bar, track progress → *inset* (cekung).
3. **Neumorphism lemah dalam kontras**, jadi **status TIDAK BOLEH hanya ditunjukkan lewat bayangan**. Setiap status (terpilih, benar, salah, error, disabled) wajib punya penanda tambahan: warna aksen, ikon, dan/atau teks.
4. **Aksen secukupnya**: permukaan tetap monokrom. Warna hanya untuk aksi utama, status, dan kategori.
5. **Jangan menumpuk bayangan**: elemen raised di dalam kartu raised dibuat **lebih kecil bayangannya** (level `sm`). Maksimal 2 tingkat kedalaman.
6. Tidak ada `elevation` Material, garis pembatas `Divider` tebal, atau border hitam. Pemisah memakai jarak atau garis inset tipis.

---

## 2. Token Warna

Letak: `lib/theme/app_colors.dart` → kelas `NeuPalette` dengan dua instans (`light`, `dark`), disuntikkan lewat `ThemeExtension<NeuPalette>`.

### 2.1 Light mode
| Token | Hex | Kegunaan |
|---|---|---|
| `background` | `#E4EBF5` | latar semua layar & permukaan elemen |
| `surface` | `#E4EBF5` | sama dengan background (inti neumorphism) |
| `surfaceDeep` | `#D9E1EC` | isi area inset (sedikit lebih gelap) |
| `shadowLight` | `#FFFFFF` (opacity 0.90) | bayangan kiri-atas |
| `shadowDark` | `#A3B1C6` (opacity 0.60) | bayangan kanan-bawah |
| `textPrimary` | `#2D3A4B` | judul, teks soal |
| `textSecondary` | `#5A677A` | label, keterangan (kontras ≈ 4.7:1) |
| `textMuted` | `#8592A6` | placeholder, disabled (bukan untuk info penting) |
| `accent` | `#4F5BD5` | aksi utama, item terpilih, fokus |
| `onAccent` | `#FFFFFF` | teks di atas `accent` |
| `success` | `#1B7A4B` | benar, lulus |
| `successSoft` | `#D4EDDF` | latar lembut status benar |
| `danger` | `#C93A3F` | salah, tidak lulus, hapus, error |
| `dangerSoft` | `#F6D9DA` | latar lembut status salah/error |
| `warning` | `#C2620A` | timer < 5 menit, kategori kurang soal |
| `warningSoft` | `#FBE5CF` | latar lembut peringatan |
| `neutralSoft` | `#D3DAE5` | status "tidak dijawab" |

### 2.2 Dark mode
| Token | Hex |
|---|---|
| `background` / `surface` | `#2A2E37` |
| `surfaceDeep` | `#24272F` |
| `shadowLight` | `#363B46` (opacity 1.0) |
| `shadowDark` | `#1B1E24` (opacity 1.0) |
| `textPrimary` | `#E6E9EF` |
| `textSecondary` | `#A7AFBD` |
| `textMuted` | `#6F7787` |
| `accent` | `#7C86F2` |
| `onAccent` | `#14172A` |
| `success` | `#4CC38A` |
| `successSoft` | `#1F3A2E` |
| `danger` | `#F0686C` |
| `dangerSoft` | `#45272A` |
| `warning` | `#F2A65A` |
| `warningSoft` | `#45351F` |
| `neutralSoft` | `#3A3F4B` |

### 2.3 Warna kategori (light / dark)
| Kategori | Warna | Ikon (Material Symbols Rounded) | Alasan |
|---|---|---|---|
| Rambu | `#2F6FD6` / `#6EA0F2` | `signpost` | biru rambu petunjuk/perintah |
| Etika | `#0F8C80` / `#4FC7BA` | `volunteer_activism` | hijau tosca, kesan santun |
| Prioritas | `#B7791F` / `#E8B45A` | `emergency` (atau `local_hospital`) | kuning-oranye, kesan didahulukan |

Warna kategori hanya dipakai untuk **titik/ikon kecil, teks label chip, dan garis aksen 3 dp**, bukan untuk mengisi kartu besar.

---

## 3. Token Bayangan (Kedalaman)

Letak: `lib/theme/neu_shadows.dart`. Semua nilai untuk light mode; dark mode memakai nilai offset/blur yang sama dengan warna dari palet dark.

| Level | Offset terang | Offset gelap | Blur | Dipakai untuk |
|---|---|---|---|---|
| `flat` | – | – | 0 | elemen disabled |
| `sm` | (−3, −3) | (3, 3) | 6 | chip, ikon button, sel grid nomor soal, elemen di dalam kartu |
| `md` | (−6, −6) | (6, 6) | 14 | kartu, tombol, option tile |
| `lg` | (−10, −10) | (10, 10) | 24 | kartu hero (skor di Hasil, ring timer), FAB |
| `insetSm` | inner (2, 2) gelap & (−2, −2) terang | | 4 | chip terpilih, sel grid terpilih |
| `insetMd` | inner (4, 4) gelap & (−4, −4) terang | | 8 | TextField, search bar, tombol ditekan, option terpilih, track progress |

Spread selalu 0.

```dart
// Raised (outer) — BoxDecoration biasa
List<BoxShadow> raised(NeuPalette p, NeuDepth d) => [
  BoxShadow(color: p.shadowDark,  offset: Offset(d.o, d.o),   blurRadius: d.blur),
  BoxShadow(color: p.shadowLight, offset: Offset(-d.o, -d.o), blurRadius: d.blur),
];
```

### Inset tanpa package tambahan
`BoxShadow` Flutter tidak mendukung inset. Implementasikan sendiri di `lib/widgets/neu/inner_shadow_painter.dart`:
1. `CustomPainter` menerima `RRect`, warna gelap & terang, offset, blur.
2. `canvas.clipRRect(rrect)`.
3. Untuk tiap bayangan: buat `Path` = persegi besar (rrect.inflate(blur*3)) **dikurangi** rrect yang digeser `offset` (pakai `Path.combine(PathOperation.difference, ...)`), lalu gambar dengan `Paint()..color = warna..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma)` dengan `sigma = blur * 0.57735 + 0.5`.
4. Bayangan gelap digeser (+o, +o) sehingga muncul di sisi kiri-atas dalam; bayangan terang digeser (−o, −o) sehingga muncul di sisi kanan-bawah dalam.
5. Isi dasar elemen inset memakai `surfaceDeep`.

Bungkus dalam widget `NeuInset(child:, radius:, depth:)` (`CustomPaint(foregroundPainter: ...)` di atas `DecoratedBox` berwarna `surfaceDeep`).

---

## 4. Bentuk, Jarak, Ukuran

### Radius (`lib/theme/app_radius.dart`)
| Token | Nilai | Dipakai untuk |
|---|---|---|
| `xs` | 8 | sel grid nomor soal |
| `sm` | 12 | chip, ikon button kotak |
| `md` | 16 | tombol, TextField, option tile |
| `lg` | 24 | kartu |
| `xl` | 32 | bottom sheet (sudut atas), kartu hero |
| `pill` | 999 | badge, chip filter, timer badge |

### Spasi (kelipatan 4) (`lib/theme/app_spacing.dart`)
`xxs 4 · xs 8 · sm 12 · md 16 · lg 24 · xl 32 · xxl 48`
- Padding horizontal layar: **20** (lebih besar dari biasa agar bayangan tidak terpotong tepi).
- Jarak antar kartu: **20** (bayangan butuh ruang; jangan < 16).
- Padding dalam kartu: **20**; dalam option tile: **16**.

### Ukuran
- Target sentuh minimum **48×48 dp**.
- Tombol utama: tinggi **56**, lebar penuh.
- Tombol sekunder: tinggi **48**.
- Ikon button: **48×48**, ikon 22.
- Sel grid nomor soal: **52×52**, 5 kolom.
- Ring timer: diameter **64** (badge) / ring skor: **180**.

---

## 5. Tipografi

Font: **Plus Jakarta Sans** (lisensi OFL). Bundle file `.ttf` di `assets/fonts/` dan daftarkan di `pubspec.yaml` (aplikasi offline, jangan unduh font saat runtime). Bobot yang dibundle: 400, 500, 600, 700, 800. Cadangan: font default sistem.

| Token TextTheme | Ukuran / Bobot / Tinggi baris | Dipakai untuk |
|---|---|---|
| `displayLarge` | 48 / 800 / 1.1 | angka skor di Hasil |
| `headlineMedium` | 26 / 700 / 1.25 | judul layar besar (Beranda) |
| `titleLarge` | 20 / 700 / 1.3 | judul di top bar |
| `titleMedium` | 17 / 600 / 1.35 | judul kartu |
| `bodyLarge` | 17 / 500 / 1.55 | **teks soal** |
| `bodyMedium` | 15 / 400 / 1.5 | isi pilihan, pembahasan, paragraf |
| `labelLarge` | 15 / 700 / 1.2, letterSpacing 0.2 | teks tombol |
| `labelMedium` | 13 / 600 / 1.2 | chip, badge |
| `bodySmall` | 12 / 500 / 1.4 | keterangan, tanggal |

Angka yang berubah (timer, skor, nomor soal) memakai `fontFeatures: [FontFeature.tabularFigures()]` agar lebarnya stabil dan tidak "goyang".
Semua teks memakai `textPrimary` atau `textSecondary`. **Tidak ada teks berwarna aksen di atas latar dengan ukuran < 15**, kecuali label chip kategori dengan bobot 600.

---

## 6. Ikon & Ilustrasi

- Ikon: **Material Symbols Rounded** (bawaan `Icons.*_rounded`), ukuran 22 (default), 28 (kartu menu), 56 (state kosong/error).
- Ikon di dalam lingkaran neumorphic timbul (`NeuIconBadge`, diameter 44, depth `sm`) untuk kartu menu Beranda.
- Ilustrasi state kosong/error: **tidak memakai gambar**, cukup ikon 56 di dalam lingkaran *inset* diameter 112.
- Jangan memakai logo resmi Polri/Korlantas atau gambar rambu dari internet.

---

## 7. Gerak (Motion)

| Interaksi | Durasi | Kurva | Detail |
|---|---|---|---|
| Tekan tombol (raised → pressed) | 120 ms | `easeOut` | bayangan outer mengecil ke 0 lalu inset muncul; skala 1.0 → 0.98 |
| Lepas tombol | 160 ms | `easeOutBack` | kembali ke raised |
| Pilih jawaban | 180 ms | `easeInOut` | tile berubah ke pressed + border aksen fade-in |
| Pindah soal | 220 ms | `easeOutCubic` | `AnimatedSwitcher` slide horizontal 24 dp + fade |
| Timer < 5 menit | – | – | warna berganti ke `warning`; pada 60 detik terakhir ring berdenyut halus (opacity 1 ↔ 0.6, 1 s) |
| Ring skor di Hasil | 900 ms | `easeOutCubic` | sweep dari 0 ke skor; angka dihitung naik (`TweenAnimationBuilder`) |
| Transisi halaman | default Material 3 | | jangan custom berlebihan |

Hormati `MediaQuery.disableAnimationsOf(context)`: jika true, semua durasi = 0 dan tanpa denyut.

---

## 8. Komponen (`lib/widgets/neu/`)

Setiap komponen membaca palet dari `Theme.of(context).extension<NeuPalette>()!`.

### 8.1 `NeuSurface` (dasar semua komponen)
Props: `child`, `depth` (`flat/sm/md/lg/insetSm/insetMd`), `radius`, `padding`, `color?`, `border?` (untuk penanda status). Menggambar bayangan sesuai §3.

### 8.2 `NeuCard`
`NeuSurface(depth: md, radius: lg, padding: 20)`. Opsi `accentStripe` (garis 3 dp vertikal di kiri, warna kategori/status) dan `onTap` (jika ada, berperilaku seperti tombol: pressed saat ditekan).

### 8.3 `NeuButton`
Varian:
| Varian | Tampilan diam | Ditekan | Teks |
|---|---|---|---|
| `primary` | isi `accent`, bayangan `md` (gelap dicampur 30% `accent`) | inset + isi `accent` 92% | `onAccent`, `labelLarge` |
| `secondary` | raised `md`, warna permukaan | inset `md` | `textPrimary` |
| `danger` | raised `md`, teks & ikon `danger` | inset | `danger` |
| `ghost` | tanpa bayangan | inset `sm` | `accent` |

- Disabled: depth `flat`, opacity konten 0.45, tidak merespons sentuhan, tetap ada label (jangan hilang).
- Loading: label diganti `CircularProgressIndicator` 20 dp (warna teks varian), lebar tombol tetap.
- Implementasi tekan pakai `GestureDetector` (onTapDown/Up/Cancel) + `AnimatedContainer`, plus `Semantics(button: true)` dan `InkWell`-free (ripple Material dimatikan: `splashFactory: NoSplash.splashFactory` di tema).

### 8.4 `NeuIconButton`
Lingkaran 48, depth `sm`; ditekan → `insetSm`. Dipakai untuk back, edit, hapus, menu. Wajib `tooltip`.

### 8.5 `NeuTextField`
- Wadah `NeuInset(depth: insetMd, radius: md)`, tinggi minimum 56, padding horizontal 16.
- `InputDecoration` tanpa border Material (`InputBorder.none`), label mengambang di atas wadah sebagai teks `labelMedium textSecondary` (bukan floating label Material).
- Fokus: border 1.5 dp `accent` di sekeliling wadah.
- Error: border 1.5 dp `danger` + ikon `error_rounded` 16 + pesan error `bodySmall danger` di bawah wadah (jarak 6). Pesan error SELALU berupa teks lengkap dari validator.
- Multiline (pertanyaan & pembahasan): minLines 3, maxLines 6, counter karakter kecil di kanan bawah.

### 8.6 `NeuDropdown` / `NeuSegmented`
- Dropdown kategori: tampilan sama dengan `NeuTextField`, ikon kategori di kiri, chevron di kanan.
- Segmented kunci jawaban (A B C D): wadah inset `pill`, 4 segmen. Segmen terpilih = raised `sm` berisi `accent` dengan huruf `onAccent`. Segmen lain huruf `textSecondary`.

### 8.7 `NeuChip` (filter & kategori)
- Tinggi 36, radius `pill`, padding horizontal 14.
- Tidak terpilih: raised `sm`, teks `textSecondary`.
- Terpilih: `insetSm` + teks `accent` bobot 700 + ikon centang 16 di kiri.
- `CategoryChip` (non-interaktif): flat, titik 8 dp warna kategori + label warna kategori 600.
- Chip dengan hitungan: "Rambu · 12".

### 8.8 `NeuOptionTile` (pilihan jawaban, komponen terpenting)
Layout: `[Lingkaran huruf 36dp] 12dp [Teks pilihan, expanded] [ikon status 22dp opsional]`, radius `md`, padding 16, jarak antar tile 14.

| State | Permukaan | Lingkaran huruf | Border | Ikon |
|---|---|---|---|---|
| default | raised `md` | inset `sm`, huruf `textSecondary` | – | – |
| ditekan | inset `md` | – | – | – |
| terpilih (ujian) | inset `md` | isi `accent`, huruf `onAccent` | 2 dp `accent` | `radio_button_checked` aksen |
| benar (pembahasan/latihan) | inset `md`, isi `successSoft` | isi `success` | 2 dp `success` | `check_circle` success |
| salah dipilih | inset `md`, isi `dangerSoft` | isi `danger` | 2 dp `danger` | `cancel` danger |
| kunci (tak dipilih user) | raised `sm`, isi `successSoft` | isi `success` | 1.5 dp `success` | `check_circle` + teks kecil "Kunci" |
| non-aktif (pembahasan, bukan kunci/bukan pilihan) | flat, opacity 0.7 | inset `sm` | – | – |

Semantics: label "Pilihan B: <teks>, terpilih/benar/salah".

### 8.9 `NeuTimerBadge`
- Kapsul `pill`, depth `sm`, tinggi 40, padding 14: ikon `timer_rounded` + "29:41" (`titleMedium`, tabular).
- Normal: teks `textPrimary`. Sisa < 5 menit: ikon & teks `warning`, isi `warningSoft`. Sisa < 1 menit: `danger` + `dangerSoft` + denyut.
- Di bawah top bar: progress bar waktu tipis (tinggi 6, track inset, isi `accent` → `warning` → `danger`).

### 8.10 `NeuProgressRing`
Ring lingkaran: track = cincin inset (lebar 14), indikator = arc `StrokeCap.round` warna status (lulus `success`, tidak lulus `danger`), di tengah angka `displayLarge` + "%" kecil. Dibungkus lingkaran raised `lg`.

### 8.11 `NeuQuestionGrid` (bottom sheet daftar soal)
- Sheet: warna `background`, radius atas `xl`, handle inset 40×5.
- Legenda di atas: ● Terjawab ● Belum ● Sedang dibuka.
- Grid 5 kolom, sel 52, radius `xs`, jarak 12:
  - belum dijawab: raised `sm`, angka `textSecondary`;
  - terjawab: isi `accent`, angka `onAccent`, bayangan `sm`;
  - aktif: `insetSm` + border 2 dp `accent`.
- Ringkasan di bawah: "Terjawab 22 · Belum 8".

### 8.12 `NeuStatusBadge`
Kapsul `pill` tinggi 28: LULUS (`success` + `successSoft`, ikon `verified`), TIDAK LULUS (`danger` + `dangerSoft`, ikon `block`), WAKTU HABIS (`warning` + `warningSoft`, ikon `timer_off`). Teks `labelMedium` huruf kapital.

### 8.13 `NeuTopBar` (pengganti AppBar)
- Tinggi 64, latar `background`, tanpa bayangan/elevation.
- Kiri: `NeuIconButton` back (jika bisa kembali). Tengah-kiri: judul `titleLarge`. Kanan: maks 2 `NeuIconButton`.
- Implementasi sebagai `PreferredSizeWidget` agar bisa dipasang di `Scaffold.appBar`.

### 8.14 `NeuDialog`
- `Dialog` dengan `backgroundColor: background`, radius `lg`, padding 24, bayangan `lg`.
- Struktur: ikon dalam lingkaran inset 64 (warna status) → judul `titleMedium` → isi `bodyMedium textSecondary` → dua tombol berdampingan (secondary "Batal" kiri, primary/danger aksi kanan).
- Dialog hapus: tombol aksi `danger`, label kata kerja jelas ("Hapus", bukan "OK").

### 8.15 `NeuSnackBar`
`SnackBar(behavior: floating)` margin 20, radius `md`, latar `textPrimary` (kontras tinggi, sengaja tidak neumorphic agar terbaca), teks `background`, ikon status di kiri. Durasi 3 s.

### 8.16 `NeuFab`
Lingkaran 60, raised `lg`, isi `accent`, ikon `add_rounded` 28 `onAccent`. Posisi kanan bawah, margin 20.

### 8.17 State views (`state_views.dart`)
| View | Isi |
|---|---|
| `LoadingView` | `NeuProgressRing` kecil berputar tak tentu (atau `CircularProgressIndicator` warna aksen di dalam lingkaran raised 72) + "Memuat…" `bodyMedium textSecondary`. Untuk daftar: 4 kartu skeleton (raised `sm`, blok inset abu dengan efek shimmer opacity 0.5↔1) |
| `EmptyView` | lingkaran inset 112 berisi ikon 56 `textMuted` → judul `titleMedium` → pesan `bodyMedium textSecondary` (maks 2 baris, center) → `NeuButton.secondary` opsional |
| `ErrorView` | sama dengan Empty, ikon `error_outline` warna `danger`, judul "Terjadi kesalahan", pesan error yang manusiawi, tombol primary "Coba lagi" |

---

## 9. Desain per Layar

Semua layar: `Scaffold(backgroundColor: background)`, `SafeArea`, padding horizontal 20, `NeuTopBar` (kecuali Beranda dan Ujian yang punya header khusus). Konten scroll memakai `ListView`/`CustomScrollView` dengan `clipBehavior: Clip.none` pada parent yang perlu, agar bayangan tidak terpotong.

### S1 — Beranda
1. **Header** (tanpa top bar): sapaan "Siap latihan hari ini?" `bodyMedium textSecondary`, di bawahnya "SimTeori" `headlineMedium`. Kanan: `NeuIconButton` ikon `dark_mode/light_mode` (toggle tema; opsional).
2. **Kartu hero "Simulasi Ujian"** (`NeuCard`, depth `lg`, radius `xl`): judul, baris ringkas aturan "30 soal · 30 menit · lulus ≥ 21 benar" (diambil dari `ExamRules`), lalu `NeuButton.primary` "Mulai Simulasi" ikon `play_arrow_rounded`. Jika belum siap: tombol tetap ada tapi teks di atasnya peringatan `warning` "Soal Rambu kurang 2".
3. **Baris 3 kartu kategori** (horizontal, lebar sama, tinggi 112): `NeuIconBadge` warna kategori, nama kategori, jumlah "12 soal", indikator kecil ✓ (`success`) atau ⚠ "kurang 2" (`warning`).
4. **Kartu "Skor terakhir"**: ring mini 56 + skor + `NeuStatusBadge` + tanggal. Kosong → teks "Belum ada percobaan" + link "Mulai sekarang".
5. **Grid menu 2×2** (`NeuCard` onTap, tinggi 100): Bank Soal (`quiz`), Riwayat (`history`), Latihan per Kategori (`school`, label kecil "Bonus"), Pengaturan/Tentang (opsional; jika tidak ada, grid 3 item: 2+1 lebar penuh).

### S2 — Bank Soal
- Top bar "Bank Soal" + aksi kanan tidak ada (tambah via FAB).
- `NeuTextField` pencarian dengan ikon `search` (inset).
- Baris chip filter horizontal scroll: Semua · Rambu · Etika · Prioritas (dengan hitungan).
- Daftar `NeuCard` (depth `md`, `accentStripe` warna kategori): `CategoryChip` + nomor "#12" di kanan atas; teks soal 2 baris `bodyMedium textPrimary` ellipsis; baris bawah "Kunci: B · diperbarui 10 Des" `bodySmall`.
- Geser ke kiri (`Dismissible`): latar `dangerSoft` dengan ikon hapus `danger` di kanan → dialog konfirmasi.
- `NeuFab` tambah. Beri padding bawah 96 pada list agar kartu terakhir tidak tertutup FAB.

### S3 — Detail Soal
- Top bar "Detail Soal" + aksi `edit_rounded` dan `delete_rounded` (ikon `danger`).
- `NeuCard`: `CategoryChip` → teks soal `bodyLarge`.
- 4 `NeuOptionTile` non-interaktif dengan state "kunci" pada jawaban benar.
- `NeuCard` "Pembahasan": ikon `lightbulb_rounded` warna `accent`, judul, isi `bodyMedium`.
- Footer `bodySmall textMuted`: "Dibuat 9 Des 2026 · Diubah 10 Des 2026".

### S4 — Form Soal
- Top bar "Tambah Soal" / "Edit Soal"; back memicu dialog buang perubahan bila ada perubahan.
- Urutan field (jarak 20): Kategori (`NeuDropdown`) → Pertanyaan (multiline) → judul seksi "Pilihan Jawaban" → 4 `NeuTextField` berlabel A–D dengan lingkaran huruf inset di kiri → "Kunci Jawaban" (`NeuSegmented` A–D) → Pembahasan (multiline).
- Pratinjau kecil opsional: pilihan yang jadi kunci diberi centang hijau di samping field-nya.
- Tombol `NeuButton.primary` "Simpan Soal" menempel di bawah (`bottomNavigationBar` dengan padding 20, latar `background`), tetap terlihat saat keyboard muncul.
- Error validasi tampil sesuai §8.5; setelah submit gagal, scroll otomatis ke field error pertama.

### S5 — Persiapan Ujian
- Top bar "Persiapan Ujian".
- Kartu hero ikon `assignment_rounded` dalam lingkaran raised 88, judul "Simulasi Ujian Teori SIM".
- Kartu "Aturan": daftar 4 baris ikon + teks (jumlah soal, waktu, soal kosong dihitung salah, batas lulus). Semua angka dari `ExamRules`.
- Kartu "Kesiapan Bank Soal": 3 baris kategori: nama, progress bar inset (isi warna kategori) "12/10", status ✓ atau ⚠.
- Jika tidak siap: kartu `warningSoft` dengan ikon `warning_amber`, pesan "Simulasi tidak bisa dimulai. Soal kategori Rambu kurang 2 (ada 8, butuh 10)." + `NeuButton.secondary` "Tambah Soal Rambu".
- Bawah: `NeuButton.primary` "Mulai Ujian" (disabled jika tidak siap).

### S6 — Ujian
- **Header khusus** (tanpa back button biasa): kiri `NeuIconButton` `close_rounded` (keluar, dialog), tengah "Soal 7 / 30" `titleMedium` tabular, kanan `NeuTimerBadge`. Di bawahnya progress bar waktu (§8.9).
- Kartu soal (`NeuCard` depth `md`): `CategoryChip` → teks soal `bodyLarge`.
- 4 `NeuOptionTile` (state default/terpilih). Kunci tidak pernah ditampilkan.
- Area bawah tetap (`bottomNavigationBar`): tiga tombol dalam satu baris: `NeuIconButton` "Sebelumnya" (`chevron_left`), `NeuButton.secondary` tengah "Daftar Soal" (`grid_view`) menampilkan "22/30 terjawab", `NeuIconButton` "Berikutnya" (`chevron_right`). Di soal 30, tombol kanan berubah menjadi `NeuButton.primary` kecil "Selesai".
- Tombol "Selesai" juga ada di bottom sheet grid.
- Dialog selesai: ikon `flag_rounded`, "Selesaikan ujian?", isi "Masih ada 5 soal belum dijawab dan akan dihitung salah." (jika 0: "Semua soal sudah dijawab.").
- Dialog waktu habis: ikon `timer_off` `warning`, "Waktu habis", "Ujian diselesaikan otomatis." satu tombol "Lihat Hasil" (tidak bisa ditutup dengan tap di luar).
- Swipe horizontal pada kartu soal untuk pindah soal (opsional), selaras animasi §7.

### S7 — Hasil
- Top bar "Hasil Ujian" (back → Beranda jika dari ujian; kembali ke Riwayat jika dari riwayat).
- Hero: `NeuProgressRing` 180 di tengah → `NeuStatusBadge` LULUS/TIDAK LULUS → teks "21 dari 30 jawaban benar" → jika timed out, badge WAKTU HABIS.
- Baris 3 kartu statistik kecil (depth `sm`): Benar (`success`), Salah (`danger`), Kosong (`textMuted`); angka `titleLarge` tabular.
- Kartu "Per Kategori": 3 baris, progress bar inset warna kategori "8/10".
- Kartu info kecil: "Waktu terpakai 24:13 · 11 Des 2026, 13:05".
- Tombol: `primary` "Lihat Pembahasan", `secondary` "Ulangi Simulasi", `ghost` "Kembali ke Beranda".
- Pesan motivasi singkat di bawah ring: lulus → "Mantap! Kamu siap ujian." / tidak lulus → "Butuh 1 jawaban benar lagi untuk lulus." (dihitung dari `minCorrectToPass − correct`).

### S8 — Pembahasan
- Top bar "Pembahasan".
- Chip filter: Semua (30) · Salah (6) · Kosong (5) · Benar (19).
- Daftar kartu per soal (`NeuCard`, `accentStripe` hijau/merah/abu sesuai hasil):
  - Baris atas: "No. 7" + `CategoryChip` + status kecil ("Benar"/"Salah"/"Tidak dijawab").
  - Teks soal `bodyLarge`.
  - 4 `NeuOptionTile` ukuran ringkas (padding 12) dengan state benar/salah/kunci/non-aktif.
  - Jika tidak dijawab: kapsul `neutralSoft` "Kamu tidak menjawab soal ini".
  - Kotak pembahasan: wadah inset `sm` radius `md`, ikon `lightbulb` aksen, teks `bodyMedium`.
- Filter kosong → `EmptyView` "Tidak ada soal yang salah. Mantap!".

### S9 — Riwayat
- Top bar "Riwayat Skor" + aksi `delete_sweep_rounded` (hapus semua, dialog).
- Kartu ringkasan 2×2 (depth `sm`): Percobaan, Skor terbaik, Rata-rata, Jumlah lulus.
- Opsional: grafik garis sederhana 10 skor terakhir di dalam kartu inset (garis `accent`, garis batas lulus 70% putus-putus `success`); boleh dilewati jika menambah dependency.
- Daftar `NeuCard`: ring mini 48 berisi skor → kolom (tanggal `titleMedium`, "21/30 benar · 24:13" `bodySmall`) → `NeuStatusBadge` kecil di kanan + ikon `timer_off` jika waktu habis. Swipe untuk hapus.
- Empty: ikon `history`, "Belum ada riwayat", "Coba simulasi pertamamu!", tombol "Mulai Simulasi".

### S10 — Latihan per Kategori (bonus)
- Tahap pilih: 3 `NeuCard` besar (tinggi 120) per kategori: `NeuIconBadge` warna kategori, nama, "12 soal", chevron. Kategori 0 soal → depth `flat` + "Belum ada soal".
- Tahap latihan: header "Latihan · Rambu" + "5 / 12" + badge kecil "Tanpa timer". Kartu soal + option tile; setelah memilih, langsung terkunci dan menampilkan state benar/salah + kotak pembahasan muncul dengan animasi expand (200 ms). Tombol primary "Lanjut".
- Tahap selesai: `NeuProgressRing` 140 + "9 dari 12 benar" + tombol "Ulangi" dan "Pilih Kategori Lain".

---

## 10. Implementasi Tema (`lib/theme/`)

```
lib/theme/
├── app_colors.dart     # NeuPalette (ThemeExtension) light & dark + warna kategori
├── neu_shadows.dart    # NeuDepth enum + fungsi raised()
├── app_radius.dart
├── app_spacing.dart
├── app_text_theme.dart # TextTheme berbasis Plus Jakarta Sans
└── app_theme.dart      # buildLightTheme(), buildDarkTheme()
lib/widgets/neu/
├── inner_shadow_painter.dart
├── neu_surface.dart  neu_inset.dart  neu_card.dart  neu_button.dart
├── neu_icon_button.dart  neu_text_field.dart  neu_segmented.dart
├── neu_chip.dart  neu_option_tile.dart  neu_timer_badge.dart
├── neu_progress_ring.dart  neu_question_grid.dart  neu_status_badge.dart
├── neu_top_bar.dart  neu_dialog.dart  neu_fab.dart
```

Pengaturan `ThemeData` wajib:
- `useMaterial3: true`, `scaffoldBackgroundColor: palette.background`.
- `colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: ...)` lalu `.copyWith(surface: background, primary: accent, error: danger)`.
- `splashFactory: NoSplash.splashFactory`, `highlightColor: Colors.transparent`.
- `appBarTheme`: `elevation 0`, `scrolledUnderElevation 0`, `backgroundColor: background`.
- `cardTheme`, `dialogTheme`, `bottomSheetTheme`: `elevation 0`, warna `background` (agar widget Material bawaan yang lolos tetap senada).
- `extensions: [NeuPalette.light]` / `[NeuPalette.dark]`.
- `ThemeMode.system` default; toggle tema opsional disimpan di `shared_preferences` (boleh dilewati).
- `SystemUiOverlayStyle`: status bar transparan, ikon gelap (light) / terang (dark); navigation bar berwarna `background`.

---

## 11. Aksesibilitas

- Rasio kontras teks ≥ 4.5:1 terhadap `background` (token §2 sudah memenuhi untuk `textPrimary`, `textSecondary`, dan teks di atas `accent`/`success`/`danger`).
- Status tidak bergantung warna saja: selalu ada ikon + teks (✓ Benar, ✗ Salah, "Tidak dijawab", "Kunci").
- Semua tombol ikon punya `tooltip`/`Semantics.label` Bahasa Indonesia.
- Fokus input terlihat jelas (border aksen 1.5 dp), tidak hanya perubahan bayangan.
- Mendukung `textScaler` hingga 1.3 tanpa overflow: hindari tinggi tetap pada kartu berisi teks; gunakan `minHeight`.
- Timer diumumkan ke pembaca layar hanya pada ambang 5 menit dan 1 menit (`SemanticsService.announce`), bukan tiap detik.

---

## 12. Larangan (Don't)

- ❌ Latar kartu berbeda warna dari latar layar (merusak efek neumorphism).
- ❌ Bayangan hitam pekat, offset ke kiri-atas untuk bayangan gelap, atau sumber cahaya berbeda-beda.
- ❌ Teks abu muda (`textMuted`) untuk informasi penting.
- ❌ Lebih dari 2 tingkat kedalaman bertumpuk.
- ❌ Ripple Material, `elevation`, `Card` dan `AppBar` Material default tanpa tema.
- ❌ Gradien warna-warni atau glassmorphism dicampur.
- ❌ Warna/angka/bayangan ditulis langsung di file screen.
- ❌ Gambar rambu/logo resmi dari internet.

---

## 13. Checklist Visual (sebelum screenshot README)

- [ ] Light & dark mode sama-sama rapi di semua layar S1–S10.
- [ ] Bayangan tidak terpotong di tepi list/kartu.
- [ ] Option tile: kelima state terlihat berbeda tanpa melihat warna (ada ikon/teks).
- [ ] Timer berubah warna di < 5 menit dan < 1 menit.
- [ ] Error form terbaca jelas dan tombol Simpan terlihat saat keyboard terbuka.
- [ ] Empty, loading, dan error view tampil konsisten.
- [ ] Tidak ada overflow di layar kecil (360×640) dan textScale 1.3.
- [ ] Screenshot README: Beranda, Ujian (timer terlihat), Hasil (ring), Pembahasan, Bank Soal/Form, Riwayat.
