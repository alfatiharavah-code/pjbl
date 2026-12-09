@extends('admin.layouts.app')

@section('title', 'Beranda')

@section('content')
    <div class="mb-7 flex flex-wrap items-end justify-between gap-4">
        <div>
            <h1 class="page-title">Beranda</h1>
            <p class="page-subtitle">{{ now()->locale('id')->translatedFormat('l, j F Y') }}</p>
        </div>
        <div class="flex flex-wrap items-center gap-2.5">
            <a href="{{ route('admin.announcements.index') }}" class="btn-ghost">
                <x-admin.icon name="megaphone" class="size-4 text-slate-600" /> Kirim pengumuman
            </a>
            <a href="{{ route('admin.students.index') }}" class="btn-ghost">
                <x-admin.icon name="upload" class="size-4 text-slate-600" /> Impor NPM
            </a>
            <a href="{{ route('admin.competitions.create') }}" class="btn-primary rounded-xl bg-[#0f76c8] hover:bg-[#0c62a8]">
                <x-admin.icon name="plus" class="size-4" /> Tambah lomba
            </a>
        </div>
    </div>

    {{-- Stats: 5 separate white cards --}}
    <dl class="mb-8 grid grid-cols-2 gap-4 sm:grid-cols-3 lg:grid-cols-5">
        @foreach ([
            ['Mahasiswa terdaftar', $stats['students'], route('admin.users.index')],
            ['NPM di master data', $stats['master'], route('admin.students.index')],
            ['Lomba dibuka', $stats['competitions_open'], route('admin.competitions.index')],
            ['Tim merekrut', $stats['teams_recruiting'], route('admin.teams.index')],
            ['Pengajuan menunggu', $stats['pending_requests'], route('admin.teams.index')],
        ] as [$label, $value, $href])
            <a href="{{ $href }}" class="card-link flex flex-col items-center justify-center px-4 py-6 text-center">
                <dt class="text-xs font-medium text-slate-500">{{ $label }}</dt>
                <dd class="mt-2.5 text-[28px] leading-none font-bold tabular-nums text-[#0f172a]">{{ number_format($value) }}</dd>
            </a>
        @endforeach
    </dl>

    {{-- Deadline timeline --}}
    @php
        $window = 60;
        $pos = fn ($date) => max(0, min(100, today()->diffInDays($date, false) / $window * 100));
        $ticks = [0, 15, 30, 45, 60];
    @endphp
    <section class="card mb-8 p-6">
        <div class="mb-6 flex flex-wrap items-baseline justify-between gap-2">
            <div class="flex items-baseline gap-3">
                <h2 class="section-title">Deadline pendaftaran lomba</h2>
                <span class="text-xs text-slate-500">{{ $window }} hari ke depan</span>
            </div>
            <a href="{{ route('admin.competitions.index') }}" class="shrink-0 text-xs font-medium text-slate-500 hover:text-[#0f76c8]">Semua lomba</a>
        </div>

        @if ($competitions->isEmpty())
            <x-admin.empty title="Belum ada lomba dengan pendaftaran terbuka" message="Lomba yang ditambahkan akan muncul di linimasa ini">
                <a href="{{ route('admin.competitions.create') }}" class="btn-primary mt-4 bg-[#0f76c8] hover:bg-[#0c62a8]">
                    <x-admin.icon name="plus" class="size-4" /> Tambah lomba
                </a>
            </x-admin.empty>
        @else
            <div class="grid grid-cols-[minmax(0,1fr)] md:grid-cols-[260px_minmax(0,1fr)]">
                <div class="hidden md:block"></div>
                <div class="relative mb-2 hidden h-5 md:block">
                    @foreach ($ticks as $tick)
                        <span @class([
                            'absolute top-0 font-mono text-[11px] tabular-nums whitespace-nowrap',
                            '-translate-x-full' => $tick === $window,
                            '-translate-x-1/2' => $tick > 0 && $tick < $window,
                            'font-semibold text-[#0f76c8]' => $tick === 0,
                            'text-slate-400' => $tick > 0,
                        ]) style="left: {{ $tick / $window * 100 }}%">
                            {{ $tick === 0 ? 'Hari ini' : today()->addDays($tick)->locale('id')->translatedFormat('j M') }}
                        </span>
                    @endforeach
                </div>

                @foreach ($competitions as $index => $competition)
                    @php
                        $days = (int) today()->diffInDays($competition->deadline, false);
                        $beyond = $days > $window;
                        $isNext = $index === 0;
                        $deadlinePos = $pos($competition->deadline);
                        $event = $competition->event_date && today()->diffInDays($competition->event_date, false) <= $window ? $competition->event_date : null;
                        $labelAlign = $deadlinePos > 78
                            ? 'right: ' . max(0, 100 - $deadlinePos) . '%'
                            : ($deadlinePos < 16 ? 'left: ' . $deadlinePos . '%' : 'left: ' . $deadlinePos . '%; transform: translateX(-50%)');
                    @endphp
                    <a href="{{ route('admin.competitions.edit', $competition) }}" class="group col-span-full grid grid-cols-subgrid items-center border-t border-slate-900/6 py-3.5 md:h-20 md:py-0">
                        <div class="min-w-0 pr-6">
                            <p class="truncate text-sm font-semibold text-[#0f172a] group-hover:text-[#0f76c8]">{{ $competition->title }}</p>
                            <p class="truncate text-xs text-slate-500">{{ $competition->level }} · {{ $competition->teams_count }} tim terbentuk</p>
                        </div>

                        <div class="relative mt-3 h-11 md:mt-0">
                            @foreach ($ticks as $tick)
                                <span @class(['absolute inset-y-0 w-px', 'bg-[#0f76c8]/40' => $tick === 0, 'bg-slate-900/6' => $tick > 0]) style="left: {{ $tick / $window * 100 }}%"></span>
                            @endforeach

                            {{-- Label placed cleanly above the track so it never collides with dots --}}
                            <span @class([
                                'absolute top-0.5 font-mono text-[11px] whitespace-nowrap tabular-nums leading-none',
                                'text-[#0f76c8] font-medium' => $isNext,
                                'text-slate-500' => !$isNext,
                            ]) style="{{ $labelAlign }}">
                                {{ $competition->deadline->locale('id')->translatedFormat('j M') }} · {{ $days === 0 ? 'hari ini' : ($beyond ? "{$days} hari →" : "{$days} hari") }}
                            </span>

                            <span @class([
                                'absolute bottom-2.5 h-1.5 rounded-full',
                                'bg-[#0f76c8]/25' => $isNext,
                                'bg-slate-200' => !$isNext,
                            ]) style="left: 0; width: {{ $deadlinePos }}%"></span>

                            @if ($event && !$beyond)
                                <span class="absolute bottom-[5px] size-3 -translate-x-1/2 rounded-full bg-white ring-2 ring-slate-400"
                                      style="left: {{ $pos($event) }}%" title="Pelaksanaan {{ $event->format('d M Y') }}"></span>
                            @endif

                            <span @class([
                                'absolute bottom-[5px] size-3 -translate-x-1/2 rounded-full ring-4 ring-white',
                                'bg-[#0f76c8]' => $isNext,
                                'bg-slate-700' => !$isNext,
                            ]) style="left: {{ $deadlinePos }}%"></span>
                        </div>
                    </a>
                @endforeach
            </div>

            <div class="mt-4 flex flex-wrap gap-6 border-t border-slate-900/6 pt-4 text-xs text-slate-500">
                <span class="flex items-center gap-2"><span class="size-2.5 rounded-full bg-[#0f76c8]"></span> Deadline pendaftaran</span>
                <span class="flex items-center gap-2"><span class="size-2.5 rounded-full bg-white ring-2 ring-slate-400"></span> Pelaksanaan lomba</span>
                <span class="flex items-center gap-2"><span class="h-1.5 w-5 rounded-full bg-slate-200"></span> Sisa masa pendaftaran</span>
            </div>
        @endif
    </section>

    <div class="grid gap-8 lg:grid-cols-[minmax(0,1.4fr)_minmax(0,1fr)]">
        {{-- Teams recruiting --}}
        <section>
            <div class="mb-3 flex items-baseline justify-between">
                <h2 class="section-title">Tim mencari anggota</h2>
                <a href="{{ route('admin.teams.index') }}" class="text-xs font-medium text-slate-500 hover:text-[#0f76c8]">Semua tim</a>
            </div>

            @if ($teams->isEmpty())
                <x-admin.empty title="Belum ada tim yang merekrut" />
            @else
                <div class="space-y-3">
                    @foreach ($teams as $team)
                        <a href="{{ route('admin.teams.show', $team) }}" class="card-link block px-5 py-4">
                            <div class="flex items-start justify-between gap-4">
                                <div class="min-w-0">
                                    <h3 class="text-sm font-bold text-[#0f172a]">{{ $team->name }}</h3>
                                    <p class="truncate text-xs text-slate-500">{{ $team->competition?->title ?? $team->competition_name ?? 'Lomba mandiri' }}</p>
                                </div>
                                <x-admin.slots :filled="$team->members_count" :max="$team->max_members" class="shrink-0 pt-0.5" />
                            </div>
                            @if ($team->description)
                                <p class="mt-2 line-clamp-1 text-sm text-slate-600">{{ $team->description }}</p>
                            @endif
                            <div class="mt-3 flex flex-wrap items-center gap-2">
                                @foreach (collect($team->skills_needed)->take(4) as $skill)
                                    <span class="chip">{{ $skill }}</span>
                                @endforeach
                                <x-admin.status :status="$team->status" class="ml-auto" />
                            </div>
                        </a>
                    @endforeach
                </div>
            @endif
        </section>

        {{-- New students --}}
        <section>
            <div class="mb-3 flex items-baseline justify-between">
                <h2 class="section-title">Mahasiswa baru</h2>
                <a href="{{ route('admin.users.index') }}" class="text-xs font-medium text-slate-500 hover:text-[#0f76c8]">Semua mahasiswa</a>
            </div>

            <div class="card divide-y divide-slate-900/6">
                @forelse ($newStudents as $student)
                    <a href="{{ route('admin.users.show', $student) }}" class="flex h-16 items-center gap-3 px-4 transition-colors first:rounded-t-[20px] last:rounded-b-[20px] hover:bg-slate-50/80">
                        <x-admin.avatar :name="$student->name" size="size-8" />
                        <div class="min-w-0 flex-1">
                            <p class="truncate text-sm font-semibold text-[#0f172a]">{{ $student->name }}</p>
                            <p class="mono text-xs text-slate-500">{{ $student->npm }}</p>
                        </div>
                        <span class="text-xs text-slate-400">{{ $student->created_at->locale('id')->diffForHumans(short: true) }}</span>
                    </a>
                @empty
                    <p class="px-4 py-8 text-center text-sm text-slate-500">Belum ada mahasiswa terdaftar</p>
                @endforelse
            </div>

            @if ($unregistered > 0)
                <p class="mt-3 text-xs text-slate-500">
                    {{ $unregistered }} NPM di master belum membuat akun ·
                    <a href="{{ route('admin.students.index') }}" class="font-semibold text-[#0f76c8] hover:underline">lihat master</a>
                </p>
            @endif
        </section>
    </div>
@endsection
