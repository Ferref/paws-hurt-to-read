<?php

declare(strict_types=1);

namespace App\Catalog\Infrastructure;

use Illuminate\Support\Facades\Http;
use Psr\Log\LoggerInterface;
use Throwable;

class BookProviderClient
{
    public function __construct(private LoggerInterface $logger) {}

    public function fetchByIds(array $bookIds): array
    {
        return $this->requestBooks(['ids' => implode(',', $bookIds)]);
    }

    public function search(string $searchText): array
    {
        return $this->requestBooks(['search' => $searchText]);
    }

    private function requestBooks(array $queryParameters): array
    {
        $providerHost = config('services.book_provider.host');

        try {
            $response = Http::withHeaders([
                'x-rapidapi-host' => $providerHost,
                'x-rapidapi-key' => config('services.book_provider.key'),
            ])->get(
                'https://'.$providerHost.config('services.book_provider.books_endpoint'),
                $queryParameters
            );

            if ($response->successful()) {
                return $response->json('results', []);
            }

            $this->logger->warning('Book provider rejected the request', [
                'status' => $response->status(),
                'query' => $queryParameters,
            ]);
        } catch (Throwable $exception) {
            $this->logger->error('Failed to reach the book provider', [
                'error' => $exception->getMessage(),
            ]);
        }

        return [];
    }
}
