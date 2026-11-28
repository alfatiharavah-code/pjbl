<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Team extends Model
{
    use HasFactory;

    protected $fillable = [
        'leader_id',
        'competition_id',
        'competition_name',
        'category',
        'name',
        'description',
        'target_goal',
        'project_concept',
        'max_members',
        'roles_needed',
        'skills_needed',
        'registration_deadline',
        'status',
        'logo_url',
    ];

    protected function casts(): array
    {
        return [
            'roles_needed' => 'array',
            'skills_needed' => 'array',
            'registration_deadline' => 'date',
        ];
    }

    public function leader()
    {
        return $this->belongsTo(User::class, 'leader_id');
    }

    public function competition()
    {
        return $this->belongsTo(Competition::class);
    }

    public function members()
    {
        return $this->hasMany(TeamMember::class);
    }

    public function users()
    {
        return $this->belongsToMany(User::class, 'team_members')
                    ->withPivot('role', 'joined_at')
                    ->withTimestamps();
    }

    public function requests()
    {
        return $this->hasMany(TeamRequest::class);
    }

    public function invitations()
    {
        return $this->hasMany(TeamInvitation::class);
    }

    public function messages()
    {
        return $this->hasMany(TeamMessage::class)->with('user');
    }

    /**
     * Recalculate the recruitment status after the member count changes.
     * Manually closed / finished teams keep their status.
     */
    public function refreshRecruitmentStatus(): void
    {
        if (in_array($this->status, ['Tidak menerima anggota lagi', 'Lomba selesai'], true)) {
            return;
        }

        $count = $this->members()->count();

        $status = match (true) {
            $count >= $this->max_members => 'Tim lengkap',
            $count === $this->max_members - 1 => 'Anggota hampir lengkap',
            default => 'Mencari anggota',
        };

        if ($status !== $this->status) {
            $this->update(['status' => $status]);
        }
    }

    public function isAcceptingMembers(): bool
    {
        return !in_array($this->status, ['Tim lengkap', 'Tidak menerima anggota lagi', 'Lomba selesai'], true)
            && $this->members()->count() < $this->max_members;
    }
}
