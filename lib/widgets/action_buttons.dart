import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Widget for camera and gallery action buttons
class ActionButtons extends StatelessWidget {
  final bool enabled;
  final Function(ImageSource) onImageSourceSelected;

  const ActionButtons({
    super.key,
    required this.enabled,
    required this.onImageSourceSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildButton(
              context,
              icon: Icons.camera_alt,
              label: 'Camera',
              onPressed: enabled
                  ? () => onImageSourceSelected(ImageSource.camera)
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildButton(
              context,
              icon: Icons.photo_library,
              label: 'Gallery',
              onPressed: enabled
                  ? () => onImageSourceSelected(ImageSource.gallery)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required VoidCallback? onPressed,
      }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}