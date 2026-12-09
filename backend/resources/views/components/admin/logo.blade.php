@props(['size' => 'size-9', 'rounded' => 'rounded-xl'])

<span {{ $attributes->merge(['class' => "inline-flex {$size} shrink-0 items-center justify-center {$rounded} shadow-xs overflow-hidden"]) }}>
    <img src="{{ asset('images/logo/skill-link-logo.jpg') }}" alt="Skill Link" class="size-full object-cover">
</span>
