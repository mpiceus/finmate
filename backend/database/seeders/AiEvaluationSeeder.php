<?php

namespace Database\Seeders;

use App\Models\User;
use App\Services\DefaultCategoryService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class AiEvaluationSeeder extends Seeder
{
    public function run(): void
    {
        if (! app()->environment('local', 'testing')) {
            throw new RuntimeException('AI evaluation seed is local/testing only.');
        }
        $password = getenv('FINMATE_AI_TEST_PASSWORD');
        if (! is_string($password) || strlen($password) < 12) {
            throw new RuntimeException('Set FINMATE_AI_TEST_PASSWORD (at least 12 characters).');
        }
        $config = json_decode(file_get_contents(base_path('../testing/ai/dataset/categories.json')), true, 512, JSON_THROW_ON_ERROR);
        DB::transaction(function () use ($password, $config): void {
            foreach (['a', 'b'] as $suffix) {
                $name = 'AI Evaluation Fixture '.strtoupper($suffix);
                $email = 'ai.test.'.$suffix.'@example.com';
                $user = User::query()->where('email', $email)->first();
                if ($user && $user->full_name !== $name) {
                    throw new RuntimeException('Existing email is not an AI evaluation fixture.');
                }
                $user ??= new User(['email' => $email, 'full_name' => $name]);
                $user->password_hash = $password;
                $user->save();
                app(DefaultCategoryService::class)->provision($user);
                foreach ($config['user_'.$suffix.'_additions'] as $item) {
                    $parent = $item['parent'] === null ? null : $user->categories()
                        ->where('category_name', $item['parent'])->where('category_type', $item['type'])
                        ->whereNull('parent_category_id')->sole();
                    $user->categories()->updateOrCreate([
                        'category_name' => $item['name'],
                        'category_type' => $item['type'],
                        'parent_category_id' => $parent?->getKey(),
                    ], ['status' => 'ACTIVE', 'need_type' => null]);
                }
                $accounts = $suffix === 'a'
                    ? [['BIDV', 'REGULAR', 'BIDV', '9000000001', '100000000.00'],
                       ['Co-opBank', 'REGULAR', 'Co-opBank', '9000000002', '50000000.00'],
                       ['Tiền mặt', 'CASH', null, null, '5000000.00']]
                    : [['BIDV', 'REGULAR', 'BIDV', '9000000003', '20000000.00']];
                foreach ($accounts as [$label, $type, $bank, $number, $balance]) {
                    $user->accounts()->firstOrCreate(['account_name' => $label], [
                        'account_type' => $type, 'bank_name' => $bank,
                        'bank_account_number' => $number, 'initial_balance' => $balance,
                        'status' => 'ACTIVE',
                    ]);
                }
                $context = app(\App\Services\AiScan\AiScanCategoryContext::class)->build($user);
                if ($context['limited'] || count($context['keys']) === 0) {
                    throw new RuntimeException('Invalid AI category context for '.$email);
                }
                $this->command?->info($email.': '.count($context['keys']).' eligible categories');
            }
        });
    }
}
