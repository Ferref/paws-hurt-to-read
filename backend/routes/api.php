<?php

declare(strict_types=1);

use App\Catalog\Http\BookController;
use App\Catalog\Http\EpubController;
use App\Identity\Http\AuthController;
use App\Identity\Http\RegistrationController;
use App\Identity\Http\TokenController;
use App\Library\Http\ReadingAnalysisController;
use App\Library\Http\UserBookController;
use Illuminate\Support\Facades\Route;

Route::post('/auth/register', [RegistrationController::class, 'store']);
Route::post('/auth/password/reset', [RegistrationController::class, 'resetPassword']);
Route::post('/auth/login', [AuthController::class, 'store']);
Route::post('/auth/logout', [AuthController::class, 'destroy']);
Route::post('/auth/refresh', [TokenController::class, 'refresh']);

Route::middleware('jwt')->group(function () {
    Route::patch('/auth/users/{user}/email', [RegistrationController::class, 'updateEmail']);
    Route::patch('/auth/users/{user}/password', [RegistrationController::class, 'updatePassword']);

    Route::get('/users/{user}/books', [UserBookController::class, 'index']);
    Route::post('/users/{user}/books/{book}', [UserBookController::class, 'store']);
    Route::post('/users/{user}/uploaded-books', [UserBookController::class, 'upload']);
    Route::delete('/users/{user}/books/{book}', [UserBookController::class, 'destroy']);
    Route::patch('/users/{user}/books/{book}/progress', [UserBookController::class, 'updateProgress']);
    Route::get('/users/{user}/reading-analysis', [ReadingAnalysisController::class, 'show']);

    Route::get('/books/search', [BookController::class, 'search']);
    Route::get('/books/range/{range}', [BookController::class, 'index']);
    Route::get('/books/{id}', [BookController::class, 'show']);

    Route::get('/epubs/{id}', [EpubController::class, 'show']);
});
