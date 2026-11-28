@extends('admin.layouts.app')

@section('title', 'Mahasiswa')

@section('content')
    <div class="mb-6">
        <h1 class="page-title">Mahasiswa</h1>
        <p class="page-subtitle">Akun mahasiswa yang sudah mendaftar di aplikasi</p>
    </div>

    <form method="GET" class="mb-4 flex flex-wrap gap-2">
        <input type="search" name="q" value="{{ request('q') }}" placeholder="Nama, NPM, atau email" aria-label="Cari mahasiswa" class="input max-w-xs">
        <select name="angkatan" class="input w-auto" aria-label="Angkatan">
            <option value="">Semua angkatan</option>
            @foreach ($angkatanList as $angkatan)
                <option @selected(request('angkatan') === $angkatan)>{{ $angkatan }}</option>
            @endforeach
        </select>
        <select name="verified" class="input w-auto" aria-label="Verifikasi">
            <option value="">Semua verifikasi</option>
            <option value="1" @selected(request('verified') === '1')>Terverifikasi</option>
            <option value="0" @selected(request('verified') === '0')>Belum verifikasi</option>
        </select>
        <button class="btn-secondary">Terapkan</button>
    </form>

    @if ($users->isEmpty())
        <x-admin.empty title="Belum ada mahasiswa" message="Mahasiswa muncul di sini setelah mendaftar lewat aplikasi" />
    @else
        <div class="card overflow-x-auto">
            <table class="w-full min-w-[820px]">
                <thead class="border-b border-slate-900/8">
                    <tr>
                        <th class="th">Mahasiswa</th>
                        <th class="th">NPM</th>
                        <th class="th">Kelas</th>
                        <th class="th">Skill</th>
                        <th class="th text-right">Tim</th>
                        <th class="th">Status</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-900/6">
                    @foreach ($users as $user)
                        <tr class="group relative transition-colors hover:bg-slate-50">
                            <td class="td">
                                <a href="{{ route('admin.users.show', $user) }}" class="flex items-center gap-3 after:absolute after:inset-0">
                                    <x-admin.avatar :name="$user->name" size="size-8" />
                                    <span class="min-w-0">
                                        <span class="block truncate font-medium text-slate-900 group-hover:text-sky-800">{{ $user->name }}</span>
                                        <span class="block truncate text-xs text-slate-500">{{ $user->email }}</span>
                                    </span>
                                </a>
                            </td>
                            <td class="td mono text-slate-600">{{ $user->npm }}</td>
                            <td class="td">{{ $user->kelas }}</td>
                            <td class="td">
                                <div class="flex flex-wrap items-center gap-1">
                                    @forelse ($user->skills->take(3) as $skill)
                                        <span class="chip">{{ $skill->name }}</span>
                                    @empty
                                        <span class="text-xs text-slate-400">-</span>
                                    @endforelse
                                    @if ($user->skills->count() > 3)
                                        <span class="text-xs text-slate-400">+{{ $user->skills->count() - 3 }}</span>
                                    @endif
                                </div>
                            </td>
                            <td class="td text-right tabular-nums">{{ $user->joined_teams_count }}</td>
                            <td class="td">
                                @if (!$user->is_verified)
                                    <x-admin.status status="Belum verifikasi" />
                                @elseif ($user->status_looking_team)
                                    <span class="text-xs text-slate-600">Mencari tim</span>
                                @else
                                    <span class="text-xs text-slate-400">Tidak mencari</span>
                                @endif
                            </td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
        <div class="mt-4">{{ $users->links() }}</div>
    @endif
@endsection
