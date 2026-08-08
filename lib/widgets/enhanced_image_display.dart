import 'dart:io';
import 'package:flutter/material.dart';
import '../models/detection.dart';
import '../utils/constants.dart';
import '../utils/app_colors.dart';

class EnhancedImageDisplay extends StatelessWidget {
  final File? image;
  final List<Detection> detections;
  final bool isLoading;

  const EnhancedImageDisplay({
    super.key,
    required this.image,
    required this.detections,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return _buildPlaceholder();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Stack(
          children: [
            // Image
            Image.file(
              image!,
              fit: BoxFit.contain,
              width: double.infinity,
            ),

            // Loading overlay with blur
            if (isLoading) _buildLoadingOverlay(),

            // Detection boxes
            if (!isLoading && detections.isNotEmpty)
              CustomPaint(
                painter: EnhancedBoundingBoxPainter(detections: detections),
                child: Container(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.accent.withOpacity(0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.image_outlined,
                size: 80,
                color: AppColors.primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppConstants.noImageMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'AI will analyze and detect objects',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.black.withOpacity(0.5),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'AI is analyzing...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please wait a moment',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EnhancedBoundingBoxPainter extends CustomPainter {
  final List<Detection> detections;

  EnhancedBoundingBoxPainter({required this.detections});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < detections.length; i++) {
      final detection = detections[i];
      final color = AppColors.detectionColors[i % AppColors.detectionColors.length];

      _drawBoundingBox(canvas, detection, color);
      _drawLabel(canvas, detection, color);
    }
  }

  void _drawBoundingBox(Canvas canvas, Detection detection, Color color) {
    // Outer glow
    final glowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = AppConstants.boundingBoxStrokeWidth + 4
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          detection.x,
          detection.y,
          detection.width,
          detection.height,
        ),
        const Radius.circular(8),
      ),
      glowPaint,
    );

    // Main box
    final paint = Paint()
      ..color = color
      ..strokeWidth = AppConstants.boundingBoxStrokeWidth
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          detection.x,
          detection.y,
          detection.width,
          detection.height,
        ),
        const Radius.circular(8),
      ),
      paint,
    );

    // Corner accents
    _drawCornerAccents(canvas, detection, color);
  }

  void _drawCornerAccents(Canvas canvas, Detection detection, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final cornerLength = 20.0;

    // Top-left
    canvas.drawLine(
      Offset(detection.x, detection.y),
      Offset(detection.x + cornerLength, detection.y),
      paint,
    );
    canvas.drawLine(
      Offset(detection.x, detection.y),
      Offset(detection.x, detection.y + cornerLength),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(detection.x + detection.width, detection.y),
      Offset(detection.x + detection.width - cornerLength, detection.y),
      paint,
    );
    canvas.drawLine(
      Offset(detection.x + detection.width, detection.y),
      Offset(detection.x + detection.width, detection.y + cornerLength),
      paint,
    );
  }

  void _drawLabel(Canvas canvas, Detection detection, Color color) {
    final textSpan = TextSpan(
      text: ' ${detection.displayText} ',
      style: const TextStyle(
        color: Colors.white,
        fontSize: AppConstants.labelFontSize,
        fontWeight: FontWeight.bold,
        shadows: [
          Shadow(
            blurRadius: 2,
            color: Colors.black45,
          ),
        ],
      ),
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        detection.x,
        detection.y - textPainter.height - 8,
        textPainter.width + 4,
        textPainter.height + 8,
      ),
      const Radius.circular(6),
    );

    // Label background with gradient
    final gradient = LinearGradient(
      colors: [color, color.withOpacity(0.8)],
    );

    final paint = Paint()..shader = gradient.createShader(labelRect.outerRect);
    canvas.drawRRect(labelRect, paint);

    // Label shadow
    final shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawRRect(labelRect.shift(const Offset(0, 2)), shadowPaint);

    // Text
    textPainter.paint(
      canvas,
      Offset(detection.x + 2, detection.y - textPainter.height - 4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}