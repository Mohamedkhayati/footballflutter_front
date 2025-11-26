// lib/models/team.dart
class Team {
  final int id;
  final String name;
  final String city;
  final int foundedYear;

  Team({
    required this.id,
    required this.name,
    required this.city,
    required this.foundedYear,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'Équipe inconnue',
      city: json['city']?.toString() ?? 'Ville inconnue',
      foundedYear: json['foundedYear'] ?? 1900,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'city': city,
    'foundedYear': foundedYear,
  };
}