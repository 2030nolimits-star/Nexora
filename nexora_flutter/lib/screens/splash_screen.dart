import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'auth_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late AnimationController _fadeController;
  late Animation<double> _animation;
  final List<Particle> particles = [];
  bool _animationComplete = false;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _animation = CurvedAnimation(
      parent: _particleController,
      curve: Curves.easeInOutExpo,
    );

    _initializeParticles();

    _particleController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _animationComplete = true;
        });
        _fadeController.forward().then((_) {
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const AuthScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                  transitionDuration: const Duration(milliseconds: 800),
                  allowSnapshotting: false, // Disable hero animations
                ),
              );
            }
          });
        });
      }
    });

    _particleController.forward();
  }

  void _initializeParticles() {
    final random = math.Random();
    final letterPositions = _getLetterPositions();

    for (
      int letterIndex = 0;
      letterIndex < letterPositions.length;
      letterIndex++
    ) {
      final letterPoints = _getLetterPoints("NEXORA"[letterIndex], letterIndex);

      for (final point in letterPoints) {
        // Start from random positions
        final startX = (random.nextDouble() - 0.5) * 1000;
        final startY = (random.nextDouble() - 0.5) * 1000;
        final startPos = Offset(
          startX + random.nextDouble() * 50.0 - 25.0,
          startY + random.nextDouble() * 50.0 - 25.0,
        );
        particles.add(
          Particle(
            startPosition: startPos,
            targetPosition: point,
            color: _getParticleColor(letterIndex),
          ),
        );
      }
    }
  }

  List<Offset> _getLetterPositions() {
    // Center positions for each letter
    return [
      const Offset(-250, 0), // N
      const Offset(-150, 0), // E
      const Offset(-50, 0), // X
      const Offset(50, 0), // O
      const Offset(150, 0), // R
      const Offset(250, 0), // A
    ];
  }

  List<Offset> _getLetterPoints(String letter, int letterIndex) {
    final baseX = (letterIndex - 2.5) * 100.0;
    final points = <Offset>[];
    final spacing = 8.0;
    final size = 60.0;

    switch (letter) {
      case 'N':
        // Draw N
        for (double y = -size; y <= size; y += spacing) {
          points.add(Offset(baseX - 20, y));
          points.add(Offset(baseX - 20 + (y + size) / size * 40, y));
          points.add(Offset(baseX + 20, y));
        }
        break;
      case 'E':
        // Draw E
        for (double y = -size; y <= size; y += spacing) {
          points.add(Offset(baseX - 20, y));
          if (y.abs() < 5 || y < -size + 10 || y > size - 10) {
            for (double x = -20; x <= 20; x += spacing) {
              points.add(Offset(baseX + x, y));
            }
          }
        }
        break;
      case 'X':
        // Draw X
        for (double i = -size; i <= size; i += spacing) {
          points.add(Offset(baseX - 20 + (i + size) / size * 40, i));
          points.add(Offset(baseX + 20 - (i + size) / size * 40, i));
        }
        break;
      case 'O':
        for (double angle = 0; angle < 2.0 * math.pi; angle += 0.2) {
          final x = baseX + 20.0 * math.cos(angle);
          final y = 20.0 * math.sin(angle);
          points.add(Offset(x, y));
        }
        break;
      case 'R':
        // Draw R
        for (double y = -size; y <= size; y += spacing) {
          points.add(Offset(baseX - 20, y));
          if (y < 0) {
            for (double x = -20; x <= 20; x += spacing) {
              points.add(Offset(baseX + x, y));
            }
          }
          if (y.abs() < 5) {
            for (double x = -20; x <= 20; x += spacing) {
              points.add(Offset(baseX + x, y));
            }
          }
          if (y > 0) {
            points.add(Offset(baseX + 20, y));
            points.add(Offset(baseX + 20 + (y) / size * 20, y));
          }
        }
        break;
      case 'A':
        // Draw A
        for (double y = -size; y <= size; y += spacing) {
          final width = (y + size) / size * 40;
          if (y.abs() < 10) {
            for (double x = -width; x <= width; x += spacing) {
              points.add(Offset(baseX + x, y));
            }
          } else {
            points.add(Offset(baseX - width, y));
            points.add(Offset(baseX + width, y));
            if (y > -size + 20) {
              points.add(Offset(baseX - width + 40, y));
            }
          }
        }
        break;
    }
    return points;
  }

  Color _getParticleColor(int letterIndex) {
    final colors = [
      const Color(0xFF9333EA), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF9333EA), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFF3B82F6), // Blue
    ];
    return colors[letterIndex % colors.length];
  }

  @override
  void dispose() {
    _particleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A0A0F), Color(0xFF1A1A1F)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: ParticlePainter(
                  particles: particles,
                  animationValue: _animation.value,
                  showText: _animationComplete,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class Particle {
  final Offset startPosition;
  final Offset targetPosition;
  final Color color;

  Particle({
    required this.startPosition,
    required this.targetPosition,
    required this.color,
  });
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;
  final bool showText;

  ParticlePainter({
    required this.particles,
    required this.animationValue,
    required this.showText,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw particles
    for (final particle in particles) {
      final currentX =
          particle.startPosition.dx +
          (particle.targetPosition.dx - particle.startPosition.dx) *
              animationValue;
      final currentY =
          particle.startPosition.dy +
          (particle.targetPosition.dy - particle.startPosition.dy) *
              animationValue;

      final paint = Paint()
        ..color = particle.color
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(center.dx + currentX, center.dy + currentY),
        2.5,
        paint,
      );
    }

    // Draw text after animation completes
    if (showText) {
      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'NEXORA',
          style: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 8,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.showText != showText;
  }
}
