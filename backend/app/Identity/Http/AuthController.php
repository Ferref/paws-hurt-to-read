<?php

namespace App\Identity\Http;

use App\Http\Controllers\Controller;
use App\Identity\Application\AuthenticatedUserPayload;
use App\Identity\Application\TokenService;
use App\Identity\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function __construct(private TokenService $tokenService) {}

    public function store(Request $request): JsonResponse
    {
        try {
            $validated = $request->validate([
                'name' => IdentityRules::name().'|exists:users,name',
                'password' => IdentityRules::password(),
            ]);

            $user = User::where('name', $validated['name'])->first();

            if (! $user || ! Hash::check($validated['password'], $user->password)) {
                throw ValidationException::withMessages([
                    'message' => ['The provided credentials are incorrect.'],
                ]);
            }
        } catch (ValidationException $validationException) {
            return response()->json(
                ['errors' => $validationException->errors()],
                Response::HTTP_UNAUTHORIZED
            );
        }

        $tokens = $this->tokenService->issueForUser($user);

        return response()->json(
            AuthenticatedUserPayload::make($user, $tokens, 'User logged in successfully'),
            Response::HTTP_CREATED
        );
    }

    public function destroy(Request $request): JsonResponse
    {
        $plainRefreshToken = $request->header('X-Refresh-Token')
            ?? $request->string('refresh_token')->toString();

        $this->tokenService->revoke($plainRefreshToken);

        return response()->json(['message' => 'Logged out'], Response::HTTP_OK);
    }
}
