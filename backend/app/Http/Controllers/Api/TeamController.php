<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use App\Models\Team;
use App\Models\TeamMember;
use Illuminate\Http\Request;

class TeamController extends Controller
{
    public function index(Request $request)
    {
        $query = Team::with(['leader', 'competition', 'members.user']);

        if ($request->filled('competition_id')) {
            $query->where('competition_id', $request->competition_id);
        }

        if ($request->filled('status') && $request->status !== 'Semua') {
            $query->where('status', $request->status);
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('name', 'like', "%{$s}%")
                  ->orWhere('description', 'like', "%{$s}%")
                  ->orWhere('competition_name', 'like', "%{$s}%");
            });
        }

        if ($request->filled('skill')) {
            $query->whereJsonContains('skills_needed', $request->skill);
        }

        if ($request->filled('role')) {
            $query->whereJsonContains('roles_needed', $request->role);
        }

        $teams = $query->latest()->get();

        return response()->json([
            'success' => true,
            'data' => $teams,
        ]);
    }

    public function show($id)
    {
        $team = Team::with(['leader', 'competition', 'members.user.skills'])->find($id);

        if (!$team) {
            return response()->json([
                'success' => false,
                'message' => 'Tim tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $team,
        ]);
    }

    public function myTeams(Request $request)
    {
        $userId = $request->user()->id;

        $teams = Team::where('leader_id', $userId)
            ->orWhereHas('members', function ($q) use ($userId) {
                $q->where('user_id', $userId);
            })
            ->with(['leader', 'competition', 'members.user'])
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $teams,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'competition_id' => 'nullable|exists:competitions,id',
            'competition_name' => 'nullable|string',
            'category' => 'nullable|string|max:100',
            'description' => 'nullable|string',
            'target_goal' => 'nullable|string',
            'project_concept' => 'nullable|string',
            'max_members' => 'nullable|integer|min:2|max:10',
            'roles_needed' => 'nullable|array',
            'skills_needed' => 'nullable|array',
            'registration_deadline' => 'nullable|date',
            'status' => 'nullable|string',
            'logo_url' => 'nullable|string',
        ]);

        $user = $request->user();
        $validated['leader_id'] = $user->id;

        $team = Team::create($validated);

        // Add creator as leader member
        TeamMember::create([
            'team_id' => $team->id,
            'user_id' => $user->id,
            'role' => 'Ketua Tim',
            'joined_at' => now(),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Tim berhasil dibuat.',
            'data' => $team->load(['leader', 'members.user', 'competition']),
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $team = Team::find($id);
        if (!$team) {
            return response()->json([
                'success' => false,
                'message' => 'Tim tidak ditemukan.',
            ], 404);
        }

        if ($team->leader_id !== $request->user()->id && !$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Hanya ketua tim yang dapat mengubah data tim.',
            ], 403);
        }

        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'competition_id' => 'nullable|exists:competitions,id',
            'competition_name' => 'nullable|string',
            'category' => 'nullable|string|max:100',
            'description' => 'nullable|string',
            'target_goal' => 'nullable|string',
            'project_concept' => 'nullable|string',
            'max_members' => 'nullable|integer|min:2|max:10',
            'roles_needed' => 'nullable|array',
            'skills_needed' => 'nullable|array',
            'registration_deadline' => 'nullable|date',
            'status' => 'nullable|string',
            'logo_url' => 'nullable|string',
        ]);

        $team->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Data tim berhasil diperbarui.',
            'data' => $team->load(['leader', 'members.user', 'competition']),
        ]);
    }

    public function destroy(Request $request, $id)
    {
        $team = Team::find($id);
        if (!$team) {
            return response()->json([
                'success' => false,
                'message' => 'Tim tidak ditemukan.',
            ], 404);
        }

        if ($team->leader_id !== $request->user()->id && !$request->user()->isAdmin()) {
            return response()->json([
                'success' => false,
                'message' => 'Hanya ketua tim atau admin yang dapat menghapus tim.',
            ], 403);
        }

        $team->delete();

        return response()->json([
            'success' => true,
            'message' => 'Tim berhasil dihapus.',
        ]);
    }

    public function leave(Request $request, $id)
    {
        $team = Team::find($id);
        if (!$team) {
            return response()->json([
                'success' => false,
                'message' => 'Tim tidak ditemukan.',
            ], 404);
        }

        $userId = $request->user()->id;
        if ($team->leader_id === $userId) {
            return response()->json([
                'success' => false,
                'message' => 'Ketua tim tidak dapat meninggalkan tim. Anda harus menghapus tim atau memindahkan kepemimpinan.',
            ], 400);
        }

        TeamMember::where('team_id', $team->id)->where('user_id', $userId)->delete();
        $team->refreshRecruitmentStatus();

        return response()->json([
            'success' => true,
            'message' => 'Anda telah berhasil keluar dari tim.',
        ]);
    }

    /**
     * Leader removes a member from the team.
     */
    public function removeMember(Request $request, $id, $userId)
    {
        $team = Team::find($id);
        if (!$team) {
            return response()->json(['success' => false, 'message' => 'Tim tidak ditemukan.'], 404);
        }

        if ($team->leader_id !== $request->user()->id && !$request->user()->isAdmin()) {
            return response()->json(['success' => false, 'message' => 'Hanya ketua tim yang dapat mengeluarkan anggota.'], 403);
        }

        if ((int) $userId === $team->leader_id) {
            return response()->json(['success' => false, 'message' => 'Ketua tim tidak dapat dikeluarkan.'], 400);
        }

        $deleted = TeamMember::where('team_id', $team->id)->where('user_id', $userId)->delete();
        if (!$deleted) {
            return response()->json(['success' => false, 'message' => 'Mahasiswa tersebut bukan anggota tim.'], 404);
        }

        $team->refreshRecruitmentStatus();

        Notification::create([
            'user_id' => $userId,
            'title' => 'Status Keanggotaan Tim',
            'body' => "Anda telah dikeluarkan dari tim {$team->name}.",
            'type' => 'team_updated',
            'data' => ['team_id' => $team->id],
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Anggota berhasil dikeluarkan dari tim.',
            'data' => $team->fresh()->load(['leader', 'competition', 'members.user.skills']),
        ]);
    }
}
