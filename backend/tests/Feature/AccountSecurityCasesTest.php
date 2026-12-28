<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class AccountSecurityCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function fixture(): array
    {
        $a = User::factory()->create();
        $b = User::factory()->create();
        $base = ['account_name' => 'Private', 'account_type' => 'REGULAR', 'bank_name' => 'BIDV', 'bank_account_number' => '001', 'initial_balance' => '1000.00', 'status' => 'ACTIVE'];
        $own = Account::query()->create($base + ['user_id' => $a->user_id]);
        $other = Account::query()->create($base + ['user_id' => $b->user_id]);
        return [$a, $own, $other];
    }

    public function test_tc_it_acc_145(): void
    {
        [$a, $own, $other] = $this->fixture();
        $this->withToken($a->createToken('test')->plainTextToken)->getJson('/api/v1/accounts')
            ->assertOk()->assertJsonCount(1, 'data.accounts')
            ->assertJsonPath('data.accounts.0.account_id', $own->account_id);
    }

    public function test_tc_it_acc_146(): void
    {
        [$a, , $other] = $this->fixture();
        $this->withToken($a->createToken('test')->plainTextToken)->getJson('/api/v1/accounts/'.$other->account_id)->assertNotFound();
    }

    public function test_tc_it_acc_147(): void
    {
        [$a, , $other] = $this->fixture();
        $before = $other->fresh()->getAttributes();
        $this->withToken($a->createToken('test')->plainTextToken)->patchJson('/api/v1/accounts/'.$other->account_id, ['account_name' => 'Unauthorized'])->assertNotFound();
        $this->assertSame($before, $other->fresh()->getAttributes());
    }

    public function test_tc_it_acc_148(): void
    {
        $this->getJson('/api/v1/accounts')->assertUnauthorized();
    }

    public function test_tc_it_acc_149(): void
    {
        $this->withToken('invalid-token')->getJson('/api/v1/accounts')->assertUnauthorized();
    }

    public function test_tc_it_acc_150(): void
    {
        [$a] = $this->fixture();
        $token = $a->createToken('revoked');
        $token->accessToken->delete();
        $this->app['auth']->forgetGuards();
        $this->withToken($token->plainTextToken)->getJson('/api/v1/accounts')->assertUnauthorized();
    }

    public function test_tc_it_acc_151(): void
    {
        $count = Account::query()->count();
        $this->postJson('/api/v1/accounts', ['account_name' => 'Unauthorized', 'account_type' => 'REGULAR', 'bank_name' => 'BIDV', 'bank_account_number' => '999', 'initial_balance' => '1000.00'])->assertUnauthorized();
        $this->assertSame($count, Account::query()->count());
    }

    public function test_tc_it_acc_152(): void
    {
        [, $own] = $this->fixture();
        $before = $own->fresh()->getAttributes();
        $this->patchJson('/api/v1/accounts/'.$own->account_id, ['account_name' => 'Unauthorized'])->assertUnauthorized();
        $this->assertSame($before, $own->fresh()->getAttributes());
    }

    public function test_tc_it_acc_153(): void
    {
        [, $own] = $this->fixture();
        $this->getJson('/api/v1/accounts/'.$own->account_id)->assertUnauthorized();
    }

    public function test_tc_it_acc_154(): void
    {
        $this->getJson('/api/v1/accounts/summary')->assertUnauthorized();
    }
}
