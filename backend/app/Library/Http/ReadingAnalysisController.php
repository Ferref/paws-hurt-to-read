<?php

declare(strict_types=1);

namespace App\Library\Http;

use App\Catalog\Models\Book;
use App\Http\Controllers\Controller;
use App\Identity\Models\User;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;

class ReadingAnalysisController extends Controller
{
    public function show(Request $request, User $user): JsonResponse
    {
        if ((string) Auth::user()->_id !== (string) $user->_id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $user->load('userBooks.book');

        $ownedBooks = $user->userBooks->map(function ($userBook) {
            $book = $userBook->book;
            $epubPath = Storage::path("epubs/{$book->id}.epub");

            return [
                'id' => (string) $book->id,
                'title' => $book->title,
                'subjects' => $book->subjects ?? [],
                'bookshelves' => $book->bookshelves ?? [],
                'downloaded' => (bool) ($userBook->downloaded ?? false),
                'read_count' => (int) ($userBook->read_count ?? 0),
                'epub_path' => Storage::exists("epubs/{$book->id}.epub")
                    ? $epubPath
                    : null,
            ];
        })->values()->all();

        $catalogBooks = Book::whereNotNull('id')
            ->limit(100)
            ->get(['id', 'title', 'subjects', 'bookshelves', 'cover_image'])
            ->map(function (Book $book) {
                return [
                    'id' => (string) $book->id,
                    'title' => $book->title,
                    'subjects' => $book->subjects ?? [],
                    'bookshelves' => $book->bookshelves ?? [],
                    'cover_image' => $book->cover_image,
                ];
            })->values()->all();

        try {
            $response = Http::timeout((int) config('services.analysis.timeout', 30))->post(
                (string) config('services.analysis.url'),
                [
                    'owned_books' => $ownedBooks,
                    'catalog_books' => $catalogBooks,
                ]
            );
        } catch (ConnectionException $exception) {
            report($exception);

            return response()->json([
                'message' => 'Reading analysis is unavailable',
            ], 503);
        }

        if (! $response->successful()) {
            return response()->json([
                'message' => 'Reading analysis is unavailable',
            ], 503);
        }

        return response()->json($response->json());
    }
}
