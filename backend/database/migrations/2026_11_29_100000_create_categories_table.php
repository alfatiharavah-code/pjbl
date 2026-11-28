<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** Categories that used to be hard-coded in the admin and the mobile app. */
    private const DEFAULTS = [
        'Software Development',
        'UI/UX Design',
        'Mobile Apps',
        'Web Development',
        'Data Science / AI',
        'Cyber Security (CTF)',
        'IoT & Hardware',
        'Competitive Programming',
        'Business Plan & Pitching',
        'Karya Ilmiah / Paper',
    ];

    public function up(): void
    {
        Schema::create('categories', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100)->unique();
            $table->string('description')->nullable();
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        // Seed the former defaults plus any category already used in data,
        // so existing competitions and teams keep a valid category.
        $names = collect(self::DEFAULTS)
            ->merge(DB::table('competitions')->whereNotNull('category')->distinct()->pluck('category'))
            ->merge(DB::table('teams')->whereNotNull('category')->distinct()->pluck('category'))
            ->map(fn ($name) => trim($name))
            ->filter()
            ->unique(fn ($name) => mb_strtolower($name))
            ->values();

        $now = now();
        DB::table('categories')->insert($names->map(fn ($name, $i) => [
            'name' => $name,
            'sort_order' => ($i + 1) * 10,
            'created_at' => $now,
            'updated_at' => $now,
        ])->all());
    }

    public function down(): void
    {
        Schema::dropIfExists('categories');
    }
};
