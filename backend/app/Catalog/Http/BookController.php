<?php

namespace App\Catalog\Http;

use App\Catalog\Infrastructure\BookRepository;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;

class BookController extends Controller
{
    private BookRepository $bookRepository;

    public function __construct()
    {
        $this->bookRepository = app(BookRepository::class);
    }

    public function show(int $id): JsonResponse
    {
        $book = $this->bookRepository->getBookDetailsById($id);

        return response()->json($book);
    }

    public function index(string $range): JsonResponse
    {
        $ids = explode('-', $range);
        if (count($ids) !== 2) {
            return response()->json(['message' => 'Invalid book range'], 422);
        }

        $min = (int) $ids[0];
        $max = (int) $ids[1];

        $books = $this->bookRepository->getBookCoversByIdRange($min, $max);

        return response()->json($books);
    }
}
