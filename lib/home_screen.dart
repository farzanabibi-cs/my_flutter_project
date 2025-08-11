import 'package:flutter/material.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FlipToMatchScreen();
  }
}

class FlipToMatchScreen extends StatelessWidget {
  const FlipToMatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBCE3E3),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tilted and scattered emoji cards
            SizedBox(
              width: 200,
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.translate(
                    offset: const Offset(-50, -50),
                    child: Transform.rotate(
                      angle: -0.1,
                      child: const EmojiCard(emoji: '🍎'),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(50, -50),
                    child: Transform.rotate(
                      angle: 0.1,
                      child: const EmojiCard(emoji: '🦋'),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-50, 50),
                    child: Transform.rotate(
                      angle: 0.08,
                      child: const EmojiCard(emoji: '✨'),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(50, 50),
                    child: Transform.rotate(
                      angle: -0.08,
                      child: const EmojiCard(emoji: '🎂'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            const Text(
              'Flip to Match!',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Earn 100 Points Per Level\n3 Strikes = Restart',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 30),

            // Score bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.star, color: Colors.teal),
                  SizedBox(width: 8),
                  Text("Level 1", style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(width: 16),
                  Icon(Icons.favorite, color: Colors.red),
                  Icon(Icons.favorite, color: Colors.red),
                  Icon(Icons.favorite_border, color: Colors.grey),
                  SizedBox(width: 16),
                  Text("Moves: 30", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Start Game Button
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: const Text(
                      '🎯 Rules',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    content: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          SizedBox(height: 10),
                          RuleItem(text: '• Flip cards to find matching pairs.'),
                          RuleItem(text: '• Each level has a move limit.'),
                          RuleItem(text: '• Levels 8–10 also have a time limit.'),
                          RuleItem(text: '• Earn 100 points per completed level.'),
                          RuleItem(text: '• You have 3 lives. Failing 3 times resets to level 1.'),
                          RuleItem(text: '• Completing all 10 levels gives a 500-point bonus.'),
                          RuleItem(text: '• Losing 3 times across levels deducts 300 points.'),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Close dialog
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const GameScreen()),
                          );
                        },
                        child: const Text("Let’s Go!", style: TextStyle(color: Colors.teal)),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                elevation: 5,
              ),
              child: const Text(
                'Start Game',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmojiCard extends StatelessWidget {
  final String emoji;

  const EmojiCard({super.key, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 70,
      height: 70,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(2, 2),
          )
        ],
      ),
      child: Text(
        emoji,
        style: const TextStyle(fontSize: 32),
      ),
    );
  }
}

class RuleItem extends StatelessWidget {
  final String text;
  const RuleItem({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}
