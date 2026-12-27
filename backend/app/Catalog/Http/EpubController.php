<?php

namespace App\Catalog\Http;

use App\Catalog\Infrastructure\BookRepository;
use App\Http\Controllers\Controller;
use Symfony\Component\HttpFoundation\StreamedResponse;

class EpubController extends Controller
{
    public function __construct(private BookRepository $bookRepository) {}

    public function show(int $id): StreamedResponse
    {
        $epubFilePath = $this->bookRepository->getEpubFile($id)->getPathname();

        return response()->streamDownload(
            fn () => readfile($epubFilePath),
            "book_{$id}.epub",
            ['Content-Type' => 'application/epub+zip']
        );
    }
}
