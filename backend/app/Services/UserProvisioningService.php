<?php

namespace App\Services;

use App\Contracts\DefaultCategoryProvisioner;
use App\Data\GoogleIdentity;
use App\Exceptions\GoogleAccountConflict;
use App\Models\Account;
use App\Models\User;
use Illuminate\Support\Facades\DB;

final class UserProvisioningService
{
    public function __construct(private readonly DefaultCategoryProvisioner $categories) {}

    public function register(string $fullName, string $email, string $password): User
    {
        return DB::transaction(function () use ($fullName, $email, $password): User {
            $user = User::query()->create([
                'full_name' => $fullName,
                'email' => strtolower($email),
                'password_hash' => $password,
            ]);
            $this->provisionDefaults($user);

            return $user;
        });
    }

    public function findOrCreateGoogle(GoogleIdentity $identity): User
    {
        return DB::transaction(function () use ($identity): User {
            $existing = User::query()->where('google_id', $identity->subject)->lockForUpdate()->first();
            if ($existing !== null) {
                return $existing;
            }
            if (User::query()->where('email', $identity->email)->lockForUpdate()->exists()) {
                throw new GoogleAccountConflict('Email already belongs to an account that is not linked to Google.');
            }
            $user = User::query()->create([
                'full_name' => $identity->fullName,
                'email' => $identity->email,
                'password_hash' => null,
                'google_id' => $identity->subject,
            ]);
            $this->provisionDefaults($user);

            return $user;
        });
    }

    private function provisionDefaults(User $user): void
    {
        Account::query()->firstOrCreate([
            'user_id' => $user->getKey(),
            'account_type' => 'CASH',
        ], [
            'account_name' => 'Tiền mặt',
            'initial_balance' => '0.00',
            'status' => 'ACTIVE',
        ]);
        $this->categories->provision($user);
    }
}
