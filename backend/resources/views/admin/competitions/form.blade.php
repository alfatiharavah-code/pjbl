@extends('admin.layouts.app')

@php $editing = $competition->exists; @endphp

@section('title', $editing ? 'Edit Lomba' : 'Tambah Lomba')

@section('content')
    <a href="{{ route('admin.competitions.index') }}" class="link mb-4 inline-flex items-center gap-1">
        <x-admin.icon name="chevron-left" class="size-4" /> Lomba
    </a>
    <h1 class="page-title mb-8">{{ $editing ? $competition->title : 'Tambah lomba' }}</h1>

    <form method="POST" action="{{ $editing ? route('admin.competitions.update', $competition) : route('admin.competitions.store') }}" class="max-w-3xl space-y-6">
        @csrf
        @if ($editing) @method('PUT') @endif

        <section class="card space-y-5 p-6">
            <h2 class="section-title">Informasi utama</h2>

            <x-admin.field label="Nama lomba" name="title">
                <input id="title" name="title" value="{{ old('title', $competition->title) }}" required class="input" placeholder="GEMASTIK XVIII 2026 - Pengembangan Perangkat Lunak">
            </x-admin.field>

            <div class="grid gap-5 sm:grid-cols-2">
                <x-admin.field label="Penyelenggara" name="organizer">
                    <input id="organizer" name="organizer" value="{{ old('organizer', $competition->organizer) }}" required class="input">
                </x-admin.field>
                @php
                    $other = \App\Models\Category::OTHER;
                    $selectedCategory = old('category', $competition->category);
                    // A category that is no longer in the list is shown in the "Lain-lain" box.
                    $customCategory = old('custom_category', $selectedCategory && $selectedCategory !== $other && !in_array($selectedCategory, $categories, true) ? $selectedCategory : '');
                    if ($customCategory !== '') {
                        $selectedCategory = $other;
                    }
                @endphp
                <x-admin.field label="Kategori" name="category">
                    <select id="category" name="category" required class="input" data-other-select="custom-category-field">
                        <option value="" disabled @selected(!$selectedCategory)>Pilih kategori</option>
                        @foreach ($categories as $category)
                            <option @selected($selectedCategory === $category)>{{ $category }}</option>
                        @endforeach
                        <option value="{{ $other }}" @selected($selectedCategory === $other)>Lain-lain</option>
                    </select>
                    <div id="custom-category-field" @class(['space-y-2', 'hidden' => $selectedCategory !== $other])>
                        <input id="custom_category" name="custom_category" value="{{ $customCategory }}" maxlength="100"
                               class="input" placeholder="Tulis kategori lomba" aria-label="Kategori lain">
                        @error('custom_category')
                            <p class="text-xs text-rose-700">{{ $message }}</p>
                        @else
                            <p class="text-xs text-slate-500">Kategori ini akan ditambahkan ke daftar Kategori</p>
                        @enderror
                    </div>
                </x-admin.field>
                <x-admin.field label="Tingkat" name="level">
                    <select id="level" name="level" class="input">
                        @foreach ($levels as $level)
                            <option @selected(old('level', $competition->level) === $level)>{{ $level }}</option>
                        @endforeach
                    </select>
                </x-admin.field>
                <x-admin.field label="Status" name="status">
                    <select id="status" name="status" class="input">
                        @foreach ($statuses as $status)
                            <option @selected(old('status', $competition->status) === $status)>{{ $status }}</option>
                        @endforeach
                    </select>
                </x-admin.field>
            </div>

            <x-admin.field label="Deskripsi" name="description">
                <textarea id="description" name="description" rows="4" required class="input">{{ old('description', $competition->description) }}</textarea>
            </x-admin.field>
        </section>

        <section class="card space-y-5 p-6">
            <h2 class="section-title">Jadwal</h2>
            <div class="grid gap-5 sm:grid-cols-3">
                <x-admin.field label="Pendaftaran dibuka" name="start_date">
                    <input id="start_date" type="date" name="start_date" value="{{ old('start_date', $competition->start_date?->format('Y-m-d')) }}" class="input">
                </x-admin.field>
                <x-admin.field label="Deadline pendaftaran" name="deadline">
                    <input id="deadline" type="date" name="deadline" value="{{ old('deadline', $competition->deadline?->format('Y-m-d')) }}" required class="input">
                </x-admin.field>
                <x-admin.field label="Tanggal pelaksanaan" name="event_date">
                    <input id="event_date" type="date" name="event_date" value="{{ old('event_date', $competition->event_date?->format('Y-m-d')) }}" class="input">
                </x-admin.field>
            </div>
        </section>

        <section class="card space-y-5 p-6">
            <h2 class="section-title">Detail tambahan</h2>
            <x-admin.field label="Hadiah" name="prize">
                <input id="prize" name="prize" value="{{ old('prize', $competition->prize) }}" class="input" placeholder="Total Rp 50.000.000 + sertifikat">
            </x-admin.field>
            <x-admin.field label="Persyaratan" name="requirements" hint="Satu syarat per baris">
                <textarea id="requirements" name="requirements" rows="4" class="input">{{ old('requirements', $competition->requirements) }}</textarea>
            </x-admin.field>
            <div class="grid gap-5 sm:grid-cols-2">
                <x-admin.field label="Link pendaftaran" name="registration_url">
                    <input id="registration_url" type="url" name="registration_url" value="{{ old('registration_url', $competition->registration_url) }}" class="input" placeholder="https://">
                </x-admin.field>
                <x-admin.field label="URL poster" name="poster_url">
                    <input id="poster_url" type="url" name="poster_url" value="{{ old('poster_url', $competition->poster_url) }}" class="input" placeholder="https://">
                </x-admin.field>
            </div>
        </section>

        <div class="flex flex-wrap items-center justify-between gap-4 pt-2">
            @unless ($editing)
                <label class="flex items-center gap-2 text-sm text-slate-600">
                    <input type="checkbox" name="notify" value="1" @checked(old('notify', true)) class="size-4 rounded border-slate-300 accent-sky-700">
                    Kirim notifikasi lomba baru ke semua mahasiswa
                </label>
            @else
                <span></span>
            @endunless
            <div class="flex gap-2">
                <a href="{{ route('admin.competitions.index') }}" class="btn-ghost">Batal</a>
                <button class="btn-primary">{{ $editing ? 'Simpan perubahan' : 'Simpan lomba' }}</button>
            </div>
        </div>
    </form>
@endsection
