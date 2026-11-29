<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\RecurringOccurrence\ConfirmRecurringOccurrenceRequest;
use App\Http\Requests\RecurringOccurrence\IndexRecurringOccurrenceRequest;
use App\Http\Resources\RecurringOccurrenceResource;
use App\Http\Resources\TransactionResource;
use App\Models\RecurringOccurrence;
use App\Services\OccurrenceMaterializationService;
use App\Services\RecurringOccurrenceService;
use App\Services\TransactionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RecurringOccurrenceController extends Controller
{
    public function index(IndexRecurringOccurrenceRequest $request, OccurrenceMaterializationService $materializer): JsonResponse
    {
        $data = $request->validated();
        $today = $materializer->today()->toDateString();
        $query = RecurringOccurrence::query()->with('transactions')
            ->whereHas('schedule.account', fn ($query) => $query->where('user_id', $request->user()->user_id))
            ->when($data['schedule_id'] ?? null, fn ($query, $value) => $query->where('schedule_id', $value))
            ->when($data['account_id'] ?? null, fn ($query, $value) => $query->where('snapshot_account_id', $value))
            ->when($data['type'] ?? null, fn ($query, $value) => $query->where('snapshot_type', $value))
            ->when($data['date_from'] ?? null, fn ($query, $value) => $query->whereDate('occurrence_date', '>=', $value))
            ->when($data['date_to'] ?? null, fn ($query, $value) => $query->whereDate('occurrence_date', '<=', $value));

        $state = $data['state'] ?? null;
        if ($state === null) {
            $query->where('status', '<>', 'SUPPRESSED');
        } elseif (in_array($state, ['CONFIRMED', 'SKIPPED', 'SUPPRESSED', 'PENDING'], true)) {
            $query->where('status', $state);
        } else {
            $query->where('status', 'PENDING')->when($state === 'UPCOMING', fn ($q) => $q->whereDate('occurrence_date', '>', $today))
                ->when($state === 'DUE', fn ($q) => $q->whereDate('occurrence_date', $today))
                ->when($state === 'OVERDUE', fn ($q) => $q->whereDate('occurrence_date', '<', $today));
        }

        $paginator = $query->orderBy($data['sort'] ?? 'occurrence_date', $data['direction'] ?? 'asc')
            ->orderBy('occurrence_id')->paginate($data['per_page'] ?? 15)->withQueryString();

        return response()->json(['success' => true, 'data' => [
            'occurrences' => $paginator->getCollection()->map(fn ($item) => RecurringOccurrenceResource::make($item)->resolve())->values(),
            'pagination' => ['current_page' => $paginator->currentPage(), 'per_page' => $paginator->perPage(), 'total' => $paginator->total(), 'last_page' => $paginator->lastPage()],
        ], 'message' => 'Lấy danh sách kỳ định kỳ thành công']);
    }

    public function show(Request $request, int $occurrence): JsonResponse
    {
        return $this->occurrenceResponse($this->owned($request, $occurrence)->load('transactions'), 'Lấy kỳ định kỳ thành công');
    }

    public function materialize(Request $request, OccurrenceMaterializationService $service): JsonResponse
    {
        $created = $service->materializeForUser($request->user()->user_id);

        return response()->json(['success' => true, 'data' => ['created_count' => $created], 'message' => 'Đồng bộ các kỳ định kỳ thành công']);
    }

    public function confirm(ConfirmRecurringOccurrenceRequest $request, int $occurrence, TransactionService $service): JsonResponse
    {
        $this->owned($request, $occurrence);
        $result = $service->confirmOccurrence($request->user(), $occurrence, $request->validated());

        return response()->json(['success' => true, 'data' => [
            'occurrence' => RecurringOccurrenceResource::make($this->owned($request, $occurrence)->load('transactions'))->resolve(),
            'transaction' => TransactionResource::make($result['transaction'])->resolve(),
        ], 'message' => $result['created'] ? 'Xác nhận kỳ định kỳ thành công' : 'Kỳ định kỳ đã được xác nhận'], $result['created'] ? Response::HTTP_CREATED : Response::HTTP_OK);
    }

    public function skip(Request $request, int $occurrence, RecurringOccurrenceService $service): JsonResponse
    {
        return $this->occurrenceResponse($service->skip($request->user(), $this->owned($request, $occurrence)), 'Bỏ qua kỳ định kỳ thành công');
    }

    public function reopen(Request $request, int $occurrence, RecurringOccurrenceService $service): JsonResponse
    {
        return $this->occurrenceResponse($service->reopen($request->user(), $this->owned($request, $occurrence)), 'Mở lại kỳ định kỳ thành công');
    }

    private function owned(Request $request, int $id): RecurringOccurrence
    {
        return RecurringOccurrence::query()->whereKey($id)
            ->whereHas('schedule.account', fn ($query) => $query->where('user_id', $request->user()->user_id))->firstOrFail();
    }

    private function occurrenceResponse(RecurringOccurrence $occurrence, string $message): JsonResponse
    {
        return response()->json(['success' => true, 'data' => ['occurrence' => RecurringOccurrenceResource::make($occurrence)->resolve()], 'message' => $message]);
    }
}
