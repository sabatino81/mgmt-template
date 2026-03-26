import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';

class AdminContentBackground extends StatelessWidget {
  const AdminContentBackground({required this.isDark, super.key});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkBackground, const Color(0xFF1E1E38)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.background, const Color(0xFFF2EFE5)],
              ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            children: [
              if (!isDark)
                ..._buildLightDecorations(size)
              else
                ..._buildDarkDecorations(size),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildLightDecorations(Size size) {
    return [
      // Corner bracket - top left
      Positioned(
        top: 0,
        left: 0,
        child: CustomPaint(
          size: const Size(80, 80),
          painter: _CornerBracketPainter(
            color: AppColors.primaryLight.withValues(alpha: 0.12),
            strokeWidth: 4,
            isTopLeft: true,
          ),
        ),
      ),

      // Corner bracket - bottom right
      Positioned(
        bottom: 80,
        right: 0,
        child: CustomPaint(
          size: const Size(80, 80),
          painter: _CornerBracketPainter(
            color: AppColors.secondary.withValues(alpha: 0.10),
            strokeWidth: 4,
            isTopLeft: false,
          ),
        ),
      ),

      // Side bar left - green accent
      Positioned(
        top: size.height * 0.2,
        left: 0,
        child: Container(
          width: 4,
          height: size.height * 0.25,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryLight.withValues(alpha: 0.20),
                AppColors.primaryLight.withValues(alpha: 0),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(2),
              bottomRight: Radius.circular(2),
            ),
          ),
        ),
      ),

      // Side bar right - gold accent
      Positioned(
        top: size.height * 0.45,
        right: 0,
        child: Container(
          width: 4,
          height: size.height * 0.2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.secondary.withValues(alpha: 0),
                AppColors.secondary.withValues(alpha: 0.15),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(2),
              bottomLeft: Radius.circular(2),
            ),
          ),
        ),
      ),

      // Leaf/seed shapes
      Positioned(
        top: size.height * 0.15,
        right: 20,
        child: _LeafShape(
          size: 18,
          color: AppColors.primaryLight.withValues(alpha: 0.10),
        ),
      ),
      Positioned(
        top: size.height * 0.35,
        left: 20,
        child: _LeafShape(
          size: 14,
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      Positioned(
        bottom: size.height * 0.25,
        left: 30,
        child: _LeafShape(
          size: 12,
          color: AppColors.secondary.withValues(alpha: 0.09),
        ),
      ),

      // Diamond accent (seed/gem shape)
      Positioned(
        top: size.height * 0.08,
        right: size.width * 0.15,
        child: CustomPaint(
          size: const Size(36, 36),
          painter: _SeedDiamondPainter(
            color: AppColors.secondary.withValues(alpha: 0.08),
          ),
        ),
      ),

      // Growth circle accent
      Positioned(
        bottom: size.height * 0.15,
        right: size.width * 0.08,
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryLight.withValues(alpha: 0.10),
              width: 3,
            ),
          ),
          child: Center(
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withValues(alpha: 0.05),
              ),
            ),
          ),
        ),
      ),

      // Grid dots
      Positioned.fill(
        child: CustomPaint(
          painter: _GridDotsPainter(
            color: const Color(0xFF94A3B8).withValues(alpha: 0.06),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildDarkDecorations(Size size) {
    return [
      // Corner bracket - top left
      Positioned(
        top: 0,
        left: 0,
        child: CustomPaint(
          size: const Size(90, 90),
          painter: _CornerBracketPainter(
            color: AppColors.primaryLight.withValues(alpha: 0.25),
            strokeWidth: 5,
            isTopLeft: true,
          ),
        ),
      ),

      // Corner bracket - bottom right
      Positioned(
        bottom: 80,
        right: 0,
        child: CustomPaint(
          size: const Size(90, 90),
          painter: _CornerBracketPainter(
            color: AppColors.secondary.withValues(alpha: 0.20),
            strokeWidth: 5,
            isTopLeft: false,
          ),
        ),
      ),

      // Side bar left
      Positioned(
        top: size.height * 0.2,
        left: 0,
        child: Container(
          width: 6,
          height: size.height * 0.3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primaryLight.withValues(alpha: 0.35),
                AppColors.primaryLight.withValues(alpha: 0),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(3),
              bottomRight: Radius.circular(3),
            ),
          ),
        ),
      ),

      // Side bar right
      Positioned(
        top: size.height * 0.45,
        right: 0,
        child: Container(
          width: 6,
          height: size.height * 0.25,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.secondary.withValues(alpha: 0),
                AppColors.secondary.withValues(alpha: 0.30),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(3),
              bottomLeft: Radius.circular(3),
            ),
          ),
        ),
      ),

      // Leaf shapes
      Positioned(
        top: size.height * 0.15,
        right: 20,
        child: _LeafShape(
          size: 20,
          color: AppColors.primaryLight.withValues(alpha: 0.15),
        ),
      ),
      Positioned(
        top: size.height * 0.35,
        left: 20,
        child: _LeafShape(
          size: 16,
          color: AppColors.primaryLight.withValues(alpha: 0.12),
        ),
      ),
      Positioned(
        bottom: size.height * 0.25,
        left: 30,
        child: _LeafShape(
          size: 14,
          color: AppColors.secondary.withValues(alpha: 0.14),
        ),
      ),

      // Diamond accent
      Positioned(
        top: size.height * 0.08,
        right: size.width * 0.15,
        child: CustomPaint(
          size: const Size(40, 40),
          painter: _SeedDiamondPainter(
            color: AppColors.secondary.withValues(alpha: 0.15),
          ),
        ),
      ),

      // Growth circle accent
      Positioned(
        bottom: size.height * 0.15,
        right: size.width * 0.08,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryLight.withValues(alpha: 0.18),
              width: 3,
            ),
          ),
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withValues(alpha: 0.08),
              ),
            ),
          ),
        ),
      ),

      // Grid dots
      Positioned.fill(
        child: CustomPaint(
          painter: _GridDotsPainter(
            color: Colors.white.withValues(alpha: 0.03),
          ),
        ),
      ),
    ];
  }
}

// ═══════════════════════════════════════════════════════════════
// PAINTERS
// ═══════════════════════════════════════════════════════════════

class _CornerBracketPainter extends CustomPainter {
  _CornerBracketPainter({
    required this.color,
    required this.strokeWidth,
    required this.isTopLeft,
  });

  final Color color;
  final double strokeWidth;
  final bool isTopLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square;

    final path = Path();
    if (isTopLeft) {
      path.moveTo(0, size.height * 0.7);
      path.lineTo(0, 0);
      path.lineTo(size.width * 0.7, 0);
    } else {
      path.moveTo(size.width, size.height * 0.3);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width * 0.3, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LeafShape extends StatelessWidget {
  const _LeafShape({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LeafPainter(color: color),
    );
  }
}

class _LeafPainter extends CustomPainter {
  _LeafPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Hex shape (like Vigilo's bolt, but we call it a seed)
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 30) * math.pi / 180;
      final x = center.dx + radius * 0.95 * math.cos(angle);
      final y = center.dy + radius * 0.95 * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    // Inner circle
    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius * 0.4, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SeedDiamondPainter extends CustomPainter {
  _SeedDiamondPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    canvas.drawPath(path, paint);

    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final innerPath = Path()
      ..moveTo(size.width / 2, size.height * 0.2)
      ..lineTo(size.width * 0.8, size.height / 2)
      ..lineTo(size.width / 2, size.height * 0.8)
      ..lineTo(size.width * 0.2, size.height / 2)
      ..close();
    canvas.drawPath(innerPath, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GridDotsPainter extends CustomPainter {
  _GridDotsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const spacing = 60.0;
    const dotRadius = 1.2;

    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
