<?php

declare(strict_types=1);

namespace App\Catalog\Infrastructure;

use App\Catalog\Models\Book;
use Illuminate\Support\Arr;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\File\File;

class BookRepository
{
    private const EPUB_DIRECTORY = 'epubs';

    public function findById(int $bookId): ?Book
    {
        return Book::where('id', $bookId)->first();
    }

    public function findManyByIds(array $bookIds): Collection
    {
        return Book::whereIn('id', $bookIds)->get();
    }

    public function storedIdsInRange(int $firstBookId, int $lastBookId): array
    {
        return Book::whereBetween('id', [$firstBookId, $lastBookId])
            ->get(['id'])
            ->pluck('id')
            ->all();
    }

    public function getBookCoversByIdRange(int $firstBookId, int $lastBookId): array
    {
        return Book::whereBetween('id', [$firstBookId, $lastBookId])
            ->orderBy('title', 'asc')
            ->get(['title', 'cover_image'])
            ->toArray();
    }

    public function searchCoversByTitle(string $searchText, int $limit): Collection
    {
        return Book::where('title', 'like', '%'.$searchText.'%')
            ->orderBy('title', 'asc')
            ->limit($limit)
            ->get(['title', 'cover_image']);
    }

    public function saveMany(array $booksData): void
    {
        $savedFields = (new Book)->getFillable();

        foreach ($booksData as $bookData) {
            Book::updateOrCreate(
                ['id' => $bookData['id']],
                Arr::only($bookData, $savedFields)
            );
        }
    }

    public function hasEpub(int $bookId): bool
    {
        return Storage::exists($this->epubPath($bookId));
    }

    public function storeEpub(int $bookId, string $epubContent): void
    {
        Storage::put($this->epubPath($bookId), $epubContent);
    }

    public function getEpubFile(int $bookId): File
    {
        return new File(Storage::path($this->epubPath($bookId)));
    }

    private function epubPath(int $bookId): string
    {
        return self::EPUB_DIRECTORY."/{$bookId}.epub";
    }
}
