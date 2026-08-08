import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;

import '../models/detection.dart';
import '../services/yolo_service.dart';

class DiseaseController extends GetxController {
  final MultiYOLOService _service = MultiYOLOService();
  final ImagePicker _picker = ImagePicker();

  var isInitialized = false.obs;
  var isProcessing = false.obs;
  var selectedImage = Rx<File?>(null);
  var detections = <Detection>[].obs;
  var statusMessage = 'Initializing disease detection...'.obs;

  static const Duration minLoadingDelay = Duration(milliseconds: 1500);

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await Permission.camera.request();
      await Permission.photos.request();

      statusMessage.value = 'Loading disease detection model...';
      await _service.initialize();

      // ✅ AUTO-SELECT DISEASE MODEL
      _service.switchModel('Disease Detection');

      isInitialized.value = true;
      statusMessage.value = 'Ready to detect diseases!';

      Get.snackbar(
        'Ready',
        'Disease detection model loaded',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      statusMessage.value = 'Error: $e';
      Get.snackbar(
        'Error',
        'Failed to load model: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> pickImage(ImageSource source) async {
    if (!isInitialized.value) {
      Get.snackbar(
        'Please Wait',
        'Model is still loading...',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (file == null) return;

      selectedImage.value = File(file.path);
      isProcessing.value = true;
      detections.clear();
      statusMessage.value = 'Analyzing...';

      final startTime = DateTime.now();

      final bytes = await selectedImage.value!.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image != null) {
        final results = await _service.detect(image);

        final processingTime = DateTime.now().difference(startTime);
        if (processingTime < minLoadingDelay) {
          await Future.delayed(minLoadingDelay - processingTime);
        }

        await Future.delayed(const Duration(milliseconds: 500));

        detections.value = results;
        statusMessage.value = results.isEmpty
            ? 'No disease detected - Plant appears healthy'
            : 'Disease detected! Found ${results.length} issue(s)';
      } else {
        throw Exception('Failed to decode image');
      }
    } catch (e) {
      statusMessage.value = 'Detection failed';
      print('❌ Disease Detection Error: $e');
      Get.snackbar(
        'Error',
        'Detection failed: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      await Future.delayed(const Duration(milliseconds: 300));
      isProcessing.value = false;
    }
  }

  void clearImage() {
    selectedImage.value = null;
    detections.clear();
    statusMessage.value = 'Ready to detect diseases!';
  }

  @override
  void onClose() {
    _service.dispose();
    super.onClose();
  }
}