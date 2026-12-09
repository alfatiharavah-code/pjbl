<?php

namespace App\Models;

use App\Helpers\ImageHelper;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\UploadedFile;

class UserCertificate extends Model
{
    use HasFactory;

    public const STATUS_PENDING = 'pending';
    public const STATUS_VERIFIED = 'verified';
    public const STATUS_REJECTED = 'rejected';

    public const STATUSES = [self::STATUS_PENDING, self::STATUS_VERIFIED, self::STATUS_REJECTED];

    /** Upload rule shared by the API: an image or a PDF, max 5 MB. */
    public const FILE_RULE = 'file|mimes:jpg,jpeg,png,webp,pdf|max:5120';

    protected $fillable = [
        'user_id',
        'title',
        'issuer',
        'issue_date',
        'credential_url',
        'file_url',
        'file_type',
        'status',
        'rejection_reason',
        'reviewed_by',
        'reviewed_at',
    ];

    protected $attributes = [
        'status' => self::STATUS_PENDING,
    ];

    protected function casts(): array
    {
        return [
            'issue_date' => 'date',
            'reviewed_at' => 'datetime',
        ];
    }

    protected static function booted(): void
    {
        // Remove the stored file together with the certificate.
        static::deleted(fn (self $certificate) => ImageHelper::delete($certificate->file_url));
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function reviewer()
    {
        return $this->belongsTo(User::class, 'reviewed_by');
    }

    public function scopeVisibleToOthers(Builder $query): Builder
    {
        return $query->where('status', '!=', self::STATUS_REJECTED);
    }

    public function isPdf(): bool
    {
        return $this->file_type === 'pdf';
    }

    /**
     * Store an uploaded image (compressed) or PDF and return [url, type].
     */
    public static function storeFile(UploadedFile $file): array
    {
        if (strtolower($file->getClientOriginalExtension()) === 'pdf' || $file->getMimeType() === 'application/pdf') {
            $path = $file->store('certificates', 'public');

            return ['/storage/' . $path, 'pdf'];
        }

        ImageHelper::validate($file);

        return [ImageHelper::uploadAndCompress($file, 'certificates', 1600, 85), 'image'];
    }

    /**
     * Any change by the student sends the certificate back to review.
     */
    public function resetReview(): void
    {
        $this->forceFill([
            'status' => self::STATUS_PENDING,
            'rejection_reason' => null,
            'reviewed_by' => null,
            'reviewed_at' => null,
        ]);
    }

    public function markReviewed(User $admin, string $status, ?string $reason = null): void
    {
        $this->forceFill([
            'status' => $status,
            'rejection_reason' => $status === self::STATUS_REJECTED ? $reason : null,
            'reviewed_by' => $admin->id,
            'reviewed_at' => now(),
        ])->save();

        $verified = $status === self::STATUS_VERIFIED;

        Notification::create([
            'user_id' => $this->user_id,
            'title' => $verified ? 'Sertifikat terverifikasi' : 'Sertifikat ditolak',
            'body' => $verified
                ? "Sertifikat \"{$this->title}\" sudah diverifikasi admin TRPL."
                : "Sertifikat \"{$this->title}\" ditolak admin." . ($reason ? " Alasan: {$reason}" : '') . ' Perbaiki lalu unggah ulang.',
            'type' => $verified ? 'certificate_verified' : 'certificate_rejected',
            'data' => ['certificate_id' => $this->id],
        ]);
    }
}
