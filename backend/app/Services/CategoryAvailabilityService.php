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
                $this->isAvailableInMap($category->category_id, $nodes),
            );
        });
    }

    public function isAvailableForTransactions(Category $category): bool
    {
        $nodes = Category::query()
            ->where('user_id', $category->user_id)
            ->get(['category_id', 'parent_category_id', 'status'])
            ->keyBy('category_id');

        return $this->isAvailableInMap($category->category_id, $nodes);
    }

    private function isAvailableInMap(int $categoryId, Collection $nodes): bool
    {
        $visited = [];
        $currentId = $categoryId;

        while ($currentId !== null) {
            if (isset($visited[$currentId])) {
                return false;
            }
            $visited[$currentId] = true;

            /** @var Category|null $node */
            $node = $nodes->get($currentId);
            if ($node === null || $node->status !== 'ACTIVE') {
                return false;
            }
            $currentId = $node->parent_category_id;
        }

        return true;
    }
}
