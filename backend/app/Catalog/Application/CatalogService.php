<?php

declare(strict_types=1);

namespace App\Catalog\Application;

use App\Catalog\Infrastructure\BookProviderClient;
use App\Catalog\Infrastructure\BookRepository;
use App\Catalog\Models\Book;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Symfony\Component\HttpFoundation\File\File;

class CatalogService
{
    private const EPUB_FORMAT = 'application/epub+zip';

    private const GUARD_CACHE_STORE = 'file';

    public function __construct(
        private BookRepository $bookRepository,
        private BookProviderClient $providerClient,
    ) {}

    public function coversInRange(int $firstBookId, int $lastBookId): array
    {
        $missingBookIds = array_diff(
            range($firstBookId, $lastBookId),
            $this->bookRepository->storedIdsInRange($firstBookId, $lastBookId)
        );

        if ($missingBookIds !== [] && $this->isFirstAttempt("range.{$firstBookId}-{$lastBookId}")) {
            $this->bookRepository->saveMany($this->providerClient->fetchByIds($missingBookIds));
        }

        return $this->bookRepository->getBookCoversByIdRange($firstBookId, $lastBookId);
    }

    public function details(int $bookId): ?Book
    {
        $book = $this->bookRepository->findById($bookId);

        if ($book !== null) {
            return $book;
        }

        $this->bookRepository->saveMany($this->providerClient->fetchByIds([$bookId]));

        return $this->bookRepository->findById($bookId);
    }

    public function search(string $searchText): array
    {
        $resultLimit = (int) config('services.catalog.search_result_limit');
        $storedCovers = $this->bookRepository->searchCoversByTitle($searchText, $resultLimit);

        $needsProviderSearch = $storedCovers->count() < (int) config('services.catalog.search_min_stored_results');

        if ($needsProviderSearch && $this->isFirstAttempt('search.'.md5(mb_strtolower($searchText)))) {
            $this->bookRepository->saveMany($this->providerClient->search($searchText));
        }

        return $this->bookRepository
            ->searchCoversByTitle($searchText, $resultLimit)
            ->toArray();
    }

    public function epubFile(int $bookId): File
    {
        if (! $this->bookRepository->hasEpub($bookId)) {
            $this->bookRepository->storeEpub($bookId, $this->downloadEpub($bookId));
        }

        return $this->bookRepository->getEpubFile($bookId);
    }

    private function downloadEpub(int $bookId): string
    {
        $epubUrl = $this->details($bookId)?->formats[self::EPUB_FORMAT] ?? null;

        if ($epubUrl === null) {
            abort(Response::HTTP_NOT_FOUND, 'Epub file not found!');
        }

        try {
            $epubResponse = Http::get($epubUrl);
        } catch (ConnectionException $connectionException) {
            report($connectionException);

            abort(Response::HTTP_BAD_GATEWAY, 'Epub download failed');
        }

        if ($epubResponse->failed()) {
            abort(Response::HTTP_BAD_GATEWAY, 'Epub download failed');
        }

        return $epubResponse->body();
    }

    private function isFirstAttempt(string $attemptKey): bool
    {
        return Cache::store(self::GUARD_CACHE_STORE)->add(
            "catalog.{$attemptKey}",
            true,
            now()->addMinutes((int) config('services.catalog.retry_after_minutes'))
        );
    }
}
