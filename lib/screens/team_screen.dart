// lib/screens/team_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/team.dart';
import 'team_detail_screen.dart'; // ← ASSURE-TOI D'AVOIR CE FICHIER

class TeamScreen extends StatefulWidget {
  @override
  _TeamScreenState createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  final ApiService _apiService = ApiService();
  List<Team> _teams = [];
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _yearController = TextEditingController();
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _loadTeams();
  }

  Future<void> _loadTeams() async {
    try {
      _teams = await _apiService.getTeams();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement équipes: $e')),
      );
    }
  }

  Future<void> _addOrUpdateTeam() async {
    if (_nameController.text.isEmpty || _cityController.text.isEmpty || _yearController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Remplis tous les champs !')));
      return;
    }

    try {
      Team team = Team(
        id: _editingId ?? 0,
        name: _nameController.text,
        city: _cityController.text,
        foundedYear: int.parse(_yearController.text),
      );

      if (_editingId == null) {
        await _apiService.createTeam(team);
      } else {
        await _apiService.updateTeam(_editingId!, team);
      }

      _clearFields();
      _loadTeams();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Équipe sauvegardée !')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  Future<void> _deleteTeam(int id) async {
    try {
      await _apiService.deleteTeam(id);
      _loadTeams();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Équipe supprimée')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur suppression')));
    }
  }

  void _editTeam(Team team) {
    _nameController.text = team.name;
    _cityController.text = team.city;
    _yearController.text = team.foundedYear.toString();
    _editingId = team.id;
    setState(() {});
  }

  void _clearFields() {
    _nameController.clear();
    _cityController.clear();
    _yearController.clear();
    _editingId = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion des Équipes'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Nom de l\'équipe', border: OutlineInputBorder())),
                SizedBox(height: 10),
                TextField(controller: _cityController, decoration: InputDecoration(labelText: 'Ville', border: OutlineInputBorder())),
                SizedBox(height: 10),
                TextField(controller: _yearController, decoration: InputDecoration(labelText: 'Année de fondation', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                SizedBox(height: 15),
                ElevatedButton(
                  onPressed: _addOrUpdateTeam,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], padding: EdgeInsets.symmetric(vertical: 15)),
                  child: Text(_editingId == null ? 'Ajouter l\'équipe' : 'Modifier', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
          Expanded(
            child: _teams.isEmpty
                ? Center(child: Text('Aucune équipe', style: TextStyle(fontSize: 18)))
                : ListView.builder(
              itemCount: _teams.length,
              itemBuilder: (context, index) {
                Team team = _teams[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  elevation: 5,
                  child: ListTile(
                    contentPadding: EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[700],
                      child: Text(team.name[0].toUpperCase(), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(team.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text("${team.city} • Fondée en ${team.foundedYear}", style: TextStyle(color: Colors.grey[700])),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => _editTeam(team)),
                        IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteTeam(team.id)),
                      ],
                    ),
                    onTap: () {
                      // CLIC SUR L'ÉQUIPE → PAGE DÉTAIL
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TeamDetailScreen(
                            teamId: team.id,
                            teamName: team.name,
                          ),
                        ),
                      );
                    },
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