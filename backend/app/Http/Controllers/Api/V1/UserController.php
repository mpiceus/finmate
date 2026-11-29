<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\User\UpdatePasswordRequest;
use App\Http\Requests\User\UpdateProfileRequest;
use App\Http\Resources\UserResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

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

    public function updatePassword(UpdatePasswordRequest $request): JsonResponse
    {
        $user = $request->user();
        if ($user->password_hash === null || ! Hash::check($request->string('current_password')->toString(), $user->password_hash)) {
            throw ValidationException::withMessages([
                'current_password' => ['The current password is incorrect.'],
            ]);
        }

        $user->update(['password_hash' => $request->string('password')->toString()]);

        // Keep the token that authorized this request so the current device
        // remains signed in, but revoke every other session after a password change.
        $currentTokenId = $user->currentAccessToken()?->getKey();
        $user->tokens()
            ->when($currentTokenId !== null, fn ($query) => $query->where('id', '!=', $currentTokenId))
            ->delete();

        return response()->json([
            'success' => true,
            'data' => ['user' => UserResource::make($user->fresh())->resolve()],
            'message' => 'Password updated successfully',
        ]);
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
