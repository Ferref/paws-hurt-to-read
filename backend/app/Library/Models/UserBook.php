<?php

namespace App\Library\Models;

use App\Catalog\Models\Book;
use App\Identity\Models\User;
use MongoDB\Laravel\Eloquent\Model;

class UserBook extends Model
{
    protected $connection = 'mongodb';

    protected $collection = 'user_books';

    protected $fillable = [
        'user_id',
        'book_id',
        'cfi',
        'downloaded',
        'read_count',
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
