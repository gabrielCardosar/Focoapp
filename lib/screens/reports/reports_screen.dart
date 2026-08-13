import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/daily_stats.dart';
import '../../services/firestore_service.dart';

class ReportsScreen extends StatelessWidget {
  final String uid;
  const ReportsScreen({super.key, required this.uid});

  static const int _daysToShow = 7;

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService(uid);
    return Scaffold(
      body: StreamBuilder<List<DailyStats>>(
        stream: service.dailyStatsStream(days: _daysToShow),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: AppColors.black));
          }

          final byDate = {for (final s in snapshot.data!) s.date: s};
          final days = List.generate(_daysToShow, (i) {
            final d = DateTime.now().subtract(Duration(days: i));
            final id = _dateId(d);
            return byDate[id] ?? DailyStats.empty(id);
          });

          final maxFocus = _maxOf(days.map((d) => d.focusMinutes));
          final maxBreak = _maxOf(days.map((d) => d.breakMinutes));
          final maxCards = _maxOf(days.map((d) => d.flashcardsReviewed));
          final maxNotes = _maxOf(days.map((d) => d.notesCreated));

          final totalFocus = days.fold<int>(0, (sum, d) => sum + d.focusMinutes);
          final totalCards = days.fold<int>(0, (sum, d) => sum + d.flashcardsReviewed);
          final totalNotes = days.fold<int>(0, (sum, d) => sum + d.notesCreated);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _WeekSummary(totalFocusMinutes: totalFocus, totalCards: totalCards, totalNotes: totalNotes),
              const SizedBox(height: 28),
              Text('Últimos $_daysToShow dias', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              for (int i = 0; i < days.length; i++) ...[
                _DayReportCard(
                  date: DateTime.now().subtract(Duration(days: i)),
                  stats: days[i],
                  maxFocus: maxFocus,
                  maxBreak: maxBreak,
                  maxCards: maxCards,
                  maxNotes: maxNotes,
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        },
      ),
    );
  }

  static int _maxOf(Iterable<int> values) {
    var max = 0;
    for (final v in values) {
      if (v > max) max = v;
    }
    return max == 0 ? 1 : max;
  }

  static String _dateId(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}

class _WeekSummary extends StatelessWidget {
  final int totalFocusMinutes;
  final int totalCards;
  final int totalNotes;

  const _WeekSummary({
    required this.totalFocusMinutes,
    required this.totalCards,
    required this.totalNotes,
  });

  @override
  Widget build(BuildContext context) {
    final hours = totalFocusMinutes ~/ 60;
    final minutes = totalFocusMinutes % 60;
    final focusLabel = hours > 0 ? '${hours}h ${minutes}min' : '${minutes}min';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(child: _SummaryItem(value: focusLabel, label: 'em foco')),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(child: _SummaryItem(value: '$totalCards', label: 'flashcards')),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(child: _SummaryItem(value: '$totalNotes', label: 'anotações')),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  const _SummaryItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.greyLight, fontSize: 12)),
      ],
    );
  }
}

class _DayReportCard extends StatelessWidget {
  final DateTime date;
  final DailyStats stats;
  final int maxFocus;
  final int maxBreak;
  final int maxCards;
  final int maxNotes;

  const _DayReportCard({
    required this.date,
    required this.stats,
    required this.maxFocus,
    required this.maxBreak,
    required this.maxCards,
    required this.maxNotes,
  });

  String get _label {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(date.year, date.month, date.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return 'Hoje';
    if (diff == 1) return 'Ontem';
    const weekdays = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];
    final w = weekdays[date.weekday - 1];
    return '$w, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = stats.focusMinutes == 0 &&
        stats.breakMinutes == 0 &&
        stats.flashcardsReviewed == 0 &&
        stats.notesCreated == 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 12),
          if (isEmpty)
            Text('Sem atividade', style: Theme.of(context).textTheme.bodyMedium)
          else ...[
            _MetricBar(label: 'Foco', value: stats.focusMinutes, max: maxFocus, unit: 'min'),
            const SizedBox(height: 8),
            _MetricBar(label: 'Descanso', value: stats.breakMinutes, max: maxBreak, unit: 'min'),
            const SizedBox(height: 8),
            _MetricBar(label: 'Flashcards', value: stats.flashcardsReviewed, max: maxCards, unit: ''),
            const SizedBox(height: 8),
            _MetricBar(label: 'Anotações', value: stats.notesCreated, max: maxNotes, unit: ''),
          ],
        ],
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final String unit;

  const _MetricBar({required this.label, required this.value, required this.max, required this.unit});

  @override
  Widget build(BuildContext context) {
    final fraction = (value / max).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 78,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(height: 10, decoration: BoxDecoration(
                    color: AppColors.greyBackground,
                    borderRadius: BorderRadius.circular(3),
                  )),
                  Container(
                    height: 10,
                    width: constraints.maxWidth * fraction,
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 46,
          child: Text(
            unit.isEmpty ? '$value' : '$value $unit',
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
