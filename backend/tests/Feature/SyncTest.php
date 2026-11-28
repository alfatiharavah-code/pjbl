<?php

namespace Tests\Feature;

use App\Models\Notification;
use App\Models\Team;
use App\Models\TeamMember;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SyncTest extends TestCase
{
    use RefreshDatabase;

    private function versions(): array
    {
        return $this->getJson('/api/sync')->assertOk()->json('data');
    }

    public function test_sync_requires_login(): void
    {
        $this->getJson('/api/sync')->assertStatus(401);
    }

    public function test_fingerprints_change_only_for_the_data_that_changed(): void
    {
        $user = User::factory()->create(['role' => 'user']);
        Sanctum::actingAs($user);

        $before = $this->versions();
        $this->assertSame($before, $this->versions(), 'Fingerprints must be stable without changes');

        Notification::create(['user_id' => $user->id, 'title' => 'Info', 'body' => 'Halo', 'type' => 'broadcast']);
        $afterNotif = $this->versions();
        $this->assertNotSame($before['notifications'], $afterNotif['notifications']);
        $this->assertSame($before['teams'], $afterNotif['teams']);
        $this->assertSame($before['competitions'], $afterNotif['competitions']);

        $leader = User::factory()->create(['role' => 'user']);
        $team = Team::create(['leader_id' => $leader->id, 'name' => 'Tim A', 'max_members' => 3]);
        TeamMember::create(['team_id' => $team->id, 'user_id' => $user->id, 'role' => 'Anggota']);
        $afterJoin = $this->versions();
        $this->assertNotSame($afterNotif['teams'], $afterJoin['teams']);
        $this->assertNotSame($afterNotif['my_teams'], $afterJoin['my_teams']);

        // Deletes are detected through the row count
        TeamMember::where('user_id', $user->id)->delete();
        $this->assertNotSame($afterJoin['my_teams'], $this->versions()['my_teams']);
    }

    public function test_marking_notifications_read_changes_the_fingerprint(): void
    {
        $user = User::factory()->create(['role' => 'user']);
        Sanctum::actingAs($user);
        $notif = Notification::create(['user_id' => $user->id, 'title' => 'Info', 'body' => 'Halo', 'type' => 'broadcast']);

        $before = $this->versions()['notifications'];
        $this->patchJson("/api/notifications/{$notif->id}/read")->assertOk();

        $this->assertNotSame($before, $this->versions()['notifications']);
    }
}
