import 'package:image/image.dart' as img;

/// Utility functions for image processing
class ImageUtils {
  /// Resize image to specified dimensions
  static img.Image resizeImage(img.Image image, int width, int height) {
    return img.copyResize(image, width: width, height: height);
  }

  /// Normalize pixel to 0-1 range
  static double normalizePixel(int value) => value / 255.0;

  /// Clamp value between min and max
  static double clamp(double val, double minVal, double maxVal) =>
      val < minVal ? minVal : (val > maxVal ? maxVal : val);
}