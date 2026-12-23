<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class AccountListCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function fixture(int $count = 105, bool $mixed = false, bool $ties = false): array
    {
        $user = User::factory()->create();
        $ids = [];
        for ($i = 0; $i < $count; $i++) {
            $type = $mixed ? ['CASH', 'REGULAR', 'SAVINGS', 'REGULAR'][$i % 4] : 'REGULAR';
            $a = Account::query()->create([
                'user_id' => $user->user_id,
                'account_name' => $ties ? 'Same' : sprintf('Account %03d', $count - $i),
                'account_type' => $type,
                'bank_name' => $type === 'CASH' ? null : 'BIDV',
                'bank_account_number' => $type === 'CASH' ? null : (string) ($i + 1),
                'initial_balance' => sprintf('%d.00', $i + 1),
                'status' => $mixed && $i % 4 === 3 ? 'INACTIVE' : 'ACTIVE',
            ]);
            $a->forceFill(['created_at' => now()->subMinutes($count - $i)])->save();
            $ids[] = $a->account_id;
        }
        return [$user->createToken('test')->plainTextToken, $ids];
    }

    private function read(string $token, array $query = [])
    {
        $this->app['auth']->forgetGuards();
        return $this->withToken($token)->getJson('/api/v1/accounts?'.http_build_query($query));
    }

    private function pagination(array $query, int $status, int $count = 0, int $page = 1, int $perPage = 15, int $total = 105): void
    {
        [$token] = $this->fixture($total);
        $before = Account::query()->orderBy('account_id')->get()->toArray();
        $response = $this->read($token, $query)->assertStatus($status);
        if ($status === 422) {
            $response->assertJsonValidationErrors(array_keys($query));
        } else {
            $response->assertJsonCount($count, 'data.accounts')
                ->assertJsonPath('data.pagination.per_page', $perPage)
                ->assertJsonPath('data.pagination.total', $total);
            $response->assertJsonPath('data.pagination.current_page', $page);
        }
        $this->assertSame($before, Account::query()->orderBy('account_id')->get()->toArray());
    }

    public function test_tc_it_acc_108(): void
    {
        $this->pagination([], 200, 15);
    }

    public function test_tc_it_acc_109(): void
    {
        $this->pagination(['page' => 1], 200, 15);
    }

    public function test_tc_it_acc_110(): void
    {
        $this->pagination(['page' => 0], 422);
    }

    public function test_tc_it_acc_111(): void
    {
        $this->pagination(['page' => -1], 422);
    }

    public function test_tc_it_acc_112(): void
    {
        $this->pagination(['page' => 1.5], 422);
    }

    public function test_tc_it_acc_113(): void
    {
        $this->pagination(['page' => 'abc'], 422);
    }

    public function test_tc_it_acc_114(): void
    {
        $this->pagination(['per_page' => 1], 200, 1, 1, 1);
    }

    public function test_tc_it_acc_115(): void
    {
        $this->pagination(['per_page' => 50], 200, 50, 1, 50);
    }

    public function test_tc_it_acc_116(): void
    {
        $this->pagination(['per_page' => 100], 200, 100, 1, 100);
    }

    public function test_tc_it_acc_117(): void
    {
        $this->pagination(['per_page' => 0], 422);
    }

    public function test_tc_it_acc_118(): void
    {
        $this->pagination(['per_page' => -1], 422);
    }

    public function test_tc_it_acc_119(): void
    {
        $this->pagination(['per_page' => 101], 422);
    }

    public function test_tc_it_acc_120(): void
    {
        $this->pagination(['per_page' => 1.5], 422);
    }

    public function test_tc_it_acc_121(): void
    {
        $this->pagination(['per_page' => 'abc'], 422);
    }

    public function test_tc_it_acc_123(): void
    {
        $this->pagination(['page' => 4, 'per_page' => 50], 200, 0, 4, 50);
    }

    public function test_tc_it_acc_124(): void
    {
        $this->pagination(['page' => 3, 'per_page' => 50], 200, 5, 3, 50);
    }

    public function test_tc_it_acc_125(): void
    {
        $this->pagination([], 200, 0, 1, 15, 0);
    }

    public function test_tc_it_acc_122(): void
    {
        [$token] = $this->fixture();
        $a = $this->read($token, ['page' => 1, 'per_page' => 50])->assertOk()->assertJsonCount(50, 'data.accounts')->json('data.accounts');
        $b = $this->read($token, ['page' => 2, 'per_page' => 50])->assertOk()->assertJsonCount(50, 'data.accounts')->json('data.accounts');
        $this->assertCount(100, array_unique(array_column(array_merge($a, $b), 'account_id')));
    }

    public function test_tc_it_acc_126(): void
    {
        [$token, $ids] = $this->fixture(105, false, true);
        $read = function () use ($token): array {
            $result = [];
            foreach ([1, 2, 3] as $page) {
                $rows = $this->read($token, ['page' => $page, 'per_page' => 50, 'sort' => 'account_name', 'direction' => 'asc'])->assertOk()->json('data.accounts');
                $result = array_merge($result, array_column($rows, 'account_id'));
            }
            return $result;
        };
        $first = $read();
        $this->assertSame($first, $read());
        $this->assertCount(105, array_unique($first));
        $this->assertEqualsCanonicalizing($ids, $first);
    }

    private function filter(array $query, array $indices): void
    {
        [$token, $ids] = $this->fixture(4, true);
        $rows = $this->read($token, $query)->assertOk()->assertJsonCount(count($indices), 'data.accounts')->json('data.accounts');
        $this->assertEqualsCanonicalizing(array_map(fn ($i) => $ids[$i], $indices), array_column($rows, 'account_id'));
    }

    private function sorting(array $query, string $field, bool $ascending): void
    {
        [$token, $ids] = $this->fixture(4, true);
        $rows = $this->read($token, $query)->assertOk()->assertJsonCount(4, 'data.accounts')->json('data.accounts');
        $this->assertEqualsCanonicalizing($ids, array_column($rows, 'account_id'));
        $actual = array_column($rows, $field);
        $this->assertCount(4, $actual);
        $expected = $actual;
        $ascending ? sort($expected) : rsort($expected);
        $this->assertSame($expected, $actual);
        if ($field === 'created_at') {
            $this->assertCount(4, array_unique($actual));
            $this->assertSame(array_reverse($ids), array_column($rows, 'account_id'));
        }
    }

    public function test_tc_it_acc_127(): void
    {
        $this->filter(['type' => 'CASH'], [0]);
    }

    public function test_tc_it_acc_128(): void
    {
        $this->filter(['type' => 'REGULAR'], [1, 3]);
    }

    public function test_tc_it_acc_129(): void
    {
        $this->filter(['type' => 'SAVINGS'], [2]);
    }

    public function test_tc_it_acc_130(): void
    {
        $this->pagination(['type' => 'INVALID'], 422);
    }

    public function test_tc_it_acc_131(): void
    {
        $this->filter(['status' => 'ACTIVE'], [0, 1, 2]);
    }

    public function test_tc_it_acc_132(): void
    {
        $this->filter(['status' => 'INACTIVE'], [3]);
    }

    public function test_tc_it_acc_133(): void
    {
        $this->pagination(['status' => 'INVALID'], 422);
    }

    public function test_tc_it_acc_134(): void
    {
        $this->filter(['type' => 'REGULAR', 'status' => 'ACTIVE'], [1]);
    }

    public function test_tc_it_acc_135(): void
    {
        $this->filter(['type' => 'CASH', 'status' => 'INACTIVE'], []);
    }

    public function test_tc_it_acc_136(): void
    {
        $this->sorting(['sort' => 'account_name', 'direction' => 'asc'], 'account_name', true);
    }

    public function test_tc_it_acc_137(): void
    {
        $this->sorting(['sort' => 'account_name', 'direction' => 'desc'], 'account_name', false);
    }

    public function test_tc_it_acc_138(): void
    {
        $this->sorting(['sort' => 'initial_balance', 'direction' => 'asc'], 'initial_balance', true);
    }

    public function test_tc_it_acc_139(): void
    {
        $this->sorting(['sort' => 'initial_balance', 'direction' => 'desc'], 'initial_balance', false);
    }

    public function test_tc_it_acc_140(): void
    {
        $this->pagination(['sort' => 'INVALID'], 422);
    }

    public function test_tc_it_acc_141(): void
    {
        $this->pagination(['direction' => 'INVALID'], 422);
    }

    public function test_tc_it_acc_142(): void
    {
        $this->sorting([], 'created_at', false);
    }

    public function test_tc_it_acc_143(): void
    {
        $this->sorting(['sort' => 'account_type'], 'account_type', false);
    }

    public function test_tc_it_acc_144(): void
    {
        $this->sorting(['sort' => 'status'], 'status', false);
    }
}
