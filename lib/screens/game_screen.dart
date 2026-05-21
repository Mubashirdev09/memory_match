import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../widgets/memory_card.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const List<String> _emojiSet = [
    '🐶', '🐱', '🐭', '🐹',
    '🐰', '🦊', '🐻', '🐼',
    '🐨', '🐯',
  ];

  late List<CardModel> _cards;
  final List<int> _flippedIndices = [];
  bool _isChecking = false;
  int _moves = 0;
  int _matchedPairs = 0;
  bool _gameWon = false;

  late Stopwatch _stopwatch;
  late Timer _timer;
  String _elapsed = '00:00';

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_stopwatch.isRunning) {
        setState(() {
          final m = _stopwatch.elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
          final s = _stopwatch.elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
          _elapsed = '$m:$s';
        });
      }
    });
    _initGame();
  }

  @override
  void dispose() {
    _timer.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _initGame() {
    final pairs = [..._emojiSet, ..._emojiSet];
    pairs.shuffle(Random());
    _cards = pairs.asMap().entries
        .map((e) => CardModel(id: e.key, emoji: e.value))
        .toList();
    _flippedIndices.clear();
    _isChecking = false;
    _moves = 0;
    _matchedPairs = 0;
    _gameWon = false;
    _stopwatch.reset();
    _stopwatch.start();
    _elapsed = '00:00';
  }

  void _onCardTap(int index) {
    if (_isChecking) return;
    if (_cards[index].isFlipped) return;
    if (_cards[index].isMatched) return;
    if (_flippedIndices.length >= 2) return;

    setState(() {
      _cards[index] = _cards[index].copyWith(isFlipped: true);
      _flippedIndices.add(index);
    });

    if (_flippedIndices.length == 2) {
      setState(() => _moves++);
      _checkMatch();
    }
  }

  void _checkMatch() {
    _isChecking = true;
    final i1 = _flippedIndices[0];
    final i2 = _flippedIndices[1];

    if (_cards[i1].emoji == _cards[i2].emoji) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        setState(() {
          _cards[i1] = _cards[i1].copyWith(isMatched: true);
          _cards[i2] = _cards[i2].copyWith(isMatched: true);
          _flippedIndices.clear();
          _matchedPairs++;
          _isChecking = false;
          if (_matchedPairs == _emojiSet.length) {
            _gameWon = true;
            _stopwatch.stop();
            _showWinDialog();
          }
        });
      });
    } else {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          _cards[i1] = _cards[i1].copyWith(isFlipped: false);
          _cards[i2] = _cards[i2].copyWith(isFlipped: false);
          _flippedIndices.clear();
          _isChecking = false;
        });
      });
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFFFFF9F0),
        title: const Text(
          '🎉 You Won!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(
              'Moves: $_moves',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Time: $_elapsed',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text('Great memory! 🧠', style: TextStyle(fontSize: 16)),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _initGame());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Play Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3,
        shadowColor: Colors.black12,
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Icon(Icons.grid_on, color: Color(0xFF6C63FF)),
        ),
        title: const Text(
          'Memory Match',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Color(0xFF6C63FF),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.swap_horiz, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$_moves',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _gameWon ? '🎉 All pairs found!' : 'Find all matching pairs! 🧠',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _gameWon ? Colors.green[700] : Colors.grey[700],
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        _elapsed,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _matchedPairs / _emojiSet.length,
                  backgroundColor: Colors.white,
                  color: const Color(0xFF2ED573),
                  minHeight: 8,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$_matchedPairs / ${_emojiSet.length} pairs',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (context, index) {
                    return MemoryCard(
                      key: ValueKey(_cards[index].id),
                      card: _cards[index],
                      onTap: () => _onCardTap(index),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ElevatedButton.icon(
                onPressed: () => setState(() => _initGame()),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text(
                  'Restart',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}