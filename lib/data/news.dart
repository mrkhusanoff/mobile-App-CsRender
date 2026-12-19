import 'dart:convert';

import 'package:http/http.dart' as http;

/// Mirrors `NewsItem` from the web news page (frontend/src/NewsPage.tsx).
class NewsItem {
  const NewsItem({
    required this.gid,
    required this.title,
    required this.date,
    required this.author,
    required this.feedLabel,
    this.excerpt,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    final excerpt = json['excerpt'] as String?;
    return NewsItem(
      gid: json['gid'].toString(),
      title: (json['title'] as String?) ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(
        ((json['date'] as num?) ?? 0).toInt() * 1000,
      ),
      author: (json['author'] as String?) ?? '',
      feedLabel: (json['feedlabel'] as String?) ?? '',
      excerpt: excerpt == null ? null : cleanExcerpt(excerpt),
    );
  }

  final String gid;
  final String title;
  final DateTime date;
  final String author;
  final String feedLabel;

  /// Short summary for the list. Image links are removed.
  final String? excerpt;
}

/// Removes words that start with http:// or https://, such as image links
/// the backend sometimes puts at the start of an excerpt.
String cleanExcerpt(String text) {
  final httpWord = RegExp(r'^https?://', caseSensitive: false);
  return text
      .split(RegExp(r'\s+'))
      .where((word) => !httpWord.hasMatch(word))
      .join(' ')
      .trim();
}

/// Where the news screen gets its data.
abstract class NewsSource {
  /// Latest news for the language code `uz`, `ru` or `en`.
  Future<List<NewsItem>> fetchNews(String languageCode);

  /// Raw Steam BBCode body of one article.
  Future<String> fetchArticleText(String gid, String languageCode);
}

/// Calls the public csrender.uz news API. No sign-in is needed.
class HttpNewsSource implements NewsSource {
  HttpNewsSource({http.Client? client, this.baseUrl = 'https://csrender.uz'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  @override
  Future<List<NewsItem>> fetchNews(String languageCode) async {
    final data = await _getJson(
      Uri.parse('$baseUrl/api/news').replace(
        queryParameters: {'lang': languageCode},
      ),
    );
    final items = (data['items'] as List<dynamic>?) ?? const [];
    return items
        .map((item) => NewsItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<String> fetchArticleText(String gid, String languageCode) async {
    final data = await _getJson(
      Uri.parse('$baseUrl/api/news/${Uri.encodeComponent(gid)}').replace(
        queryParameters: {'lang': languageCode},
      ),
    );
    final item = data['item'] as Map<String, dynamic>?;
    return (item?['contents'] as String?) ?? '';
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('News API returned ${response.statusCode}', uri);
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
