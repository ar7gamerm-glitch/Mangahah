
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' as html_parser;

import 'base_scraper.dart';

class SourceTemplateConfig {
  final String popularPath;
  final String searchPathTemplate; // مثال: /?s={query}&page={page}
  final String itemSelector;
  final String titleSelector;
  final String urlSelector;
  final String coverSelector;
  final String descriptionSelector;
  final String chapterItemSelector;
  final String chapterTitleSelector;
  final String chapterUrlSelector;
  final String pageImageSelector;

  const SourceTemplateConfig({
    this.popularPath = '/',
    this.searchPathTemplate = '/?s={query}&page={page}',
    this.itemSelector = 'article',
    this.titleSelector = 'h2, h3, a',
    this.urlSelector = 'a',
    this.coverSelector = 'img',
    this.descriptionSelector = '.description, .summary, p',
    this.chapterItemSelector = '.chapter-list li a, ul.chapters li a',
    this.chapterTitleSelector = 'a',
    this.chapterUrlSelector = 'a',
    this.pageImageSelector = '.reading-content img, .chapter-images img, img',
  });

  Map<String, dynamic> toJson() => {
        'popularPath': popularPath,
        'searchPathTemplate': searchPathTemplate,
        'itemSelector': itemSelector,
        'titleSelector': titleSelector,
        'urlSelector': urlSelector,
        'coverSelector': coverSelector,
        'descriptionSelector': descriptionSelector,
        'chapterItemSelector': chapterItemSelector,
        'chapterTitleSelector': chapterTitleSelector,
        'chapterUrlSelector': chapterUrlSelector,
        'pageImageSelector': pageImageSelector,
      };

  String toJsonString() => jsonEncode(toJson());

  factory SourceTemplateConfig.fromJsonString(String raw) {
    if (raw.trim().isEmpty) return const SourceTemplateConfig();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return SourceTemplateConfig(
      popularPath: (map['popularPath'] as String?) ?? '/',
      searchPathTemplate:
          (map['searchPathTemplate'] as String?) ?? '/?s={query}&page={page}',
      itemSelector: (map['itemSelector'] as String?) ?? 'article',
      titleSelector: (map['titleSelector'] as String?) ?? 'h2, h3, a',
      urlSelector: (map['urlSelector'] as String?) ?? 'a',
      coverSelector: (map['coverSelector'] as String?) ?? 'img',
      descriptionSelector:
          (map['descriptionSelector'] as String?) ?? '.description, .summary, p',
      chapterItemSelector: (map['chapterItemSelector'] as String?) ??
          '.chapter-list li a, ul.chapters li a',
      chapterTitleSelector: (map['chapterTitleSelector'] as String?) ?? 'a',
      chapterUrlSelector: (map['chapterUrlSelector'] as String?) ?? 'a',
      pageImageSelector: (map['pageImageSelector'] as String?) ??
          '.reading-content img, .chapter-images img, img',
    );
  }
}

class TemplateScraper extends BaseScraper {
  @override
  final String id;
  @override
  final String name;
  @override
  final String baseUrl;
  @override
  final String language;
  final SourceTemplateConfig config;
  final Dio _dio;

  TemplateScraper({
    required this.id,
    required this.name,
    required this.baseUrl,
    required this.language,
    required this.config,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                headers: {
                  'User-Agent':
                      'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 Chrome/120.0.0.0 Mobile Safari/537.36',
                },
              ),
            );

  String _resolveUrl(String href) {
    final trimmed = href.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanBase =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final cleanPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$cleanBase$cleanPath';
  }

  String? _extractImageUrl(dynamic element) {
    if (element == null) return null;
    for (final attr in ['data-src', 'data-lazy-src', 'srcset', 'src']) {
      final val = element.attributes[attr]?.trim();
      if (val != null && val.isNotEmpty) {
        final firstUrl = val.split(',').first.trim().split(' ').first.trim();
        if (firstUrl.isNotEmpty) return _resolveUrl(firstUrl);
      }
    }
    return null;
  }

  @override
  Future<List<MangaItem>> fetchPopular({int page = 1}) async {
    final target = _resolveUrl(config.popularPath);
    final res = await _dio.get<String>(target);
    return _parseMangaList(res.data ?? '');
  }

  @override
  Future<List<MangaItem>> searchAndFilter(BrowseFilter filter) async {
    final encodedQuery = Uri.encodeComponent(filter.query.trim());
    final path = config.searchPathTemplate
        .replaceAll('{query}', encodedQuery)
        .replaceAll('{page}', filter.page.toString());
    final res = await _dio.get<String>(_resolveUrl(path));
    var items = _parseMangaList(res.data ?? '');

    if (filter.type != null && filter.type!.isNotEmpty) {
      items = items.where((m) => m.type == filter.type).toList();
    }
    if (filter.status != null && filter.status!.isNotEmpty) {
      items = items.where((m) => m.status == filter.status).toList();
    }
    return items;
  }

  List<MangaItem> _parseMangaList(String htmlString) {
    final doc = html_parser.parse(htmlString);
    final nodes = doc.querySelectorAll(config.itemSelector);
    final results = <MangaItem>[];

    for (final node in nodes) {
      final titleEl = node.querySelector(config.titleSelector);
      final linkEl = node.querySelector(config.urlSelector) ??
          (node.localName == 'a' ? node : null);
      final coverEl = node.querySelector(config.coverSelector);

      final title = (titleEl?.text ?? linkEl?.text ?? '').trim();
      final href = linkEl?.attributes['href'] ?? '';
      final url = _resolveUrl(href);
      if (title.isEmpty || url.isEmpty) continue;

      results.add(
        MangaItem(
          title: title,
          url: url,
          coverUrl: _extractImageUrl(coverEl),
          language: language,
        ),
      );
    }
    return results;
  }

  @override
  Future<MangaItem> fetchMangaDetails(String mangaUrl) async {
    final res = await _dio.get<String>(_resolveUrl(mangaUrl));
    final doc = html_parser.parse(res.data ?? '');
    final title = doc.querySelector(config.titleSelector)?.text.trim() ?? '';
    final desc =
        doc.querySelector(config.descriptionSelector)?.text.trim() ?? '';
    final cover = _extractImageUrl(doc.querySelector(config.coverSelector));

    return MangaItem(
      title: title.isEmpty ? mangaUrl : title,
      url: _resolveUrl(mangaUrl),
      coverUrl: cover,
      description: desc.isEmpty ? null : desc,
      language: language,
    );
  }

  @override
  Future<List<ChapterItem>> fetchChapters(String mangaUrl) async {
    final res = await _dio.get<String>(_resolveUrl(mangaUrl));
    final doc = html_parser.parse(res.data ?? '');
    final nodes = doc.querySelectorAll(config.chapterItemSelector);
    final chapters = <ChapterItem>[];

    for (final node in nodes) {
      final linkEl =
          node.localName == 'a' ? node : node.querySelector(config.chapterUrlSelector);
      final titleEl = node.querySelector(config.chapterTitleSelector) ?? linkEl;
      final title = (titleEl?.text ?? '').trim();
      final url = _resolveUrl(linkEl?.attributes['href'] ?? '');
      if (title.isEmpty || url.isEmpty) continue;

      final numMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(title);
      final chapNum = double.tryParse(numMatch?.group(1) ?? '0') ?? 0;

      chapters.add(
        ChapterItem(
          title: title,
          url: url,
          chapterNumber: chapNum,
        ),
      );
    }
    return chapters;
  }

  @override
  Future<List<String>> fetchChapterPages(String chapterUrl) async {
    final res = await _dio.get<String>(_resolveUrl(chapterUrl));
    final doc = html_parser.parse(res.data ?? '');
    final imgs = doc.querySelectorAll(config.pageImageSelector);
    final pages = <String>[];

    for (final img in imgs) {
      final src = _extractImageUrl(img);
      if (src != null && src.isNotEmpty) {
        pages.add(src);
      }
    }
    return pages;
  }
}
