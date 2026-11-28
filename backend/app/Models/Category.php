<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/**
 * Competition category (also used by teams).
 *
 * Competitions and teams store the category name as text, so renaming a
 * category updates those rows too.
 */
class Category extends Model
{
    /** Form value for the "Lain-lain" option that reveals a free-text field. */
    public const OTHER = '__lainnya__';

    protected $fillable = ['name', 'description', 'sort_order'];

    /**
     * Find a category by name (case-insensitive) or add it at the end of the list.
     */
    public static function findOrCreateByName(string $name): self
    {
        $name = preg_replace('/\s+/', ' ', trim($name));

        return static::whereRaw('LOWER(name) = ?', [mb_strtolower($name)])->first()
            ?? static::create(['name' => $name, 'sort_order' => (static::max('sort_order') ?? 0) + 10]);
    }

    protected function casts(): array
    {
        return ['sort_order' => 'integer'];
    }

    public function scopeOrdered(Builder $query): Builder
    {
        return $query->orderBy('sort_order')->orderBy('name');
    }

    public function competitionsCount(): int
    {
        return Competition::where('category', $this->name)->count();
    }

    public function teamsCount(): int
    {
        return Team::where('category', $this->name)->count();
    }

    public function isInUse(): bool
    {
        return $this->competitionsCount() > 0 || $this->teamsCount() > 0;
    }

    /**
     * Rename the category and every competition/team that uses it.
     */
    public function renameTo(string $newName, array $attributes = []): void
    {
        DB::transaction(function () use ($newName, $attributes) {
            $oldName = $this->name;

            $this->update(['name' => $newName] + $attributes);

            if ($oldName !== $newName) {
                Competition::where('category', $oldName)->update(['category' => $newName]);
                Team::where('category', $oldName)->update(['category' => $newName]);
            }
        });
    }

    /** Category names in display order. */
    public static function names(): array
    {
        return static::ordered()->pluck('name')->all();
    }
}
