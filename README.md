<div align="center">

<!-- Banner Header bertema Neon Disco -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:00b48c,35:00dcff,70:a855f7,100:ff00aa&height=210&section=header&text=Disco%20Dance%20Floor%203D&fontSize=48&fontColor=ffffff&animation=fadeIn&fontAlignY=38&desc=Simulasi%20Lantai%20Disko%20%26%2012%20Penari%203D%20Interaktif%20Berbasis%20Webcam%20%26%20Minim&descAlignY=63&descSize=15" width="100%" alt="Disco Dance Floor 3D Banner" />

<br />

<!-- Badges -->
![Processing](https://img.shields.io/badge/Processing-P3D-006699?style=for-the-badge&logo=processingfoundation&logoColor=white)
![Java](https://img.shields.io/badge/Language-Java%20%2F%20PDE-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Audio](https://img.shields.io/badge/Audio-Minim%20FFT-00B48C?style=for-the-badge&logo=audiomack&logoColor=white)
![Webcam](https://img.shields.io/badge/Tracking-Webcam%2030%20FPS-FF00AA?style=for-the-badge&logo=webrtc&logoColor=white)
![Performance](https://img.shields.io/badge/Render-Stabil%2060%20FPS-00E676?style=for-the-badge&logo=speedtest&logoColor=black)
![Testing](https://img.shields.io/badge/Black--Box%20Test-9%2F9%20(100%25)-FFD200?style=for-the-badge&logo=checkmarx&logoColor=black)

<br />

**Tugas PBL — Kelompok 1 | Fakultas Ilmu Komputer, Universitas Pamulang**  
*Pengembangan Simulasi Lantai Disko 3D Interaktif Tanpa Sensor Eksternal (Kinect/IoT)*

<p>
  <a href="#-tentang-proyek">Tentang</a> •
  <a href="#-fitur-utama">Fitur Utama</a> •
  <a href="#-arsitektur--alur-kerja">Arsitektur</a> •
  <a href="#-dokumentasi-hasil">Dokumentasi</a> •
  <a href="#-pengujian--performa">Pengujian</a> •
  <a href="#-kontrol-interaktif">Kontrol</a> •
  <a href="#-cara-menjalankan">Instalasi</a> •
  <a href="#-struktur-tim">Struktur Tim</a>
</p>

</div>

---

## 🎯 Tentang Proyek

**Disco Dance Floor 3D** adalah aplikasi grafika komputer interaktif berbasis **Processing (P3D)** yang memadukan **analisis sinyal audio waktu nyata** dengan **pelacakan gerak tubuh berbasis kamera web standar**.

Umumnya, simulasi lantai disko interaktif 3D bergantung pada sensor kedalaman eksternal yang mahal (seperti *Microsoft Kinect* atau modul IoT) serta rentan mengalami penurunan *frame rate* (*lag*) dan cacat pemotongan geometri (*depth-buffer clipping*) saat merender banyak objek 3D secara bersamaan. Proyek ini mengatasi kedua kendala tersebut dengan:

- 🎥 **Pelacakan Kamera Web 3 Zona Dinamis** (selisih antarbingkai + filter warna kulit RGB) sebagai pengganti sensor Kinect.
- 🎵 **Analisis Audio Minim** (spektrum frekuensi *Fast Fourier Transform / FFT* 8 pita & amplitudo gelombang suara) pada lantai disko 8×8 bermode warna HSB.
- ⚡ **Optimasi Penyangga Luar Layar Ganda (`PGraphics`)**, *depth sorting*, *billboarding*, dan interpolasi `lerp()` sehingga animasi berjalan **stabil di 60 FPS** meskipun masukan kamera berjalan di 30 FPS.

> [!TIP]
> Proyek ini merupakan pengembangan lanjutan dari referensi *Processing 2: Creative Coding Hotshot* (Nikolaus Gradwohl, 2013) dengan pembaruan besar pada pencahayaan HSB multi-mode, bola disko 3D bersorot sinar, *auto-scan playlist* folder `data/`, dan kontrol 12 penari tanpa perangkat Kinect.

---

## ✨ Fitur Utama

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🕺 12 Penari 3D Sinkron</h3>
      <p>Formasi matriks zig-zag <b>4×3</b> dengan variasi tinggi alami (skala <code>0.95–1.08</code>) dan warna neon HSB berbeda. Meniru angkatan tangan kiri/kanan, miring badan, goyangan pinggul, jongkok, hingga melompat secara halus.</p>
    </td>
    <td width="50%" valign="top">
      <h3>🌈 Lantai Disko 8×8 (3 Mode HSB)</h3>
      <p>64 ubin lantai interaktif dalam tekstur <code>floorTex</code> (640×640 px) dengan 3 mode: <b>Ketukan Warna Otomatis</b>, <b>Equalizer FFT 8 Pita</b>, dan <b>Gelombang Audio</b> yang reaktif terhadap irama musik & energi gerak.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>📹 Pelacakan Webcam 3 Zona + Kerangka</h3>
      <p>Tanpa Kinect/IoT! Cukup kamera web <code>320×240</code> (30 FPS). Menampilkan <i>mirror video</i> dengan kerangka tubuh (<i>skeleton</i>) yang berubah dari <b>Kuning Emas</b> (diam terkunci) menjadi <b>Hijau Neon</b> saat aktif menari.</p>
    </td>
    <td width="50%" valign="top">
      <h3>🪩 Bola Disko 3D & 8 Sorot Sinar</h3>
      <p>Bola disko gantung di pusat panggung (<code>z = 240</code>) dengan efek kilauan cermin <code>sin()</code> dan 8 sorot sinar transparan yang kecepatannya meningkat mengikuti <code>totalEnergy</code> serta dentuman audio.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🎶 Auto-Scan Playlist Folder <code>data/</code></h3>
      <p>Memindai otomatis seluruh file <code>.mp3</code> dan <code>.wav</code> di folder <code>data/</code> menggunakan <code>java.io.File</code> lalu menampilkannya sebagai tombol UI interaktif tanpa perlu mengedit file <code>playlist.txt</code> manual.</p>
    </td>
    <td width="50%" valign="top">
      <h3>⚡ Optimasi Anti-Lag Stabil 60 FPS</h3>
      <p>Memisahkan siklus kamera (30 FPS) dan render layar (60 FPS) dengan <code>PGraphics</code> ganda (<code>floorTex</code> & <code>dancerSprite</code>), pengurutan kedalaman (<i>depth sorting</i>), <i>billboarding</i>, dan penghalusan <code>lerp()</code>.</p>
    </td>
  </tr>
</table>

---

## 🏗️ Arsitektur & Alur Kerja

### 1. Diagram Alir Sistem (`setup()` & `draw()`)

```mermaid
flowchart TD
    A([Mulai Program]) --> B["setup(): Inisialisasi P3D (1024×720, 60 FPS)<br/>& PGraphics (floorTex 640×640, dancerSprite 140×140)"]
    B --> C["Susun Formasi 12 Penari Zig-Zag 4×3<br/>& Inisialisasi Sendi Kerangka"]
    C --> D["Inisialisasi Minim & Pindai Otomatis<br/>Folder 'data/' (.mp3 / .wav)"]
    D --> E["Acak Warna Awal Lantai 8×8 (Mode 0)"]
    E --> F{"Bingkai Kamera Baru?<br/>(newFrameAvailable - 30 FPS)"}

    F -- Ya --> G["Selisih Bingkai (>120) & Filter Warna Kulit<br/>3 Zona Dinamis (Kalibrasi + Hitung totalEnergy)"]
    F -- Tidak (Lewati) --> H
    G --> H["Penghalusan Pose & Sendi dengan lerp(0.45–0.5)<br/>(Interpolasi Halus 60 FPS)"]

    H --> I["Analisis Audio Minim<br/>Mode 0 Ketukan / Mode 1 FFT / Mode 2 Gelombang → floorTex"]
    I --> J["Render Panggung 3D (Rotasi 360°):<br/>Lantai floorTex + Depth Sorting & Billboarding 12 Penari + Bola Disko"]
    J --> K["Render Antarmuka 2D (DISABLE_DEPTH_TEST):<br/>Cermin Kamera + Kerangka + Bar Energi + Status + Menu Lagu"]
    K --> L{"Aplikasi Ditutup?"}
    L -- Tidak --> F
    L -- Ya --> M(["stop(): Tutup Audio & Minim → Selesai"])
```

### 2. Pembagian Tiga Zona Deteksi Kamera (`320×240 px`)

Sistem membagi area kamera secara dinamis mengikuti posisi horizontal kepala pengguna (`±52 px` dari pusat kepala) dengan loncatan pemindaian 3 piksel (`x += 3, y += 3`) agar ringan di CPU:

| Zona Kamera (Tampilan Cermin) | Batas Area | Parameter yang Dideteksi | Aksi pada 12 Penari 3D |
| :--- | :--- | :--- | :--- |
| **Zona Kiri** | `x > bodyMaxX` (raw) | Gerakan piksel di luar bahu kiri | Rentangan (`targetLeftArmX`) & angkatan (`targetLeftArmY`) lengan kiri |
| **Zona Tengah** | `bodyMinX ≤ x ≤ bodyMaxX` | Wajah (warna kulit `r>g>b`, `y < 0.55 H`) & batang tubuh | Miring (`targetLeanX`), goyang pinggul (`targetHipSway`), jongkok (`deltaY > 12`), lompat (`deltaY < -14`) |
| **Zona Kanan** | `x < bodyMinX` (raw) | Gerakan piksel di luar bahu kanan | Rentangan (`targetRightArmX`) & angkatan (`targetRightArmY`) lengan kanan |

### 3. Spesifikasi Teknologi & Pustaka

<table>
  <thead>
    <tr>
      <th>Komponen</th>
      <th>Pustaka / Fungsi Utama</th>
      <th>Spesifikasi Teknis</th>
      <th>Fungsi Utama dalam Sistem</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><b>Kanvas Utama & Grafis 3D</b></td>
      <td><code>size(1024, 720, P3D)</code>, <code>frameRate(60)</code></td>
      <td>Resolusi 1024×720 px, target 60 FPS</td>
      <td>Merender panggung 3D, rotasi sudut pandang 360°, dan antarmuka 2D.</td>
    </tr>
    <tr>
      <td><b>Akuisisi Video Webcam</b></td>
      <td><code>processing.video.Capture</code>, <code>captureEvent()</code></td>
      <td>Resolusi 320×240 px, laju 30 FPS</td>
      <td>Menangkap citra pengguna waktu nyata untuk deteksi wajah, badan, dan tangan.</td>
    </tr>
    <tr>
      <td><b>Pemutar & Analisis Audio</b></td>
      <td><code>ddf.minim.Minim</code>, <code>AudioPlayer</code>, <code>FFT</code></td>
      <td>Buffer 1024 sampel, <code>logAverages(11, 1)</code></td>
      <td>Memutar berkas <code>.mp3/.wav</code>, mengekstrak spektrum FFT 8 pita & amplitudo gelombang.</td>
    </tr>
    <tr>
      <td><b>Pemindai Playlist Otomatis</b></td>
      <td><code>java.io.File</code>, <code>java.util.ArrayList</code></td>
      <td>Pembacaan direktori <code>dataPath("")</code></td>
      <td>Memindai berkas audio secara dinamis tanpa penulisan manual pada berkas teks.</td>
    </tr>
    <tr>
      <td><b>Penyangga Luar Layar 2D</b></td>
      <td><code>PGraphics</code> (<code>floorTex</code>, <code>dancerSprite</code>)</td>
      <td><code>floorTex</code> 640×640 px, <code>dancerSprite</code> 140×140 px</td>
      <td>Menyimpan tekstur ubin lantai dan siluet penari di memori 2D agar bebas tersendat.</td>
    </tr>
  </tbody>
</table>

---

## 📸 Dokumentasi Hasil

> [!NOTE]
> Simpan hasil tangkapan layar aplikasi Anda ke dalam folder `docs/images/` sesuai nama berkas di bawah agar seluruh gambar dokumentasi tampil otomatis di halaman GitHub.

### 1. Tampilan Utama & Sinkronisasi Gerak

<table>
  <tr>
    <td align="center" width="50%">
      <img src="images/tampilan-utama.png" alt="Tampilan Utama Aplikasi" width="100%" />
      <br />
      <b>Gambar 1. Antarmuka Utama & Playlist Otomatis</b><br />
      <sub>Kamera cermin (360×270 px) dengan kerangka <b>kuning emas</b> (<code>DIAM TERKUNCI</code>), bilah energi biru toska, panggung 3D 8×8, bola disko, dan menu pilihan lagu otomatis.</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/images/sinkronisasi-gerak.png" alt="Sinkronisasi Gerak 12 Penari" width="100%" />
      <br />
      <b>Gambar 2. Uji Sinkronisasi Kerangka & 12 Penari 3D</b><br />
      <sub>Kerangka berubah menjadi <b>hijau neon</b> (<code>Tangan & Tubuh Sinkron!</code>) saat pengguna bergerak; seluruh 12 penari meniru pose secara serempak tanpa pemotongan tepi.</sub>
    </td>
  </tr>
</table>

### 2. Perbandingan Tiga Mode Visualisasi Lantai Disko

<table>
  <tr>
    <td align="center" width="33%">
      <img src="images/mode-0-beat.png" alt="Mode 0 Ketukan Warna-Warni" width="100%" />
      <br />
      <b>Mode 0 — Ketukan Warna</b> (<code>Tombol 1</code>)<br />
      <sub>Pola warna acak HSB di 64 ubin dengan kecepatan kedip dinamis (450 ms → 150 ms) mengikuti <code>totalEnergy</code>.</sub>
    </td>
    <td align="center" width="33%">
      <img src="images/mode-1-fft.png" alt="Mode 1 Equalizer FFT" width="100%" />
      <br />
      <b>Mode 1 — Equalizer FFT</b> (<code>Tombol 2</code>)<br />
      <sub>Memetakan 8 pita frekuensi audio (bass ke treble) ke batang lampu vertikal dengan efek pendar redup (<code>× 0.75</code>).</sub>
    </td>
    <td align="center" width="33%">
      <img src="images/mode-2-wave.png" alt="Mode 2 Gelombang Audio" width="100%" />
      <br />
      <b>Mode 2 — Gelombang Audio</b> (<code>Tombol 3</code>)<br />
      <sub>Visualisasi amplitudo sinyal <code>song.mix.get()</code> berbentuk garis gelombang cahaya yang meliuk (<code>× 0.72</code>).</sub>
    </td>
  </tr>
</table>

---

## 📊 Pengujian & Performa

### 1. Evaluasi Performa & Kebaruan Terhadap Referensi

<table>
  <thead>
    <tr>
      <th>Aspek Evaluasi</th>
      <th>Purwarupa Awal<br />(Sebelum Optimasi)</th>
      <th>Referensi Buku Panduan<br />(Gradwohl, 2013)</th>
      <th>Pengembangan Kelompok 1<br />(Versi Final)</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><b>Laju Bingkai (FPS)</b></td>
      <td>Tidak stabil (22–35 FPS, tersendat saat rotasi)</td>
      <td>30–60 FPS (bergantung beban sensor Kinect)</td>
      <td>✅ <b>Stabil 60 FPS</b> (masukan kamera 30 FPS)</td>
    </tr>
    <tr>
      <td><b>Warna & Pola Lantai (8×8)</b></td>
      <td>1 mode warna acak statis</td>
      <td>Ubin statis satu warna (merah) + pendar susulan</td>
      <td>✅ <b>3 mode HSB dinamis</b> (Ketukan, FFT, Gelombang)</td>
    </tr>
    <tr>
      <td><b>Efek Pencahayaan Atas</b></td>
      <td>Belum tersedia</td>
      <td>Belum ada bola disko (saran pengembangan)</td>
      <td>✅ <b>Bola disko 3D gantung</b> + 8 sorot sinar & kilau <code>sin()</code></td>
    </tr>
    <tr>
      <td><b>Sistem Daftar Putar</b></td>
      <td>Tertanam tetap 1 berkas lagu</td>
      <td>Manual lewat berkas teks <code>playlist.txt</code></td>
      <td>✅ <b>Pindai otomatis</b> folder <code>data/</code> + tombol UI interaktif</td>
    </tr>
    <tr>
      <td><b>Sensor Pelacakan Penari</b></td>
      <td>Kamera web tanpa zona (bergetar)</td>
      <td>Wajib Microsoft Kinect + SimpleOpenNI</td>
      <td>✅ <b>Webcam standar</b> (320×240) 3 zona + filter warna kulit</td>
    </tr>
    <tr>
      <td><b>Optimasi Grafis 3D</b></td>
      <td>36 penari vektor langsung di P3D (terpotong)</td>
      <td><code>PGraphics</code> hanya untuk lantai; penari garis 3D</td>
      <td>✅ <b><code>PGraphics</code> ganda</b> (<code>floorTex</code> & <code>dancerSprite</code>), <i>depth sorting</i> & <code>lerp()</code></td>
    </tr>
  </tbody>
</table>

### 2. Hasil Pengujian Fungsional (*Black-Box Testing* — 100% Berhasil)

<details open>
<summary><b>Klik untuk melihat rincian 9 skenario pengujian fungsional (9/9 Lulus)</b></summary>

<br />

| No. | Skenario Pengujian | Aksi Pengguna | Hasil yang Diharapkan | Status |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Pemilihan Lagu Daftar Putar | Klik tombol judul lagu di panel kanan | Lagu diputar berulang, tombol menjadi hijau toska, lantai otomatis masuk Mode 1 (FFT). | ✅ Berhasil |
| 2 | Mode Lantai 0 (Ketukan Warna) | Tekan tombol <kbd>1</kbd> | Lantai berubah ke pola warna acak HSB dengan kecepatan kedip mengikuti `totalEnergy`. | ✅ Berhasil |
| 3 | Mode Lantai 1 (Equalizer FFT) | Tekan tombol <kbd>2</kbd> saat musik aktif | Lantai menampilkan batang penyeimbang 8 pita frekuensi dengan efek pendar susulan. | ✅ Berhasil |
| 4 | Mode Lantai 2 (Gelombang) | Tekan tombol <kbd>3</kbd> saat musik aktif | Lantai membentuk garis gelombang amplitudo audio yang meliuk waktu nyata. | ✅ Berhasil |
| 5 | Jeda / Lanjut Musik | Tekan <kbd>M</kbd> atau klik lagu aktif | Musik terjeda/berlanjut dan ikon status (`▶` / `❚❚`) pada tombol diperbarui. | ✅ Berhasil |
| 6 | Hentikan Musik | Klik tombol merah **Hentikan Lagu** | Audio berhenti dan ditutup dari memori; lantai kembali ke Mode 0 otomatis. | ✅ Berhasil |
| 7 | Kalibrasi Ulang Posisi Tegak | Tekan <kbd>SPASI</kbd> atau <kbd>R</kbd> | Patokan titik kepala di-reset (`neutralHead = -1`) dan 12 penari kembali tegak netral. | ✅ Berhasil |
| 8 | Rotasi Panggung 3D 360° | Klik & geser (*drag*) mouse di panggung | Sudut pandang (`rotX`, `rotZ`) berputar 360° sementara penari tetap menghadap kamera. | ✅ Berhasil |
| 9 | Pelacakan Gerak 3 Zona | Gerakkan tangan, miring, jongkok, lompat | Kerangka berubah hijau neon, bilah energi naik, dan 12 penari meniru seluruh variasi pose. | ✅ Berhasil |

</details>

---

## 🎮 Kontrol Interaktif

| Input | Aksi | Keterangan |
| :--- | :--- | :--- |
| <kbd>1</kbd> | Mode 0 — Ketukan Warna | Mengacak 64 ubin HSB sesuai energi joget |
| <kbd>2</kbd> | Mode 1 — Equalizer FFT | Visualisasi 8 pita frekuensi audio *(saat musik aktif)* |
| <kbd>3</kbd> | Mode 2 — Gelombang Audio | Visualisasi gelombang suara *(saat musik aktif)* |
| <kbd>M</kbd> | Play / Pause Musik | Menjeda atau melanjutkan lagu yang sedang diputar |
| <kbd>SPASI</kbd> / <kbd>R</kbd> | Kalibrasi Ulang | Mengatur ulang posisi patokan berdiri tegak & pose penari |
| 🖱️ **Klik Tombol Lagu** | Pilih / Pause Lagu | Memutar lagu dari folder `data/` atau klik lagi untuk pause |
| 🖱️ **Drag di Panggung** | Rotasi Kamera 360° | Memutar sudut pandang panggung 3D (`rotX` & `rotZ`) |

---

## 📂 Struktur Proyek

```text
Kelompok_1_Uas_pak_fajar/
├── Kelompok_1_Uas_pak_fajar.pde        # Kode sumber utama Processing (P3D, Webcam, Minim, UI)
├── README.md                           # Dokumentasi proyek GitHub
├── data/                               # Folder playlist audio (dipindai otomatis saat startup)
│   ├── Jennifer Lopez - On The Floor ft. Pitbull.mp3
│   └── Trigger the fever (Bonus Track).mp3
└── docs/                               # (Opsional) Aset gambar dokumentasi README
    └── images/
        ├── tampilan-utama.png
        ├── sinkronisasi-gerak.png
        ├── mode-0-beat.png
        ├── mode-1-fft.png
        └── mode-2-wave.png
```

---

## 🚀 Cara Menjalankan

### Prasyarat
1. **Processing 4.x** — Unduh di [processing.org](https://processing.org/download).
2. **Webcam** (bawaan laptop atau USB eksternal).
3. **Library Processing** (instal melalui menu `Sketch` → `Import Library...` → `Manage Libraries...`):
   - **Video** (*Processing Foundation*) — `processing.video.*`
   - **Minim** (*Damien Di Fede*) — `ddf.minim.*`

### Langkah Menjalankan
1. **Clone atau unduh** repositori ini:
   ```bash
   git clone https://github.com/Asnaqonita/Project-Disco-Dance-Floor-1.git
   ```
2. Buka berkas `Kelompok_1_Uas_pak_fajar.pde` menggunakan aplikasi **Processing**.
3. *(Opsional)* Tambahkan lagu favorit Anda berformat `.mp3` atau `.wav` ke dalam folder `data/` (maksimal 6 lagu pertama ditampilkan di panel UI).
4. Klik tombol **Run (▶)** atau tekan <kbd>Ctrl</kbd> + <kbd>R</kbd>.
5. Berdiri tenang sejenak di depan kamera hingga kalibrasi otomatis selesai, pilih lagu di panel kanan, dan mulai bergerak!

> [!IMPORTANT]
> **Tips Akurasi Pelacakan:** Gunakan ruangan dengan pencahayaan merata, hindari latar belakang yang bergerak atau benda berwarna menyerupai kulit (`R > G > B`), dan tekan <kbd>SPASI</kbd> apabila ingin mengkalibrasi ulang posisi tegak.

---

## ⚠️ Keterbatasan & Saran Pengembangan

- **Keterbatasan Saat Ini:** Deteksi gerak berbasis selisih antarbingkai dan segmentasi warna kulit RGB masih sensitif terhadap perubahan cahaya drastis, objek/pakaian berwarna kulit, serta pergerakan orang lain di latar belakang.
- **Saran Pengembangan Selanjutnya:**
  1. Integrasi model *pose estimation* ringan berbasis *machine learning* (seperti **MediaPipe** atau **OpenCV**) untuk akurasi sendi yang lebih tangguh di segala pencahayaan.
  2. Penambahan efek transisi audio halus (*crossfade*) antarlagu pada daftar putar.
  3. Integrasi protokol komunikasi serial atau **DMX512** untuk menghubungkan lantai disko virtual dengan tata cahaya panggung fisik secara waktu nyata.

---

## 👥 Struktur Tim

<table>
  <thead>
    <tr>
      <th align="center">No.</th>
      <th>Nama Anggota</th>
      <th>NIM</th>
      <th>Peran & Tanggung Jawab</th>
      <th align="center">GitHub</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center">1</td>
      <td><b>Asna Qonita</b></td>
      <td><code>2507411013</code></td>
      <td><b>Ketua Kelompok / Lead Developer</b> — Arsitektur sistem, optimasi <code>PGraphics</code> 60 FPS & integrasi modul</td>
      <td align="center"><a href="https://github.com/">@username1</a></td>
    </tr>
    <tr>
      <td align="center">2</td>
      <td><b>Reyfan Okta Firdaus</b></td>
      <td><code>2507411080 </code></td>
      <td><b>Audio & Visualisasi 3D</b> — Implementasi Minim FFT, 3 mode lantai HSB, bola disko 3D & auto-scan playlist</td>
      <td align="center"><a href="https://github.com/">@username2</a></td>
    </tr>
    <tr>
      <td align="center">3</td>
      <td><b>Gabriel Halomoan Reyvanka </b></td>
      <td><code>2407411034</code></td>
      <td><b>Webcam Tracking & Animasi Penari</b> — Pelacakan gerak 3 zona, filter warna kulit RGB, kerangka tubuh & sinkronisasi 12 penari 3D</td>
      <td align="center"><a href="https://github.com/">@username3</a></td>
    </tr>
    <tr>
      <td align="center">4</td>
      <td><b>Chelsea Glorya Sijabat</b></td>
      <td><code>2507411048</code></td>
      <td><b>UI/UX, Pengujian & Dokumentasi</b> — Desain antarmuka interaktif, pengujian <i>Black-Box</i>, evaluasi performa & penyusunan laporan</td>
      <td align="center"><a href="https://github.com/">@username4</a></td>
    </tr>
  </tbody>
</table>

---

## 📚 Referensi Utama

1. N. Gradwohl, *Processing 2: Creative Coding Hotshot*. Birmingham, U.K.: Packt Publishing Ltd., 2013.
2. D. Di Fede, *Minim: An Audio Library for Processing*. [Online]. Available: http://code.compartmental.net/tools/minim/
3. C. Reas and B. Fry, *Processing: A Programming Handbook for Visual Designers and Artists*, 2nd ed. MIT Press, 2014.
4. D. Shiffman, *Learning Processing: A Beginner's Guide to Programming Images, Animation, and Interaction*, 2nd ed. Morgan Kaufmann, 2015.

---

<div align="center">

<sub>Dibuat dengan 💙 oleh <b>Kelompok 1</b></sub>

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:ff00aa,50:00dcff,100:00b48c&height=90&section=footer" width="100%" />

</div>
