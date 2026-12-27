import html
import logging
import re
import sys
import zipfile
from collections import Counter
from pathlib import Path

from analysis_server import configure_logging, serve
from settings import AnalysisSettings
from stop_words import get_stop_words

HTML_TAG_PATTERN = re.compile(r"<[^>]+>")
LICENSE_START_PATTERN = re.compile(r"\*\*\* ?START OF (?:THE|THIS) PROJECT GUTENBERG EBOOK.*?\*\*\*", re.DOTALL)
LICENSE_END_PATTERN = re.compile(r"\*\*\* ?END OF (?:THE|THIS) PROJECT GUTENBERG EBOOK")
TEXT_ENCODING = "utf-8"

logger = logging.getLogger(__name__)


class BookAnalyzer:
    def __init__(self, settings, stop_words):
        self.settings = settings
        self.stop_words = stop_words
        self.word_pattern = re.compile(rf"[a-z]{{{settings.min_word_length},}}")

    def analyze(self, payload):
        owned_books = payload.get("owned_books", [])
        catalog_books = payload.get("catalog_books", [])

        top_categories = self._count_categories(owned_books).most_common(
            self.settings.category_limit
        )
        favorite_categories = {name.lower() for name, count in top_categories}
        owned_book_ids = {str(book.get("id")) for book in owned_books}

        return {
            "owned_books": len(owned_books),
            "downloaded_books": sum(1 for book in owned_books if book.get("downloaded")),
            "read_books": sum(1 for book in owned_books if book.get("read_count", 0) > 0),
            "categories": [
                {"name": name, "value": count} for name, count in top_categories
            ],
            "common_words": dict(
                self._count_words(owned_books).most_common(self.settings.common_word_limit)
            ),
            "recommendations": self._recommend(
                catalog_books,
                owned_book_ids,
                favorite_categories,
            ),
        }

    def _count_categories(self, owned_books):
        category_counts = Counter()

        for book in owned_books:
            for category in self._categories_of(book):
                category_name = str(category).strip()
                if category_name:
                    category_counts[category_name] += 1

        return category_counts

    def _count_words(self, owned_books):
        word_counts = Counter()

        for book in owned_books:
            word_counts.update(self._read_epub_words(book.get("epub_path")))

        return word_counts

    def _recommend(self, catalog_books, owned_book_ids, favorite_categories):
        recommendations = []

        for book in catalog_books:
            if len(recommendations) == self.settings.recommendation_limit:
                break

            if str(book.get("id")) in owned_book_ids:
                continue

            book_categories = {str(category).lower() for category in self._categories_of(book)}
            if favorite_categories.intersection(book_categories):
                recommendations.append(book)

        return recommendations

    def _categories_of(self, book):
        return book.get("subjects", []) + book.get("bookshelves", [])

    def _read_epub_words(self, epub_path):
        if not epub_path or not Path(epub_path).is_file():
            return Counter()

        try:
            with zipfile.ZipFile(epub_path) as epub:
                book_text = self._strip_license(self._read_epub_text(epub))
        except (zipfile.BadZipFile, OSError):
            logger.exception("Unable to analyze EPUB %s", epub_path)
            return Counter()

        return Counter(self._extract_words(book_text))

    def _read_epub_text(self, epub):
        member_texts = []

        for member_name in epub.namelist():
            if member_name.lower().endswith(self.settings.text_file_extensions):
                content = epub.read(member_name).decode(TEXT_ENCODING, errors="ignore")
                member_texts.append(HTML_TAG_PATTERN.sub(" ", html.unescape(content)))

        return " ".join(member_texts)

    def _strip_license(self, book_text):
        start_match = LICENSE_START_PATTERN.search(book_text)
        end_match = LICENSE_END_PATTERN.search(book_text)

        book_start = start_match.end() if start_match else 0
        book_end = end_match.start() if end_match else len(book_text)

        return book_text[book_start:book_end]

    def _extract_words(self, book_text):
        return [
            word
            for word in self.word_pattern.findall(book_text.lower())
            if word not in self.stop_words
        ]


def main():
    port_from_command_line = int(sys.argv[1]) if len(sys.argv) > 1 else None
    settings = AnalysisSettings.from_environment(port_from_command_line)

    configure_logging(settings)

    analyzer = BookAnalyzer(
        settings,
        frozenset(get_stop_words(settings.stop_words_language)),
    )
    serve(settings, analyzer)


if __name__ == "__main__":
    main()
