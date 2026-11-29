<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\RecurringSchedule\IndexRecurringScheduleRequest;
use App\Http\Requests\RecurringSchedule\StoreRecurringScheduleRequest;
use App\Http\Requests\RecurringSchedule\UpdateRecurringScheduleRequest;
use App\Http\Resources\RecurringScheduleResource;
use App\Models\RecurringSchedule;
use App\Services\RecurringScheduleService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RecurringScheduleController extends Controller
{
    public function index(IndexRecurringScheduleRequest $request): JsonResponse
    {
        $data = $request->validated();
        $paginator = RecurringSchedule::query()
            ->whereHas('account', fn ($query) => $query->where('user_id', $request->user()->user_id))
            ->when($data['type'] ?? null, fn ($query, $value) => $query->where('transaction_type', $value))
            ->when($data['status'] ?? null, fn ($query, $value) => $query->where('status', $value))
            ->when($data['account_id'] ?? null, fn ($query, $value) => $query->where('account_id', $value))
            ->orderBy($data['sort'] ?? 'next_occurrence', $data['direction'] ?? 'asc')
            ->orderBy('schedule_id')->paginate($data['per_page'] ?? 15)->withQueryString();

        return response()->json(['success' => true, 'data' => [
            'schedules' => $paginator->getCollection()->map(fn ($item) => RecurringScheduleResource::make($item)->resolve())->values(),
            'pagination' => ['current_page' => $paginator->currentPage(), 'per_page' => $paginator->perPage(), 'total' => $paginator->total(), 'last_page' => $paginator->lastPage()],
        ], 'message' => 'Lấy danh sách lịch định kỳ thành công']);
    }

    public function store(StoreRecurringScheduleRequest $request, RecurringScheduleService $service): JsonResponse
    {
        return $this->response($service->create($request->user(), $request->validated()), 'Tạo lịch định kỳ thành công', Response::HTTP_CREATED);
    }

    public function show(Request $request, int $schedule): JsonResponse
    {
        return $this->response($this->owned($request, $schedule), 'Lấy lịch định kỳ thành công');
    }

    public function update(UpdateRecurringScheduleRequest $request, int $schedule, RecurringScheduleService $service): JsonResponse
    {
        return $this->response($service->update($request->user(), $this->owned($request, $schedule), $request->validated()), 'Cập nhật lịch định kỳ thành công');
    }

    public function pause(Request $request, int $schedule, RecurringScheduleService $service): JsonResponse
    {
        return $this->response($service->pause($request->user(), $this->owned($request, $schedule)), 'Tạm dừng lịch định kỳ thành công');
    }

    public function resume(Request $request, int $schedule, RecurringScheduleService $service): JsonResponse
    {
        return $this->response($service->resume($request->user(), $this->owned($request, $schedule)), 'Tiếp tục lịch định kỳ thành công');
    }

    private function owned(Request $request, int $id): RecurringSchedule
    {
        return RecurringSchedule::query()->whereKey($id)
            ->whereHas('account', fn ($query) => $query->where('user_id', $request->user()->user_id))->firstOrFail();
    }

    private function response(RecurringSchedule $schedule, string $message, int $status = 200): JsonResponse
    {
        return response()->json(['success' => true, 'data' => ['schedule' => RecurringScheduleResource::make($schedule)->resolve()], 'message' => $message], $status);
    }
}
