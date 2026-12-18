# Panduan pemasangan Bebras Pandai

Pengunjung masuk melalui halaman panduan. **Langsung buka** mengarah ke
`/app/#onboard` untuk melihat pengenalan aplikasi. Sebelum Flutter dimuat,
`app/web/index.html` menerjemahkan tautan ini ke rute `#/onboarding`.

Panduan pemasangan PWA menyesuaikan langkah dengan perangkat pengunjung
(Android, iPhone/iPad, atau komputer). Tombol **Buka Bebras Pandai** di
setiap panduan menuju `/app` tanpa membuka pengenalan aplikasi. Tautan
relatif mengikuti lokasi panduan saat aplikasi dipasang di subdirektori.

Tombol toko masih bertanda **Segera hadir**. Setelah aplikasi terbit, buka
`index.html`, lalu pada `#play-store` dan `#app-store` tambahkan `href` ke
halaman toko, hapus `aria-disabled="true"`, dan hapus kelas `option-soon`.
Ganti juga teks `Segera hadir` dengan keterangan singkat.

Banner di `assets/bebras-banner.png` disalin dari `app/assets/images/bebras-banner.png`.
Ikon SVG berasal dari [Google Play](https://play.google.com/store/apps)
dan [App Store di Wikimedia Commons](https://commons.wikimedia.org/wiki/File:App_Store_%28iOS%29.svg).

## Deploy bersama aplikasi

1. Siapkan konfigurasi web Firebase dan jalankan persiapan dependensi
   sesuai [panduan aplikasi](../../app/README.md#-web-dan-pwa).
2. Dari root repositori, buat build aplikasi dan sertakan halaman panduan.

   ```sh
   make -C app build_web
   ```

3. Publikasikan **isi** `app/build/web/` pada hosting HTTPS. Layani
   `index.html` sebagai panduan dan `app/index.html` sebagai aplikasi.
   Jika hosting menggunakan aturan fallback Flutter, batasi aturan itu
   ke jalur `app/` dan layani file statis lebih dulu.

Untuk mengganti build lama yang menempatkan Flutter di root, buat build
di direktori keluaran baru dengan `WEB_OUTPUT` agar artefak lama tidak
ikut dipublikasikan. Tautan lama ke `app-onboard/` menuju halaman panduan.

| Lokasi panduan | Lokasi aplikasi |
| --- | --- |
| `https://contoh.id/` | `https://contoh.id/app/` |
| `https://contoh.id/bebras-pandai/` | `https://contoh.id/bebras-pandai/app/` |

Untuk baris kedua, jalankan perintah berikut dari root repositori.

```sh
make -C app build_web WEB_ORIGIN=https://contoh.id WEB_BASE_HREF=/bebras-pandai/
```

Sajikan URL direktori dengan garis miring penutup, misalnya
`/bebras-pandai/` dan `/bebras-pandai/app/`.

## Cloudflare Workers

[Panduan pemasangan](https://bebras-pandai.ia-toki.workers.dev/) dan
[aplikasi](https://bebras-pandai.ia-toki.workers.dev/app/) tersedia di Worker
`bebras-pandai` pada subdomain akun `ia-toki.workers.dev`.

Setelah membuat build root, jalankan dari root repositori.

```sh
make -C app build_web WEB_ORIGIN=https://bebras-pandai.ia-toki.workers.dev
npx wrangler deploy --name bebras-pandai --assets app/build/web --compatibility-date 2027-01-01
```

`bebras-pandai.ia-toki.workers.dev` terdaftar di **Authorized domains** pada
Firebase Authentication.

## Coba sebelum deploy

Setelah build dan penyalinan, jalankan dari root repositori.

```sh
python3 -m http.server 8080 --directory app/build/web
```

Buka `http://localhost:8080/` untuk build root. Untuk build subdirektori,
sajikan hasil build di bawah jalur yang sama dengan `WEB_BASE_HREF`.
Uji deteksi di perangkat yang berbeda. Pastikan **Langsung buka** menampilkan
pengenalan dan **Buka Bebras Pandai** membuka aplikasi untuk pemasangan.

## Referensi menu browser

- [Chrome Android](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DAndroid&hl=id)
- [Safari iPhone](https://support.apple.com/id-id/guide/iphone/iphea86e5236/ios)
- [Chrome komputer](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DDesktop&hl=id)
- [Microsoft Edge](https://support.microsoft.com/en-us/edge/install-manage-or-uninstall-apps-in-microsoft-edge)
- [Safari di Mac](https://support.apple.com/en-gb/104996)
