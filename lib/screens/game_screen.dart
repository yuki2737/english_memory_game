import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

import '../models/word.dart';
import '../models/game_card.dart';

class GameScreen extends StatefulWidget {
  final int gameIndex;

  const GameScreen({super.key, required this.gameIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<Word> _words = [];
  List<GameCard> _cards = [];

  GameCard? _firstSelected;
  bool _isChecking = false;
  int _moves = 0;

  int get _matchedPairs => _cards.where((c) => c.isMatched).length ~/ 2;

  // --------- TTS 追加部分 ---------
  final FlutterTts flutterTts = FlutterTts();
  Future<void> _speak(String word) async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.speak(word);
  }
  // ---------------------------------

  @override
  void initState() {
    super.initState();
    loadJson();
  }

  Future<void> loadJson() async {
    final String response = await rootBundle.loadString('assets/words.json');
    final List<dynamic> data = json.decode(response);

    final allWords = data.map((item) => Word.fromJson(item)).toList();

    allWords.shuffle(Random());
    _words = allWords.take(10).toList(); // 10単語 → 20カード（固定）

    _setupCards();
  }

  void _setupCards() {
    final List<GameCard> cards = [];
    int idCounter = 0;

    for (final word in _words) {
      cards.add(GameCard(id: idCounter++, word: word, type: CardType.english));
      cards.add(GameCard(id: idCounter++, word: word, type: CardType.japanese));
    }

    cards.shuffle(Random());

    setState(() {
      _cards = cards;
      _firstSelected = null;
      _moves = 0;
      _isChecking = false;
    });
  }

  void _onCardTap(int index) async {
    if (_isChecking) return;

    final card = _cards[index];
    if (card.isFaceUp || card.isMatched) return;

    setState(() => card.isFaceUp = true);

    // 英単語カードなら音声再生
    if (card.type == CardType.english) {
      _speak(card.word.english);
    }

    if (_firstSelected == null) {
      _firstSelected = card;
    } else {
      _moves++;
      _isChecking = true;
      final prev = _firstSelected!;

      if (prev.word.id == card.word.id && prev.type != card.type) {
        setState(() {
          prev.isMatched = true;
          card.isMatched = true;
          _firstSelected = null;
          _isChecking = false;
        });
      } else {
        Future.delayed(const Duration(milliseconds: 700), () {
          setState(() {
            prev.isFaceUp = false;
            card.isFaceUp = false;
            _firstSelected = null;
            _isChecking = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPairs = _words.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Memory Game"),
        actions: [
          IconButton(onPressed: _setupCards, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Text("Moves: $_moves     Matched: $_matchedPairs / $totalPairs",
              style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),

          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cardHeight = constraints.maxHeight / 5;
                final cardWidth = constraints.maxWidth / 4;

                return GridView.count(
                  crossAxisCount: 4,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: cardWidth / cardHeight,
                  children:
                      List.generate(_cards.length, (index) => _buildCard(_cards[index], index)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(GameCard card, int index) {
    final visible = card.isFaceUp || card.isMatched;

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: card.isMatched
              ? Colors.green[200]
              : visible
                  ? Colors.white
                  : (card.type == CardType.english ? Colors.blue : Colors.red),
        ),
        child: Center(
          child: visible
              ? Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    card.type == CardType.english
                        ? card.word.english
                        : card.word.japanese,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                )
              : const Text(
                  "?",
                  style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }
}