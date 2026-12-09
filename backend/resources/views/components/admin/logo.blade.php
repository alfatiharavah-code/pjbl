@props(['size' => 'size-9'])

<span {{ $attributes->merge(['class' => "relative inline-flex {$size} shrink-0 items-center justify-center rounded-[11px] bg-[#dbe8ff] overflow-hidden"]) }}>
    <img src="{{ asset('images/logo/kepala-1.svg') }}" alt="" class="absolute inset-[13.89%_69.65%_72.35%_14.95%] size-auto max-w-none">
    <img src="{{ asset('images/logo/badan-1.svg') }}" alt="" class="absolute inset-[22.4%_52.37%_54.88%_11.11%] size-auto max-w-none">
    <img src="{{ asset('images/logo/gelombang-luar.svg') }}" alt="" class="absolute inset-[24.32%_26.55%_44.44%_38.34%] size-auto max-w-none">
    <img src="{{ asset('images/logo/gelombang-tengah.svg') }}" alt="" class="absolute inset-[38.19%_26.57%_44.43%_53.93%] size-auto max-w-none">
    <img src="{{ asset('images/logo/kepala-2.svg') }}" alt="" class="absolute inset-[52.12%_14.93%_34.09%_69.62%] size-auto max-w-none">
    <img src="{{ asset('images/logo/badan-2.svg') }}" alt="" class="absolute inset-[60.81%_11.11%_16.67%_52.38%] size-auto max-w-none">
</span>
