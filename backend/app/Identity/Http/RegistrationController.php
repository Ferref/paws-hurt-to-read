<?php

declare(strict_types=1);

namespace App\Identity\Http;

use App\Http\Controllers\Controller;
use App\Identity\Application\TokenService;
use App\Identity\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class RegistrationController extends Controller
{
    public function resetPassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string'],
            'email' => ['required', 'email'],
            'password' => ['required', 'string', 'min:8', 'max:20'],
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
        try {
            $validated = $request->validate([
                'name' => 'required|string|min:3|max:20|unique:users',
                'email' => 'required|string|email|regex:/^[A-Za-z0-9.]+@[A-Za-z0-9]+[.][A-Za-z0-9.]+$/|max:255|unique:users',
                'password' => 'required|string|min:8|max:20',
                'password_confirmation' => 'required|string|min:8|max:20|same:password',
            ]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json(['errors' => $e->errors()], 422);
        }

        $user = new User;
        $user->name = $validated['name'];
        $user->email = $validated['email'];
        $user->password = bcrypt($validated['password']);
        $user->save();

        $tokens = app(TokenService::class)->issueForUser($user);

        return response()->json([
            'message' => 'User registered successfully',
            'access_token' => $tokens['access_token'],
            'refresh_token' => $tokens['refresh_token'],
            'id' => (string) $user->_id,
            'name' => $user->name,
            'email' => $user->email,
        ], 201);
    }

    public function updateEmail(Request $request): JsonResponse
    {
        $user = $request->user();

        try {
            $validated = $request->validate([
                'old_email' => ['required', 'email'],
                'new_email' => ['required', 'email'],
            ]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'errors' => $e->errors(),
            ], 422);
        }

        if ($validated['old_email'] === $validated['new_email']) {
            return response()->json([
                'message' => 'Old email is the same as new email',
            ], 400);
        }

        if ($user->email !== $validated['old_email']) {
            return response()->json([
                'message' => 'Old email does not match',
            ], 400);
        }

        if (
            User::where('email', $validated['new_email'])
                ->where('_id', '!=', $user->_id)
                ->exists()
        ) {
            return response()->json([
                'message' => 'Email already in use',
            ], 409);
        }

        $user->email = $validated['new_email'];
        $user->save();

        return response()->json([
            'message' => 'Email updated successfully',
            'email' => $user->email,
        ], 200);
    }

    public function updatePassword(Request $request, TokenService $tokenService): JsonResponse
    {
        $user = $request->user();

        try {
            $validated = $request->validate([
                'old_password' => 'required',
                'new_password' => 'required|string|min:8|max:20',
                'new_password_confirmation' => 'required|string|min:8|max:20|same:new_password',
            ]);
        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'errors' => $e->errors(),
            ], 422);
        }

        if (! Hash::check($validated['old_password'], $user->password)) {
            return response()->json([
                'errors' => [
                    'old_password' => 'Please provide the correct credentials',
                ],
            ], 401);
        }

        if (Hash::check($validated['new_password'], $user->password)) {
            return response()->json([
                'errors' => [
                    'new_password' => ['New password must be different from the old password'],
                ],
            ], 400);
        }

        $user->password = Hash::make($validated['new_password']);
        $user->save();

        $tokens = $tokenService->rotateTokensForUser($user);

        return response()->json([
            'message' => 'Password updated successfully',
            'access_token' => $tokens['access_token'],
            'refresh_token' => $tokens['refresh_token'],
        ], 200);
    }
}
