<?php

use App\Models\User;
use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Hash;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('admin:create {email} {--name=Admin TRPL}', function (string $email) {
    $password = (string) $this->secret('Kata sandi admin (min. 8 karakter)');
    if (strlen($password) < 8) {
        $this->error('Kata sandi minimal 8 karakter.');

        return 1;
    }

    $user = User::firstOrNew(['email' => $email]);
    $user->forceFill([
        'name' => $this->option('name'),
        'password' => Hash::make($password),
        'role' => 'admin',
        'is_verified' => true,
        'email_verified_at' => now(),
    ])->save();

    $this->info("Admin {$user->email} siap. Login di ".rtrim(config('app.url'), '/').'/admin');
})->purpose('Buat atau perbarui akun admin portal web (tanpa data demo)');
