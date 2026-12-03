<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Student;
use App\Models\Competition;
use App\Models\Team;
use App\Models\TeamMember;
use App\Models\UserSkill;
use App\Models\UserPortfolio;
use App\Models\UserCertificate;
use App\Models\Notification;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // 1. Seed Master Mahasiswa TRPL (students table)
        $students = [
            ['npm' => '2115061099', 'nama' => 'Administrator TRPL', 'angkatan' => '2021', 'kelas' => 'Staff', 'status' => 'active'],
            ['npm' => '2215061001', 'nama' => 'Budi Santoso', 'angkatan' => '2022', 'kelas' => 'TRPL-A', 'status' => 'active'],
            ['npm' => '2215061002', 'nama' => 'Siti Aminah', 'angkatan' => '2022', 'kelas' => 'TRPL-A', 'status' => 'active'],
            ['npm' => '2215061003', 'nama' => 'Fajar Nugraha', 'angkatan' => '2022', 'kelas' => 'TRPL-B', 'status' => 'active'],
            ['npm' => '2315061010', 'nama' => 'Anisa Rahmawati', 'angkatan' => '2023', 'kelas' => 'TRPL-A', 'status' => 'active'],
            ['npm' => '2315061011', 'nama' => 'Rizky Pratama', 'angkatan' => '2023', 'kelas' => 'TRPL-B', 'status' => 'active'],
            ['npm' => '2415061001', 'nama' => 'Dimas Setiawan', 'angkatan' => '2024', 'kelas' => 'TRPL-A', 'status' => 'active'],
        ];

        foreach ($students as $s) {
            Student::updateOrCreate(['npm' => $s['npm']], $s);
        }

        $this->call(StudentSeeder::class);

        // 2. Seed Users (Admin & Mahasiswa TRPL)
        $admin = User::updateOrCreate(
            ['email' => 'admin@trpl.ac.id'],
            [
                'npm' => '2115061099',
                'name' => 'Administrator TRPL',
                'password' => Hash::make('password123'),
                'role' => 'admin',
                'is_verified' => true,
                'angkatan' => '2021',
                'kelas' => 'Koordinator Kemahasiswaan',
                'bio' => 'Administrator resmi kemahasiswaan & kompetisi TRPL.',
            ]
        );

        $budi = User::updateOrCreate(
            ['email' => 'budi.santoso@mhs.trpl.ac.id'],
            [
                'npm' => '2215061001',
                'name' => 'Budi Santoso',
                'password' => Hash::make('password123'),
                'role' => 'user',
                'is_verified' => true,
                'angkatan' => '2022',
                'kelas' => 'TRPL-A',
                'bio' => 'Fullstack Mobile Developer berfokus pada Flutter & Go. Senang berkompetisi di Gemastik dan Hackathon.',
                'github_url' => 'https://github.com/budisantoso',
                'linkedin_url' => 'https://linkedin.com/in/budisantoso',
            ]
        );

        $siti = User::updateOrCreate(
            ['email' => 'siti.aminah@mhs.trpl.ac.id'],
            [
                'npm' => '2215061002',
                'name' => 'Siti Aminah',
                'password' => Hash::make('password123'),
                'role' => 'user',
                'is_verified' => true,
                'angkatan' => '2022',
                'kelas' => 'TRPL-A',
                'bio' => 'Product Designer & UI/UX Specialist. Berpengalaman merancang user flow dan design system modern.',
                'github_url' => 'https://github.com/sitiaminah',
                'linkedin_url' => 'https://linkedin.com/in/sitiaminah',
            ]
        );

        $fajar = User::updateOrCreate(
            ['email' => 'fajar.nugraha@mhs.trpl.ac.id'],
            [
                'npm' => '2215061003',
                'name' => 'Fajar Nugraha',
                'password' => Hash::make('password123'),
                'role' => 'user',
                'is_verified' => true,
                'angkatan' => '2022',
                'kelas' => 'TRPL-B',
                'bio' => 'Backend & Cloud Enthusiast. Menguasai arsitektur microservices, Docker, Go, dan Node.js.',
                'github_url' => 'https://github.com/fajarnugraha',
            ]
        );

        $anisa = User::updateOrCreate(
            ['email' => 'anisa.rahma@mhs.trpl.ac.id'],
            [
                'npm' => '2315061010',
                'name' => 'Anisa Rahmawati',
                'password' => Hash::make('password123'),
                'role' => 'user',
                'is_verified' => true,
                'angkatan' => '2023',
                'kelas' => 'TRPL-A',
                'bio' => 'AI & Data Science Student. Antusias pada Computer Vision, LLM prompt engineering, dan predictive analytics.',
                'github_url' => 'https://github.com/anisarahma',
            ]
        );

        // 3. Seed Skills
        $budiSkills = [
            ['name' => 'Flutter', 'level' => 'Advanced'],
            ['name' => 'Dart', 'level' => 'Advanced'],
            ['name' => 'Firebase', 'level' => 'Intermediate'],
            ['name' => 'UI/UX Design', 'level' => 'Intermediate'],
        ];
        foreach ($budiSkills as $sk) {
            UserSkill::updateOrCreate(['user_id' => $budi->id, 'name' => $sk['name']], $sk);
        }

        $sitiSkills = [
            ['name' => 'UI/UX Design', 'level' => 'Advanced'],
            ['name' => 'Figma', 'level' => 'Advanced'],
            ['name' => 'Business Analyst', 'level' => 'Intermediate'],
        ];
        foreach ($sitiSkills as $sk) {
            UserSkill::updateOrCreate(['user_id' => $siti->id, 'name' => $sk['name']], $sk);
        }

        // 4. Seed Competitions (Official)
        $comp1 = Competition::updateOrCreate(
            ['title' => 'GEMASTIK XVIII 2026 - Pengembangan Perangkat Lunak'],
            [
                'organizer' => 'BPTI Kemendikbudristek',
                'description' => 'Kompetisi tahunan nasional mahasiswa bidang TIK divisi Software Development tingkat nasional.',
                'category' => 'Software Development',
                'level' => 'Nasional',
                'start_date' => now()->subDays(10),
                'deadline' => now()->addDays(35),
                'event_date' => now()->addDays(60),
                'prize' => 'Total Rp 75.000.000 + Medali & Sertifikat',
                'requirements' => '1. Mahasiswa aktif TRPL jenjang D4/S1 terdaftar di PDDIKTI.\n2. Tim beranggotakan 3 orang.\n3. Melampirkan proposal dan video demo.',
                'registration_url' => 'https://gemastik.kemdikbud.go.id',
                'status' => 'Pendaftaran dibuka',
                'created_by' => $admin->id,
            ]
        );

        $comp2 = Competition::updateOrCreate(
            ['title' => 'KMIPN VII 2026 - Cipta Inovasi Bidang TIK'],
            [
                'organizer' => 'Badan Koordinasi Kemahasiswaan Politeknik',
                'description' => 'Kompetisi Mahasiswa Informatika Politeknik Nasional kategori Cipta Inovasi dan IoT.',
                'category' => 'IoT & Hardware',
                'level' => 'Nasional',
                'start_date' => now()->subDays(5),
                'deadline' => now()->addDays(28),
                'event_date' => now()->addDays(50),
                'prize' => 'Total Rp 50.000.000 + Piala Bergilir',
                'requirements' => '1. Mahasiswa politeknik / vokasi TRPL aktif.\n2. Prototipe alat berfungsi optimal.',
                'registration_url' => 'https://kmipn.politeknik.or.id',
                'status' => 'Pendaftaran dibuka',
                'created_by' => $admin->id,
            ]
        );

        // 5. Seed Teams
        $team = Team::updateOrCreate(
            ['name' => 'Garuda Dev TRPL'],
            [
                'leader_id' => $budi->id,
                'competition_id' => $comp1->id,
                'competition_name' => $comp1->title,
                'category' => 'Software Development',
                'description' => 'Fokus mengembangkan sistem AI & Mobile untuk deteksi otomatis hama tanaman padi.',
                'target_goal' => 'Target Juara 1 Gemastik Software Development 2026',
                'project_concept' => 'Platform agrikultur cerdas terintegrasi sensor IoT dan Computer Vision di Edge Device.',
                'max_members' => 3,
                'roles_needed' => ['UI/UX Designer', 'Backend Developer'],
                'skills_needed' => ['Figma', 'UI/UX Design', 'Go', 'Docker'],
                'registration_deadline' => now()->addDays(30),
                'status' => 'Mencari anggota',
            ]
        );

        TeamMember::firstOrCreate([
            'team_id' => $team->id,
            'user_id' => $budi->id,
        ], [
            'role' => 'Ketua Tim / Mobile Developer',
            'joined_at' => now(),
        ]);

        $team2 = Team::updateOrCreate(
            ['name' => 'Aurora Studio'],
            [
                'leader_id' => $siti->id,
                'competition_id' => $comp2->id,
                'competition_name' => $comp2->title,
                'category' => 'UI/UX Design',
                'description' => 'Tim perancangan pengalaman pengguna untuk studi kasus ketahanan pangan dan logistik petani.',
                'target_goal' => 'Masuk final KMIPN VII',
                'project_concept' => 'Platform supply-chain mikro yang menghubungkan warung makan dengan petani lokal.',
                'max_members' => 3,
                'roles_needed' => ['Business/Presenter', 'IoT Developer'],
                'skills_needed' => ['Business Analyst', 'Figma', 'IoT'],
                'registration_deadline' => now()->addDays(20),
                'status' => 'Mencari anggota',
            ]
        );

        TeamMember::firstOrCreate([
            'team_id' => $team2->id,
            'user_id' => $siti->id,
        ], [
            'role' => 'Ketua Tim / UI/UX Designer',
            'joined_at' => now(),
        ]);

        TeamMember::firstOrCreate([
            'team_id' => $team->id,
            'user_id' => $fajar->id,
        ], [
            'role' => 'Backend Developer',
            'joined_at' => now(),
        ]);
        $team->refreshRecruitmentStatus();

        // 6. Seed Notification
        Notification::firstOrCreate([
            'user_id' => $budi->id,
            'title' => 'Selamat Datang di Skull Link',
        ], [
            'body' => 'Akun mahasiswa TRPL Anda telah terverifikasi. Silakan eksplorasi tim dan lomba yang tersedia.',
            'type' => 'announcement',
            'is_read' => false,
        ]);
    }
}
