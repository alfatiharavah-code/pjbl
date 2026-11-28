<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Student;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Master data of official TRPL students (NPM whitelist for registration).
 */
class StudentController extends Controller
{
    public function index(Request $request)
    {
        $registeredNpms = User::whereNotNull('npm')->pluck('npm')->flip();

        $students = Student::query()
            ->when($request->filled('q'), function ($query) use ($request) {
                $like = '%' . $request->q . '%';
                $query->where(fn ($q) => $q->where('nama', 'like', $like)
                    ->orWhere('npm', 'like', $like)
                    ->orWhere('kelas', 'like', $like));
            })
            ->when($request->filled('angkatan'), fn ($q) => $q->where('angkatan', $request->angkatan))
            ->when($request->filled('status'), fn ($q) => $q->where('status', $request->status))
            ->orderBy('npm')
            ->paginate(15)
            ->withQueryString();

        $angkatanList = Student::select('angkatan')->distinct()->orderByDesc('angkatan')->pluck('angkatan');

        return view('admin.students.index', compact('students', 'registeredNpms', 'angkatanList'));
    }

    public function create()
    {
        return view('admin.students.form', ['student' => new Student(['status' => 'active'])]);
    }

    public function store(Request $request)
    {
        $student = Student::create($this->validated($request));

        return redirect()->route('admin.students.index')
            ->with('success', "Mahasiswa {$student->nama} ({$student->npm}) ditambahkan ke master TRPL.");
    }

    public function edit(Student $student)
    {
        return view('admin.students.form', compact('student'));
    }

    public function update(Request $request, Student $student)
    {
        $data = $this->validated($request, $student);

        if ($data['npm'] !== $student->npm && User::where('npm', $student->npm)->exists()) {
            return back()->withInput()->withErrors(['npm' => 'NPM ini sudah dipakai akun aktif sehingga tidak dapat diubah.']);
        }

        $student->update($data);

        return redirect()->route('admin.students.index')
            ->with('success', "Data {$student->nama} berhasil diperbarui.");
    }

    public function destroy(Student $student)
    {
        if (User::where('npm', $student->npm)->exists()) {
            return back()->with('error', "NPM {$student->npm} sudah dipakai akun aktif. Hapus akun penggunanya terlebih dahulu.");
        }

        $student->delete();

        return back()->with('success', 'Data mahasiswa dihapus dari master TRPL.');
    }

    /**
     * Import a CSV with columns: npm, nama, angkatan, kelas[, status].
     */
    public function import(Request $request)
    {
        $request->validate([
            'file' => 'required|file|mimes:csv,txt|max:2048',
        ], [], ['file' => 'file CSV']);

        $path = $request->file('file')->getRealPath();
        $delimiter = $this->detectDelimiter($path);

        $handle = fopen($path, 'r');
        $created = $updated = $skipped = 0;
        $line = 0;

        while (($row = fgetcsv($handle, 0, $delimiter)) !== false) {
            $line++;
            $row = array_map(fn ($v) => trim((string) $v, " \t\n\r\0\x0B\xEF\xBB\xBF"), $row);

            // Skip header row
            if ($line === 1 && strtolower($row[0] ?? '') === 'npm') {
                continue;
            }

            if (count($row) < 4 || $row[0] === '' || $row[1] === '' || $row[2] === '' || $row[3] === '') {
                $skipped++;
                continue;
            }

            $status = in_array($row[4] ?? '', ['active', 'inactive', 'graduated'], true) ? $row[4] : 'active';

            $student = Student::updateOrCreate(
                ['npm' => $row[0]],
                ['nama' => $row[1], 'angkatan' => $row[2], 'kelas' => $row[3], 'status' => $status],
            );

            $student->wasRecentlyCreated ? $created++ : $updated++;
        }

        fclose($handle);

        return back()->with('success', "Impor selesai: {$created} baru, {$updated} diperbarui, {$skipped} baris dilewati.");
    }

    private function detectDelimiter(string $path): string
    {
        $handle = fopen($path, 'r');
        $first = (string) fgets($handle);
        fclose($handle);

        return substr_count($first, ';') > substr_count($first, ',') ? ';' : ',';
    }

    private function validated(Request $request, ?Student $student = null): array
    {
        return $request->validate([
            'npm' => ['required', 'string', 'max:20', Rule::unique('students', 'npm')->ignore($student)],
            'nama' => 'required|string|max:255',
            'angkatan' => 'required|digits:4',
            'kelas' => 'required|string|max:50',
            'status' => 'required|in:active,inactive,graduated',
        ]);
    }
}
