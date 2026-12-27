<?php

namespace App\Catalog\Http;

use App\Catalog\Application\CatalogService;
use App\Http\Controllers\Controller;
use Symfony\Component\HttpFoundation\StreamedResponse;

class EpubController extends Controller
{
    public function __construct(private CatalogService $catalogService) {}

    public function show(int $id): StreamedResponse
    {
        $epubFilePath = $this->catalogService->epubFile($id)->getPathname();

        return response()->streamDownload(
            fn () => readfile($epubFilePath),
            "book_{$id}.epub",
            ['Content-Type' => 'application/epub+zip']
        );
    }
}
