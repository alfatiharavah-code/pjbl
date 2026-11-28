<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Notification extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'title',
        'body',
        'type',
        'is_read',
        'data',
    ];

    protected function casts(): array
    {
        return [
            'is_read' => 'boolean',
            'data' => 'array',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Send the same notification to every registered student (role user).
     * Returns the number of recipients.
     */
    public static function sendToAllStudents(string $title, string $body, string $type, array $data = []): int
    {
        $now = now();
        $count = 0;

        User::where('role', 'user')->select('id')->chunkById(500, function ($users) use ($title, $body, $type, $data, $now, &$count) {
            $rows = $users->map(fn ($u) => [
                'user_id' => $u->id,
                'title' => $title,
                'body' => $body,
                'type' => $type,
                'is_read' => false,
                'data' => $data ? json_encode($data) : null,
                'created_at' => $now,
                'updated_at' => $now,
            ])->all();

            static::insert($rows);
            $count += count($rows);
        });

        return $count;
    }
}
