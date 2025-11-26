import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/team.dart';
import '../models/player.dart';
import '../models/match.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';  // Change to 'http://localhost:8080' for physical device

  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('token', token);
  }

  Future<void> removeToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
  }

  Future<http.Response> _makeRequest(String endpoint, String method, {Map<String, dynamic>? body}) async {
    String? token = await getToken();
    var headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    var uri = Uri.parse('$baseUrl$endpoint');

    switch (method) {
      case 'GET':
        return http.get(uri, headers: headers);
      case 'POST':
        return http.post(uri, headers: headers, body: jsonEncode(body));
      case 'PUT':
        return http.put(uri, headers: headers, body: jsonEncode(body));
      case 'DELETE':
        return http.delete(uri, headers: headers);
      default:
        throw Exception('Invalid method');
    }
  }

  // Auth
  // ← REMPLACE CETTE MÉTHODE ENTIÈRE DANS ApiService.dart
  Future<String> login(String username, String password) async {
    var response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (response.statusCode == 200) {
      // LE BACKEND RENVOIE DIRECTEMENT LE TOKEN EN TEXTE PUR (pas en JSON)
      String token = response.body.trim();  // ← C'EST ÇA LA CLÉ !
      await saveToken(token);
      return token;
    } else {
      throw Exception('Login failed: ${response.statusCode} - ${response.body}');
    }
  }

  Future<void> register(String username, String password, String email) async {
    var response = await _makeRequest('/auth/register', 'POST', body: {'username': username, 'password': password, 'email': email});
    if (response.statusCode != 200) {
      throw Exception('Register failed: ${response.body}');
    }
  }

  // Teams
  Future<List<Team>> getTeams() async {
    var response = await _makeRequest('/teams', 'GET');
    if (response.statusCode == 200) {
      List jsonList = jsonDecode(response.body);
      return jsonList.map((json) => Team.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load teams');
    }
  }

  Future<Team> createTeam(Team team) async {
    var response = await _makeRequest('/teams', 'POST', body: team.toJson());
    if (response.statusCode == 200) {
      return Team.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create team');
    }
  }

  Future<Team> updateTeam(int id, Team team) async {
    var response = await _makeRequest('/teams/$id', 'PUT', body: team.toJson());
    if (response.statusCode == 200) {
      return Team.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update team');
    }
  }

  Future<void> deleteTeam(int id) async {
    var response = await _makeRequest('/teams/$id', 'DELETE');
    if (response.statusCode != 204) {
      throw Exception('Failed to delete team');
    }
  }

  // Players (similar to teams, adapt as needed)
  Future<List<Player>> getPlayers() async {
    var response = await _makeRequest('/players', 'GET');
    if (response.statusCode == 200) {
      List jsonList = jsonDecode(response.body);
      return jsonList.map((json) => Player.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load players');
    }
  }

  Future<Player> createPlayer(Player player) async {
    var response = await _makeRequest('/players', 'POST', body: player.toJson());
    if (response.statusCode == 200) {
      return Player.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create player');
    }
  }

  Future<Player> updatePlayer(int id, Player player) async {
    var response = await _makeRequest('/players/$id', 'PUT', body: player.toJson());
    if (response.statusCode == 200) {
      return Player.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update player');
    }
  }

  Future<void> deletePlayer(int id) async {
    var response = await _makeRequest('/players/$id', 'DELETE');
    if (response.statusCode != 204) {
      throw Exception('Failed to delete player');
    }
  }

  // Matches (similar)
  Future<List<Match>> getMatches() async {
    var response = await _makeRequest('/matches', 'GET');
    if (response.statusCode == 200) {
      List jsonList = jsonDecode(response.body);
      return jsonList.map((json) => Match.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load matches');
    }
  }

  Future<Match> createMatch(Match match) async {
    var response = await _makeRequest('/matches', 'POST', body: match.toJson());
    if (response.statusCode == 200) {
      return Match.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create match');
    }
  }

  Future<Match> updateMatch(int id, Match match) async {
    var response = await _makeRequest('/matches/$id', 'PUT', body: match.toJson());
    if (response.statusCode == 200) {
      return Match.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update match');
    }
  }

  Future<void> deleteMatch(int id) async {
    var response = await _makeRequest('/matches/$id', 'DELETE');
    if (response.statusCode != 204) {
      throw Exception('Failed to delete match');
    }
  }
}