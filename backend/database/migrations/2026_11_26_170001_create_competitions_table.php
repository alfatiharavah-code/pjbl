<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('competitions', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('organizer');
            $table->text('description');
            $table->string('category');
            $table->enum('level', ['Kampus', 'Regional', 'Nasional', 'Internasional'])->default('Nasional');
            $table->date('start_date')->nullable();
            $table->date('deadline');
            $table->date('event_date')->nullable();
            $table->string('prize')->nullable();
            $table->text('requirements')->nullable();
            $table->string('registration_url')->nullable();
            $table->string('poster_url')->nullable();
            $table->enum('status', ['Akan datang', 'Pendaftaran dibuka', 'Pendaftaran segera ditutup', 'Pendaftaran ditutup', 'Sedang berlangsung', 'Selesai'])->default('Pendaftaran dibuka');
            $table->foreignId('created_by')->nullable()->constrained('users')->onDelete('set null');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('competitions');
    }
};
