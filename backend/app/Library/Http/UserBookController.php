<?php

declare(strict_types=1);

namespace App\Library\Http;

use App\Catalog\Models\Book;
use App\Http\Controllers\Controller;
use App\Identity\Models\User;
use App\Library\Models\UserBook;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Auth;

class UserBookController extends Controller
{
    public function index(User $user): JsonResponse
    {
        if ((string) Auth::user()->_id !== (string) $user->_id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $user->load('userBooks.book');

        return response()->json([
            'success' => true,
            'data' => $user,
        ], 200);
    }

    public function store(User $user, Book $book): JsonResponse
    {
        if ((string) Auth::user()->_id !== (string) $user->_id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $exists = UserBook::where('user_id', (string) $user->_id)
            ->where('book_id', (string) $book->_id)
            ->exists();

        if ($exists) {
            return response()->json(['message' => 'Book already added for this user'], 409);
        }

        $userBook = UserBook::firstOrCreate([
            'user_id' => (string) $user->_id,
            'book_id' => (string) $book->_id,
            'cfi' => null,
        ]);

        return response()->json([
            'success' => true,
            'data' => $userBook,
        ], 201);
    }

    public function destroy(User $user, Book $book): JsonResponse
    {
        if ((string) Auth::user()->_id !== (string) $user->_id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $userBook = UserBook::where('user_id', $user->_id)
            ->where('book_id', $book->_id)
            ->first();

        if (! $userBook) {
            return response()->json(['message' => 'Book not found for user'], 404);
        }

        $userBook->delete();

        return response()->json([
            'success' => true,
            'message' => 'Book deleted',
        ], 200);
    }
}
