<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\SavingGoal\CompleteSavingGoalRequest;
use App\Http\Requests\SavingGoal\IndexSavingGoalRequest;
use App\Http\Requests\SavingGoal\ReleaseContributionRequest;
use App\Http\Requests\SavingGoal\StoreContributionRequest;
use App\Http\Requests\SavingGoal\StoreSavingGoalRequest;
use App\Http\Requests\SavingGoal\UpdateSavingGoalRequest;
use App\Http\Resources\GoalContributionResource;
use App\Http\Resources\SavingGoalResource;
use App\Http\Resources\TransactionResource;
use App\Models\GoalContribution;
use App\Models\SavingGoal;
use App\Services\GoalBalanceService;
use App\Services\GoalPlanningService;
use App\Services\SavingGoalService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class SavingGoalController extends Controller
{
    public function index(IndexSavingGoalRequest $request, GoalPlanningService $planning): JsonResponse
    {
        $data = $request->validated();
        $paginator = SavingGoal::query()->where('user_id', $request->user()->user_id)
            ->when($data['status'] ?? null, fn ($query, $value) => $query->where('status', $value))
            ->orderBy($data['sort'] ?? 'start_date', $data['direction'] ?? 'desc')->orderBy('goal_id')
            ->paginate($data['per_page'] ?? 15)->withQueryString();
        $goals = $paginator->getCollection()->each(fn (SavingGoal $goal) => $goal->setAttribute('summary', $planning->goalProjection($goal)));

        return response()->json(['success' => true, 'data' => [
            'goals' => $goals->map(fn ($goal) => SavingGoalResource::make($goal)->resolve())->values(),
            'pagination' => ['current_page' => $paginator->currentPage(), 'per_page' => $paginator->perPage(), 'total' => $paginator->total(), 'last_page' => $paginator->lastPage()],
        ], 'message' => 'Lấy danh sách mục tiêu tiết kiệm thành công']);
    }

    public function store(StoreSavingGoalRequest $request, SavingGoalService $service, GoalPlanningService $planning): JsonResponse
    {
        return $this->goalResponse($service->create($request->user(), $request->validated()), $planning, 'Tạo mục tiêu tiết kiệm thành công', 201);
    }

    public function show(Request $request, int $goal, GoalPlanningService $planning): JsonResponse
    {
        return $this->goalResponse($this->owned($request, $goal), $planning, 'Lấy mục tiêu tiết kiệm thành công');
    }

    public function update(UpdateSavingGoalRequest $request, int $goal, SavingGoalService $service, GoalPlanningService $planning): JsonResponse
    {
        return $this->goalResponse($service->update($request->user(), $this->owned($request, $goal), $request->validated()), $planning, 'Cập nhật mục tiêu tiết kiệm thành công');
    }

    public function destroy(Request $request, int $goal, SavingGoalService $service): Response
    {
        $service->cancel($request->user(), $this->owned($request, $goal));

        return response()->noContent();
    }

    public function summary(Request $request, int $goal, GoalPlanningService $planning): JsonResponse
    {
        $model = $this->owned($request, $goal);

        return response()->json(['success' => true, 'data' => ['goal_id' => $model->goal_id, ...$planning->goalProjection($model)], 'message' => 'Lấy tiến độ mục tiêu thành công']);
    }

    public function forecast(Request $request, int $goal, GoalPlanningService $planning): JsonResponse
    {
        $model = $this->owned($request, $goal);

        return response()->json(['success' => true, 'data' => ['goal_id' => $model->goal_id, ...$planning->goalProjection($model)], 'message' => 'Lấy dự báo mục tiêu thành công']);
    }

    public function contributions(Request $request, int $goal): JsonResponse
    {
        $model = $this->owned($request, $goal);
        $items = GoalContribution::query()->where('goal_id', $model->goal_id)->orderBy('contribution_date')->orderBy('contribution_id')->get();

        return response()->json(['success' => true, 'data' => ['contributions' => $items->map(fn ($item) => GoalContributionResource::make($item)->resolve())], 'message' => 'Lấy lịch sử đóng góp thành công']);
    }

    public function contribute(StoreContributionRequest $request, int $goal, SavingGoalService $service, GoalPlanningService $planning): JsonResponse
    {
        $model = $this->owned($request, $goal);
        $contribution = $service->contribute($request->user(), $model, $request->validated());

        return response()->json(['success' => true, 'data' => ['contribution' => GoalContributionResource::make($contribution)->resolve(), 'goal_summary' => $planning->goalProjection($model->fresh())], 'message' => 'Đóng góp vào mục tiêu thành công'], 201);
    }

    public function release(ReleaseContributionRequest $request, int $goal, int $contribution, SavingGoalService $service, GoalPlanningService $planning): JsonResponse
    {
        $model = $this->owned($request, $goal);
        $source = GoalContribution::query()->where('goal_id', $model->goal_id)->whereKey($contribution)->firstOrFail();
        $release = $service->release($request->user(), $model, $source, $request->validated());

        return response()->json(['success' => true, 'data' => ['release' => GoalContributionResource::make($release)->resolve(), 'goal_summary' => $planning->goalProjection($model->fresh())], 'message' => 'Giải phóng khoản đóng góp thành công'], 201);
    }

    public function complete(CompleteSavingGoalRequest $request, int $goal, SavingGoalService $service, GoalPlanningService $planning): JsonResponse
    {
        $model = $this->owned($request, $goal);
        $result = $service->complete($request->user(), $model, $request->validated());

        return response()->json(['success' => true, 'data' => [
            'goal' => SavingGoalResource::make($model->fresh()->setAttribute('summary', $planning->goalProjection($model->fresh())))->resolve(),
            'transactions' => $result['transactions']->map(fn ($item) => TransactionResource::make($item)->resolve()),
        ], 'message' => $result['created'] ? 'Hoàn thành mục tiêu thành công' : 'Mục tiêu đã được hoàn thành'], $result['created'] ? 201 : 200);
    }

    public function reservations(Request $request, GoalBalanceService $balances): JsonResponse
    {
        return response()->json(['success' => true, 'data' => ['accounts' => $balances->userAccountSummaries($request->user()->user_id)], 'message' => 'Lấy số dư khả dụng thành công']);
    }

    private function owned(Request $request, int $id): SavingGoal
    {
        return SavingGoal::query()->where('user_id', $request->user()->user_id)->whereKey($id)->firstOrFail();
    }

    private function goalResponse(SavingGoal $goal, GoalPlanningService $planning, string $message, int $status = 200): JsonResponse
    {
        $goal->setAttribute('summary', $planning->goalProjection($goal));

        return response()->json(['success' => true, 'data' => ['goal' => SavingGoalResource::make($goal)->resolve()], 'message' => $message], $status);
    }
}
