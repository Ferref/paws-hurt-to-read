<?php

declare(strict_types=1);

namespace App\Library\Http;

use App\Identity\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Auth;

trait ChecksOwnership
{
    private function isOwner(User $user): bool
    {
        return (string) Auth::id() === (string) $user->getKey();
    }

    private function forbidden(): JsonResponse
    {
        return response()->json(['message' => 'Forbidden'], Response::HTTP_FORBIDDEN);
    }
}
