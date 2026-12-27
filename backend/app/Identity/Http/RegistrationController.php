<?php

declare(strict_types=1);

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
use MongoDB\BSON\ObjectId;

class RegistrationController extends Controller
{
    public function __construct(private TokenService $tokenService) {}

    public function resetPassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string'],
            'email' => ['required', 'email'],
            'password' => IdentityRules::password(),
            'password_confirmation' => ['required', 'same:password'],
        ]);

        $user = User::where('name', $validated['name'])
            ->where('email', $validated['email'])
            ->first();

        if (! $user) {
            throw ValidationException::withMessages([
                'email' => ['The name and email do not match an account.'],
            ]);
        }

        $user->password = Hash::make($validated['password']);
        $user->save();

        return response()->json(['message' => 'Password reset successfully']);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => IdentityRules::name().'|unique:users',
            'email' => IdentityRules::email().'|unique:users',
            'password' => IdentityRules::password(),
            'password_confirmation' => IdentityRules::password().'|same:password',
        ]);

        $user = new User;
        $user->_id = (string) new ObjectId;
        $user->name = $validated['name'];
        $user->email = $validated['email'];
        $user->password = bcrypt($validated['password']);
        $user->save();

        $tokens = $this->tokenService->issueForUser($user);

        return response()->json(
            AuthenticatedUserPayload::make($user, $tokens, 'User registered successfully'),
            Response::HTTP_CREATED
        );
    }

    public function updateEmail(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'old_email' => ['required', 'email'],
            'new_email' => ['required', 'email'],
        ]);

        if ($validated['old_email'] === $validated['new_email']) {
            return response()->json([
                'message' => 'Old email is the same as new email',
            ], Response::HTTP_BAD_REQUEST);
        }

        if ($user->email !== $validated['old_email']) {
            return response()->json([
                'message' => 'Old email does not match',
            ], Response::HTTP_BAD_REQUEST);
        }

        $emailInUse = User::where('email', $validated['new_email'])
            ->where('_id', '!=', $user->getKey())
            ->exists();

        if ($emailInUse) {
            return response()->json([
                'message' => 'Email already in use',
            ], Response::HTTP_CONFLICT);
        }

        $user->email = $validated['new_email'];
        $user->save();

        return response()->json([
            'message' => 'Email updated successfully',
            'email' => $user->email,
        ], Response::HTTP_OK);
    }

    public function updatePassword(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'old_password' => 'required',
            'new_password' => IdentityRules::password(),
            'new_password_confirmation' => IdentityRules::password().'|same:new_password',
        ]);

        if (! Hash::check($validated['old_password'], $user->password)) {
            return response()->json([
                'errors' => [
                    'old_password' => 'Please provide the correct credentials',
                ],
            ], Response::HTTP_UNAUTHORIZED);
        }

        if (Hash::check($validated['new_password'], $user->password)) {
            return response()->json([
                'errors' => [
                    'new_password' => ['New password must be different from the old password'],
                ],
            ], Response::HTTP_BAD_REQUEST);
        }

        $user->password = Hash::make($validated['new_password']);
        $user->save();

        $tokens = $this->tokenService->rotateTokensForUser($user);

        return response()->json([
            'message' => 'Password updated successfully',
            'access_token' => $tokens['access_token'],
            'refresh_token' => $tokens['refresh_token'],
        ], Response::HTTP_OK);
    }
}
