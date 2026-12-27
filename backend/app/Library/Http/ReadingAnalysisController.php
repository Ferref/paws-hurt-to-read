<?php

declare(strict_types=1);

namespace App\Library\Http;

use App\Catalog\Models\Book;
use App\Http\Controllers\Controller;
use App\Identity\Models\User;
use App\Library\Models\UserBook;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;

class ReadingAnalysisController extends Controller
{
    use ChecksOwnership;

    private const CATALOG_SAMPLE_SIZE = 100;

    private const DEFAULT_TIMEOUT_SECONDS = 30;

    public function show(User $user): JsonResponse
    {
        if (! $this->isOwner($user)) {
            return $this->forbidden();
        }

        $user->load('userBooks.book');

        try {
            $response = Http::timeout((int) config('services.analysis.timeout', self::DEFAULT_TIMEOUT_SECONDS))->post(
                (string) config('services.analysis.url'),
                [
                    'owned_books' => $this->ownedBooksPayload($user),
                    'catalog_books' => $this->catalogBooksPayload(),
                ]
            );
        } catch (ConnectionException $exception) {
            report($exception);

            return $this->analysisUnavailable();
        }

        if (! $response->successful()) {
            return $this->analysisUnavailable();
        }

        return response()->json($response->json());
    }

    private function ownedBooksPayload(User $user): array
    {
        return $user->userBooks->map(function (UserBook $userBook) {
            $book = $userBook->book;
            $epubPath = "epubs/{$book->id}.epub";

            return [
                'id' => (string) $book->id,
                'title' => $book->title,
                'subjects' => $book->subjects ?? [],
                'bookshelves' => $book->bookshelves ?? [],
                'downloaded' => (bool) ($userBook->downloaded ?? false),
                'read_count' => (int) ($userBook->read_count ?? 0),
                'epub_path' => Storage::exists($epubPath) ? Storage::path($epubPath) : null,
            ];
        })->values()->all();
    }

    private function catalogBooksPayload(): array
    {
        return Book::whereNotNull('id')
            ->limit(self::CATALOG_SAMPLE_SIZE)
            ->get(['id', 'title', 'subjects', 'bookshelves', 'cover_image'])
            ->map(fn (Book $book) => [
                'id' => (string) $book->id,
                'title' => $book->title,
                'subjects' => $book->subjects ?? [],
                'bookshelves' => $book->bookshelves ?? [],
                'cover_image' => $book->cover_image,
            ])->values()->all();
    }

    private function analysisUnavailable(): JsonResponse
    {
        return response()->json(
            ['message' => 'Reading analysis is unavailable'],
            Response::HTTP_SERVICE_UNAVAILABLE
        );
    }
}
