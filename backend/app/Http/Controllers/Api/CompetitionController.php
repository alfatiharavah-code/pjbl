<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Competition;
use Illuminate\Http\Request;

class CompetitionController extends Controller
{
    public function index(Request $request)
    {
        $query = Competition::query();

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('title', 'like', "%{$s}%")
                  ->orWhere('organizer', 'like', "%{$s}%")
                  ->orWhere('description', 'like', "%{$s}%");
            });
        }

        if ($request->filled('category') && $request->category !== 'Semua') {
            $query->where('category', $request->category);
        }

        if ($request->filled('level') && $request->level !== 'Semua') {
            $query->where('level', $request->level);
        }

        if ($request->filled('status') && $request->status !== 'Semua') {
            $query->where('status', $request->status);
        }

        $competitions = $query->withCount('teams')->latest()->get();

        return response()->json([
            'success' => true,
            'data' => $competitions,
        ]);
    }

    public function show($id)
    {
        $competition = Competition::with(['teams.leader', 'teams.members.user'])->find($id);

        if (!$competition) {
            return response()->json([
                'success' => false,
                'message' => 'Kompetisi tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $competition,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'organizer' => 'required|string|max:255',
            'description' => 'required|string',
            'category' => 'required|string',
            'level' => 'required|in:Kampus,Regional,Nasional,Internasional',
            'start_date' => 'nullable|date',
            'deadline' => 'required|date',
            'event_date' => 'nullable|date',
            'prize' => 'nullable|string',
            'requirements' => 'nullable|string',
            'registration_url' => 'nullable|string',
            'poster_url' => 'nullable|string',
            'status' => 'nullable|string',
        ]);

        $validated['created_by'] = $request->user()->id;
        $competition = Competition::create($validated);
        $competition->notifyStudents();

        return response()->json([
            'success' => true,
            'message' => 'Kompetisi berhasil ditambahkan.',
            'data' => $competition,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $competition = Competition::find($id);
        if (!$competition) {
            return response()->json([
                'success' => false,
                'message' => 'Kompetisi tidak ditemukan.',
            ], 404);
        }

        $validated = $request->validate([
            'title' => 'sometimes|required|string|max:255',
            'organizer' => 'sometimes|required|string|max:255',
            'description' => 'sometimes|required|string',
            'category' => 'sometimes|required|string',
            'level' => 'sometimes|required|in:Kampus,Regional,Nasional,Internasional',
            'start_date' => 'nullable|date',
            'deadline' => 'sometimes|required|date',
            'event_date' => 'nullable|date',
            'prize' => 'nullable|string',
            'requirements' => 'nullable|string',
            'registration_url' => 'nullable|string',
            'poster_url' => 'nullable|string',
            'status' => 'nullable|string',
        ]);

        $competition->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Kompetisi berhasil diperbarui.',
            'data' => $competition,
        ]);
    }

    public function destroy($id)
    {
        $competition = Competition::find($id);
        if (!$competition) {
            return response()->json([
                'success' => false,
                'message' => 'Kompetisi tidak ditemukan.',
            ], 404);
        }

        $competition->delete();

        return response()->json([
            'success' => true,
            'message' => 'Kompetisi berhasil dihapus.',
        ]);
    }

    public function toggleBookmark(Request $request, $id)
    {
        $user = $request->user();
        $competition = Competition::find($id);
        if (!$competition) {
            return response()->json([
                'success' => false,
                'message' => 'Kompetisi tidak ditemukan.',
            ], 404);
        }

        $isBookmarked = $user->bookmarkedCompetitions()->where('competition_id', $id)->exists();

        if ($isBookmarked) {
            $user->bookmarkedCompetitions()->detach($id);
            $bookmarked = false;
            $msg = 'Bookmark kompetisi dihapus.';
        } else {
            $user->bookmarkedCompetitions()->attach($id);
            $bookmarked = true;
            $msg = 'Kompetisi berhasil dibookmark.';
        }

        return response()->json([
            'success' => true,
            'message' => $msg,
            'is_bookmarked' => $bookmarked,
            'bookmarked_ids' => $user->bookmarkedCompetitions()->pluck('competition_id'),
        ]);
    }

    public function bookmarks(Request $request)
    {
        $user = $request->user();
        $competitions = $user->bookmarkedCompetitions()->withCount('teams')->latest()->get();

        return response()->json([
            'success' => true,
            'data' => $competitions,
        ]);
    }
}
