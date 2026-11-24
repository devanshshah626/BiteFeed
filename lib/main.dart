import 'package:flutter/material.dart';
import 'package:bite_feed/navigation/main_navigation.dart';
import "package:bite_feed/views/auth/login_view.dart";
import 'package:bite_feed/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async{
  // prevent async initialization crashes
  WidgetsFlutterBinding.ensureInitialized();
  // notification service setup
  await NotificationService.initialize();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BiteFeed',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      // home: const MyHomePage(title: 'Flutter Demo Home Page'),
      routerConfig: appRouter,
    );
  }
}