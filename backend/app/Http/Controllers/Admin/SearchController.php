<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Competition;
use App\Models\Team;
use App\Models\User;
use Illuminate\Http\Request;

class SearchController extends Controller
{
    public function __invoke(Request $request)
    {
        $q = trim((string) $request->query('q', ''));

        $competitions = $teams = $users = collect();

        if ($q !== '') {
            $like = "%{$q}%";

            $competitions = Competition::where('title', 'like', $like)
                ->orWhere('organizer', 'like', $like)
                ->orWhere('category', 'like', $like)
                ->take(10)->get();

            $teams = Team::with('competition')->withCount('members')
                ->where('name', 'like', $like)
                ->orWhere('competition_name', 'like', $like)
                ->orWhere('skills_needed', 'like', $like)
                ->take(10)->get();

            $users = User::where('role', 'user')->with('skills')
                ->where(function ($query) use ($like) {
                    $query->where('name', 'like', $like)
                        ->orWhere('npm', 'like', $like)
                        ->orWhere('email', 'like', $like)
                        ->orWhereHas('skills', fn ($s) => $s->where('name', 'like', $like));
                })
                ->take(10)->get();
        }

        return view('admin.search', compact('q', 'competitions', 'teams', 'users'));
    }
}
