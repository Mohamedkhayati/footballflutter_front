// lib/screens/match_filter_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/match.dart';
import '../models/team.dart';

class MatchFilterScreen extends StatefulWidget {
  @override
  _MatchFilterScreenState createState() => _MatchFilterScreenState();
}

class _MatchFilterScreenState extends State<MatchFilterScreen> {
  final ApiService _api = ApiService();
  DateTime? _startDate;
  DateTime? _endDate;
  List<Match> _allMatches = [];
  List<Match> _filteredMatches = [];
  List<Team> _teams = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final matches = await _api.getMatches();
      final teams = await _api.getTeams();
      setState(() {
        _allMatches = matches;
        _teams = teams;
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  void _filterMatches() {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sélectionne les deux dates !')),
      );
      return;
    }

    setState(() {
      _filteredMatches = _allMatches.where((match) {
        return match.date.isAfter(_startDate!.subtract(Duration(days: 1))) &&
            match.date.isBefore(_endDate!.add(Duration(days: 1)));
      }).toList();
    });
  }

  String _getTeamName(int id) {
    try {
      return _teams.firstWhere((t) => t.id == id).name;
    } catch (e) {
      return "Inconnue";
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: Colors.green[800]!),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Filtrer les Matchs par Date", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Sélecteur de dates
            Card(
              elevation: 6,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.calendar_today, color: Colors.green[800]),
                      title: Text(_startDate == null ? "Date de début" : DateFormat('dd/MM/yyyy').format(_startDate!)),
                      trailing: Icon(Icons.arrow_drop_down),
                      onTap: () => _selectDate(context, true),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.calendar_today, color: Colors.green[800]),
                      title: Text(_endDate == null ? "Date de fin" : DateFormat('dd/MM/yyyy').format(_endDate!)),
                      trailing: Icon(Icons.arrow_drop_down),
                      onTap: () => _selectDate(context, false),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _filterMatches,
                      icon: Icon(Icons.search),
                      label: Text("Rechercher les matchs"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[800],
                        padding: EdgeInsets.symmetric(vertical: 15),
                        minimumSize: Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Résultats
            Expanded(
              child: _filteredMatches.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 80, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      _startDate == null ? "Choisis les dates et clique sur Rechercher" : "Aucun match trouvé",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: _filteredMatches.length,
                itemBuilder: (ctx, i) {
                  final match = _filteredMatches[i];
                  return Card(
                    elevation: 6,
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: Colors.green[800],
                        child: Icon(Icons.sports_soccer, color: Colors.white),
                      ),
                      title: Text(
                        "${_getTeamName(match.homeTeamId)} vs ${_getTeamName(match.awayTeamId)}",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Score: ${match.score}", style: TextStyle(fontWeight: FontWeight.w600)),
                          Text(DateFormat('EEEE dd MMMM yyyy – HH:mm', 'fr_FR').format(match.date)),
                        ],
                      ),
                      trailing: Icon(Icons.arrow_forward_ios),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}