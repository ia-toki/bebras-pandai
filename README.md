# 🦫 Bebras Pandai

### Repositori ini berisi kumpulan "peralatan" yang digunakan untuk menunjang [Tantangan Bebras Indonesia](#tantangan-bebras-indonesia) & [Gerakan Pandai](#gerakan-pandai)

## Aplikasi
`Bebras Pandai` adalah aplikasi yang dikembangkan oleh [IA-TOKI](https://alumni.toki.id/category/ikatan-alumni/) untuk mendukung pembelajaran *[Computational Thinking](https://www.cs.cmu.edu/~15110-s13/Wing06-ct.pdf)* supaya lebih tersebar luas ke seluruh pelosok Indonesia. 🇮🇩🇮🇩🇮🇩

<a href="https://play.google.com/apps/testing/com.toki.bebras_pandai" style="margin-left:-11px"><img alt="" src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" style="width:200px"></a><br />
<!-- <a href=''><img alt="" src="https://user-images.githubusercontent.com/24459435/172480740-d70aff84-fcb6-4f4a-bbd1-a3e2fa58f3a9.svg" style="width:165px"></a> -->


### Fitur
Ada 2 fitur yang didukung & dikembangkan di aplikasi ini
- `Lihat / Cetak Materi` : berisikan segala materi yang bisa Anda pelajari terkait `Tantangan Bebras`
- `Ikut Latihan Mingguan` : mini `Tantangan Bebras` dengan soal (`Bebras Task`) yang selalu diperbarui tiap minggunya untuk mengasah kemampuan *[Computational Thinking](https://www.cs.cmu.edu/~15110-s13/Wing06-ct.pdf)* Anda

<a><img alt="" src="docs/assets/bebras-app-demo-removebg-preview.png" style=" width:170px"></a>

### Pengembangan Perangkat Lunak

Silahkan menuju [app](app) untuk mengakses direktori utama aplikasi.

#### Struktur Direktori
```
.
├── .github              # github related script
├── app                  # main app directory
├── data                 # data for mockup, schema, etc
|   ├── ..
|   ├── materials        # materials metadata like buku bebras, podcast files, presentations, etc
│   └── question_bank    # example of Bebras Task data
├── docs                 # contains any documentation & its supporting files
|   ├── ..
│   └── assets           # image file et al. used in the documentation
└── utils                # utility tools directory
    ├── ..
    └── scripts          # any script to automate the operational
```
Kita menggunakan arsitektur *monorepo* di repositori ini. Selain `app` sebagai direktori utama, terdapat bagian-bagian lain untuk mempermudah/mengotomatisasi operasional.

#### Kontribusi

Terima kasih kepada seluruh kontributor yang telah ikut membangun **Bebras Pandai**!

<a href="https://github.com/ia-toki/bebras-pandai/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=ia-toki/bebras-pandai" alt="Kontributor Bebras Pandai" width="360" />
</a>

<br>

Ingin ikut berkontribusi? Silakan baca panduan di [CONTRIBUTING.md](docs/CONTRIBUTING.md), [SOP Pengelolaan Data](docs/SOP.md), dan [Dokumentasi Data Soal](data/README.md).

<br>

## Glosarium

### Tantangan Bebras Indonesia
tautan: https://bebras.or.id/v3/ \
<img src="https://bebras.or.id/v3/wp-content/uploads/2017/10/cropped-logo-bebras-ind-red-maskot-300x54.png" alt="Logo Bebras Indonesia" width="220" />

Tantangan Bebras Indonesia adalah kompetisi yang dilaksanakan secara online dan serentak dengan memberikan soal-soal yang telah dipersiapkan dalam [Workshop Bebras Internasional](https://www.bebras.org/workshops.html), pada <ins>periode bebras week di minggu kedua bulan November</ins>. \
Tantangan Bebras Indonesia dibagi dalam 4 kategori, yaitu:
- `siKecil`, untuk siswa SD dan yang sederajat kelas 3 atau lebih muda
- `Siaga`, untuk siswa SD dan yang sederajat kelas 4-6
- `Penggalang`, untuk siswa SMP dan yang sederajat
- `Penegak`, untuk siswa SMA dan yang sederajat

> [!NOTE]
> ##### Bagaimana cara ikut serta pada Tantangan Bebras?
> Sekolah mendaftarkan siswanya pada Biro bebras yang daftar dan kontaknya dapat diakses di http://bebras.or.id/v3/bebras-biro/

<br>

### Gerakan Pandai

<a href="https://bebras.or.id/v3/bebras-pandai/">
  <img src="https://bebras.or.id/v3/wp-content/uploads/2021/02/Bebras-PANDAI.jpg" alt="Logo Gerakan Pandai" width="220" />
</a>

Kegiatan yang dilaksanakan oleh **Bebras Indonesia** dengan dukungan [Google.org](https://www.google.org/) untuk menebarkan dan mengajarkan penguasaan *Computational Thinking* kepada **2 juta siswa**, melalui **22.000 guru** berbagai mata pelajaran di **22 daerah** di Indonesia. Selengkapnya di [bebras.or.id/v3/bebras-pandai](https://bebras.or.id/v3/bebras-pandai/).

<br>

## Lisensi
Karya ini dilisensikan di bawah [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)](LICENSE). \
[![CC BY-NC-SA 4.0](https://licensebuttons.net/i/l/by-nc-sa/transparent/99/99/99/88x31.png)](https://creativecommons.org/licenses/by-nc-sa/4.0/) \
Lihat berkas [LICENSE](LICENSE) untuk ketentuan lengkap.

<br>

## Didukung Oleh

<table>
  <tr>
    <td align="center" width="160">
      <a href="https://alumni.toki.id/">
        <img src="https://avatars.githubusercontent.com/u/11017218" alt="IA-TOKI" width="64" /><br />
        <sub><b>IA-TOKI</b></sub>
      </a>
    </td>
    <td align="center" width="160">
      <a href="https://www.kemendikdasmen.go.id/">
        <img src="https://upload.wikimedia.org/wikipedia/commons/9/9c/Logo_of_Ministry_of_Education_and_Culture_of_Republic_of_Indonesia.svg" alt="Kemendikdasmen RI" width="64" /><br />
        <sub><b>Kemendikdasmen RI</b></sub>
      </a>
    </td>
    <td align="center" width="160">
      <a href="https://www.bebras.org/">
        <img src="https://www.bebras.org/logo.png" alt="Bebras International" width="64" /><br />
        <sub><b>Bebras International</b></sub>
      </a>
    </td>
    <td align="center" width="160">
      <a href="https://www.google.org/">
        <img src="https://upload.wikimedia.org/wikipedia/commons/d/d2/Google_org_logo.svg" alt="Google.org" width="120" /><br />
        <sub><b>Google.org</b></sub>
      </a>
    </td>
  </tr>
</table>
