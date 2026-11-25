import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'firebase_options.dart';

import 'services/background_service.dart';
import 'services/profile_services.dart';
import 'services/notification_service.dart';
import 'widgets/bottom_navigation.dart';

// Gestione notifiche ricevute quando l'app è in background.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Notifica WorkTime ricevuta in background!');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inizializzazione Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Registrazione del gestore notifiche in background.
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // Inizializzazione SQLite per Chrome.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Recupera lo sfondo salvato.
  await BackgroundService.instance.initialize();

  // Recupera la foto profilo salvata.
  await ProfileService.instance.initialize();

  // Inizializza le notifiche solo su Android.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await NotificationService.inizializza();
  }

  runApp(const WorkTimeApp());
}

class WorkTimeApp extends StatelessWidget {
  const WorkTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: BackgroundService.instance,
      builder: (context, _) {
        final background = BackgroundService.instance.imageBytes;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'WorkTime',

          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: background == null
                ? const Color(0xFFF5F7F6)
                : Colors.transparent,

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF397A65),
              primary: const Color(0xFF397A65),
            ),

            fontFamily: 'Roboto',
          ),

          builder: (context, child) {
            if (background == null) {
              return child ?? const SizedBox.shrink();
            }

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  background,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),

                Container(
                  color: Colors.white.withValues(alpha: 0.68),
                ),

                child ?? const SizedBox.shrink(),
              ],
            );
          },

          home: const BottomNavigation(),
        );
      },
    );
  }
}