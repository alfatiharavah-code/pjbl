<?php

namespace Tests\Feature;

use App\Models\Team;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class RecruitmentFlowTest extends TestCase
{
    use RefreshDatabase;

    private function makeTeam(User $leader, int $maxMembers = 2): Team
    {
        Sanctum::actingAs($leader);

        $id = $this->postJson('/api/teams', [
            'name' => 'Tim Uji Coba',
            'description' => 'Tim untuk pengujian alur rekrutmen.',
            'max_members' => $maxMembers,
            'roles_needed' => ['Backend Developer'],
            'skills_needed' => ['PHP'],
        ])->assertStatus(201)->json('data.id');

        return Team::findOrFail($id);
    }

    public function test_leader_is_registered_as_member_on_team_creation(): void
    {
        $leader = User::factory()->create();
        $team = $this->makeTeam($leader);

        $this->assertDatabaseHas('team_members', [
            'team_id' => $team->id,
            'user_id' => $leader->id,
        ]);
        $this->assertSame(1, $team->members()->count());
    }

    public function test_join_request_acceptance_adds_member_and_updates_status(): void
    {
        $leader = User::factory()->create();
        $candidate = User::factory()->create();
        $team = $this->makeTeam($leader, maxMembers: 2);

        Sanctum::actingAs($candidate);
        $requestId = $this->postJson("/api/teams/{$team->id}/join-requests", [
            'role_applied' => 'Backend Developer',
            'message' => 'Saya ingin bergabung.',
        ])->assertStatus(201)->json('data.id');

        $this->assertDatabaseHas('notifications', [
            'user_id' => $leader->id,
            'type' => 'team_request',
        ]);

        Sanctum::actingAs($leader);
        $this->postJson("/api/join-requests/{$requestId}/respond", ['action' => 'accept'])
            ->assertOk();

        $this->assertDatabaseHas('team_members', [
            'team_id' => $team->id,
            'user_id' => $candidate->id,
        ]);
        $this->assertSame('Tim lengkap', $team->fresh()->status);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $candidate->id,
            'type' => 'request_accepted',
        ]);
    }

    public function test_non_leader_cannot_respond_to_join_request(): void
    {
        $leader = User::factory()->create();
        $candidate = User::factory()->create();
        $outsider = User::factory()->create();
        $team = $this->makeTeam($leader);

        Sanctum::actingAs($candidate);
        $requestId = $this->postJson("/api/teams/{$team->id}/join-requests", [
            'role_applied' => 'Backend Developer',
        ])->json('data.id');

        Sanctum::actingAs($outsider);
        $this->postJson("/api/join-requests/{$requestId}/respond", ['action' => 'accept'])
            ->assertStatus(403);

        $this->assertDatabaseMissing('team_members', [
            'team_id' => $team->id,
            'user_id' => $candidate->id,
        ]);
    }

    public function test_duplicate_join_request_is_rejected(): void
    {
        $leader = User::factory()->create();
        $candidate = User::factory()->create();
        $team = $this->makeTeam($leader);

        Sanctum::actingAs($candidate);
        $this->postJson("/api/teams/{$team->id}/join-requests", [
            'role_applied' => 'Backend Developer',
        ])->assertStatus(201);

        $this->postJson("/api/teams/{$team->id}/join-requests", [
            'role_applied' => 'Backend Developer',
        ])->assertStatus(400);
    }

    public function test_only_team_members_can_read_and_send_chat(): void
    {
        $leader = User::factory()->create();
        $outsider = User::factory()->create();
        $team = $this->makeTeam($leader);

        Sanctum::actingAs($outsider);
        $this->getJson("/api/teams/{$team->id}/messages")->assertStatus(403);
        $this->postJson("/api/teams/{$team->id}/messages", ['message' => 'Halo'])
            ->assertStatus(403);

        Sanctum::actingAs($leader);
        $this->postJson("/api/teams/{$team->id}/messages", ['message' => 'Halo tim'])
            ->assertStatus(201);

        $this->getJson("/api/teams/{$team->id}/messages")
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }

    public function test_leader_sees_requests_for_own_teams_and_can_remove_member(): void
    {
        $leader = User::factory()->create();
        $candidate = User::factory()->create();
        $team = $this->makeTeam($leader, maxMembers: 3);

        Sanctum::actingAs($candidate);
        $requestId = $this->postJson("/api/teams/{$team->id}/join-requests", ['role_applied' => 'Backend Developer'])
            ->assertStatus(201)->json('data.id');

        Sanctum::actingAs($leader);
        $this->getJson('/api/my/team-requests')->assertOk()->assertJsonPath('data.0.id', $requestId);

        $this->postJson("/api/join-requests/{$requestId}/respond", ['action' => 'accept'])->assertOk();
        $this->assertSame('Anggota hampir lengkap', $team->fresh()->status);

        // Already processed requests cannot be answered twice
        $this->postJson("/api/join-requests/{$requestId}/respond", ['action' => 'reject'])->assertStatus(400);

        $this->deleteJson("/api/teams/{$team->id}/members/{$candidate->id}")->assertOk();
        $this->assertDatabaseMissing('team_members', ['team_id' => $team->id, 'user_id' => $candidate->id]);
        $this->assertSame('Mencari anggota', $team->fresh()->status);
        $this->assertDatabaseHas('notifications', ['user_id' => $candidate->id, 'type' => 'team_updated']);
    }

    public function test_closed_team_rejects_join_requests(): void
    {
        $leader = User::factory()->create();
        $team = $this->makeTeam($leader, maxMembers: 3);
        $team->update(['status' => 'Tidak menerima anggota lagi']);

        Sanctum::actingAs(User::factory()->create());
        $this->postJson("/api/teams/{$team->id}/join-requests", ['role_applied' => 'Backend Developer'])->assertStatus(400);
    }

    public function test_student_can_sync_skills_and_directory_requires_login(): void
    {
        $this->getJson('/api/students')->assertStatus(401);

        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $this->putJson('/api/profile/skills', ['skills' => [
            ['name' => 'Flutter', 'level' => 'Advanced'],
            ['name' => 'Laravel', 'level' => 'Beginner'],
        ]])->assertOk()->assertJsonCount(2, 'data');

        $this->putJson('/api/profile/skills', ['skills' => [['name' => 'Go', 'level' => 'Intermediate']]])->assertOk();
        $this->assertSame(['Go'], $user->skills()->pluck('name')->all());
    }
}
