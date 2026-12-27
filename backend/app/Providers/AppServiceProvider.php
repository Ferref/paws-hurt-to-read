<?php

declare(strict_types=1);

namespace App\Providers;

use App\Catalog\Models\Book;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        Route::bind('book', function (string $catalogBookId) {
            return Book::where('id', (int) $catalogBookId)->firstOrFail();
        });
    }
}
