class ReadingProgressBodyBuilder {
  final Map<String, dynamic> _body = {};

  ReadingProgressBodyBuilder cfi(String? cfi) => _set('cfi', cfi);

  ReadingProgressBodyBuilder downloaded(bool? downloaded) =>
      _set('downloaded', downloaded);

  ReadingProgressBodyBuilder readCount(int? readCount) =>
      _set('read_count', readCount);

  Map<String, dynamic> build() => Map.unmodifiable(_body);

  ReadingProgressBodyBuilder _set(String key, Object? value) {
    if (value != null) {
      _body[key] = value;
    }
    return this;
  }
}
