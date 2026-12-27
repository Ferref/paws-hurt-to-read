<?php

declare(strict_types=1);

namespace App\Identity\Application;

use App\Identity\Models\User;

class AuthenticatedUserPayload
{
    public static function make(User $user, array $tokens, string $message): array
    {
        return [
            'message' => $message,
            'access_token' => $tokens['access_token'],
            'refresh_token' => $tokens['refresh_token'],
            'id' => (string) $user->getKey(),
            'name' => $user->name,
            'email' => $user->email,
        ];
    }
}
