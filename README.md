# VisionAI — Multi-Model Computer Vision Platform

A production-grade Flutter application that runs multiple on-device computer vision models — object detection, disease diagnosis, and OCR — with real-time inference, dynamic model-switching, and optimized memory management.

Built to solve a real problem: running several heavy AI models on a mobile device without killing performance, memory, or battery life.

---

## Features

- **Multi-model architecture** — dynamically switch between 5+ TensorFlow Lite / YOLO (v8, v9, v12) models at runtime, with lazy initialization so unused models never consume memory
- **Real-time inference** — sub-3-second inference on 640×640 images while maintaining 85%+ model accuracy
- **Crop disease detection** — 3-class maize disease classifier (blight, leaf spot, mosaic virus) with live bounding-box overlays rendered via `CustomPaint`, running at sub-50ms per frame
- **Optimized NMS post-processing** — custom Non-Max Suppression tuned across 8,400 prediction boxes per image, cutting false-positive detections by 65%
- **On-device OCR** — text extraction via Google ML Kit, no network round-trip required
- **Offline-first** — all inference runs fully on-device; no images or data leave the phone

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State Management | GetX |
| ML Inference | TensorFlow Lite, YOLO (v8 / v9 / v12) |
| Text Recognition | Google ML Kit |
| Model Tooling | Python (model conversion & optimization) |
| Rendering | Custom `CustomPaint` overlays for real-time bounding boxes |

---

## Architecture Overview

```
lib/
├── core/
│   ├── models/            # TFLite model wrappers & metadata
│   ├── inference/          # Model loading, lazy init, inference engine
│   └── postprocessing/     # NMS, box decoding, confidence filtering
├── features/
│   ├── object_detection/   # YOLO-based detection UI + logic
│   ├── disease_detection/  # Maize disease classifier module
│   └── ocr/                 # ML Kit text recognition module
├── shared/
│   ├── widgets/            # Reusable UI components (overlays, camera view)
│   └── controllers/         # GetX controllers
└── main.dart
```

Models are loaded **lazily** — only initialized when the corresponding feature is opened — and released from memory when switching away, which keeps peak memory usage low even with 5+ available models bundled in the app.

---

## Performance Highlights

- ⚡ **Sub-3s inference** on 640×640 input images
- 🎯 **85%+ accuracy** across object detection, disease diagnosis, and OCR tasks
- 🖼️ **Sub-50ms overlay rendering** for real-time bounding-box feedback
- 📉 **65% reduction in false positives** after custom NMS tuning across 8,400 boxes/image
- 🧠 **Dynamic model-switching** with zero cold-start penalty after first load

---

## Getting Started

### Prerequisites
- Flutter SDK (>= 3.x)
- Dart (>= 3.x)
- Android Studio / Xcode for device deployment
- A physical device recommended for accurate inference benchmarking (emulators do not reflect real-world performance)

### Installation

```bash
# Clone the repository
git clone https://github.com/HamzaMaqbool-786/VisionAI.git
cd VisionAI

# Install dependencies
flutter pub get

# Run on a connected device
flutter run
```

### Model Setup
Pretrained `.tflite` models are located in `assets/models/`. To add or swap a model:
1. Convert your model to TensorFlow Lite format (see `tools/convert_model.py`)
2. Place the `.tflite` file in `assets/models/`
3. Register it in `lib/core/models/model_registry.dart`

---

## Demo

📱 Watch VisionAI running live, on-device:

https://github.com/user-attachments/assets/PASTE-YOUR-VIDEO-LINK-HERE

*(See setup note below on how to get this link)*

---

## Roadmap

- [ ] Expand disease detection to additional crop types
- [ ] On-device model fine-tuning support
- [ ] Batch inference mode for gallery images
- [ ] Export detection results (CSV / JSON)

---

## Author

**Hamza Maqbool**
Full Stack Mobile Developer — Flutter & React Native | AI/ML Integration

- GitHub: [@HamzaMaqbool-786](https://github.com/HamzaMaqbool-786)
- LinkedIn: [hamza-maqbool](https://linkedin.com/in/hamza-maqbool-2a7b9a2aa)
- Email: hamzamaqbool.dev@gmail.com

---

## License

This project is available for review as part of my portfolio. Please reach out before reuse or redistribution.