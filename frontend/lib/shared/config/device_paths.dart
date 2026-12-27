class DevicePaths {
  DevicePaths._();

  static const String epubsDirectory = '/storage/emulated/0/Download/epubs';

  static String epubFile(int bookId) => '$epubsDirectory/$bookId.epub';
}
