import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String source;
  final String publishedAt;
  final String imageUrl;

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.source,
    required this.publishedAt,
    required this.imageUrl,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? '',
      description: json['description'] ?? 'No description available',
      url: json['url'] ?? '',
      source: json['source']?['name'] ?? 'Unknown',
      publishedAt: _formatDate(json['publishedAt'] ?? ''),
      imageUrl: json['urlToImage'] ?? '',
    );
  }

  static String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inHours < 1) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '';
    }
  }
}

class NewsService {
  static const String _apiKey = '2f54f629e8224350891b8b193ff96c2a';
  static const String _baseUrl = 'https://newsapi.org/v2/everything';

  List<NewsArticle> _cachedArticles = [];
  DateTime? _lastFetched;

  Future<List<NewsArticle>> getFinanceNews() async {
    if (_cachedArticles.isNotEmpty &&
        _lastFetched != null &&
        DateTime.now().difference(_lastFetched!).inMinutes < 30) {
      return _cachedArticles;
    }

    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('news_cache');
    final cachedTime = prefs.getInt('news_cache_time');

    if (cached != null && cachedTime != null) {
      final age = DateTime.now().millisecondsSinceEpoch - cachedTime;
      if (age < 1800000) {
        final list = jsonDecode(cached) as List;
        _cachedArticles = list
            .map((e) => NewsArticle.fromJson(e as Map<String, dynamic>))
            .toList();
        return _cachedArticles;
      }
    }

    try {
      final uri = Uri.parse(_baseUrl).replace(queryParameters: {
        'q': 'personal finance money saving budget subscription',
        'language': 'en',
        'sortBy': 'publishedAt',
        'pageSize': '20',
        'apiKey': _apiKey,
      });

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final articles = data['articles'] as List;

        _cachedArticles = articles
            .where((a) =>
        a['title'] != null &&
            a['title'] != '[Removed]' &&
            a['url'] != null)
            .map((a) => NewsArticle.fromJson(a as Map<String, dynamic>))
            .toList();

        _lastFetched = DateTime.now();

        await prefs.setString('news_cache', jsonEncode(articles));
        await prefs.setInt('news_cache_time',
            DateTime.now().millisecondsSinceEpoch);

        return _cachedArticles;
      }
    } catch (e) {
      if (_cachedArticles.isNotEmpty) return _cachedArticles;
    }

    return [];
  }
}