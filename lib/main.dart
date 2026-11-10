import 'package:bite_feed/views/feed/widgets/Post.dart';
import 'package:flutter/material.dart';
import 'package:bite_feed/navigation/main_navigation.dart';
import "package:bite_feed/views/auth/login_view.dart";

void main() {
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
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      // home: const MyHomePage(title: 'Flutter Demo Home Page'),
      routerConfig: appRouter,
    );
  }
}
