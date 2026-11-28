<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Competition;
use App\Models\Team;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CategoryTest extends TestCase
{
    use RefreshDatabase;

    private function admin(): User
    {
        return User::factory()->create(['role' => 'admin']);
    }

    private function competition(string $category): Competition
    {
        return Competition::create([
            'title' => 'Lomba ' . $category, 'organizer' => 'BPTI', 'description' => 'Lomba', 'category' => $category,
            'level' => 'Nasional', 'deadline' => now()->addDays(10), 'status' => 'Pendaftaran dibuka',
        ]);
    }

    public function test_default_categories_are_seeded_by_the_migration(): void
    {
        $this->assertSame(10, Category::count());
        $this->getJson('/api/categories')->assertOk()->assertJsonPath('data.0.name', 'Software Development');
    }

    public function test_admin_pages_render(): void
    {
        $this->actingAs($this->admin());
        $this->get('/admin/categories')->assertOk()->assertSee('Kategori lomba');
        $this->get('/admin/categories/' . Category::first()->id . '/edit')->assertOk();
    }

    public function test_admin_adds_a_category_and_duplicates_are_rejected(): void
    {
        $this->actingAs($this->admin());

        $this->post('/admin/categories', ['name' => 'Game Development'])->assertSessionHas('success');
        $this->assertDatabaseHas('categories', ['name' => 'Game Development']);

        $this->post('/admin/categories', ['name' => 'Game Development'])->assertSessionHasErrors('name');
    }

    public function test_renaming_updates_competitions_and_teams(): void
    {
        $category = Category::where('name', 'Mobile Apps')->first();
        $this->competition('Mobile Apps');
        $leader = User::factory()->create();
        Team::create(['leader_id' => $leader->id, 'name' => 'Tim', 'max_members' => 3, 'category' => 'Mobile Apps']);

        $this->actingAs($this->admin())
            ->put("/admin/categories/{$category->id}", ['name' => 'Mobile Development', 'sort_order' => 5])
            ->assertRedirect('/admin/categories');

        $this->assertDatabaseHas('competitions', ['category' => 'Mobile Development']);
        $this->assertDatabaseHas('teams', ['category' => 'Mobile Development']);
        $this->assertDatabaseMissing('competitions', ['category' => 'Mobile Apps']);
    }

    public function test_used_category_cannot_be_deleted_but_unused_one_can(): void
    {
        $used = Category::where('name', 'UI/UX Design')->first();
        $unused = Category::where('name', 'Karya Ilmiah / Paper')->first();
        $this->competition('UI/UX Design');

        $this->actingAs($this->admin());
        $this->delete("/admin/categories/{$used->id}")->assertSessionHas('error');
        $this->assertDatabaseHas('categories', ['id' => $used->id]);

        $this->delete("/admin/categories/{$unused->id}")->assertSessionHas('success');
        $this->assertDatabaseMissing('categories', ['id' => $unused->id]);
    }

    public function test_moving_a_category_swaps_its_position(): void
    {
        [$first, $second] = Category::ordered()->take(2)->get();

        $this->actingAs($this->admin())->patch("/admin/categories/{$second->id}/move/up");

        $this->assertSame([$second->name, $first->name], array_slice(Category::names(), 0, 2));
    }

    private function competitionPayload(array $overrides = []): array
    {
        return $overrides + [
            'title' => 'Lomba Baru', 'organizer' => 'Kampus', 'description' => 'Deskripsi',
            'level' => 'Nasional', 'deadline' => now()->addDays(5)->toDateString(), 'status' => 'Pendaftaran dibuka',
        ];
    }

    public function test_other_option_saves_a_custom_category_and_adds_it_to_the_list(): void
    {
        $this->actingAs($this->admin())
            ->post('/admin/competitions', $this->competitionPayload([
                'category' => Category::OTHER, 'custom_category' => '  Game   Development ',
            ]))
            ->assertRedirect('/admin/competitions');

        $this->assertDatabaseHas('competitions', ['title' => 'Lomba Baru', 'category' => 'Game Development']);
        $this->assertSame('Game Development', Category::names()[count(Category::names()) - 1]);
    }

    public function test_other_option_reuses_an_existing_category_case_insensitively(): void
    {
        $before = Category::count();

        $this->actingAs($this->admin())->post('/admin/competitions', $this->competitionPayload([
            'category' => Category::OTHER, 'custom_category' => 'mobile apps',
        ]));

        $this->assertSame($before, Category::count());
        $this->assertDatabaseHas('competitions', ['category' => 'Mobile Apps']);
    }

    public function test_other_option_requires_the_custom_text(): void
    {
        $this->actingAs($this->admin())
            ->post('/admin/competitions', $this->competitionPayload(['category' => Category::OTHER, 'custom_category' => '']))
            ->assertSessionHasErrors('custom_category');
    }

    public function test_competition_form_only_accepts_existing_categories(): void
    {
        $this->actingAs($this->admin())->post('/admin/competitions', [
            'title' => 'X', 'organizer' => 'Y', 'description' => 'Z', 'category' => 'Kategori Asal',
            'level' => 'Nasional', 'deadline' => now()->addDays(5)->toDateString(), 'status' => 'Pendaftaran dibuka',
        ])->assertSessionHasErrors('category');
    }
}
