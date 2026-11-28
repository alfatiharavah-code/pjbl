@props(['date'])
@php
    $days = (int) today()->diffInDays($date, false);
    [$text, $color] = match (true) {
        $days < 0 => ['Ditutup', 'text-slate-400'],
        $days === 0 => ['Hari ini', 'text-rose-700'],
        $days <= 7 => ["{$days} hari lagi", 'text-rose-700'],
        default => ["{$days} hari lagi", 'text-slate-500'],
    };
@endphp
<span {{ $attributes->merge(['class' => "text-xs tabular-nums {$color}"]) }}>{{ $text }}</span>
