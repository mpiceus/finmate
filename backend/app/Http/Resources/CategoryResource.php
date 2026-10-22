<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CategoryResource extends JsonResource
{
    public static $wrap = null;

    public function toArray(Request $request): array
    {
        return [
            'category_id' => $this->category_id,
            'category_name' => $this->category_name,
            'category_type' => $this->category_type,
            'icon' => $this->icon,
            'need_type' => $this->need_type,
            'status' => $this->status,
            'parent_category_id' => $this->parent_category_id,
            'is_available_for_transactions' => (bool) $this->is_available_for_transactions,
            'children' => $this->when(
                $this->relationLoaded('children'),
                fn () => self::collection($this->children)->resolve(),
            ),
        ];
    }
}
