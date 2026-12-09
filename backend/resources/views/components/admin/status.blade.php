@props(['status'])
@php
    // Status reads as a colored dot plus plain text; the dot carries the meaning.
    $dot = match ($status) {
        'Pendaftaran dibuka', 'Mencari anggota', 'active', 'accepted', 'verified', 'Terverifikasi' => 'bg-emerald-500',
        'Pendaftaran segera ditutup', 'Anggota hampir lengkap', 'pending' => 'bg-amber-500',
        'Pendaftaran ditutup', 'Tidak menerima anggota lagi', 'rejected', 'Belum verifikasi' => 'bg-rose-500',
        'Akan datang', 'Sedang berlangsung', 'Tim lengkap' => 'bg-sky-600',
        default => 'bg-slate-400',
    };
    $labels = [
        'active' => 'Aktif', 'inactive' => 'Nonaktif', 'graduated' => 'Lulus',
        'pending' => 'Menunggu', 'verified' => 'Terverifikasi', 'accepted' => 'Diterima', 'rejected' => 'Ditolak', 'cancelled' => 'Dibatalkan',
    ];
@endphp
<span {{ $attributes->merge(['class' => 'inline-flex items-center gap-2 whitespace-nowrap text-xs text-slate-600']) }}>
    <span class="size-1.5 shrink-0 rounded-full {{ $dot }}"></span>
    {{ $labels[$status] ?? $status }}
</span>
