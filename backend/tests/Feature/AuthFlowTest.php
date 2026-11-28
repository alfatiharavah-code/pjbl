<?php

namespace Tests\Feature;

use App\Models\Student;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AuthFlowTest extends TestCase
{
    use RefreshDatabase;

    private function makeStudent(array $overrides = []): Student
    {
        return Student::create(array_merge([
            'npm' => '2215061001',
            'nama' => 'Budi Santoso',
            'angkatan' => '2022',
            'kelas' => 'TRPL-A',
            'status' => 'active',
        ], $overrides));
    }

    private function makeUser(array $overrides = []): User
    {
        return User::factory()->create(array_merge([
            'npm' => '2215061002',
            'role' => 'user',
            'is_verified' => true,
        ], $overrides));
    }

    public function test_login_with_email_returns_token(): void
    {
        $user = $this->makeUser(['email' => 'budi@example.com']);

        $response = $this->postJson('/api/auth/login', [
            'login' => 'budi@example.com',
            'password' => 'password',
        ]);

        $response->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonStructure(['data' => ['user', 'token']]);

        $this->assertNotEmpty($response->json('data.token'));
    }

    public function test_login_with_npm_returns_token(): void
    {
        $this->makeUser(['npm' => '2215061003', 'email' => 'budi3@example.com']);

        $this->postJson('/api/auth/login', [
            'login' => '2215061003',
            'password' => 'password',
        ])->assertOk()->assertJsonPath('success', true);
    }

    public function test_login_with_wrong_password_is_rejected(): void
    {
        $this->makeUser(['email' => 'budi@example.com']);

        $this->postJson('/api/auth/login', [
            'login' => 'budi@example.com',
            'password' => 'salah-password',
        ])->assertStatus(401)->assertJsonPath('success', false);
    }

    public function test_register_with_valid_npm_creates_verified_user(): void
    {
        $this->makeStudent(['npm' => '2315061011', 'nama' => 'Dimas Kurniawan', 'kelas' => 'TRPL-B']);

        $response = $this->postJson('/api/auth/register', [
            'npm' => '2315061011',
            'name' => 'Dimas Kurniawan',
            'email' => 'dimas@example.com',
            'password' => 'rahasia123',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.is_verified', true)
            ->assertJsonPath('data.user.npm', '2315061011');

        $this->assertDatabaseHas('users', [
            'npm' => '2315061011',
            'email' => 'dimas@example.com',
            'role' => 'user',
            'is_verified' => true,
        ]);
    }

    public function test_register_with_unknown_npm_is_rejected(): void
    {
        $this->postJson('/api/auth/register', [
            'npm' => '9999999999',
            'name' => 'Orang Asing',
            'email' => 'asing@example.com',
            'password' => 'rahasia123',
        ])->assertStatus(422)->assertJsonPath('success', false);

        $this->assertDatabaseMissing('users', ['email' => 'asing@example.com']);
    }

    public function test_register_with_used_npm_is_rejected(): void
    {
        $this->makeStudent(['npm' => '2215061001']);
        $this->makeUser(['npm' => '2215061001', 'email' => 'lama@example.com']);

        $this->postJson('/api/auth/register', [
            'npm' => '2215061001',
            'name' => 'Duplikat',
            'email' => 'baru@example.com',
            'password' => 'rahasia123',
        ])->assertStatus(422);
    }

    public function test_verify_npm_returns_master_student_data(): void
    {
        $this->makeStudent(['npm' => '2215061001', 'nama' => 'Budi Santoso']);

        $this->postJson('/api/auth/verify-npm', ['npm' => '2215061001'])
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.nama', 'Budi Santoso');
    }

    public function test_verify_npm_rejects_unregistered_npm(): void
    {
        $this->postJson('/api/auth/verify-npm', ['npm' => '0000000000'])
            ->assertStatus(404)
            ->assertJsonPath('success', false);
    }

    public function test_me_requires_authentication(): void
    {
        $this->getJson('/api/auth/me')->assertStatus(401);
    }

    public function test_me_returns_authenticated_user(): void
    {
        $user = $this->makeUser(['email' => 'me@example.com']);
        Sanctum::actingAs($user);

        $this->getJson('/api/auth/me')
            ->assertOk()
            ->assertJsonPath('data.user.email', 'me@example.com');
    }
}
