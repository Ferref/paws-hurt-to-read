<?php

declare(strict_types=1);

namespace App\Identity\Http;

class IdentityRules
{
    private const NAME_MIN_LENGTH = 3;

    private const NAME_MAX_LENGTH = 20;

    private const PASSWORD_MIN_LENGTH = 8;

    private const PASSWORD_MAX_LENGTH = 20;

    private const EMAIL_MAX_LENGTH = 255;

    private const EMAIL_PATTERN = '/^[A-Za-z0-9.]+@[A-Za-z0-9]+[.][A-Za-z0-9.]+$/';

    public static function name(): string
    {
        return sprintf('required|string|min:%d|max:%d', self::NAME_MIN_LENGTH, self::NAME_MAX_LENGTH);
    }

    public static function email(): string
    {
        return sprintf('required|string|email|regex:%s|max:%d', self::EMAIL_PATTERN, self::EMAIL_MAX_LENGTH);
    }

    public static function password(): string
    {
        return sprintf('required|string|min:%d|max:%d', self::PASSWORD_MIN_LENGTH, self::PASSWORD_MAX_LENGTH);
    }
}
