<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use App\Models\Team;
use App\Models\TeamInvitation;
use App\Models\TeamMember;
use App\Models\TeamRequest;
use App\Models\User;
use Illuminate\Http\Request;

class RecruitmentController extends Controller
{
    /**
     * Student requests to join a team.
     */
    public function requestToJoin(Request $request, $teamId)
    {
        $team = Team::find($teamId);
        if (!$team) {
            return response()->json(['success' => false, 'message' => 'Tim tidak ditemukan.'], 404);
        }

        $user = $request->user();

        // Check if already a member
        if ($team->members()->where('user_id', $user->id)->exists()) {
            return response()->json(['success' => false, 'message' => 'Anda sudah bergabung dalam tim ini.'], 400);
        }

        if (!$team->isAcceptingMembers()) {
            return response()->json(['success' => false, 'message' => 'Tim ini sudah tidak menerima anggota baru.'], 400);
        }

        // Check if already requested
        $existing = TeamRequest::where('team_id', $team->id)
            ->where('user_id', $user->id)
            ->where('status', 'pending')
            ->first();

        if ($existing) {
            return response()->json(['success' => false, 'message' => 'Anda sudah mengajukan permohonan untuk bergabung ke tim ini.'], 400);
        }

        $validated = $request->validate([
            'role_applied' => 'required|string',
            'message' => 'nullable|string',
        ]);

        $teamRequest = TeamRequest::create([
            'team_id' => $team->id,
            'user_id' => $user->id,
            'role_applied' => $validated['role_applied'],
            'message' => $validated['message'] ?? null,
            'status' => 'pending',
        ]);

        // Send notification to team leader
        Notification::create([
            'user_id' => $team->leader_id,
            'title' => 'Pengajuan Bergabung Baru',
            'body' => "{$user->name} mengajukan diri untuk bergabung ke tim {$team->name} sebagai {$validated['role_applied']}.",
            'type' => 'team_request',
            'data' => [
                'team_id' => $team->id,
                'request_id' => $teamRequest->id,
            ],
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pengajuan berhasil dikirim ke ketua tim.',
            'data' => $teamRequest->load('user'),
        ], 201);
    }

    /**
     * Get join requests for a team (for leader).
     */
    public function getTeamRequests(Request $request, $teamId)
    {
        $team = Team::find($teamId);
        if (!$team) {
            return response()->json(['success' => false, 'message' => 'Tim tidak ditemukan.'], 404);
        }

        if ($team->leader_id !== $request->user()->id && !$request->user()->isAdmin()) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak.'], 403);
        }

        $requests = TeamRequest::where('team_id', $team->id)
            ->with(['user.skills', 'team'])
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $requests,
        ]);
    }

    /**
     * All join requests addressed to teams led by the current user.
     */
    public function myTeamRequests(Request $request)
    {
        $requests = TeamRequest::whereHas('team', fn ($q) => $q->where('leader_id', $request->user()->id))
            ->with(['user.skills', 'team'])
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $requests,
        ]);
    }

    /**
     * Leader responds to a join request (accept or reject).
     */
    public function respondToRequest(Request $request, $requestId)
    {
        $teamRequest = TeamRequest::with('team')->find($requestId);
        if (!$teamRequest) {
            return response()->json(['success' => false, 'message' => 'Permintaan tidak ditemukan.'], 404);
        }

        $team = $teamRequest->team;
        if ($team->leader_id !== $request->user()->id && !$request->user()->isAdmin()) {
            return response()->json(['success' => false, 'message' => 'Hanya ketua tim yang dapat merespons pengajuan.'], 403);
        }

        $request->validate([
            'action' => 'required|in:accept,reject',
        ]);

        if ($teamRequest->status !== 'pending') {
            return response()->json(['success' => false, 'message' => 'Pengajuan ini sudah diproses sebelumnya.'], 400);
        }

        if ($request->action === 'accept') {
            // Check quota
            if ($team->members()->count() >= $team->max_members) {
                return response()->json(['success' => false, 'message' => 'Kuota anggota tim sudah penuh.'], 400);
            }

            $teamRequest->update(['status' => 'accepted']);

            TeamMember::firstOrCreate([
                'team_id' => $team->id,
                'user_id' => $teamRequest->user_id,
            ], [
                'role' => $teamRequest->role_applied,
                'joined_at' => now(),
            ]);

            $team->refreshRecruitmentStatus();

            Notification::create([
                'user_id' => $teamRequest->user_id,
                'title' => 'Pengajuan Diterima! 🎉',
                'body' => "Selamat! Anda resmi diterima bergabung di tim {$team->name} sebagai {$teamRequest->role_applied}.",
                'type' => 'request_accepted',
                'data' => ['team_id' => $team->id],
            ]);

            $msg = 'Pengajuan diterima. Anggota berhasil ditambahkan ke tim.';
        } else {
            $teamRequest->update(['status' => 'rejected']);

            Notification::create([
                'user_id' => $teamRequest->user_id,
                'title' => 'Pengajuan Ditolak',
                'body' => "Mohon maaf, pengajuan Anda untuk bergabung ke tim {$team->name} belum dapat diterima saat ini.",
                'type' => 'request_rejected',
                'data' => ['team_id' => $team->id],
            ]);

            $msg = 'Pengajuan ditolak.';
        }

        return response()->json([
            'success' => true,
            'message' => $msg,
            'data' => $teamRequest,
        ]);
    }

    /**
     * Team leader invites a student to join team.
     */
    public function inviteStudent(Request $request, $teamId)
    {
        $team = Team::find($teamId);
        if (!$team) {
            return response()->json(['success' => false, 'message' => 'Tim tidak ditemukan.'], 404);
        }

        if ($team->leader_id !== $request->user()->id && !$request->user()->isAdmin()) {
            return response()->json(['success' => false, 'message' => 'Hanya ketua tim yang dapat mengundang anggota.'], 403);
        }

        $validated = $request->validate([
            'user_id' => 'required|exists:users,id',
            'role_offered' => 'required|string',
            'message' => 'nullable|string',
        ]);

        $invitee = User::find($validated['user_id']);

        // Check if already in team
        if ($team->members()->where('user_id', $invitee->id)->exists()) {
            return response()->json(['success' => false, 'message' => 'Mahasiswa ini sudah menjadi anggota tim.'], 400);
        }

        // Check if already invited
        $existing = TeamInvitation::where('team_id', $team->id)
            ->where('user_id', $invitee->id)
            ->where('status', 'pending')
            ->first();

        if ($existing) {
            return response()->json(['success' => false, 'message' => 'Undangan sudah dikirimkan sebelumnya dan menunggu konfirmasi.'], 400);
        }

        $invitation = TeamInvitation::create([
            'team_id' => $team->id,
            'user_id' => $invitee->id,
            'invited_by' => $request->user()->id,
            'role_offered' => $validated['role_offered'],
            'message' => $validated['message'] ?? null,
            'status' => 'pending',
        ]);

        Notification::create([
            'user_id' => $invitee->id,
            'title' => 'Undangan Bergabung Tim 📩',
            'body' => "{$team->name} mengundang Anda untuk bergabung sebagai {$validated['role_offered']}.",
            'type' => 'team_invitation',
            'data' => [
                'team_id' => $team->id,
                'invitation_id' => $invitation->id,
            ],
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Undangan berhasil dikirim ke ' . $invitee->name,
            'data' => $invitation->load('user'),
        ], 201);
    }

    /**
     * Get invitations sent to current user.
     */
    public function getMyInvitations(Request $request)
    {
        $invitations = TeamInvitation::where('user_id', $request->user()->id)
            ->with(['team.leader', 'team.competition', 'inviter'])
            ->latest()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $invitations,
        ]);
    }

    /**
     * Student responds to an invitation (accept or reject).
     */
    public function respondToInvitation(Request $request, $invitationId)
    {
        $invitation = TeamInvitation::with('team')->find($invitationId);
        if (!$invitation) {
            return response()->json(['success' => false, 'message' => 'Undangan tidak ditemukan.'], 404);
        }

        if ($invitation->user_id !== $request->user()->id) {
            return response()->json(['success' => false, 'message' => 'Akses ditolak.'], 403);
        }

        $request->validate([
            'action' => 'required|in:accept,reject',
        ]);

        $team = $invitation->team;

        if ($invitation->status !== 'pending') {
            return response()->json(['success' => false, 'message' => 'Undangan ini sudah diproses sebelumnya.'], 400);
        }

        if ($request->action === 'accept') {
            if ($team->members()->count() >= $team->max_members) {
                return response()->json(['success' => false, 'message' => 'Mohon maaf, kuota tim tersebut sudah penuh.'], 400);
            }

            $invitation->update(['status' => 'accepted']);

            TeamMember::firstOrCreate([
                'team_id' => $team->id,
                'user_id' => $request->user()->id,
            ], [
                'role' => $invitation->role_offered,
                'joined_at' => now(),
            ]);

            $team->refreshRecruitmentStatus();

            Notification::create([
                'user_id' => $team->leader_id,
                'title' => 'Undangan Diterima! 🤝',
                'body' => "{$request->user()->name} telah menerima undangan untuk bergabung ke tim {$team->name}.",
                'type' => 'invitation_accepted',
                'data' => ['team_id' => $team->id],
            ]);

            $msg = 'Anda telah resmi bergabung ke tim ' . $team->name;
        } else {
            $invitation->update(['status' => 'rejected']);

            Notification::create([
                'user_id' => $team->leader_id,
                'title' => 'Undangan Ditolak',
                'body' => "{$request->user()->name} menolak undangan bergabung ke tim {$team->name}.",
                'type' => 'invitation_rejected',
                'data' => ['team_id' => $team->id],
            ]);

            $msg = 'Undangan ditolak.';
        }

        return response()->json([
            'success' => true,
            'message' => $msg,
            'data' => $invitation,
        ]);
    }
}
