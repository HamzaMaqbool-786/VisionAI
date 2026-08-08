import 'package:flutter/material.dart';

class SimpleModelSelector extends StatelessWidget {
  final String? currentModel;
  final List<String> availableModels;
  final Function(String) onModelSelected;

  const SimpleModelSelector({
    super.key,
    required this.currentModel,
    required this.availableModels,
    required this.onModelSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.model_training, color: Colors.blue),
          const SizedBox(width: 12),
          const Text(
            'Model:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButton<String>(
              value: currentModel,
              isExpanded: true,
              underline: const SizedBox(),
              items: availableModels.map((model) {
                return DropdownMenuItem(
                  value: model,
                  child: Text(model),
                );
              }).toList(),
              onChanged: (model) {
                if (model != null) {
                  onModelSelected(model);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}