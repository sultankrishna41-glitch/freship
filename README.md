# FreshSip — Katalog & Simulasi Pemesanan Minuman Non-Alkohol

> REVISI UAS: FreshSip kini dikembangkan dengan kategori API, random nonalkohol, favorit persisten, keranjang persisten, checkout simulasi, riwayat lokal, dan navigasi empat tab. Dependency baru: shared_preferences. Harga tetap simulasi deterministik berdasarkan ID. Data API dan foto: TheCocktailDB (https://www.thecocktaildb.com/api.php); key 1 hanya untuk edukasi/pengembangan, bukan izin publikasi produksi di app store.
>
> Bagian di bawah merupakan dokumentasi historis UTS. Angka pengujian, versi SDK, screenshot, dan klaim kelulusan lama BUKAN hasil verifikasi revisi UAS. Sesuai instruksi pemilik, tes otomatis tidak dibuat atau dijalankan untuk revisi UAS. Belum ada klaim lulus UAT. Detail resep dan foto memerlukan internet; favorit, keranjang dan riwayat disimpan di perangkat tanpa sinkronisasi cloud. Data dapat hilang jika data aplikasi dihapus. Instruksi bahan mengikuti bahasa API. Filter versi gratis dapat dibatasi penyedia.


> **Aplikasi Mobile Flutter untuk Ujian Tengah Semester (UTS) Praktikum Mobile Programming C**

---

## 1. Identitas Mahasiswa

- **Nama:** SULTAN KRISHNA NUGRAHA
- **NIM:** 240605110096
- **Kelas:** Mobile Programming Practikum C

---

## 2. Deskripsi & Tujuan Proyek

**FreshSip** adalah aplikasi mobile berbasis Flutter yang menyediakan katalog lengkap dan simulasi pemesanan minuman segar non-alkohol. Aplikasi ini dirancang khusus untuk memenuhi standar penilaian UTS Praktikum Mobile Programming dengan fokus pada:

1. **Pemrograman Flutter & Bahasa Dart**: Menggunakan arsitektur bersih, widget modular, dan state management lokal yang mudah dipahami.
2. **Konsumsi REST API Publik**: Mengambil data minuman non-alkohol secara langsung dari **TheCocktailDB API** menggunakan HTTP GET.
3. **Validasi HTTP Status Code**: Memastikan respon berstatus 200 OK sebelum mengurai JSON, serta menangani error timeout, jaringan, dan status server non-200.
4. **Data Modeling & JSON Parsing**: Memetakan respons JSON menjadi objek model Dart yang kuat (`DrinkSummary`, `DrinkDetail`, `IngredientItem`, `CartItem`) menggunakan konstruktor `factory fromJson`.
5. **Asynchronous Programming**: Menerapkan pola `async`/`await` secara tepat dan memanfaatkan `FutureBuilder` untuk menangani status loading, success, empty, dan error retry.
6. **Simulasi Pemesanan (Cart State)**: Menyediakan alur keranjang belanja interaktif berbasis `ChangeNotifier` (`CartService`) untuk menambah, mengubah jumlah, menghapus minuman, dan menghitung total harga pesanan.
7. **UI/UX Modern & Responsif**: Mengadopsi palet warna segar mint green (`#00B894`), warm orange (`#FFA502`), dan putih bersih dengan kartu membulat (radius 18px) serta layout yang adaptif pada berbagai ukuran layar Android.
8. **Pengujian Komprehensif**: Dilengkapi 17 unit & widget tests untuk parsing JSON, kalkulasi harga, logika keranjang, dan interaksi UI.

---

## 3. Fitur Utama Aplikasi

- **Beranda (Home Page)**:
  - Header identitas FreshSip dan pintasan keranjang belanja dengan badge kuantitas pesanan.
  - Banner promosi segar non-alkohol.
  - Shortcut bilah pencarian minuman.
  - Tombol akses cepat kategori populer (*Lemon*, *Tea*, *Punch*, *Apple*).
  - Rekomendasi minuman segar pilihan dari API menggunakan `FutureBuilder`.
  - Tombol utama menuju katalog lengkap.

- **Katalog Minuman (Drink List Page)**:
  - Grid 2-kolom responsif menampilkan daftar lengkap minuman non-alkohol.
  - Foto minuman beresolusi tinggi dengan indikator loading dan penanganan fallback error.
  - Filter chip cepat (*Semua*, *Lemon*, *Punch*, *Tea*, *Apple*, *Orange*, *Berry*).
  - Pencarian real-time berdasarkan nama minuman.
  - Badge penanda 100% Non-Alkohol pada setiap kartu.
  - Tombol cepat tambah ke keranjang langsung dari katalog.

- **Detail Resep & Minuman (Drink Detail Page)**:
  - Foto besar minuman dengan transisi header AppBar bertema.
  - Nama minuman, kategori, jenis gelas saji, dan badge non-alkohol.
  - Daftar bahan-bahan (*Ingredients*) lengkap dengan nomor urut dan takaran porsi (*Measure*).
  - Petunjuk cara pembuatan dan penyajian (*Instructions*).
  - Stepper penyesuaian jumlah porsi pesanan.
  - Tombol *Tambah ke Keranjang* interaktif yang memicu SnackBar konfirmasi.

- **Keranjang Belanja & Checkout Simulasi (Cart Page)**:
  - Tampilan *Empty State* informatif ketika keranjang masih kosong.
  - Daftar item pesanan lengkap dengan foto, nama, harga satuan, dan subtotal.
  - Kontrol jumlah porsi (+ / -) dan penghapusan item otomatis saat kuantitas 0.
  - Tombol pembersih keranjang (*Delete Sweep*) dengan dialog konfirmasi.
  - Banner penjelasan simulasi edukasi.
  - Rincian total porsi minuman dan total pembayaran simulasi.
  - Modal konfirmasi checkout simulasi lengkap dengan estimasi waktu penyajian.

---

## 4. Sumber Data & Endpoint API

Aplikasi FreshSip terhubung ke **TheCocktailDB API** (layanan publik gratis untuk pengembangan pendidikan):

- **Dokumentasi Resmi**: [https://www.thecocktaildb.com/api.php](https://www.thecocktaildb.com/api.php)

### Endpoint yang Digunakan:

1. **Daftar Minuman Non-Alkohol**:
   ```http
   GET https://www.thecocktaildb.com/api/json/v1/1/filter.php?a=Non_Alcoholic
   ```
   Mengembalikan 58 pilihan minuman non-alkohol aktif beserta ID, nama minuman, dan URL foto thumbnail.

2. **Detail Minuman Berdasarkan ID**:
   ```http
   GET https://www.thecocktaildb.com/api/json/v1/1/lookup.php?i={idDrink}
   ```
   Mengembalikan informasi detail minuman, kategori, jenis gelas, instruksi pembuatan, serta daftar pasangan bahan `strIngredient1..15` dan takaran `strMeasure1..15`.

3. **Pencarian Minuman (Fallback Server)**:
   ```http
   GET https://www.thecocktaildb.com/api/json/v1/1/search.php?s={keyword}
   ```
   *Catatan Keamanan*: Endpoint pencarian server ini divalidasi secara ketat oleh `DrinkApiService` dengan memfilter atribut `strAlcoholic == 'Non alcoholic'` agar minuman beralkohol tidak ditampilkan kepada pengguna.

---

## 5. Penjelasan Data Harga Simulasi

API TheCocktailDB murni menyediakan data resep minuman dan **tidak menyediakan data harga, inventaris stok, maupun transaksi keuangan**.

Oleh karena itu:
- Harga yang tampil di FreshSip merupakan **Data Simulasi Lokal** untuk keperluan tugas praktikum.
- Harga dihitung secara konsisten dan deterministik melalui fungsi `calculateSimulatedPrice(String idDrink)`:
  $$\text{Harga} = \text{Rp } 18.000 + ((\text{hash}(\text{idDrink}) \pmod{9}) \times 2.000)$$
  Menghasilkan variasi harga yang wajar antara **Rp 18.000** hingga **Rp 34.000**.
- Seluruh antarmuka (kartu katalog, detail, keranjang, dan dialog konfirmasi) secara transparan mencantumkan label `*simulasi` atau `*Data Harga Simulasi` untuk mematuhi etika pengolahan data.
- Tidak terdapat pembayaran riil, gateway pembayaran, atau integrasi perbankan/kartu kredit.

---

## 6. Teknologi & Dependensi

- **Flutter SDK**: Versi `3.38.7` (Channel stable)
- **Dart SDK**: Versi `3.10.7`
- **Platform Sasaran**: Android (minSdk 21, compileSdk 36, targetSdk 36)
- **Dependensi Utama** (`pubspec.yaml`):
  - `flutter`: Flutter Material Design library
  - `http: ^1.6.0`: HTTP networking client untuk REST API TheCocktailDB
  - `cupertino_icons: ^1.0.8`: Icon set tambahan
- **Dependensi Pengujian**:
  - `flutter_test`: Flutter Unit & Widget testing framework

---

## 7. Struktur Folder Proyek

```text
uts_app/
├── android/                             # Konfigurasi native Android & AndroidManifest.xml
├── build/                               # Artefak build (APK, Gradle cache)
├── lib/
│   ├── main.dart                        # Titik masuk utama aplikasi (FreshSipApp)
│   ├── model/
│   │   └── drink_model.dart             # Model data (DrinkSummary, DrinkDetail, CartItem, formatRupiah)
│   ├── service/
│   │   ├── drink_api_service.dart       # HTTP client TheCocktailDB REST API
│   │   └── cart_service.dart            # State management keranjang (ChangeNotifier singleton)
│   ├── theme/
│   │   └── freshsip_theme.dart          # Skema warna mint green, orange, typography, & CardTheme
│   ├── view/
│   │   ├── home_page.dart               # Layar beranda, banner promosi, & rekomendasi API
│   │   ├── drink_list_page.dart         # Layar katalog minuman, pencarian, & filter chip
│   │   ├── drink_detail_page.dart       # Layar rincian resep, takaran bahan, & aksi keranjang
│   │   └── cart_page.dart               # Layar keranjang belanja simulasi & checkout
│   └── widgets/
│       ├── drink_card.dart              # Komponen kartu minuman responsif
│       └── state_widgets.dart           # Komponen LoadingView, ErrorRetryView, & EmptyStateView
├── test/
│   ├── cart_service_test.dart           # Unit test logika keranjang belanja simulasi
│   ├── drink_api_service_test.dart      # Unit test HTTP client & mocking endpoint API
│   ├── drink_model_test.dart            # Unit test JSON parsing & kalkulasi harga
│   └── widget_test.dart                 # Widget test interaksi antarmuka FreshSip
├── pubspec.yaml                         # Konfigurasi dependensi proyek
└── README.md                            # Dokumentasi lengkap proyek
```

---

## 8. Persyaratan Sistem & Instalasi

Sebelum menjalankan aplikasi, pastikan perangkat telah memiliki:

1. **Flutter SDK**: Versi >= 3.20.0 (disarankan Flutter 3.38.x).
2. **Dart SDK**: Terintegrasi bersama Flutter.
3. **Android Studio** atau **VS Code** dengan ekstensi *Flutter* dan *Dart*.
4. **Android SDK** & **Android Emulator** (atau perangkat Android fisik dengan mode USB Debugging aktif).
5. **Koneksi Internet Aktif**: Diperlukan untuk mengunduh resep dan foto minuman dari TheCocktailDB API.

---

## 9. Cara Menjalankan Aplikasi Melalui VS Code

1. Buka folder `uts_app` pada VS Code:
   ```bash
   code "C:\Backup From D\Mobile Praktikum\uts sultan\uts_app"
   ```
2. Pastikan emulator Android telah dinyalakan (pilih perangkat di pojok kanan bawah VS Code).
3. Buka terminal terintegrasi di VS Code (`Ctrl + ` `).
4. Unduh dependensi proyek:
   ```bash
   flutter pub get
   ```
5. Jalankan aplikasi dengan menekan tombol **F5** (Run Without Debugging / Start Debugging) atau melalui perintah terminal:
   ```bash
   flutter run
   ```

---

## 10. Perintah CLI yang Berguna

```bash
# Mengambil seluruh dependensi package
flutter pub get

# Memeriksa kualitas kode dan linting
flutter analyze

# Menjalankan seluruh pengujian (17 tests)
flutter test

# Melakukan kompilasi APK debug untuk pengujian perangkat
flutter build apk --debug

# Memasang APK ke emulator/perangkat yang terhubung
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

---

## 11. Hasil Pengujian (Verification Report)

Aplikasi FreshSip telah melalui serangkaian pengujian otomatis dan manual secara riil:

- **Analisis Kode (`flutter analyze`)**:
  ```text
  Analyzing uts_app...
  No issues found! (ran in 1.3s)
  ```
  Status: **0 error, 0 warning, 0 issue.**

- **Pengujian Unit & Widget (`flutter test`)**:
  ```text
  00:00 +17: All tests passed!
  ```
  Status: **17 dari 17 pengujian lulus 100%**, mencakup:
  - Uji kalkulasi harga simulasi deterministik.
  - Uji pemformatan mata uang Rupiah Indonesia.
  - Uji deserialisasi JSON `DrinkSummary.fromJson` dan `DrinkDetail.fromJson`.
  - Uji ekstraksi dinamis bahan & takaran minuman `strIngredient1..15`.
  - Uji perhitungan subtotal dan kuantitas item pesanan.
  - Uji penambahan, pembaruan jumlah, pembersihan, dan mutasi state `CartService`.
  - Uji HTTP mock client untuk status sukses, server error (500), dan filter anti-alkohol.
  - Uji rendering widget antarmuka, deteksi teks beranda, empty state keranjang, dan tombol retry.

- **Kompilasi APK Debug (`flutter build apk --debug`)**:
  - File artefak: `build/app/outputs/flutter-apk/app-debug.apk`
  - Ukuran: ~64 MB
  - Status build: Berhasil tanpa error Gradle.

- **Pengujian Emulator Android (API 34 / 320x640)**:
  - Navigasi antar halaman (Home, Katalog, Detail, Keranjang) berjalan mulus.
  - Penarikan 58 data dan foto minuman non-alkohol dari TheCocktailDB berhasil.
  - Filter chip pencarian berfungsi instan.
  - State keranjang belanja bertambah dan berkurang secara akurat.
  - Dialog konfirmasi checkout simulasi muncul dengan ringkasan pesanan.
  - Bebas dari bug visual `RenderFlex overflow` pada layar sempit.

---

## 12. Keterbatasan Aplikasi & Atribusi

- **Keterbatasan API**: TheCocktailDB adalah API publik berbasis komunitas. Takaran pada beberapa resep ditulis dalam format bahasa Inggris (contoh: *oz*, *parts*, *tsp*), dan instruksi penyajian disajikan dalam bahasa Inggris sesuai data asli server.
- **Atribusi Data**: Seluruh data nama minuman, komposisi bahan, instruksi penyajian, dan foto hak ciptanya dimiliki oleh penyedia konten TheCocktailDB ([https://www.thecocktaildb.com](https://www.thecocktaildb.com)).
- **Non-Komersial**: Aplikasi ini dikembangkan murni untuk pemenuhan tugas akademik UTS Praktikum Mobile Programming C.
