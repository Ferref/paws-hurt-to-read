import os
from dataclasses import dataclass
from pathlib import Path

DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 5055
DEFAULT_LOG_DIRECTORY = "."
DEFAULT_LOG_FILE = "reading-analysis.log"
DEFAULT_LOG_LEVEL = "INFO"
DEFAULT_LOG_MAX_BYTES = 10 * 1024 * 1024
DEFAULT_LOG_BACKUP_COUNT = 3
DEFAULT_CATEGORY_LIMIT = 6
DEFAULT_COMMON_WORD_LIMIT = 10
DEFAULT_RECOMMENDATION_LIMIT = 5
DEFAULT_MIN_WORD_LENGTH = 4
DEFAULT_STOP_WORDS_LANGUAGE = "en"
DEFAULT_TEXT_FILE_EXTENSIONS = ".html,.htm,.xhtml,.txt"


@dataclass(frozen=True)
class AnalysisSettings:
    host: str
    port: int
    log_directory: Path
    log_file: str
    log_level: str
    log_max_bytes: int
    log_backup_count: int
    category_limit: int
    common_word_limit: int
    recommendation_limit: int
    min_word_length: int
    stop_words_language: str
    text_file_extensions: tuple

    @classmethod
    def from_environment(cls, port_from_command_line=None):
        default_port = port_from_command_line or DEFAULT_PORT
        text_file_extensions = os.getenv(
            "ANALYSIS_TEXT_FILE_EXTENSIONS",
            DEFAULT_TEXT_FILE_EXTENSIONS,
        )

        return cls(
            host=os.getenv("ANALYSIS_SERVICE_HOST", DEFAULT_HOST),
            port=int(os.getenv("ANALYSIS_SERVICE_PORT", default_port)),
            log_directory=Path(os.getenv("ANALYSIS_LOG_DIRECTORY", DEFAULT_LOG_DIRECTORY)),
            log_file=os.getenv("ANALYSIS_LOG_FILE", DEFAULT_LOG_FILE),
            log_level=os.getenv("ANALYSIS_LOG_LEVEL", DEFAULT_LOG_LEVEL).upper(),
            log_max_bytes=int(os.getenv("ANALYSIS_LOG_MAX_BYTES", DEFAULT_LOG_MAX_BYTES)),
            log_backup_count=int(
                os.getenv("ANALYSIS_LOG_BACKUP_COUNT", DEFAULT_LOG_BACKUP_COUNT)
            ),
            category_limit=int(
                os.getenv("ANALYSIS_CATEGORY_LIMIT", DEFAULT_CATEGORY_LIMIT)
            ),
            common_word_limit=int(
                os.getenv("ANALYSIS_COMMON_WORD_LIMIT", DEFAULT_COMMON_WORD_LIMIT)
            ),
            recommendation_limit=int(
                os.getenv("ANALYSIS_RECOMMENDATION_LIMIT", DEFAULT_RECOMMENDATION_LIMIT)
            ),
            min_word_length=int(
                os.getenv("ANALYSIS_MIN_WORD_LENGTH", DEFAULT_MIN_WORD_LENGTH)
            ),
            stop_words_language=os.getenv(
                "ANALYSIS_STOP_WORDS_LANGUAGE", DEFAULT_STOP_WORDS_LANGUAGE
            ),
            text_file_extensions=tuple(text_file_extensions.split(",")),
        )
