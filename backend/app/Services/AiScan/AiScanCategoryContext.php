<?php

namespace App\Services\AiScan;

use App\Models\Category;
use App\Models\User;
use App\Services\CategoryAvailabilityService;
use DateTimeZone;
use Illuminate\Database\Eloquent\Collection;

class AiScanCategoryContext
{
    private const MAX_CATEGORIES = 100;

    private const MAX_BYTES = 32_768;

    public function __construct(private readonly CategoryAvailabilityService $availability) {}

    /** @return array{json: string, keys: array<string, array{id: int, type: string}>, limited: bool} */
    public function build(User $user): array
    {
        $timezone = config('finmate.business_timezone');
        $context = [
            'locale' => 'vi-VN',
            'timezone' => is_string($timezone) && strlen($timezone) <= 64
                && in_array($timezone, DateTimeZone::listIdentifiers(DateTimeZone::ALL_WITH_BC), true)
                ? $timezone : 'UTC',
            'categories' => [],
        ];
        $keys = [];
        $nodes = $this->ownedNodes($user);
        $userName = mb_strtolower(trim((string) $user->full_name), 'UTF-8');

        foreach ($nodes as $category) {
            if (! in_array($category->category_type, ['INCOME', 'EXPENSE'], true)) {
                continue;
            }

            $parents = $this->availability->activeParentPath((int) $category->getKey(), $nodes);
            if ($parents === null) {
                continue;
            }

            $label = $this->label($category);
            $path = array_map($this->label(...), $parents);
            if (count($keys) === self::MAX_CATEGORIES || count($path) > 8
                || array_filter([$label, ...$path], fn (string $name): bool => ! $this->canSendLabel($name, $userName))) {
                return $this->emptyContext($context);
            }

            $key = bin2hex(random_bytes(16));
            $entry = ['key' => $key, 'label' => $label, 'type' => $category->category_type];
            if ($path !== []) {
                $entry['parent_path'] = $path;
            }
            $context['categories'][] = $entry;
            $keys[$key] = ['id' => (int) $category->getKey(), 'type' => $category->category_type];
        }

        $json = $this->encode($context);

        return strlen($json) <= self::MAX_BYTES
            ? ['json' => $json, 'keys' => $keys, 'limited' => false]
            : $this->emptyContext($context);
    }

    /** @param array{id: int, type: string} $entry */
    public function resolve(User $user, array $entry, string $type): ?Category
    {
        if ($entry['type'] !== $type || ! in_array($type, ['INCOME', 'EXPENSE'], true)) {
            return null;
        }

        $nodes = $this->ownedNodes($user);
        $category = $nodes->get($entry['id']);

        return $category?->category_type === $type && $this->availability->activeParentPath($entry['id'], $nodes) !== null
            ? $category : null;
    }

    /** @return Collection<int, Category> */
    private function ownedNodes(User $user): Collection
    {
        return $this->loadCategories($user)
            ->filter(fn (Category $category): bool => (int) $category->user_id === (int) $user->getKey())
            ->keyBy('category_id');
    }

    /** @return Collection<int, Category> */
    protected function loadCategories(User $user): Collection
    {
        return $user->categories()->get([
            'category_id', 'user_id', 'category_name', 'category_type', 'status', 'parent_category_id',
        ]);
    }

    private function label(Category $category): string
    {
        return preg_replace('/\A\s+|\s+\z/u', '', (string) $category->category_name) ?? '';
    }

    private function canSendLabel(string $label, string $userName): bool
    {
        return $label !== '' && mb_strlen($label, 'UTF-8') <= 120
            && mb_strtolower($label, 'UTF-8') !== $userName
            && ! preg_match('/[\p{Cc}\p{Cf}\p{Zl}\p{Zp}]|[\w.+-]+@[\w.-]+\.[a-z]{2,}|\d(?:[\s.-]?\d){7,}/iu', $label);
    }

    private function emptyContext(array $context): array
    {
        $context['categories'] = [];

        return ['json' => $this->encode($context), 'keys' => [], 'limited' => true];
    }

    private function encode(array $context): string
    {
        return json_encode($context, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    }
}
