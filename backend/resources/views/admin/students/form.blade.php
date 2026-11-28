@extends('admin.layouts.app')

@php $editing = $student->exists; @endphp

@section('title', $editing ? 'Edit NPM' : 'Tambah NPM')

@section('content')
    <a href="{{ route('admin.students.index') }}" class="link mb-4 inline-flex items-center gap-1">
        <x-admin.icon name="chevron-left" class="size-4" /> Master NPM
    </a>
    <h1 class="page-title mb-8">{{ $editing ? $student->nama : 'Tambah NPM' }}</h1>

    <form method="POST" action="{{ $editing ? route('admin.students.update', $student) : route('admin.students.store') }}" class="card max-w-xl space-y-5 p-6">
        @csrf
        @if ($editing) @method('PUT') @endif

        <x-admin.field label="NPM" name="npm">
            <input id="npm" name="npm" value="{{ old('npm', $student->npm) }}" required inputmode="numeric" class="input font-mono tabular-nums">
        </x-admin.field>
        <x-admin.field label="Nama lengkap" name="nama">
            <input id="nama" name="nama" value="{{ old('nama', $student->nama) }}" required class="input">
        </x-admin.field>
        <div class="grid gap-5 sm:grid-cols-3">
            <x-admin.field label="Angkatan" name="angkatan">
                <input id="angkatan" name="angkatan" value="{{ old('angkatan', $student->angkatan) }}" required inputmode="numeric" maxlength="4" class="input tabular-nums" placeholder="2024">
            </x-admin.field>
            <x-admin.field label="Kelas" name="kelas">
                <input id="kelas" name="kelas" value="{{ old('kelas', $student->kelas) }}" required class="input" placeholder="TRPL-A">
            </x-admin.field>
            <x-admin.field label="Status" name="status">
                <select id="status" name="status" class="input">
                    @foreach (['active' => 'Aktif', 'inactive' => 'Nonaktif', 'graduated' => 'Lulus'] as $value => $label)
                        <option value="{{ $value }}" @selected(old('status', $student->status) === $value)>{{ $label }}</option>
                    @endforeach
                </select>
            </x-admin.field>
        </div>

        <div class="flex justify-end gap-2 pt-2">
            <a href="{{ route('admin.students.index') }}" class="btn-ghost">Batal</a>
            <button class="btn-primary">{{ $editing ? 'Simpan perubahan' : 'Tambah' }}</button>
        </div>
    </form>
@endsection
