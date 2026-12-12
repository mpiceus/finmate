<?php

namespace App\Services;

use App\Models\Category;
use Illuminate\Database\Eloquent\Collection;

class CategoryAvailabilityService
{
    /**
     * @param  Collection<int, Category>  $categories
     */
    public function attach(Collection $categories, int $userId): Collection
    {
        $nodes = Category::query()
            ->where('user_id', $userId)
            ->get(['category_id', 'parent_category_id', 'status'])
            ->keyBy('category_id');

        return $categories->each(function (Category $category) use ($nodes): void {
            $category->setAttribute(
                'is_available_for_transactions',
                $this->activeParentPath($category->category_id, $nodes) !== null,
            );
        });
    }

    public function isAvailableForTransactions(Category $category): bool
    {
        $nodes = Category::query()
            ->where('user_id', $category->user_id)
            ->get(['category_id', 'parent_category_id', 'status'])
            ->keyBy('category_id');

        return $this->activeParentPath($category->category_id, $nodes) !== null;
    }

    /**
     * @param  Collection<int, Category>  $nodes  Categories keyed by ID and scoped to one user.
     * @return list<Category>|null Ancestors from root to immediate parent, or null for an unavailable category.
     */
    public function activeParentPath(int $categoryId, Collection $nodes): ?array
    {
        $path = [];
        $visited = [];
        $currentId = $categoryId;

        while ($currentId !== null) {
            if (isset($visited[$currentId])) {
                return null;
            }
            $visited[$currentId] = true;

            $node = $nodes->get($currentId);
            if ($node === null || $node->status !== 'ACTIVE') {
                return null;
            }
            if ($currentId !== $categoryId) {
                $path[] = $node;
            }
            $currentId = $node->parent_category_id === null ? null : (int) $node->parent_category_id;
        }

        return array_reverse($path);
    }
}
