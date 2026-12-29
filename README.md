# SmartPass Mobile

Aplikasi Flutter e-ticketing QR dengan dua role: **customer** dan **officer**.
Dibangun dengan GetX, Dio, `flutter_secure_storage`, `envied`,
`sqflite_sqlcipher`, `qr_flutter`, `mobile_scanner`, dan `printing`.

## Fitur

| Role | Fitur |
|---|---|
| Customer | Login, katalog event + search debounce + pull-to-refresh, checkout, upload bukti bayar (kamera/galeri), wallet tiket, QR offline, ekspor PDF |
| Officer | Login, scan QR kamera, validasi real-time, input kode manual, anti double-scan |
| Semua | Sesi tersimpan aman, auto-logout saat 401, routing berbasis role |

## Versi

- Kode ini diuji dengan **Flutter 3.50.1 / Dart 3.14** yang tersedia di
  environment pengembangan.
- Modul praktikum menyebut Flutter 3.29.3 via FVM. Struktur, package, dan
  perilaku aplikasi tetap sama; jika dosen mewajibkan versi tersebut, pasang
  FVM lalu jalankan `fvm use 3.29.3` sebelum `flutter pub get`. Beberapa
  dependency mungkin perlu diturunkan versinya agar kompatibel dengan Dart 3.7.

## Menjalankan

```bash
cd smartpass_mobile
cp .env.example .env
# Android Emulator:
# BASE_URL=http://10.0.2.2:8000
# iOS Simulator:
# BASE_URL=http://127.0.0.1:8000
# Perangkat fisik: http://<IP-LAN-laptop>:8000

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Backend harus berjalan lebih dulu. Lihat
[`../smartpass_api/README.md`](../smartpass_api/README.md).

### Base URL

`BASE_URL` dibaca dari `.env` melalui `envied` dan di-obfuscate saat build.
Tidak ada URL yang di-hardcode di UI/provider. Jika `PORT` backend diubah,
ubah `.env` lalu jalankan ulang build_runner.

| Target | Nilai |
|---|---|
| Android Emulator | `http://10.0.2.2:8000` |
| iOS Simulator | `http://127.0.0.1:8000` |
| Device fisik (WiFi sama) | `http://<IP-LAN-laptop>:8000` |

### Ganti server tanpa build ulang

Alamat server bisa diubah saat aplikasi berjalan lewat **Atur server** di
layar Masuk atau menu akun petugas. Alamat kustom wajib HTTPS dan diuji ke
`/healthz` lebih dulu. Saat server berganti, sesi dan cache tiket lama
dihapus sehingga pengguna perlu masuk kembali.

Untuk demo dari jaringan seluler tanpa domain sendiri, jalankan backend lalu
buka Quick Tunnel Cloudflare:

```bash
cloudflared tunnel --url http://localhost:8000
```

Salin alamat `https://<nama-acak>.trycloudflare.com` dari terminal ke kolom
alamat server. Alamat Quick Tunnel berganti setiap `cloudflared` dijalankan
ulang, jadi cukup tempel alamat baru tanpa build ulang APK. Laptop, backend,
dan proses `cloudflared` harus tetap menyala. Hanya port API (8000) yang
di-tunnel; jangan pernah membuka port MySQL. Quick Tunnel bersifat publik
selama berjalan dan tidak menjamin ketersediaan.

## Build release

R8/resource shrinking sudah aktif dan build release wajib memakai obfuscation:

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
```

Build release menolak `BASE_URL` non-HTTPS kecuali `ALLOW_INSECURE_BASE_URL=true`
dinyalakan secara eksplisit untuk demo lokal. Jangan aktifkan opsi itu untuk
aplikasi yang didistribusikan.

Simpan folder `build/symbols` secara privat agar stack trace crash tetap bisa
dibaca; jangan pernah commit folder itu.

Signing release dibaca dari `android/key.properties` (tidak di-commit).
Cara termudah, jalankan wizard dari folder `smartpass_mobile`:

```bash
./scripts/setup_release_signing.sh
```

Wizard membuat keystore di luar repo (default `~/smartpass-upload.jks`),
menulis `key.properties`, memverifikasi password, dan menawarkan build release
sebagai uji akhir. Format `key.properties` yang dihasilkan:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/path/ke/smartpass-upload.jks
```

Alternatif manual, buat keystore sendiri:

```bash
keytool -genkey -v -keystore ~/smartpass-upload.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Tanpa `key.properties`, build release tetap berjalan tetapi memakai debug key
dan **tidak boleh didistribusikan**.

## Certificate pinning

Isi `CERT_PIN_SHA256` di `.env` (hex SHA-256 dari sertifikat leaf server) untuk
mengaktifkan pinning saat `BASE_URL` memakai HTTPS. Kosongkan saat development.
Saat pin aktif, sistem CA tidak dipercaya: sertifikat yang di-pin menjadi satu-
satunya trust anchor dan dicek saat TLS handshake, sebelum request (termasuk
bearer token) dikirim. Beberapa fingerprint boleh diisi dipisah koma agar
certificate lama dan penggantinya sama-sama valid selama rotasi. Pinning hanya
berlaku untuk host HTTPS bawaan dari `BASE_URL`; alamat kustom yang diatur saat
aplikasi berjalan, termasuk Quick Tunnel, memakai verifikasi TLS sistem.

Fingerprint harus diperbarui setiap sertifikat server diperbarui:

```bash
openssl s_client -connect host:443 </dev/null 2>/dev/null |
  openssl x509 -noout -fingerprint -sha256
```

## Desain v4 — Sasirangan Press

[Desain FigCraft](../design/smartpass-redesign-v4.figcraft) ·
[Pratinjau Flutter dengan data uji](../design/flutter-v4/smartpass-mobile.png)

- Inter untuk judul dan teks, JetBrains Mono untuk kode tiket. Aplikasi
  memuat huruf dan ilustrasi dari aset lokal, termasuk saat offline.
- `EventSummary` menampilkan judul, waktu, lokasi, dan sampul yang sama di
  checkout, pembayaran, dan Tiket Saya. Acara tanpa sampul khusus memakai
  ilustrasi jembatan.
- Layar pembayaran memakai nomor pesanan dan total dari API. Petunjuk
  15 menit mengikuti nilai bawaan `ORDER_HOLD_MINUTES`. Respons pesanan
  mobile belum memuat batas waktu atau nomor rekening.
- Tiket Saya memisahkan tiket aktif dan riwayat pemakaian. **Cetak / simpan**
  membuka dialog cetak sistem. Pilihan menyimpan PDF bergantung pada perangkat.

## Tema (Light / Dark / Ikuti HP)

Aplikasi mendukung tiga mode tema yang bisa dipilih dari ikon tema di header
Home dan Login:

- **Ikuti tema HP** (default) — mengikuti `ThemeMode.system`.
- **Terang** dan **Gelap** — pilihan disimpan di secure storage dan dipulihkan
  saat aplikasi dibuka.

Warna antarmuka berasal dari `AppColors` lewat `context.colors`. Di kedua
tema, kode QR tetap hitam di atas putih dan pemindai memakai latar gelap.

## Akun demo

| Role | Email | Password |
|---|---|---|
| Customer | `customer@smartpass.id` | `password123` |
| Officer | `officer@smartpass.id` | `password123` |

Pilih **Demo pembeli** atau **Demo petugas** untuk mengisi formulir, lalu
tekan **Masuk**.

## Struktur

```text
lib/
├── main.dart                     # AppBinding + GetMaterialApp
└── app/
    ├── core/
    │   ├── config/               # envied (BASE_URL), validasi server_url
    │   ├── network/              # DioClient, ApiException
    │   ├── storage/              # SessionStorage, SecureStorage, server URL
    │   ├── theme/app_theme.dart  # token warna + peran tipografi v4
    │   ├── utils/formatters.dart
    │   └── widgets/              # perforasi tiket, sampul event, stitch motif
    ├── data/
    │   ├── models/               # user, event, order, ticket, result
    │   ├── providers/            # ApiProvider, LocalTicketProvider
    │   └── repositories/         # auth, event, order, ticket
    ├── modules/
    │   ├── auth/                 # controller, splash, login
    │   ├── customer_home/        # katalog + search + refresh
    │   ├── order/                # checkout + upload bukti
    │   ├── my_tickets/           # wallet + QR + PDF
    │   ├── officer_scanner/      # kamera + validasi
    │   ├── server_settings/      # pengaturan alamat server + health check
    │   └── shared/               # halaman 404
    └── routes/                   # AppRoutes, AppPages, middleware
```

Lapisan mengikuti aturan **View → Controller → Repository → Provider →
Dio/sqflite**. Controller tidak memanggil Dio secara langsung.

Aset desain v4 yang dibundel:

```text
assets/
├── fonts/          # Inter, JetBrains Mono
└── illustrations/  # PNG lokal untuk login, acara dan tiket
```

## Pengujian

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Test yang tersedia:

- parsing model dan formatter;
- `AuthController` dengan fake storage/API (login sukses, gagal, role
  officer, logout offline);
- `HttpApiProvider` dengan `http_mock_adapter` (login, 401, 422 tiket,
  events kosong);
- widget test LoginView (render, validasi, tombol akun demo);
- hasil pemindaian valid, sudah dipakai, dan tidak valid;
- widget test katalog, checkout, dan Tiket Saya (termasuk mode offline:
  banner, tiket cache, dan QR lokal);
- `LocalTicketProvider` dengan `sqflite_common_ffi`: round-trip baris datar,
  isolasi cache per user, kunci di secure storage, dan pembersihan database
  lama;
- validasi URL server, health probe `/healthz`, `ServerSettingsController`,
  dan widget sheet pengaturan server (validasi, uji koneksi, ganti server,
  pembersihan sesi, serta layar sempit dengan keyboard).

### Uji manual di emulator

1. Jalankan backend di port 8000.
2. `flutter run` pada emulator.
3. Login customer → cek katalog → pilih event → buat order → upload bukti →
   lihat tiket dan QR → bagikan PDF.
4. Logout, login officer → scan QR tiket → hasil valid → scan ulang → hasil
   “Tiket sudah digunakan”.
5. Tutup dan buka ulang aplikasi → sesi masih tersimpan.
6. Matikan backend → buka Tiket Saya → tiket tetap tampil dari cache
   SQLCipher.

## Konfigurasi Android & iOS

- `minSdk = 23`, permission `INTERNET` dan `CAMERA`.
- Cleartext HTTP hanya diizinkan pada build debug/profile (backend lokal);
  build release memakai default platform yang memblokir HTTP.
- `allowBackup=false` agar sesi dan cache tidak ikut backup.
- iOS: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, dan
  `NSAllowsLocalNetworking`.
- Untuk produksi: gunakan HTTPS, signing key sendiri, dan build
  `--obfuscate` seperti di bagian **Build release**.

## Catatan

- Token disimpan di Keychain/Keystore melalui `flutter_secure_storage`
  (Android: RSA OAEP + AES-GCM).
- Interceptor 401 membersihkan sesi dan kembali ke login, kecuali request
  `/login` dan `/logout`.
- Tiket disimpan per user di database SQLCipher; kunci acak disimpan di
  secure storage, jadi file `.db` tidak bisa dibaca tanpa keystore perangkat.
- QR dapat dirender tanpa jaringan.
- PDF dibuat dengan `pdf` dan dibagikan lewat `printing`.
- `mobile_scanner` memakai `DetectionSpeed.noDuplicates`; controller juga
  memberi jeda 3 detik untuk kode yang sama.
- Emulator tanpa kamera tetap dapat diuji melalui **Input Kode Manual**.
- Akun `admin` hanya untuk panel web; aplikasi mobile menolak login admin
  dengan pesan yang jelas agar tidak terjadi redirect loop.
- Build APK pertama kali mengunduh Gradle, dependency Android, dan NDK 28.2
  (sekitar 2,2 GB). Pastikan disk memiliki ruang kosong yang cukup sebelum
  menjalankan `flutter build apk --debug`.
