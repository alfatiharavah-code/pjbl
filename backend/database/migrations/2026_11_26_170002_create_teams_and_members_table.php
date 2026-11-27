<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('teams', function (Blueprint $table) {
            $table->id();
            $table->foreignId('leader_id')->constrained('users')->onDelete('cascade');
            $table->foreignId('competition_id')->nullable()->constrained('competitions')->onDelete('set null');
            $table->string('competition_name')->nullable();
            $table->string('name');
            $table->text('description')->nullable();
            $table->string('target_goal')->nullable();
            $table->text('project_concept')->nullable();
            $table->integer('max_members')->default(4);
            $table->json('roles_needed')->nullable();
            $table->json('skills_needed')->nullable();
            $table->date('registration_deadline')->nullable();
            $table->enum('status', ['Mencari anggota', 'Anggota hampir lengkap', 'Tim lengkap', 'Tidak menerima anggota lagi', 'Lomba selesai'])->default('Mencari anggota');
            $table->string('logo_url')->nullable();
            $table->timestamps();
        });

        Schema::create('team_members', function (Blueprint $table) {
            $table->id();
            $table->foreignId('team_id')->constrained('teams')->onDelete('cascade');
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('role')->default('Member');
            $table->timestamp('joined_at')->useCurrent();
            $table->unique(['team_id', 'user_id']);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('team_members');
        Schema::dropIfExists('teams');
    }
};
