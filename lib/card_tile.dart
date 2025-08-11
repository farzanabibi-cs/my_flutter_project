import 'package:flutter/material.dart';
import 'memory_card.dart';

class CardTile extends StatelessWidget {
  final MemoryCard card;
  final VoidCallback onTap;

  const CardTile({super.key, required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: card.isFlipped || card.isMatched ? null : onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: 1.0, end: 0.0).animate(animation),
          child: child,
        ),
        child: card.isFlipped || card.isMatched
            ? Container(
          key: const ValueKey(true),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.teal, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(child: Text(card.content, style: const TextStyle(fontSize: 24))),
        )
            : Container(
          key: const ValueKey(false),
          decoration: BoxDecoration(
            color: Colors.teal,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
