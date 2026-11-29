<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Transaction\IndexTransactionRequest;
use App\Http\Requests\Transaction\StoreTransactionRequest;
use App\Http\Requests\Transaction\UpdateTransactionRequest;
use App\Http\Resources\TransactionResource;
use App\Models\Transaction;
use App\Services\GoalBalanceService;
use App\Services\TransactionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class TransactionController extends Controller
{
    public function index(IndexTransactionRequest $request): JsonResponse
    {
        $data = $request->validated();
        $query = Transaction::query()->whereIn('account_id', $request->user()->accounts()->select('account_id'))
            ->when($data['type'] ?? null, fn ($q, $value) => $q->where('transaction_type', $value))
            ->when($data['status'] ?? null, fn ($q, $value) => $q->where('status', $value))
            ->when($data['category_id'] ?? null, fn ($q, $value) => $q->where('category_id', $value))
            ->when($data['account_id'] ?? null, fn ($q, $value) => $q->where(fn ($nested) => $nested->where('account_id', $value)->orWhere('destination_account_id', $value)))
            ->when($data['date_from'] ?? null, fn ($q, $value) => $q->where('transaction_date', '>=', $value))
            ->when($data['date_to'] ?? null, fn ($q, $value) => $q->where('transaction_date', '<=', $value))
            ->orderBy($data['sort'] ?? 'transaction_date', $data['direction'] ?? 'desc')
            ->orderBy('transaction_id', $data['direction'] ?? 'desc');
        $paginator = $query->paginate($data['per_page'] ?? 15)->withQueryString();

        return response()->json(['success' => true, 'data' => [
            'transactions' => $paginator->getCollection()->map(fn (Transaction $item) => TransactionResource::make($item)->resolve())->values(),
            'pagination' => ['current_page' => $paginator->currentPage(), 'per_page' => $paginator->perPage(), 'total' => $paginator->total(), 'last_page' => $paginator->lastPage()],
        ], 'message' => 'Lấy danh sách giao dịch thành công']);
    }

    public function store(StoreTransactionRequest $request, TransactionService $service, GoalBalanceService $goals): JsonResponse
    {
        return $this->response($service->create($request->user(), $request->validated()), 'Tạo giao dịch thành công', Response::HTTP_CREATED, $goals->shortfalls($request->user()->user_id)->all());
    }

    public function show(Request $request, int $transaction): JsonResponse
    {
        return $this->response($this->owned($request, $transaction), 'Lấy giao dịch thành công');
    }

    public function update(UpdateTransactionRequest $request, int $transaction, TransactionService $service, GoalBalanceService $goals): JsonResponse
    {
        return $this->response($service->update($request->user(), $this->owned($request, $transaction), $request->validated()), 'Cập nhật giao dịch thành công', 200, $goals->shortfalls($request->user()->user_id)->all());
    }

    public function destroy(Request $request, int $transaction, TransactionService $service): Response
    {
        $service->cancel($request->user(), $this->owned($request, $transaction));

        return response()->noContent();
    }

    private function owned(Request $request, int $id): Transaction
    {
        return Transaction::query()->whereIn('account_id', $request->user()->accounts()->select('account_id'))->whereKey($id)->firstOrFail();
    }

    private function response(Transaction $transaction, string $message, int $status = 200, array $reservationWarnings = []): JsonResponse
    {
        return response()->json(['success' => true, 'data' => ['transaction' => TransactionResource::make($transaction)->resolve(), 'reservation_warnings' => $reservationWarnings], 'message' => $message], $status);
    }
}
