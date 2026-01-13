import 'package:flutter/material.dart';
import '../services/news_service.dart';
import '../theme/app_theme.dart';
import '../widgets/reference_card.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  List<NewsArticle> _articles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    final news = await NewsService.getNews('tech');
    if (mounted) {
      setState(() {
        _articles = news;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
           const Padding(
            padding: EdgeInsets.only(bottom: 24.0, top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Industry News', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                SizedBox(height: 4),
                Text("Latest updates from your field", style: TextStyle(color: AppTheme.slate500)),
              ],
            ),
          ),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_articles.isEmpty)
             const Center(child: Text("No news available at the moment."))
          else
            ..._articles.map((article) => ReferenceCard(
              padding: const EdgeInsets.all(0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image placeholder or color block
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.indigo100,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: const Center(child: Icon(Icons.article, size: 48, color: AppTheme.indigo500)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(article.source, style: const TextStyle(color: AppTheme.indigo600, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(article.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                        const SizedBox(height: 8),
                        Text(article.summary, style: const TextStyle(color: AppTheme.slate600, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
        ],
      ),
    );
  }
}
