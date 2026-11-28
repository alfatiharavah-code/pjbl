<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use App\Models\Competition;
use App\Models\Notification;
use App\Models\Student;
use App\Models\Team;
use App\Models\User;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    /**
     * Admin Dashboard Overview statistics.
     */
    public function dashboard(Request $request)
    {
        $totalUsers = User::where('role', 'user')->count();
        $totalStudents = Student::count();
        $totalCompetitions = Competition::count();
        $totalTeams = Team::count();

        return response()->json([
            'success' => true,
            'data' => [
                'total_users' => $totalUsers,
                'total_students' => $totalStudents,
                'total_competitions' => $totalCompetitions,
                'total_teams' => $totalTeams,
            ],
        ]);
    }

    /**
     * Get master students.
     */
    public function students(Request $request)
    {
        $query = Student::query();

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('nama', 'like', "%{$s}%")
                  ->orWhere('npm', 'like', "%{$s}%")
                  ->orWhere('kelas', 'like', "%{$s}%");
            });
        }

        if ($request->filled('angkatan') && $request->angkatan !== 'Semua') {
            $query->where('angkatan', $request->angkatan);
        }

        return response()->json([
            'success' => true,
            'data' => $query->orderBy('npm', 'asc')->get(),
        ]);
    }

    /**
     * Store a single student in master TRPL.
     */
    public function storeStudent(Request $request)
    {
        $validated = $request->validate([
            'npm' => 'required|string|unique:students,npm',
            'nama' => 'required|string|max:255',
            'angkatan' => 'required|string|max:10',
            'kelas' => 'required|string|max:50',
            'status' => 'nullable|in:active,inactive,graduated',
        ]);

        $student = Student::create($validated);

        return response()->json([
            'success' => true,
            'message' => 'Data mahasiswa berhasil ditambahkan ke master TRPL.',
            'data' => $student,
        ], 201);
    }

    /**
     * Batch import students into master TRPL.
     */
    public function batchImportStudents(Request $request)
    {
        $request->validate([
            'students' => 'required|array',
            'students.*.npm' => 'required|string',
            'students.*.nama' => 'required|string',
            'students.*.angkatan' => 'required|string',
            'students.*.kelas' => 'required|string',
        ]);

        $count = 0;
        foreach ($request->students as $item) {
            Student::updateOrCreate(
                ['npm' => trim($item['npm'])],
                [
                    'nama' => trim($item['nama']),
                    'angkatan' => trim($item['angkatan']),
                    'kelas' => trim($item['kelas']),
                    'status' => $item['status'] ?? 'active',
                ]
            );
            $count++;
        }

        return response()->json([
            'success' => true,
            'message' => "Berhasil mengimpor/memperbarui {$count} data mahasiswa.",
        ]);
    }

    /**
     * Update master student.
     */
    public function updateStudent(Request $request, $id)
    {
        $student = Student::find($id);
        if (!$student) {
            return response()->json(['success' => false, 'message' => 'Mahasiswa tidak ditemukan.'], 404);
        }

        $validated = $request->validate([
            'nama' => 'sometimes|required|string|max:255',
            'angkatan' => 'sometimes|required|string|max:10',
            'kelas' => 'sometimes|required|string|max:50',
            'status' => 'nullable|in:active,inactive,graduated',
        ]);

        $student->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Data mahasiswa berhasil diperbarui.',
            'data' => $student,
        ]);
    }

    /**
     * Delete master student.
     */
    public function deleteStudent($id)
    {
        $student = Student::find($id);
        if (!$student) {
            return response()->json(['success' => false, 'message' => 'Mahasiswa tidak ditemukan.'], 404);
        }

        $student->delete();

        return response()->json([
            'success' => true,
            'message' => 'Data mahasiswa berhasil dihapus dari master TRPL.',
        ]);
    }

    /**
     * Broadcast announcement notification to all registered users.
     */
    public function broadcast(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'body' => 'required|string',
        ]);

        $count = Notification::sendToAllStudents($validated['title'], $validated['body'], 'broadcast');

        Announcement::create([
            'title' => $validated['title'],
            'body' => $validated['body'],
            'recipients_count' => $count,
            'created_by' => $request->user()->id,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pengumuman berhasil disiarkan ke seluruh mahasiswa TRPL.',
        ]);
    }
}
