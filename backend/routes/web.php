<?php

use App\Http\Controllers\Admin\AnnouncementController;
use App\Http\Controllers\Admin\AuthController;
use App\Http\Controllers\Admin\CategoryController;
use App\Http\Controllers\Admin\CertificateController;
use App\Http\Controllers\Admin\CompetitionController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\SearchController;
use App\Http\Controllers\Admin\StudentController;
use App\Http\Controllers\Admin\TeamController;
use App\Http\Controllers\Admin\UserController;
use Illuminate\Support\Facades\Route;

Route::redirect('/', '/admin');

/*
|--------------------------------------------------------------------------
| Admin Web Portal
|--------------------------------------------------------------------------
| Mobile app (Flutter) is for students; this portal is for TRPL admins.
*/
Route::prefix('admin')->name('admin.')->group(function () {
    Route::middleware('guest')->group(function () {
        Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
        Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1')->name('login.attempt');
    });

    Route::middleware(['auth', 'admin'])->group(function () {
        Route::post('/logout', [AuthController::class, 'logout'])->name('logout');

        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');
        Route::get('/search', SearchController::class)->name('search');

        Route::resource('competitions', CompetitionController::class)->except('show');

        Route::patch('/categories/{category}/move/{direction}', [CategoryController::class, 'move'])
            ->whereIn('direction', ['up', 'down'])->name('categories.move');
        Route::resource('categories', CategoryController::class)->except(['show', 'create']);

        Route::post('/students/import', [StudentController::class, 'import'])->name('students.import');
        Route::resource('students', StudentController::class)->except('show');

        Route::get('/users', [UserController::class, 'index'])->name('users.index');
        Route::get('/users/{user}', [UserController::class, 'show'])->name('users.show');
        Route::patch('/users/{user}/verification', [UserController::class, 'toggleVerification'])->name('users.verification');
        Route::patch('/users/{user}/password', [UserController::class, 'resetPassword'])->name('users.password');
        Route::delete('/users/{user}', [UserController::class, 'destroy'])->name('users.destroy');

        // Certificates uploaded by students, reviewed by admins
        Route::get('/certificates', [CertificateController::class, 'index'])->name('certificates.index');
        Route::patch('/certificates/{certificate}/verify', [CertificateController::class, 'verify'])->name('certificates.verify');
        Route::patch('/certificates/{certificate}/reject', [CertificateController::class, 'reject'])->name('certificates.reject');

        Route::get('/teams', [TeamController::class, 'index'])->name('teams.index');
        Route::get('/teams/{team}', [TeamController::class, 'show'])->name('teams.show');
        Route::patch('/teams/{team}/status', [TeamController::class, 'updateStatus'])->name('teams.status');
        Route::delete('/teams/{team}', [TeamController::class, 'destroy'])->name('teams.destroy');

        Route::get('/announcements', [AnnouncementController::class, 'index'])->name('announcements.index');
        Route::post('/announcements', [AnnouncementController::class, 'store'])->name('announcements.store');
    });
});
