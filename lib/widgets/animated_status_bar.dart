import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class AnimatedStatusBar extends StatelessWidget {
  final bool isReady;
  final String message;
  final bool isProcessing;

  const AnimatedStatusBar({
    super.key,
    required this.isReady,
    required this.message,
    this.isProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        boxShadow: [
          BoxShadow(
            color: _getBackgroundColor().withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isProcessing)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(_getIconColor()),
              ),
            )
          else
            Icon(
              _getIcon(),
              color: _getIconColor(),
              size: 24,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: _getTextColor(),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isReady && !isProcessing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Ready',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    if (isProcessing) return AppColors.accent;
    return isReady ? AppColors.success : AppColors.warning;
  }

  Color _getIconColor() => Colors.white;
  Color _getTextColor() => Colors.white;

  IconData _getIcon() {
    if (isProcessing) return Icons.psychology;
    return isReady ? Icons.check_circle : Icons.downloading;
  }
}