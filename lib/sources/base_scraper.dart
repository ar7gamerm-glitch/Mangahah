class MangaItem {
  final String title;
  final String url;
  final String? coverUrl;
  final String? description;
  final List<String> genres;
  final String type; // manga, manhwa, manhua
  final String language; // ar, en
  final String status;
  final double? rating;

  const MangaItem({
    required this.title,
    required this.url,
    this.coverUrl,
    this.description,
    this.genres = const [],
    this.type = 'manga',
    this.language = 'ar',
    this.status = 'unknown',
    this.rating,
  });
}

class ChapterItem {
  final String title;
  final String url;
  final double chapterNumber;

  const ChapterItem({
    required this.title,
    required this.url,
    this.chapterNumber = 0,
  });
}

class BrowseFilter {
  final String query;
  final String? genre;
  final String? type; // manga, manhwa, manhua
  final String? language; // ar, en
  final String? status;
  final int page;

  const BrowseFilter({
    this.query = '',
    this.genre,
    this.type,
    this.language,
    this.status,
    this.page = 1,
  });
}

abstract class BaseScraper {
  String get id;
  String get name;
  String get baseUrl;
  String get language;

  Future<List<MangaItem>> fetchPopular({int page = 1});

  Future<List<MangaItem>> searchAndFilter(BrowseFilter filter);

  Future<MangaItem> fetchMangaDetails(String mangaUrl);

  Future<List<ChapterItem>> fetchChapters(String mangaUrl);

  Future<List<String>> fetchChapterPages(String chapterUrl);
}

