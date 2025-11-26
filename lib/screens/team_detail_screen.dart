// lib/screens/team_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/player.dart';
import '../models/match.dart';
import '../models/team.dart';

class TeamDetailScreen extends StatefulWidget {
  final int teamId;
  final String teamName;

  const TeamDetailScreen({Key? key, required this.teamId, required this.teamName}) : super(key: key);

  @override
  _TeamDetailScreenState createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  final ApiService _api = ApiService();
  List<Player> players = [];
  List<Match> matches = [];
  List<Team> allTeams = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeamData();
  }

  Future<void> _loadTeamData() async {
    try {
      final p = await _api.getPlayers();
      final m = await _api.getMatches();
      final t = await _api.getTeams();

      setState(() {
        allTeams = t;
        players = p.where((player) => player.teamId == widget.teamId).toList();
        matches = m.where((match) => match.homeTeamId == widget.teamId || match.awayTeamId == widget.teamId).toList();
        isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement: $e')),
      );
      setState(() => isLoading = false);
    }
  }

  String _getTeamName(int id) {
    try {
      return allTeams.firstWhere((t) => t.id == id).name;
    } catch (e) {
      return "Inconnue";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.teamName, style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              labelColor: Colors.green[800],
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.green[800],
              tabs: [
                Tab(text: "Joueurs (${players.length})"),
                Tab(text: "Matchs (${matches.length})"),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Onglet Joueurs
                  players.isEmpty
                      ? Center(child: Text("Aucun joueur"))
                      : ListView.builder(
                    itemCount: players.length,
                    itemBuilder: (_, i) {
                      final p = players[i];
                      return ListTile(
                        leading: CircleAvatar(child: Icon(Icons.person)),
                        title: Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(p.position),
                      );
                    },
                  ),

                  // Onglet Matchs
                  matches.isEmpty
                      ? Center(child: Text("Aucun match"))
                      : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (_, i) {
                      final m = matches[i];
                      final home = _getTeamName(m.homeTeamId);
                      final away = _getTeamName(m.awayTeamId);
                      return Card(
                        margin: EdgeInsets.all(8),
                        child: ListTile(
                          leading: Icon(Icons.sports_soccer, color: Colors.green),
                          title: Text("$home vs $away", style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Score: ${m.score}"),
                              Text(DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(m.date)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}