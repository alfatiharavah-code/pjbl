<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Competition extends Model
{
    use HasFactory;

    protected $fillable = [
        'title',
        'organizer',
        'description',
        'category',
        'level',
        'start_date',
        'deadline',
        'event_date',
        'prize',
        'requirements',
        'registration_url',
        'poster_url',
        'status',
        'created_by',
    ];

    protected function casts(): array
    {
        return [
            'start_date' => 'date',
            'deadline' => 'date',
            'event_date' => 'date',
        ];
    }

    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function teams()
    {
        return $this->hasMany(Team::class);
    }

    public function bookmarkedBy()
    {
        return $this->belongsToMany(User::class, 'user_bookmarks')->withTimestamps();
    }

    /**
     * Announce this competition to every registered student.
     */
    public function notifyStudents(): int
    {
        return Notification::sendToAllStudents(
            'Lomba Baru: ' . $this->title,
            "Diselenggarakan oleh {$this->organizer}. Deadline pendaftaran: {$this->deadline->format('d/m/Y')}.",
            'new_competition',
            ['competition_id' => $this->id],
        );
    }
}
