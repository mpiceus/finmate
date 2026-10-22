<?php

namespace App\Contracts;

use App\Models\User;

interface DefaultCategoryProvisioner
{
    public function provision(User $user): void;
}
