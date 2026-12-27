<?php

namespace App\Identity\Models;

use App\Library\Models\UserBook;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use MongoDB\Laravel\Auth\User as Authenticatable;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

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

    public function userBooks()
    {
        return $this->hasMany(UserBook::class, 'user_id', '_id')->orderBy('created_at', 'desc');
    }
}
