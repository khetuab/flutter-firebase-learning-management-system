import 'package:flutter/material.dart';

import '../constants/colors.dart';

class HexagonBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hexPath = Path();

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

    // Large centered hexagon using MediaQuery calculations
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final isLarge = size.width > 600;


    // Keep your other hexagons if needed
    isLarge?drawHexagon(
      size.width - 80, -30,
      shadow: true,
      color: TColors.primary,
      width: 140,
      height: 140,
    ):null;

    isLarge?drawHexagon(
      size.width - 180,
      70,
      shadow: true,
      color: TColors.primary,
      width: 60,
      height: 60,
    ):null;

    isLarge?drawHexagon(
      20,
      20,
      shadow: true,
      color: TColors.primary2,
      width: 120,
      height: 120,
    ):null;
    isLarge?drawHexagon(
      160,
      160,
      shadow: true,
      color: TColors.primary2,
      width: 70,
      height: 70,
    ):null;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class HexagonBorder extends ShapeBorder {
  final double width;
  final double height;

  const HexagonBorder({this.width = 400, this.height = 400});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final double w = width;
    final double h = height;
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