<?php

namespace App\Services;

use App\Models\Category;
use App\Models\User;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class CategoryService
{
    public function create(User $user, array $data): Category
    {
        return DB::transaction(function () use ($user, $data): Category {
            $this->lockUser($user->user_id);
            $this->validateNeedType($data['category_type'], $data['need_type'] ?? null);
            $this->validateParent($user->user_id, $data['category_type'], $data['parent_category_id'] ?? null);

            return Category::query()->create([
                ...Arr::only($data, ['category_name', 'category_type', 'icon', 'need_type', 'parent_category_id']),
                'user_id' => $user->user_id,
                'need_type' => $data['need_type'] ?? null,
                'parent_category_id' => $data['parent_category_id'] ?? null,
                'status' => 'ACTIVE',
            ]);
        });
    }

    public function update(Category $category, array $data): Category
    {
        return DB::transaction(function () use ($category, $data): Category {
            $this->lockUser($category->user_id);
            $category->refresh();

            if (array_key_exists('need_type', $data)) {
                $this->validateNeedType($category->category_type, $data['need_type']);
            }

            if (array_key_exists('parent_category_id', $data)) {
                $this->validateParent(
                    $category->user_id,
                    $category->category_type,
                    $data['parent_category_id'],
                    $category->category_id,
                );
            }

            $category->update(Arr::only($data, [
                'category_name',
                'icon',
                'need_type',
                'parent_category_id',
                'status',
            ]));

            return $category->fresh();
        });
    }

    public function deactivate(Category $category): void
    {
        $category->update(['status' => 'INACTIVE']);
    }

    private function validateNeedType(string $categoryType, ?string $needType): void
    {
        if ($categoryType === 'INCOME' && $needType !== null) {
            throw ValidationException::withMessages([
                'need_type' => ['need_type chỉ áp dụng cho danh mục EXPENSE.'],
            ]);
        }
    }

    private function validateParent(int $userId, string $categoryType, ?int $parentId, ?int $categoryId = null): void
    {
        if ($parentId === null) {
            return;
        }

        if ($categoryId !== null && $parentId === $categoryId) {
            throw ValidationException::withMessages(['parent_category_id' => ['Danh mục không thể là cha của chính nó.']]);
        }

        $parent = Category::query()
            ->where('user_id', $userId)
            ->whereKey($parentId)
            ->first();

        if ($parent === null) {
            throw ValidationException::withMessages(['parent_category_id' => ['Danh mục cha không hợp lệ.']]);
        }

        if ($parent->category_type !== $categoryType) {
            throw ValidationException::withMessages(['parent_category_id' => ['Danh mục cha phải cùng loại INCOME hoặc EXPENSE.']]);
        }

        if ($categoryId === null) {
            return;
        }

        $visited = [];
        $cursor = $parent;
        while ($cursor !== null) {
            if ($cursor->category_id === $categoryId || isset($visited[$cursor->category_id])) {
                throw ValidationException::withMessages(['parent_category_id' => ['Quan hệ cha/con tạo thành chu trình.']]);
            }
            $visited[$cursor->category_id] = true;
            $cursor = $cursor->parent_category_id === null
                ? null
                : Category::query()->where('user_id', $userId)->whereKey($cursor->parent_category_id)->first();
        }
    }

    private function lockUser(int $userId): void
    {
        DB::select('SELECT pg_advisory_xact_lock(?)', [$userId]);
    }
}
