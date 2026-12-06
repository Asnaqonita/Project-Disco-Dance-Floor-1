// ============================================================================
// TUGAS PBL KELOMPOK 1 - SIMULASI LANTAI DISKO & PENARI 3D INTERAKTIF
// ============================================================================
// Cara kerja program secara singkat:
// 1. Membaca webcam untuk mendeteksi posisi wajah (warna kulit) dan gerakan tangan/badan.
// 2. Menggambar kerangka tubuh (skeleton) di atas layar kamera.
// 3. Memutar musik dari folder 'data' dan membaca ketukan lagu (FFT/Gelombang).
// 4. Menggerakkan 12 penari 3D dan lampu lantai disko mengikuti gerakan kita & musik.
// ============================================================================

// --- 1. MEMANGGIL LIBRARY (ALAT BANTU TAMBAHAN) ---
import processing.video.*;          // Alat untuk menyalakan dan mengambil gambar dari webcam
import ddf.minim.*;                 // Alat utama untuk memutar musik/audio (Minim)
import ddf.minim.analysis.*;        // Alat untuk menganalisis frekuensi musik (bass/treble/FFT)
import ddf.minim.effects.*;         // Alat efek suara tambahan dari Minim
import ddf.minim.signals.*;         // Alat sinyal audio dari Minim
import ddf.minim.spi.*;             // Alat sistem internal Minim
import ddf.minim.ugens.*;           // Alat generator suara dari Minim
import java.io.File;                // Alat bawaan Java untuk membaca folder dan file di komputer
import java.util.ArrayList;         // Alat bawaan Java untuk membuat daftar (list) judul lagu

// --- 2. VARIABEL KAMERA & PELACAKAN GERAKAN (VIDEO TRACKING) ---
Capture cam;                        // Objek untuk menampung video live dari kamera webcam
PImage prevFrame;                   // Menyimpan gambar kamera 1 frame sebelumnya (untuk dibandingkan agar tahu bagian mana yang bergerak)
boolean camInitialized = false;     // Penanda apakah kamera sudah dinyalakan atau belum
boolean newFrameAvailable = false;  // Penanda apakah kamera baru saja selesai memotret gambar baru
int camWarmupFrames = 0;            // Penghitung waktu pemanasan kamera (30 frame pertama dilewati agar cahaya kamera stabil dulu)

// --- 3. VARIABEL MUSIK & VISUALIZER LANTAI (MINIM) ---
Minim minim;                        // Mesin utama pemutar audio Minim
AudioPlayer song;                   // Menyimpan lagu yang sedang diputar saat ini
FFT fft;                            // Alat pendeteksi kekuatan frekuensi nada (untuk mode Equalizer lantai)
ArrayList<String> songFiles = new ArrayList<String>(); // Daftar semua nama file lagu (.mp3/.wav) yang ditemukan di folder 'data'
int selectedSongIdx = -1;           // Nomor urut lagu yang sedang dipilih (-1 artinya belum ada lagu yang dipilih)
boolean hasMusic = false;           // Penanda apakah sedang ada musik yang aktif dipilih atau tidak
int floorMode = 0;                  // Mode lampu lantai: 0 = Beat Warna-Warni Otomatis, 1 = Equalizer FFT Audio, 2 = Gelombang Audio
int[][] tileBrightness = new int[8][8]; // Menyimpan tingkat keterangan cahaya (0-255) untuk masing-masing 8x8 kotak lantai disko

// Koordinat & ukuran kotak Menu Pilihan Lagu di sebelah kanan layar
float menuX = 680;                  // Posisi kiri menu lagu (X)
float menuY = 115;                  // Posisi atas menu lagu (Y)
float menuW = 310;                  // Lebar tombol lagu
float btnH = 34;                    // Tinggi satu tombol lagu
float btnGap = 8;                   // Jarak celah antar tombol lagu

// --- 4. VARIABEL LANTAI DISKO & KANVAS ANTI-LAG (CACHE GRAPHICS) ---
int cols = 8;                       // Jumlah kolom kotak lantai disko (8 kotak ke samping)
int rows = 8;                       // Jumlah baris kotak lantai disko (8 kotak ke belakang)
int tileSize = 80;                  // Ukuran panjang & lebar tiap kotak lantai (80 pixel)
int lastBeatTime = 0;               // Mencatat waktu terakhir kali lampu lantai berganti warna (dalam milidetik)
color[][] floorColors;              // Menyimpan warna masing-masing kotak lantai (8x8)
PGraphics floorTex;                 // Kanvas gambar 2D sementara untuk menggambar lantai (supaya saat ditampilkan di 3D tidak berat/lag)
PGraphics dancerSprite;             // Kanvas gambar 2D sementara untuk menggambar sosok penari

// --- 5. VARIABEL 12 PENARI 3D & BOLA DISKO ---
int numDancers = 12;                // Jumlah total penari di atas lantai disko (12 orang)
float[] dancerX = new float[numDancers];      // Daftar posisi kiri-kanan (X) tiap penari di lantai
float[] dancerY = new float[numDancers];      // Daftar posisi depan-belakang (Y) tiap penari di lantai
float[] dancerScale = new float[numDancers];  // Daftar ukuran tinggi badan tiap penari (dibuat agak beda dikit biar alami)
color[] dancerColors = new color[numDancers]; // Daftar warna neon baju tiap penari
float ballAngle = 0;                // Sudut putaran bola disko & sorot lampunya (terus bertambah supaya berputar)

// Sudut kemiringan kamera panggung 3D (bisa diputar 360 derajat dengan geser mouse)
float rotX = radians(70);           // Kemiringan pandang atas-bawah (70 derajat)
float rotZ = radians(25);           // Putaran pandang kiri-kanan (25 derajat)

// --- 6. KOORDINAT TITIK SENDI KERANGKA TUBUH DI LAYAR KAMERA (UKURAN 320x240) ---
float skelHeadX, skelHeadY;         // Titik pusat Kepala
float skelNeckX, skelNeckY;         // Titik Leher
float skelShLX, skelShLY;           // Titik Bahu Kiri (Shoulder Left)
float skelShRX, skelShRY;           // Titik Bahu Kanan (Shoulder Right)
float skelElbLX, skelElbLY;         // Titik Siku Kiri (Elbow Left)
float skelElbRX, skelElbRY;         // Titik Siku Kanan (Elbow Right)
float skelHandLX, skelHandLY;       // Titik Telapak Tangan Kiri (Hand Left)
float skelHandRX, skelHandRY;       // Titik Telapak Tangan Kanan (Hand Right)
float skelHipX, skelHipY;           // Titik Tengah Pinggul
float skelHipLX, skelHipLY;         // Titik Pinggul Kiri
float skelHipRX, skelHipRY;         // Titik Pinggul Kanan
float skelKneeLX, skelKneeLY;       // Titik Lutut Kiri (Knee Left)
float skelKneeRX, skelKneeRY;       // Titik Lutut Kanan (Knee Right)
float skelFootLX, skelFootLY;       // Titik Telapak Kaki Kiri (Foot Left)
float skelFootRX, skelFootRY;       // Titik Telapak Kaki Kanan (Foot Right)

// Koordinat MENTAH (target) hasil tangkapan kamera vs koordinat HALUS (smooth) setelah diperhalus dengan lerp()
float targetCamHeadX = 160, targetCamHeadY = 58;    // Posisi target kepala di kamera
float targetCamTorsoX = 160, targetCamTorsoY = 125; // Posisi target dada/badan di kamera
float targetLeftHandX = 108, targetLeftHandY = 175; // Posisi target tangan kiri di kamera
float targetRightHandX = 212, targetRightHandY = 175; // Posisi target tangan kanan di kamera

float smoothCamHeadX = 160, smoothCamHeadY = 58;    // Posisi kepala yang sudah dihaluskan (tidak bergetar)
float smoothCamTorsoX = 160, smoothCamTorsoY = 125; // Posisi badan yang sudah dihaluskan
float smoothLeftHandX = 108, smoothLeftHandY = 175; // Posisi tangan kiri yang sudah dihaluskan
float smoothRightHandX = 212, smoothRightHandY = 175; // Posisi tangan kanan yang sudah dihaluskan

// --- 7. VARIABEL POSE GERAKAN PENARI 3D (MENGIKUTI GERAKAN KITA) ---
float targetLeftArmX = 0, targetLeftArmY = 0;   // Target rentangan (X) dan angkatan (Y) tangan kiri penari
float targetRightArmX = 0, targetRightArmY = 0; // Target rentangan (X) dan angkatan (Y) tangan kanan penari
float targetJump = 0;               // Target tinggi lompatan penari (saat kepala kita naik)
float targetSquat = 0;              // Target kedalaman jongkok penari (saat kepala kita turun)
float targetLeanX = 0;              // Target kemiringan badan penari ke kiri/kanan
float targetHipSway = 0;            // Target goyangan pinggul penari ke kiri/kanan
float targetHeadOffsetX = 0;        // Target gelengan kepala penari ke kiri/kanan
float targetHeadOffsetY = 0;        // Target anggukan kepala penari ke atas/bawah

// Penanda apakah bagian tubuh tersebut sudah mulai digerakkan oleh user setelah kalibrasi
boolean leftArmActivated = false;   // Apakah tangan kiri sudah digerakkan?
boolean rightArmActivated = false;  // Apakah tangan kanan sudah digerakkan?
boolean bodyActivated = false;      // Apakah badan sudah digerakkan?

// Nilai pose penari yang sudah dihaluskan (smooth) agar animasi penari terlihat luwes dan tidak patah-patah
float smoothLeftArmX = 0, smoothLeftArmY = 0;
float smoothRightArmX = 0, smoothRightArmY = 0;
float smoothJump = 0;
float smoothSquat = 0;
float smoothLeanX = 0;
float smoothHipSway = 0;
float smoothHeadX = 0;
float smoothHeadY = 0;
float totalEnergy = 0;              // Tingkat keaktifan kita berjoget (0.0 = diam, 1.0 = sangat aktif)

boolean isUserStill = true;         // Penanda apakah user sedang berdiri diam
int stillCounter = 0;               // Penghitung berapa frame user tidak bergerak

// Titik patokan posisi kepala saat berdiri tegak pertama kali (kalibrasi awal)
float neutralHeadX = -1;            // Patokan X kepala tegak (-1 artinya belum selesai kalibrasi)
float neutralHeadY = -1;            // Patokan Y kepala tegak
int stableNeutralFrames = 0;        // Penghitung berapa lama user berdiri tenang saat proses kalibrasi


// ============================================================================
// FUNGSI SETUP: Dijalankan 1 kali saja saat program pertama kali dibuka
// ============================================================================
void setup() {
  size(1024, 720, P3D);             // Membuat jendela ukuran 1024x720 pixel dengan mode grafik 3 Dimensi (P3D)
  frameRate(60);                    // Menjalankan animasi secepat 60 frame per detik (60 FPS)
  
  floorColors = new color[cols][rows];          // Menyiapkan tempat penyimpanan warna untuk 8x8 kotak lantai
  prevFrame = createImage(320, 240, RGB);       // Menyiapkan gambar kosong 320x240 untuk menyimpan frame kamera sebelumnya
  
  // Membuat kanvas gambar 2D untuk lantai & penari supaya penggambaran 3D jauh lebih ringan (anti-lag)
  floorTex = createGraphics(cols * tileSize, rows * tileSize);
  dancerSprite = createGraphics(140, 140);
  
  // Mengatur posisi barisan ke-12 penari dan menyetel posisi awal kerangka tubuh di kamera
  setupDancerFormation();
  updateSkeletonAttachedToBody(160, 58, 160, 125, 0, 108, 175, 212, 175, 0, 0);
  
  // Menyalakan sistem suara Minim & mencari semua lagu MP3/WAV di folder 'data'
  minim = new Minim(this);
  scanDataFolderForSongs();
  
  // Memberi warna acak awal pada lantai disko
  randomizeColors();
}


// ============================================================================
// FUNGSI AUDIO & PLAYLIST LAGU
// ============================================================================

// Mencari otomatis semua file lagu (.mp3 atau .wav) di dalam folder 'data'
void scanDataFolderForSongs() {
  songFiles.clear();                            // Kosongkan daftar lagu terlebih dahulu
  File dataDir = new File(dataPath(""));        // Buka lokasi folder 'data' milik project Processing ini
  if (dataDir.exists() && dataDir.isDirectory()) {
    File[] files = dataDir.listFiles();         // Ambil semua file yang ada di dalam folder 'data'
    if (files != null) {
      for (File f : files) {
        String name = f.getName().toLowerCase();
        // Kalau file tersebut berakhiran .mp3 atau .wav, masukkan namanya ke daftar lagu
        if (f.isFile() && (name.endsWith(".mp3") || name.endsWith(".wav"))) {
          songFiles.add(f.getName());
        }
      }
    }
  }
}

// Memutar lagu sesuai tombol urutan lagu yang diklik oleh user
void playSelectedSong(int index) {
  if (index < 0 || index >= songFiles.size()) return; // Pengaman kalau nomor lagu tidak valid
  
  // Kalau sebelumnya sudah ada lagu yang bunyi, matikan dulu lagu lama tersebut
  if (song != null) {
    song.close();
    song = null;
  }
  
  try {
    String fileName = songFiles.get(index);     // Ambil nama file lagu dari daftar
    song = minim.loadFile(fileName, 1024);      // Muat lagu ke dalam pemutar Minim
    fft = new FFT(song.bufferSize(), song.sampleRate()); // Siapkan alat analisis frekuensi suara (FFT)
    fft.logAverages(11, 1);                     // Bagi frekuensi suara menjadi beberapa kelompok bass-treble
    song.loop();                                // Putar lagu secara berulang-ulang (looping)
    
    selectedSongIdx = index;                    // Catat nomor lagu yang sedang aktif
    hasMusic = true;                            // Tandai bahwa musik sedang menyala
    if (floorMode == 0) floorMode = 1;          // Otomatis ubah lampu lantai ke mode Equalizer mengikuti musik
  } catch (Exception e) {
    println("Gagal memutar lagu: " + e.getMessage());
  }
}

// Menghentikan musik dan mengembalikan lantai ke mode lampu disko otomatis
void stopMusic() {
  if (song != null) {
    song.close();                               // Matikan dan tutup file lagu
    song = null;
  }
  selectedSongIdx = -1;                         // Reset pilihan lagu
  hasMusic = false;                             // Tandai tidak ada musik
  floorMode = 0;                                // Kembalikan lantai ke mode 0 (Beat warna-warni otomatis)
  randomizeColors();                            // Acak ulang warna lantai
}


// ============================================================================
// FUNGSI FORMASI PENARI & PERHITUNGAN KERANGKA TUBUH (SKELETON)
// ============================================================================

// Menyusun formasi 12 penari (4 kolom x 3 baris) supaya rapi dan tidak saling menutupi
void setupDancerFormation() {
  colorMode(HSB, 360, 100, 100);                // Gunakan mode warna HSB supaya mudah membuat warna pelangi neon
  int idx = 0;
  int dCols = 4;                                // 4 penari menyamping
  int dRows = 3;                                // 3 baris ke belakang
  float spacingX = 135;                         // Jarak menyamping antar penari
  float spacingY = 145;                         // Jarak depan-belakang antar baris penari
  
  for (int r = 0; r < dRows; r++) {
    for (int c = 0; c < dCols; c++) {
      if (idx < numDancers) {
        // Baris tengah digeser sedikit (zig-zag) supaya penari belakang tidak ketutupan penari depan
        float rowOffset = (r % 2 == 1) ? 28 : -28;
        dancerX[idx] = (c - (dCols - 1) / 2.0) * spacingX + rowOffset;
        dancerY[idx] = (r - (dRows - 1) / 2.0) * spacingY;
        dancerScale[idx] = random(0.95, 1.08);  // Variasi tinggi badan penari sedikit acak
        dancerColors[idx] = color((idx * 30 + 180) % 360, 85, 100); // Warna neon berbeda tiap penari
        idx++;
      }
    }
  }
  colorMode(RGB, 255);                          // Kembalikan mode warna ke standar RGB
}

// Menghitung posisi seluruh sendi kerangka tubuh agar selalu menempel utuh pada badan user di kamera
void updateSkeletonAttachedToBody(float headX, float headY, float torsoX, float torsoY, float leanVal,
                                  float lHandX, float lHandY, float rHandX, float rHandY,
                                  float squatY, float jumpY) {
  // 1. Posisi Kepala
  skelHeadX = headX;
  skelHeadY = headY;
  
  // 2. Posisi Leher (berada di bawah kepala dan sedikit mengikuti arah dada)
  skelNeckX = lerp(headX, torsoX, 0.25);
  skelNeckY = headY + 26;
  
  // 3. Posisi Bahu Kiri & Kanan (ikut miring saat badan kita miring ke kiri/kanan)
  float shoulderTilt = leanVal * 0.25;
  skelShLX = skelNeckX - 38;
  skelShLY = skelNeckY + 12 + shoulderTilt;
  
  skelShRX = skelNeckX + 38;
  skelShRY = skelNeckY + 12 - shoulderTilt;
  
  // 4. Posisi Pinggul (turun saat jongkok, naik saat melompat)
  skelHipX = torsoX - (leanVal * 0.35);
  skelHipY = max(skelNeckY + 68, torsoY + 35) + (squatY * 0.4) - (jumpY * 0.4);
  skelHipLX = skelHipX - 24;
  skelHipLY = skelHipY;
  skelHipRX = skelHipX + 24;
  skelHipRY = skelHipY;
  
  // 5. Posisi Tangan & Siku Kiri (dibatasi panjang maksimalnya 92 pixel supaya lengan tidak melar berlebihan)
  float maxArmReach = 92;
  float dxL = lHandX - skelShLX;
  float dyL = lHandY - skelShLY;
  float distL = max(1, sqrt(dxL * dxL + dyL * dyL)); // Jarak tangan kiri dari bahu kiri
  float clampedDistL = min(distL, maxArmReach);      // Batasi jaraknya maksimal 92 pixel
  
  skelHandLX = skelShLX + (dxL / distL) * clampedDistL;
  skelHandLY = skelShLY + (dyL / distL) * clampedDistL;
  
  // Siku kiri berada di tengah-tengah antara bahu kiri dan telapak tangan kiri
  skelElbLX = (skelShLX + skelHandLX) * 0.5 - 6;
  skelElbLY = (skelShLY + skelHandLY) * 0.5 + 3;
  
  // 6. Posisi Tangan & Siku Kanan (sama seperti tangan kiri, dibatasi maksimal 92 pixel)
  float dxR = rHandX - skelShRX;
  float dyR = rHandY - skelShRY;
  float distR = max(1, sqrt(dxR * dxR + dyR * dyR));
  float clampedDistR = min(distR, maxArmReach);
  
  skelHandRX = skelShRX + (dxR / distR) * clampedDistR;
  skelHandRY = skelShRY + (dyR / distR) * clampedDistR;
  
  skelElbRX = (skelShRX + skelHandRX) * 0.5 + 6;
  skelElbRY = (skelShRY + skelHandRY) * 0.5 + 3;
  
  // 7. Posisi Lutut & Kaki (lutut menekuk ke luar saat kita jongkok atau melompat)
  float footBaseY = 234 - jumpY * 0.6;
  float kneeBend = (squatY * 0.8) + (jumpY * 0.3);
  
  skelFootLX = skelHipLX - 4;
  skelFootLY = footBaseY;
  skelKneeLX = (skelHipLX + skelFootLX) * 0.5 - kneeBend;
  skelKneeLY = (skelHipLY + skelFootLY) * 0.5;
  
  skelFootRX = skelHipRX + 4;
  skelFootRY = footBaseY;
  skelKneeRX = (skelHipRX + skelFootRX) * 0.5 + kneeBend;
  skelKneeRY = (skelHipRY + skelFootRY) * 0.5;
}


// ============================================================================
// FUNGSI INPUT KAMERA, KEYBOARD, DAN MOUSE
// ============================================================================

// Dipanggil otomatis oleh Processing setiap kali kamera selesai menangkap 1 gambar baru
void captureEvent(Capture c) {
  c.read();                                     // Baca gambar terbaru dari webcam
  newFrameAvailable = true;                     // Beri tahu fungsi draw() bahwa ada gambar baru untuk dianalisis
}

// Mengatur tombol-tombol keyboard
void keyPressed() {
  // Tekan SPASI atau huruf R untuk mengulang kalibrasi posisi berdiri tegak
  if (key == ' ' || key == 'r' || key == 'R') {
    leftArmActivated = false;
    rightArmActivated = false;
    bodyActivated = false;
    neutralHeadX = -1;                          // Hapus patokan kepala lama agar dikalibrasi ulang
    neutralHeadY = -1;
    stableNeutralFrames = 0;
    
    // Kembalikan semua target gerakan penari ke posisi berdiri tegak (0)
    targetLeftArmX = 0;
    targetLeftArmY = 0;
    targetRightArmX = 0;
    targetRightArmY = 0;
    targetJump = 0;
    targetSquat = 0;
    targetLeanX = 0;
    targetHipSway = 0;
    targetHeadOffsetX = 0;
    targetHeadOffsetY = 0;
    
    smoothLeftArmX = 0;
    smoothLeftArmY = 0;
    smoothRightArmX = 0;
    smoothRightArmY = 0;
    smoothJump = 0;
    smoothSquat = 0;
    smoothLeanX = 0;
    smoothHipSway = 0;
    smoothHeadX = 0;
    smoothHeadY = 0;
    
    // Kembalikan posisi tangan kerangka ke samping pinggang
    targetLeftHandX = smoothCamHeadX - 52;
    targetLeftHandY = smoothCamHeadY + 115;
    targetRightHandX = smoothCamHeadX + 52;
    targetRightHandY = smoothCamHeadY + 115;
  }
  
  // Tekan angka 1, 2, atau 3 untuk mengganti mode visualisasi lampu lantai disko
  if (key == '1') {
    floorMode = 0;                              // Mode 1: Beat Warna-Warni
    randomizeColors();
  } else if (key == '2' && hasMusic) {
    floorMode = 1;                              // Mode 2: Equalizer FFT Audio
  } else if (key == '3' && hasMusic) {
    floorMode = 2;                              // Mode 3: Gelombang Audio
  }
  
  // Tekan huruf M untuk Play / Pause musik yang sedang diputar
  if ((key == 'm' || key == 'M') && hasMusic && song != null) {
    if (song.isPlaying()) song.pause();
    else song.loop();
  }
}

// Mengatur klik mouse pada daftar tombol pilihan lagu di sebelah kanan
void mousePressed() {
  if (songFiles.size() > 0) {
    int maxVisible = min(songFiles.size(), 6);  // Maksimal 6 tombol lagu yang ditampilkan
    for (int i = 0; i < maxVisible; i++) {
      float by = menuY + 26 + i * (btnH + btnGap); // Posisi Y tombol lagu ke-i
      // Cek apakah koordinat mouse berada di dalam kotak tombol lagu ke-i
      if (mouseX >= menuX && mouseX <= menuX + menuW &&
          mouseY >= by && mouseY <= by + btnH) {
        if (selectedSongIdx == i && song != null) {
          // Kalau lagu yang sedang aktif diklik lagi, lakukan Pause / Lanjut Play
          if (song.isPlaying()) song.pause();
          else song.loop();
        } else {
          // Kalau klik lagu lain, putar lagu tersebut
          playSelectedSong(i);
        }
        return;
      }
    }
    
    // Cek apakah user mengklik tombol merah "Hentikan Lagu" di bawah daftar lagu
    if (hasMusic) {
      float stopY = menuY + 26 + maxVisible * (btnH + btnGap) + 4;
      if (mouseX >= menuX && mouseX <= menuX + menuW &&
          mouseY >= stopY && mouseY <= stopY + 28) {
        stopMusic();
        return;
      }
    }
  }
}

// Mengatur geseran mouse (drag) untuk memutar kamera panggung 3D 360 derajat
void mouseDragged() {
  // Jangan putar panggung kalau mouse sedang berada di area kotak webcam atau area menu lagu
  boolean inCamArea = (mouseX < 400 && mouseY < 320);
  boolean inMenuArea = (mouseX > menuX - 15 && mouseY < 420);
  
  if (!inCamArea && !inMenuArea) {
    rotZ += (mouseX - pmouseX) * 0.01;          // Geser mouse kiri-kanan untuk memutar panggung (rotZ)
    rotX += (mouseY - pmouseY) * 0.01;          // Geser mouse atas-bawah untuk memiringkan panggung (rotX)
  }
}

// Fungsi pengecek apakah suatu titik pixel di kamera berwarna menyerupai kulit manusia
boolean isSkinColor(int r, int g, int b) {
  // Warna kulit manusia umumnya memiliki nilai Merah (R) lebih dominan daripada Hijau (G) dan Biru (B)
  return (r > 85 && g > 40 && b > 20 &&
          r > g && r > b &&
          abs(r - g) > 12);
}


// ============================================================================
// FUNGSI DRAW: Otak utama program yang berjalan terus-menerus 60 kali per detik
// ============================================================================
void draw() {
  background(255);                              // Bersihkan layar dengan latar belakang putih
  
  // 1. Nyalakan kamera pada frame ke-6 (supaya jendela aplikasi muncul dulu dengan cepat)
  if (!camInitialized && frameCount > 5) {
    camInitialized = true;
    try {
      cam = new Capture(this, 320, 240, 30);    // Resolusi kamera 320x240 dengan kecepatan 30 FPS
      cam.start();
    } catch (Exception e) {
      println("Gagal menyalakan kamera: " + e.getMessage());
    }
  }
  
  // 2. Proses gambar terbaru dari kamera untuk mendeteksi wajah, badan, dan tangan
  if (cam != null && cam.width > 0 && newFrameAvailable) {
    newFrameAvailable = false;
    cam.loadPixels();                           // Buka data warna pixel dari gambar kamera sekarang
    prevFrame.loadPixels();                     // Buka data warna pixel dari gambar kamera sebelumnya
    
    // Lewati 30 frame pertama untuk pemanasan kamera
    if (camWarmupFrames < 30) {
      camWarmupFrames++;
      arrayCopy(cam.pixels, prevFrame.pixels);  // Simpan gambar sekarang ke prevFrame
      prevFrame.updatePixels();
    } else {
      // Variabel penampung rata-rata titik koordinat gerakan kepala, badan, tangan kiri, dan tangan kanan
      float headSumX = 0, headSumY = 0;
      int headCount = 0;
      
      float torsoMoveSumX = 0, torsoMoveSumY = 0;
      int torsoMoveCount = 0;
      
      int leftArmMoveCount = 0;
      float leftArmSumX = 0, leftArmSumY = 0;
      
      int rightArmMoveCount = 0;
      float rightArmSumX = 0, rightArmSumY = 0;
      
      // Tentukan batas zona kiri-tengah-kanan berdasarkan posisi kepala terakhir
      float rawCenterX = 320 - smoothCamHeadX;
      int bodyMinX = int(constrain(rawCenterX - 52, 40, 200));  // Batas kiri badan
      int bodyMaxX = int(constrain(rawCenterX + 52, 120, 280)); // Batas kanan badan
      int headMaxY = int(cam.height * 0.55);                    // Batas bawah area pencarian kepala
      
      // Pindai pixel kamera (lompat tiap 3 pixel agar proses cepat dan tidak bikin lag)
      for (int y = 0; y < cam.height; y += 3) {
        int rowOffset = y * cam.width;
        for (int x = 0; x < cam.width; x += 3) {
          int loc = x + rowOffset;
          if (loc < cam.pixels.length && loc < prevFrame.pixels.length) {
            color c = cam.pixels[loc];          // Warna pixel sekarang
            color p = prevFrame.pixels[loc];    // Warna pixel pada frame sebelumnya
            
            // Ambil komponen warna Merah (r), Hijau (g), Biru (b) dari pixel sekarang
            int r = (c >> 16) & 0xFF;
            int g = (c >> 8) & 0xFF;
            int b = c & 0xFF;
            
            // Hitung seberapa besar perubahan warna antara frame sekarang dan frame sebelumnya
            int motionDiff = abs(r - ((p >> 16) & 0xFF)) +
                             abs(g - ((p >> 8) & 0xFF)) +
                             abs(b - (p & 0xFF));
            
            boolean moving = (motionDiff > 120); // Kalau perubahan warnanya > 120, berarti titik ini bergerak!
            boolean skin = isSkinColor(r, g, b); // Cek apakah titik ini berwarna kulit
            
            // Deteksi Kepala: Berada di zona tengah atas, berwarna kulit, dan bergerak (atau dekat kepala sebelumnya)
            boolean nearLastHead = dist(320 - x, y, smoothCamHeadX, smoothCamHeadY) < 55;
            if (x >= bodyMinX && x <= bodyMaxX && y < headMaxY && skin && (moving || nearLastHead)) {
              headSumX += x;
              headSumY += y;
              headCount++;
            }
            
            // Deteksi Gerakan Badan & Kedua Tangan berdasarkan zona posisinya:
            if (moving) {
              if (x >= bodyMinX && x <= bodyMaxX) {
                // Bergerak di zona tengah -> Gerakan Badan (Torso)
                torsoMoveCount++;
                torsoMoveSumX += x;
                torsoMoveSumY += y;
              } else if (x < bodyMinX) {
                // Bergerak di sebelah kiri kamera (yang menjadi sisi kanan pada layar mirror) -> Tangan Kanan
                rightArmMoveCount++;
                rightArmSumX += x;
                rightArmSumY += y;
              } else if (x > bodyMaxX) {
                // Bergerak di sebelah kanan kamera (yang menjadi sisi kiri pada layar mirror) -> Tangan Kiri
                leftArmMoveCount++;
                leftArmSumX += x;
                leftArmSumY += y;
              }
            }
          }
        }
      }
      
      // Simpan gambar kamera saat ini ke prevFrame untuk dibandingkan lagi pada frame berikutnya
      arrayCopy(cam.pixels, prevFrame.pixels);
      prevFrame.updatePixels();
      
      // Hitung total banyaknya titik gerakan di seluruh tubuh
      int totalValidMotion = leftArmMoveCount + rightArmMoveCount + torsoMoveCount;
      
      // Jika ditemukan cukup titik wajah/kepala (minimal 10 titik):
      if (headCount >= 10) {
        // Hitung titik tengah kepala (dibalik 320 - X supaya sesuai tampilan cermin/mirror)
        float mirrorHeadX = 320 - (headSumX / headCount);
        float mirrorHeadY = headSumY / headCount;
        
        targetCamHeadX = mirrorHeadX;
        targetCamHeadY = mirrorHeadY;
        
        // Proses Kalibrasi Awal: Jika belum punya titik patokan tegak (neutralHeadX < 0)
        // dan user berdiri tenang selama 8 frame berturut-turut, simpan posisi kepala sebagai patokan tegak!
        if (neutralHeadX < 0) {
          if (totalValidMotion < 24) {
            stableNeutralFrames++;
            if (stableNeutralFrames >= 8) {
              neutralHeadX = mirrorHeadX;
              neutralHeadY = mirrorHeadY;
            }
          } else {
            stableNeutralFrames = 0;
          }
        }
        
        // Jika tangan belum digerakkan, taruh posisi tangan di samping kiri & kanan badan secara rapi
        if (!leftArmActivated) {
          targetLeftHandX = targetCamHeadX - 52;
          targetLeftHandY = targetCamHeadY + 115;
        }
        if (!rightArmActivated) {
          targetRightHandX = targetCamHeadX + 52;
          targetRightHandY = targetCamHeadY + 115;
        }
      }
      
      // Cek apakah user sedang diam atau sedang bergerak berjoget
      if (totalValidMotion < 24) {
        stillCounter++;
        if (stillCounter >= 2) {
          isUserStill = true;                   // Kunci gerakan jika user sedang diam
        }
      } else {
        stillCounter = 0;
        isUserStill = false;                    // User aktif bergerak!
        
        // A. Jika Badan Bergerak (dan kalibrasi sudah selesai):
        if (torsoMoveCount >= 14 && neutralHeadX > 0) {
          bodyActivated = true;
          float mirrorTorsoX = 320 - (torsoMoveSumX / torsoMoveCount);
          float mirrorTorsoY = torsoMoveSumY / torsoMoveCount;
          
          targetCamTorsoX = mirrorTorsoX;
          targetCamTorsoY = mirrorTorsoY;
          
          // Hitung pergeseran kepala & badan dibandingkan titik patokan berdiri tegak (neutral)
          float deltaHeadX = targetCamHeadX - neutralHeadX;   // Geser kepala kiri-kanan
          float deltaTorsoX = mirrorTorsoX - neutralHeadX;    // Geser badan kiri-kanan
          float deltaY = targetCamHeadY - neutralHeadY;       // Naik/turunnya kepala
          
          // Kalau kepala bergeser ke samping > 6 pixel, miringkan badan penari (targetLeanX)
          if (abs(deltaHeadX) > 6) {
            float effX = (deltaHeadX > 0) ? (deltaHeadX - 6) : (deltaHeadX + 6);
            float newLean = constrain(effX * 0.55, -22, 22);
            if (abs(newLean - targetLeanX) > 1.0) targetLeanX = newLean;
          } else {
            targetLeanX = 0;
          }
          
          // Goyangkan pinggul & kepala penari mengikuti arah goyangan badan kita
          targetHipSway = constrain(deltaTorsoX * 0.35, -14, 14);
          targetHeadOffsetX = constrain(deltaHeadX * 0.18, -7, 7);
          targetHeadOffsetY = constrain(deltaY * 0.18, -4, 5);
          
          // Kalau posisi kepala turun cukup jauh (deltaY > 12) -> Penari Jongkok (Squat)
          // Kalau posisi kepala naik cukup tinggi (deltaY < -14) -> Penari Melompat (Jump)
          if (deltaY > 12) {
            targetSquat = constrain(map(deltaY, 12, 55, 0, 16), 0, 16);
            targetJump = 0;
          } else if (deltaY < -14) {
            targetJump = constrain(map(deltaY, -14, -45, 0, 18), 0, 18);
            targetSquat = 0;
          } else {
            targetSquat = 0;
            targetJump = 0;
          }
        }
        
        // B. Jika Tangan Kiri Bergerak:
        if (leftArmMoveCount >= 14) {
          leftArmActivated = true;
          float mirrorLX = 320 - (leftArmSumX / leftArmMoveCount);
          float mirrorLY = leftArmSumY / leftArmMoveCount;
          
          targetLeftHandX = mirrorLX;
          targetLeftHandY = mirrorLY;
          
          float shoulderX = targetCamHeadX - 38;
          float shoulderY = targetCamHeadY + 38;
          
          // Ubah tinggi & lebar posisi tangan di kamera menjadi nilai angkatan (Y) & rentangan (X) tangan penari
          float newArmY = constrain(map(mirrorLY, shoulderY + 65, shoulderY - 55, 0, 38), 0, 38);
          float newArmX = constrain(map(mirrorLX, shoulderX + 20, shoulderX - 75, -10, 14), -10, 14);
          
          if (abs(newArmY - targetLeftArmY) > 1.5) targetLeftArmY = newArmY;
          if (abs(newArmX - targetLeftArmX) > 1.5) targetLeftArmX = newArmX;
        }
        
        // C. Jika Tangan Kanan Bergerak:
        if (rightArmMoveCount >= 14) {
          rightArmActivated = true;
          float mirrorRX = 320 - (rightArmSumX / rightArmMoveCount);
          float mirrorRY = rightArmSumY / rightArmMoveCount;
          
          targetRightHandX = mirrorRX;
          targetRightHandY = mirrorRY;
          
          float shoulderX = targetCamHeadX + 38;
          float shoulderY = targetCamHeadY + 38;
          
          // Ubah tinggi & lebar posisi tangan kanan di kamera menjadi gerakan tangan kanan penari
          float newArmY = constrain(map(mirrorRY, shoulderY + 65, shoulderY - 55, 0, 38), 0, 38);
          float newArmX = constrain(map(mirrorRX, shoulderX - 20, shoulderX + 75, -10, 14), -10, 14);
          
          if (abs(newArmY - targetRightArmY) > 1.5) targetRightArmY = newArmY;
          if (abs(newArmX - targetRightArmX) > 1.5) targetRightArmX = newArmX;
        }
      }
      
      // Hitung skor Total Energi Joget (0.0 sampai 1.0) dari gabungan gerakan tangan dan badan
      float bodyActivity = (abs(targetLeanX) + abs(targetHipSway) + targetJump + targetSquat) / 36.0;
      totalEnergy = constrain(((targetLeftArmY + targetRightArmY) / 60.0) + bodyActivity * 0.5, 0, 1);
    }
  }
  
  // 3. Haluskan semua pergerakan menggunakan lerp() supaya tidak patah-patah atau bergetar
  smoothCamHeadX  = lerp(smoothCamHeadX, targetCamHeadX, 0.45);
  smoothCamHeadY  = lerp(smoothCamHeadY, targetCamHeadY, 0.45);
  smoothCamTorsoX = lerp(smoothCamTorsoX, targetCamTorsoX, 0.45);
  smoothCamTorsoY = lerp(smoothCamTorsoY, targetCamTorsoY, 0.45);
  
  if (!leftArmActivated) {
    smoothLeftArmX = 0;
    smoothLeftArmY = 0;
    smoothLeftHandX = lerp(smoothLeftHandX, smoothCamHeadX - 52, 0.45);
    smoothLeftHandY = lerp(smoothLeftHandY, smoothCamHeadY + 115, 0.45);
  }
  if (!rightArmActivated) {
    smoothRightArmX = 0;
    smoothRightArmY = 0;
    smoothRightHandX = lerp(smoothRightHandX, smoothCamHeadX + 52, 0.45);
    smoothRightHandY = lerp(smoothRightHandY, smoothCamHeadY + 115, 0.45);
  }
  
  if (!isUserStill) {
    if (leftArmActivated) {
      smoothLeftArmX  = lerp(smoothLeftArmX, targetLeftArmX, 0.5);
      smoothLeftArmY  = lerp(smoothLeftArmY, targetLeftArmY, 0.5);
      smoothLeftHandX = lerp(smoothLeftHandX, targetLeftHandX, 0.5);
      smoothLeftHandY = lerp(smoothLeftHandY, targetLeftHandY, 0.5);
    }
    if (rightArmActivated) {
      smoothRightArmX  = lerp(smoothRightArmX, targetRightArmX, 0.5);
      smoothRightArmY  = lerp(smoothRightArmY, targetRightArmY, 0.5);
      smoothRightHandX = lerp(smoothRightHandX, targetRightHandX, 0.5);
      smoothRightHandY = lerp(smoothRightHandY, targetRightHandY, 0.5);
    }
    if (bodyActivated) {
      smoothJump    = lerp(smoothJump, targetJump, 0.45);
      smoothSquat   = lerp(smoothSquat, targetSquat, 0.45);
      smoothLeanX   = lerp(smoothLeanX, targetLeanX, 0.45);
      smoothHipSway = lerp(smoothHipSway, targetHipSway, 0.45);
      smoothHeadX   = lerp(smoothHeadX, targetHeadOffsetX, 0.45);
      smoothHeadY   = lerp(smoothHeadY, targetHeadOffsetY, 0.45);
    }
  }
  
  // 4. Perbarui titik-titik kerangka di kamera menggunakan koordinat yang sudah dihaluskan
  updateSkeletonAttachedToBody(
    smoothCamHeadX, smoothCamHeadY,
    smoothCamTorsoX, smoothCamTorsoY, smoothLeanX,
    smoothLeftHandX, smoothLeftHandY,
    smoothRightHandX, smoothRightHandY,
    smoothSquat * 1.5, smoothJump * 1.5
  );
  
  // 5. Perbarui pola warna lantai disko
  updateFloorPattern();
  
  // 6. Gambar Panggung 3D (Lantai Disko, 12 Penari, dan Bola Disko)
  pushMatrix();
  translate(width / 2 - 20, height / 2 + 125, -40); // Pindahkan titik pusat 3D ke tengah layar agak ke bawah
  
  rotateX(rotX);                                // Putar kemiringan lantai sesuai sudut X
  rotateZ(rotZ);                                // Putar arah lantai sesuai sudut Z
  
  drawDiscoFloor();                             // Gambar lantai disko
  drawDancers();                                // Gambar 12 penari
  drawDiscoBallCenter();                        // Gambar bola disko gantung
  
  popMatrix();
  
  // 7. Gambar tampilan antarmuka 2D (Kamera webcam, teks status, dan tombol playlist lagu)
  drawUI();
}


// ============================================================================
// FUNGSI VISUALISASI LANTAI DISKO (BEAT, EQUALIZER FFT, GELOMBANG AUDIO)
// ============================================================================

void updateFloorPattern() {
  // MODE 0 (atau saat musik tidak bunyi): Warna-warni lantai berganti otomatis sesuai kecepatan joget kita
  if (floorMode == 0 || !hasMusic || song == null || !song.isPlaying()) {
    int dynamicBeat = int(map(totalEnergy, 0, 1, 450, 150)); // Makin aktif joget, makin cepat ganti warna
    if (millis() - lastBeatTime > dynamicBeat) {
      randomizeColors();
      lastBeatTime = millis();
    }
    return;
  }
  
  // MODE 1 (Equalizer FFT): Membaca 8 frekuensi musik untuk menyalakan batang lampu dari bawah ke atas
  if (floorMode == 1) {
    fft.forward(song.mix);                      // Analisis suara lagu yang sedang bunyi
    for (int x = 0; x < 8; x++) {
      float val = fft.getAvg(x) / 14.0;         // Ambil tinggi kekuatan suara pada kolom ke-x
      for (int y = 0; y < 8; y++) {
        if (val > y) {
          tileBrightness[x][7 - y] = 255;       // Nyalakan kotak lantai dengan terang penuh
        } else {
          // Redupkan kotak secara perlahan (efek lampu memudar)
          tileBrightness[x][7 - y] = max(35, int(tileBrightness[x][7 - y] * 0.75));
        }
      }
    }
  } 
  // MODE 2 (Gelombang Audio): Membaca bentuk gelombang suara untuk membuat garis meliuk-liuk
  else if (floorMode == 2) {
    for (int x = 0; x < 8; x++) {
      float sampleVal = song.mix.get(x * 16) * 4.5; // Ambil tinggi gelombang suara
      int activeRow = int(constrain(4 + sampleVal, 0, 7)); // Tentukan baris kotak mana yang menyala
      for (int y = 0; y < 8; y++) {
        if (y == activeRow) {
          tileBrightness[x][y] = 255;           // Nyalakan kotak pada titik gelombang
        } else {
          tileBrightness[x][y] = max(35, int(tileBrightness[x][y] * 0.72)); // Redupkan sisanya
        }
      }
    }
  }
  
  // Gambar hasil warna kotak-kotak lantai Mode 1 atau Mode 2 ke kanvas floorTex
  floorTex.beginDraw();
  colorMode(HSB, 360, 100, 100);
  for (int i = 0; i < cols; i++) {
    for (int j = 0; j < rows; j++) {
      int x = i * tileSize;
      int y = j * tileSize;
      float hueVal = (i * 42 + frameCount * 1.2) % 360; // Warna pelangi yang bergeser perlahan
      float briVal = map(tileBrightness[i][j], 35, 255, 22, 98); // Tingkat terang kotak
      color tileCol = color(hueVal, 85, briVal);
      
      // Gambar kotak luar beserta garis batas hitamnya
      floorTex.stroke(0);
      floorTex.strokeWeight(4);
      floorTex.fill(tileCol);
      floorTex.rect(x, y, tileSize, tileSize);
      
      // Gambar kotak bagian dalam agar terlihat seperti ubin kaca lampu disko
      floorTex.noStroke();
      floorTex.fill(0, 0, 0, 45);
      floorTex.rect(x + 4, y + 4, tileSize - 8, tileSize - 8);
      floorTex.fill(tileCol);
      floorTex.rect(x + 7, y + 7, tileSize - 14, tileSize - 14);
    }
  }
  colorMode(RGB, 255);
  floorTex.endDraw();
}

// Mengacak warna ke-64 kotak lantai disko (dipakai pada Mode 0)
void randomizeColors() {
  colorMode(HSB, 360, 100, 100);
  for (int i = 0; i < cols; i++) {
    for (int j = 0; j < rows; j++) {
      floorColors[i][j] = color(random(360), 80, 95); // Pilih warna cerah secara acak
    }
  }
  colorMode(RGB, 255);
  
  // Gambar warna acak tersebut ke dalam kanvas floorTex
  floorTex.beginDraw();
  for (int i = 0; i < cols; i++) {
    for (int j = 0; j < rows; j++) {
      int x = i * tileSize;
      int y = j * tileSize;
      
      floorTex.stroke(0);
      floorTex.strokeWeight(4);
      floorTex.fill(floorColors[i][j]);
      floorTex.rect(x, y, tileSize, tileSize);
      
      floorTex.noStroke();
      floorTex.fill(0, 45);
      floorTex.rect(x + 4, y + 4, tileSize - 8, tileSize - 8);
      floorTex.fill(floorColors[i][j]);
      floorTex.rect(x + 7, y + 7, tileSize - 14, tileSize - 14);
    }
  }
  floorTex.endDraw();
}

// Menampilkan kanvas gambar lantai disko (floorTex) ke tengah panggung 3D
void drawDiscoFloor() {
  image(floorTex, -(cols * tileSize) / 2, -(rows * tileSize) / 2);
}


// ============================================================================
// FUNGSI MENGGAMBAR 12 PENARI 3D & BOLA DISKO
// ============================================================================

void drawDancers() {
  // 1. Gambar pose penari terbaru ke dalam kanvas dancerSprite
  updateDancerSprite(
    smoothLeftArmX, smoothLeftArmY,
    smoothRightArmX, smoothRightArmY,
    smoothLeanX, smoothHipSway,
    smoothJump, smoothSquat,
    smoothHeadX, smoothHeadY
  );
  
  // 2. Urutkan penari dari yang paling jauh di belakang sampai yang paling dekat di depan (Depth Sorting)
  // Tujuannya supaya saat lantai diputar 360 derajat, penari depan selalu menutupi penari belakang dengan benar
  int[] order = new int[numDancers];
  float[] depth = new float[numDancers];
  float sinZ = sin(rotZ);
  float cosZ = cos(rotZ);
  
  for (int i = 0; i < numDancers; i++) {
    order[i] = i;
    float px = dancerX[i] + smoothLeanX * 1.1;
    float py = dancerY[i];
    depth[i] = px * sinZ + py * cosZ;           // Hitung jarak kedalaman tiap penari dari arah pandang kamera
  }
  
  // Urutkan nomor penari berdasarkan nilai depth dari yang terkecil (belakang) ke terbesar (depan)
  for (int i = 0; i < numDancers - 1; i++) {
    for (int j = i + 1; j < numDancers; j++) {
      if (depth[order[i]] > depth[order[j]]) {
        int tmp = order[i];
        order[i] = order[j];
        order[j] = tmp;
      }
    }
  }
  
  float negRotZ = -rotZ;
  float negRotX = -rotX;
  
  // 3. Tampilkan ke-12 penari di atas lantai disko
  hint(DISABLE_DEPTH_TEST);
  imageMode(CENTER);
  for (int k = 0; k < numDancers; k++) {
    int i = order[k];
    pushMatrix();
    translate(dancerX[i] + smoothLeanX * 1.1, dancerY[i], 0); // Pindahkan ke posisi berdiri penari ke-i
    
    // Teknik Billboarding: Putar balik sudut rotasi supaya gambar penari selalu berdiri tegak menghadap layar kita
    rotateZ(negRotZ);
    rotateX(negRotX);
    scale(dancerScale[i] * 1.15);               // Sesuaikan ukuran tinggi penari
    
    tint(dancerColors[i]);                      // Warnai baju penari dengan warna neon masing-masing
    image(dancerSprite, 0, -45);                // Tampilkan gambar penari
    
    popMatrix();
  }
  noTint();
  imageMode(CORNER);
  hint(ENABLE_DEPTH_TEST);
}

// Menggambar bentuk tubuh penari (kepala, badan, tangan, kaki) ke dalam kanvas 2D dancerSprite
void updateDancerSprite(float leftSpreadX, float leftLiftY, float rightSpreadX, float rightLiftY,
                        float bodyLean, float hipSway, float jump, float squat, float headOffX, float headOffY) {
  dancerSprite.beginDraw();
  dancerSprite.clear();                         // Bersihkan kanvas dengan latar transparan
  dancerSprite.translate(70, 115);              // Titik tumpuan kaki penari berada di tengah-bawah kanvas (70, 115)
  
  float verticalShift = jump - squat;           // Pergeseran naik (lompat) atau turun (jongkok)
  
  // Hitung koordinat pinggul, bahu, leher, dan kepala penari
  float hipX = hipSway * 0.5 - bodyLean * 0.2;
  float hipY = -24 - verticalShift;
  float hipTilt = -hipSway * 0.14;
  
  float shoulderCenterX = bodyLean * 0.95;
  float shoulderY = -42 - verticalShift + abs(bodyLean) * 0.14;
  float shoulderTilt = bodyLean * 0.22;
  
  float neckX = bodyLean * 1.05;
  float neckY = -45 - verticalShift + abs(bodyLean) * 0.14;
  
  float headX = neckX + headOffX;
  float headY = -54 - verticalShift + headOffY + abs(bodyLean) * 0.14;
  
  float shLX = shoulderCenterX - 7.0;
  float shLY = shoulderY - shoulderTilt;
  float shRX = shoulderCenterX + 7.0;
  float shRY = shoulderY + shoulderTilt;
  
  // Hitung koordinat tangan & siku kiri penari
  float handLX = shLX - 3.5 - leftSpreadX + bodyLean * 0.2;
  float handLY = (shLY + 19) - leftLiftY;
  float elbowLX = (shLX + handLX) * 0.5 - 3.2;
  float elbowLY = (shLY + handLY) * 0.5 + 1.5;
  
  // Hitung koordinat tangan & siku kanan penari
  float handRX = shRX + 3.5 + rightSpreadX + bodyLean * 0.2;
  float handRY = (shRY + 19) - rightLiftY;
  float elbowRX = (shRX + handRX) * 0.5 + 3.2;
  float elbowRY = (shRY + handRY) * 0.5 + 1.5;
  
  // Hitung koordinat pinggul kiri/kanan, lutut, dan kaki penari
  float hipLX = hipX - 4.5;
  float hipLY = hipY - hipTilt;
  float hipRX = hipX + 4.5;
  float hipRY = hipY + hipTilt;
  
  float footY = -jump * 0.45;
  float kneeBend = (jump * 0.22) + (squat * 0.5);
  
  float kneeLX = hipLX - 1.5 - kneeBend;
  float kneeLY = (hipLY + footY) * 0.5;
  float footLX = -7.0 - (squat * 0.15);
  
  float kneeRX = hipRX + 1.5 + kneeBend;
  float kneeRY = (hipRY + footY) * 0.5;
  float footRX = 7.0 + (squat * 0.15);
  
  // TAHAP 1: Gambar lapisan garis tepi (Outline) warna Hitam yang lebih tebal
  dancerSprite.stroke(0);
  dancerSprite.fill(0);
  
  dancerSprite.strokeWeight(2.8);
  dancerSprite.ellipse(headX, headY, 13.5, 15); // Kepala (outline hitam)
  dancerSprite.strokeWeight(4.8);
  dancerSprite.line(headX, headY + 6, neckX, neckY); // Leher
  
  dancerSprite.quad(shLX, shLY, shRX, shRY, hipRX, hipRY, hipLX, hipLY); // Badan/Torso
  
  dancerSprite.strokeWeight(4.5);
  dancerSprite.line(shLX, shLY, elbowLX, elbowLY);   // Lengan atas kiri
  dancerSprite.line(elbowLX, elbowLY, handLX, handLY); // Lengan bawah kiri
  dancerSprite.line(shRX, shRY, elbowRX, elbowRY);   // Lengan atas kanan
  dancerSprite.line(elbowRX, elbowRY, handRX, handRY); // Lengan bawah kanan
  
  dancerSprite.strokeWeight(4.8);
  dancerSprite.line(hipLX, hipLY, kneeLX, kneeLY);   // Paha kiri
  dancerSprite.line(kneeLX, kneeLY, footLX, footY);  // Betis kiri
  dancerSprite.line(hipRX, hipRY, kneeRX, kneeRY);   // Paha kanan
  dancerSprite.line(kneeRX, kneeRY, footRX, footY);  // Betis kanan
  
  // TAHAP 2: Gambar lapisan bagian dalam warna Putih (yang nantinya diwarnai neon dengan perintah tint)
  dancerSprite.stroke(255);
  dancerSprite.fill(255);
  
  dancerSprite.strokeWeight(1.5);
  dancerSprite.ellipse(headX, headY, 11.5, 13); // Kepala dalam
  dancerSprite.strokeWeight(3.2);
  dancerSprite.line(headX, headY + 5, neckX, neckY); // Leher dalam
  
  dancerSprite.quad(shLX, shLY, shRX, shRY, hipRX, hipRY, hipLX, hipLY); // Badan dalam
  
  dancerSprite.strokeWeight(3.0);
  dancerSprite.line(shLX, shLY, elbowLX, elbowLY);
  dancerSprite.line(elbowLX, elbowLY, handLX, handLY);
  dancerSprite.ellipse(handLX, handLY, 3.8, 3.8); // Telapak tangan kiri
  
  dancerSprite.line(shRX, shRY, elbowRX, elbowRY);
  dancerSprite.line(elbowRX, elbowRY, handRX, handRY);
  dancerSprite.ellipse(handRX, handRY, 3.8, 3.8); // Telapak tangan kanan
  
  dancerSprite.strokeWeight(3.4);
  dancerSprite.line(hipLX, hipLY, kneeLX, kneeLY);
  dancerSprite.line(kneeLX, kneeLY, footLX, footY);
  dancerSprite.line(footLX, footY, footLX - 3.5, footY); // Telapak kaki kiri
  
  dancerSprite.line(hipRX, hipRY, kneeRX, kneeRY);
  dancerSprite.line(kneeRX, kneeRY, footRX, footY);
  dancerSprite.line(footRX, footY, footRX + 3.5, footY); // Telapak kaki kanan
  
  dancerSprite.endDraw();
}

// Menggambar Bola Disko yang berputar beserta pancaran sinarnya di atas panggung
void drawDiscoBallCenter() {
  pushMatrix();
  translate(0, 0, 240);                         // Posisikan bola disko melayang di ketinggian Z = 240
  
  rotateZ(-rotZ);                               // Hadapkan bola disko lurus ke arah kamera
  rotateX(-rotX);
  
  // Gambar tali gantungan bola disko
  stroke(100);
  strokeWeight(2);
  line(0, -150, 0, -30);
  
  // Hitung tambahan kecepatan putar dari dentuman musik & energi joget kita
  noStroke();
  float audioBoost = (hasMusic && song != null && song.isPlaying()) ? song.mix.level() * 0.15 : 0;
  ballAngle += 0.01 + (totalEnergy * 0.05) + audioBoost;
  
  // Gambar 8 sorot sinar lampu berbentuk segitiga transparan yang ikut berputar
  fill(255, 255, 180, 25 + int(totalEnergy * 35));
  for (int i = 0; i < 8; i++) {
    float angle = ballAngle + i * (TWO_PI / 8);
    float beamX = cos(angle) * 210;
    float beamY = sin(angle) * 210;
    triangle(0, 0, beamX - 30, beamY + 140, beamX + 30, beamY + 140);
  }
  
  // Gambar lingkaran dasar bola disko
  fill(220);
  stroke(60);
  strokeWeight(1.5);
  ellipse(0, 0, 55, 55);
  
  // Gambar kotak-kotak cermin mengkilap di permukaan bola disko
  int grid = 5;
  stroke(100);
  strokeWeight(0.8);
  for (int i = -grid; i <= grid; i++) {
    for (int j = -grid; j <= grid; j++) {
      float px = i * 4.8;
      float py = j * 4.8;
      
      if (px * px + py * py < 576) {            // Pastikan kotak cermin hanya digambar di dalam area lingkaran bola
        float shine = sin(ballAngle * 4 + px + py) * 127 + 128; // Efek kilauan cahaya berkedip
        fill(shine, shine, shine + 40);
        rect(px - 2, py - 2, 4, 4);
      }
    }
  }
  
  popMatrix();
}


// ============================================================================
// FUNGSI MENGGAMBAR KERANGKA KAMERA & TAMPILAN UI (LAYAR & MENU LAGU)
// ============================================================================

// Menggambar garis tulang dan titik sendi di atas kotak tampilan kamera webcam
void drawConnectedCameraSkeleton(float camW, float camH) {
  float sx = camW / 320.0;                      // Skala perbesaran lebar dari 320 ke 360 pixel
  float sy = camH / 240.0;                      // Skala perbesaran tinggi dari 240 ke 270 pixel
  
  // Warna kerangka: Kuning/Oranye saat diam terkunci, berubah jadi Hijau/Biru Neon saat aktif bergerak
  color boneColor = isUserStill ? color(255, 210, 0, 220) : color(0, 255, 140, 230);
  color jointColor = isUserStill ? color(255, 140, 0) : color(0, 220, 255);
  
  // Gambar bayangan hitam garis tulang supaya kerangka terlihat jelas di latar terang maupun gelap
  stroke(0, 180);
  strokeWeight(6);
  drawSkeletonLines(sx, sy);
  
  // Gambar garis tulang utama
  stroke(boneColor);
  strokeWeight(3.5);
  drawSkeletonLines(sx, sy);
  
  // Gambar lingkaran penanda Kepala
  noFill();
  stroke(0, 180);
  strokeWeight(5);
  ellipse(15 + skelHeadX * sx, 15 + skelHeadY * sy, 48, 58);
  stroke(boneColor);
  strokeWeight(3);
  ellipse(15 + skelHeadX * sx, 15 + skelHeadY * sy, 48, 58);
  
  // Gambar titik-titik bulatan sendi tubuh (leher, bahu, siku, tangan, pinggul, lutut)
  fill(jointColor);
  stroke(0);
  strokeWeight(1.5);
  float[] jx = {
    skelNeckX, skelShLX, skelShRX, skelElbLX, skelElbRX, 
    skelHandLX, skelHandRX, skelHipLX, skelHipRX, skelKneeLX, skelKneeRX
  };
  float[] jy = {
    skelNeckY, skelShLY, skelShRY, skelElbLY, skelElbRY, 
    skelHandLY, skelHandRY, skelHipLY, skelHipRY, skelKneeLY, skelKneeRY
  };
  
  for (int i = 0; i < jx.length; i++) {
    ellipse(15 + jx[i] * sx, 15 + jy[i] * sy, 9, 9);
  }
}

// Menghubungkan titik-titik sendi menjadi garis tulang tubuh yang utuh
void drawSkeletonLines(float sx, float sy) {
  // Garis kepala ke leher, dan tulang punggung (leher ke pinggul tengah)
  line(15 + skelHeadX * sx, 15 + (skelHeadY + 21) * sy, 15 + skelNeckX * sx, 15 + skelNeckY * sy);
  line(15 + skelNeckX * sx, 15 + skelNeckY * sy, 15 + skelHipX * sx, 15 + skelHipY * sy);
  
  // Garis bentang bahu (kiri ke kanan) dan garis pinggul (kiri ke kanan)
  line(15 + skelShLX * sx, 15 + skelShLY * sy, 15 + skelShRX * sx, 15 + skelShRY * sy);
  line(15 + skelHipLX * sx, 15 + skelHipLY * sy, 15 + skelHipRX * sx, 15 + skelHipRY * sy);
  
  // Garis sisi samping badan (bahu ke pinggul)
  line(15 + skelShLX * sx, 15 + skelShLY * sy, 15 + skelHipLX * sx, 15 + skelHipLY * sy);
  line(15 + skelShRX * sx, 15 + skelShRY * sy, 15 + skelHipRX * sx, 15 + skelHipRY * sy);
  
  // Garis lengan kiri (bahu -> siku -> tangan kiri)
  line(15 + skelShLX * sx, 15 + skelShLY * sy, 15 + skelElbLX * sx, 15 + skelElbLY * sy);
  line(15 + skelElbLX * sx, 15 + skelElbLY * sy, 15 + skelHandLX * sx, 15 + skelHandLY * sy);
  
  // Garis lengan kanan (bahu -> siku -> tangan kanan)
  line(15 + skelShRX * sx, 15 + skelShRY * sy, 15 + skelElbRX * sx, 15 + skelElbRY * sy);
  line(15 + skelElbRX * sx, 15 + skelElbRY * sy, 15 + skelHandRX * sx, 15 + skelHandRY * sy);
  
  // Garis kaki kiri (pinggul -> lutut -> telapak kaki kiri)
  line(15 + skelHipLX * sx, 15 + skelHipLY * sy, 15 + skelKneeLX * sx, 15 + skelKneeLY * sy);
  line(15 + skelKneeLX * sx, 15 + skelKneeLY * sy, 15 + skelFootLX * sx, 15 + skelFootLY * sy);
  
  // Garis kaki kanan (pinggul -> lutut -> telapak kaki kanan)
  line(15 + skelHipRX * sx, 15 + skelHipLY * sy, 15 + skelKneeRX * sx, 15 + skelKneeRY * sy);
  line(15 + skelKneeRX * sx, 15 + skelKneeRY * sy, 15 + skelFootRX * sx, 15 + skelFootRY * sy);
}

// Menggambar seluruh tampilan UI 2D di atas layar (Kamera, Bar Energi, Judul, Status, Menu Lagu)
void drawUI() {
  hint(DISABLE_DEPTH_TEST);                     // Matikan mode 3D sementara agar UI selalu tampil paling depan
  
  float camW = 360; 
  float camH = 270; 
  
  stroke(0);
  strokeWeight(2);
  
  // 1. Tampilkan video kamera webcam (dibalik horizontal scale(-1, 1) seperti bercermin)
  if (cam != null && cam.width > 0) {
    pushMatrix();
    translate(15 + camW, 15);
    scale(-1, 1);
    image(cam, 0, 0, camW, camH);
    popMatrix();
    
    // Gambar kerangka tubuh di atas video kamera
    drawConnectedCameraSkeleton(camW, camH);
    
    // Bingkai kotak hitam kamera
    noFill();
    stroke(0);
    strokeWeight(2);
    rect(15, 15, camW, camH);
    
    // Gambar Bar Energi Joget berwarna biru toska di bawah kotak kamera
    fill(230);
    noStroke();
    rect(15, 15 + camH + 8, camW, 12);
    fill(0, 200, 220);
    rect(15, 15 + camH + 8, camW * totalEnergy, 12);
  } else {
    // Tampilan kotak abu-abu sementara saat kamera baru mulai dinyalakan
    fill(230);
    rect(15, 15, camW, camH);
    fill(80);
    textAlign(CENTER, CENTER);
    textSize(14);
    text("Menyalakan Kamera...", 15 + camW/2, 15 + camH/2);
  }
  
  // 2. Tampilkan Judul & Status Pelacakan Tubuh di pojok kanan atas
  fill(0);
  textAlign(RIGHT, TOP);
  textSize(20);
  text("Tugas PBL Kelompok 1", width - 34, 25);
  
  textSize(13);
  if (neutralHeadX < 0) {
    fill(100);
    text("Status: Mengkalibrasi Posisi Tegak...", width - 34, 55);
  } else if (isUserStill) {
    fill(200, 120, 0);
    text("Status: DIAM TERKUNCI (Tekan SPASI untuk kalibrasi ulang)", width - 34, 55);
  } else {
    fill(0, 150, 0);
    text("Status: Tangan & Tubuh Sinkron!", width - 34, 55);
  }
  
  // Tampilkan informasi mode lantai & petunjuk tombol keyboard
  fill(90);
  textSize(11);
  if (hasMusic) {
    String modeName = (floorMode == 0) ? "1: Beat Warna" : (floorMode == 1 ? "2: Equalizer FFT" : "3: Gelombang Audio");
    text("Mode Lantai [" + modeName + "] | Tekan 1/2/3 Ganti Pola | M: Play/Pause", width - 34, 78);
  } else {
    text("Pilih lagu di bawah untuk memulai musik & visualizer lantai", width - 34, 78);
  }
  
  // 3. Gambar Menu Pilihan Lagu (Playlist) di sebelah kanan
  drawSongSelectorUI();
  
  hint(ENABLE_DEPTH_TEST);                      // Aktifkan kembali mode kedalaman 3D
}

// Menggambar daftar tombol pilihan lagu di sebelah kanan layar
void drawSongSelectorUI() {
  textAlign(LEFT, CENTER);
  fill(40);
  textSize(13);
  text("Pilih Lagu Disco (" + songFiles.size() + " tersedia):", menuX, menuY + 10);
  
  // Kalau folder 'data' kosong (belum ada file .mp3/.wav), tampilkan pesan panduan
  if (songFiles.size() == 0) {
    fill(245);
    stroke(180);
    strokeWeight(1);
    rect(menuX, menuY + 26, menuW, 55, 8);
    
    fill(110);
    textSize(11);
    textAlign(CENTER, CENTER);
    text("Belum ada file .mp3 di folder 'data'.\nTarik file .mp3 ke jendela Processing lalu Run ulang.", menuX + menuW/2, menuY + 53);
    return;
  }
  
  // Gambar tombol untuk masing-masing lagu (maksimal 6 lagu yang ditampilkan)
  int maxVisible = min(songFiles.size(), 6);
  for (int i = 0; i < maxVisible; i++) {
    float by = menuY + 26 + i * (btnH + btnGap);
    boolean isHovered = (mouseX >= menuX && mouseX <= menuX + menuW &&
                         mouseY >= by && mouseY <= by + btnH);
    boolean isSelected = (selectedSongIdx == i);
    
    // Atur warna tombol: Hijau toska jika sedang diputar, Biru muda jika ditunjuk mouse, Abu terang jika biasa
    if (isSelected) {
      fill(0, 180, 140);
      stroke(0, 120, 90);
    } else if (isHovered) {
      fill(230, 245, 255);
      stroke(0, 150, 220);
    } else {
      fill(248);
      stroke(190);
    }
    strokeWeight(1.5);
    rect(menuX, by, menuW, btnH, 8);            // Gambar kotak tombol dengan sudut melengkung (radius 8)
    
    // Hapus akhiran .mp3/.wav dan potong judul kalau terlalu panjang supaya rapi di dalam tombol
    String rawName = songFiles.get(i);
    String displayName = rawName.substring(0, rawName.lastIndexOf('.'));
    if (displayName.length() > 30) {
      displayName = displayName.substring(0, 27) + "...";
    }
    
    // Tambahkan ikon Play (▶) atau Pause (❚❚) pada lagu yang sedang aktif
    String prefix = (i + 1) + ". ";
    if (isSelected && song != null) {
      prefix = song.isPlaying() ? "▶ " : "❚❚ ";
    }
    
    fill(isSelected ? 255 : 30);
    textSize(12);
    textAlign(LEFT, CENTER);
    text(prefix + displayName, menuX + 12, by + btnH / 2 - 1);
  }
  
  // Gambar tombol merah "Hentikan Lagu" di bawah daftar lagu jika sedang ada musik yang dipilih
  if (hasMusic) {
    float stopY = menuY + 26 + maxVisible * (btnH + btnGap) + 4;
    boolean hoverStop = (mouseX >= menuX && mouseX <= menuX + menuW &&
                         mouseY >= stopY && mouseY <= stopY + 28);
    fill(hoverStop ? color(255, 220, 220) : color(250, 235, 235));
    stroke(210, 80, 80);
    strokeWeight(1);
    rect(menuX, stopY, menuW, 28, 6);
    
    fill(180, 30, 30);
    textSize(11);
    textAlign(CENTER, CENTER);
    text("■ Hentikan Lagu (Kembali ke Mode Otomatis)", menuX + menuW / 2, stopY + 13);
  }
}

// ============================================================================
// FUNGSI STOP: Dijalankan otomatis saat jendela aplikasi ditutup
// ============================================================================
void stop() {
  if (song != null) song.close();               // Matikan lagu agar suara tidak nyangkut
  if (minim != null) minim.stop();              // Matikan mesin audio Minim
  super.stop();
}
