<?php

namespace App\Library\Models;

use MongoDB\Laravel\Eloquent\Model;
use App\Identity\Models\User;
use App\Catalog\Models\Book;

class UserBook extends Model
{
    protected $connection = 'mongodb';
    protected $collection = 'user_books';

    protected $fillable = [
        'user_id',
        'book_id',
        'cfi'
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id', '_id');
    }

    public function book()
    {
        return $this->belongsTo(Book::class, 'book_id', '_id');
    }
}
