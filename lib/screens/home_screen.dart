import 'package:flutter/material.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const int wordsPerGame = 10;

  @override
  Widget build(BuildContext context) {
    final int totalGames = 200 ~/ wordsPerGame; // 200単語 → 10単語ずつ20ゲーム

    return Scaffold(
      appBar: AppBar(title: const Text('ゲーム選択')),
      body: ListView.builder(
        itemCount: totalGames,
        itemBuilder: (context, index) {
          final gameNumber = index + 1;
          final start = index * wordsPerGame + 1;
          final end = start + wordsPerGame - 1;

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text('Game $gameNumber（$start〜$end）'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameScreen(gameIndex: index),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}