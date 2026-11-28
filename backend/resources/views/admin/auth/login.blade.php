<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Masuk · Skull Link Admin</title>
    @fonts
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="flex min-h-screen items-center justify-center bg-slate-50 px-4 font-sans text-slate-900 antialiased">
    <main class="w-full max-w-sm">
        <div class="mb-8 flex items-center gap-3">
            <span class="flex size-8 items-center justify-center rounded-lg bg-sky-700 text-white">
                <x-admin.icon name="link" class="size-[18px]" />
            </span>
            <span class="text-base leading-none font-medium">Skull Link</span>
        </div>

        <h1 class="text-2xl font-medium">Portal admin TRPL</h1>
        <p class="mt-1 mb-8 text-sm text-slate-500">Kelola lomba, master NPM, tim, dan pengumuman mahasiswa</p>

        <form method="POST" action="{{ route('admin.login.attempt') }}" class="space-y-5">
            @csrf
            <x-admin.field label="Email" name="email">
                <input id="email" name="email" type="email" value="{{ old('email') }}" required autofocus autocomplete="username" class="input h-10">
            </x-admin.field>

            <x-admin.field label="Kata sandi" name="password">
                <input id="password" name="password" type="password" required autocomplete="current-password" class="input h-10">
            </x-admin.field>

            <label class="flex items-center gap-2 text-sm text-slate-600">
                <input type="checkbox" name="remember" class="size-4 rounded border-slate-300 accent-sky-700"> Ingat saya
            </label>

            <button class="btn-primary h-10 w-full">Masuk</button>
        </form>

        <p class="mt-8 border-t border-slate-900/8 pt-4 text-xs text-slate-500">Mahasiswa masuk melalui aplikasi mobile Skull Link</p>
    </main>
</body>
</html>
