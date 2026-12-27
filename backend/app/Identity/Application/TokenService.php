<?php

declare(strict_types=1);

namespace App\Identity\Application;

use App\Identity\Models\RefreshToken;
use App\Identity\Models\User;
use DateTimeImmutable;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Lcobucci\JWT\Builder;
use Lcobucci\JWT\JwtFacade;
use Lcobucci\JWT\Signer\Hmac\Sha256;
use Lcobucci\JWT\Signer\Key\InMemory;

class TokenService
{
    private const REFRESH_TOKEN_LENGTH = 64;

    private const ACCESS_TOKEN_LIFETIME = '+45 minutes';

    private const REFRESH_TOKEN_LIFETIME = '+1 month';

    public function issueForUser(User $user): array
    {
        return $this->issueTokens((string) $user->getKey());
    }

    public function refresh(string $plainRefreshToken): array
    {
        $refreshToken = $this->findActiveRefreshToken($plainRefreshToken);

        if (! $refreshToken) {
            abort(Response::HTTP_UNAUTHORIZED);
        }

        $refreshToken->update([
            'revoked_at' => now(),
        ]);

        return $this->issueTokens((string) $refreshToken->user_id);
    }

    public function revoke(string $plainRefreshToken): void
    {
        $this->findActiveRefreshToken($plainRefreshToken)?->update([
            'revoked_at' => now(),
        ]);
    }

    private function findActiveRefreshToken(string $plainRefreshToken): ?RefreshToken
    {
        return RefreshToken::whereNull('revoked_at')
            ->where('expires_at', '>', now())
            ->get()
            ->first(fn ($token) => Hash::check($plainRefreshToken, $token->token));
    }

    private function issueTokens(string $userId): array
    {
        return [
            'access_token' => $this->createAccessToken($userId),
            'refresh_token' => $this->createRefreshToken($userId),
        ];
    }

    private function createRefreshToken(string $userId): string
    {
        $plainRefreshToken = Str::random(self::REFRESH_TOKEN_LENGTH);

        RefreshToken::create([
            'user_id' => $userId,
            'token' => Hash::make($plainRefreshToken),
            'expires_at' => now()->modify(self::REFRESH_TOKEN_LIFETIME),
        ]);

        return $plainRefreshToken;
    }

    private function createAccessToken(string $userId): string
    {
        return (new JwtFacade)->issue(
            new Sha256,
            InMemory::plainText(config('jwt.secret')),
            static fn (Builder $builder, DateTimeImmutable $now) => $builder
                ->issuedBy(config('app.url'))
                ->relatedTo($userId)
                ->issuedAt($now)
                ->expiresAt($now->modify(self::ACCESS_TOKEN_LIFETIME))
        )->toString();
    }

    public function revokeAllForUser(string $userId): void
    {
        RefreshToken::where('user_id', $userId)
            ->whereNull('revoked_at')
            ->update([
                'revoked_at' => now(),
            ]);
    }

    public function rotateTokensForUser(User $user): array
    {
        $this->revokeAllForUser((string) $user->getKey());

        return $this->issueForUser($user);
    }
}
