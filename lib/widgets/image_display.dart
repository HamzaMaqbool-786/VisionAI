import 'dart:io';
import 'package:flutter/material.dart';
import '../models/detection.dart';
import '../utils/constants.dart';

/// Widget to display image with detection overlays
class ImageDisplay extends StatelessWidget {
  final File? image;
  final List<Detection> detections;
  final bool isLoading;

  const ImageDisplay({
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

    return Stack(
      children: [
        // Image
        Center(
          child: Image.file(
            image!,
            fit: BoxFit.contain,
          ),
        ),

        // Loading overlay
        if (isLoading) _buildLoadingOverlay(),

        // Detection boxes overlay
        if (!isLoading && detections.isNotEmpty)
          Positioned.fill(
            child: DetectionOverlay(
              detections: detections,
              imageWidth: 640, // set your image size or AppConstants.inputSize
              imageHeight: 640,
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 100,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No image selected',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Analyzing image...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetectionOverlay extends StatelessWidget {
  final List<Detection> detections;
  final double imageWidth;
  final double imageHeight;

  const DetectionOverlay({
    super.key,
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final scaleX = constraints.maxWidth / imageWidth;
      final scaleY = constraints.maxHeight / imageHeight;

      return Stack(
        children: detections.map((d) {
          return Positioned(
            left: d.x * scaleX,
            top: d.y * scaleY,
            width: d.width * scaleX,
            height: d.height * scaleY,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.red,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: Container(
                  color: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    '${d.label} ${(d.confidence * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }
}
