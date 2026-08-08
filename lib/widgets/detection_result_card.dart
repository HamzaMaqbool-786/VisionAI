import 'package:flutter/material.dart';
import '../models/detection.dart';

/// Widget to display detection results
class DetectionResultCard extends StatelessWidget {
  final List<Detection> detections;

  const DetectionResultCard({
    super.key,
    required this.detections,
  });

  @override
  Widget build(BuildContext context) {
    if (detections.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border(
          top: BorderSide(color: Colors.blue.shade200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Detected Objects (${detections.length}):',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.blue.shade900,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: detections.map(_buildDetectionChip).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionChip(Detection detection) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: Colors.blue.shade700,
        child: Text(
          detection.label[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      label: Text(detection.displayText),
      backgroundColor: Colors.blue.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}