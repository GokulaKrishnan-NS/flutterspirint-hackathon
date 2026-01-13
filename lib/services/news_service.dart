import 'dart:convert';
import 'package:flutter/services.dart';

class NewsArticle {
  final String title;
  final String source;
  final String summary;

  NewsArticle({required this.title, required this.source, required this.summary});

  static NewsArticle fromJson(Map<String, dynamic> json) => NewsArticle(
        title: json['title'],
        source: json['source'],
        summary: json['summary'],
      );
}

class NewsService {
  static Future<List<NewsArticle>> getNews(String category) async {
    // Simulating network delay
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final String response = await rootBundle.loadString('assets/news_mock.json');
      final data = json.decode(response);
      return (data['articles'] as List).map((a) => NewsArticle.fromJson(a)).toList();
    } catch (e) {
      return [];
    }
  }
}
