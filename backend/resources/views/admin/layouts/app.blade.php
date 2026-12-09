<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>@yield('title', 'Beranda') · Skull Link Admin</title>
    @fonts
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="min-h-screen font-sans text-[#0f172a] antialiased"
      style="background-image: linear-gradient(180deg, rgba(142, 177, 209, 0.25) 0%, rgba(229, 225, 208, 0.25) 100%), linear-gradient(90deg, rgb(255, 255, 255) 0%, rgb(255, 255, 255) 100%);">
@php
    $admin = auth()->user();
    $nav = [
        ['route' => 'admin.dashboard', 'match' => 'admin.dashboard', 'icon' => 'home', 'label' => 'Beranda'],
        ['route' => 'admin.competitions.index', 'match' => 'admin.competitions.*', 'icon' => 'trophy', 'label' => 'Lomba'],
        ['route' => 'admin.categories.index', 'match' => 'admin.categories.*', 'icon' => 'tag', 'label' => 'Kategori'],
        ['route' => 'admin.teams.index', 'match' => 'admin.teams.*', 'icon' => 'team', 'label' => 'Tim'],
        ['route' => 'admin.users.index', 'match' => 'admin.users.*', 'icon' => 'users', 'label' => 'Mahasiswa'],
        ['route' => 'admin.certificates.index', 'match' => 'admin.certificates.*', 'icon' => 'shield', 'label' => 'Sertifikat',
            'badge' => \App\Models\UserCertificate::where('status', 'pending')->count()],
        ['route' => 'admin.students.index', 'match' => 'admin.students.*', 'icon' => 'id', 'label' => 'Master NPM'],
        ['route' => 'admin.announcements.index', 'match' => 'admin.announcements.*', 'icon' => 'megaphone', 'label' => 'Pengumuman'],
    ];
@endphp

<div class="flex min-h-screen">
    {{-- Sidebar --}}
    <aside id="sidebar"
           class="fixed inset-y-0 left-0 z-40 flex w-58 -translate-x-full flex-col border-r border-slate-900/8 bg-gradient-to-b from-[#418dd9] to-[rgba(229,225,208,0.88)] transition-transform duration-300 lg:sticky lg:top-0 lg:h-screen lg:translate-x-0">
        <a href="{{ route('admin.dashboard') }}" class="flex items-center gap-3 px-5 pt-5 pb-4">
            <x-admin.logo size="size-8" />
            <span class="text-base leading-none font-bold text-white">Skull Link</span>
        </a>

        <nav class="mt-2 flex-1 px-3">
            <p class="mb-2 px-3 text-[11px] font-medium text-white/85">Admin TRPL</p>
            <div class="space-y-1">
                @foreach ($nav as $item)
                    @php $active = request()->routeIs($item['match']); @endphp
                    <a href="{{ route($item['route']) }}"
                       @if ($active) aria-current="page" @endif
                       @class([
                           'flex h-9 items-center gap-3 rounded-lg px-3 text-[13px] transition-all',
                           'bg-white font-bold text-[#0f76c8] shadow-sm' => $active,
                           'font-medium text-white hover:bg-white/15' => !$active,
                       ])>
                        <x-admin.icon :name="$item['icon']" :class="$active ? 'size-[17px] text-[#0f76c8]' : 'size-[17px] text-white'" />
                        <span>{{ $item['label'] }}</span>
                        @if (!empty($item['badge']))
                            <span class="ml-auto rounded-full bg-amber-400 px-1.5 text-[11px] leading-5 font-bold text-slate-900" title="Menunggu verifikasi">{{ $item['badge'] }}</span>
                        @endif
                    </a>
                @endforeach
            </div>
        </nav>

        <form method="POST" action="{{ route('admin.logout') }}" class="p-3">
            @csrf
            <button class="flex h-9 w-full items-center gap-3 rounded-lg px-3 text-[13px] font-medium text-slate-700 transition-colors hover:bg-white/50 hover:text-slate-900">
                <x-admin.icon name="logout" class="size-[17px]" /> Keluar
            </button>
        </form>
    </aside>
    <div id="sidebar-backdrop" class="fixed inset-0 z-30 hidden bg-slate-900/30 lg:hidden"></div>

    <div class="flex min-w-0 flex-1 flex-col">
        {{-- Top bar --}}
        <header class="sticky top-0 z-20 flex h-16 items-center gap-4 border-b border-slate-900/6 bg-white/60 px-4 backdrop-blur-md sm:px-8">
            <button id="sidebar-toggle" class="icon-btn lg:hidden" aria-label="Buka menu">
                <x-admin.icon name="menu" class="size-[18px]" />
            </button>

            <form action="{{ route('admin.search') }}" method="GET" class="relative w-full max-w-md">
                <x-admin.icon name="search" class="pointer-events-none absolute top-1/2 left-3.5 size-4 -translate-y-1/2 text-slate-400" />
                <input type="search" name="q" value="{{ request()->routeIs('admin.search') ? request('q') : '' }}"
                       placeholder="Cari lomba, tim, atau mahasiswa" aria-label="Cari"
                       class="h-10 w-full rounded-xl border border-slate-200/80 bg-white pr-4 pl-10 text-sm text-[#0f172a] shadow-xs transition-colors placeholder:text-slate-400 focus:border-[#0f76c8] focus:ring-2 focus:ring-[#0f76c8]/15 focus:outline-none">
            </form>

            <div class="ml-auto flex items-center gap-3">
                <a href="{{ route('admin.announcements.index') }}" class="icon-btn size-9" title="Pengumuman">
                    <x-admin.icon name="bell" class="size-[17px]" />
                </a>
                <div class="flex items-center gap-2.5">
                    <span class="flex size-8 shrink-0 items-center justify-center rounded-full bg-[#dce7fa] text-xs font-bold text-[#0f76c8]">
                        {{ collect(explode(' ', $admin->name))->map(fn ($p) => mb_substr($p, 0, 1))->take(2)->implode('') }}
                    </span>
                    <div class="hidden leading-tight sm:block">
                        <p class="text-xs font-bold text-[#0f172a]">{{ $admin->name }}</p>
                        <p class="text-[11px] text-slate-500">{{ $admin->email }}</p>
                    </div>
                </div>
            </div>
        </header>

        <main class="mx-auto w-full max-w-[1280px] flex-1 px-4 py-7 sm:px-8">
            @if (session('success'))
                <div class="mb-6 flex items-start gap-3 rounded-xl border border-emerald-600/20 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">
                    <x-admin.icon name="check-circle" class="mt-0.5 size-4 shrink-0 text-emerald-700" /> {{ session('success') }}
                </div>
            @endif
            @if (session('error'))
                <div class="mb-6 flex items-start gap-3 rounded-xl border border-rose-600/20 bg-rose-50 px-4 py-3 text-sm text-rose-900">
                    <x-admin.icon name="x" class="mt-0.5 size-4 shrink-0 text-rose-700" /> {{ session('error') }}
                </div>
            @endif

            @yield('content')
        </main>
    </div>
</div>
</body>
</html>
