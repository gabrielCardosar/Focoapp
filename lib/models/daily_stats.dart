/// Estatísticas de um único dia (id no formato yyyy-MM-dd).
class DailyStats {
  final String date;
  final int focusMinutes;
  final int breakMinutes;
  final int flashcardsReviewed;
  final int notesCreated;

  DailyStats({
    required this.date,
    required this.focusMinutes,
    required this.breakMinutes,
    required this.flashcardsReviewed,
    required this.notesCreated,
  });

  factory DailyStats.empty(String date) {
    return DailyStats(date: date, focusMinutes: 0, breakMinutes: 0, flashcardsReviewed: 0, notesCreated: 0);
  }

  factory DailyStats.fromMap(String id, Map<String, dynamic> map) {
    return DailyStats(
      date: map['date'] as String? ?? id,
      focusMinutes: (map['focusMinutes'] as num?)?.toInt() ?? 0,
      breakMinutes: (map['breakMinutes'] as num?)?.toInt() ?? 0,
      flashcardsReviewed: (map['flashcardsReviewed'] as num?)?.toInt() ?? 0,
      notesCreated: (map['notesCreated'] as num?)?.toInt() ?? 0,
    );
  }
}
