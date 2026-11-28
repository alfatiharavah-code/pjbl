@props(['name', 'size' => 'size-9'])
@php
    $initials = collect(preg_split('/\s+/', trim($name)))
        ->filter()->take(2)
        ->map(fn ($part) => mb_strtoupper(mb_substr($part, 0, 1)))
        ->implode('');
@endphp
<span {{ $attributes->merge(['class' => "{$size} inline-flex shrink-0 items-center justify-center rounded-full bg-slate-100 text-xs font-medium text-slate-600"]) }}>{{ $initials }}</span>
