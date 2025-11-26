// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/match.dart';
import '../models/team.dart';
import 'team_detail_screen.dart';
import 'team_screen.dart';
import 'player_screen.dart';
import 'match_screen.dart';
import 'match_filter_screen.dart'; // ← NOUVEAU : FILTRE PAR DATE
import 'login_screen.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  List<Match> matches = [];
  List<Team> teams = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final m = await _apiService.getMatches();
      final t = await _apiService.getTeams();
      setState(() {
        matches = m;
        teams = t;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement données: $e')),
      );
    }
  }

  String _getTeamName(int id) {
    try {
      return teams.firstWhere((t) => t.id == id).name;
    } catch (e) {
      return "Inconnue";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Football League", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.green[800],
        elevation: 6,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.green[800]),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_soccer, size: 50, color: Colors.white),
                  SizedBox(height: 10),
                  Text('Football League', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ListTile(leading: Icon(Icons.home), title: Text('Dashboard'), onTap: () => Navigator.pop(context)),
            ListTile(leading: Icon(Icons.group), title: Text('Gestion des Équipes'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeamScreen()))),
            ListTile(leading: Icon(Icons.person), title: Text('Gestion des Joueurs'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerScreen()))),
            ListTile(leading: Icon(Icons.event), title: Text('Planifier un Match'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchScreen()))),
            ListTile(
              leading: Icon(Icons.date_range, color: Colors.orange[700]),
              title: Text('Filtrer Matchs par Date'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchFilterScreen())),
            ),
            Divider(height: 30, thickness: 1),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text('Déconnexion', style: TextStyle(color: Colors.red)),
              onTap: () async {
                await Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
              },
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: matches.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sports_soccer, size: 100, color: Colors.grey[400]),
              SizedBox(height: 20),
              Text("Aucun match programmé", style: TextStyle(fontSize: 20, color: Colors.grey[700])),
              Text("Cliquez sur + pour en ajouter un", style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        )
            : ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: matches.length,
          itemBuilder: (ctx, i) {
            final match = matches[i];
            return Card(
              elevation: 8,
              margin: EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                contentPadding: EdgeInsets.all(20),
                leading: CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.green[800],
                  child: Icon(Icons.sports_soccer, size: 38, color: Colors.white),
                ),
                title: Text(
                  "${_getTeamName(match.homeTeamId)} vs ${_getTeamName(match.awayTeamId)}",
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8),
                    Text("Score: ${match.score}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    Text(
                      DateFormat('EEEE dd MMMM yyyy – HH:mm', 'fr_FR').format(match.date),
                      style: TextStyle(color: Colors.grey[700], fontSize: 14),
                    ),
                  ],
                ),
                trailing: Icon(Icons.arrow_forward_ios, color: Colors.green[800], size: 28),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green[800],
        elevation: 10,
        child: Icon(Icons.add, size: 34),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchScreen())),
      ),
    );
  }
}