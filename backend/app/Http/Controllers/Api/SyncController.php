<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Competition;
use App\Models\Notification;
use App\Models\Team;
use App\Models\TeamInvitation;
use App\Models\TeamMember;
use App\Models\TeamRequest;
use App\Models\User;
use Illuminate\Http\Request;

/**
 * Lightweight change detection for the mobile app.
 *
 * Returns one short fingerprint per data set. The app polls this endpoint and
 * only refetches the lists whose fingerprint changed, instead of reloading
 * everything on a timer. Each fingerprint combines the row count (catches
 * deletes) with the latest timestamp (catches inserts and updates).
 */
class SyncController extends Controller
{
    public function __invoke(Request $request)
    {
        $user = $request->user();

        $teamIds = TeamMember::where('user_id', $user->id)->pluck('team_id')
            ->merge(Team::where('leader_id', $user->id)->pluck('id'))
            ->unique();

        return response()->json([
            'success' => true,
            'data' => [
                'competitions' => $this->fingerprint(Competition::query()),
                'categories' => $this->fingerprint(Category::query()),
                'teams' => $this->fingerprint(Team::query()) . '|' . $this->fingerprint(TeamMember::query(), 'created_at'),
                'my_teams' => $teamIds->sort()->implode(',') . '|' . $this->fingerprint(Team::whereIn('id', $teamIds)),
                'team_requests' => $this->fingerprint(
                    TeamRequest::whereHas('team', fn ($q) => $q->where('leader_id', $user->id))
                ),
                'invitations' => $this->fingerprint(TeamInvitation::where('user_id', $user->id)),
                'notifications' => $this->fingerprint(Notification::where('user_id', $user->id))
                    . '|' . Notification::where('user_id', $user->id)->where('is_read', false)->count(),
                'students' => $this->fingerprint(User::where('role', 'user')),
                'me' => md5(implode('|', [
                    $user->updated_at,
                    $user->skills()->max('updated_at'), $user->skills()->count(),
                    $user->portfolios()->max('updated_at'), $user->portfolios()->count(),
                    $user->certificates()->max('updated_at'), $user->certificates()->count(),
                    $user->bookmarkedCompetitions()->count(),
                ])),
            ],
        ]);
    }

    private function fingerprint($query, string $column = 'updated_at'): string
    {
        $row = $query->toBase()
            ->selectRaw("count(*) as total, max({$column}) as latest")
            ->first();

        return $row->total . '@' . ($row->latest ?? '-');
    }
}
