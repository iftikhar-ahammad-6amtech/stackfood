import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,
      autoStart: true,
      autoStartOnBoot: true,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: true,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );

  await service.startService();
}

bool onIosBackground(ServiceInstance service) {
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  await Firebase.initializeApp();
  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: "Location Tracker",
      content: "Tracking location in background",
    );
  }

  // Timer.periodic(const Duration(seconds: 10), (timer) async {
  //   try {
  //     Position position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high,
  //       timeLimit: const Duration(seconds: 8),
  //     );
  //
  //     // print("LAT: ${position.latitude}, LNG: ${position.longitude}");
  //     // print("Time: ${DateTime.now()}");
  //
  //     await FirebaseFirestore.instance.collection("locations").add({
  //       "lat": position.latitude,
  //       "lng": position.longitude,
  //       "timestamp": FieldValue.serverTimestamp(),
  //     });
  //
  //
  //   } catch (e) {
  //   }
  // });
}