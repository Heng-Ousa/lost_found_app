import 'package:flutter/material.dart';

class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final palette = switch (type) {
      'location' => const [Color(0xFFEAF3FF), Color(0xFFF9F7F0)],
      'map' => const [Color(0xFFE8F5EE), Color(0xFFF8F8F1)],
      'chat' => const [Color(0xFFF1ECFF), Color(0xFFFFF5E9)],
      'target' => const [Color(0xFFE8F2FF), Color(0xFFFFF4D6)],
      _ => const [Color(0xFFF1F3F6), Color(0xFFFAF9F6)],
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.maxWidth;

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: palette,
              ),
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  top: size * 0.08,
                  right: -size * 0.12,
                  child: _SoftCircle(
                    diameter: size * 0.48,
                    color: Colors.white.withValues(alpha: 0.36),
                  ),
                ),
                Positioned(
                  bottom: -size * 0.2,
                  left: -size * 0.08,
                  child: _SoftCircle(
                    diameter: size * 0.56,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                switch (type) {
                  'location' => _LocationScene(size: size),
                  'map' => _MapScene(size: size),
                  'chat' => _ChatScene(size: size),
                  'target' => _TargetScene(size: size),
                  _ => _LocationScene(size: size),
                },
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _LocationScene extends StatelessWidget {
  const _LocationScene({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: size * 0.17,
        top: size * 0.24,
        width: size * 0.67,
        height: size * 0.53,
        child: Transform.rotate(
          angle: -0.07,
          child: _MapPanel(size: size * 0.67),
        ),
      ),
      Positioned(
        left: size * 0.39,
        top: size * 0.2,
        child: _MapPin(diameter: size * 0.23),
      ),
      Positioned(
        left: size * 0.08,
        bottom: size * 0.1,
        child: _FloatingInfoCard(
          size: size * 0.42,
          icon: Icons.photo_camera_outlined,
          color: const Color(0xFFFFC400),
        ),
      ),
      Positioned(
        top: size * 0.13,
        right: size * 0.1,
        child: _FloatingIcon(
          diameter: size * 0.15,
          icon: Icons.check_rounded,
          color: const Color(0xFF38A879),
          background: const Color(0xFFE1F4E9),
        ),
      ),
    ],
  );
}

class _MapScene extends StatelessWidget {
  const _MapScene({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: size * 0.11,
        top: size * 0.2,
        width: size * 0.78,
        height: size * 0.62,
        child: Transform.rotate(
          angle: 0.035,
          child: _MapPanel(size: size * 0.78, detailed: true),
        ),
      ),
      Positioned(
        left: size * 0.25,
        top: size * 0.35,
        child: _MapPin(diameter: size * 0.17, color: const Color(0xFF56AD91)),
      ),
      Positioned(
        right: size * 0.18,
        bottom: size * 0.26,
        child: _MapPin(diameter: size * 0.16, color: const Color(0xFFFFC400)),
      ),
      Positioned(
        top: size * 0.1,
        left: size * 0.1,
        child: _FloatingIcon(
          diameter: size * 0.16,
          icon: Icons.tune_rounded,
          color: const Color(0xFF438B73),
          background: Colors.white,
        ),
      ),
      Positioned(
        right: size * 0.08,
        bottom: size * 0.1,
        child: _FloatingIcon(
          diameter: size * 0.17,
          icon: Icons.near_me_rounded,
          color: const Color(0xFF1F2937),
          background: const Color(0xFFFFE58A),
        ),
      ),
    ],
  );
}

class _ChatScene extends StatelessWidget {
  const _ChatScene({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: size * 0.14,
        top: size * 0.18,
        width: size * 0.7,
        height: size * 0.47,
        child: Container(
          padding: EdgeInsets.all(size * 0.05),
          decoration: _cardDecoration(color: Colors.white, radius: size * 0.07),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(size: size * 0.125, color: const Color(0xFFDCEBFF)),
                  SizedBox(width: size * 0.035),
                  Expanded(
                    child: Column(
                      children: [
                        _Line(
                          width: size * 0.27,
                          color: const Color(0xFFCBD5E1),
                        ),
                        SizedBox(height: size * 0.025),
                        _Line(
                          width: size * 0.18,
                          color: const Color(0xFFE2E8F0),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.more_horiz_rounded,
                    color: const Color(0xFF94A3B8),
                    size: size * 0.09,
                  ),
                ],
              ),
              SizedBox(height: size * 0.04),
              Container(
                width: size * 0.43,
                height: size * 0.08,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(size * 0.05),
                ),
              ),
              SizedBox(height: size * 0.025),
              Container(
                width: size * 0.52,
                height: size * 0.08,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2C7),
                  borderRadius: BorderRadius.circular(size * 0.05),
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        right: size * 0.09,
        bottom: size * 0.15,
        child: Container(
          width: size * 0.45,
          height: size * 0.23,
          padding: EdgeInsets.symmetric(horizontal: size * 0.05),
          decoration: _cardDecoration(
            color: const Color(0xFFFFC400),
            radius: size * 0.065,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_rounded,
                color: const Color(0xFF241E0D),
                size: size * 0.1,
              ),
              SizedBox(width: size * 0.035),
              Row(
                children: List.generate(
                  3,
                  (index) => Container(
                    width: size * 0.025,
                    height: size * 0.025,
                    margin: EdgeInsets.symmetric(horizontal: size * 0.009),
                    decoration: const BoxDecoration(
                      color: Color(0xFF5C4B13),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: size * 0.1,
        bottom: size * 0.12,
        child: _Avatar(size: size * 0.19, color: const Color(0xFFFFE4C9)),
      ),
      Positioned(
        top: size * 0.11,
        right: size * 0.11,
        child: _FloatingIcon(
          diameter: size * 0.15,
          icon: Icons.favorite_rounded,
          color: const Color(0xFFE66B64),
          background: Colors.white,
        ),
      ),
    ],
  );
}

class _TargetScene extends StatelessWidget {
  const _TargetScene({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Container(
        width: size * 0.68,
        height: size * 0.68,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF7FA4C8).withValues(alpha: 0.17),
            width: size * 0.045,
          ),
        ),
      ),
      Container(
        width: size * 0.49,
        height: size * 0.49,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.66),
          border: Border.all(color: Colors.white, width: size * 0.025),
        ),
      ),
      Container(
        width: size * 0.31,
        height: size * 0.31,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFD84D), Color(0xFFFFB900)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE5AC00).withValues(alpha: 0.28),
              blurRadius: size * 0.07,
              offset: Offset(0, size * 0.025),
            ),
          ],
        ),
        child: Icon(
          Icons.my_location_rounded,
          size: size * 0.18,
          color: const Color(0xFF282313),
        ),
      ),
      Positioned(
        top: size * 0.12,
        left: size * 0.1,
        child: _FloatingIcon(
          diameter: size * 0.16,
          icon: Icons.place_rounded,
          color: const Color(0xFF4385B9),
          background: Colors.white,
        ),
      ),
      Positioned(
        right: size * 0.08,
        bottom: size * 0.12,
        child: _FloatingInfoCard(
          size: size * 0.4,
          icon: Icons.near_me_outlined,
          color: const Color(0xFF4385B9),
        ),
      ),
      Positioned(
        top: size * 0.26,
        right: size * 0.13,
        child: _Sparkle(size: size * 0.09),
      ),
      Positioned(
        bottom: size * 0.23,
        left: size * 0.15,
        child: _Sparkle(size: size * 0.06, color: const Color(0xFFFFC400)),
      ),
    ],
  );
}

class _MapPanel extends StatelessWidget {
  const _MapPanel({required this.size, this.detailed = false});

  final double size;
  final bool detailed;

  @override
  Widget build(BuildContext context) => Container(
    decoration: _cardDecoration(
      color: const Color(0xFFFCFEFC),
      radius: size * 0.08,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.08),
      child: CustomPaint(
        painter: _StreetMapPainter(detailed: detailed),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _StreetMapPainter extends CustomPainter {
  const _StreetMapPainter({required this.detailed});

  final bool detailed;

  @override
  void paint(Canvas canvas, Size size) {
    final shortSide = size.shortestSide;
    final blocks = [
      (0.08, 0.12, 0.27, 0.2, const Color(0xFFDCEFE3)),
      (0.56, 0.08, 0.29, 0.24, const Color(0xFFE8F1DE)),
      (0.1, 0.59, 0.3, 0.24, const Color(0xFFE9F1DF)),
      (0.62, 0.57, 0.25, 0.25, const Color(0xFFDDEFE5)),
    ];

    for (final (x, y, width, height, color) in blocks) {
      final rect = Rect.fromLTWH(
        size.width * x,
        size.height * y,
        size.width * width,
        size.height * height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(shortSide * 0.045)),
        Paint()..color = color,
      );
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = shortSide * (detailed ? 0.105 : 0.13);
    final road = Path()
      ..moveTo(size.width * 0.03, size.height * 0.49)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.4,
        size.width * 0.45,
        size.height * 0.61,
        size.width * 0.63,
        size.height * 0.45,
      )
      ..cubicTo(
        size.width * 0.77,
        size.height * 0.32,
        size.width * 0.88,
        size.height * 0.38,
        size.width * 1.03,
        size.height * 0.27,
      );
    canvas.drawPath(road, roadPaint);

    if (!detailed) return;

    final sideRoadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = shortSide * 0.045;
    final sideRoad = Path()
      ..moveTo(size.width * 0.46, size.height * -0.03)
      ..cubicTo(
        size.width * 0.42,
        size.height * 0.28,
        size.width * 0.58,
        size.height * 0.68,
        size.width * 0.53,
        size.height * 1.03,
      );
    canvas.drawPath(sideRoad, sideRoadPaint);

    final routePaint = Paint()
      ..color = const Color(0xFFFFB900)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = shortSide * 0.025;
    final route = Path()
      ..moveTo(size.width * 0.2, size.height * 0.74)
      ..cubicTo(
        size.width * 0.34,
        size.height * 0.64,
        size.width * 0.4,
        size.height * 0.5,
        size.width * 0.53,
        size.height * 0.47,
      )
      ..cubicTo(
        size.width * 0.68,
        size.height * 0.43,
        size.width * 0.75,
        size.height * 0.29,
        size.width * 0.82,
        size.height * 0.17,
      );
    canvas.drawPath(route, routePaint);
  }

  @override
  bool shouldRepaint(_StreetMapPainter oldDelegate) =>
      oldDelegate.detailed != detailed;
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.diameter, this.color = const Color(0xFFFFC400)});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: Colors.white, width: diameter * 0.1),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF172033).withValues(alpha: 0.16),
          blurRadius: diameter * 0.25,
          offset: Offset(0, diameter * 0.08),
        ),
      ],
    ),
    child: Icon(
      Icons.location_on_rounded,
      size: diameter * 0.64,
      color: const Color(0xFF212019),
    ),
  );
}

class _FloatingInfoCard extends StatelessWidget {
  const _FloatingInfoCard({
    required this.size,
    required this.icon,
    required this.color,
  });

  final double size;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size * 0.42,
    padding: EdgeInsets.all(size * 0.08),
    decoration: _cardDecoration(color: Colors.white, radius: size * 0.12),
    child: Row(
      children: [
        Container(
          width: size * 0.23,
          height: size * 0.23,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(size * 0.08),
          ),
          child: Icon(icon, size: size * 0.14, color: color),
        ),
        SizedBox(width: size * 0.07),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Line(width: size * 0.18, color: const Color(0xFF64748B)),
              SizedBox(height: size * 0.035),
              _Line(width: size * 0.12, color: const Color(0xFFCBD5E1)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _FloatingIcon extends StatelessWidget {
  const _FloatingIcon({
    required this.diameter,
    required this.icon,
    required this.color,
    required this.background,
  });

  final double diameter;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: _cardDecoration(color: background, radius: diameter / 2),
    child: Icon(icon, color: color, size: diameter * 0.53),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: Colors.white, width: size * 0.08),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF172033).withValues(alpha: 0.1),
          blurRadius: size * 0.2,
          offset: Offset(0, size * 0.06),
        ),
      ],
    ),
    child: Icon(
      Icons.person_rounded,
      color: const Color(0xFF526477),
      size: size * 0.64,
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: width * 0.12,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
  );
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size, this.color = const Color(0xFF7EA6C9)});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Icon(Icons.auto_awesome_rounded, size: size, color: color);
}

BoxDecoration _cardDecoration({required Color color, required double radius}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF243247).withValues(alpha: 0.12),
          blurRadius: radius * 0.65,
          offset: Offset(0, radius * 0.22),
        ),
      ],
    );
