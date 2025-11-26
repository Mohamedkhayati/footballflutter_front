// lib/models/player.dart
class Player {
  final int id;
  final String name;
  final String position;
  final int teamId;

  Player({
    required this.id,
    required this.name,
    required this.position,
    required this.teamId,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? 'Joueur inconnu',
      position: json['position']?.toString() ?? 'Inconnu',
      teamId: (json['team']?['id'] ?? json['teamId']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'position': position,
    'teamId': teamId,
  };
}