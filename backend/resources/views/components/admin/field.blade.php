@props(['label', 'name', 'hint' => null])
<div {{ $attributes->merge(['class' => 'space-y-2']) }}>
    <label for="{{ $name }}" class="block text-sm text-slate-700">{{ $label }}</label>
    {{ $slot }}
    @error($name)
        <p class="text-xs text-rose-700">{{ $message }}</p>
    @elseif ($hint)
        <p class="text-xs text-slate-500">{{ $hint }}</p>
    @enderror
</div>
