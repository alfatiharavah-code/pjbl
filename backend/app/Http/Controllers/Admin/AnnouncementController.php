<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use App\Models\Notification;
use Illuminate\Http\Request;

class AnnouncementController extends Controller
{
    public function index()
    {
        $announcements = Announcement::with('author')->latest()->paginate(10);

        return view('admin.announcements.index', compact('announcements'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'title' => 'required|string|max:255',
            'body' => 'required|string|max:2000',
        ], [], ['title' => 'judul', 'body' => 'isi pengumuman']);

        $count = Notification::sendToAllStudents($data['title'], $data['body'], 'broadcast');

        Announcement::create($data + [
            'recipients_count' => $count,
            'created_by' => $request->user()->id,
        ]);

        return back()->with('success', "Pengumuman dikirim ke {$count} mahasiswa.");
    }
}
