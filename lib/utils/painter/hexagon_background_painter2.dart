
import 'package:flutter/material.dart';

import '../constants/colors.dart';

class HexagonBorder extends ShapeBorder {
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final double w = rect.width;
    final double h = rect.height;
    return Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w, h * 0.25)
      ..lineTo(w, h * 0.75)
      ..lineTo(w * 0.5, h)
      ..lineTo(0, h * 0.75)
      ..lineTo(0, h * 0.25)
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();
}

class HexagonBackgroundPainter2 extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hexPath = Path();
    final isNarrow = size.width < 700;
    void drawHexagon(
        double x,
        double y,
        {
          bool shadow = false,
          Color color = const Color(0xFFE5BE95),
          double width = 60,
          double height = 60,
        }
        ) {
      hexPath.reset();
      final paint = Paint()..color = color;

      // Hexagon points calculation using custom width/height
      hexPath
        ..moveTo(x + width * 0.5, y)
        ..lineTo(x + width, y + height * 0.25)
        ..lineTo(x + width, y + height * 0.75)
        ..lineTo(x + width * 0.5, y + height)
        ..lineTo(x, y + height * 0.75)
        ..lineTo(x, y + height * 0.25)
        ..close();

      if (shadow) {
        canvas.drawShadow(hexPath, Colors.black54, 4.0, true);
      }
      canvas.drawPath(hexPath, paint);
    }

    // Now you can specify size for each hexagon individually
    drawHexagon(30, 30,
      shadow: true,
      color: TColors.primary,
      width: 60,
      height: 60,
    );

    drawHexagon(120, 100,
      shadow: true,
      color: TColors.primary,
      width: 30,
      height: 30,
    );

    drawHexagon(size.width - 100, -45,
      shadow: true,
      color: TColors.primary,
      width: 120,
      height: 120,
    );

    drawHexagon(isNarrow ?size.width/2 - 125: size.width/2 -200, isNarrow?size.height/2 -125:size.height/2-250,
      shadow: true,
      color: TColors.primary3,
      width: isNarrow ? 250:400,
      height: isNarrow ? 250:400,
    );

    drawHexagon(-10, size.height - 50,
      shadow: true,
      color: TColors.primary3,
      width: 80,
      height: 80,
    );

    isNarrow? SizedBox():drawHexagon(130, size.height - 120,
      shadow: true,
      color: TColors.primary3,
      width: 40,
      height: 40,
    );

    drawHexagon(size.width - 80, size.height - 60,
      shadow: true,
      color: TColors.primary3,
      width: 120,
      height: 120,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}