<?php

namespace App\Identity\Http;

use App\Http\Controllers\Controller;
use App\Identity\Application\TokenService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class TokenController extends Controller
{
    public function __construct(private TokenService $tokenService) {}

    public function refresh(Request $request): JsonResponse
    {
        $refreshToken = $request->header('X-Refresh-Token');

        if (! $refreshToken) {
            return response()->json(
                ['message' => 'Refresh token missing'],
                Response::HTTP_UNAUTHORIZED
            );
        }

        return response()->json($this->tokenService->refresh($refreshToken), Response::HTTP_OK);
    }
}
