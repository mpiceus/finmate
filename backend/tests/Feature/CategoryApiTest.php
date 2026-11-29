<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class CategoryApiTest extends TestCase
{
    use DatabaseTransactions;

    public function test_user_can_create_list_filter_view_and_render_category_tree(): void
    {
        [$user, $token] = $this->userWithToken();

        $parentResponse = $this->withToken($token)->postJson('/api/v1/categories', [
            'category_name' => ' Nhà ở ',
            'category_type' => 'EXPENSE',
            'icon' => ' home ',
            'need_type' => 'REQUIRED',
        ])->assertCreated()
            ->assertJsonPath('data.category.category_name', 'Nhà ở')
            ->assertJsonPath('data.category.need_type', 'REQUIRED')
            ->assertJsonPath('data.category.is_available_for_transactions', true)
            ->assertJsonMissingPath('data.category.user_id');
        $parentId = $parentResponse->json('data.category.category_id');

        $this->app['auth']->forgetGuards();
        $childResponse = $this->withToken($token)->postJson('/api/v1/categories', [
            'category_name' => 'Tiền thuê nhà',
            'category_type' => 'EXPENSE',
            'need_type' => 'ESSENTIAL',
            'parent_category_id' => $parentId,
        ])->assertCreated()->assertJsonPath('data.category.parent_category_id', $parentId);
        $childId = $childResponse->json('data.category.category_id');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/categories?type=EXPENSE&status=ACTIVE&parent_id={$parentId}&per_page=1")
            ->assertOk()
            ->assertJsonCount(1, 'data.categories')
            ->assertJsonPath('data.categories.0.category_id', $childId)
            ->assertJsonPath('data.pagination.total', 1);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/categories?type=EXPENSE&tree=true')
            ->assertOk()
            ->assertJsonPath('data.categories.0.category_id', $parentId)
            ->assertJsonPath('data.categories.0.children.0.category_id', $childId);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/categories/{$childId}")
            ->assertOk()
            ->assertJsonPath('data.category.category_id', $childId);

        $this->assertDatabaseHas('categories', ['category_id' => $parentId, 'user_id' => $user->user_id]);
    }

    public function test_income_rejects_need_type_and_category_type_is_immutable(): void
    {
        [$user, $token] = $this->userWithToken();

        $this->withToken($token)->postJson('/api/v1/categories', [
            'category_name' => 'Salary',
            'category_type' => 'INCOME',
            'need_type' => 'WANT',
        ])->assertUnprocessable()->assertJsonValidationErrors(['need_type']);

        $income = $this->category($user, ['category_name' => 'Salary', 'category_type' => 'INCOME']);
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/categories/{$income->category_id}", ['need_type' => 'ESSENTIAL'])
            ->assertUnprocessable()->assertJsonValidationErrors(['need_type']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/categories/{$income->category_id}", ['category_type' => 'EXPENSE'])
            ->assertUnprocessable()->assertJsonValidationErrors(['category_type']);
    }

    public function test_parent_must_belong_to_user_and_have_the_same_type(): void
    {
        [$user, $token] = $this->userWithToken();
        [$other] = $this->userWithToken();
        $foreignParent = $this->category($other, ['category_type' => 'EXPENSE']);
        $incomeParent = $this->category($user, ['category_type' => 'INCOME']);

        foreach ([$foreignParent, $incomeParent] as $parent) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->postJson('/api/v1/categories', [
                'category_name' => 'Invalid child',
                'category_type' => 'EXPENSE',
                'parent_category_id' => $parent->category_id,
            ])->assertUnprocessable()->assertJsonValidationErrors(['parent_category_id']);
        }
    }

    public function test_self_parent_and_multi_level_cycles_are_rejected(): void
    {
        [$user, $token] = $this->userWithToken();
        $parent = $this->category($user, ['category_name' => 'Parent']);
        $child = $this->category($user, ['category_name' => 'Child', 'parent_category_id' => $parent->category_id]);
        $grandchild = $this->category($user, ['category_name' => 'Grandchild', 'parent_category_id' => $child->category_id]);

        $this->withToken($token)->patchJson("/api/v1/categories/{$parent->category_id}", [
            'parent_category_id' => $parent->category_id,
        ])->assertUnprocessable()->assertJsonValidationErrors(['parent_category_id']);

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/categories/{$parent->category_id}", [
            'parent_category_id' => $grandchild->category_id,
        ])->assertUnprocessable()->assertJsonValidationErrors(['parent_category_id']);
    }

    public function test_parent_inactive_makes_active_descendants_unavailable_without_cascade(): void
    {
        [$user, $token] = $this->userWithToken();
        $parent = $this->category($user, ['category_name' => 'Entertainment']);
        $child = $this->category($user, ['category_name' => 'Movies', 'parent_category_id' => $parent->category_id]);
        $grandchild = $this->category($user, ['category_name' => 'Tickets', 'parent_category_id' => $child->category_id]);

        $this->withToken($token)->deleteJson("/api/v1/categories/{$parent->category_id}")->assertNoContent();

        $this->assertDatabaseHas('categories', ['category_id' => $parent->category_id, 'status' => 'INACTIVE']);
        $this->assertDatabaseHas('categories', ['category_id' => $child->category_id, 'status' => 'ACTIVE']);
        $this->assertDatabaseHas('categories', ['category_id' => $grandchild->category_id, 'status' => 'ACTIVE']);

        foreach ([$child, $grandchild] as $descendant) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->getJson("/api/v1/categories/{$descendant->category_id}")
                ->assertOk()
                ->assertJsonPath('data.category.status', 'ACTIVE')
                ->assertJsonPath('data.category.is_available_for_transactions', false);
        }

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/categories/{$parent->category_id}", ['status' => 'ACTIVE'])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson("/api/v1/categories/{$grandchild->category_id}")
            ->assertJsonPath('data.category.is_available_for_transactions', true);
    }

    public function test_referenced_category_can_be_edited_and_soft_deleted_without_losing_history(): void
    {
        [$user, $token] = $this->userWithToken();
        $category = $this->category($user, ['category_name' => 'Old', 'need_type' => 'WANT']);
        $account = Account::query()->create([
            'user_id' => $user->user_id,
            'account_name' => 'Cash',
            'account_type' => 'CASH',
            'initial_balance' => 0,
            'status' => 'ACTIVE',
        ]);
        DB::table('transactions')->insert([
            'account_id' => $account->account_id,
            'category_id' => $category->category_id,
            'transaction_type' => 'EXPENSE',
            'amount' => 10,
            'transaction_date' => now(),
            'status' => 'COMPLETED',
        ]);

        $this->withToken($token)->patchJson("/api/v1/categories/{$category->category_id}", [
            'category_name' => 'Updated',
            'icon' => 'updated-icon',
            'need_type' => 'REQUIRED',
        ])->assertOk()
            ->assertJsonPath('data.category.category_name', 'Updated')
            ->assertJsonPath('data.category.need_type', 'REQUIRED');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/categories/{$category->category_id}")->assertNoContent();
        $this->assertDatabaseHas('categories', ['category_id' => $category->category_id, 'status' => 'INACTIVE']);
        $this->assertDatabaseHas('transactions', ['category_id' => $category->category_id]);
    }

    public function test_default_categories_are_preserved_when_one_is_deactivated(): void
    {
        $register = $this->postJson('/api/v1/auth/register', [
            'full_name' => 'Default Categories',
            'email' => 'defaults@example.com',
            'password' => 'StrongPass123!',
            'password_confirmation' => 'StrongPass123!',
        ])->assertCreated();
        $token = $register->json('data.token');
        $userId = $register->json('data.user.user_id');
        $category = Category::query()->where('user_id', $userId)->firstOrFail();

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/categories/{$category->category_id}")->assertNoContent();

        $this->assertSame(57, Category::query()->where('user_id', $userId)->count());
        $this->assertSame(1, Category::query()->where('user_id', $userId)->where('status', 'INACTIVE')->count());
    }

    public function test_categories_are_scoped_to_authenticated_user(): void
    {
        [$owner] = $this->userWithToken();
        [$attacker, $token] = $this->userWithToken();
        $owned = $this->category($owner);
        $this->category($attacker, ['category_name' => 'Mine']);

        $this->withToken($token)->getJson("/api/v1/categories/{$owned->category_id}")->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->patchJson("/api/v1/categories/{$owned->category_id}", ['category_name' => 'Hacked'])->assertNotFound();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->deleteJson("/api/v1/categories/{$owned->category_id}")->assertNotFound();
        $this->assertNotSame('Hacked', $owned->fresh()->category_name);
    }

    public function test_category_routes_require_authentication_and_reject_unsupported_methods(): void
    {
        $this->getJson('/api/v1/categories')->assertUnauthorized();
        $this->postJson('/api/v1/categories', [])->assertUnauthorized();

        [$user, $token] = $this->userWithToken();
        $category = $this->category($user);
        foreach (['putJson', 'postJson'] as $method) {
            $this->app['auth']->forgetGuards();
            $this->withToken($token)->{$method}("/api/v1/categories/{$category->category_id}")
                ->assertStatus(405)
                ->assertExactJson(['success' => false, 'message' => 'Method not allowed.']);
        }
    }

    /** @return array{User, string} */
    private function userWithToken(): array
    {
        $user = User::factory()->create();

        return [$user, $user->createToken('test')->plainTextToken];
    }

    private function category(User $user, array $attributes = []): Category
    {
        return Category::query()->create(array_merge([
            'user_id' => $user->user_id,
            'category_name' => 'Category',
            'category_type' => 'EXPENSE',
            'icon' => null,
            'need_type' => null,
            'status' => 'ACTIVE',
            'parent_category_id' => null,
        ], $attributes));
    }
}
