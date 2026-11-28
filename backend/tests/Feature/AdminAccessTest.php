<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AdminAccessTest extends TestCase
{
    use RefreshDatabase;

    private function admin(): User
    {
        return User::factory()->create(['role' => 'admin']);
    }

    private function student(): User
    {
        return User::factory()->create(['role' => 'user']);
    }

    public function test_guest_cannot_access_admin_dashboard(): void
    {
        $this->getJson('/api/admin/dashboard')->assertStatus(401);
    }

    public function test_regular_user_cannot_access_admin_dashboard(): void
    {
        Sanctum::actingAs($this->student());

        $this->getJson('/api/admin/dashboard')
            ->assertStatus(403)
            ->assertJsonPath('success', false);
    }

    public function test_admin_can_access_admin_dashboard(): void
    {
        Sanctum::actingAs($this->admin());

        $this->getJson('/api/admin/dashboard')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonStructure(['data' => [
                'total_users',
                'total_students',
                'total_competitions',
                'total_teams',
            ]]);
    }

    public function test_regular_user_cannot_create_competition(): void
    {
        Sanctum::actingAs($this->student());

        $this->postJson('/api/competitions', $this->competitionPayload())
            ->assertStatus(403);

        $this->assertDatabaseCount('competitions', 0);
    }

    public function test_admin_can_create_update_and_delete_competition(): void
    {
        Sanctum::actingAs($this->admin());

        $create = $this->postJson('/api/competitions', $this->competitionPayload());
        $create->assertStatus(201)->assertJsonPath('success', true);

        $id = $create->json('data.id');

        $this->putJson("/api/competitions/{$id}", ['level' => 'Regional'])
            ->assertOk()
            ->assertJsonPath('data.level', 'Regional');

        $this->deleteJson("/api/competitions/{$id}")->assertOk();
        $this->assertDatabaseMissing('competitions', ['id' => $id]);
    }

    public function test_regular_user_can_bookmark_competition(): void
    {
        Sanctum::actingAs($this->admin());
        $id = $this->postJson('/api/competitions', $this->competitionPayload())->json('data.id');

        $user = $this->student();
        Sanctum::actingAs($user);

        $this->postJson("/api/competitions/{$id}/bookmark")
            ->assertOk()
            ->assertJsonPath('is_bookmarked', true);

        $this->assertDatabaseHas('user_bookmarks', [
            'user_id' => $user->id,
            'competition_id' => $id,
        ]);
    }

    private function competitionPayload(): array
    {
        return [
            'title' => 'Lomba Uji Coba',
            'organizer' => 'TRPL',
            'description' => 'Deskripsi lomba uji coba.',
            'category' => 'Software Development',
            'level' => 'Nasional',
            'deadline' => now()->addDays(30)->toDateString(),
            'status' => 'Pendaftaran dibuka',
        ];
    }
}
