@props(['filled', 'max', 'label' => true])
{{-- Signature: team capacity as member slots, filled ● and open ○ --}}
@php $filled = min((int) $filled, (int) $max); @endphp
<span {{ $attributes->merge(['class' => 'inline-flex items-center gap-2 text-xs text-slate-500']) }}
      title="{{ $filled }} dari {{ $max }} slot anggota terisi">
    <span class="flex gap-1" aria-hidden="true">
        @for ($i = 0; $i < $max; $i++)
            <span @class([
                'size-2 rounded-full',
                'bg-slate-700' => $i < $filled,
                'ring-1 ring-inset ring-slate-400' => $i >= $filled,
            ])></span>
        @endfor
    </span>
    @if ($label)
        <span class="tabular-nums">{{ $filled }}/{{ $max }}</span>
    @endif
</span>
