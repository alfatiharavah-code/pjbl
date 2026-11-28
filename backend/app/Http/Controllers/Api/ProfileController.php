<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\UserCertificate;
use App\Models\UserPortfolio;
use App\Models\UserSkill;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'bio' => 'nullable|string',
            'phone' => 'nullable|string',
            'github_url' => 'nullable|string',
            'linkedin_url' => 'nullable|string',
            'avatar_url' => 'nullable|string',
            'status_looking_team' => 'nullable|boolean',
        ]);

        $user->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Profil berhasil diperbarui.',
            'data' => $user->load(['skills', 'portfolios', 'certificates', 'bookmarkedCompetitions']),
        ]);
    }

    public function addSkill(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:100',
            'level' => 'required|in:Beginner,Intermediate,Advanced',
        ]);

        $user = $request->user();

        $skill = UserSkill::updateOrCreate(
            ['user_id' => $user->id, 'name' => $validated['name']],
            ['level' => $validated['level']]
        );

        return response()->json([
            'success' => true,
            'message' => 'Skill berhasil disimpan.',
            'data' => $skill,
        ], 201);
    }

    /**
     * Replace the whole skill list of the current user.
     */
    public function syncSkills(Request $request)
    {
        $validated = $request->validate([
            'skills' => 'present|array',
            'skills.*.name' => 'required|string|max:100',
            'skills.*.level' => 'required|in:Beginner,Intermediate,Advanced',
        ]);

        $user = $request->user();
        $user->skills()->delete();

        foreach (collect($validated['skills'])->unique('name') as $skill) {
            $user->skills()->create($skill);
        }

        return response()->json([
            'success' => true,
            'message' => 'Daftar skill berhasil diperbarui.',
            'data' => $user->skills()->get(),
        ]);
    }

    public function deleteSkill(Request $request, $id)
    {
        $user = $request->user();
        UserSkill::where('user_id', $user->id)->where('id', $id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Skill berhasil dihapus.',
        ]);
    }

    public function addPortfolio(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'tech_stack' => 'nullable|array',
            'project_url' => 'nullable|string',
            'github_url' => 'nullable|string',
        ]);

        $portfolio = UserPortfolio::create(array_merge($validated, [
            'user_id' => $request->user()->id,
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Proyek portofolio berhasil ditambahkan.',
            'data' => $portfolio,
        ], 201);
    }

    public function updatePortfolio(Request $request, $id)
    {
        $portfolio = UserPortfolio::where('user_id', $request->user()->id)->find($id);
        if (!$portfolio) {
            return response()->json(['success' => false, 'message' => 'Portofolio tidak ditemukan.'], 404);
        }

        $validated = $request->validate([
            'title' => 'sometimes|required|string|max:255',
            'description' => 'nullable|string',
            'tech_stack' => 'nullable|array',
            'project_url' => 'nullable|string',
            'github_url' => 'nullable|string',
        ]);

        $portfolio->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Portofolio berhasil diperbarui.',
            'data' => $portfolio,
        ]);
    }

    public function deletePortfolio(Request $request, $id)
    {
        UserPortfolio::where('user_id', $request->user()->id)->where('id', $id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Portofolio berhasil dihapus.',
        ]);
    }

    public function addCertificate(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'issuer' => 'required|string|max:255',
            'issue_date' => 'nullable|date',
            'credential_url' => 'nullable|string',
        ]);

        $cert = UserCertificate::create(array_merge($validated, [
            'user_id' => $request->user()->id,
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Sertifikat berhasil ditambahkan.',
            'data' => $cert,
        ], 201);
    }

    public function updateCertificate(Request $request, $id)
    {
        $cert = UserCertificate::where('user_id', $request->user()->id)->find($id);
        if (!$cert) {
            return response()->json(['success' => false, 'message' => 'Sertifikat tidak ditemukan.'], 404);
        }

        $validated = $request->validate([
            'title' => 'sometimes|required|string|max:255',
            'issuer' => 'sometimes|required|string|max:255',
            'issue_date' => 'nullable|date',
            'credential_url' => 'nullable|string',
        ]);

        $cert->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Sertifikat berhasil diperbarui.',
            'data' => $cert,
        ]);
    }

    public function deleteCertificate(Request $request, $id)
    {
        UserCertificate::where('user_id', $request->user()->id)->where('id', $id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Sertifikat berhasil dihapus.',
        ]);
    }
}
