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
└── 🌐 backend/               # REST API + Portal Web Admin (Laravel 13)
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

### 8. Portal Web Admin Kemahasiswaan TRPL (Laravel)
Admin **tidak** menggunakan aplikasi mobile. Seluruh fitur admin ada di portal web `/admin`:
- **Beranda**: statistik mahasiswa terdaftar, master NPM, lomba dibuka, tim merekrut, pengajuan menunggu, lomba dengan deadline terdekat, tim yang mencari anggota, dan mahasiswa baru.
- **Lomba**: tambah, edit, hapus lomba, plus opsi kirim notifikasi lomba baru ke semua mahasiswa.
- **Tim**: pantau semua tim, anggota, riwayat pengajuan/undangan, ubah status, atau hapus tim.
- **Mahasiswa**: lihat profil, skill, dan portofolio; tandai verifikasi; reset kata sandi (sekaligus mengeluarkan sesi aplikasi); hapus akun.
- **Master NPM**: kelola whitelist NPM untuk registrasi, termasuk impor CSV (`npm,nama,angkatan,kelas,status`).
- **Pengumuman**: broadcast notifikasi ke seluruh mahasiswa, dengan riwayat pengiriman.

---

## 🛠️ Arsitektur & Teknologi

| Bagian | Teknologi |
| :--- | :--- |
| Aplikasi mahasiswa | Flutter + Riverpod, HTTP ke REST API Laravel (token Sanctum) |
| REST API | Laravel 13, Sanctum, SQLite/MySQL |
| Portal admin | Laravel Blade + Tailwind CSS v4 (Vite), login session khusus role `admin` |

```
frontend/lib/
├── core/
│   ├── api/          # ApiClient, ApiException, TokenStorage, parsing helper
│   ├── config/       # ApiConfig (base URL, override via --dart-define)
│   ├── constants/    # Warna, roles, skills, status lomba
│   ├── theme/ utils/ widgets/
├── models/           # User, Competition, Team, Request, Invitation, Notification, Chat (fromApiJson)
├── services/         # Auth, Competition, Team, Recruitment, Profile, Notification/Chat, SessionStore
├── providers/        # Riverpod providers (FutureProvider ke API, polling chat)
└── features/         # auth, dashboard, competitions, teams, recruitment, students, profile, chat, notifications

backend/
├── app/Http/Controllers/Api/    # REST API untuk aplikasi Flutter
├── app/Http/Controllers/Admin/  # Portal web admin
├── resources/views/admin/       # Tampilan Blade portal admin
└── routes/api.php, routes/web.php
```

---

## 🔑 Akun Uji Coba (dari `DatabaseSeeder`)

| Role | Email | Kata Sandi | Masuk lewat |
| :--- | :--- | :--- | :--- |
| Mahasiswa (Ketua *Garuda Dev TRPL*) | `budi.santoso@mhs.trpl.ac.id` | `password123` | Aplikasi Flutter |
| Mahasiswa (Ketua *Aurora Studio*) | `siti.aminah@mhs.trpl.ac.id` | `password123` | Aplikasi Flutter |
| Mahasiswa (Anggota *Garuda Dev TRPL*) | `fajar.nugraha@mhs.trpl.ac.id` | `password123` | Aplikasi Flutter |
| Admin TRPL | `admin@trpl.ac.id` | `password123` | Portal web `/admin` |

> Akun admin ditolak oleh aplikasi mobile, dan akun mahasiswa ditolak oleh portal admin.
>
> **Uji registrasi NPM:** daftarkan NPM `2315061011` (Rizky Pratama) atau `2415061001` (Dimas Setiawan) dari master data. NPM di luar master akan ditolak.

---

## 🚀 Cara Menjalankan

### Backend & portal admin
```bash
cd backend
composer install
cp .env.example .env && php artisan key:generate   # sekali saja
php artisan migrate --seed
npm install && npm run build                        # aset Tailwind portal admin
php artisan serve                                   # http://localhost:8000/admin
php artisan test
```

### Aplikasi mahasiswa (Flutter)
```bash
cd frontend
flutter pub get
flutter test
flutter run                                          # emulator Android otomatis memakai http://10.0.2.2:8000/api
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api   # perangkat fisik
```
