import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'memory_card.dart';
import 'card_tile.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int level = 1;
  int score = 0;
  int movesLeft = 0;
  int timeLeft = 0;
  int totalFailures = 0;
  Timer? timer;
  List<MemoryCard> cards = [];
  MemoryCard? firstCard;
  MemoryCard? secondCard;
  bool canTap = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<String> emojiPool = [
    '🍎', '🚗', '🐶', '🌟', '🎈', '⚽', '🎵', '🐱',
    '🍕', '🦋', '🐸', '🍩', '💎', '🌈', '🚀', '🎮',
    '🐼', '👑', '🐧', '🎂', '🧸', '🥇'
  ];

  final Map<int, Size> levelGrids = {
    1: const Size(2, 2),
    2: const Size(2, 3),
    3: const Size(3, 4),
    4: const Size(4, 4),
    5: const Size(4, 5),
    6: const Size(4, 6),
    7: const Size(4, 7),
    8: const Size(5, 6),
    9: const Size(6, 6),
    10: const Size(6, 7),
  };

  final Map<int, int> levelMoves = {
    1: 6,
    2: 10,
    3: 14,
    4: 20,
    5: 26,
    6: 30,
    7: 34,
    8: 40,
    9: 46,
    10: 52,
  };

  final Map<int, int> levelTimes = {
    8: 300,
    9: 180,
    10: 120,
  };

  @override
  void initState() {
    super.initState();
    startLevel();
  }

  void startLevel() {
    stopTimer();

    if (!levelGrids.containsKey(level) || !levelMoves.containsKey(level)) {
      showEndDialog(false, message: "Level $level config missing.");
      return;
    }

    Size grid = levelGrids[level]!;
    int totalCards = grid.width.toInt() * grid.height.toInt();
    int numPairs = totalCards ~/ 2;

    List<String> contents = emojiPool.sublist(0, numPairs);
    List<String> pairedContents = [...contents, ...contents]..shuffle();

    cards = List.generate(
      totalCards,
          (i) => MemoryCard(id: i, content: pairedContents[i]),
    );

    movesLeft = levelMoves[level]!;
    timeLeft = levelTimes[level] ?? 0;

    if (timeLeft > 0) startTimer();

    setState(() {
      firstCard = null;
      secondCard = null;
      canTap = true;
    });
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        timeLeft--;
        if (timeLeft == 0) {
          stopTimer();
          showEndDialog(false, message: '⏳ Time up!');
        }
      });
    });
  }

  void stopTimer() {
    timer?.cancel();
    timer = null;
  }

  Future<void> playSound(String fileName) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sounds/$fileName'));
    } catch (e) {
      print('Sound error: $e');
    }
  }

  void onCardTap(MemoryCard card) async {
    if (!canTap || card.isFlipped || card.isMatched) return;

    setState(() => card.isFlipped = true);
    await playSound('page-flip-47177.mp3');

    if (firstCard == null) {
      firstCard = card;
    } else {
      secondCard = card;
      canTap = false;
      movesLeft--;

      Future.delayed(const Duration(milliseconds: 700), () {
        setState(() {
          if (firstCard!.content == secondCard!.content) {
            firstCard!.isMatched = true;
            secondCard!.isMatched = true;
          } else {
            firstCard!.isFlipped = false;
            secondCard!.isFlipped = false;
          }

          firstCard = null;
          secondCard = null;
          canTap = true;

          if (cards.every((c) => c.isMatched)) {
            stopTimer();
            score += 100;

            if (level == 10) {
              score += 500;
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('🏆 Congratulations!'),
                  content: Text('You completed all levels!\nFinal Score: $score\n🎁 Bonus: +500 points'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        level = 1;
                        score = 0;
                        totalFailures = 0;
                        startLevel();
                      },
                      child: const Text('Restart'),
                    ),
                  ],
                ),
              );
            } else {
              level++;
              startLevel();
            }
          } else if (movesLeft <= 0) {
            stopTimer();
            showEndDialog(false, message: '❌ Out of moves!');
          }
        });
      });
    }
  }

  void showEndDialog(bool isWin, {String message = ''}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(isWin ? '✅ Level Complete' : '💀 Game Over'),
        content: Text(
          '$message\nScore: $score${!isWin ? '\nFailures: $totalFailures / 3' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();

              if (isWin) {
                if (level < 10) {
                  level++;
                  startLevel();
                }
              } else {
                totalFailures++;
                if (totalFailures >= 3) {
                  score = max(0, score - 300);
                  level = 1;
                  totalFailures = 0;
                }
                startLevel();
              }
            },
            child: Text(isWin ? 'Next Level' : (totalFailures >= 3 ? 'Restart from Level 1' : 'Try Again')),
          )
        ],
      ),
    );
  }

  Future<bool> onBackPressed() async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit Game'),
        content: const Text('Are you sure you want to quit and go back to the home screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    return confirm;
  }

  @override
  void dispose() {
    stopTimer();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size grid = levelGrids[level]!;

    return WillPopScope(
      onWillPop: onBackPressed,
      child: Scaffold(
        appBar: AppBar(
          title: Text('⭐ Level $level  •  Points: $score', style: const TextStyle(fontSize: 12)),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Center(child: Text('Moves: $movesLeft', style: const TextStyle(fontSize: 12))),
            ),
            if (timeLeft > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(child: Text('Time: $timeLeft', style: const TextStyle(fontSize: 12))),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      index < (3 - totalFailures) ? '❤️' : '🤍',
                      style: const TextStyle(fontSize: 15),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(8),
          child: GridView.builder(
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: grid.width.toInt(),
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              return CardTile(
                card: cards[index],
                onTap: () => onCardTap(cards[index]),
              );
            },
          ),
        ),
      ),
    );
  }
}
