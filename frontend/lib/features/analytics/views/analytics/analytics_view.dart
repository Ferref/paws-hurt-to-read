import 'package:flutter/material.dart';

import 'package:frontend/features/analytics/views/analytics/line_chart_widget.dart';
import 'package:frontend/features/analytics/views/analytics/radar_chart_widget.dart';
import 'package:frontend/features/analytics/views/analytics/recommendations_widget.dart';
import 'package:frontend/features/analytics/views/analytics/section_title_widget.dart';
import 'package:frontend/features/analytics/views/analytics/stats_widget.dart';
import 'package:frontend/main.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/features/library/models/user_book.dart';
import 'package:frontend/features/catalog/models/book.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  List<UserBook> ownedBooks = [];
  List<String> categories = [];
  List<double> categoryValues = [];
  Map<String, int> commonWords = {};
  List<Book> recommendations = [];
  int ownedBookCount = 0;
  int downloadedBookCount = 0;
  int readBookCount = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    try {
      final books = await getIt<AuthService>().getBooks();
      final analysis = await getIt<AuthService>().getReadingAnalysis();
      final categoryEntries =
          (analysis['categories'] as List<dynamic>? ?? const [])
              .map((category) => Map<String, dynamic>.from(category as Map))
              .toList();
      final wordEntries = Map<String, dynamic>.from(
        analysis['common_words'] as Map? ?? {},
      );
      final suggestedBooks =
          (analysis['recommendations'] as List<dynamic>? ?? const [])
              .map(
                (book) => Book.fromJson(Map<String, dynamic>.from(book as Map)),
              )
              .toList();

      if (!mounted) return;
      setState(() {
        ownedBooks = books;
        ownedBookCount =
            (analysis['owned_books'] as num?)?.toInt() ?? books.length;
        downloadedBookCount =
            (analysis['downloaded_books'] as num?)?.toInt() ?? 0;
        readBookCount = (analysis['read_books'] as num?)?.toInt() ?? 0;
        categories = categoryEntries
            .map((entry) => entry['name'].toString())
            .toList();
        categoryValues = categoryEntries
            .map((entry) => (entry['value'] as num).toDouble())
            .toList();
        commonWords = wordEntries.map(
          (word, count) => MapEntry(word, (count as num).toInt()),
        );
        recommendations = suggestedBooks;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Container(
        color: Theme.of(context).canvasColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            StatsWidget(
              context: context,
              theme: Theme.of(context),
              ownedBooks: ownedBookCount,
              downloadedBooks: downloadedBookCount,
              readBooks: readBookCount,
            ),
            const SizedBox(height: 40),
            SectionTitleWidget(context: context, text: "How about genres?"),
            const SizedBox(height: 10),
            if (categories.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Not enough category data yet'),
              )
            else
              RadarChartWidget(
                context: context,
                categories: categories,
                categoryValues: categoryValues,
              ),
            const SizedBox(height: 50),
            SectionTitleWidget(
              context: context,
              text: "Are your books well-spoken?",
            ),
            const SizedBox(height: 10),
            if (commonWords.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Reading word analysis is not available yet'),
              )
            else
              LineChartWidget(commonWords: commonWords, context: context),
            const SizedBox(height: 50),
            SectionTitleWidget(context: context, text: "You may also like"),
            const SizedBox(height: 10),
            RecommendationsWidget(
              context: context,
              recommendations: recommendations,
            ),
          ],
        ),
      ),
    );
  }
}
