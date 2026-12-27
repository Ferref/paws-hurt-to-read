<?php

declare(strict_types=1);

namespace App\Library\Http;

use App\Catalog\Models\Book;
use App\Http\Controllers\Controller;
use App\Identity\Models\User;
use App\Library\Application\ReadingProgressBuilder;
use App\Library\Models\UserBook;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class UserBookController extends Controller
{
    use ChecksOwnership;

    private const MAX_EPUB_SIZE_KILOBYTES = 51200;

    private const MIN_UPLOADED_BOOK_ID = 100000000;

    private const MAX_UPLOADED_BOOK_ID = 2147483647;

    private const EPUB_FORMAT = 'application/epub+zip';

    private const EPUB_DIRECTORY = 'epubs';

    private const EPUB_DISK = 'local';

    public function index(User $user): JsonResponse
    {
        if (! $this->isOwner($user)) {
            return $this->forbidden();
        }

        $user->load('userBooks.book');

        return response()->json([
            'success' => true,
            'data' => $user,
        ], Response::HTTP_OK);
    }

    public function store(User $user, Book $book): JsonResponse
    {
        if (! $this->isOwner($user)) {
            return $this->forbidden();
        }

        if ($this->findUserBook($user, $book)) {
            return response()->json(
                ['message' => 'Book already added for this user'],
                Response::HTTP_CONFLICT
            );
        }

        $userBook = UserBook::create([
            'user_id' => (string) $user->getKey(),
            'book_id' => (string) $book->getKey(),
            'cfi' => null,
        ]);

        return response()->json([
            'success' => true,
            'data' => $userBook,
        ], Response::HTTP_CREATED);
    }

    public function upload(Request $request, User $user): JsonResponse
    {
        if (! $this->isOwner($user)) {
            return $this->forbidden();
        }

        $validated = $request->validate([
            'epub' => [
                'required',
                'file',
                'mimetypes:'.self::EPUB_FORMAT.',application/zip',
                'max:'.self::MAX_EPUB_SIZE_KILOBYTES,
            ],
        ]);

        $epubFile = $validated['epub'];
        $bookId = random_int(self::MIN_UPLOADED_BOOK_ID, self::MAX_UPLOADED_BOOK_ID);

        $book = Book::create([
            'id' => $bookId,
            'title' => pathinfo($epubFile->getClientOriginalName(), PATHINFO_FILENAME),
            'authors' => [],
            'subjects' => [],
            'bookshelves' => [],
            'formats' => [self::EPUB_FORMAT => 'uploaded'],
            'cover_image' => null,
        ]);

        $epubFile->storeAs(self::EPUB_DIRECTORY, "{$bookId}.epub", self::EPUB_DISK);

        $userBook = UserBook::create([
            'user_id' => (string) $user->getKey(),
            'book_id' => (string) $book->getKey(),
            'cfi' => null,
            'downloaded' => true,
            'read_count' => 0,
        ]);

        return response()->json([
            'success' => true,
            'data' => $userBook,
            'book_id' => $bookId,
        ], Response::HTTP_CREATED);
    }

    public function updateProgress(Request $request, User $user, Book $book): JsonResponse
    {
        if (! $this->isOwner($user)) {
            return $this->forbidden();
        }

        $validated = $request->validate([
            'cfi' => ['nullable', 'string'],
            'downloaded' => ['sometimes', 'boolean'],
            'read_count' => ['sometimes', 'integer', 'min:0'],
        ]);

        $userBook = $this->findUserBook($user, $book);

        if (! $userBook) {
            return $this->bookNotFoundForUser();
        }

        $updatedUserBook = ReadingProgressBuilder::for($userBook)
            ->cfi($validated)
            ->downloaded($validated)
            ->readCount($validated)
            ->build();

        return response()->json([
            'success' => true,
            'data' => $updatedUserBook,
        ]);
    }

    public function destroy(User $user, Book $book): JsonResponse
    {
        if (! $this->isOwner($user)) {
            return $this->forbidden();
        }

        $userBook = $this->findUserBook($user, $book);

        if (! $userBook) {
            return $this->bookNotFoundForUser();
        }

        $userBook->delete();

        return response()->json([
            'success' => true,
            'message' => 'Book deleted',
        ], Response::HTTP_OK);
    }

    private function findUserBook(User $user, Book $book): ?UserBook
    {
        return UserBook::where('user_id', (string) $user->getKey())
            ->where('book_id', (string) $book->getKey())
            ->first();
    }

    private function bookNotFoundForUser(): JsonResponse
    {
        return response()->json(['message' => 'Book not found for user'], Response::HTTP_NOT_FOUND);
    }
}
