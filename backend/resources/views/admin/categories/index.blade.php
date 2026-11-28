@extends('admin.layouts.app')

@section('title', 'Kategori')

@section('content')
    <div class="mb-6">
        <h1 class="page-title">Kategori lomba</h1>
        <p class="page-subtitle">Dipakai untuk lomba, tim, dan filter di aplikasi mahasiswa</p>
    </div>

    <div class="grid gap-6 lg:grid-cols-[minmax(0,1fr)_300px]">
        <div class="min-w-0">
            @if ($categories->isEmpty())
                <x-admin.empty title="Belum ada kategori" message="Tambahkan kategori pertama lewat form di samping" />
            @else
                <div class="card overflow-x-auto">
                    <table class="w-full min-w-[560px]">
                        <thead class="border-b border-slate-900/8">
                            <tr>
                                <th class="th w-20">Urutan</th>
                                <th class="th">Kategori</th>
                                <th class="th text-right">Lomba</th>
                                <th class="th text-right">Tim</th>
                                <th class="th w-36"><span class="sr-only">Aksi</span></th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-900/6">
                            @foreach ($categories as $category)
                                @php
                                    $competitions = $competitionCounts[$category->name] ?? 0;
                                    $teams = $teamCounts[$category->name] ?? 0;
                                @endphp
                                <tr class="transition-colors hover:bg-slate-50">
                                    <td class="td">
                                        <div class="flex items-center gap-1">
                                            <form method="POST" action="{{ route('admin.categories.move', [$category, 'up']) }}">
                                                @csrf @method('PATCH')
                                                <button class="icon-btn size-7 disabled:opacity-30" title="Naikkan" @disabled($loop->first)>
                                                    <x-admin.icon name="chevron-left" class="size-4 rotate-90" />
                                                </button>
                                            </form>
                                            <form method="POST" action="{{ route('admin.categories.move', [$category, 'down']) }}">
                                                @csrf @method('PATCH')
                                                <button class="icon-btn size-7 disabled:opacity-30" title="Turunkan" @disabled($loop->last)>
                                                    <x-admin.icon name="chevron-left" class="size-4 -rotate-90" />
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                    <td class="td">
                                        <p class="font-medium text-slate-900">{{ $category->name }}</p>
                                        @if ($category->description)
                                            <p class="truncate text-xs text-slate-500">{{ $category->description }}</p>
                                        @endif
                                    </td>
                                    <td class="td text-right tabular-nums {{ $competitions ? 'text-slate-700' : 'text-slate-400' }}">{{ $competitions }}</td>
                                    <td class="td text-right tabular-nums {{ $teams ? 'text-slate-700' : 'text-slate-400' }}">{{ $teams }}</td>
                                    <td class="td">
                                        <div class="flex justify-end gap-1">
                                            <a href="{{ route('admin.categories.edit', $category) }}" class="icon-btn" title="Edit">
                                                <x-admin.icon name="edit" class="size-4" />
                                            </a>
                                            @if ($competitions || $teams)
                                                <span class="icon-btn cursor-not-allowed opacity-30" title="Masih dipakai, tidak bisa dihapus">
                                                    <x-admin.icon name="trash" class="size-4" />
                                                </span>
                                            @else
                                                <form method="POST" action="{{ route('admin.categories.destroy', $category) }}" data-confirm="Hapus kategori &quot;{{ $category->name }}&quot;?">
                                                    @csrf @method('DELETE')
                                                    <button class="icon-btn hover:bg-rose-50 hover:text-rose-700" title="Hapus">
                                                        <x-admin.icon name="trash" class="size-4" />
                                                    </button>
                                                </form>
                                            @endif
                                        </div>
                                    </td>
                                </tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
                <p class="mt-3 text-xs text-slate-500">Kategori yang masih dipakai lomba atau tim tidak bisa dihapus. Ganti namanya kalau perlu, lomba dan tim akan ikut diperbarui.</p>
            @endif
        </div>

        <aside>
            <form method="POST" action="{{ route('admin.categories.store') }}" class="card space-y-4 p-5">
                @csrf
                <h2 class="section-title">Tambah kategori</h2>
                <x-admin.field label="Nama" name="name">
                    <input id="name" name="name" value="{{ old('name') }}" required maxlength="100" class="input" placeholder="Game Development">
                </x-admin.field>
                <x-admin.field label="Deskripsi" name="description" hint="Opsional">
                    <input id="description" name="description" value="{{ old('description') }}" maxlength="255" class="input">
                </x-admin.field>
                <input type="hidden" name="sort_order" value="{{ $nextOrder }}">
                <button class="btn-primary w-full"><x-admin.icon name="plus" class="size-4" /> Tambah kategori</button>
            </form>
        </aside>
    </div>
@endsection
