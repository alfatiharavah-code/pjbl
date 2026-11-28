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
<body class="bg-slate-50 font-sans text-slate-900 antialiased">
@php
    $admin = auth()->user();
    $nav = [
        ['route' => 'admin.dashboard', 'match' => 'admin.dashboard', 'icon' => 'home', 'label' => 'Beranda'],
        ['route' => 'admin.competitions.index', 'match' => 'admin.competitions.*', 'icon' => 'trophy', 'label' => 'Lomba'],
        ['route' => 'admin.categories.index', 'match' => 'admin.categories.*', 'icon' => 'tag', 'label' => 'Kategori'],
        ['route' => 'admin.teams.index', 'match' => 'admin.teams.*', 'icon' => 'team', 'label' => 'Tim'],
        ['route' => 'admin.users.index', 'match' => 'admin.users.*', 'icon' => 'users', 'label' => 'Mahasiswa'],
        ['route' => 'admin.students.index', 'match' => 'admin.students.*', 'icon' => 'id', 'label' => 'Master NPM'],
        ['route' => 'admin.announcements.index', 'match' => 'admin.announcements.*', 'icon' => 'megaphone', 'label' => 'Pengumuman'],
    ];
@endphp

<div class="flex min-h-screen">
    {{-- Sidebar --}}
    <aside id="sidebar" class="fixed inset-y-0 left-0 z-40 flex w-60 -translate-x-full flex-col border-r border-slate-900/6 bg-sky-50 transition-transform duration-300 lg:sticky lg:top-0 lg:h-screen lg:translate-x-0">
        <a href="{{ route('admin.dashboard') }}" class="flex h-16 items-center gap-3 px-5">
            <span class="flex size-8 items-center justify-center rounded-lg bg-sky-700 text-white">
                <x-admin.icon name="link" class="size-[18px]" />
            </span>
            <span class="text-base leading-none font-medium text-slate-900">Skull Link</span>
        </a>

        <nav class="mt-4 flex-1 px-3">
            <p class="mb-2 px-3 text-xs text-slate-500">Admin TRPL</p>
            <div class="space-y-0.5">
                @foreach ($nav as $item)
                    @php $active = request()->routeIs($item['match']); @endphp
                    <a href="{{ route($item['route']) }}"
                       @if ($active) aria-current="page" @endif
                       @class([
                           'flex h-9 items-center gap-3 rounded-lg px-3 text-sm transition-colors',
                           'bg-white font-medium text-slate-900 shadow-[0_1px_2px_rgba(15,23,42,0.06)] ring-1 ring-slate-900/6' => $active,
                           'text-slate-600 hover:bg-white/60 hover:text-slate-900' => !$active,
                       ])>
                        <x-admin.icon :name="$item['icon']" :class="$active ? 'size-[18px] text-sky-700' : 'size-[18px] text-slate-500'" />
                        {{ $item['label'] }}
                    </a>
                @endforeach
            </div>
        </nav>

        <form method="POST" action="{{ route('admin.logout') }}" class="p-3">
            @csrf
            <button class="flex h-9 w-full items-center gap-3 rounded-lg px-3 text-sm text-slate-600 transition-colors hover:bg-white/60 hover:text-slate-900">
                <x-admin.icon name="logout" class="size-[18px] text-slate-500" /> Keluar
            </button>
        </form>
    </aside>
    <div id="sidebar-backdrop" class="fixed inset-0 z-30 hidden bg-slate-900/30 lg:hidden"></div>

    <div class="flex min-w-0 flex-1 flex-col">
        {{-- Top bar --}}
        <header class="sticky top-0 z-20 flex h-16 items-center gap-4 border-b border-slate-900/6 bg-white/90 px-4 backdrop-blur sm:px-8">
            <button id="sidebar-toggle" class="icon-btn lg:hidden" aria-label="Buka menu">
                <x-admin.icon name="menu" class="size-[18px]" />
            </button>

            <form action="{{ route('admin.search') }}" method="GET" class="relative w-full max-w-sm">
                <x-admin.icon name="search" class="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-slate-400" />
                <input type="search" name="q" value="{{ request()->routeIs('admin.search') ? request('q') : '' }}"
                       placeholder="Cari lomba, tim, atau mahasiswa" aria-label="Cari"
                       class="input border-transparent bg-slate-100 pl-9 hover:border-transparent focus:bg-white">
            </form>

            <div class="ml-auto flex items-center gap-3">
                <a href="{{ route('admin.announcements.index') }}" class="icon-btn" title="Pengumuman">
                    <x-admin.icon name="bell" class="size-[18px]" />
                </a>
                <div class="flex items-center gap-3">
                    <x-admin.avatar :name="$admin->name" size="size-8" />
                    <div class="hidden leading-tight sm:block">
                        <p class="text-sm font-medium text-slate-900">{{ $admin->name }}</p>
                        <p class="text-xs text-slate-500">{{ $admin->email }}</p>
                    </div>
                </div>
            </div>
        </header>

        <main class="mx-auto w-full max-w-[1280px] flex-1 px-4 py-8 sm:px-8">
            @if (session('success'))
                <div class="mb-6 flex items-start gap-3 rounded-lg border border-emerald-600/20 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">
                    <x-admin.icon name="check-circle" class="mt-0.5 size-4 shrink-0 text-emerald-700" /> {{ session('success') }}
                </div>
            @endif
            @if (session('error'))
                <div class="mb-6 flex items-start gap-3 rounded-lg border border-rose-600/20 bg-rose-50 px-4 py-3 text-sm text-rose-900">
                    <x-admin.icon name="x" class="mt-0.5 size-4 shrink-0 text-rose-700" /> {{ session('error') }}
                </div>
            @endif

            @yield('content')
        </main>
    </div>
</div>
</body>
</html>
