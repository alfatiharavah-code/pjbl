# Deploy Skill Link ke `skilllink.biz.id`

| Bagian | URL produksi |
| :--- | :--- |
| Portal admin | `https://skilllink.biz.id/admin` |
| REST API (Flutter) | `https://skilllink.biz.id/api` |
| Health check | `https://skilllink.biz.id/up` |

Yang di-deploy ke server hanya folder **`backend/`** (Laravel + MySQL).
Aplikasi Flutter cukup di-build jadi APK. Build release otomatis memakai `https://skilllink.biz.id/api`.

---

## 0. Persiapan (di semua jenis hosting)

1. **DNS**: buat A record `skilllink.biz.id` (dan `www`) ke IP server/hosting.
2. **MySQL**: buat database + user, lalu beri user itu semua hak akses ke database tersebut.
3. **PHP 8.3+** dengan ekstensi `pdo_mysql`, `mbstring`, `openssl`, `fileinfo`, `gd`, `xml`, `curl`, `zip`, `bcmath`.
4. **.env**: salin `backend/.env.production.example` jadi `backend/.env` di server, lalu isi `DB_DATABASE`, `DB_USERNAME`, dan `DB_PASSWORD`.
   Jangan pernah meng-commit `.env` (sudah ada di `.gitignore`).

---

## A. VPS (Ubuntu + Nginx)

```bash
# Paket
sudo apt update
sudo apt install -y nginx mysql-server php8.3-fpm php8.3-{mysql,mbstring,xml,curl,zip,gd,bcmath,intl} unzip git certbot python3-certbot-nginx
curl -sS https://getcomposer.org/installer | php && sudo mv composer.phar /usr/local/bin/composer
# (opsional, untuk build CSS admin di server) Node.js 20+

# Database
sudo mysql -e "CREATE DATABASE skilllink CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'skilllink'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_KUAT';
GRANT ALL PRIVILEGES ON skilllink.* TO 'skilllink'@'localhost'; FLUSH PRIVILEGES;"

# Kode
sudo mkdir -p /var/www/skilllink && sudo chown $USER:www-data /var/www/skilllink
git clone <url-repo> /var/www/skilllink
cd /var/www/skilllink/backend
cp .env.production.example .env && nano .env     # isi DB_*

bash deploy/deploy.sh --first                     # composer, key, migrate, master NPM, storage:link, cache
php artisan admin:create admin@skilllink.biz.id  # akan diminta kata sandi
sudo chown -R $USER:www-data storage bootstrap/cache

# Nginx + SSL
sudo cp deploy/nginx-skilllink.conf /etc/nginx/sites-available/skilllink
sudo ln -s /etc/nginx/sites-available/skilllink /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
sudo certbot --nginx -d skilllink.biz.id -d www.skilllink.biz.id
```

Untuk update berikutnya: `git pull && bash deploy/deploy.sh`.

---

## B. Shared hosting / cPanel

1. **Upload kode**: unggah isi folder `backend/` ke `/home/<user>/skilllink` (di luar `public_html`), lewat *Git Version Control* atau zip + *File Manager*.
   Kalau hosting tidak punya Node.js, jalankan `npm run build` di laptop dulu lalu ikut upload folder `public/build`.
2. **Document root**: di *Domains*, arahkan document root `skilllink.biz.id` ke `/home/<user>/skilllink/public`.
   Kalau domain utama terkunci ke `public_html`, ganti isi `public_html/.htaccess` dengan ini:
   ```apache
   <IfModule mod_rewrite.c>
       RewriteEngine On
       RewriteRule ^(.*)$ /skilllink/public/$1 [L]
   </IfModule>
   ```
   Cara ini hanya berlaku kalau folder `skilllink` ada **di dalam** `public_html`. Lebih aman pakai document root.
3. **MySQL**: buat database dan user lewat *MySQL Databases*, lalu tambahkan user ke database dengan *ALL PRIVILEGES*.
4. **Versi PHP**: pilih PHP 8.3 di *MultiPHP Manager* / *Select PHP Version*.
5. **Terminal cPanel** (atau SSH):
   ```bash
   cd ~/skilllink
   cp .env.production.example .env && nano .env   # isi DB_*
   bash deploy/deploy.sh --first
   php artisan admin:create admin@skilllink.biz.id
   ```
   Kalau `storage:link` gagal karena symlink diblokir hosting, buat link dengan *File Manager*, atau minta support hosting mengaktifkannya.
   Tanpa link ini, avatar dan sertifikat tidak bisa tampil.
6. **SSL**: aktifkan *SSL/TLS Status* → *Run AutoSSL* (Let's Encrypt gratis).

---

## C. Build aplikasi Flutter (APK)

```bash
cd frontend
flutter build apk --release      # otomatis memakai https://skilllink.biz.id/api
# atau server lain:
flutter build apk --release --dart-define=API_BASE_URL=https://domain-lain/api
```

Mode debug (`flutter run`) tetap memakai server lokal.

---

## Checklist setelah deploy

- [ ] `https://skilllink.biz.id/up` menampilkan halaman hijau "Application up"
- [ ] `https://skilllink.biz.id/admin` bisa login dengan akun dari `admin:create`
- [ ] Registrasi mahasiswa dari APK dengan NPM yang ada di master data berhasil
- [ ] Upload avatar/sertifikat tampil (berarti `storage:link` berfungsi)
- [ ] `APP_DEBUG=false` dan `APP_ENV=production` di `.env`

> **Jangan jalankan `php artisan db:seed` tanpa `--class`** di produksi.
> `DatabaseSeeder` membuat akun demo dengan kata sandi `password123`, termasuk akun admin.
> Gunakan `--class=StudentSeeder` (master NPM) dan `admin:create`.
>
> Kalau domain lewat **Cloudflare** (awan oranye), set `TRUSTED_PROXIES=*` di `.env` dan mode SSL Cloudflare ke **Full (strict)**.
