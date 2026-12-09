@extends('admin.layouts.app')

@section('title', 'Master NPM')

@section('content')
    <div class="mb-6 flex flex-wrap items-end justify-between gap-4">
        <div>
            <h1 class="page-title">Master NPM</h1>
            <p class="page-subtitle">Hanya NPM di daftar ini yang bisa mendaftar di aplikasi</p>
        </div>
        <a href="{{ route('admin.students.create') }}" class="btn-primary"><x-admin.icon name="plus" class="size-4" /> Tambah NPM</a>
    </div>

    <div class="grid gap-6 lg:grid-cols-[minmax(0,1fr)_320px]">
        <div class="min-w-0">
            <form method="GET" class="mb-4 flex flex-wrap gap-2">
                <input type="search" name="q" value="{{ request('q') }}" placeholder="NPM, nama, atau kelas" aria-label="Cari NPM" class="input max-w-xs">
                <select name="angkatan" class="input w-auto" aria-label="Angkatan">
                    <option value="">Semua angkatan</option>
                    @foreach ($angkatanList as $angkatan)
                        <option @selected(request('angkatan') === $angkatan)>{{ $angkatan }}</option>
                    @endforeach
                </select>
                <select name="status" class="input w-auto" aria-label="Status">
                    <option value="">Semua status</option>
                    <option value="active" @selected(request('status') === 'active')>Aktif</option>
                    <option value="inactive" @selected(request('status') === 'inactive')>Nonaktif</option>
                    <option value="graduated" @selected(request('status') === 'graduated')>Lulus</option>
                </select>
                <button class="btn-secondary">Terapkan</button>
            </form>

            @if ($students->isEmpty())
                <x-admin.empty title="Data tidak ditemukan" message="Tambahkan NPM satu per satu atau impor dari file CSV" />
            @else
                <div class="card overflow-x-auto">
                    <table class="w-full min-w-[640px]">
                        <thead class="border-b border-slate-900/8">
                            <tr>
                                <th class="th">NPM</th>
                                <th class="th">Nama</th>
                                <th class="th">Angkatan</th>
                                <th class="th">Kelas</th>
                                <th class="th">Status</th>
                                <th class="th">Akun</th>
                                <th class="th w-24"><span class="sr-only">Aksi</span></th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-900/6">
                            @foreach ($students as $student)
                                <tr class="transition-colors hover:bg-slate-50">
                                    <td class="td mono text-slate-600">{{ $student->npm }}</td>
                                    <td class="td font-medium text-slate-900">{{ $student->nama }}</td>
                                    <td class="td tabular-nums">{{ $student->angkatan }}</td>
                                    <td class="td">{{ $student->kelas }}</td>
                                    <td class="td"><x-admin.status :status="$student->status" /></td>
                                    <td class="td text-xs">
                                        @if (isset($registeredNpms[$student->npm]))
                                            <span class="text-slate-700">Terdaftar</span>
                                        @else
                                            <span class="text-slate-400">Belum</span>
                                        @endif
                                    </td>
                                    <td class="td">
                                        <div class="flex justify-end gap-1">
                                            <a href="{{ route('admin.students.edit', $student) }}" class="icon-btn" title="Edit">
                                                <x-admin.icon name="edit" class="size-4" />
                                            </a>
                                            <form method="POST" action="{{ route('admin.students.destroy', $student) }}" data-confirm="Hapus NPM {{ $student->npm }} dari master data?">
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
                <div class="mt-4">{{ $students->links() }}</div>
            @endif
        </div>

        <aside>
            <form method="POST" action="{{ route('admin.students.import') }}" enctype="multipart/form-data" class="card space-y-4 p-5">
                @csrf
                <div>
                    <h2 class="section-title">Impor dari CSV</h2>
                    <p class="mt-1 text-sm leading-relaxed text-slate-500">NPM yang sudah ada akan diperbarui. Status boleh kosong, nilainya aktif.</p>
                </div>
                <div>
                    <p class="mb-1.5 text-xs font-semibold text-slate-600">Format kolom CSV</p>
                    <pre class="mono overflow-x-auto whitespace-pre rounded-xl border border-slate-200/80 bg-slate-50 px-3.5 py-2.5 text-[11px] leading-relaxed text-slate-700">npm,nama,angkatan,kelas,status
2415061001,Dimas,2024,TRPL-A,active</pre>
                </div>
                <x-admin.field label="File CSV" name="file">
                    <input id="file" type="file" name="file" accept=".csv,text/csv" required
                           class="block w-full text-sm text-slate-600 file:mr-3 file:h-8 file:rounded-md file:border-0 file:bg-slate-100 file:px-3 file:text-sm file:text-slate-800 hover:file:bg-slate-200">
                </x-admin.field>
                <button class="btn-secondary w-full"><x-admin.icon name="upload" class="size-4" /> Impor data</button>
            </form>
        </aside>
    </div>
@endsection
