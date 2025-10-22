import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

void main() {
  runApp(const AmpiGamesApp());
}

class AmpiGamesApp extends StatelessWidget {
  const AmpiGamesApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AmpiGames',
      theme: ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const ScoreBoardPage(),
    );
  }
}

class Player {
  String id;
  String name;
  int score;
  Player({required this.id, required this.name, required this.score});
  factory Player.fromMap(Map<String, dynamic> m) => Player(
      id: m['id'] as String, name: m['name'] as String, score: m['score'] as int);
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'score': score};
}

class SavedGame {
  String id;
  String name;
  List<Player> players;
  DateTime createdAt;
  SavedGame({required this.id, required this.name, required this.players, required this.createdAt});
  factory SavedGame.fromMap(Map<String, dynamic> m) => SavedGame(
    id: m['id'] as String,
    name: m['name'] as String,
    players: (m['players'] as List).map((p)=>Player.fromMap(p)).toList(),
    createdAt: DateTime.parse(m['createdAt'] as String),
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'players': players.map((p)=>p.toMap()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };
}

class ScoreBoardPage extends StatefulWidget {
  const ScoreBoardPage({super.key});
  @override
  State<ScoreBoardPage> createState() => _ScoreBoardPageState();
}

class _ScoreBoardPageState extends State<ScoreBoardPage> {
  final List<Player> players = [];
  final Uuid uuid = const Uuid();
  final TextEditingController nameController = TextEditingController();
  List<SavedGame> savedGames = [];

  @override
  void initState() {
    super.initState();
    _loadSavedGames();
  }

  Future<void> _loadSavedGames() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString('saved_games') ?? '[]';
    final list = jsonDecode(raw) as List;
    setState(() {
      savedGames = list.map((m)=>SavedGame.fromMap(m)).toList();
    });
  }

  Future<void> _saveAllSavedGames() async {
    final sp = await SharedPreferences.getInstance();
    final raw = jsonEncode(savedGames.map((s)=>s.toMap()).toList());
    await sp.setString('saved_games', raw);
  }

  void _addPlayer(String name) {
    if (players.length >= 20) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Máximo 20 jugadores')));
      return;
    }
    if (name.trim().isEmpty) return;
    setState(() {
      players.add(Player(id: uuid.v4(), name: name.trim(), score: 0));
    });
    nameController.clear();
  }

  void _removePlayer(String id) {
    setState(() {
      players.removeWhere((p)=>p.id==id);
    });
  }

  void _addPointsToPlayer(Player p, int delta) {
    setState(() {
      p.score += delta;
    });
  }

  void _resetScores({bool keepNames = true}) {
    setState(() {
      if (keepNames) {
        for (var p in players) p.score = 0;
      } else {
        players.clear();
      }
    });
  }

  Future<void> _saveCurrentGameAs(String saveName) async {
    if (saveName.trim().isEmpty) return;
    final sg = SavedGame(
      id: uuid.v4(),
      name: saveName.trim(),
      players: players.map((p)=>Player(id: p.id, name: p.name, score: p.score)).toList(),
      createdAt: DateTime.now(),
    );
    setState(() {
      savedGames.add(sg);
    });
    await _saveAllSavedGames();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Partida guardada')));
  }

  Future<void> _loadSavedGame(SavedGame sg) async {
    setState(() {
      players.clear();
      players.addAll(sg.players.map((p)=>Player(id: p.id, name: p.name, score: p.score)));
    });
    Navigator.of(context).pop(); // close dialog
  }

  Future<void> _deleteSavedGame(String id) async {
    setState(() {
      savedGames.removeWhere((s)=>s.id==id);
    });
    await _saveAllSavedGames();
  }

  void _showSaveDialog() {
    final c = TextEditingController();
    showDialog(context: context, builder: (_){
      return AlertDialog(
        title: const Text('Guardar partida'),
        content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Nombre de la partida')),
        actions: [
          TextButton(onPressed: ()=>Navigator.of(context).pop(), child: const Text('Cancelar')),
          ElevatedButton(onPressed: (){
            _saveCurrentGameAs(c.text);
            Navigator.of(context).pop();
          }, child: const Text('Guardar')),
        ],
      );
    });
  }

  void _showLoadDialog() {
    showDialog(context: context, builder: (_){
      return AlertDialog(
        title: const Text('Cargar partida guardada'),
        content: SizedBox(
          width: double.maxFinite,
          child: savedGames.isEmpty ? const Text('No hay partidas guardadas') : ListView.builder(
            shrinkWrap: true,
            itemCount: savedGames.length,
            itemBuilder: (_, idx){
              final s = savedGames[idx];
              return ListTile(
                title: Text(s.name),
                subtitle: Text('Guardada: ${s.createdAt} - ${s.players.length} jugadores'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.download), onPressed: ()=>_loadSavedGame(s)),
                  IconButton(icon: const Icon(Icons.delete), onPressed: ()=>_deleteSavedGame(s.id)),
                ]),
              );
            }
          ),
        ),
        actions: [
          TextButton(onPressed: ()=>Navigator.of(context).pop(), child: const Text('Cerrar')),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AmpiGames - Anotador'),
        actions: [
          IconButton(onPressed: _showSaveDialog, icon: const Icon(Icons.save)),
          IconButton(onPressed: _showLoadDialog, icon: const Icon(Icons.folder_open)),
          IconButton(onPressed: ()=>_resetScores(keepNames: true), icon: const Icon(Icons.refresh)),
          IconButton(onPressed: ()=>_resetScores(keepNames: false), icon: const Icon(Icons.delete_forever)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre jugador', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: ()=>_addPlayer(nameController.text), child: const Text('Agregar')),
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: players.isEmpty ? const Center(child: Text('No hay jugadores. Agregá hasta 20.')) : ListView.builder(
              itemCount: players.length,
              itemBuilder: (_, idx){
                final p = players[idx];
                final pointsCtrl = TextEditingController();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${idx+1}')),
                    title: Text(p.name),
                    subtitle: Text('Puntaje: ${p.score}'),
                    trailing: SizedBox(
                      width: 200,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Expanded(
                          child: TextField(
                            controller: pointsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: '+0', isDense: true),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: (){
                            final txt = pointsCtrl.text.trim();
                            if (txt.isEmpty) return;
                            final v = int.tryParse(txt);
                            if (v==null) return;
                            _addPointsToPlayer(p, v);
                          },
                        ),
                        IconButton(icon: const Icon(Icons.remove_circle), onPressed: ()=>_removePlayer(p.id)),
                      ]),
                    ),
                  ),
                );
              }
            ),
          ),
        ]),
      ),
    );
  }
}