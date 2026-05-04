import 'package:flutter/material.dart';
import '../theme/grit_colors.dart';

class GritFab extends StatelessWidget {
  final VoidCallback? onTap;

  const GritFab({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: GritColors.primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(
          Icons.add,
          size: 26,
          color: GritColors.onPrimary,
        ),
      ),
    );
  }
}
