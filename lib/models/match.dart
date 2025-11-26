// lib/models/match.dart
import 'package:intl/intl.dart';

class Match {
  final int id;
  final int homeTeamId;
  final int awayTeamId;
  final DateTime date;
  final String score;

  Match({
    required this.id,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.date,
    required this.score,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id'] ?? 0,
      homeTeamId: json['homeTeam']?['id'] ?? json['homeTeamId'] ?? 0,
      awayTeamId: json['awayTeam']?['id'] ?? json['awayTeamId'] ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      score: json['score']?.toString() ?? '0-0',
    );
  }

  Map<String, dynamic> toJson() => {
    'homeTeamId': homeTeamId,
    'awayTeamId': awayTeamId,
    'date': DateFormat('yyyy-MM-ddTHH:mm:ss').format(date),
    'score': score,
  };
}