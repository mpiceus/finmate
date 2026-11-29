<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Category\IndexCategoryRequest;
use App\Http\Requests\Category\StoreCategoryRequest;
use App\Http\Requests\Category\UpdateCategoryRequest;
use App\Http\Resources\CategoryResource;
use App\Models\Category;
use App\Services\CategoryAvailabilityService;
use App\Services\CategoryService;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class CategoryController extends Controller
{
    public function index(IndexCategoryRequest $request, CategoryAvailabilityService $availability): JsonResponse
    {
        $validated = $request->validated();
        $query = Category::query()
            ->where('user_id', $request->user()->user_id)
            ->when($validated['type'] ?? null, fn ($query, $type) => $query->where('category_type', $type))
            ->when($validated['status'] ?? null, fn ($query, $status) => $query->where('status', $status))
            ->when(array_key_exists('parent_id', $validated), function ($query) use ($validated): void {
                $validated['parent_id'] === null
                    ? $query->whereNull('parent_category_id')
                    : $query->where('parent_category_id', $validated['parent_id']);
            })
            ->orderBy($validated['sort'] ?? 'category_name', $validated['direction'] ?? 'asc')
            ->orderBy('category_id');

        if (($validated['tree'] ?? false) === true) {
            $categories = $availability->attach($query->get(), $request->user()->user_id);
            $roots = $this->buildTree($categories);

            return response()->json([
                'success' => true,
                'data' => ['categories' => $roots->map(fn (Category $category) => CategoryResource::make($category)->resolve())->values()],
                'message' => 'Lấy cây danh mục thành công',
            ]);
        }

        $paginator = $query->paginate($validated['per_page'] ?? 15)->withQueryString();
        $categories = $availability->attach($paginator->getCollection(), $request->user()->user_id);

        return response()->json([
            'success' => true,
            'data' => [
                'categories' => $categories->map(fn (Category $category) => CategoryResource::make($category)->resolve())->values(),
                'pagination' => [
                    'current_page' => $paginator->currentPage(),
                    'per_page' => $paginator->perPage(),
                    'total' => $paginator->total(),
                    'last_page' => $paginator->lastPage(),
                ],
            ],
            'message' => 'Lấy danh sách danh mục thành công',
        ]);
    }

    public function show(Request $request, int $category, CategoryAvailabilityService $availability): JsonResponse
    {
        $model = $this->ownedCategory($request, $category);
        $availability->attach(new Collection([$model]), $request->user()->user_id);

        return $this->categoryResponse($model, 'Lấy danh mục thành công');
    }

    public function store(StoreCategoryRequest $request, CategoryService $categories, CategoryAvailabilityService $availability): JsonResponse
    {
        $category = $categories->create($request->user(), $request->validated());
        $availability->attach(new Collection([$category]), $request->user()->user_id);

        return $this->categoryResponse($category, 'Tạo danh mục thành công', Response::HTTP_CREATED);
    }

    public function update(UpdateCategoryRequest $request, int $category, CategoryService $categories, CategoryAvailabilityService $availability): JsonResponse
    {
        $model = $this->ownedCategory($request, $category);
        $updated = $categories->update($model, $request->validated());
        $availability->attach(new Collection([$updated]), $request->user()->user_id);

        return $this->categoryResponse($updated, 'Cập nhật danh mục thành công');
    }

    public function destroy(Request $request, int $category, CategoryService $categories): Response
    {
        $categories->deactivate($this->ownedCategory($request, $category));

        return response()->noContent();
    }

    private function ownedCategory(Request $request, int $categoryId): Category
    {
        return Category::query()
            ->where('user_id', $request->user()->user_id)
            ->whereKey($categoryId)
            ->firstOrFail();
    }

    /** @param Collection<int, Category> $categories */
    private function buildTree(Collection $categories): Collection
    {
        $byId = $categories->keyBy('category_id');
        $children = $categories->groupBy(fn (Category $category) => $category->parent_category_id ?? 0);

        $attach = function (Category $category) use (&$attach, $children): Category {
            $category->setRelation(
                'children',
                ($children->get($category->category_id) ?? new Collection)->map($attach)->values(),
            );

            return $category;
        };

        return $categories
            ->filter(fn (Category $category) => $category->parent_category_id === null || ! $byId->has($category->parent_category_id))
            ->map($attach)
            ->values();
    }

    private function categoryResponse(Category $category, string $message, int $status = Response::HTTP_OK): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => ['category' => CategoryResource::make($category)->resolve()],
            'message' => $message,
        ], $status);
    }
}
