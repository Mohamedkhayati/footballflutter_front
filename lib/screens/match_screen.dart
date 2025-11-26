// lib/screens/match_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/match.dart';
import '../models/team.dart';

class MatchScreen extends StatefulWidget {
  @override
  _MatchScreenState createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  final ApiService _apiService = ApiService();
  List<Match> _matches = [];
  List<Team> _teams = [];
  Team? _homeTeam;
  Team? _awayTeam;
  DateTime _selectedDate = DateTime.now();
  final _scoreController = TextEditingController();
  int? _editingId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      var matches = await _apiService.getMatches();
      var teams = await _apiService.getTeams();
      setState(() {
        _matches = matches;
        _teams = teams;
        if (_teams.isNotEmpty) {
          _homeTeam = _teams[0];
          _awayTeam = _teams.length > 1 ? _teams[1] : _teams[0];
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  Future<void> _saveMatch() async {
    if (_homeTeam == null || _awayTeam == null) return;

    try {
      Match match = Match(
        id: _editingId ?? 0,
        homeTeamId: _homeTeam!.id,
        awayTeamId: _awayTeam!.id,
        date: _selectedDate,
        score: _scoreController.text.isEmpty ? '0-0' : _scoreController.text,
      );

      if (_editingId == null) {
        await _apiService.createMatch(match);
      } else {
        await _apiService.updateMatch(_editingId!, match);
      }

      _clearForm();
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Match sauvegardé !')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    }
  }

  void _clearForm() {
    _scoreController.clear();
    _selectedDate = DateTime.now();
    _editingId = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Gestion des Matchs')),
      body: _teams.isEmpty
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                DropdownButtonFormField<Team>(
                  value: _homeTeam,
                  items: _teams.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                  onChanged: (v) => setState(() => _homeTeam = v),
                  decoration: InputDecoration(labelText: 'Équipe Domicile'),
                ),
                DropdownButtonFormField<Team>(
                  value: _awayTeam,
                  items: _teams.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                  onChanged: (v) => setState(() => _awayTeam = v),
                  decoration: InputDecoration(labelText: 'Équipe Extérieur'),
                ),
                ListTile(
                  title: Text('Date: ${DateFormat('dd/MM/yyyy HH:mm').format(_selectedDate)}'),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) {
                        setState(() => _selectedDate = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute));
                      }
                    }
                  },
                ),
                TextField(controller: _scoreController, decoration: InputDecoration(labelText: 'Score (ex: 3-1)')),
                ElevatedButton(onPressed: _saveMatch, child: Text('Planifier Match')),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _matches.length,
              itemBuilder: (ctx, i) {
                Match m = _matches[i];
                String home = _teams.firstWhere((t) => t.id == m.homeTeamId, orElse: () => Team(id: 0, name: '?', city: '', foundedYear: 0)).name;
                String away = _teams.firstWhere((t) => t.id == m.awayTeamId, orElse: () => Team(id: 0, name: '?', city: '', foundedYear: 0)).name;
                return Card(
                  child: ListTile(
                    title: Text('$home vs $away'),
                    subtitle: Text('${DateFormat('dd/MM/yyyy HH:mm').format(m.date)} • Score: ${m.score}'),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await _apiService.deleteMatch(m.id);
                        _loadData();
                      },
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