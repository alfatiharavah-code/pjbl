<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Team;
use App\Models\TeamMessage;
use Illuminate\Http\Request;

class TeamChatController extends Controller
{
    /**
     * Get chat messages for a team.
     */
    public function index(Request $request, $teamId)
    {
        $team = Team::find($teamId);
        if (!$team) {
            return response()->json(['success' => false, 'message' => 'Tim tidak ditemukan.'], 404);
        }

        $userId = $request->user()->id;
        $isMember = $team->members()->where('user_id', $userId)->exists();
        $isAdmin = $request->user()->isAdmin();

        if (!$isMember && !$isAdmin) {
            return response()->json(['success' => false, 'message' => 'Hanya anggota tim yang dapat mengakses ruang obrolan.'], 403);
        }

        $messages = TeamMessage::where('team_id', $team->id)
            ->with('user:id,name,avatar_url')
            ->orderBy('created_at', 'asc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $messages,
        ]);
    }

    /**
     * Send a message to team chat.
     */
    public function store(Request $request, $teamId)
    {
        $team = Team::find($teamId);
        if (!$team) {
            return response()->json(['success' => false, 'message' => 'Tim tidak ditemukan.'], 404);
        }

        $userId = $request->user()->id;
        $isMember = $team->members()->where('user_id', $userId)->exists();
        $isAdmin = $request->user()->isAdmin();

        if (!$isMember && !$isAdmin) {
            return response()->json(['success' => false, 'message' => 'Hanya anggota tim yang dapat mengirim pesan.'], 403);
        }

        $validated = $request->validate([
            'message' => 'required|string',
        ]);

        $message = TeamMessage::create([
            'team_id' => $team->id,
            'user_id' => $userId,
            'message' => $validated['message'],
        ]);

        return response()->json([
            'success' => true,
            'data' => $message->load('user:id,name,avatar_url'),
        ], 201);
    }
}
