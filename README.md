# 💀 Skull Link - Platform Kolaborasi & Tim Lomba Mahasiswa TRPL

**Skull Link** adalah platform kolaborasi & pencarian tim lomba khusus mahasiswa/i **Teknologi Rekayasa Perangkat Lunak (TRPL)**, yang terdiri dari **Mobile Frontend (Flutter)** dan **Backend & Web Portal (Laravel)**.

---

## 📂 Struktur Monorepo Proyek

Proyek ini terbagi menjadi dua direktori utama:

```text
Skull Link/
├── 📱 frontend/              # Aplikasi Mobile Flutter (Android / iOS)
│   ├── android/              # Konfigurasi native Android
│   ├── lib/                  # Source code Flutter (Riverpod, Clean Architecture)
│   ├── test/                 # Unit & widget tests Flutter
│   └── pubspec.yaml          # Dependensi Flutter
│
└── 🌐 backend/               # Backend REST API & Web Portal (Laravel 11+)
    ├── app/                  # Controller, Models, Services, Middleware
    ├── routes/               # API routes (api.php) & Web routes (web.php)
    ├── database/             # Migrations & Seeders
    └── composer.json         # Dependensi Laravel & PHP
```

---

## 🌟 Fitur Utama

### 1. Sistem Pengguna & Verifikasi Mahasiswa TRPL
- **Verifikasi Berbasis NPM**: Hanya mahasiswa dengan NPM yang terdaftar pada database resmi master TRPL yang dapat membuat akun.
- **Validasi Satu NPM Satu Akun**: Mencegah duplikasi akun dan pendaftar anonim/luar jurusan.
- **Role-based Authentication**: Hak akses aman terpisah antara Mahasiswa (`user`) dan Admin Kemahasiswaan (`admin`).
- Login, Registrasi cerdas (auto-detect nama & kelas dari NPM), Lupa Password, dan Verifikasi Akun.

### 2. Dashboard Modern & Global Search
- Sapaan personal kepada mahasiswa, status TRPL, dan indikator verifikasi.
- **Pencarian Global Terintegrasi**: Mencari secara simultan pada Lomba, Tim, Mahasiswa, dan Skill.
- **Rekomendasi Cerdas**: Rekomendasi tim yang sedang membutuhkan skill yang dimiliki oleh profil pengguna.
- Akses cepat: *Buat Tim*, *Cari Tim*, *Cari Mahasiswa*, *Tim Saya*.
- Daftar lomba terkurasi & tim yang sedang aktif merekrut anggota.

### 3. Eksplorasi & Manajemen Informasi Lomba
- Daftar kompetisi dengan filter Kategori (*Software Development, UI/UX, Mobile Apps, IoT, AI, CTF, dsb.*) dan Tingkat (*Kampus, Regional, Nasional, Internasional*).
- Detail kompetisi: Penyelenggara, deadline pendaftaran, hadiah, persyaratan lomba, dan tautan website resmi.
- Simpan lomba ke Bookmark/Favorit.
- Tombol cepat **"Buat Tim Berdasarkan Lomba Ini"**.
- Riwayat kompetisi tidak dihapus saat deadline lewat, status diperbarui dengan jelas.

### 4. Manajemen Tim & Rekrutmen
- **Buat Tim Lomba**: Menentukan nama tim, lomba yang diikuti, deskripsi, konsep ide, kuota anggota, serta checklist **Role** dan **Skill** yang dibutuhkan.
- **Pencarian Tim**: Filter berdasarkan nama lomba, kategori, skill yang dicari, role, dan ketersediaan kuota.
- **Alur Pengajuan Bergabung (Mahasiswa ➔ Tim)**: Mahasiswa mengajukan diri dengan memilih role & menuliskan pesan/alasan.
- **Keputusan Ketua Tim**: Ketua tim dapat meninjau profil calon anggota dan **Menerima** atau **Menolak** pengajuan. Saat diterima, kuota terisi dan anggota otomatis masuk ke ruang chat.
- **Undangan dari Ketua Tim (Ketua Tim ➔ Mahasiswa)**: Ketua tim dapat mencari mahasiswa berdasarkan skill lalu mengirimkan undangan resmi.

### 5. Portofolio & Pencarian Mahasiswa Berdasarkan Skill
- Profil profesional mahasiswa: Bio, angkatan, kelas, status ketersediaan (*Mencari Tim / Tidak*), link GitHub, LinkedIn, dan portofolio web.
- **Skill dengan Tingkatan**: Beginner, Intermediate, Advanced.
- **Portofolio Proyek**: Judul proyek, deskripsi, tech stack chips, link demo & repository.
- **Sertifikat Kompetensi**: Nama sertifikat, penerbit, tanggal, dan verifikasi kredensial.
- **Pencarian Mahasiswa**: Filter pencarian cerdas berdasarkan keahlian teknis (Flutter, Python, Figma, AI, dsb.), level, dan angkatan.

### 6. Ruang Komunikasi / Chat Tim Real-Time
- Ruang obrolan grup eksklusif untuk anggota tim yang telah diterima.
- Identitas pengirim, role tim, timestamp, dan notifikasi pesan.
- Daftar anggota tim dan informasi lomba yang sedang diikuti.

### 7. Notifikasi Real-Time
- Badge notifikasi belum dibaca.
- Notifikasi terklasifikasi: Undangan tim, pengajuan bergabung, status diterima/ditolak, info lomba baru, dan broadcast pengumuman admin.
- Klik notifikasi langsung membuka halaman tim atau lomba terkait.

### 8. Dashboard Admin Kemahasiswaan TRPL
- Ringkasan statistik ekosistem: Total akun terdaftar, total master mahasiswa TRPL, total lomba aktif, dan tim yang dibentuk.
- **Kelola Database Mahasiswa**: Tambah, edit, hapus data NPM, dan fitur impor data batch (CSV/List).
- **Kelola Kompetisi**: Tambah lomba baru, edit informasi, upload poster, dan atur status pendaftaran.
- **Broadcast Pengumuman**: Kirim pesan notifikasi serentak ke seluruh mahasiswa TRPL.

---

## 🛠️ Arsitektur & Teknologi

- **Framework**: Flutter 3.44.8 / Dart 3.12.2
- **State Management**: Flutter Riverpod (`ProviderScope`, `StreamProvider`, `Provider`)
- **Arsitektur**: Clean Feature-First Architecture
  ```
  lib/
  ├── core/
  │   ├── constants/    # Warna, tema, roles, skills, status lomba
  │   ├── theme/        # Tema clean minimalis beraksen biru modern
  │   ├── utils/        # Date & time formatters, string helpers
  │   └── widgets/      # Reusable widgets (Buttons, TextFields, Badges, Avatar, Empty States)
  ├── models/           # Data models (User, Student, Competition, Team, Request, Invite, Notif, Chat)
  ├── services/         # Repository & Reactive Database Engine
  ├── providers/        # Riverpod State Providers
  └── features/
      ├── auth/         # Splash, Onboarding, Login, Register, Verifikasi NPM, Lupa Password
      ├── dashboard/    # Beranda, Bottom Navigation Bar, Global Search
      ├── competitions/ # Daftar Lomba, Detail Lomba, Bookmark
      ├── teams/        # Buat Tim, Cari Tim, Detail Tim, Tim Saya
      ├── recruitment/  # Dialog Gabung, Permintaan Masuk, Undangan Tim
      ├── students/     # Pencarian Mahasiswa by Skill, Detail Profil, Dialog Undang
      ├── profile/      # Profil, Edit Bio, Kelola Skill, Proyek, Sertifikat, Pengaturan
      ├── chat/         # Group Chat Tim Real-Time
      ├── notifications/# Daftar Notifikasi & Quick Action Navigation
      └── admin/        # Dashboard Admin, Kelola Mhs, Kelola Lomba, Broadcast
  ```

---

## 🔑 Akun Uji Coba (Demo Mode Langsung)

Aplikasi telah dilengkapi dengan data *pre-seeded* resmi TRPL dan tombol **Akses Cepat Pengujian** di halaman Login:

| Role | Akun / Email | Kata Sandi | Keterangan |
| :--- | :--- | :--- | :--- |
| **Mahasiswa (Ketua Tim)** | `budi.santoso@mhs.trpl.ac.id` | `password123` | Mahasiswa TRPL 2022, Ketua Tim *Vortex Dev TRPL*, Skill Flutter & Firebase |
| **Mahasiswa (UI/UX)** | `siti.aminah@mhs.trpl.ac.id` | `password123` | Mahasiswa TRPL 2022, Ketua Tim *Aurora Studio*, Skill Figma & UI/UX |
| **Mahasiswa (Backend)** | `fajar.nugraha@mhs.trpl.ac.id` | `password123` | Mahasiswa TRPL 2022, Skill Node.js & PostgreSQL |
| **Admin TRPL** | `admin@trpl.ac.id` | `password123` | Admin Resmi TRPL dengan akses penuh ke Admin Dashboard |

> **Uji Coba Registrasi & Verifikasi NPM:**
> Coba daftarkan mahasiswa baru dengan NPM sampel yang belum terdaftar di akun: `2315061011` (Dimas Kurniawan) atau `2315061012` (Zahra Putri). Sistem akan langsung mengenali nama & kelas mahasiswa dari master data TRPL. Jika memasukkan NPM acak di luar data master TRPL, sistem akan menolak registrasi.

---

## 🛡️ Keamanan Database (Security Rules)

Aturan keamanan telah disediakan lengkap di direktori root:
- [`firestore.rules`](./firestore.rules):
  - Mahasiswa hanya dapat mengedit profil miliknya sendiri.
  - Role admin diproteksi dari pengubahan mandiri (*anti-tampering*).
  - Hanya akun terverifikasi yang dapat membuat tim, chat, dan mengirim pengajuan.
  - Hanya Admin yang memiliki akses tulis ke koleksi `competitions` dan `students`.
  - Akses chat tim terbatas secara ketat untuk anggota tim terkait.
- [`storage.rules`](./storage.rules):
  - Pembatasan ukuran file sertifikat, poster, dan foto profil (maks 5MB - 10MB) dengan validasi MIME image/pdf.

---

## 🚀 Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK telah terpasang:
   ```bash
   flutter --version
   ```
2. Ambil seluruh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan pengujian widget & unit test:
   ```bash
   flutter test
   ```
4. Jalankan aplikasi pada emulator atau perangkat Android / Windows:
   ```bash
   flutter run
   ```
#   p j b l  
 