<?php

declare(strict_types=1);

namespace App\Providers;

use Illuminate\Support\Facades\Route;

use Illuminate\Support\ServiceProvider;
use Psr\Log\LoggerInterface as Logger;
use App\Catalog\Infrastructure\BookRepository;
use App\Catalog\Models\Book;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(BookRepository::class, function ($app) {
            return new BookRepository(
                $this->app->make(Logger::class));
        }); 
    }

    public function boot(): void
    {
        Route::bind('book', function ($value) {
            return Book::where('_id', (int) $value)->firstOrFail();
        });
    }
}
