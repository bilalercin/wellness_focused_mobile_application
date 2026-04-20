import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import '../core/services/local_storage_service.dart';
import 'app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStorageService = await LocalStorageService.create();

  try {
    await Firebase.initializeApp();
  } catch (error, stackTrace) {
    debugPrint('Firebase initialization skipped: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  runApp(WellnessApp(localStorageService: localStorageService));
}
