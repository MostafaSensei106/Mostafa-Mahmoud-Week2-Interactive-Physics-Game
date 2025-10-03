import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const PhysicsGameApp());
}

class PhysicsGameApp extends StatelessWidget {
  const PhysicsGameApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Match Physics',
      theme: ThemeData(
        colorSchemeSeed: Colors.purple,
        brightness: Brightness.dark,
      ),
      home: SafeArea(top: false, child: const PhysicsGameScreen()),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ColorBall {
  final String id;
  final Color color;
  final String name;
  bool isMatched;

  ColorBall({
    required this.id,
    required this.color,
    required this.name,
    this.isMatched = false,
  });
}

class PhysicsGameScreen extends StatefulWidget {
  const PhysicsGameScreen({Key? key}) : super(key: key);

  @override
  State<PhysicsGameScreen> createState() => _PhysicsGameScreenState();
}

class _PhysicsGameScreenState extends State<PhysicsGameScreen>
    with TickerProviderStateMixin {
  late List<ColorBall> balls;
  late List<ColorBall> containers;
  int score = 0;
  int attempts = 0;
  String feedbackMessage = '';
  late AnimationController _shakeController;
  late AnimationController _successController;
  String? shakingContainer;
  String? successContainer;

  @override
  void initState() {
    super.initState();
    _initializeGame();

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _successController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  void _initializeGame() {
    balls = [
      ColorBall(id: 'red', color: Colors.red.shade400, name: 'Red'),
      ColorBall(id: 'blue', color: Colors.blue.shade400, name: 'Blue'),
      ColorBall(id: 'green', color: Colors.green.shade400, name: 'Green'),
      ColorBall(id: 'yellow', color: Colors.amber.shade400, name: 'Yellow'),
      ColorBall(id: 'purple', color: Colors.purple.shade400, name: 'Purple'),
    ];

    containers = [
      ColorBall(id: 'red', color: Colors.red.shade400, name: 'Red'),
      ColorBall(id: 'blue', color: Colors.blue.shade400, name: 'Blue'),
      ColorBall(id: 'green', color: Colors.green.shade400, name: 'Green'),
      ColorBall(id: 'yellow', color: Colors.amber.shade400, name: 'Yellow'),
      ColorBall(id: 'purple', color: Colors.purple.shade400, name: 'Purple'),
    ];

    // Shuffle balls for random initial positions
    balls.shuffle();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _successController.dispose();
    super.dispose();
  }

  void _handleCorrectDrop(String ballId) {
    setState(() {
      score += 10;
      attempts++;
      final ballIndex = balls.indexWhere((b) => b.id == ballId);
      if (ballIndex != -1) {
        balls[ballIndex].isMatched = true;
      }
      final containerIndex = containers.indexWhere((c) => c.id == ballId);
      if (containerIndex != -1) {
        containers[containerIndex].isMatched = true;
      }
      feedbackMessage = '✓ Perfect Match! +10 points';
      successContainer = ballId;
    });

    _successController.forward().then((_) {
      _successController.reverse();
      setState(() {
        successContainer = null;
      });
    });

    if (balls.every((ball) => ball.isMatched)) {
      _showVictoryDialog();
    }
  }

  void _handleIncorrectDrop(String containerId) {
    setState(() {
      attempts++;
      feedbackMessage = '✗ Wrong color! Try again';
      shakingContainer = containerId;
    });

    _shakeController.forward().then((_) {
      _shakeController.reverse();
      setState(() {
        shakingContainer = null;
      });
    });
  }

  void _resetGame() {
    setState(() {
      score = 0;
      attempts = 0;
      feedbackMessage = '';
      _initializeGame();
    });
  }

  void _showVictoryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.amber, size: 32),
              SizedBox(width: 8),
              Text('Congratulations!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'You matched all the colors!',
                style: TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),
              Text(
                'Score: $score',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Text('Attempts: $attempts', style: const TextStyle(fontSize: 16)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Color Match Physics'),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
            tooltip: 'Reset Game',
          ),
        ],
      ),
      body: Column(
        children: [
          // Score and Status Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: Icons.stars,
                  label: 'Score',
                  value: score.toString(),
                  color: Colors.amber,
                ),
                _buildStatItem(
                  icon: Icons.touch_app,
                  label: 'Attempts',
                  value: attempts.toString(),
                  color: Colors.blue,
                ),
                _buildStatItem(
                  icon: Icons.check_circle,
                  label: 'Matched',
                  value:
                      '${balls.where((b) => b.isMatched).length}/${balls.length}',
                  color: Colors.green,
                ),
              ],
            ),
          ),

          // Feedback Message
          if (feedbackMessage.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                feedbackMessage,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: feedbackMessage.contains('✓')
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Drag the colored balls to matching containers',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 24),

          // Draggable Balls Area
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: balls.map((ball) {
                  if (ball.isMatched) {
                    return _buildMatchedBallPlaceholder();
                  }
                  return _buildDraggableBall(ball);
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(thickness: 2),
          ),

          // Drop Target Containers
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: containers.map((container) {
                  return _buildDropTarget(container);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildDraggableBall(ColorBall ball) {
    return Draggable<ColorBall>(
      data: ball,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.2,
          child: _buildBall(ball.color, ball.name, true),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildBall(ball.color, ball.name, false),
      ),
      child: _buildBall(ball.color, ball.name, false),
    );
  }

  Widget _buildBall(Color color, String name, bool isDragging) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: isDragging
            ? [
                BoxShadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Center(
        child: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildMatchedBallPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
        border: Border.all(color: Colors.grey.shade400, width: 2),
      ),
      child: Icon(Icons.check, color: Colors.grey.shade400, size: 40),
    );
  }

  Widget _buildDropTarget(ColorBall container) {
    final isShaking = shakingContainer == container.id;
    final isSuccess = successContainer == container.id;

    return AnimatedBuilder(
      animation: isShaking ? _shakeController : _successController,
      builder: (context, child) {
        double offset = 0;
        double scale = 1.0;

        if (isShaking) {
          offset = math.sin(_shakeController.value * math.pi * 4) * 10;
        }

        if (isSuccess) {
          scale = 1.0 + (_successController.value * 0.2);
        }

        return Transform.translate(
          offset: Offset(offset, 0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: DragTarget<ColorBall>(
        onWillAccept: (data) => data != null && !container.isMatched,
        onAccept: (ColorBall ball) {
          if (ball.id == container.id) {
            _handleCorrectDrop(ball.id);
          }
        },
        onLeave: (data) {},
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          final isMatched = container.isMatched;

          return Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isMatched
                  ? container.color
                  : (isHovering
                        ? container.color.withOpacity(0.3)
                        : Colors.grey.shade200),
              border: Border.all(
                color: isHovering ? container.color : Colors.grey.shade400,
                width: isHovering ? 4 : 2,
              ),
              boxShadow: isHovering
                  ? [
                      BoxShadow(
                        color: container.color.withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isMatched)
                  Icon(Icons.check_circle, color: Colors.white, size: 40)
                else
                  Icon(
                    Icons.circle_outlined,
                    color: isHovering ? container.color : Colors.grey.shade400,
                    size: 40,
                  ),
                const SizedBox(height: 4),
                Text(
                  container.name,
                  style: TextStyle(
                    color: isMatched
                        ? Colors.white
                        : (isHovering ? container.color : Colors.grey.shade600),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
