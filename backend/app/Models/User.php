<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'npm',
        'name',
        'email',
        'password',
        'role',
        'is_verified',
        'angkatan',
        'kelas',
        'avatar_url',
        'bio',
        'github_url',
        'linkedin_url',
        'phone',
        'status_looking_team',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_verified' => 'boolean',
            'status_looking_team' => 'boolean',
        ];
    }

    public function isAdmin(): bool
    {
        return $this->role === 'admin';
    }

    public function studentMaster()
    {
        return $this->belongsTo(Student::class, 'npm', 'npm');
    }

    public function skills()
    {
        return $this->hasMany(UserSkill::class);
    }

    public function portfolios()
    {
        return $this->hasMany(UserPortfolio::class);
    }

    public function certificates()
    {
        return $this->hasMany(UserCertificate::class);
    }

    public function ledTeams()
    {
        return $this->hasMany(Team::class, 'leader_id');
    }

    public function teamMembers()
    {
        return $this->hasMany(TeamMember::class);
    }

    public function joinedTeams()
    {
        return $this->belongsToMany(Team::class, 'team_members')
                    ->withPivot('role', 'joined_at')
                    ->withTimestamps();
    }

    public function notifications()
    {
        return $this->hasMany(Notification::class);
    }

    public function bookmarkedCompetitions()
    {
        return $this->belongsToMany(Competition::class, 'user_bookmarks')->withTimestamps();
    }

    public function messages()
    {
        return $this->hasMany(TeamMessage::class);
    }
}
