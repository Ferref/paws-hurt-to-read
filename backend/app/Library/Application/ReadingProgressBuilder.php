<?php

declare(strict_types=1);

namespace App\Library\Application;

use App\Library\Models\UserBook;

class ReadingProgressBuilder
{
    private function __construct(private UserBook $userBook) {}

    public static function for(UserBook $userBook): self
    {
        return new self($userBook);
    }

    public function cfi(array $input): self
    {
        if (array_key_exists('cfi', $input)) {
            $this->userBook->cfi = $input['cfi'];
        }

        return $this;
    }

    public function downloaded(array $input): self
    {
        if (array_key_exists('downloaded', $input)) {
            $this->userBook->downloaded = $input['downloaded'];
        }

        return $this;
    }

    public function readCount(array $input): self
    {
        if (array_key_exists('read_count', $input)) {
            $this->userBook->read_count = ($this->userBook->read_count ?? 0) + $input['read_count'];
        }

        return $this;
    }

    public function build(): UserBook
    {
        $this->userBook->save();

        return $this->userBook;
    }
}
