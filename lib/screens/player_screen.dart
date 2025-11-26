// lib/screens/player_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/player.dart';
import '../models/team.dart';

class PlayerScreen extends StatefulWidget {
  @override
  _PlayerScreenState createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final ApiService _apiService = ApiService();
  List<Player> _players = [];
  List<Team> _teams = [];
  Team? _selectedTeam;
  final _nameController = TextEditingController();
  final _positionController = TextEditingController();
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      var players = await _apiService.getPlayers();
      var teams = await _apiService.getTeams();
      setState(() {
        _players = players;
        _teams = teams;
        if (_teams.isNotEmpty) _selectedTeam = _teams[0];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  Future<void> _savePlayer() async {
    if (_selectedTeam == null) return;

    try {
      Player player = Player(
        id: _editingId ?? 0,
        name: _nameController.text,
        position: _positionController.text,
        teamId: _selectedTeam!.id,
      );

      if (_editingId == null) {
        await _apiService.createPlayer(player);
      } else {
        await _apiService.updatePlayer(_editingId!, player);
      }

      _clearForm();
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Joueur sauvegardé !')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  void _editPlayer(Player player) async {
    var team = _teams.firstWhere((t) => t.id == player.teamId, orElse: () => _teams[0]);
    setState(() {
      _nameController.text = player.name;
      _positionController.text = player.position;
      _selectedTeam = team;
      _editingId = player.id;
    });
  }

  void _clearForm() {
    _nameController.clear();
    _positionController.clear();
    _selectedTeam = _teams.isNotEmpty ? _teams[0] : null;
    _editingId = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Gestion des Joueurs')),
      body: _teams.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Nom du joueur')),
                TextField(controller: _positionController, decoration: InputDecoration(labelText: 'Poste (ex: Attaquant)')),
                DropdownButtonFormField<Team>(
                  value: _selectedTeam,
                  items: _teams.map((team) => DropdownMenuItem(value: team, child: Text(team.name))).toList(),
                  onChanged: (value) => setState(() => _selectedTeam = value),
                  decoration: InputDecoration(labelText: 'Équipe'),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _savePlayer,
                  child: Text(_editingId == null ? 'Ajouter' : 'Modifier'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _players.length,
              itemBuilder: (ctx, i) {
                Player p = _players[i];
                String teamName = _teams.firstWhere((t) => t.id == p.teamId, orElse: () => Team(id: 0, name: 'Inconnue', city: '', foundedYear: 0)).name;
                return Card(
                  child: ListTile(
                    title: Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$teamName • ${p.position}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => _editPlayer(p)),
                        IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () async {
                          await _apiService.deletePlayer(p.id);
                          _loadData();
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}