@props(['title', 'message' => null])
<div {{ $attributes->merge(['class' => 'rounded-xl border border-dashed border-slate-900/12 px-6 py-12 text-center']) }}>
    <p class="text-sm font-medium text-slate-800">{{ $title }}</p>
    @if ($message)
        <p class="mt-1 text-sm text-slate-500">{{ $message }}</p>
    @endif
    {{ $slot }}
</div>
