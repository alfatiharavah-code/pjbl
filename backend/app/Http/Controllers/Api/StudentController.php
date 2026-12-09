<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class StudentController extends Controller
{
    public function index(Request $request)
    {
        $query = User::where('role', 'user')->with(['skills', 'portfolios', 'certificates' => fn ($q) => $q->visibleToOthers()]);

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('name', 'like', "%{$s}%")
                  ->orWhere('npm', 'like', "%{$s}%")
                  ->orWhere('bio', 'like', "%{$s}%")
                  ->orWhere('kelas', 'like', "%{$s}%");
            });
        }

        if ($request->filled('angkatan') && $request->angkatan !== 'Semua') {
            $query->where('angkatan', $request->angkatan);
        }

        if ($request->filled('skill')) {
            $skillName = $request->skill;
            $query->whereHas('skills', function ($q) use ($skillName) {
                $q->where('name', 'like', "%{$skillName}%");
            });
        }

        if ($request->filled('status_looking_team')) {
            $query->where('status_looking_team', filter_var($request->status_looking_team, FILTER_VALIDATE_BOOLEAN));
        }

        $students = $query->latest()->get();

        return response()->json([
            'success' => true,
            'data' => $students,
        ]);
    }

    public function show($id)
    {
        $student = User::with(['skills', 'portfolios', 'certificates' => fn ($q) => $q->visibleToOthers(), 'ledTeams', 'joinedTeams'])
            ->find($id);

        if (!$student) {
            return response()->json([
                'success' => false,
                'message' => 'Mahasiswa tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $student,
        ]);
    }
}
