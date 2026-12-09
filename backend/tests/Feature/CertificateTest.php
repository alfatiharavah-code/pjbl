<?php

namespace Tests\Feature;

use App\Models\Notification;
use App\Models\User;
use App\Models\UserCertificate;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CertificateTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('public');
    }

    private function student(): User
    {
        return User::factory()->create(['role' => 'user']);
    }

    private function admin(): User
    {
        return User::factory()->create(['role' => 'admin']);
    }

    private function payload(array $overrides = []): array
    {
        return array_merge([
            'title' => 'Flutter Fundamental',
            'issuer' => 'Dicoding',
            'issue_date' => '2026-05-01',
        ], $overrides);
    }

    public function test_student_can_upload_an_image_certificate(): void
    {
        Sanctum::actingAs($this->student());

        $response = $this->post('/api/profile/certificates', $this->payload([
            'file' => UploadedFile::fake()->image('sertifikat.png', 800, 600),
        ]), ['Accept' => 'application/json'])->assertCreated();

        $response->assertJsonPath('data.status', 'pending')->assertJsonPath('data.file_type', 'image');
        $url = $response->json('data.file_url');
        $this->assertStringStartsWith('/storage/certificates/', $url);
        Storage::disk('public')->assertExists(substr($url, strlen('/storage/')));
    }

    public function test_student_can_upload_a_pdf_certificate(): void
    {
        Sanctum::actingAs($this->student());

        $response = $this->post('/api/profile/certificates', $this->payload([
            'file' => UploadedFile::fake()->create('sertifikat.pdf', 300, 'application/pdf'),
        ]), ['Accept' => 'application/json'])->assertCreated();

        $response->assertJsonPath('data.file_type', 'pdf');
        Storage::disk('public')->assertExists(substr($response->json('data.file_url'), strlen('/storage/')));
    }

    public function test_other_file_types_are_rejected(): void
    {
        Sanctum::actingAs($this->student());

        $this->post('/api/profile/certificates', $this->payload([
            'file' => UploadedFile::fake()->create('virus.exe', 10, 'application/octet-stream'),
        ]), ['Accept' => 'application/json'])->assertStatus(422)->assertJsonValidationErrors('file');
    }

    public function test_files_larger_than_5mb_are_rejected(): void
    {
        Sanctum::actingAs($this->student());

        $this->post('/api/profile/certificates', $this->payload([
            'file' => UploadedFile::fake()->create('besar.pdf', 6000, 'application/pdf'),
        ]), ['Accept' => 'application/json'])->assertStatus(422)->assertJsonValidationErrors('file');
    }

    public function test_replacing_the_file_via_post_resets_review_and_removes_the_old_file(): void
    {
        $student = $this->student();
        Sanctum::actingAs($student);

        $old = $this->post('/api/profile/certificates', $this->payload([
            'file' => UploadedFile::fake()->create('lama.pdf', 100, 'application/pdf'),
        ]), ['Accept' => 'application/json'])->json('data');

        $cert = UserCertificate::find($old['id']);
        $cert->markReviewed($this->admin(), UserCertificate::STATUS_REJECTED, 'File buram');

        $new = $this->post("/api/profile/certificates/{$cert->id}", [
            'file' => UploadedFile::fake()->image('baru.jpg'),
        ], ['Accept' => 'application/json'])->assertOk()->json('data');

        $this->assertSame('pending', $new['status']);
        $this->assertNull($new['rejection_reason']);
        $this->assertSame('image', $new['file_type']);
        Storage::disk('public')->assertMissing(substr($old['file_url'], strlen('/storage/')));
    }

    public function test_deleting_a_certificate_removes_its_file(): void
    {
        Sanctum::actingAs($this->student());

        $data = $this->post('/api/profile/certificates', $this->payload([
            'file' => UploadedFile::fake()->create('a.pdf', 100, 'application/pdf'),
        ]), ['Accept' => 'application/json'])->json('data');

        $this->deleteJson("/api/profile/certificates/{$data['id']}")->assertOk();

        $this->assertDatabaseMissing('user_certificates', ['id' => $data['id']]);
        Storage::disk('public')->assertMissing(substr($data['file_url'], strlen('/storage/')));
    }

    public function test_admin_can_verify_a_certificate_and_the_student_is_notified(): void
    {
        $student = $this->student();
        $cert = UserCertificate::create($this->payload(['user_id' => $student->id]));

        $this->actingAs($this->admin())
            ->get('/admin/certificates')->assertOk()->assertSee('Flutter Fundamental');

        $this->patch("/admin/certificates/{$cert->id}/verify")->assertRedirect();

        $this->assertSame('verified', $cert->fresh()->status);
        $this->assertNotNull($cert->fresh()->reviewed_at);
        $this->assertTrue(Notification::where('user_id', $student->id)->where('type', 'certificate_verified')->exists());
    }

    public function test_admin_rejection_needs_a_reason_and_notifies_the_student(): void
    {
        $student = $this->student();
        $cert = UserCertificate::create($this->payload(['user_id' => $student->id]));
        $this->actingAs($this->admin());

        $this->patch("/admin/certificates/{$cert->id}/reject", ['rejection_reason' => ''])
            ->assertSessionHasErrors('rejection_reason');
        $this->assertSame('pending', $cert->fresh()->status);

        $this->patch("/admin/certificates/{$cert->id}/reject", ['rejection_reason' => 'Nama tidak sesuai'])
            ->assertRedirect();

        $this->assertSame('rejected', $cert->fresh()->status);
        $this->assertSame('Nama tidak sesuai', $cert->fresh()->rejection_reason);
        $this->assertTrue(Notification::where('user_id', $student->id)->where('type', 'certificate_rejected')->exists());
    }

    public function test_students_cannot_review_certificates(): void
    {
        $student = $this->student();
        $cert = UserCertificate::create($this->payload(['user_id' => $student->id]));

        $this->actingAs($student)->patch("/admin/certificates/{$cert->id}/verify");

        $this->assertSame('pending', $cert->fresh()->status);
    }

    public function test_rejected_certificates_are_hidden_from_other_students_but_not_the_owner(): void
    {
        $owner = $this->student();
        UserCertificate::create($this->payload(['user_id' => $owner->id, 'title' => 'Diterima', 'status' => 'verified']));
        UserCertificate::create($this->payload(['user_id' => $owner->id, 'title' => 'Ditolak', 'status' => 'rejected']));

        Sanctum::actingAs($this->student());
        $titles = collect($this->getJson("/api/students/{$owner->id}")->assertOk()->json('data.certificates'))->pluck('title');
        $this->assertEquals(['Diterima'], $titles->all());

        Sanctum::actingAs($owner);
        $this->assertCount(2, $this->getJson('/api/auth/me')->json('data.user.certificates')
            ?? $this->getJson('/api/auth/me')->json('data.certificates'));
    }
}
