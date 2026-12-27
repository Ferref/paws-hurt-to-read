<?php

declare(strict_types=1);

namespace App\Library\Http;

use App\Catalog\Models\Book;
use App\Http\Controllers\Controller;
use App\Identity\Models\User;
use App\Library\Models\UserBook;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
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
            'book_id' => $bookId,
        ], 201);
    }

    public function upload(Request $request, User $user): JsonResponse
    {
        if ((string) Auth::user()->_id !== (string) $user->_id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $validated = $request->validate([
            'epub' => [
                'required',
                'file',
                'mimetypes:application/epub+zip,application/zip',
                'max:51200',
            ],
        ]);

        $bookId = random_int(100000000, 2147483647);
        $title = pathinfo($validated['epub']->getClientOriginalName(), PATHINFO_FILENAME);

        $book = Book::create([
            'id' => $bookId,
            'title' => $title,
            'authors' => [],
            'subjects' => [],
            'bookshelves' => [],
            'formats' => ['application/epub+zip' => 'uploaded'],
            'cover_image' => null,
        ]);

        $path = "epubs/{$bookId}.epub";
        $validated['epub']->storeAs('epubs', "{$bookId}.epub", 'local');

        $userBook = UserBook::create([
            'user_id' => (string) $user->_id,
            'book_id' => (string) $book->_id,
            'cfi' => null,
            'downloaded' => true,
            'read_count' => 0,
        ]);

        return response()->json([
            'success' => true,
            'data' => $userBook,
        ], 201);
    }

    public function updateProgress(Request $request, User $user, Book $book): JsonResponse
    {
        if ((string) Auth::user()->_id !== (string) $user->_id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $validated = $request->validate([
            'cfi' => ['nullable', 'string'],
            'downloaded' => ['sometimes', 'boolean'],
            'read_count' => ['sometimes', 'integer', 'min:0'],
        ]);

        $userBook = UserBook::where('user_id', (string) $user->_id)
            ->where('book_id', (string) $book->_id)
            ->first();

        if (! $userBook) {
            return response()->json(['message' => 'Book not found for user'], 404);
        }

        if (array_key_exists('cfi', $validated)) {
            $userBook->cfi = $validated['cfi'];
        }
        if (array_key_exists('downloaded', $validated)) {
            $userBook->downloaded = $validated['downloaded'];
        }
        if (array_key_exists('read_count', $validated)) {
            $userBook->read_count = ($userBook->read_count ?? 0) + $validated['read_count'];
        }
        $userBook->save();

        return response()->json([
            'success' => true,
            'data' => $userBook,
        ]);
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
