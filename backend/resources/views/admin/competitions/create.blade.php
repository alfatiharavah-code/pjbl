@extends('admin.layouts.app')

@section('title', 'Tambah Kompetisi')
@section('page-title', 'Tambah Kompetisi')

@section('content')
<div class="max-w-4xl">
    <div class="bg-white rounded-xl shadow-md p-6">
        <form action="{{ route('admin.competitions.store') }}" method="POST" enctype="multipart/form-data" class="space-y-6">
            @csrf

            <!-- Title -->
            <div>
                <label for="title" class="block text-sm font-medium text-gray-700 mb-2">Nama Kompetisi *</label>
                <input 
                    type="text" 
                    id="title" 
                    name="title" 
                    value="{{ old('title') }}"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('title') border-red-500 @enderror"
                >
                @error('title')
                    <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                @enderror
            </div>

            <!-- Organizer -->
            <div>
                <label for="organizer" class="block text-sm font-medium text-gray-700 mb-2">Penyelenggara *</label>
                <input 
                    type="text" 
                    id="organizer" 
                    name="organizer" 
                    value="{{ old('organizer') }}"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('organizer') border-red-500 @enderror"
                >
                @error('organizer')
                    <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                @enderror
            </div>

            <!-- Description -->
            <div>
                <label for="description" class="block text-sm font-medium text-gray-700 mb-2">Deskripsi *</label>
                <textarea 
                    id="description" 
                    name="description" 
                    rows="5"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('description') border-red-500 @enderror"
                >{{ old('description') }}</textarea>
                @error('description')
                    <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                @enderror
            </div>

            <!-- Category & Level -->
            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                    <label for="category" class="block text-sm font-medium text-gray-700 mb-2">Kategori *</label>
                    <select 
                        id="category" 
                        name="category"
                        required
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('category') border-red-500 @enderror"
                    >
                        <option value="">Pilih Kategori</option>
                        @foreach($categories as $cat)
                            <option value="{{ $cat->name }}" {{ old('category') == $cat->name ? 'selected' : '' }}>
                                {{ $cat->name }}
                            </option>
                        @endforeach
                    </select>
                    @error('category')
                        <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                    @enderror
                </div>

                <div>
                    <label for="level" class="block text-sm font-medium text-gray-700 mb-2">Level *</label>
                    <select 
                        id="level" 
                        name="level"
                        required
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('level') border-red-500 @enderror"
                    >
                        <option value="">Pilih Level</option>
                        <option value="Kampus" {{ old('level') == 'Kampus' ? 'selected' : '' }}>Kampus</option>
                        <option value="Regional" {{ old('level') == 'Regional' ? 'selected' : '' }}>Regional</option>
                        <option value="Nasional" {{ old('level') == 'Nasional' ? 'selected' : '' }}>Nasional</option>
                        <option value="Internasional" {{ old('level') == 'Internasional' ? 'selected' : '' }}>Internasional</option>
                    </select>
                    @error('level')
                        <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                    @enderror
                </div>
            </div>

            <!-- Dates -->
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div>
                    <label for="start_date" class="block text-sm font-medium text-gray-700 mb-2">Tanggal Mulai</label>
                    <input 
                        type="date" 
                        id="start_date" 
                        name="start_date" 
                        value="{{ old('start_date') }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>

                <div>
                    <label for="deadline" class="block text-sm font-medium text-gray-700 mb-2">Deadline *</label>
                    <input 
                        type="date" 
                        id="deadline" 
                        name="deadline" 
                        value="{{ old('deadline') }}"
                        required
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent @error('deadline') border-red-500 @enderror"
                    >
                    @error('deadline')
                        <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                    @enderror
                </div>

                <div>
                    <label for="event_date" class="block text-sm font-medium text-gray-700 mb-2">Tanggal Event</label>
                    <input 
                        type="date" 
                        id="event_date" 
                        name="event_date" 
                        value="{{ old('event_date') }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    >
                </div>
            </div>

            <!-- Status -->
            <div>
                <label for="status" class="block text-sm font-medium text-gray-700 mb-2">Status *</label>
                <select 
                    id="status" 
                    name="status"
                    required
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                >
                    <option value="Akan datang" {{ old('status') == 'Akan datang' ? 'selected' : '' }}>Akan datang</option>
                    <option value="Pendaftaran dibuka" {{ old('status') == 'Pendaftaran dibuka' ? 'selected' : '' }}>Pendaftaran dibuka</option>
                    <option value="Pendaftaran segera ditutup" {{ old('status') == 'Pendaftaran segera ditutup' ? 'selected' : '' }}>Pendaftaran segera ditutup</option>
                    <option value="Pendaftaran ditutup" {{ old('status') == 'Pendaftaran ditutup' ? 'selected' : '' }}>Pendaftaran ditutup</option>
                    <option value="Sedang berlangsung" {{ old('status') == 'Sedang berlangsung' ? 'selected' : '' }}>Sedang berlangsung</option>
                    <option value="Selesai" {{ old('status') == 'Selesai' ? 'selected' : '' }}>Selesai</option>
                </select>
            </div>

            <!-- Prize -->
            <div>
                <label for="prize" class="block text-sm font-medium text-gray-700 mb-2">Hadiah</label>
                <textarea 
                    id="prize" 
                    name="prize" 
                    rows="2"
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    placeholder="Juara 1: Rp 10.000.000, Juara 2: Rp 5.000.000"
                >{{ old('prize') }}</textarea>
            </div>

            <!-- Requirements -->
            <div>
                <label for="requirements" class="block text-sm font-medium text-gray-700 mb-2">Persyaratan</label>
                <textarea 
                    id="requirements" 
                    name="requirements" 
                    rows="3"
                    class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                    placeholder="Mahasiswa aktif, maksimal 3 orang per tim, dll."
                >{{ old('requirements') }}</textarea>
            </div>

            <!-- URLs -->
            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <div>
                    <label for="registration_url" class="block text-sm font-medium text-gray-700 mb-2">Link Pendaftaran</label>
                    <input 
                        type="url" 
                        id="registration_url" 
                        name="registration_url" 
                        value="{{ old('registration_url') }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                        placeholder="https://..."
                    >
                </div>

                <div>
                    <label for="poster_url" class="block text-sm font-medium text-gray-700 mb-2">Link Poster (URL)</label>
                    <input 
                        type="url" 
                        id="poster_url" 
                        name="poster_url" 
                        value="{{ old('poster_url') }}"
                        class="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
                        placeholder="https://..."
                    >
                </div>
            </div>

            <!-- Thumbnail Upload -->
            <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Upload Thumbnail/Poster</label>
                <div class="flex items-center justify-center w-full">
                    <label for="thumbnail" class="flex flex-col items-center justify-center w-full h-64 border-2 border-gray-300 border-dashed rounded-lg cursor-pointer bg-gray-50 hover:bg-gray-100 transition-colors">
                        <div class="flex flex-col items-center justify-center pt-5 pb-6" id="thumbnail-preview-container">
                            <span class="iconify text-gray-400 mb-3" data-icon="mdi:cloud-upload" data-width="48"></span>
                            <p class="mb-2 text-sm text-gray-500"><span class="font-semibold">Klik untuk upload</span> atau drag & drop</p>
                            <p class="text-xs text-gray-500">PNG, JPG, GIF, WEBP (Max 5MB)</p>
                            <p class="text-xs text-gray-400 mt-1">Gambar akan dikompres otomatis</p>
                        </div>
                        <input id="thumbnail" name="thumbnail" type="file" class="hidden" accept="image/*" onchange="previewThumbnail(event)" />
                    </label>
                </div>
                @error('thumbnail')
                    <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                @enderror
            </div>

            <!-- Actions -->
            <div class="flex items-center justify-end gap-4 pt-6 border-t">
                <a href="{{ route('admin.competitions.index') }}" class="px-6 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors">
                    Batal
                </a>
                <button type="submit" class="px-6 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 transition-colors flex items-center gap-2">
                    <span class="iconify" data-icon="mdi:check" data-width="20"></span>
                    Simpan Kompetisi
                </button>
            </div>
        </form>
    </div>
</div>

@push('scripts')
<script>
function previewThumbnail(event) {
    const file = event.target.files[0];
    if (file) {
        const reader = new FileReader();
        reader.onload = function(e) {
            const container = document.getElementById('thumbnail-preview-container');
            container.innerHTML = `
                <img src="${e.target.result}" class="max-h-56 rounded-lg" alt="Preview">
                <p class="mt-2 text-sm text-gray-600">${file.name}</p>
            `;
        };
        reader.readAsDataURL(file);
    }
}
</script>
@endpush
@endsection
