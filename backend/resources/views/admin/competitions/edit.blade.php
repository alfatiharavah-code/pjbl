@extends('admin.layouts.app')

@section('title', 'Edit Kompetisi')
@section('page-title', 'Edit Kompetisi')

@section('content')
<div class="max-w-4xl">
    <div class="bg-white rounded-xl shadow-md p-6">
        <form action="{{ route('admin.competitions.update', $competition->id) }}" method="POST" enctype="multipart/form-data" class="space-y-6">
            @csrf
            @method('PUT')

            <!-- Same fields as create form -->
            <div>
                <label for="title" class="block text-sm font-medium text-gray-700 mb-2">Nama Kompetisi *</label>
                <input 
                    type="text" 
                    id="title" 
                    name="title" 
                    value="{{ old('title', $competition->title) }}"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('title') border-red-500 @enderror"
                >
                @error('title')
                    <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                @enderror
            </div>

            <div>
                <label for="organizer" class="block text-sm font-medium text-gray-700 mb-2">Penyelenggara *</label>
                <input 
                    type="text" 
                    id="organizer" 
                    name="organizer" 
                    value="{{ old('organizer', $competition->organizer) }}"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                >
            </div>

            <div>
                <label for="description" class="block text-sm font-medium text-gray-700 mb-2">Deskripsi *</label>
                <textarea 
                    id="description" 
                    name="description" 
                    rows="5"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                >{{ old('description', $competition->description) }}</textarea>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                    <label for="category" class="block text-sm font-medium text-gray-700 mb-2">Kategori *</label>
                    <select 
                        id="category" 
                        name="category"
                        required
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                        @foreach($categories as $cat)
                            <option value="{{ $cat->name }}" {{ old('category', $competition->category) == $cat->name ? 'selected' : '' }}>
                                {{ $cat->name }}
                            </option>
                        @endforeach
                    </select>
                </div>

                <div>
                    <label for="level" class="block text-sm font-medium text-gray-700 mb-2">Level *</label>
                    <select 
                        id="level" 
                        name="level"
                        required
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                        @foreach(['Kampus', 'Regional', 'Nasional', 'Internasional'] as $level)
                            <option value="{{ $level }}" {{ old('level', $competition->level) == $level ? 'selected' : '' }}>{{ $level }}</option>
                        @endforeach
                    </select>
                </div>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div>
                    <label for="start_date" class="block text-sm font-medium text-gray-700 mb-2">Tanggal Mulai</label>
                    <input 
                        type="date" 
                        id="start_date" 
                        name="start_date" 
                        value="{{ old('start_date', $competition->start_date ? $competition->start_date->format('Y-m-d') : '') }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>

                <div>
                    <label for="deadline" class="block text-sm font-medium text-gray-700 mb-2">Deadline *</label>
                    <input 
                        type="date" 
                        id="deadline" 
                        name="deadline" 
                        value="{{ old('deadline', $competition->deadline->format('Y-m-d')) }}"
                        required
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>

                <div>
                    <label for="event_date" class="block text-sm font-medium text-gray-700 mb-2">Tanggal Event</label>
                    <input 
                        type="date" 
                        id="event_date" 
                        name="event_date" 
                        value="{{ old('event_date', $competition->event_date ? $competition->event_date->format('Y-m-d') : '') }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>
            </div>

            <div>
                <label for="status" class="block text-sm font-medium text-gray-700 mb-2">Status *</label>
                <select 
                    id="status" 
                    name="status"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                >
                    @foreach(['Akan datang', 'Pendaftaran dibuka', 'Pendaftaran segera ditutup', 'Pendaftaran ditutup', 'Sedang berlangsung', 'Selesai'] as $status)
                        <option value="{{ $status }}" {{ old('status', $competition->status) == $status ? 'selected' : '' }}>{{ $status }}</option>
                    @endforeach
                </select>
            </div>

            <div>
                <label for="prize" class="block text-sm font-medium text-gray-700 mb-2">Hadiah</label>
                <textarea 
                    id="prize" 
                    name="prize" 
                    rows="2"
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                >{{ old('prize', $competition->prize) }}</textarea>
            </div>

            <div>
                <label for="requirements" class="block text-sm font-medium text-gray-700 mb-2">Persyaratan</label>
                <textarea 
                    id="requirements" 
                    name="requirements" 
                    rows="3"
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                >{{ old('requirements', $competition->requirements) }}</textarea>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                    <label for="registration_url" class="block text-sm font-medium text-gray-700 mb-2">Link Pendaftaran</label>
                    <input 
                        type="url" 
                        id="registration_url" 
                        name="registration_url" 
                        value="{{ old('registration_url', $competition->registration_url) }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>

                <div>
                    <label for="poster_url" class="block text-sm font-medium text-gray-700 mb-2">Link Poster (URL)</label>
                    <input 
                        type="url" 
                        id="poster_url" 
                        name="poster_url" 
                        value="{{ old('poster_url', $competition->poster_url) }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>
            </div>

            <!-- Current Thumbnail -->
            @if($competition->poster_url)
            <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Thumbnail Saat Ini</label>
                <div class="flex items-center gap-4">
                    <img src="{{ $competition->poster_url }}" alt="{{ $competition->title }}" class="w-32 h-32 object-cover rounded-lg border">
                    <label class="flex items-center gap-2 cursor-pointer">
                        <input type="checkbox" name="delete_thumbnail" value="1" class="rounded">
                        <span class="text-sm text-red-600">Hapus thumbnail</span>
                    </label>
                </div>
            </div>
            @endif

            <!-- New Thumbnail Upload -->
            <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">{{ $competition->poster_url ? 'Ganti Thumbnail' : 'Upload Thumbnail' }}</label>
                <input type="file" name="thumbnail" accept="image/*" class="w-full px-4 py-2 border border-gray-300 rounded-lg">
                <p class="mt-1 text-xs text-gray-500">PNG, JPG, GIF, WEBP (Max 5MB). Gambar akan dikompres otomatis.</p>
            </div>

            <!-- Actions -->
            <div class="flex items-center justify-end gap-4 pt-6 border-t">
                <a href="{{ route('admin.competitions.index') }}" class="px-6 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors">
                    Batal
                </a>
                <button type="submit" class="px-6 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors flex items-center gap-2">
                    <span class="iconify" data-icon="mdi:check" data-width="20"></span>
                    Update Kompetisi
                </button>
            </div>
        </form>
    </div>
</div>
@endsection
