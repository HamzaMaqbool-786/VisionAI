/// Represents a single object detection result
class Detection {
  final String label;
  final double confidence;
  final double x;
  final double y;
  final double width;
  final double height;

  Detection({
    required this.label,
    required this.confidence,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Get formatted confidence percentage
  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  /// Get display string
  String get displayText => '$label: $confidencePercent';

  /// Get bounding box right coordinate
  double get right => x + width;

  /// Get bounding box bottom coordinate
  double get bottom => y + height;

  /// Calculate area of bounding box
  double get area => width * height;

  @override
  String toString() => displayText;

  /// Calculate Intersection over Union with another detection
  double calculateIoU(Detection other) {
    final intersectionX1 = x > other.x ? x : other.x;
    final intersectionY1 = y > other.y ? y : other.y;
    final intersectionX2 = right < other.right ? right : other.right;
    final intersectionY2 = bottom < other.bottom ? bottom : other.bottom;

    final intersectionWidth = (intersectionX2 - intersectionX1).clamp(0.0, double.infinity);
    final intersectionHeight = (intersectionY2 - intersectionY1).clamp(0.0, double.infinity);
    final intersectionArea = intersectionWidth * intersectionHeight;

    final unionArea = area + other.area - intersectionArea;

    return unionArea > 0 ? intersectionArea / unionArea : 0.0;
  }
}