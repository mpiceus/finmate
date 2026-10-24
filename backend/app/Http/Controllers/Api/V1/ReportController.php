<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Report\ShowReportRequest;
use App\Services\ReportService;
use Illuminate\Http\JsonResponse;

class ReportController extends Controller
{
    public function overview(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->overview($request->user()->user_id, $request->validated()), 'Lấy báo cáo tổng quan thành công');
    }

    public function cashFlow(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->cashFlow($request->user()->user_id, $request->validated()), 'Lấy báo cáo dòng tiền thành công');
    }

    public function categories(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->categories($request->user()->user_id, $request->validated()), 'Lấy báo cáo danh mục thành công');
    }

    public function accounts(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->accounts($request->user()->user_id, $request->validated()), 'Lấy báo cáo tài khoản thành công');
    }

    public function budgets(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->budgets($request->user()->user_id, $request->validated()), 'Lấy báo cáo ngân sách thành công');
    }

    public function savingGoals(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->savingGoals($request->user()->user_id, $request->validated()), 'Lấy báo cáo mục tiêu tiết kiệm thành công');
    }

    public function recurring(ShowReportRequest $request, ReportService $reports): JsonResponse
    {
        return $this->response($reports->recurring($request->user()->user_id, $request->validated()), 'Lấy báo cáo định kỳ thành công');
    }

    private function response(array $data, string $message): JsonResponse
    {
        return response()->json(['success' => true, 'data' => $data, 'message' => $message]);
    }
}
