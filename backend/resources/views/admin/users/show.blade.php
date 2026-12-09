@extends('admin.layouts.app')

@section('title', $user->name)

@section('content')
    <a href="{{ route('admin.users.index') }}" class="link mb-4 inline-flex items-center gap-1">
        <x-admin.icon name="chevron-left" class="size-4" /> Mahasiswa
    </a>

    <div class="grid gap-8 lg:grid-cols-[minmax(0,1fr)_300px]">
        <div class="space-y-8">
            <section class="flex flex-wrap items-start gap-4">
                <x-admin.avatar :name="$user->name" size="size-14" class="text-base" />
                <div class="min-w-0 flex-1">
                    <h1 class="page-title">{{ $user->name }}</h1>
                    <p class="mt-1 text-sm text-slate-500">
                        <span class="mono">{{ $user->npm }}</span> · Angkatan {{ $user->angkatan }} · {{ $user->kelas }}
                    </p>
                    <p class="text-sm text-slate-500">{{ $user->email }}{{ $user->phone ? ' · ' . $user->phone : '' }}</p>
                    <div class="mt-3 flex flex-wrap items-center gap-4">
                        <x-admin.status :status="$user->is_verified ? 'Terverifikasi' : 'Belum verifikasi'" />
                        @if ($user->github_url)
                            <a href="{{ $user->github_url }}" target="_blank" rel="noopener" class="link inline-flex items-center gap-1"><x-admin.icon name="github" class="size-4" /> GitHub</a>
                        @endif
                        @if ($user->linkedin_url)
                            <a href="{{ $user->linkedin_url }}" target="_blank" rel="noopener" class="link inline-flex items-center gap-1"><x-admin.icon name="external" class="size-4" /> LinkedIn</a>
                        @endif
                    </div>
                </div>
            </section>

            @if ($user->bio)
                <p class="max-w-2xl text-sm leading-relaxed text-slate-600">{{ $user->bio }}</p>
            @endif

            @if (!$user->studentMaster)
                <p class="rounded-lg border border-amber-600/20 bg-amber-50 px-4 py-3 text-sm text-amber-900">NPM akun ini sudah tidak ada di master data</p>
            @endif

            <section>
                <h2 class="section-title mb-3">Skill</h2>
                <div class="flex flex-wrap gap-2">
                    @forelse ($user->skills as $skill)
                        <span class="chip">{{ $skill->name }} <span class="ml-1 text-slate-400">{{ $skill->level }}</span></span>
                    @empty
                        <p class="text-sm text-slate-500">Belum ada skill</p>
                    @endforelse
                </div>
            </section>

            <section>
                <h2 class="section-title mb-3">Tim yang diikuti</h2>
                <div class="card divide-y divide-slate-900/6">
                    @forelse ($user->joinedTeams as $team)
                        <a href="{{ route('admin.teams.show', $team) }}" class="flex h-16 items-center justify-between gap-4 px-4 transition-colors hover:bg-slate-50">
                            <div class="min-w-0">
                                <p class="truncate text-sm font-medium text-slate-900">{{ $team->name }}</p>
                                <p class="truncate text-xs text-slate-500">{{ $team->pivot->role }} · {{ $team->competition?->title ?? $team->competition_name }}</p>
                            </div>
                            <x-admin.status :status="$team->status" />
                        </a>
                    @empty
                        <p class="px-4 py-8 text-center text-sm text-slate-500">Belum bergabung dengan tim mana pun</p>
                    @endforelse
                </div>
            </section>

            <section>
                <h2 class="section-title mb-3">Portofolio dan sertifikat</h2>
                @if ($user->portfolios->isEmpty() && $user->certificates->isEmpty())
                    <p class="text-sm text-slate-500">Belum ada portofolio maupun sertifikat</p>
                @else
                    <div class="card divide-y divide-slate-900/6">
                        @foreach ($user->portfolios as $portfolio)
                            <div class="px-4 py-4">
                                <p class="text-sm font-medium text-slate-900">{{ $portfolio->title }}</p>
                                @if ($portfolio->description)
                                    <p class="mt-1 line-clamp-2 text-sm text-slate-500">{{ $portfolio->description }}</p>
                                @endif
                                @if ($portfolio->tech_stack)
                                    <div class="mt-2 flex flex-wrap gap-1">
                                        @foreach ($portfolio->tech_stack as $tech)
                                            <span class="chip">{{ $tech }}</span>
                                        @endforeach
                                    </div>
                                @endif
                            </div>
                        @endforeach
                        @foreach ($user->certificates as $certificate)
                            <div class="flex items-center justify-between gap-4 px-4 py-4">
                                <div class="min-w-0">
                                    <p class="text-sm font-medium text-slate-900">{{ $certificate->title }}</p>
                                    <p class="text-xs text-slate-500">Sertifikat · {{ $certificate->issuer }}</p>
                                    <div class="mt-1 flex flex-wrap items-center gap-3">
                                        <x-admin.status :status="$certificate->status" />
                                        @if ($certificate->file_url)
                                            <a href="{{ $certificate->file_url }}" target="_blank" rel="noopener" class="link text-xs">{{ $certificate->isPdf() ? 'Buka PDF' : 'Lihat gambar' }}</a>
                                        @endif
                                        @if ($certificate->status === 'pending')
                                            <a href="{{ route('admin.certificates.index', ['q' => $user->npm]) }}" class="link text-xs">Tinjau</a>
                                        @endif
                                    </div>
                                </div>
                                @if ($certificate->issue_date)
                                    <span class="mono shrink-0 text-xs text-slate-500">{{ \Illuminate\Support\Carbon::parse($certificate->issue_date)->locale('id')->translatedFormat('M Y') }}</span>
                                @endif
                            </div>
                        @endforeach
                    </div>
                @endif
            </section>
        </div>

        <aside class="space-y-4">
            <form method="POST" action="{{ route('admin.users.verification', $user) }}" class="card p-5">
                @csrf @method('PATCH')
                <h2 class="section-title">Verifikasi</h2>
                <p class="mt-1 text-sm text-slate-500">Mahasiswa yang belum terverifikasi tetap bisa masuk, tetapi ditandai di aplikasi.</p>
                <button class="btn-secondary mt-4 w-full">{{ $user->is_verified ? 'Cabut verifikasi' : 'Tandai terverifikasi' }}</button>
            </form>

            <form method="POST" action="{{ route('admin.users.password', $user) }}" class="card space-y-4 p-5">
                @csrf @method('PATCH')
                <div>
                    <h2 class="section-title">Reset kata sandi</h2>
                    <p class="mt-1 text-sm text-slate-500">Untuk mahasiswa yang lupa kata sandi. Semua sesi aplikasinya akan dikeluarkan.</p>
                </div>
                <x-admin.field label="Kata sandi baru" name="password">
                    <input id="password" type="password" name="password" required minlength="6" autocomplete="new-password" class="input">
                </x-admin.field>
                <x-admin.field label="Ulangi kata sandi" name="password_confirmation">
                    <input id="password_confirmation" type="password" name="password_confirmation" required minlength="6" autocomplete="new-password" class="input">
                </x-admin.field>
                <button class="btn-secondary w-full"><x-admin.icon name="key" class="size-4 text-slate-500" /> Reset kata sandi</button>
            </form>

            <form method="POST" action="{{ route('admin.users.destroy', $user) }}" class="card p-5"
                  data-confirm="Hapus akun {{ $user->name }}? Tim yang ia ketuai juga akan terhapus.">
                @csrf @method('DELETE')
                <h2 class="section-title">Hapus akun</h2>
                <p class="mt-1 text-sm text-slate-500">NPM tetap ada di master sehingga bisa didaftarkan ulang.</p>
                <button class="btn-danger mt-4 w-full"><x-admin.icon name="trash" class="size-4" /> Hapus akun</button>
            </form>
        </aside>
    </div>
@endsection
