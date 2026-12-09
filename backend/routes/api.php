<?php

use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\CompetitionController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\RecruitmentController;
use App\Http\Controllers\Api\StudentController;
use App\Http\Controllers\Api\SyncController;
use App\Http\Controllers\Api\TeamChatController;
use App\Http\Controllers\Api\TeamController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Skull Link API Endpoints
|
*/

// ==========================================
// 1. PUBLIC ROUTES (Authentication & Public Explorer)
// ==========================================
Route::prefix('auth')->group(function () {
    Route::post('/verify-npm', [AuthController::class, 'verifyNpm']);
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
});

// Public Competitions & Teams Directory
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/competitions', [CompetitionController::class, 'index']);
Route::get('/competitions/{id}', [CompetitionController::class, 'show']);
Route::get('/teams', [TeamController::class, 'index']);
Route::get('/teams/{id}', [TeamController::class, 'show']);

// ==========================================
// 2. AUTHENTICATED ROUTES (Sanctum Protected)
// ==========================================
Route::middleware('auth:sanctum')->group(function () {
    // Current User & Session
    Route::get('/auth/me', [AuthController::class, 'me']);
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    // Change fingerprints for the mobile app's live refresh
    Route::get('/sync', SyncController::class);

    // Student directory (only visible to signed-in students)
    Route::get('/students', [StudentController::class, 'index']);
    Route::get('/students/{id}', [StudentController::class, 'show']);

    // Competitions Bookmark & Management
    Route::middleware('admin')->group(function () {
        Route::post('/competitions', [CompetitionController::class, 'store']);
        Route::put('/competitions/{id}', [CompetitionController::class, 'update']);
        Route::delete('/competitions/{id}', [CompetitionController::class, 'destroy']);
    });
    Route::post('/competitions/{id}/bookmark', [CompetitionController::class, 'toggleBookmark']);
    Route::get('/user/bookmarks', [CompetitionController::class, 'bookmarks']);

    // Teams Management
    Route::get('/my-teams', [TeamController::class, 'myTeams']);
    Route::post('/teams', [TeamController::class, 'store']);
    Route::put('/teams/{id}', [TeamController::class, 'update']);
    Route::delete('/teams/{id}', [TeamController::class, 'destroy']);
    Route::post('/teams/{id}/leave', [TeamController::class, 'leave']);
    Route::delete('/teams/{id}/members/{userId}', [TeamController::class, 'removeMember']);

    // Recruitment: Join Requests & Invitations
    Route::post('/teams/{id}/join-requests', [RecruitmentController::class, 'requestToJoin']);
    Route::get('/teams/{id}/join-requests', [RecruitmentController::class, 'getTeamRequests']);
    Route::get('/my/team-requests', [RecruitmentController::class, 'myTeamRequests']);
    Route::post('/join-requests/{id}/respond', [RecruitmentController::class, 'respondToRequest']);

    Route::post('/teams/{id}/invitations', [RecruitmentController::class, 'inviteStudent']);
    Route::get('/my/invitations', [RecruitmentController::class, 'getMyInvitations']);
    Route::post('/invitations/{id}/respond', [RecruitmentController::class, 'respondToInvitation']);

    // Team Group Chat
    Route::get('/teams/{id}/messages', [TeamChatController::class, 'index']);
    Route::post('/teams/{id}/messages', [TeamChatController::class, 'store']);

    // Profile & Portfolios Management
    Route::put('/profile', [ProfileController::class, 'updateProfile']);
    Route::post('/profile/skills', [ProfileController::class, 'addSkill']);
    Route::put('/profile/skills', [ProfileController::class, 'syncSkills']);
    Route::delete('/profile/skills/{id}', [ProfileController::class, 'deleteSkill']);

    Route::post('/profile/portfolios', [ProfileController::class, 'addPortfolio']);
    Route::put('/profile/portfolios/{id}', [ProfileController::class, 'updatePortfolio']);
    Route::delete('/profile/portfolios/{id}', [ProfileController::class, 'deletePortfolio']);

    Route::post('/profile/certificates', [ProfileController::class, 'addCertificate']);
    Route::put('/profile/certificates/{id}', [ProfileController::class, 'updateCertificate']);
    Route::post('/profile/certificates/{id}', [ProfileController::class, 'updateCertificate']); // multipart (file) updates
    Route::delete('/profile/certificates/{id}', [ProfileController::class, 'deleteCertificate']);

    // Notifications
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::patch('/notifications/{id}/read', [NotificationController::class, 'markAsRead']);
    Route::post('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);

    // Admin Features
    Route::prefix('admin')->middleware('admin')->group(function () {
        Route::get('/dashboard', [AdminController::class, 'dashboard']);
        Route::get('/students', [AdminController::class, 'students']);
        Route::post('/students', [AdminController::class, 'storeStudent']);
        Route::post('/students/batch', [AdminController::class, 'batchImportStudents']);
        Route::put('/students/{id}', [AdminController::class, 'updateStudent']);
        Route::delete('/students/{id}', [AdminController::class, 'deleteStudent']);
        Route::post('/broadcast', [AdminController::class, 'broadcast']);
        
        // Category Management
        Route::post('/categories', [CategoryController::class, 'store']);
        Route::put('/categories/{id}', [CategoryController::class, 'update']);
        Route::delete('/categories/{id}', [CategoryController::class, 'destroy']);
        Route::post('/categories/reorder', [CategoryController::class, 'reorder']);
    });
});
