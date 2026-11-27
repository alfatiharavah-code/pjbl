<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Student extends Model
{
    use HasFactory;

    protected $fillable = [
        'npm',
        'nama',
        'angkatan',
        'kelas',
        'status',
    ];

    public function userAccount()
    {
        return $this->hasOne(User::class, 'npm', 'npm');
    }
}
