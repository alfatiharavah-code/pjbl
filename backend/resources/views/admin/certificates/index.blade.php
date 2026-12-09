@extends('admin.layouts.app')

@section('title', 'Sertifikat')

@php
    $tabs = [
        'pending' => 'Menunggu',
        'verified' => 'Terverifikasi',
        'rejected' => 'Ditolak',
        'all' => 'Semua',
    ];
@endphp

@section('content')
    <div class="mb-6">
        <h1 class="page-title">Sertifikat</h1>
        <p class="page-subtitle">Sertifikat yang diunggah mahasiswa lewat aplikasi. Periksa file atau tautannya, lalu verifikasi atau tolak.</p>
    </div>

    <div class="mb-4 flex flex-wrap items-center gap-2">
        @foreach ($tabs as $key => $label)
            @php $total = $key === 'all' ? $counts->sum() : ($counts[$key] ?? 0); @endphp
            <a href="{{ route('admin.certificates.index', array_filter(['status' => $key, 'q' => request('q')])) }}"
               @class(['btn-primary' => $status === $key, 'btn-secondary' => $status !== $key])>
                {{ $label }} <span class="mono text-xs opacity-75">{{ $total }}</span>
            </a>
        @endforeach

        <form method="GET" class="ml-auto flex gap-2">
            <input type="hidden" name="status" value="{{ $status }}">
            <input type="search" name="q" value="{{ request('q') }}" placeholder="Judul, penerbit, nama, atau NPM" aria-label="Cari sertifikat" class="input max-w-xs">
            <button class="btn-secondary">Cari</button>
        </form>
    </div>

    @if ($certificates->isEmpty())
        <x-admin.empty
            :title="$status === 'pending' ? 'Tidak ada sertifikat yang menunggu' : 'Belum ada sertifikat'"
            message="Sertifikat muncul di sini setelah mahasiswa mengunggahnya di aplikasi" />
    @else
        <div class="grid gap-4 xl:grid-cols-2">
            @foreach ($certificates as $certificate)
                <article class="card flex flex-col p-5">
                    <div class="flex items-start justify-between gap-4">
                        <div class="min-w-0">
                            <h2 class="text-sm font-medium text-slate-900">{{ $certificate->title }}</h2>
                            <p class="text-xs text-slate-500">
                                {{ $certificate->issuer }}
                                @if ($certificate->issue_date)
                                    · {{ $certificate->issue_date->locale('id')->translatedFormat('d M Y') }}
                                @endif
                            </p>
                        </div>
                        <x-admin.status :status="$certificate->status" class="shrink-0" />
                    </div>

                    @if ($certificate->user)
                        <a href="{{ route('admin.users.show', $certificate->user) }}" class="mt-3 flex items-center gap-3 rounded-lg p-2 -mx-2 hover:bg-slate-50">
                            <x-admin.avatar :name="$certificate->user->name" size="size-8" class="text-xs" />
                            <span class="min-w-0">
                                <span class="block truncate text-sm text-slate-900">{{ $certificate->user->name }}</span>
                                <span class="mono block text-xs text-slate-500">{{ $certificate->user->npm }} · {{ $certificate->user->kelas }}</span>
                            </span>
                        </a>
                    @endif

                    {{-- Evidence: uploaded file and/or credential link --}}
                    <div class="mt-3">
                        @if ($certificate->file_url)
                            @if ($certificate->isPdf())
                                <a href="{{ $certificate->file_url }}" target="_blank" rel="noopener"
                                   class="flex items-center gap-3 rounded-xl border border-slate-900/8 bg-slate-50 p-3 hover:bg-slate-100">
                                    <span class="grid size-10 place-items-center rounded-lg bg-rose-100 text-xs font-bold text-rose-700">PDF</span>
                                    <span class="text-sm text-slate-700">Buka file PDF sertifikat</span>
                                    <x-admin.icon name="external" class="ml-auto size-4 text-slate-400" />
                                </a>
                            @else
                                <a href="{{ $certificate->file_url }}" target="_blank" rel="noopener" class="block overflow-hidden rounded-xl border border-slate-900/8 bg-slate-50">
                                    <img src="{{ $certificate->file_url }}" alt="Sertifikat {{ $certificate->title }}" loading="lazy" class="max-h-64 w-full object-contain">
                                </a>
                            @endif
                        @else
                            <p class="rounded-xl border border-dashed border-slate-900/12 px-3 py-4 text-center text-xs text-slate-500">Tidak ada file yang diunggah</p>
                        @endif

                        @if ($certificate->credential_url)
                            <a href="{{ $certificate->credential_url }}" target="_blank" rel="noopener" class="link mt-2 inline-flex max-w-full items-center gap-1 text-xs">
                                <x-admin.icon name="link" class="size-3.5 shrink-0" />
                                <span class="truncate">{{ $certificate->credential_url }}</span>
                            </a>
                        @endif
                    </div>

                    @if ($certificate->status === 'rejected' && $certificate->rejection_reason)
                        <p class="mt-3 rounded-lg bg-rose-50 px-3 py-2 text-xs text-rose-800">Alasan ditolak: {{ $certificate->rejection_reason }}</p>
                    @endif

                    @if ($certificate->reviewed_at)
                        <p class="mt-2 text-xs text-slate-500">
                            Ditinjau {{ $certificate->reviewer?->name ? 'oleh ' . $certificate->reviewer->name : '' }}
                            {{ $certificate->reviewed_at->locale('id')->diffForHumans() }}
                        </p>
                    @else
                        <p class="mt-2 text-xs text-slate-500">Diunggah {{ $certificate->updated_at->locale('id')->diffForHumans() }}</p>
                    @endif

                    <div class="mt-auto flex flex-wrap items-start gap-2 pt-4">
                        @if ($certificate->status !== 'verified')
                            <form method="POST" action="{{ route('admin.certificates.verify', $certificate) }}">
                                @csrf @method('PATCH')
                                <button class="btn-primary"><x-admin.icon name="check" class="size-4" /> Verifikasi</button>
                            </form>
                        @endif

                        @if ($certificate->status !== 'rejected')
                            <details class="group flex-1" @if ($errors->has('rejection_reason') && old('certificate_id') == $certificate->id) open @endif>
                                <summary class="btn-secondary w-fit cursor-pointer list-none"><x-admin.icon name="x" class="size-4 text-slate-500" /> Tolak</summary>
                                <form method="POST" action="{{ route('admin.certificates.reject', $certificate) }}" class="mt-2 space-y-2">
                                    @csrf @method('PATCH')
                                    <input type="hidden" name="certificate_id" value="{{ $certificate->id }}">
                                    <textarea name="rejection_reason" rows="2" required maxlength="500" class="input"
                                              placeholder="Alasan penolakan, misalnya: file buram, nama tidak sesuai">{{ old('certificate_id') == $certificate->id ? old('rejection_reason') : '' }}</textarea>
                                    @if (old('certificate_id') == $certificate->id)
                                        @error('rejection_reason') <p class="text-xs text-rose-700">{{ $message }}</p> @enderror
                                    @endif
                                    <button class="btn-danger">Tolak sertifikat</button>
                                </form>
                            </details>
                        @endif
                    </div>
                </article>
            @endforeach
        </div>
        <div class="mt-4">{{ $certificates->links() }}</div>
    @endif
@endsection
