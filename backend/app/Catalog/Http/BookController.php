<?php

namespace App\Catalog\Http;

use App\Catalog\Application\CatalogService;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class BookController extends Controller
{
    private const RANGE_SEPARATOR = '-';

    private const RANGE_BOUNDARY_COUNT = 2;

    private const SEARCH_MIN_LENGTH = 2;

    private const SEARCH_MAX_LENGTH = 100;

    public function __construct(private CatalogService $catalogService) {}

    public function show(int $id): JsonResponse
    {
        $book = $this->catalogService->details($id);

        if ($book === null) {
            return response()->json(['message' => 'Book not found'], Response::HTTP_NOT_FOUND);
        }

        return response()->json($book);
    }

    public function index(string $range): JsonResponse
    {
        $rangeBoundaries = explode(self::RANGE_SEPARATOR, $range);

        if (count($rangeBoundaries) !== self::RANGE_BOUNDARY_COUNT) {
            return response()->json(['message' => 'Invalid book range'], Response::HTTP_UNPROCESSABLE_ENTITY);
        }

        [$firstBookId, $lastBookId] = array_map('intval', $rangeBoundaries);

        return response()->json($this->catalogService->coversInRange($firstBookId, $lastBookId));
    }

    public function search(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'query' => ['required', 'string', 'min:'.self::SEARCH_MIN_LENGTH, 'max:'.self::SEARCH_MAX_LENGTH],
        ]);

        return response()->json($this->catalogService->search($validated['query']));
    }
}
