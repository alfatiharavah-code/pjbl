<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Team;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class TeamController extends Controller
{
    public const STATUSES = [
        'Mencari anggota',
        'Anggota hampir lengkap',
        'Tim lengkap',
        'Tidak menerima anggota lagi',
        'Lomba selesai',
    ];

    public function index(Request $request)
    {
        $teams = Team::with(['competition', 'leader'])
            ->withCount(['members', 'requests as pending_requests_count' => fn ($q) => $q->where('status', 'pending')])
            ->when($request->filled('q'), function ($query) use ($request) {
                $like = '%' . $request->q . '%';
                $query->where(fn ($q) => $q->where('name', 'like', $like)->orWhere('competition_name', 'like', $like));
            })
            ->when($request->filled('status'), fn ($q) => $q->where('status', $request->status))
            ->latest()
            ->paginate(9)
            ->withQueryString();

        return view('admin.teams.index', ['teams' => $teams, 'statuses' => self::STATUSES]);
    }

    public function show(Team $team)
    {
        $team->load(['competition', 'leader', 'members.user.skills', 'requests.user', 'invitations.user']);

        return view('admin.teams.show', ['team' => $team, 'statuses' => self::STATUSES]);
    }

    public function updateStatus(Request $request, Team $team)
    {
        $data = $request->validate(['status' => ['required', Rule::in(self::STATUSES)]]);
        $team->update($data);

        return back()->with('success', "Status tim {$team->name} diubah menjadi \"{$team->status}\".");
    }

    public function destroy(Team $team)
    {
        $name = $team->name;
        $team->delete();

        return redirect()->route('admin.teams.index')->with('success', "Tim {$name} berhasil dihapus.");
    }
}
