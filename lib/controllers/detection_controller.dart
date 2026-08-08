import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:permission_handler/permission_handler.dart';

import '../models/detection.dart';
import '../services/yolo_service.dart';

class DetectionController extends GetxController {
  final MultiYOLOService _service = MultiYOLOService();
  final ImagePicker _picker = ImagePicker();

  // Observable variables
  var isInitialized = false.obs;
  var isProcessing = false.obs;
  var selectedImage = Rx<File?>(null);
  var detections = <Detection>[].obs;
  var currentModel = Rx<String?>(null);
  var availableModels = <String>[].obs;
  var statusMessage = 'Initializing models...'.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      // Request permissions
      await Permission.camera.request();
      await Permission.photos.request();

      // Initialize models
      statusMessage.value = 'Loading AI models...';
      await _service.initialize();

      // Update state
      isInitialized.value = true;
      availableModels.value = _service.availableModels;
      currentModel.value = _service.currentModelName;
      statusMessage.value = 'Ready to detect!';

      Get.snackbar(
        'Success',
        'All models loaded successfully',
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 2),
      );
    } catch (e) {
      statusMessage.value = 'Error: $e';
      Get.snackbar(
        'Error',
        'Failed to load models: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void switchModel(String modelName) {
    _service.switchModel(modelName);
    currentModel.value = modelName;
    Get.snackbar(
      'Model Switched',
      'Now using $modelName',
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 1),
    );
  }

  Future<void> pickImage(ImageSource source) async {
    if (!isInitialized.value) {
      Get.snackbar(
        'Please Wait',
        'Models are still loading...',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // Pick image
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (file == null) return;

      // ✅ IMMEDIATELY show loading state
      selectedImage.value = File(file.path);
      isProcessing.value = true;
      detections.clear();
      statusMessage.value = 'Analyzing...';

      // ✅ ADD MINIMUM DELAY (1-2 seconds) for better UX
      await Future.delayed(const Duration(milliseconds: 1500));

      // Decode image
      final bytes = await selectedImage.value!.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image != null) {
        // Run detection
        final results = await _service.detect(image);

        // ✅ ADD ANOTHER SMALL DELAY to show results smoothly
        await Future.delayed(const Duration(milliseconds: 500));

        // Update state
        detections.value = results;
        statusMessage.value = results.isEmpty
            ? 'No objects detected'
            : 'Found ${results.length} object(s)';
      } else {
        throw Exception('Failed to decode image');
      }
    } catch (e) {
      statusMessage.value = 'Detection failed';
      Get.snackbar(
        'Error',
        'Detection failed: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      // ✅ SMOOTH transition out of loading
      await Future.delayed(const Duration(milliseconds: 300));
      isProcessing.value = false;
    }
  }
  void clearImage() {
    selectedImage.value = null;
    detections.clear();
    statusMessage.value = 'Ready to detect!';
  }

  @override
  void onClose() {
    _service.dispose();
    super.onClose();
  }
}