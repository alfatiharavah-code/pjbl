@extends('admin.layouts.app')

@section('title', $team->name)

@section('content')
    <a href="{{ route('admin.teams.index') }}" class="link mb-4 inline-flex items-center gap-1">
        <x-admin.icon name="chevron-left" class="size-4" /> Tim
    </a>

    <div class="grid gap-8 lg:grid-cols-[minmax(0,1fr)_300px]">
        <div class="space-y-8">
            <section>
                <h1 class="page-title">{{ $team->name }}</h1>
                <p class="mt-1 text-sm text-slate-500">
                    {{ $team->competition?->title ?? $team->competition_name ?? 'Lomba mandiri' }}{{ $team->category ? ' · ' . $team->category : '' }}
                </p>
                <div class="mt-3 flex flex-wrap items-center gap-4">
                    <x-admin.status :status="$team->status" />
                    <x-admin.slots :filled="$team->members->count()" :max="$team->max_members" />
                </div>
                @if ($team->description)
                    <p class="mt-4 max-w-2xl text-sm leading-relaxed text-slate-600">{{ $team->description }}</p>
                @endif
            </section>

            <dl class="card grid gap-6 p-6 text-sm sm:grid-cols-2">
                @if ($team->target_goal)
                    <div>
                        <dt class="label">Target</dt>
                        <dd class="mt-1 text-slate-800">{{ $team->target_goal }}</dd>
                    </div>
                @endif
                @if ($team->project_concept)
                    <div>
                        <dt class="label">Konsep proyek</dt>
                        <dd class="mt-1 text-slate-800">{{ $team->project_concept }}</dd>
                    </div>
                @endif
                <div>
                    <dt class="label">Role dibutuhkan</dt>
                    <dd class="mt-2 flex flex-wrap gap-1">
                        @forelse ($team->roles_needed ?? [] as $role)
                            <span class="chip">{{ $role }}</span>
                        @empty
                            <span class="text-slate-400">-</span>
                        @endforelse
                    </dd>
                </div>
                <div>
                    <dt class="label">Skill dicari</dt>
                    <dd class="mt-2 flex flex-wrap gap-1">
                        @forelse ($team->skills_needed ?? [] as $skill)
                            <span class="chip">{{ $skill }}</span>
                        @empty
                            <span class="text-slate-400">-</span>
                        @endforelse
                    </dd>
                </div>
            </dl>

            <section>
                <h2 class="section-title mb-3">Anggota</h2>
                <div class="card divide-y divide-slate-900/6">
                    @foreach ($team->members as $member)
                        <a href="{{ route('admin.users.show', $member->user) }}" class="flex h-16 items-center gap-3 px-4 transition-colors hover:bg-slate-50">
                            <x-admin.avatar :name="$member->user->name" size="size-8" />
                            <div class="min-w-0 flex-1">
                                <p class="truncate text-sm font-medium text-slate-900">{{ $member->user->name }}</p>
                                <p class="truncate text-xs text-slate-500"><span class="mono text-xs">{{ $member->user->npm }}</span> · {{ $member->role }}</p>
                            </div>
                            @if ($member->user_id === $team->leader_id)
                                <span class="text-xs text-slate-500">Ketua</span>
                            @endif
                        </a>
                    @endforeach
                </div>
            </section>

            <section>
                <h2 class="section-title mb-3">Riwayat rekrutmen</h2>
                @php
                    $activity = $team->requests->map(fn ($r) => ['kind' => 'Pengajuan', 'user' => $r->user, 'role' => $r->role_applied, 'status' => $r->status, 'at' => $r->created_at])
                        ->concat($team->invitations->map(fn ($i) => ['kind' => 'Undangan', 'user' => $i->user, 'role' => $i->role_offered, 'status' => $i->status, 'at' => $i->created_at]))
                        ->sortByDesc('at');
                @endphp
                @if ($activity->isEmpty())
                    <p class="text-sm text-slate-500">Belum ada pengajuan atau undangan</p>
                @else
                    <div class="card overflow-x-auto">
                        <table class="w-full min-w-[560px]">
                            <thead class="border-b border-slate-900/8">
                                <tr><th class="th">Jenis</th><th class="th">Mahasiswa</th><th class="th">Role</th><th class="th">Status</th><th class="th text-right">Tanggal</th></tr>
                            </thead>
                            <tbody class="divide-y divide-slate-900/6">
                                @foreach ($activity as $item)
                                    <tr>
                                        <td class="td text-slate-500">{{ $item['kind'] }}</td>
                                        <td class="td font-medium text-slate-900">{{ $item['user']?->name }}</td>
                                        <td class="td">{{ $item['role'] }}</td>
                                        <td class="td"><x-admin.status :status="$item['status']" /></td>
                                        <td class="td mono text-right text-slate-500">{{ $item['at']->locale('id')->translatedFormat('d M Y') }}</td>
                                    </tr>
                                @endforeach
                            </tbody>
                        </table>
                    </div>
                @endif
            </section>
        </div>

        <aside class="space-y-4">
            <dl class="card space-y-4 p-5 text-sm">
                <div>
                    <dt class="label">Ketua tim</dt>
                    <dd class="mt-1 text-slate-900">{{ $team->leader?->name }}</dd>
                </div>
                <div>
                    <dt class="label">Dibuat</dt>
                    <dd class="mono mt-1 text-slate-800">{{ $team->created_at->locale('id')->translatedFormat('d M Y') }}</dd>
                </div>
                @if ($team->registration_deadline)
                    <div>
                        <dt class="label">Batas rekrutmen</dt>
                        <dd class="mono mt-1 text-slate-800">{{ $team->registration_deadline->locale('id')->translatedFormat('d M Y') }}</dd>
                    </div>
                @endif
            </dl>

            <form method="POST" action="{{ route('admin.teams.status', $team) }}" class="card space-y-4 p-5">
                @csrf @method('PATCH')
                <h2 class="section-title">Ubah status</h2>
                <select name="status" class="input" aria-label="Status tim">
                    @foreach ($statuses as $status)
                        <option @selected($team->status === $status)>{{ $status }}</option>
                    @endforeach
                </select>
                <button class="btn-secondary w-full">Simpan status</button>
            </form>

            <form method="POST" action="{{ route('admin.teams.destroy', $team) }}" class="card p-5"
                  data-confirm="Hapus tim {{ $team->name }} beserta chat dan riwayat rekrutmennya?">
                @csrf @method('DELETE')
                <h2 class="section-title">Hapus tim</h2>
                <p class="mt-1 text-sm text-slate-500">Untuk tim yang melanggar aturan atau duplikat.</p>
                <button class="btn-danger mt-4 w-full"><x-admin.icon name="trash" class="size-4" /> Hapus tim</button>
            </form>
        </aside>
    </div>
@endsection
