# 🦫 Bebras Pandai App

[![Flutter Version](https://img.shields.io/badge/Flutter-v3.41-blue.svg)](https://flutter.dev/docs)
[![Dart Version](https://img.shields.io/badge/Dart-v3.11-blue.svg)](https://flutter.dev/)
[![Generic badge](https://img.shields.io/badge/Platform-Android%2C%20iOS%2C%20Web-purple)](https://dart.dev/guides)
[![Generic badge](https://img.shields.io/badge/style-very_good_analysis-B22C89.svg)](https://pub.dev/packages/very_good_analysis)

## 📍 Implemented
- [X] Atomic Design.
- [X] Core Material Component.
- [X] Linter.
- [X] Github Actions (CI/CD).
- [X] Formatter.

## ⚡️ Getting Started
### 🎯 Architecture & Pattern

Reso coder's fllutter clean architecture

![alt text](https://i0.wp.com/resocoder.com/wp-content/uploads/2019/08/Clean-Architecture-Flutter-Diagram.png?ssl=1)

### 🧬️ State Management

Using [flutter BLoC](https://pub.dev/packages/flutter_bloc) for Business Logic Component Design Pattern.

### 🚚 How to run and build Apk
Example how to run debug development app
```shell
make init
make dev
```

Example how to run release development app
```shell
make init
make build_apk
```

### 🌐 Web dan PWA

Gunakan Flutter 3.41 atau yang lebih baru. Dari direktori `app/`, buat
`.env` dengan konfigurasi publik dari aplikasi web Firebase. Build web
menyertakan file ini sebagai aset yang dapat dibaca melalui browser.

```dotenv
APP_VERSION=V2
FIREBASE_WEB_API_KEY=
FIREBASE_WEB_APP_ID=
FIREBASE_WEB_AUTH_DOMAIN=
FIREBASE_MESSENGER_ID=
FIREBASE_PROJECT_ID=
FIREBASE_STORAGE_BUCKET=
```

```sh
flutter pub get
dart run build_runner build
make build_web
python3 -m http.server 8080 --directory build/web
```

Buka `http://localhost:8080/` untuk melihat panduan, lalu pilih **Langsung
buka situs**. Dari halaman aplikasi, pilih **Install app** di Chrome atau
Edge. Di Safari pada iPhone, pilih **Bagikan** lalu
**Tambahkan ke Layar Utama**.

Saat pertama kali membuka aplikasi, pertahankan koneksi internet sampai
unduhan awal selesai. PWA otomatis menyimpan aplikasi, Firebase SDK, pembaca
PDF, dan seluruh buku Materi. Buku dan pembaca menambah sekitar 47 MB.
Setelah itu, buka **Mode Tamu → Materi** untuk membaca buku tanpa internet,
termasuk buku yang belum pernah dibuka. Gunakan jendela biasa agar data
tetap tersimpan setelah sesi berakhir. Gambar soal dan Google Fonts disimpan
saat digunakan. Masuk dan latihan mingguan memerlukan internet.

Saat menjalankan `make build_web`, Python 3 mengunduh PDF.js dari rilis
Mozilla dan memeriksa SHA-256 sebelum mengekstraknya. Arsip disimpan di
`app/build/` untuk build berikutnya. Semua buku dalam `assets/pdfs/index.json`
harus tersedia dengan SHA-256 yang sesuai. Build menyalin buku ke
`app/data/pdfs/` dan pembaca ke `app/pdfjs/` di direktori keluaran.
`precache.json` mencantumkan keduanya. Perubahan katalog atau pembaca
memperbarui cache buku pada pemasangan berikutnya. Tautan Materi lama tetap
dapat digunakan.

Pada layar masuk, pilih **Masuk dengan Google** untuk latihan mingguan dan
fitur akun, atau **Mode Tamu** untuk mengakses materi buku Bebras publik.
Latihan mingguan, riwayat nilai, dan pengaturan akun memerlukan
login.

Untuk produksi, unggah isi `build/web/` ke hosting HTTPS. Aktifkan
penyedia Google di Firebase Authentication dan tambahkan domain hosting ke
**Authorized domains**. Panduan pemasangan tersedia di `/` dan aplikasi
tersedia di `/app/` untuk build root.
Ikuti [petunjuk deploy aplikasi dan panduan](../web/app-onboard/README.md)
untuk penempatan di root domain atau subdirektori.

### 🔑 Authentication
**Android**
1. Add your Signature SHA1 key in Bebras Pandai Firebase Project, specifically on the `Project settings` > `Android apps` ([URL](https://console.firebase.google.com/u/1/project/toki-bebras-proto/settings/general/android:com.toki.bebras_pandai)) > Add Fingerprint
    - Reference on getting the Signature SHA1 key https://www.geeksforgeeks.org/how-to-generate-sha-1-key-in-flutter/
1. Download `.env` & `google-services.json` file from Firebase storage `secret` directory \
    (ask in the group if you aren't sure how to do this, please don't download it from the project menu & renewing the key)
1. Put `.env` in this `app/` directory, and `google-services.json` inside `app/android/app/`
1. Follow the step in [this section](#-how-to-run-and-build-apk) to test it

**iOS**
1. Download `.env`, `GoogleService-Info.plist`, and `Info.plist` file from Firebase storage `secret` directory \
    (ask in the group if you aren't sure how to do this, please don't download it from the project menu & renewing the key)
1. Put `.env` in this `app/` directory, while the `*.plist` files inside `app/ios/Runner/`
1. Open finder, then go to `app/ios` directory
1. Right click `Runner.xcodeproj`, choose open with `Xcode.app`
1. Add `GoogleService-Info.plist` into the `Runner` directory inside `Xcode.app`
1. Follow the step in [this section](#-how-to-run-and-build-apk) to test it
