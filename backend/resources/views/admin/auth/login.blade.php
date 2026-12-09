<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Masuk · Skull Link Admin</title>
    @fonts
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="min-h-screen font-sans text-[#0f172a] antialiased">
    <div class="grid min-h-screen lg:grid-cols-2">
        {{-- Left Brand Panel --}}
        <div class="relative hidden flex-col items-center justify-between overflow-hidden bg-gradient-to-b from-[#418dd9] to-[#e5e1d0] p-10 lg:flex">
            <div class="pointer-events-none absolute -top-24 -left-24 size-96 rounded-full bg-white/10"></div>
            <div class="pointer-events-none absolute -right-20 -bottom-24 size-[420px] rounded-full bg-white/15"></div>

            <div></div>

            <div class="relative z-10 flex flex-col items-center text-center">
                <div class="flex size-28 items-center justify-center rounded-3xl bg-white shadow-lg">
                    <x-admin.logo size="size-20" />
                </div>
                <h1 class="mt-6 text-[36px] font-bold tracking-tight text-[#111827]">Skull Link</h1>
                <span class="mt-3 inline-flex items-center rounded-full bg-white/90 px-5 py-1.5 text-xs font-bold text-[#334155] shadow-xs">
                    Platform Kolaborasi &amp; Tim Lomba Mahasiswa TRPL
                </span>
            </div>

            <p class="relative z-10 text-center text-xs text-slate-600/90">
                Portal Administrator · Program Studi Teknologi Rekayasa Perangkat Lunak
            </p>
        </div>

        {{-- Right Auth Card --}}
        <div class="flex items-center justify-center bg-slate-50/70 px-6 py-12">
            <main class="w-full max-w-[440px] rounded-[24px] border border-slate-200/80 bg-white p-8 shadow-[0_12px_32px_rgba(15,23,42,0.06)]">
                <div class="mb-5 flex items-center gap-3 lg:hidden">
                    <x-admin.logo size="size-9" />
                    <span class="text-lg font-bold text-[#0f172a]">Skull Link</span>
                </div>

                <h2 class="text-[24px] font-bold text-[#0f172a]">Masuk ke Skull Link</h2>
                <p class="mt-1 mb-6 text-[13px] text-[#64748b]">Portal Manajemen Lomba &amp; Master NPM Admin TRPL</p>

                <form method="POST" action="{{ route('admin.login.attempt') }}" class="space-y-4">
                    @csrf
                    <x-admin.field label="Email Kampus atau ID Admin" name="email">
                        <input id="email" name="email" type="email" value="{{ old('email') }}" required autofocus autocomplete="username"
                               placeholder="Masukkan email atau ID Admin TRPL" class="input h-11">
                    </x-admin.field>

                    <x-admin.field label="Kata Sandi" name="password">
                        <input id="password" name="password" type="password" required autocomplete="current-password"
                               placeholder="••••••••••••" class="input h-11">
                    </x-admin.field>

                    <label class="flex items-center gap-2 text-xs font-medium text-slate-600">
                        <input type="checkbox" name="remember" class="size-4 rounded border-slate-300 accent-[#0f76c8]"> Ingat saya
                    </label>

                    <button class="btn-primary h-11 w-full rounded-xl bg-[#2580d8] text-sm font-bold hover:bg-[#1b6cb9]">
                        Masuk Sekarang
                    </button>
                </form>

                <p class="mt-6 rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-center text-xs text-[#64748b]">
                    Mahasiswa masuk melalui aplikasi mobile Skull Link
                </p>
            </main>
        </div>
    </div>
</body>
</html>
