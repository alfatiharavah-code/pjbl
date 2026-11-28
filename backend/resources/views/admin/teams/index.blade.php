@extends('admin.layouts.app')

@section('title', 'Tim')

@section('content')
    <div class="mb-6">
        <h1 class="page-title">Tim</h1>
        <p class="page-subtitle">Tim lomba yang dibentuk mahasiswa lewat aplikasi</p>
    </div>

    <form method="GET" class="mb-4 flex flex-wrap gap-2">
        <input type="search" name="q" value="{{ request('q') }}" placeholder="Nama tim atau lomba" aria-label="Cari tim" class="input max-w-xs">
        <select name="status" class="input w-auto" aria-label="Status">
            <option value="">Semua status</option>
            @foreach ($statuses as $status)
                <option @selected(request('status') === $status)>{{ $status }}</option>
            @endforeach
        </select>
        <button class="btn-secondary">Terapkan</button>
    </form>

    @if ($teams->isEmpty())
        <x-admin.empty title="Belum ada tim" message="Tim muncul setelah mahasiswa membuatnya di aplikasi" />
    @else
        <div class="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
            @foreach ($teams as $team)
                <a href="{{ route('admin.teams.show', $team) }}" class="card-link flex flex-col p-5">
                    <div class="flex items-start justify-between gap-4">
                        <div class="min-w-0">
                            <h2 class="truncate text-sm font-medium text-slate-900">{{ $team->name }}</h2>
                            <p class="truncate text-xs text-slate-500">{{ $team->competition?->title ?? $team->competition_name ?? 'Lomba mandiri' }}</p>
                        </div>
                        <x-admin.slots :filled="$team->members_count" :max="$team->max_members" class="shrink-0 pt-0.5" />
                    </div>
                    @if ($team->description)
                        <p class="mt-3 line-clamp-2 text-sm text-slate-600">{{ $team->description }}</p>
                    @endif
                    @if ($team->skills_needed)
                        <div class="mt-3 flex flex-wrap gap-1">
                            @foreach (collect($team->skills_needed)->take(3) as $skill)
                                <span class="chip">{{ $skill }}</span>
                            @endforeach
                        </div>
                    @endif
                    <div class="mt-auto flex items-center justify-between gap-4 pt-4">
                        <x-admin.status :status="$team->status" />
                        <span class="truncate text-xs text-slate-500">
                            @if ($team->pending_requests_count)
                                <span class="text-amber-700">{{ $team->pending_requests_count }} pengajuan</span> ·
                            @endif
                            {{ $team->leader?->name }}
                        </span>
                    </div>
                </a>
            @endforeach
        </div>
        <div class="mt-4">{{ $teams->links() }}</div>
    @endif
@endsection
