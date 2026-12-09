#!/usr/bin/env bash
# Jalankan di server (VPS atau Terminal cPanel) dari folder backend:
#   bash deploy/deploy.sh            -> update kode biasa
#   bash deploy/deploy.sh --first    -> deploy pertama (isi master NPM)
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
    echo "File .env belum ada. Salin dulu: cp .env.production.example .env lalu isi DB_*." >&2
    exit 1
fi

php artisan down --retry=30 || true

composer install --no-dev --optimize-autoloader --no-interaction

if ! grep -q '^APP_KEY=base64:' .env; then
    php artisan key:generate --force
fi

php artisan migrate --force

if [ "${1:-}" = "--first" ]; then
    # Hanya master NPM mahasiswa; DatabaseSeeder berisi akun demo ber-password123,
    # jadi JANGAN dijalankan di produksi.
    php artisan db:seed --class=StudentSeeder --force
fi

# Link public/storage -> storage/app/public (avatar, sertifikat)
[ -e public/storage ] || php artisan storage:link

# Aset Tailwind portal admin: build di server bila ada npm,
# kalau tidak, upload folder public/build hasil `npm run build` dari laptop.
if command -v npm >/dev/null 2>&1; then
    npm ci && npm run build
fi

chmod -R ug+rwx storage bootstrap/cache

php artisan optimize:clear
php artisan optimize

php artisan up
echo "Selesai. Cek: https://skilllink.biz.id/up"
