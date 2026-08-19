import 'package:flutter/material.dart';

class QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;
  final bool isWide;

  const QuickActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
    this.iconColor = Colors.brown,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: isWide
            ? const BoxConstraints(minWidth: 160)
            : null,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: iconColor.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(
          vertical: isWide ? 16 : 12,
          horizontal: isWide ? 24 : 16,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: isWide ? 28 : 24),
            SizedBox(width: isWide ? 12 : 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: isWide ? 16 : 14,
                color: iconColor.withOpacity(0.9),
              ),
            ),
            if (isWide) const SizedBox(width: 8),
            if (isWide) Icon(
              Icons.chevron_right,
              color: iconColor.withOpacity(0.6),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}