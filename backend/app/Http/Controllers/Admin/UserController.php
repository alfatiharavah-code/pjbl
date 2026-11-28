<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

/**
 * Registered student accounts (role user).
 */
class UserController extends Controller
{
    public function index(Request $request)
    {
        $users = User::where('role', 'user')
            ->with('skills')
            ->withCount(['joinedTeams', 'portfolios'])
            ->when($request->filled('q'), function ($query) use ($request) {
                $like = '%' . $request->q . '%';
                $query->where(fn ($q) => $q->where('name', 'like', $like)
                    ->orWhere('npm', 'like', $like)
                    ->orWhere('email', 'like', $like));
            })
            ->when($request->filled('angkatan'), fn ($q) => $q->where('angkatan', $request->angkatan))
            ->when($request->filled('verified'), fn ($q) => $q->where('is_verified', $request->verified === '1'))
            ->latest()
            ->paginate(12)
            ->withQueryString();

        $angkatanList = User::where('role', 'user')->whereNotNull('angkatan')
            ->select('angkatan')->distinct()->orderByDesc('angkatan')->pluck('angkatan');

        return view('admin.users.index', compact('users', 'angkatanList'));
    }

    public function show(User $user)
    {
        abort_if($user->isAdmin(), 404);

        $user->load(['skills', 'portfolios', 'certificates', 'joinedTeams.competition', 'studentMaster']);

        return view('admin.users.show', compact('user'));
    }

    public function toggleVerification(User $user)
    {
        abort_if($user->isAdmin(), 404);

        $user->update(['is_verified' => !$user->is_verified]);

        return back()->with('success', $user->is_verified
            ? "Akun {$user->name} ditandai terverifikasi."
            : "Verifikasi akun {$user->name} dicabut.");
    }

    public function resetPassword(Request $request, User $user)
    {
        abort_if($user->isAdmin(), 404);

        $data = $request->validate([
            'password' => 'required|string|min:6|confirmed',
        ], [], ['password' => 'kata sandi baru']);

        $user->update(['password' => Hash::make($data['password'])]);
        $user->tokens()->delete();

        return back()->with('success', "Kata sandi {$user->name} berhasil direset. Sesi aplikasi lamanya telah dikeluarkan.");
    }

    public function destroy(User $user)
    {
        abort_if($user->isAdmin(), 404);

        $name = $user->name;
        $user->tokens()->delete();
        $user->delete();

        return redirect()->route('admin.users.index')
            ->with('success', "Akun {$name} dihapus. NPM-nya dapat didaftarkan ulang.");
    }
}
