# Panduan pemasangan Bebras Pandai

Pengunjung masuk melalui halaman panduan. Bagian atas menampilkan tiga
pilihan: **Langsung buka** (membuka aplikasi web), **Unduh di Google Play**,
dan **Unduh di App Store**. Bagian bawah berisi langkah pemasangan PWA untuk
akses offline, sesuai perangkat yang terdeteksi (Android, iPhone/iPad, atau
komputer).

Tombol toko masih bertanda **Segera hadir**. Setelah aplikasi terbit, buka
`index.html`, lalu pada `#play-store` dan `#app-store` tambahkan `href` ke
halaman toko, hapus `aria-disabled="true"`, dan hapus kelas `option-soon`.
Ganti juga teks `Segera hadir` dengan keterangan singkat.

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
make -C app build_web WEB_BASE_HREF=/bebras-pandai/
```

Sajikan URL direktori dengan garis miring penutup, misalnya
`/bebras-pandai/` dan `/bebras-pandai/app/`.

## Cloudflare Workers

[Panduan pemasangan](https://bebras-pandai.ia-toki.workers.dev/) dan
[aplikasi](https://bebras-pandai.ia-toki.workers.dev/app/) tersedia di Worker
`bebras-pandai` pada subdomain akun `ia-toki.workers.dev`.

Setelah membuat build root, jalankan dari root repositori.

```sh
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
Uji deteksi di perangkat yang berbeda dan periksa tombol **Langsung buka
situs**. Lakukan pemasangan dari halaman aplikasi.

## Referensi menu browser

- [Chrome Android](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DAndroid&hl=id)
- [Safari iPhone](https://support.apple.com/id-id/guide/iphone/iphea86e5236/ios)
- [Chrome komputer](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DDesktop&hl=id)
- [Microsoft Edge](https://support.microsoft.com/en-us/edge/install-manage-or-uninstall-apps-in-microsoft-edge)
- [Safari di Mac](https://support.apple.com/en-gb/104996)
