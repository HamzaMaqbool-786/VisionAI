import 'dart:math';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../models/detection.dart';
import '../utils/constants.dart';
import '../utils/image_utils.dart';
import 'dart:typed_data';


/// Model configuration class
class ModelConfig {
  final String name;
  final String modelPath;
  final String labelsPath;
  final int numClasses;

  const ModelConfig({
    required this.name,
    required this.modelPath,
    required this.labelsPath,
    required this.numClasses,
  });
}

/// Simple service to handle multiple YOLO models
class MultiYOLOService {
  static const List<ModelConfig> _modelConfigs = [
    ModelConfig(
      name: 'YOLOv8',
      modelPath: AppConstants.yolov8ModelPath,
      labelsPath: AppConstants.labelsPath,
      numClasses: 80,
    ),
    ModelConfig(
      name: 'YOLOv9s',
      modelPath: AppConstants.yolov9sModelPath,
      labelsPath: AppConstants.labelsPath,
      numClasses: 80,
    ),
    ModelConfig(
      name: 'YOLO12n',
      modelPath: AppConstants.yolo12nModelPath,
      labelsPath: AppConstants.labelsPath,
      numClasses: 80,
    ),
    ModelConfig(
      name: 'Disease Detection',
      modelPath: AppConstants.diseaseModelPath,
      labelsPath: AppConstants.labelsDiseaseModelPath,
      numClasses: 1,
    ),
  ];

  final Map<String, Interpreter> _models = {};
  final Map<String, List<String>> _modelLabels = {};
  final Map<String, int> _modelNumClasses = {};

  String? _currentModelName;

  bool get isInitialized => _models.isNotEmpty;
  String? get currentModelName => _currentModelName;
  List<String> get availableModels => _models.keys.toList();

  Future<void> initialize() async {
    try {
      print('📦 Loading models...');

      for (final config in _modelConfigs) {
        await _loadModel(config);
      }

      if (_models.isNotEmpty) {
        _currentModelName = _models.keys.first;
      }

      print('✅ All models loaded');
    } catch (e) {
      print('❌ Error loading models: $e');
      rethrow;
    }
  }

  Future<void> _loadModel(ModelConfig config) async {
    try {
      print('📥 Loading ${config.name}...');

      final interpreter = await Interpreter.fromAsset(config.modelPath);
      _models[config.name] = interpreter;

      final labelsData = await rootBundle.loadString(config.labelsPath);
      final labels = labelsData
          .split('\n')
          .where((label) => label.trim().isNotEmpty)
          .map((label) => label.trim())
          .toList();

      _modelLabels[config.name] = labels;
      _modelNumClasses[config.name] = config.numClasses;

      print('✅ ${config.name} loaded (${config.numClasses} classes, ${labels.length} labels)');
      _printModelInfo(config.name, interpreter);
    } catch (e) {
      print('⚠️ Could not load ${config.name}: $e');
    }
  }

  void _printModelInfo(String name, Interpreter interpreter) {
    final inputShape = interpreter.getInputTensor(0).shape;
    final outputShape = interpreter.getOutputTensor(0).shape;

    print('   Input: $inputShape');
    print('   Output: $outputShape');
    print("   Output Tensors Count: ${interpreter.getOutputTensors().length}");

  }

  void switchModel(String modelName) {
    if (_models.containsKey(modelName)) {
      _currentModelName = modelName;
      print('🔄 Switched to $modelName');
    }
  }

  Future<List<Detection>> detect(img.Image image) async {
    if (_currentModelName == null) {
      throw Exception('No model selected');
    }

    final interpreter = _models[_currentModelName];
    if (interpreter == null) {
      throw Exception('Model not loaded');
    }

    final startTime = DateTime.now();

    try {
      // Preprocess image
      final inputBuffer = _preprocessImage(image);

      final input = inputBuffer.reshape([
        1,
        AppConstants.inputSize,
        AppConstants.inputSize,
        3
      ]);

      // Get output tensors info
      final outputTensors = interpreter.getOutputTensors();
      print("📤 Total Output Tensors: ${outputTensors.length}");

      final outputs = <int, Object>{};

      // Create Float32List buffer for each output
      for (int i = 0; i < outputTensors.length; i++) {
        final shape = outputTensors[i].shape;
        final buffer = Float32List(shape.reduce((a, b) => a * b));
        outputs[i] = buffer.reshape(shape);
        print("   Output $i shape: $shape");
      }

      // Run inference for multi-output model
      interpreter.runForMultipleInputs([input], outputs);
      print('✅ Inference completed (multi-output)');

      final numClasses = _modelNumClasses[_currentModelName] ?? 80;
      final labels = _modelLabels[_currentModelName] ?? [];

      // Take only the primary detection output (first tensor)
      final primaryOutput = outputs[0] as List;

      final detections = _processOutput(
        primaryOutput[0],
        image.width,
        image.height,
        numClasses,
        labels,
        outputTensors[0].shape,
      );

      final duration = DateTime.now().difference(startTime);
      print('⏱️ $_currentModelName: ${duration.inMilliseconds}ms');
      print('✅ Total detections: ${detections.length}\n');

      return detections;
    } catch (e, stackTrace) {
      print('❌❌❌ DETECTION ERROR ❌❌❌');
      print('Model: $_currentModelName');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('❌❌❌❌❌❌❌❌❌❌❌❌❌❌❌');
      rethrow;
    }
  }

  Float32List _preprocessImage(img.Image image) {
    final resized = ImageUtils.resizeImage(
      image,
      AppConstants.inputSize,
      AppConstants.inputSize,
    );

    final inputSize = AppConstants.inputSize;
    final inputBuffer = Float32List(1 * inputSize * inputSize * 3);

    int index = 0;

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);

        inputBuffer[index++] =
            ImageUtils.normalizePixel(pixel.r.toInt());
        inputBuffer[index++] =
            ImageUtils.normalizePixel(pixel.g.toInt());
        inputBuffer[index++] =
            ImageUtils.normalizePixel(pixel.b.toInt());
      }
    }

    return inputBuffer;
  }

  List<Detection> _processOutput(
      List<List<double>> output,
      int imageWidth,
      int imageHeight,
      int numClasses,
      List<String> labels,
      List<int> outputShape,
      ) {
    final detections = <Detection>[];

    if (output.isEmpty || output[0].isEmpty) {
      print('❌ ERROR: Empty output');
      return detections;
    }

    final numBoxes = output[0].length;
    final actualChannels = output.length;
    final actualClasses = actualChannels - 4; // 4 bbox coords
    final effectiveNumClasses = min(actualClasses, numClasses);

    int highConfCount = 0;

    for (int i = 0; i < numBoxes; i++) {
      double maxConfidence = 0;
      int classIndex = 0;

      // Find class with max confidence
      for (int c = 0; c < effectiveNumClasses; c++) {
        final conf = output[4 + c][i]; // class confidence starts at channel 4
        if (conf > maxConfidence) {
          maxConfidence = conf;
          classIndex = c;
        }
      }

      // Filter by confidence threshold
      if (maxConfidence > AppConstants.confidenceThreshold) {
        try {
          final detection = _createDetection(
            output,
            i,
            classIndex,
            maxConfidence,
            imageWidth,
            imageHeight,
            labels,
          );
          detections.add(detection);
        } catch (e) {
          print('❌ Error creating detection $i: $e');
        }
      }
    }

    print('   Found ${detections.length} above threshold (${AppConstants.confidenceThreshold})');

    // Sort by confidence and keep only top-K detections
    detections.sort((a, b) => b.confidence.compareTo(a.confidence));
    final topDetections = detections.take(AppConstants.maxDetections).toList();

    // Apply NMS on top detections only
    final finalDetections = _applyNMS(topDetections);

    print('   After NMS: ${finalDetections.length}');
    return finalDetections;
  }


  Detection _createDetection(
      List<List<double>> output,
      int index,
      int classIndex,
      double confidence,
      int imageWidth,
      int imageHeight,
      List<String> labels,
      ) {
    try {
      if (output.length < 4) {
        throw Exception('Not enough channels for bounding box');
      }

      if (index >= output[0].length) {
        throw Exception('Index out of bounds');
      }

      final centerX = output[0][index];
      final centerY = output[1][index];
      final width = output[2][index];
      final height = output[3][index];

      if (centerX.isNaN || centerY.isNaN || width.isNaN || height.isNaN) {
        throw Exception('Invalid bounding box values (NaN)');
      }

      final xScale = imageWidth / AppConstants.inputSize;
      final yScale = imageHeight / AppConstants.inputSize;

      final x = (centerX - width / 2) * xScale;
      final y = (centerY - height / 2) * yScale;

      String label;
      if (labels.length == 1) {
        label = labels[0];
      } else if (classIndex < labels.length) {
        label = labels[classIndex];
      } else {
        label = 'class_$classIndex';
      }

      return Detection(
        label: label,
        confidence: confidence,
        x: ImageUtils.clamp(x, 0, imageWidth.toDouble()),
        y: ImageUtils.clamp(y, 0, imageHeight.toDouble()),
        width: ImageUtils.clamp(width * xScale, 0, imageWidth.toDouble()),
        height: ImageUtils.clamp(height * yScale, 0, imageHeight.toDouble()),
      );
    } catch (e) {
      print('❌ Error in _createDetection: $e');
      rethrow;
    }
  }

  List<Detection> _applyNMS(List<Detection> detections) {
    detections.sort((a, b) => b.confidence.compareTo(a.confidence));
    final selected = <Detection>[];

    while (detections.isNotEmpty) {
      final current = detections.removeAt(0);
      selected.add(current);

      detections.removeWhere((d) {
        final iou = current.calculateIoU(d);
        return iou > AppConstants.iouThreshold && current.label == d.label;
      });
    }

    return selected;
  }

  void dispose() {
    for (final interpreter in _models.values) {
      interpreter.close();
    }
    _models.clear();
    _modelLabels.clear();
    _modelNumClasses.clear();
    print('🗑️ Service disposed');
  }
}