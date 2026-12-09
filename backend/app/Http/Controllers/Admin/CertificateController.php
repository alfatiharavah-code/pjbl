<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\UserCertificate;
use Illuminate\Http\Request;

/**
 * Review of certificates uploaded by students in the mobile app.
 */
class CertificateController extends Controller
{
    public function index(Request $request)
    {
        $status = $request->query('status', UserCertificate::STATUS_PENDING);
        if (!in_array($status, [...UserCertificate::STATUSES, 'all'], true)) {
            $status = UserCertificate::STATUS_PENDING;
        }

        $certificates = UserCertificate::with(['user', 'reviewer'])
            ->when($status !== 'all', fn ($q) => $q->where('status', $status))
            ->when($request->filled('q'), function ($query) use ($request) {
                $like = '%' . $request->q . '%';
                $query->where(fn ($q) => $q->where('title', 'like', $like)
                    ->orWhere('issuer', 'like', $like)
                    ->orWhereHas('user', fn ($u) => $u->where('name', 'like', $like)->orWhere('npm', 'like', $like)));
            })
            // Oldest pending first so nothing waits forever; reviewed ones newest first.
            ->when($status === UserCertificate::STATUS_PENDING, fn ($q) => $q->oldest('updated_at'), fn ($q) => $q->latest('updated_at'))
            ->paginate(12)
            ->withQueryString();

        $counts = UserCertificate::selectRaw('status, count(*) as total')->groupBy('status')->pluck('total', 'status');

        return view('admin.certificates.index', compact('certificates', 'status', 'counts'));
    }

    public function verify(Request $request, UserCertificate $certificate)
    {
        $certificate->markReviewed($request->user(), UserCertificate::STATUS_VERIFIED);

        return back()->with('success', "Sertifikat \"{$certificate->title}\" milik {$certificate->user->name} diverifikasi.");
    }

    public function reject(Request $request, UserCertificate $certificate)
    {
        $data = $request->validate([
            'rejection_reason' => 'required|string|max:500',
        ], [], ['rejection_reason' => 'alasan penolakan']);

        $certificate->markReviewed($request->user(), UserCertificate::STATUS_REJECTED, $data['rejection_reason']);

        return back()->with('success', "Sertifikat \"{$certificate->title}\" milik {$certificate->user->name} ditolak.");
    }
}
