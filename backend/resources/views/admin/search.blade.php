@extends('admin.layouts.app')

@section('title', 'Pencarian')

@section('content')
    <h1 class="page-title">Pencarian</h1>
    <p class="page-subtitle mb-8">
        @if ($q === '')
            Ketik kata kunci di kolom pencarian
        @else
            <span class="tabular-nums">{{ $competitions->count() + $teams->count() + $users->count() }}</span> hasil untuk "<span class="text-slate-900">{{ $q }}</span>"
        @endif
    </p>

    @if ($q !== '')
        <div class="space-y-8">
            <section>
                <h2 class="section-title mb-3">Lomba</h2>
                <div class="card divide-y divide-slate-900/6">
                    @forelse ($competitions as $competition)
                        <a href="{{ route('admin.competitions.edit', $competition) }}" class="flex h-16 items-center justify-between gap-4 px-4 transition-colors hover:bg-slate-50">
                            <div class="min-w-0">
                                <p class="truncate text-sm font-medium text-slate-900">{{ $competition->title }}</p>
                                <p class="truncate text-xs text-slate-500">{{ $competition->organizer }}</p>
                            </div>
                            <x-admin.status :status="$competition->status" />
                        </a>
                    @empty
                        <p class="px-4 py-6 text-sm text-slate-500">Tidak ada lomba yang cocok</p>
                    @endforelse
                </div>
            </section>

            <section>
                <h2 class="section-title mb-3">Tim</h2>
                <div class="card divide-y divide-slate-900/6">
                    @forelse ($teams as $team)
                        <a href="{{ route('admin.teams.show', $team) }}" class="flex h-16 items-center justify-between gap-4 px-4 transition-colors hover:bg-slate-50">
                            <div class="min-w-0">
                                <p class="truncate text-sm font-medium text-slate-900">{{ $team->name }}</p>
                                <p class="truncate text-xs text-slate-500">{{ $team->competition?->title ?? $team->competition_name }}</p>
                            </div>
                            <x-admin.slots :filled="$team->members_count" :max="$team->max_members" />
                        </a>
                    @empty
                        <p class="px-4 py-6 text-sm text-slate-500">Tidak ada tim yang cocok</p>
                    @endforelse
                </div>
            </section>

            <section>
                <h2 class="section-title mb-3">Mahasiswa</h2>
                <div class="card divide-y divide-slate-900/6">
                    @forelse ($users as $user)
                        <a href="{{ route('admin.users.show', $user) }}" class="flex h-16 items-center gap-3 px-4 transition-colors hover:bg-slate-50">
                            <x-admin.avatar :name="$user->name" size="size-8" />
                            <div class="min-w-0 flex-1">
                                <p class="truncate text-sm font-medium text-slate-900">{{ $user->name }}</p>
                                <p class="text-xs text-slate-500"><span class="mono text-xs">{{ $user->npm }}</span> · {{ $user->kelas }}</p>
                            </div>
                            <div class="hidden flex-wrap gap-1 sm:flex">
                                @foreach ($user->skills->take(3) as $skill)
                                    <span class="chip">{{ $skill->name }}</span>
                                @endforeach
                            </div>
                        </a>
                    @empty
                        <p class="px-4 py-6 text-sm text-slate-500">Tidak ada mahasiswa yang cocok</p>
                    @endforelse
                </div>
            </section>
        </div>
    @endif
@endsection
