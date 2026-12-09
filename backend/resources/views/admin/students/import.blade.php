@extends('admin.layouts.app')

@section('title', 'Import Mahasiswa')
@section('page-title', 'Import Mahasiswa dari CSV')

@section('content')
<div class="max-w-4xl space-y-6">
    <!-- Instructions Card -->
    <div class="bg-blue-50 border border-blue-200 rounded-xl p-6">
        <div class="flex items-start gap-3">
            <span class="iconify text-blue-600 text-2xl flex-shrink-0" data-icon="mdi:information"></span>
            <div class="flex-1">
                <h3 class="font-semibold text-blue-900 mb-2">Format File CSV</h3>
                <div class="text-sm text-blue-800 space-y-2">
                    <p>File CSV harus memiliki header dengan kolom berikut:</p>
                    <code class="block bg-blue-100 px-3 py-2 rounded font-mono text-xs">
                        npm,nama,angkatan,kelas,status
                    </code>
                    <ul class="list-disc list-inside space-y-1 ml-2">
                        <li><strong>npm</strong>: Nomor Pokok Mahasiswa (10 digit)</li>
                        <li><strong>nama</strong>: Nama lengkap mahasiswa</li>
                        <li><strong>angkatan</strong>: Tahun angkatan (4 digit, misal: 2023)</li>
                        <li><strong>kelas</strong>: Kelas (misal: TRPL-A)</li>
                        <li><strong>status</strong>: Status mahasiswa (active, inactive, graduated)</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>

    <!-- Example -->
    <div class="bg-white rounded-xl shadow-md p-6">
        <h3 class="font-semibold text-gray-900 mb-3">Contoh Data CSV</h3>
        <div class="bg-gray-50 border border-gray-200 rounded-lg p-4 overflow-x-auto">
            <pre class="text-xs font-mono text-gray-700">npm,nama,angkatan,kelas,status
2306123456,John Doe,2023,TRPL-A,active
2306123457,Jane Smith,2023,TRPL-B,active
2206123458,Alice Johnson,2022,TRPL-A,active
2206123459,Bob Williams,2022,TRPL-C,inactive</pre>
        </div>
        <div class="mt-4">
            <a 
                href="data:text/csv;charset=utf-8,npm,nama,angkatan,kelas,status%0A2306123456,John Doe,2023,TRPL-A,active%0A2306123457,Jane Smith,2023,TRPL-B,active" 
                download="template_mahasiswa.csv"
                class="inline-flex items-center gap-2 text-indigo-600 hover:text-indigo-700 text-sm font-medium"
            >
                <span class="iconify" data-icon="mdi:download" data-width="16"></span>
                Download Template CSV
            </a>
        </div>
    </div>

    <!-- Upload Form -->
    <div class="bg-white rounded-xl shadow-md p-6">
        <h3 class="font-semibold text-gray-900 mb-4">Upload File CSV</h3>
        
        <form action="{{ route('admin.students.import.process') }}" method="POST" enctype="multipart/form-data" class="space-y-6">
            @csrf

            @if(session('import_errors'))
                <div class="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
                    <div class="flex items-start gap-2">
                        <span class="iconify text-yellow-600 flex-shrink-0" data-icon="mdi:alert" data-width="20"></span>
                        <div class="flex-1">
                            <h4 class="font-semibold text-yellow-900 mb-2">Ditemukan Error Saat Import:</h4>
                            <div class="text-sm text-yellow-800 space-y-1 max-h-48 overflow-y-auto">
                                @foreach(session('import_errors') as $error)
                                    <p>• {{ $error }}</p>
                                @endforeach
                            </div>
                        </div>
                    </div>
                </div>
            @endif

            <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Pilih File CSV *</label>
                <div class="flex items-center justify-center w-full">
                    <label for="file" class="flex flex-col items-center justify-center w-full h-48 border-2 border-gray-300 border-dashed rounded-lg cursor-pointer bg-gray-50 hover:bg-gray-100">
                        <div class="flex flex-col items-center justify-center pt-5 pb-6" id="file-preview">
                            <span class="iconify text-gray-400 mb-3" data-icon="mdi:file-upload" data-width="48"></span>
                            <p class="mb-2 text-sm text-gray-500"><span class="font-semibold">Klik untuk upload</span> atau drag & drop</p>
                            <p class="text-xs text-gray-500">CSV atau TXT (Max 2MB)</p>
                        </div>
                        <input 
                            id="file" 
                            name="file" 
                            type="file" 
                            accept=".csv,.txt" 
                            required
                            class="hidden" 
                            onchange="showFileName(event)"
                        />
                    </label>
                </div>
                @error('file')
                    <p class="mt-1 text-sm text-red-600">{{ $message }}</p>
                @enderror
            </div>

            <div class="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
                <div class="flex items-start gap-2">
                    <span class="iconify text-yellow-600 flex-shrink-0" data-icon="mdi:alert-circle" data-width="20"></span>
                    <div class="text-sm text-yellow-800">
                        <strong>Perhatian:</strong>
                        <ul class="list-disc list-inside mt-1 space-y-1">
                            <li>NPM yang sudah ada akan <strong>diperbarui</strong> datanya</li>
                            <li>Baris dengan data tidak valid akan dilewati</li>
                            <li>Pastikan format CSV sesuai dengan template</li>
                        </ul>
                    </div>
                </div>
            </div>

            <div class="flex items-center justify-end gap-4 pt-6 border-t">
                <a href="{{ route('admin.students.index') }}" class="px-6 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50">
                    Batal
                </a>
                <button type="submit" class="px-6 py-2 bg-indigo-600 text-white rounded-lg hover:bg-indigo-700 flex items-center gap-2">
                    <span class="iconify" data-icon="mdi:upload" data-width="20"></span>
                    Upload & Import
                </button>
            </div>
        </form>
    </div>
</div>

@push('scripts')
<script>
function showFileName(event) {
    const file = event.target.files[0];
    if (file) {
        const preview = document.getElementById('file-preview');
        preview.innerHTML = `
            <span class="iconify text-indigo-600 mb-2" data-icon="mdi:file-delimited" data-width="48"></span>
            <p class="text-sm font-semibold text-gray-900">${file.name}</p>
            <p class="text-xs text-gray-500 mt-1">${(file.size / 1024).toFixed(2)} KB</p>
        `;
    }
}
</script>
@endpush
@endsection
