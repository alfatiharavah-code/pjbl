<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Certificates can carry an uploaded file (image or PDF) and go through
     * admin review: pending -> verified | rejected.
     */
    public function up(): void
    {
        Schema::table('user_certificates', function (Blueprint $table) {
            $table->string('file_url')->nullable()->after('credential_url');
            $table->string('file_type', 10)->nullable()->after('file_url'); // image | pdf
            $table->string('status', 20)->default('pending')->after('file_type')->index();
            $table->string('rejection_reason', 500)->nullable()->after('status');
            $table->foreignId('reviewed_by')->nullable()->after('rejection_reason')->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable()->after('reviewed_by');
        });
    }

    public function down(): void
    {
        Schema::table('user_certificates', function (Blueprint $table) {
            $table->dropConstrainedForeignId('reviewed_by');
            $table->dropColumn(['file_url', 'file_type', 'status', 'rejection_reason', 'reviewed_at']);
        });
    }
};
