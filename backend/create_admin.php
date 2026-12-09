<?php

require __DIR__.'/vendor/autoload.php';

$app = require_once __DIR__.'/bootstrap/app.php';
$app->make(\Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\User;
use Illuminate\Support\Facades\Hash;

// Check if admin exists
$adminExists = User::where('role', 'admin')->exists();

if ($adminExists) {
    echo "✅ Admin user already exists!\n";
    $admin = User::where('role', 'admin')->first();
    echo "Email: {$admin->email}\n";
    echo "Name: {$admin->name}\n";
} else {
    echo "Creating admin user...\n";
    
    $admin = User::create([
        'name' => 'Admin',
        'email' => 'admin@skulllink.com',
        'password' => Hash::make('password123'),
        'role' => 'admin',
        'email_verified_at' => now(),
    ]);
    
    echo "✅ Admin user created successfully!\n";
    echo "Email: admin@skulllink.com\n";
    echo "Password: password123\n";
}

echo "\n📊 Database Stats:\n";
echo "Total Users: " . User::count() . "\n";
echo "Admin Users: " . User::where('role', 'admin')->count() . "\n";
echo "Student Users: " . User::where('role', 'user')->count() . "\n";
