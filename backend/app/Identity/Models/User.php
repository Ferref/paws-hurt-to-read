<?php

namespace App\Identity\Models;

use App\Library\Models\UserBook;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Notifications\Notifiable;
use MongoDB\Laravel\Auth\User as Authenticatable;

class User extends Authenticatable
{
    use HasFactory, Notifiable;

    private const KEY_BYTE_LENGTH = 12;

    protected $connection = 'mongodb';

    protected $fillable = [
        'name',
        'email',
        'password',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    protected $primaryKey = '_id';

    public $incrementing = false;

    protected $keyType = 'string';

    public static function newKey(): string
    {
        return bin2hex(random_bytes(self::KEY_BYTE_LENGTH));
    }

    public function userBooks()
    {
        return $this->hasMany(UserBook::class, 'user_id', '_id')->orderBy('created_at', 'desc');
    }
}
