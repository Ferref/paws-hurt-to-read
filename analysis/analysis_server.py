import json
import logging
import zipfile
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from logging.handlers import RotatingFileHandler
from urllib.parse import urlparse

ANALYZE_PATH = "/analyze"
JSON_CONTENT_TYPE = "application/json"
RESPONSE_ENCODING = "utf-8"
LOG_FORMAT = "%(asctime)s %(levelname)s %(name)s %(message)s"

logger = logging.getLogger(__name__)


class AnalysisHandler(BaseHTTPRequestHandler):
    def __init__(self, *handler_arguments, analyzer, **handler_options):
        self.analyzer = analyzer
        super().__init__(*handler_arguments, **handler_options)

    def do_POST(self):
        if urlparse(self.path).path != ANALYZE_PATH:
            self.send_error(HTTPStatus.NOT_FOUND)
            return

        request_length = int(self.headers.get("Content-Length", "0"))

        try:
            request_payload = json.loads(self.rfile.read(request_length))
            response_payload = self.analyzer.analyze(request_payload)
            status = HTTPStatus.OK
        except (json.JSONDecodeError, zipfile.BadZipFile, OSError):
            response_payload = {"error": "Invalid analysis request"}
            status = HTTPStatus.BAD_REQUEST
            logger.exception("Invalid reading analysis request")

        self._send_json(status, response_payload)

    def log_message(self, format_string, *format_arguments):
        return

    def _send_json(self, status, response_payload):
        body = json.dumps(response_payload).encode(RESPONSE_ENCODING)

        self.send_response(status)
        self.send_header("Content-Type", JSON_CONTENT_TYPE)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def configure_logging(settings):
    settings.log_directory.mkdir(parents=True, exist_ok=True)

    file_handler = RotatingFileHandler(
        settings.log_directory / settings.log_file,
        maxBytes=settings.log_max_bytes,
        backupCount=settings.log_backup_count,
    )

    logging.basicConfig(
        level=settings.log_level,
        format=LOG_FORMAT,
        handlers=[file_handler],
    )


def serve(settings, analyzer):
    def build_handler(*handler_arguments, **handler_options):
        return AnalysisHandler(*handler_arguments, analyzer=analyzer, **handler_options)

    server = ThreadingHTTPServer((settings.host, settings.port), build_handler)
    server.serve_forever()
