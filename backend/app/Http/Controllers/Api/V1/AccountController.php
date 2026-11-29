<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Account\IndexAccountRequest;
use App\Http\Requests\Account\StoreAccountRequest;
use App\Http\Requests\Account\UpdateAccountRequest;
use App\Http\Resources\AccountResource;
use App\Models\Account;
use App\Services\AccountBalanceService;
use App\Services\AccountService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class AccountController extends Controller
{
    public function index(IndexAccountRequest $request, AccountBalanceService $balances): JsonResponse
    {
        $validated = $request->validated();
        $paginator = Account::query()
            ->where('user_id', $request->user()->user_id)
            ->when($validated['type'] ?? null, fn ($query, $type) => $query->where('account_type', $type))
            ->when($validated['status'] ?? null, fn ($query, $status) => $query->where('status', $status))
            ->orderBy($validated['sort'] ?? 'created_at', $validated['direction'] ?? 'desc')
            ->orderBy('account_id')
            ->paginate($validated['per_page'] ?? 15)
            ->withQueryString();

        $accounts = $balances->attach($paginator->getCollection());

        return response()->json([
            'success' => true,
            'data' => [
                'accounts' => $accounts->map(fn (Account $account) => AccountResource::make($account)->resolve())->values(),
                'pagination' => [
                    'current_page' => $paginator->currentPage(),
                    'per_page' => $paginator->perPage(),
                    'total' => $paginator->total(),
                    'last_page' => $paginator->lastPage(),
                ],
            ],
            'message' => 'Lấy danh sách nguồn tiền thành công',
        ]);
    }

    public function show(Request $request, int $account, AccountBalanceService $balances): JsonResponse
    {
        $model = $this->ownedAccount($request, $account);

        return $this->accountResponse($balances->attachOne($model), 'Lấy nguồn tiền thành công');
    }

    public function store(StoreAccountRequest $request, AccountService $accounts, AccountBalanceService $balances): JsonResponse
    {
        $account = $accounts->create($request->user(), $request->validated());

        return $this->accountResponse($balances->attachOne($account), 'Tạo nguồn tiền thành công', Response::HTTP_CREATED);
    }

    public function update(UpdateAccountRequest $request, int $account, AccountService $accounts, AccountBalanceService $balances): JsonResponse
    {
        $model = $this->ownedAccount($request, $account);
        $updated = $accounts->update($model, $request->validated());

        return $this->accountResponse($balances->attachOne($updated), 'Cập nhật nguồn tiền thành công');
    }

    public function summary(Request $request, AccountBalanceService $balances): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => $balances->summary($request->user()->user_id),
            'message' => 'Lấy tổng quan nguồn tiền thành công',
        ]);
    }

    private function ownedAccount(Request $request, int $accountId): Account
    {
        return Account::query()
            ->where('user_id', $request->user()->user_id)
            ->whereKey($accountId)
            ->firstOrFail();
    }

    private function accountResponse(Account $account, string $message, int $status = Response::HTTP_OK): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => ['account' => AccountResource::make($account)->resolve()],
            'message' => $message,
        ], $status);
    }
}
