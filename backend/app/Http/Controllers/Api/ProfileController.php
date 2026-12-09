<?php

namespace App\Http\Controllers\Api;

use App\Helpers\ImageHelper;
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
            'github_url' => 'nullable|string|max:255',
            'linkedin_url' => 'nullable|string|max:255',
            'avatar_url' => 'nullable|string|max:2048',
            'avatar' => 'nullable|image|mimes:jpeg,png,jpg,gif,webp|max:3072', // 3MB max
            'status_looking_team' => 'nullable|boolean',
        ]);

        // Handle avatar upload
        if ($request->hasFile('avatar')) {
            try {
                ImageHelper::validate($request->file('avatar'), 3072);
                
                // Delete old avatar if exists
                if ($user->avatar_url) {
                    ImageHelper::delete($user->avatar_url);
                }
                
                $validated['avatar_url'] = ImageHelper::uploadAvatar(
                    $request->file('avatar'),
                    400, // square size
                    85   // quality
                );
            } catch (\Exception $e) {
                return response()->json([
                    'success' => false,
                    'message' => 'Upload avatar gagal: ' . $e->getMessage(),
                ], 422);
            }
        }

        // Remove avatar file from validated data if it exists
        unset($validated['avatar']);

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
            'credential_url' => 'nullable|string|max:2048',
            'file' => 'nullable|' . UserCertificate::FILE_RULE,
        ], [
            'file.mimes' => 'File sertifikat harus berupa gambar (JPG, PNG, WebP) atau PDF.',
            'file.max' => 'Ukuran file sertifikat maksimal 5 MB.',
        ]);

        $cert = new UserCertificate(collect($validated)->except('file')->all());
        $cert->user_id = $request->user()->id;

        if ($request->hasFile('file')) {
            try {
                [$cert->file_url, $cert->file_type] = UserCertificate::storeFile($request->file('file'));
            } catch (\Exception $e) {
                return response()->json(['success' => false, 'message' => 'Upload file gagal: ' . $e->getMessage()], 422);
            }
        }

        $cert->save();

        return response()->json([
            'success' => true,
            'message' => 'Sertifikat ditambahkan dan menunggu verifikasi admin.',
            'data' => $cert,
        ], 201);
    }

    /**
     * Also reachable as POST /profile/certificates/{id}, because PHP does not
     * parse multipart bodies (file uploads) on PUT requests.
     */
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
            'credential_url' => 'nullable|string|max:2048',
            'file' => 'nullable|' . UserCertificate::FILE_RULE,
            'remove_file' => 'nullable|boolean',
        ], [
            'file.mimes' => 'File sertifikat harus berupa gambar (JPG, PNG, WebP) atau PDF.',
            'file.max' => 'Ukuran file sertifikat maksimal 5 MB.',
        ]);

        $cert->fill(collect($validated)->except(['file', 'remove_file'])->all());
        $oldFile = $cert->file_url;

        if ($request->hasFile('file')) {
            try {
                [$cert->file_url, $cert->file_type] = UserCertificate::storeFile($request->file('file'));
            } catch (\Exception $e) {
                return response()->json(['success' => false, 'message' => 'Upload file gagal: ' . $e->getMessage()], 422);
            }
        } elseif ($request->boolean('remove_file')) {
            $cert->file_url = null;
            $cert->file_type = null;
        }

        // Edited certificates go back to the admin for review.
        if ($cert->isDirty()) {
            $cert->resetReview();
        }
        $cert->save();

        if ($oldFile && $oldFile !== $cert->file_url) {
            ImageHelper::delete($oldFile);
        }

        return response()->json([
            'success' => true,
            'message' => 'Sertifikat diperbarui dan menunggu verifikasi admin.',
            'data' => $cert,
        ]);
    }

    public function deleteCertificate(Request $request, $id)
    {
        // Delete through the model so the stored file is removed too.
        UserCertificate::where('user_id', $request->user()->id)->where('id', $id)->first()?->delete();

        return response()->json([
            'success' => true,
            'message' => 'Sertifikat berhasil dihapus.',
        ]);
    }
}
