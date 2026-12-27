import 'package:flutter/material.dart';

import 'package:frontend/features/analytics/views/analytics/line_chart_widget.dart';
import 'package:frontend/features/analytics/views/analytics/radar_chart_widget.dart';
import 'package:frontend/features/analytics/views/analytics/recommendations_widget.dart';
import 'package:frontend/features/analytics/views/analytics/section_title_widget.dart';
import 'package:frontend/features/analytics/views/analytics/stats_widget.dart';
import 'package:frontend/main.dart';
import 'package:frontend/features/authentication/services/auth_service.dart';
import 'package:frontend/features/catalog/models/book.dart';

const double _statsSpacing = 40;
const double _sectionSpacing = 50;
const double _titleSpacing = 10;

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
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
      final authService = getIt<AuthService>();
      final books = await authService.getBooks();
      final analysis = await authService.getReadingAnalysis();

      if (!mounted) {
        return;
      }

      setState(() {
        _applyAnalysis(analysis, fallbackOwnedBookCount: books.length);
        loading = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() => loading = false);
    }
  }

  void _applyAnalysis(
    Map<String, dynamic> analysis, {
    required int fallbackOwnedBookCount,
  }) {
    final categoryEntries =
        (analysis['categories'] as List<dynamic>? ?? const [])
            .map((category) => Map<String, dynamic>.from(category as Map))
            .toList();
    final wordEntries = Map<String, dynamic>.from(
      analysis['common_words'] as Map? ?? {},
    );

    ownedBookCount =
        (analysis['owned_books'] as num?)?.toInt() ?? fallbackOwnedBookCount;
    downloadedBookCount = (analysis['downloaded_books'] as num?)?.toInt() ?? 0;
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
    recommendations =
        (analysis['recommendations'] as List<dynamic>? ?? const [])
            .map(
              (book) => Book.fromJson(Map<String, dynamic>.from(book as Map)),
            )
            .toList();
  }

  Widget _buildPlaceholder(String message) {
    return Padding(padding: const EdgeInsets.all(16), child: Text(message));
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
          children: [
            StatsWidget(
              ownedBooks: ownedBookCount,
              downloadedBooks: downloadedBookCount,
              readBooks: readBookCount,
            ),
            const SizedBox(height: _statsSpacing),
            const SectionTitleWidget(text: 'How about genres?'),
            const SizedBox(height: _titleSpacing),
            if (categories.isEmpty)
              _buildPlaceholder('Not enough category data yet')
            else
              RadarChartWidget(
                categories: categories,
                categoryValues: categoryValues,
              ),
            const SizedBox(height: _sectionSpacing),
            const SectionTitleWidget(text: 'Are your books well-spoken?'),
            const SizedBox(height: _titleSpacing),
            if (commonWords.isEmpty)
              _buildPlaceholder('Reading word analysis is not available yet')
            else
              LineChartWidget(commonWords: commonWords),
            const SizedBox(height: _sectionSpacing),
            const SectionTitleWidget(text: 'You may also like'),
            const SizedBox(height: _titleSpacing),
            RecommendationsWidget(recommendations: recommendations),
          ],
        ),
      ),
    );
  }
}
