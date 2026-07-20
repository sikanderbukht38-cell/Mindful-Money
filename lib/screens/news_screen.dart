import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/theme_provider.dart';
import '../services/news_service.dart';
import '../theme.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final NewsService _newsService = NewsService();
  List<NewsArticle> _articles = [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final articles = await _newsService.getFinanceNews();
      setState(() {
        _articles = articles;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load news. Check your connection.';
        _loading = false;
      });
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textColor =
    isDark ? Colors.white : const Color(0xFF111111);
    final subTextColor =
    isDark ? const Color(0xFFAAAAAA) : const Color(0xFF888888);
    final cardColor = isDark ? surfaceDark : surfaceLight;

    return Scaffold(
      backgroundColor: isDark ? bgDark : bgLight,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [darkRed, primaryRed],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(8, 48, 16, 20),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Finance News',
                          style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      Text('Latest money tips & insights',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white70)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _loadNews,
                  icon: const Icon(Icons.refresh,
                      color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                child: CircularProgressIndicator(
                    color: primaryRed))
                : _error.isNotEmpty
                ? Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  const Text('📡',
                      style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  Text(_error,
                      style: GoogleFonts.poppins(
                          color: subTextColor,
                          fontSize: 14),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadNews,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primaryRed,
                        minimumSize: Size.zero,
                        padding:
                        const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12)),
                    child: Text('Retry',
                        style: GoogleFonts.poppins()),
                  ),
                ],
              ),
            )
                : _articles.isEmpty
                ? Center(
                child: Text('No articles found',
                    style: GoogleFonts.poppins(
                        color: subTextColor)))
                : RefreshIndicator(
              onRefresh: _loadNews,
              color: primaryRed,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _articles.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final article = _articles[index];
                  return GestureDetector(
                    onTap: () =>
                        _openUrl(article.url),
                    child: Container(
                      padding:
                      const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius:
                        BorderRadius.circular(16),
                        boxShadow: isDark
                            ? []
                            : [
                          BoxShadow(
                              color: Colors.black
                                  .withOpacity(
                                  0.05),
                              blurRadius: 8)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                    horizontal: 8,
                                    vertical: 3),
                                decoration:
                                BoxDecoration(
                                  color: primaryRed
                                      .withOpacity(
                                      0.1),
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      20),
                                ),
                                child: Text(
                                  article.source,
                                  style: GoogleFonts
                                      .poppins(
                                      fontSize: 11,
                                      color:
                                      primaryRed,
                                      fontWeight:
                                      FontWeight
                                          .w600),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                article.publishedAt,
                                style: GoogleFonts
                                    .poppins(
                                    fontSize: 11,
                                    color:
                                    subTextColor),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            article.title,
                            style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight:
                                FontWeight.w600,
                                color: textColor),
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            article.description,
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: subTextColor,
                                height: 1.5),
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Read more',
                                style: GoogleFonts
                                    .poppins(
                                    fontSize: 12,
                                    color:
                                    primaryRed,
                                    fontWeight:
                                    FontWeight
                                        .w600),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                  Icons
                                      .arrow_forward_ios,
                                  size: 10,
                                  color: primaryRed),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}