<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Competition;
use App\Models\Student;
use App\Models\Team;
use App\Models\TeamRequest;
use App\Models\User;

class DashboardController extends Controller
{
    public function index()
    {
        $stats = [
            'students' => User::where('role', 'user')->count(),
            'master' => Student::count(),
            'competitions_open' => Competition::whereIn('status', ['Pendaftaran dibuka', 'Pendaftaran segera ditutup'])->count(),
            'teams_recruiting' => Team::whereIn('status', ['Mencari anggota', 'Anggota hampir lengkap'])->count(),
            'pending_requests' => TeamRequest::where('status', 'pending')->count(),
        ];

        // Deadline timeline: the next registration deadlines, nearest first.
        $competitions = Competition::withCount('teams')
            ->whereDate('deadline', '>=', today())
            ->orderBy('deadline')
            ->take(6)
            ->get();

        $teams = Team::with(['competition', 'leader'])
            ->withCount('members')
            ->whereIn('status', ['Mencari anggota', 'Anggota hampir lengkap'])
            ->latest()
            ->take(3)
            ->get();

        $newStudents = User::where('role', 'user')
            ->with('skills')
            ->latest()
            ->take(5)
            ->get();

        $unregistered = Student::whereNotIn('npm', User::whereNotNull('npm')->select('npm'))->count();

        return view('admin.dashboard', compact('stats', 'competitions', 'teams', 'newStudents', 'unregistered'));
    }
}
