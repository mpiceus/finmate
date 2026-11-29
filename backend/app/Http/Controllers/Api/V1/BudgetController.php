<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Budget\IndexBudgetRequest;
use App\Http\Requests\Budget\StoreBudgetRequest;
use App\Http\Requests\Budget\UpdateBudgetRequest;
use App\Http\Resources\BudgetResource;
use App\Models\Budget;
use App\Services\BudgetService;
use App\Services\BudgetSummaryService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class BudgetController extends Controller
{
    public function index(IndexBudgetRequest $request, BudgetSummaryService $summaries): JsonResponse
    {
        $data = $request->validated();
        $paginator = Budget::query()->where('user_id', $request->user()->user_id)
            ->when($data['status'] ?? null, fn ($query, $value) => $query->where('status', $value))
            ->when($data['date_from'] ?? null, fn ($query, $value) => $query->whereDate('end_date', '>=', $value))
            ->when($data['date_to'] ?? null, fn ($query, $value) => $query->whereDate('start_date', '<=', $value))
            ->orderBy($data['sort'] ?? 'start_date', $data['direction'] ?? 'desc')->orderBy('budget_id')
            ->paginate($data['per_page'] ?? 15)->withQueryString();

        $budgets = $paginator->getCollection()->each(
            fn (Budget $budget) => $budget->setAttribute('summary', $summaries->summarize($budget)),
        );

        return response()->json(['success' => true, 'data' => [
            'budgets' => $budgets->map(fn (Budget $budget) => BudgetResource::make($budget)->resolve())->values(),
            'pagination' => ['current_page' => $paginator->currentPage(), 'per_page' => $paginator->perPage(), 'total' => $paginator->total(), 'last_page' => $paginator->lastPage()],
        ], 'message' => 'Lấy danh sách ngân sách thành công']);
    }

    public function store(StoreBudgetRequest $request, BudgetService $service, BudgetSummaryService $summaries): JsonResponse
    {
        return $this->budgetResponse($service->create($request->user(), $request->validated()), $summaries, 'Tạo ngân sách thành công', Response::HTTP_CREATED);
    }

    public function show(Request $request, int $budget, BudgetSummaryService $summaries): JsonResponse
    {
        return $this->budgetResponse($this->owned($request, $budget), $summaries, 'Lấy ngân sách thành công');
    }

    public function update(UpdateBudgetRequest $request, int $budget, BudgetService $service, BudgetSummaryService $summaries): JsonResponse
    {
        return $this->budgetResponse($service->update($request->user(), $this->owned($request, $budget), $request->validated()), $summaries, 'Cập nhật ngân sách thành công');
    }

    public function destroy(Request $request, int $budget, BudgetService $service): Response
    {
        $service->deactivate($request->user(), $this->owned($request, $budget));

        return response()->noContent();
    }

    public function summary(Request $request, int $budget, BudgetSummaryService $summaries): JsonResponse
    {
        return response()->json(['success' => true, 'data' => [
            'budget_id' => $budget,
            'summary' => $summaries->summarize($this->owned($request, $budget)),
        ], 'message' => 'Lấy tổng quan ngân sách thành công']);
    }

    private function owned(Request $request, int $id): Budget
    {
        return Budget::query()->where('user_id', $request->user()->user_id)->whereKey($id)->firstOrFail();
    }

    private function budgetResponse(Budget $budget, BudgetSummaryService $summaries, string $message, int $status = 200): JsonResponse
    {
        $budget->setAttribute('summary', $summaries->summarize($budget));

        return response()->json(['success' => true, 'data' => ['budget' => BudgetResource::make($budget)->resolve()], 'message' => $message], $status);
    }
}
