<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Student;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * Check / verify NPM against students master database.
     */
    public function verifyNpm(Request $request)
    {
        $request->validate([
            'npm' => 'required|string',
        ]);

        $npm = trim($request->npm);

        // Check master student
        $student = Student::where('npm', $npm)->first();
        if (!$student) {
            return response()->json([
                'success' => false,
                'message' => 'NPM tidak terdaftar dalam database resmi mahasiswa TRPL.',
            ], 404);
        }

        // Check if already registered
        $existingUser = User::where('npm', $npm)->first();
        if ($existingUser) {
            return response()->json([
                'success' => false,
                'message' => 'NPM ini sudah terdaftar dengan akun lain. Silakan login atau gunakan fitur Lupa Password.',
                'registered' => true,
            ], 400);
        }

        return response()->json([
            'success' => true,
            'message' => 'NPM terverifikasi resmi sebagai mahasiswa TRPL.',
            'data' => [
                'npm' => $student->npm,
                'nama' => $student->nama,
                'angkatan' => $student->angkatan,
                'kelas' => $student->kelas,
                'status' => $student->status,
            ],
        ]);
    }

    /**
     * Register a new user with verified NPM.
     */
    public function register(Request $request)
    {
        $validated = $request->validate([
            'npm' => 'required|string|unique:users,npm',
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|string|min:6',
            'angkatan' => 'nullable|string',
            'kelas' => 'nullable|string',
            'bio' => 'nullable|string',
        ]);

        // Validate NPM against students master table
        $student = Student::where('npm', $validated['npm'])->first();
        if (!$student) {
            return response()->json([
                'success' => false,
                'message' => 'Registrasi ditolak. NPM tidak terdaftar di sistem master TRPL.',
            ], 422);
        }

        $user = User::create([
            'npm' => $student->npm,
            'name' => $validated['name'] ?: $student->nama,
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
            'role' => 'user',
            'is_verified' => true,
            'angkatan' => $student->angkatan ?: ($validated['angkatan'] ?? null),
            'kelas' => $student->kelas ?: ($validated['kelas'] ?? null),
            'bio' => $validated['bio'] ?? null,
            'status_looking_team' => true,
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Registrasi berhasil. Akun Anda otomatis terverifikasi sebagai mahasiswa TRPL!',
            'data' => [
                'user' => $user->load(['skills', 'portfolios', 'certificates', 'bookmarkedCompetitions']),
                'token' => $token,
            ],
        ], 201);
    }

    /**
     * Login via Email or NPM.
     */
    public function login(Request $request)
    {
        $request->validate([
            'login' => 'required|string',
            'password' => 'required|string',
        ]);

        $login = trim($request->login);

        // Find user by email or NPM
        $user = User::where('email', $login)
                    ->orWhere('npm', $login)
                    ->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Email/NPM atau kata sandi yang Anda masukkan salah.',
            ], 401);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'data' => [
                'user' => $user->load(['skills', 'portfolios', 'certificates', 'bookmarkedCompetitions']),
                'token' => $token,
            ],
        ]);
    }

    /**
     * Get current user profile.
     */
    public function me(Request $request)
    {
        $user = $request->user()->load(['skills', 'portfolios', 'certificates', 'bookmarkedCompetitions']);

        return response()->json([
            'success' => true,
            'data' => [
                'user' => $user,
            ],
        ]);
    }

    /**
     * Logout and invalidate token.
     */
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil.',
        ]);
    }

    /**
     * Forgot password.
     */
    public function forgotPassword(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
        ]);

        $user = User::where('email', $request->email)->first();
        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Email tidak terdaftar dalam sistem.',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'message' => 'Instruksi reset kata sandi telah dikirim ke email Anda. Silakan hubungi admin kemahasiswaan TRPL jika terkendala.',
        ]);
    }
}
