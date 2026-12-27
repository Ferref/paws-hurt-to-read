<?php

namespace App\Catalog\Http;

use App\Catalog\Infrastructure\BookRepository;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class BookController extends Controller
{
    private const RANGE_SEPARATOR = '-';

    private const RANGE_BOUNDARY_COUNT = 2;

    public function __construct(private BookRepository $bookRepository) {}

    public function show(int $id): JsonResponse
    {
        return response()->json($this->bookRepository->getBookDetailsById($id));
    }

    public function index(string $range): JsonResponse
    {
        $rangeBoundaries = explode(self::RANGE_SEPARATOR, $range);

        if (count($rangeBoundaries) !== self::RANGE_BOUNDARY_COUNT) {
            return response()->json(['message' => 'Invalid book range'], Response::HTTP_UNPROCESSABLE_ENTITY);
        }

        [$firstBookId, $lastBookId] = array_map('intval', $rangeBoundaries);

        return response()->json(
            $this->bookRepository->getBookCoversByIdRange($firstBookId, $lastBookId)
        );
    }
}
