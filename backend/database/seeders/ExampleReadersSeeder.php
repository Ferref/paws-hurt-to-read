<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Catalog\Models\Book;
use App\Identity\Models\User;
use App\Library\Models\UserBook;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;

class ExampleReadersSeeder extends Seeder
{
    public const PASSWORD = 'paws-demo-1234';

    private const READERS = [
        [
            'name' => 'bookworm_anna',
            'email' => 'anna@example.com',
            'favorite_shelf' => 'Category: Classics of Literature',
            'owned_book_count' => 8,
            'read_book_count' => 6,
        ],
        [
            'name' => 'scifi_sam',
            'email' => 'sam@example.com',
            'favorite_shelf' => 'Category: Science-Fiction & Fantasy',
            'owned_book_count' => 6,
            'read_book_count' => 3,
        ],
        [
            'name' => 'history_hank',
            'email' => 'hank@example.com',
            'favorite_shelf' => 'Category: History - American',
            'owned_book_count' => 6,
            'read_book_count' => 2,
        ],
        [
            'name' => 'casual_cara',
            'email' => 'cara@example.com',
            'favorite_shelf' => 'Category: Novels',
            'owned_book_count' => 3,
            'read_book_count' => 0,
        ],
        [
            'name' => 'new_nina',
            'email' => 'nina@example.com',
            'favorite_shelf' => 'Category: Novels',
            'owned_book_count' => 0,
            'read_book_count' => 0,
        ],
    ];

    private const MAX_READ_COUNT_PER_BOOK = 3;

    public function run(): void
    {
        foreach (self::READERS as $reader) {
            $user = $this->createReader($reader['name'], $reader['email']);

            $this->fillLibrary(
                $user,
                $reader['favorite_shelf'],
                $reader['owned_book_count'],
                $reader['read_book_count'],
            );
        }
    }

    private function createReader(string $name, string $email): User
    {
        $user = User::firstOrNew(['name' => $name]);

        if (! $user->exists) {
            $user->_id = User::newKey();
        }

        $user->email = $email;
        $user->password = self::PASSWORD;
        $user->save();

        return $user;
    }

    private function fillLibrary(User $user, string $favoriteShelf, int $ownedBookCount, int $readBookCount): void
    {
        UserBook::where('user_id', (string) $user->getKey())->delete();

        if ($ownedBookCount === 0) {
            return;
        }

        $ownedBooks = Book::where('bookshelves', $favoriteShelf)
            ->orderBy('id')
            ->limit($ownedBookCount)
            ->get();

        foreach ($ownedBooks->values() as $position => $book) {
            $isRead = $position < $readBookCount;

            UserBook::create([
                'user_id' => (string) $user->getKey(),
                'book_id' => $book->getKey(),
                'cfi' => null,
                'downloaded' => Storage::exists("epubs/{$book->id}.epub"),
                'read_count' => $isRead ? 1 + $position % self::MAX_READ_COUNT_PER_BOOK : 0,
            ]);
        }
    }
}
