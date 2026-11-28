@extends('admin.layouts.app')

@section('title', 'Pengumuman')

@section('content')
    <div class="mb-6">
        <h1 class="page-title">Pengumuman</h1>
        <p class="page-subtitle">Notifikasi untuk semua mahasiswa yang terdaftar di aplikasi</p>
    </div>

    <div class="grid gap-8 lg:grid-cols-[380px_minmax(0,1fr)]">
        <form method="POST" action="{{ route('admin.announcements.store') }}" class="card h-fit space-y-5 p-6"
              data-confirm="Kirim pengumuman ini ke semua mahasiswa?">
            @csrf
            <h2 class="section-title">Pengumuman baru</h2>
            <x-admin.field label="Judul" name="title">
                <input id="title" name="title" value="{{ old('title') }}" required maxlength="255" class="input" placeholder="Pendaftaran GEMASTIK dibuka">
            </x-admin.field>
            <x-admin.field label="Isi" name="body">
                <textarea id="body" name="body" rows="6" required maxlength="2000" class="input">{{ old('body') }}</textarea>
            </x-admin.field>
            <button class="btn-primary w-full"><x-admin.icon name="megaphone" class="size-4" /> Kirim ke semua mahasiswa</button>
        </form>

        <section>
            <h2 class="section-title mb-3">Riwayat</h2>
            @if ($announcements->isEmpty())
                <x-admin.empty title="Belum ada pengumuman" message="Pengumuman yang dikirim tercatat di sini" />
            @else
                <div class="card divide-y divide-slate-900/6">
                    @foreach ($announcements as $announcement)
                        <article class="px-5 py-4">
                            <div class="flex flex-wrap items-baseline justify-between gap-2">
                                <h3 class="text-sm font-medium text-slate-900">{{ $announcement->title }}</h3>
                                <time class="mono text-xs text-slate-500">{{ $announcement->created_at->locale('id')->translatedFormat('d M Y, H.i') }}</time>
                            </div>
                            <p class="mt-1 text-sm whitespace-pre-line text-slate-600">{{ $announcement->body }}</p>
                            <p class="mt-2 text-xs text-slate-500">
                                <span class="tabular-nums">{{ number_format($announcement->recipients_count) }}</span> penerima
                                @if ($announcement->author) · {{ $announcement->author->name }} @endif
                            </p>
                        </article>
                    @endforeach
                </div>
                <div class="mt-4">{{ $announcements->links() }}</div>
            @endif
        </section>
    </div>
@endsection
