<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Competition;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CompetitionController extends Controller
{
    public const CATEGORIES = [
        'Software Development',
        'UI/UX Design',
        'Mobile Apps',
        'Web Development',
        'Data Science / AI',
        'Cyber Security (CTF)',
        'IoT & Hardware',
        'Competitive Programming',
        'Business Plan & Pitching',
        'Karya Ilmiah / Paper',
    ];

    public const LEVELS = ['Kampus', 'Regional', 'Nasional', 'Internasional'];

    public const STATUSES = [
        'Akan datang',
        'Pendaftaran dibuka',
        'Pendaftaran segera ditutup',
        'Pendaftaran ditutup',
        'Sedang berlangsung',
        'Selesai',
    ];

    public function index(Request $request)
    {
        $competitions = Competition::withCount(['teams', 'bookmarkedBy'])
            ->when($request->filled('q'), function ($query) use ($request) {
                $like = '%' . $request->q . '%';
                $query->where(fn ($q) => $q->where('title', 'like', $like)->orWhere('organizer', 'like', $like));
            })
            ->when($request->filled('status'), fn ($q) => $q->where('status', $request->status))
            ->when($request->filled('level'), fn ($q) => $q->where('level', $request->level))
            ->orderByDesc('deadline')
            ->paginate(10)
            ->withQueryString();

        return view('admin.competitions.index', [
            'competitions' => $competitions,
            'statuses' => self::STATUSES,
            'levels' => self::LEVELS,
        ]);
    }

    public function create()
    {
        return $this->form(new Competition([
            'level' => 'Nasional',
            'status' => 'Pendaftaran dibuka',
        ]));
    }

    public function store(Request $request)
    {
        $data = $this->validated($request);
        $data['created_by'] = $request->user()->id;

        $competition = Competition::create($data);

        if ($request->boolean('notify')) {
            $competition->notifyStudents();
        }

        return redirect()->route('admin.competitions.index')
            ->with('success', "Lomba \"{$competition->title}\" berhasil ditambahkan.");
    }

    public function edit(Competition $competition)
    {
        return $this->form($competition);
    }

    public function update(Request $request, Competition $competition)
    {
        $competition->update($this->validated($request));

        return redirect()->route('admin.competitions.index')
            ->with('success', "Lomba \"{$competition->title}\" berhasil diperbarui.");
    }

    public function destroy(Competition $competition)
    {
        $competition->delete();

        return redirect()->route('admin.competitions.index')
            ->with('success', 'Lomba berhasil dihapus.');
    }

    private function form(Competition $competition)
    {
        return view('admin.competitions.form', [
            'competition' => $competition,
            'categories' => self::CATEGORIES,
            'levels' => self::LEVELS,
            'statuses' => self::STATUSES,
        ]);
    }

    private function validated(Request $request): array
    {
        return $request->validate([
            'title' => 'required|string|max:255',
            'organizer' => 'required|string|max:255',
            'description' => 'required|string',
            'category' => 'required|string|max:100',
            'level' => ['required', Rule::in(self::LEVELS)],
            'start_date' => 'nullable|date',
            'deadline' => 'required|date',
            'event_date' => 'nullable|date|after_or_equal:deadline',
            'prize' => 'nullable|string|max:255',
            'requirements' => 'nullable|string',
            'registration_url' => 'nullable|url|max:255',
            'poster_url' => 'nullable|url|max:255',
            'status' => ['required', Rule::in(self::STATUSES)],
        ], [], [
            'title' => 'nama lomba',
            'organizer' => 'penyelenggara',
            'description' => 'deskripsi',
            'category' => 'kategori',
            'level' => 'tingkat',
            'deadline' => 'deadline pendaftaran',
            'event_date' => 'tanggal pelaksanaan',
            'registration_url' => 'link pendaftaran',
            'poster_url' => 'URL poster',
        ]);
    }
}
