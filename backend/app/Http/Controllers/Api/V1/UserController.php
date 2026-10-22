<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\User\UpdateProfileRequest;
use App\Http\Resources\UserResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        return $this->profileResponse($request, 'Lấy thông tin người dùng thành công');
    }

    public function update(UpdateProfileRequest $request): JsonResponse
    {
        $request->user()->update($request->safe()->only('full_name'));

        return $this->profileResponse($request, 'Cập nhật thông tin người dùng thành công');
    }

    private function profileResponse(Request $request, string $message): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => ['user' => UserResource::make($request->user()->fresh())->resolve()],
            'message' => $message,
        ]);
    }
}
