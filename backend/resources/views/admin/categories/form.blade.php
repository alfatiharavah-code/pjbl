@extends('admin.layouts.app')

@section('title', 'Edit Kategori')

@section('content')
    <a href="{{ route('admin.categories.index') }}" class="link mb-4 inline-flex items-center gap-1">
        <x-admin.icon name="chevron-left" class="size-4" /> Kategori
    </a>
    <h1 class="page-title mb-8">{{ $category->name }}</h1>

    <form method="POST" action="{{ route('admin.categories.update', $category) }}" class="card max-w-xl space-y-5 p-6">
        @csrf @method('PUT')

        <x-admin.field label="Nama" name="name">
            <input id="name" name="name" value="{{ old('name', $category->name) }}" required maxlength="100" class="input">
        </x-admin.field>
        @if ($competitionCount || $teamCount)
            <p class="-mt-2 text-xs text-slate-500">
                Dipakai {{ $competitionCount }} lomba dan {{ $teamCount }} tim. Mengganti nama akan memperbarui semuanya.
            </p>
        @endif

        <x-admin.field label="Deskripsi" name="description" hint="Opsional">
            <input id="description" name="description" value="{{ old('description', $category->description) }}" maxlength="255" class="input">
        </x-admin.field>

        <x-admin.field label="Urutan" name="sort_order" hint="Angka kecil tampil lebih dulu">
            <input id="sort_order" type="number" min="0" name="sort_order" value="{{ old('sort_order', $category->sort_order) }}" class="input w-32 tabular-nums">
        </x-admin.field>

        <div class="flex justify-end gap-2 pt-2">
            <a href="{{ route('admin.categories.index') }}" class="btn-ghost">Batal</a>
            <button class="btn-primary">Simpan perubahan</button>
        </div>
    </form>
@endsection
