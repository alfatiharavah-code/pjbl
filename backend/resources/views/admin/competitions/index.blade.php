@extends('admin.layouts.app')

@section('title', 'Lomba')

@section('content')
    <div class="mb-6 flex flex-wrap items-end justify-between gap-4">
        <div>
            <h1 class="page-title">Lomba</h1>
            <p class="page-subtitle">Informasi lomba yang tampil di aplikasi mahasiswa</p>
        </div>
        <a href="{{ route('admin.competitions.create') }}" class="btn-primary"><x-admin.icon name="plus" class="size-4" /> Tambah lomba</a>
    </div>

    <form method="GET" class="mb-4 flex flex-wrap gap-2">
        <input type="search" name="q" value="{{ request('q') }}" placeholder="Nama lomba atau penyelenggara" aria-label="Cari lomba" class="input max-w-xs">
        <select name="status" class="input w-auto" aria-label="Status">
            <option value="">Semua status</option>
            @foreach ($statuses as $status)
                <option @selected(request('status') === $status)>{{ $status }}</option>
            @endforeach
        </select>
        <select name="level" class="input w-auto" aria-label="Tingkat">
            <option value="">Semua tingkat</option>
            @foreach ($levels as $level)
                <option @selected(request('level') === $level)>{{ $level }}</option>
            @endforeach
        </select>
        <button class="btn-secondary">Terapkan</button>
        @if (request()->hasAny(['q', 'status', 'level']))
            <a href="{{ route('admin.competitions.index') }}" class="btn-ghost">Reset</a>
        @endif
    </form>

    @if ($competitions->isEmpty())
        <x-admin.empty title="Tidak ada lomba" message="Belum ada lomba yang cocok dengan filter ini" />
    @else
        <div class="card overflow-x-auto">
            <table class="w-full min-w-[760px]">
                <thead class="border-b border-slate-900/8">
                    <tr>
                        <th class="th">Lomba</th>
                        <th class="th">Tingkat</th>
                        <th class="th">Status</th>
                        <th class="th">Deadline</th>
                        <th class="th text-right">Tim</th>
                        <th class="th text-right">Disimpan</th>
                        <th class="th w-24"><span class="sr-only">Aksi</span></th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-900/6">
                    @foreach ($competitions as $competition)
                        <tr class="transition-colors hover:bg-slate-50">
                            <td class="td max-w-sm">
                                <a href="{{ route('admin.competitions.edit', $competition) }}" class="block truncate font-medium text-slate-900 hover:text-sky-800">{{ $competition->title }}</a>
                                <p class="truncate text-xs text-slate-500">{{ $competition->organizer }} · {{ $competition->category }}</p>
                            </td>
                            <td class="td text-slate-600">{{ $competition->level }}</td>
                            <td class="td"><x-admin.status :status="$competition->status" /></td>
                            <td class="td">
                                <p class="mono text-slate-700">{{ $competition->deadline->locale('id')->translatedFormat('d M Y') }}</p>
                                <x-admin.deadline :date="$competition->deadline" />
                            </td>
                            <td class="td text-right tabular-nums">{{ $competition->teams_count }}</td>
                            <td class="td text-right tabular-nums">{{ $competition->bookmarked_by_count }}</td>
                            <td class="td">
                                <div class="flex justify-end gap-1">
                                    <a href="{{ route('admin.competitions.edit', $competition) }}" class="icon-btn" title="Edit">
                                        <x-admin.icon name="edit" class="size-4" />
                                    </a>
                                    <form method="POST" action="{{ route('admin.competitions.destroy', $competition) }}"
                                          data-confirm="Hapus lomba &quot;{{ $competition->title }}&quot;? Tim yang terhubung akan kehilangan tautan lombanya.">
                                        @csrf @method('DELETE')
                                        <button class="icon-btn hover:bg-rose-50 hover:text-rose-700" title="Hapus">
                                            <x-admin.icon name="trash" class="size-4" />
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
        <div class="mt-4">{{ $competitions->links() }}</div>
    @endif
@endsection
