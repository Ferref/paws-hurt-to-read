<?php

declare(strict_types=1);

namespace App\Catalog\Infrastructure;

use App\Catalog\Models\Book;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Psr\Log\LoggerInterface;
use Symfony\Component\HttpFoundation\File\File;
use Throwable;

class BookRepository
{
    private const EPUB_FORMAT = 'application/epub+zip';

    public function __construct(private LoggerInterface $logger) {}

    public function fetchBooks(int $firstBookId, int $lastBookId): array
    {
        $providerHost = config('services.book_provider.host');
        $requestedBookIds = implode(',', range($firstBookId, $lastBookId));
        $booksUrl = 'https://'.$providerHost.config('services.book_provider.books_endpoint')
            .'?'.http_build_query(['ids' => $requestedBookIds]);

        try {
            $response = Http::withHeaders([
                'x-rapidapi-host' => $providerHost,
                'x-rapidapi-key' => config('services.book_provider.key'),
            ])->get($booksUrl);

            if ($response->successful()) {
                $books = $response->json('results', []);

                $this->logger->info('Fetched books successfully', ['count' => count($books)]);

                return $books;
            }
        } catch (Throwable $exception) {
            $this->logger->error('Failed to fetch books', ['error' => $exception->getMessage()]);
        }

        return [];
    }

    public function saveBook(array $bookData): void
    {
        Book::updateOrCreate(
            ['id' => $bookData['id']],
            [
                'title' => $bookData['title'],
                'alternative_title' => $bookData['alternative_title'] ?? null,
                'authors' => $bookData['authors'],
                'subjects' => $bookData['subjects'],
                'bookshelves' => $bookData['bookshelves'],
                'formats' => $bookData['formats'],
                'download_count' => $bookData['download_count'] ?? null,
                'issued' => $bookData['issued'] ?? null,
                'summary' => $bookData['summary'] ?? null,
                'reading_ease_score' => $bookData['reading_ease_score'] ?? null,
                'cover_image' => $bookData['cover_image'] ?? null,
                'removed_from_catalog' => $bookData['removed_from_catalog'] ?? null,
            ]
        );
    }

    public function getBookCoversByIdRange(int $firstBookId, int $lastBookId): array
    {
        return Book::whereBetween('id', [$firstBookId, $lastBookId])
            ->orderBy('title', 'asc')
            ->get(['title', 'cover_image'])
            ->toArray();
    }

    public function getBookDetailsById(int $bookId): ?Book
    {
        return Book::where('id', $bookId)->first();
    }

    public function downloadEpubs(): void
    {
        foreach (Book::get() as $book) {
            $epubUrl = $book->formats[self::EPUB_FORMAT] ?? null;

            if (! $epubUrl) {
                $this->logger->info('No EPUB for book', ['id' => $book->id, 'title' => $book->title]);

                continue;
            }

            Storage::put("epubs/{$book->id}.epub", Http::get($epubUrl)->body());

            $this->logger->info('Downloaded EPUB', ['id' => $book->id]);
        }
    }

    public function getEpubFile(int $bookId): File
    {
        $epubPath = "epubs/{$bookId}.epub";

        if (! Storage::exists($epubPath)) {
            abort(Response::HTTP_NOT_FOUND, 'Epub file not found!');
        }

        return new File(Storage::path($epubPath));
    }
}
