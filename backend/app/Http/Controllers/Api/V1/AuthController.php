<?php

namespace App\Http\Controllers\Api\V1;

use App\Contracts\GoogleIdTokenVerifier;
use App\Exceptions\InvalidCredentials;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\GoogleLoginRequest;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\UserProvisioningService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Symfony\Component\HttpFoundation\Response;

class AuthController extends Controller
{
    public function register(RegisterRequest $request, UserProvisioningService $provisioning): JsonResponse
    {
        $user = $provisioning->register($request->string('full_name')->toString(), $request->string('email')->toString(), $request->string('password')->toString());

        return $this->authenticated($user, 'Đăng ký thành công', Response::HTTP_CREATED);
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $user = User::query()->where('email', strtolower($request->string('email')->toString()))->first();
        if ($user === null || $user->password_hash === null || ! Hash::check($request->string('password')->toString(), $user->password_hash)) {
            throw new InvalidCredentials('Thông tin đăng nhập không chính xác');
        }

        return $this->authenticated($user, 'Đăng nhập thành công');
    }

    public function google(GoogleLoginRequest $request, GoogleIdTokenVerifier $verifier, UserProvisioningService $provisioning): JsonResponse
    {
        $identity = $verifier->verify($request->string('id_token')->toString());
        $user = $provisioning->findOrCreateGoogle($identity);

        return $this->authenticated($user, 'Đăng nhập Google thành công');
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->noContent();
    }

    private function authenticated(User $user, string $message, int $status = Response::HTTP_OK): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => ['user' => UserResource::make($user)->resolve(), 'token' => $user->createToken('mobile')->plainTextToken, 'token_type' => 'Bearer'],
            'message' => $message,
        ], $status);
    }
}
