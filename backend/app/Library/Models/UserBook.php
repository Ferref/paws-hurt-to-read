<?php

namespace App\Library\Models;

use App\Catalog\Models\Book;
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

    public function book()
    {
        return $this->belongsTo(Book::class, 'book_id', '_id');
    }
}
