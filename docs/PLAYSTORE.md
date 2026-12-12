# Panduan Publikasi SimTeori ke Google Play

Panduan ini melengkapi `README.md`. Semua langkah di bawah dilakukan sekali;
setelah aplikasi terpasang di Play Console, pembaruan hanya perlu menaikkan
versi dan mengunggah AAB baru.

> Catatan kebijakan: Google Play dapat berubah. Selalu cek Play Console untuk
> persyaratan terbaru. Akun pengembang personal baru umumnya wajib melewati
> **closed testing dengan minimal 12 tester selama 14 hari** sebelum dapat
> mengajukan produksi.

## 1. Prasyarat

1. Akun **Google Play Console** terverifikasi (biaya sekali daftar).
2. Flutter 3.50+ dan Android SDK 36 (sudah terpasang di mesin ini).
3. Nama, email, dan link kebijakan privasi yang aktif.
4. Upload keystore (dibuat di langkah 2). **Simpan baik-baik**; keystore yang
   hilang tidak bisa dipakai untuk memperbarui aplikasi yang sama.
5. Target API level sesuai kebijakan Play (aplikasi ini memakai target SDK
   bawaan Flutter 3.50; cek Play Console saat rilis).

## 2. Membuat upload keystore

Jalankan dari root proyek:

```powershell
keytool -genkeypair -v -keystore android/upload-keystore.jks ^
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Isi password dan data identitas saat diminta. Lalu buat
`android/key.properties` (**jangan commit file ini**):

```properties
storePassword=<password keystore>
keyPassword=<password key>
keyAlias=upload
storeFile=upload-keystore.jks
```

`android/app/build.gradle.kts` sudah membaca file tersebut secara otomatis.
`.gitignore` sudah mengecualikan `android/key.properties` dan file `*.jks`.

Backup `upload-keystore.jks` dan password di tempat aman (password manager /
penyimpanan terenkripsi).

## 3. Build AAB dan APK

```bash
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
flutter build apk --release
```

- AAB: `build/app/outputs/bundle/release/app-release.aab`
- APK: `build/app/outputs/flutter-apk/app-release.apk`

Tanpa `key.properties`, build release memakai debug key. Itu cukup untuk uji
di HP, tetapi **tidak boleh** diunggah ke Play Store.

## 4. Membuat aplikasi di Play Console

1. **Create app**: nama `SimTeori`, bahasa default Indonesia, aplikasi gratis,
   kategori **Education** (atau Books & Reference).
2. **App content**:
   - Privacy policy: unggah `docs/privacy-policy.html` ke GitHub Pages (atau
     hosting statis lain), lalu tempel URL-nya.
   - Ads: **No ads**.
   - Content rating: isi kuesioner; aplikasi edukasi tanpa konten sensitif.
   - Target audience: pilih kelompok usia yang sesuai (mis. 13+).
   - Data safety: **tidak ada data yang dikumpulkan/dibagikan**.
   - Government apps / financial features / health: tidak berlaku.
3. **Store listing**:
   - Nama, deskripsi singkat, dan deskripsi lengkap: lihat
     `docs/store-listing.md`.
   - Icon 512×512: `assets/branding/play_store_icon_512.png`.
   - Feature graphic 1024×500: `assets/branding/feature_graphic.png`.
   - Screenshot ponsel minimal 2 (disarankan 6): ambil dari aplikasi di
     perangkat, simpan ke `docs/screenshots/`.
   - Kategori aplikasi, tag, dan informasi kontak.
4. **Testing**:
   - Upload AAB ke **Internal testing** atau **Closed testing**.
   - Untuk akun personal baru, jalankan closed testing 12 tester selama 14 hari.
   - Perbaiki masukan, lalu ajukan **Production**.

## 5. Menaikkan versi untuk pembaruan

Ubah di `pubspec.yaml`:

```yaml
version: 1.0.1+2
```

`1.0.1` = versionName, `2` = versionCode (harus selalu naik). Build ulang AAB,
unggah ke Play Console, isi release notes, lalu ajukan review.

## 6. Checklist sebelum submit

- [ ] `flutter analyze` bersih.
- [ ] `flutter test` hijau.
- [ ] AAB ditandatangani upload keystore, bukan debug key.
- [ ] Ikon 512, feature graphic, dan minimal 2 screenshot siap.
- [ ] Kebijakan privasi punya URL publik.
- [ ] Data safety: tidak ada data dikumpulkan.
- [ ] Konten rating sudah diisi.
- [ ] Email kontak pengembang aktif.
- [ ] Uji install dari internal testing di perangkat fisik.
- [ ] Backup keystore + password.

## 7. Setelah rilis

- Balas ulasan pengguna dan pantau crash di Play Console.
- Jangan pernah mengganti `applicationId` (`com.simteori.app`); Play Store
  menganggapnya aplikasi baru.
- Simpan keystore selama aplikasi masih dipublikasikan.
