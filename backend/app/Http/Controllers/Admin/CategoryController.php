<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Competition;
use App\Models\Team;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class CategoryController extends Controller
{
    public function index()
    {
        $competitionCounts = Competition::selectRaw('category, count(*) as total')->groupBy('category')->pluck('total', 'category');
        $teamCounts = Team::selectRaw('category, count(*) as total')->whereNotNull('category')->groupBy('category')->pluck('total', 'category');

        return view('admin.categories.index', [
            'categories' => Category::ordered()->get(),
            'competitionCounts' => $competitionCounts,
            'teamCounts' => $teamCounts,
            'nextOrder' => (Category::max('sort_order') ?? 0) + 10,
        ]);
    }

    public function store(Request $request)
    {
        $category = Category::create($this->validated($request));

        return back()->with('success', "Kategori \"{$category->name}\" ditambahkan.");
    }

    public function edit(Category $category)
    {
        return view('admin.categories.form', [
            'category' => $category,
            'competitionCount' => $category->competitionsCount(),
            'teamCount' => $category->teamsCount(),
        ]);
    }

    public function update(Request $request, Category $category)
    {
        $data = $this->validated($request, $category);
        $oldName = $category->name;

        $category->renameTo($data['name'], collect($data)->except('name')->all());

        $message = $oldName !== $category->name
            ? "Kategori \"{$oldName}\" diganti menjadi \"{$category->name}\". Lomba dan tim yang memakainya ikut diperbarui."
            : "Kategori \"{$category->name}\" diperbarui.";

        return redirect()->route('admin.categories.index')->with('success', $message);
    }

    public function destroy(Category $category)
    {
        if ($category->isInUse()) {
            return back()->with('error', "Kategori \"{$category->name}\" masih dipakai lomba atau tim. Pindahkan dulu ke kategori lain atau ganti namanya.");
        }

        $category->delete();

        return back()->with('success', "Kategori \"{$category->name}\" dihapus.");
    }

    /**
     * Move a category one step up or down in the display order.
     */
    public function move(Category $category, string $direction)
    {
        $ordered = Category::ordered()->get()->values();
        $index = $ordered->search(fn ($c) => $c->id === $category->id);
        $swapWith = $ordered->get($direction === 'up' ? $index - 1 : $index + 1);

        if ($swapWith) {
            // Normalise the order first so equal values cannot block a swap.
            $ordered->each(fn ($c, $i) => $c->sort_order !== ($i + 1) * 10 && $c->update(['sort_order' => ($i + 1) * 10]));
            $current = $category->fresh()->sort_order;
            $category->update(['sort_order' => $swapWith->fresh()->sort_order]);
            $swapWith->update(['sort_order' => $current]);
        }

        return back();
    }

    private function validated(Request $request, ?Category $category = null): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100', Rule::unique('categories', 'name')->ignore($category)],
            'description' => 'nullable|string|max:255',
            'sort_order' => 'nullable|integer|min:0|max:65000',
        ], [], ['name' => 'nama kategori', 'description' => 'deskripsi', 'sort_order' => 'urutan']);

        $data['name'] = trim($data['name']);
        $data['sort_order'] ??= $category?->sort_order ?? ((Category::max('sort_order') ?? 0) + 10);

        return $data;
    }
}
