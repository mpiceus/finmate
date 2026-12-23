<?php

namespace Tests\Feature;

use App\Models\Account;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class AccountUpdateCasesTest extends TestCase
{
    use DatabaseTransactions;

    private function checkUpdate(array $payload, int $status, array $txn = [], bool $cash = false): void
    {
        $user = User::factory()->create();
        $base = ['user_id' => $user->user_id, 'account_name' => 'Original', 'account_type' => 'REGULAR', 'bank_name' => 'BIDV', 'bank_account_number' => '001', 'initial_balance' => '1000.00', 'status' => 'ACTIVE'];
        $a = Account::query()->create($cash ? array_replace($base, ['account_type' => 'CASH', 'bank_name' => null, 'bank_account_number' => null]) : $base);
        $b = Account::query()->create(array_replace($base, ['bank_account_number' => '002']));
        if ($txn) {
            $incoming = $txn['incoming'] ?? false;
            unset($txn['incoming']);
            DB::table('transactions')->insert(array_replace([
                'account_id' => $incoming ? $b->account_id : $a->account_id,
                'category_id' => null, 'schedule_id' => null,
                'transaction_type' => 'INCOME', 'amount' => '200.00',
                'transaction_date' => now()->subMinute(), 'status' => 'COMPLETED',
                'destination_account_id' => $incoming ? $a->account_id : null,
            ], $txn, (($txn['transaction_type'] ?? '') === 'TRANSFER' && !$incoming) ? ['destination_account_id' => $b->account_id] : []));
        }
        $beforeB = $b->fresh()->getAttributes();
        $before = Account::query()->orderBy('account_id')->get()->toArray();
        $response = $this->withToken($user->createToken('test')->plainTextToken)
            ->patchJson('/api/v1/accounts/'.$a->account_id, $payload)->assertStatus($status);
        if ($status !== 200) {
            if ($status === 422) {
                $response->assertJsonValidationErrors(array_keys($payload));
            }
            $this->assertSame($before, Account::query()->orderBy('account_id')->get()->toArray());

            return;
        }
        foreach ($payload as $field => $value) {
            $response->assertJsonPath('data.account.'.$field, $value);
            $this->assertSame($value, $a->fresh()->getAttribute($field));
        }
        if (isset($payload['initial_balance']) && !$txn) {
            $response->assertJsonPath('data.account.current_balance', $payload['initial_balance']);
        }
        $this->assertSame($beforeB, $b->fresh()->getAttributes());
    }

    public function test_tc_it_acc_061(): void
    {
        $this->checkUpdate(['account_name' => 'New Name'], 200);
    }

    public function test_tc_it_acc_062(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 200);
    }

    public function test_tc_it_acc_063(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 409, ['transaction_type' => 'INCOME']);
    }

    public function test_tc_it_acc_064(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 409, ['transaction_type' => 'EXPENSE']);
    }

    public function test_tc_it_acc_065(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 409, ['transaction_type' => 'TRANSFER']);
    }

    public function test_tc_it_acc_066(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 409, ['transaction_type' => 'TRANSFER', 'incoming' => true]);
    }

    public function test_tc_it_acc_067(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 409, ['status' => 'CANCELLED']);
    }

    public function test_tc_it_acc_068(): void
    {
        $this->checkUpdate(['initial_balance' => '1500.00'], 409, ['transaction_date' => now()->addDay()]);
    }

    public function test_tc_it_acc_069(): void
    {
        $this->checkUpdate(['initial_balance' => '1000.00'], 200, ['transaction_type' => 'INCOME']);
    }

    public function test_tc_it_acc_070(): void
    {
        $this->checkUpdate(['account_type' => 'SAVINGS'], 422);
    }

    public function test_tc_it_acc_071(): void
    {
        $this->checkUpdate(['current_balance' => 9999], 422);
    }

    public function test_tc_it_acc_072(): void
    {
        $this->checkUpdate(['bank_name' => 'VCB', 'bank_account_number' => '003'], 200);
    }

    public function test_tc_it_acc_073(): void
    {
        $this->checkUpdate(['bank_name' => 'BIDV', 'bank_account_number' => '002'], 409);
    }

    public function test_tc_it_acc_074(): void
    {
        $this->checkUpdate(['bank_name' => 'BIDV', 'bank_account_number' => '001'], 200);
    }

    public function test_tc_it_acc_075(): void
    {
        $this->checkUpdate(['bank_name' => 'BIDV'], 422, cash: true);
    }

    public function test_tc_it_acc_076(): void
    {
        $this->checkUpdate(['bank_account_number' => '001'], 422, cash: true);
    }

    public function test_tc_it_acc_077(): void
    {
        $this->checkUpdate(['account_name' => 'A'], 200);
    }

    public function test_tc_it_acc_078(): void
    {
        $this->checkUpdate(['account_name' => str_repeat('A', 100)], 200);
    }

    public function test_tc_it_acc_079(): void
    {
        $this->checkUpdate(['account_name' => str_repeat('A', 101)], 422);
    }

    public function test_tc_it_acc_080(): void
    {
        $this->checkUpdate(['account_name' => ''], 422);
    }

    public function test_tc_it_acc_081(): void
    {
        $this->checkUpdate(['account_name' => 123], 422);
    }

    public function test_tc_it_acc_082(): void
    {
        $this->checkUpdate(['bank_name' => ''], 422);
    }

    public function test_tc_it_acc_083(): void
    {
        $this->checkUpdate(['bank_name' => str_repeat('A', 101)], 422);
    }

    public function test_tc_it_acc_084(): void
    {
        $this->checkUpdate(['bank_name' => 123], 422);
    }

    public function test_tc_it_acc_085(): void
    {
        $this->checkUpdate(['bank_account_number' => ''], 422);
    }

    public function test_tc_it_acc_086(): void
    {
        $this->checkUpdate(['bank_account_number' => str_repeat('1', 51)], 422);
    }

    public function test_tc_it_acc_087(): void
    {
        $this->checkUpdate(['bank_account_number' => 123], 422);
    }

    public function test_tc_it_acc_088(): void
    {
        $this->checkUpdate(['initial_balance' => '0.00'], 200);
    }

    public function test_tc_it_acc_089(): void
    {
        $this->checkUpdate(['initial_balance' => '0.01'], 200);
    }

    public function test_tc_it_acc_090(): void
    {
        $this->checkUpdate(['initial_balance' => '9999999999999.99'], 200);
    }

    public function test_tc_it_acc_091(): void
    {
        $this->checkUpdate(['initial_balance' => '-0.01'], 422);
    }

    public function test_tc_it_acc_092(): void
    {
        $this->checkUpdate(['initial_balance' => '10000000000000'], 422);
    }

    public function test_tc_it_acc_093(): void
    {
        $this->checkUpdate(['initial_balance' => '0.001'], 422);
    }

    public function test_tc_it_acc_094(): void
    {
        $this->checkUpdate(['initial_balance' => 'abc'], 422);
    }

    public function test_tc_it_acc_095(): void
    {
        $this->checkUpdate(['status' => 'DELETED'], 422);
    }

    public function test_tc_it_acc_096(): void
    {
        $this->checkUpdate(['user_id' => User::factory()->create()->user_id], 422);
    }

    public function test_tc_it_acc_097(): void
    {
        $this->checkUpdate(['account_id' => 999999], 422);
    }

    public function test_tc_it_acc_099(): void
    {
        $this->checkUpdate(['status' => 'INACTIVE'], 409, cash: true);
    }
}
