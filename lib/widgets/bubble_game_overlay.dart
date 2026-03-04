import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/camera_provider.dart';

class Bubble {
  final int id;
  double x;
  double y;
  final double speed;
  final double size;
  final Color color;

  Bubble({
    required this.id,
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.color,
  });
}

class BubbleGameOverlay extends StatefulWidget {
  const BubbleGameOverlay({super.key});

  @override
  State<BubbleGameOverlay> createState() => _BubbleGameOverlayState();
}

class _BubbleGameOverlayState extends State<BubbleGameOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Bubble> _bubbles = [];
  final Random _random = Random();
  int _bubbleIdCounter = 0;
  
  // Game config
  final double _spawnProbability = 0.05; // Chance to spawn a bubble per frame
  final List<Color> _bubbleColors = [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.greenAccent,
    Colors.purpleAccent,
    Colors.orangeAccent,
    Colors.cyanAccent,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_gameLoop);
    
    _controller.repeat();
    
    // Reset score when game starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CameraProvider>().resetScore();
    });
  }

  void _gameLoop() {
    if (!mounted) return;
    
    // 1. Move existing bubbles down
    setState(() {
      for (int i = _bubbles.length - 1; i >= 0; i--) {
        _bubbles[i].y += _bubbles[i].speed;
        
        // Remove bubbles that fall off screen
        if (_bubbles[i].y > MediaQuery.of(context).size.height) {
          _bubbles.removeAt(i);
        }
      }

      // 2. Chance to spawn a new bubble
      if (_random.nextDouble() < _spawnProbability) {
        _spawnBubble();
      }
    });
  }

  void _spawnBubble() {
    final screenWidth = MediaQuery.of(context).size.width;
    final size = _random.nextDouble() * 30 + 30; // Size between 30 and 60
    final x = _random.nextDouble() * (screenWidth - size);
    final speed = _random.nextDouble() * 2 + 1; // Speed between 1 and 3 pixels per frame
    final color = _bubbleColors[_random.nextInt(_bubbleColors.length)];

    _bubbles.add(
      Bubble(
        id: _bubbleIdCounter++,
        x: x,
        y: -size, // Start above the screen
        speed: speed,
        size: size,
        color: color,
      ),
    );
  }

  void _popBubble(int index) {
    if (!mounted) return;
    setState(() {
      _bubbles.removeAt(index);
    });
    // Add 10 points per bubble
    context.read<CameraProvider>().addScore(10);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CameraProvider>();
    
    return Stack(
      children: [
        // The falling bubbles
        ...List.generate(_bubbles.length, (index) {
          final bubble = _bubbles[index];
          return Positioned(
            left: bubble.x,
            top: bubble.y,
            child: GestureDetector(
              onTapDown: (_) => _popBubble(index),
              child: Container(
                width: bubble.size,
                height: bubble.size,
                decoration: BoxDecoration(
                  color: bubble.color.withAlpha(150),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withAlpha(200), width: 2),
                  boxShadow: [
                    BoxShadow(color: bubble.color.withAlpha(100), blurRadius: 10),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: bubble.size * 0.3,
                    height: bubble.size * 0.3,
                    margin: EdgeInsets.only(bottom: bubble.size * 0.3, right: bubble.size * 0.3),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(150),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),

        // Score display at the top center
        Positioned(
          top: 60,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(150),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withAlpha(100)),
              ),
              child: Text(
                'SCORE: ${provider.score}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
