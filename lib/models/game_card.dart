import 'word.dart';

enum CardType { english, japanese }

class GameCard {
  final int id;
  final Word word;
  final CardType type;
  bool isFaceUp;
  bool isMatched;

  GameCard({
    required this.id,
    required this.word,
    required this.type,
    this.isFaceUp = false,
    this.isMatched = false,
  });
}