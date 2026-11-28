<?php

namespace Tests\Feature;

use App\Models\Competition;
use App\Models\Notification;
use App\Models\Student;
use App\Models\Team;
use App\Models\TeamMember;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

class AdminWebTest extends TestCase
{
    use RefreshDatabase;

    private function admin(): User
    {
        return User::factory()->create(['role' => 'admin', 'name' => 'Admin TRPL']);
    }

    public function test_guest_is_redirected_to_admin_login(): void
    {
        $this->get('/admin')->assertRedirect('/admin/login');
        $this->get('/admin/login')->assertOk()->assertSee('Portal admin TRPL');
    }

    public function test_admin_can_log_in_but_students_cannot(): void
    {
        User::factory()->create(['email' => 'admin@trpl.test', 'password' => 'secret123', 'role' => 'admin']);
        User::factory()->create(['email' => 'mhs@trpl.test', 'password' => 'secret123', 'role' => 'user']);

        $this->post('/admin/login', ['email' => 'mhs@trpl.test', 'password' => 'secret123'])
            ->assertSessionHasErrors('email');
        $this->assertGuest();

        $this->post('/admin/login', ['email' => 'admin@trpl.test', 'password' => 'secret123'])
            ->assertRedirect('/admin');
        $this->assertAuthenticated();
    }

    public function test_student_session_is_rejected_from_admin_pages(): void
    {
        $this->actingAs(User::factory()->create(['role' => 'user']))
            ->get('/admin')
            ->assertRedirect('/admin/login');
    }

    public function test_every_admin_page_renders(): void
    {
        $admin = $this->admin();
        $student = User::factory()->create(['role' => 'user', 'npm' => '2215061001']);
        Student::create(['npm' => '2215061001', 'nama' => $student->name, 'angkatan' => '2022', 'kelas' => 'TRPL-A']);
        $competition = Competition::create([
            'title' => 'Gemastik', 'organizer' => 'BPTI', 'description' => 'Lomba', 'category' => 'Software Development',
            'level' => 'Nasional', 'deadline' => now()->addDays(10), 'status' => 'Pendaftaran dibuka',
        ]);
        $team = Team::create(['leader_id' => $student->id, 'competition_id' => $competition->id, 'name' => 'Vortex', 'max_members' => 3, 'skills_needed' => ['Flutter']]);
        TeamMember::create(['team_id' => $team->id, 'user_id' => $student->id, 'role' => 'Ketua Tim']);

        $this->actingAs($admin);

        foreach ([
            '/admin', '/admin/competitions', '/admin/competitions/create', "/admin/competitions/{$competition->id}/edit",
            '/admin/students', '/admin/students/create', '/admin/users', "/admin/users/{$student->id}",
            '/admin/teams', "/admin/teams/{$team->id}", '/admin/announcements', '/admin/search?q=Vortex',
        ] as $url) {
            $this->get($url)->assertOk();
        }
    }

    public function test_admin_creates_competition_and_notifies_students(): void
    {
        $student = User::factory()->create(['role' => 'user']);

        $this->actingAs($this->admin())->post('/admin/competitions', [
            'title' => 'KMIPN VII', 'organizer' => 'Bakorma', 'description' => 'Lomba vokasi',
            'category' => 'IoT & Hardware', 'level' => 'Nasional', 'deadline' => now()->addDays(20)->toDateString(),
            'status' => 'Pendaftaran dibuka', 'notify' => '1',
        ])->assertRedirect('/admin/competitions');

        $this->assertDatabaseHas('competitions', ['title' => 'KMIPN VII']);
        $this->assertDatabaseHas('notifications', ['user_id' => $student->id, 'type' => 'new_competition']);
    }

    public function test_admin_imports_students_from_csv(): void
    {
        Student::create(['npm' => '111', 'nama' => 'Lama', 'angkatan' => '2022', 'kelas' => 'A']);
        $csv = "npm,nama,angkatan,kelas,status\n111,Nama Baru,2022,TRPL-A,active\n222,Siti,2023,TRPL-B,\n,,,\n";

        $this->actingAs($this->admin())
            ->post('/admin/students/import', ['file' => UploadedFile::fake()->createWithContent('mhs.csv', $csv)])
            ->assertSessionHas('success', 'Impor selesai: 1 baru, 1 diperbarui, 1 baris dilewati.');

        $this->assertDatabaseHas('students', ['npm' => '111', 'nama' => 'Nama Baru']);
        $this->assertDatabaseHas('students', ['npm' => '222', 'status' => 'active']);
    }

    public function test_registered_npm_cannot_be_deleted_from_master(): void
    {
        $student = Student::create(['npm' => '333', 'nama' => 'Budi', 'angkatan' => '2022', 'kelas' => 'A']);
        User::factory()->create(['npm' => '333']);

        $this->actingAs($this->admin())->delete("/admin/students/{$student->id}")->assertSessionHas('error');
        $this->assertDatabaseHas('students', ['npm' => '333']);
    }

    public function test_broadcast_reaches_only_students(): void
    {
        $admin = $this->admin();
        User::factory()->count(2)->create(['role' => 'user']);

        $this->actingAs($admin)->post('/admin/announcements', ['title' => 'Info', 'body' => 'Halo semua'])
            ->assertSessionHas('success');

        $this->assertSame(2, Notification::where('type', 'broadcast')->count());
        $this->assertDatabaseHas('announcements', ['title' => 'Info', 'recipients_count' => 2]);
    }

    public function test_admin_resets_student_password_and_revokes_tokens(): void
    {
        $student = User::factory()->create(['role' => 'user']);
        $student->createToken('app');

        $this->actingAs($this->admin())->patch("/admin/users/{$student->id}/password", [
            'password' => 'barubaru', 'password_confirmation' => 'barubaru',
        ])->assertSessionHas('success');

        $this->assertTrue(\Hash::check('barubaru', $student->fresh()->password));
        $this->assertSame(0, $student->tokens()->count());
    }
}
