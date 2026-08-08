import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/detection_controller.dart';
import 'controllers/disease_controller.dart';  // ✅ ADD
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/detection_screen.dart';
import 'screens/disease_screen.dart';  // ✅ ADD

void main() {
  runApp(const VisionAIApp());
}

class VisionAIApp extends StatelessWidget {
  const VisionAIApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'VisionAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        fontFamily: 'SF Pro',
        useMaterial3: true,
      ),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const SplashScreen()),
        GetPage(name: '/home', page: () => const HomeScreen()),

        GetPage(
          name: '/detection',
          page: () => const DetectionScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<DetectionController>(() => DetectionController());
          }),
        ),




        // ✅ ADD DISEASE ROUTE
        GetPage(
          name: '/disease',
          page: () => const DiseaseScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut<DiseaseController>(() => DiseaseController());
          }),
        ),
      ],
    );
  }
}