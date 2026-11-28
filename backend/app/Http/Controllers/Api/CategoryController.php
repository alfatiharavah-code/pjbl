<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;

class CategoryController extends Controller
{
    /**
     * Competition categories in display order (public, used for filters and forms).
     */
    public function __invoke()
    {
        return response()->json([
            'success' => true,
            'data' => Category::ordered()->get(['id', 'name', 'description']),
        ]);
    }
}
