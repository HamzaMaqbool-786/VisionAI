class AppConstants {
  // Model paths - ADD YOUR MODELS HERE
  static const String yolov8ModelPath = 'assets/yolov8n.tflite';
  static const String yolov9sModelPath = 'assets/yolov9s.tflite';
  static const String yolo12nModelPath = 'assets/yolo12n.tflite';
  static const String diseaseModelPath = 'assets/disease_model.tflite';  // ✅ ADD THIS



  // Add more models here as needed

  static const String labelsPath = 'assets/labels.txt';
  static const String labelsDiseaseModelPath = 'assets/labels_disease.txt';  // ✅ ADD THIS

  static const String labelsYolov9sPath = 'assets/labels_yolov9s.txt';


  static const int inputSize = 640;

  // Detection thresholds
  static const double confidenceThreshold = 0.7;
  static const int maxDetections=50;
  static const double iouThreshold = 0.6;

  // UI strings
  static const String appTitle = 'YOLO Object Detection';
  static const String modelLoadingMessage = 'Loading models...';
  static const String modelLoadedMessage = 'Ready to detect!';
  static const String noImageMessage = 'No image selected';
  static const String analyzingMessage = 'Analyzing...';
  static const String noDetectionsMessage = 'No objects detected';

  // UI
  static const double borderRadius = 16.0;
  static const double boundingBoxStrokeWidth = 3.0;
  static const double labelFontSize = 13.0;
}