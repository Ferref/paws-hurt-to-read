import html
import json
import logging
import os
import re
import sys
import zipfile
from collections import Counter
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse
from logging.handlers import RotatingFileHandler


class BookAnalyzer:
    CATEGORY_LIMIT = 6
    COMMON_WORD_LIMIT = 10
    RECOMMENDATION_LIMIT = 5

    STOP_WORDS = {
        "about", "after", "again", "against", "all", "also", "and", "because",
        "been", "before", "being", "between", "both", "but", "could", "did",
        "does", "each", "from", "have", "her", "him", "his", "how", "into",
        "just", "more", "most", "other", "our", "over", "same", "should",
        "that", "their", "theirs", "them", "then", "there", "these", "they",
        "this", "those", "through", "under", "very", "was", "were", "what",
        "when", "where", "which", "while", "with", "would", "your",
    }

    SUPPORTED_TEXT_FILES = (".html", ".htm", ".xhtml", ".txt")

    def read_epub_words(self, epub_path):
        if not epub_path:
            return Counter()

        epub_file = Path(epub_path)
        if not epub_file.is_file():
            return Counter()

        words = Counter()
        try:
            with zipfile.ZipFile(epub_file) as epub:
                for member in epub.namelist():
                    if not member.lower().endswith(self.SUPPORTED_TEXT_FILES):
                        continue
                    try:
                        content = epub.read(member).decode("utf-8", errors="ignore")
                    except KeyError:
                        continue
                    text = re.sub(r"<[^>]+>", " ", html.unescape(content))
                    for word in re.findall(r"[a-z]{4,}", text.lower()):
                        if word not in self.STOP_WORDS:
                            words[word] += 1
        except (zipfile.BadZipFile, OSError):
            logging.getLogger(__name__).exception(
                "Unable to analyze EPUB %s",
                epub_file,
            )
        return words

    def analyze(self, payload):
        owned_books = payload.get("owned_books", [])
        catalog_books = payload.get("catalog_books", [])
        category_counts = Counter()
        word_counts = Counter()

        owned_ids = set()
        for book in owned_books:
            owned_ids.add(str(book.get("id")))
            for category in book.get("subjects", []) + book.get("bookshelves", []):
                category_name = str(category).strip()
                if category_name:
                    category_counts[category_name] += 1
            word_counts.update(self.read_epub_words(book.get("epub_path")))

        category_entries = category_counts.most_common(self.CATEGORY_LIMIT)
        favorite_categories = {
            category.lower()
            for category, _ in category_entries
        }
        recommendations = []
        for book in catalog_books:
            if str(book.get("id")) in owned_ids:
                continue
            categories = [
                str(category).lower()
                for category in book.get("subjects", []) + book.get("bookshelves", [])
            ]
            if favorite_categories.intersection(categories):
                recommendations.append(book)
            if len(recommendations) == self.RECOMMENDATION_LIMIT:
                break

        return {
            "owned_books": len(owned_books),
            "downloaded_books": sum(
                1 for book in owned_books if book.get("downloaded")
            ),
            "read_books": sum(
                1 for book in owned_books if book.get("read_count", 0) > 0
            ),
            "categories": [
                {"name": name, "value": value}
                for name, value in category_entries
            ],
            "common_words": dict(word_counts.most_common(self.COMMON_WORD_LIMIT)),
            "recommendations": recommendations,
        }


class AnalysisHandler(BaseHTTPRequestHandler):
    def __init__(self, *args, analyzer, **kwargs):
        self.analyzer = analyzer
        super().__init__(*args, **kwargs)

    def do_POST(self):
        if urlparse(self.path).path != "/analyze":
            self.send_error(404)
            return

        content_length = int(self.headers.get("Content-Length", "0"))
        try:
            payload = json.loads(self.rfile.read(content_length))
            response = self.analyzer.analyze(payload)
            status = 200
        except (json.JSONDecodeError, zipfile.BadZipFile, OSError):
            response = {"error": "Invalid analysis request"}
            status = 400
            logging.getLogger(__name__).exception("Invalid reading analysis request")

        body = json.dumps(response).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format_string, *arguments):
        return


def configure_logging():
    log_directory = Path(os.getenv("ANALYSIS_LOG_DIRECTORY", "."))
    log_directory.mkdir(parents=True, exist_ok=True)
    log_file = log_directory / os.getenv(
        "ANALYSIS_LOG_FILE",
        "reading-analysis.log",
    )
    handler = RotatingFileHandler(log_file, maxBytes=10 * 1024 * 1024, backupCount=3)
    logging.basicConfig(
        level=os.getenv("ANALYSIS_LOG_LEVEL", "INFO").upper(),
        format="%(asctime)s %(levelname)s %(name)s %(message)s",
        handlers=[handler],
    )


def main():
    configure_logging()
    host = os.getenv("ANALYSIS_SERVICE_HOST", "127.0.0.1")
    port = int(os.getenv("ANALYSIS_SERVICE_PORT", sys.argv[1] if len(sys.argv) > 1 else "5055"))
    analyzer = BookAnalyzer()
    server = ThreadingHTTPServer(
        (host, port),
        lambda *args, **kwargs: AnalysisHandler(
            *args,
            analyzer=analyzer,
            **kwargs,
        ),
    )
    server.serve_forever()


if __name__ == "__main__":
    main()