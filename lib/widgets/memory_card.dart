import 'dart:math';
import 'package:flutter/material.dart';
import '../models/card_model.dart';

class MemoryCard extends StatelessWidget {
  final CardModel card;
  final VoidCallback onTap;

  const MemoryCard({
    super.key,
    required this.card,
    required this.onTap,
  });

  static const List<Color> _backColors = [
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF96CEB4),
    Color(0xFFFECA57),
    Color(0xFFFF9FF3),
    Color(0xFF54A0FF),
    Color(0xFFFF6348),
    Color(0xFFA29BFE),
    Color(0xFF55EFC4),
  ];

  @override
  Widget build(BuildContext context) {
    final colorIndex = card.id % _backColors.length;

    return GestureDetector(
      onTap: card.isMatched ? null : onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: (card.isFlipped || card.isMatched) ? 1 : 0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          final angle = value * pi;
          final showFront = angle > pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateY(angle),
            child: showFront
                ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(pi),
              child: _buildFront(),
            )
                : _buildBack(_backColors[colorIndex]),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    return Container(
      decoration: BoxDecoration(
        color: card.isMatched ? const Color(0xFFDFFFE8) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: card.isMatched ? const Color(0xFF2ED573) : const Color(0xFFDDE1E7),
          width: card.isMatched ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: card.isMatched
                ? const Color(0xFF2ED573).withOpacity(0.3)
                : Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          card.emoji,
          style: const TextStyle(fontSize: 36),
        ),
      ),
    );
  }

  Widget _buildBack(Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          '?',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}