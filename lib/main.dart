import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bitefeed_theme.dart';
import 'navigation/main_navigation.dart';
import 'repositories/auth_repository.dart';
import 'services/post_service.dart';
import 'views/auth/login_view.dart';

const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
const appId = String.fromEnvironment('FIREBASE_APP_ID');
const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
const useNativeFirebase = bool.fromEnvironment('USE_NATIVE_FIREBASE');
const emulator = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (projectId.isNotEmpty) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: senderId,
        projectId: projectId,
        authDomain: '$projectId.firebaseapp.com',
      ),
    );
  } else if (useNativeFirebase) {
    await Firebase.initializeApp();
  }
  final cloudEnabled = projectId.isNotEmpty || useNativeFirebase;
  if (cloudEnabled && emulator.isNotEmpty) await connectEmulators();
  runApp(MyApp(auth: cloudEnabled ? FirebaseAuth.instance : null));
}

Future<void> connectEmulators() async {
  await FirebaseAuth.instance.useAuthEmulator(emulator, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(emulator, 8080);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.auth});

  final FirebaseAuth? auth;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthRepository? _authRepository = widget.auth == null
      ? null
      : AuthRepository(firebaseAuth: widget.auth);
  PostService? _session;
  StreamSubscription<User?>? _authChanges;
  bool _loading = false;
  ThemeMode _themeMode = ThemeMode.system;

  Future<void> _loadTheme() async {
    final theme = (await SharedPreferences.getInstance()).getBool('dark-theme');
    if (mounted && theme != null) {
      setState(() => _themeMode = theme ? ThemeMode.dark : ThemeMode.light);
    }
  }

  Future<void> _setDark(bool dark) async {
    setState(() => _themeMode = dark ? ThemeMode.dark : ThemeMode.light);
    await (await SharedPreferences.getInstance()).setBool('dark-theme', dark);
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadTheme());
    _loading = _authRepository != null;
    _authChanges = _authRepository?.authStateChanges.listen((user) {
      if (!mounted) return;
      _setSession(
        user == null
            ? null
            : PostService(
                userId: user.uid,
                userName: user.displayName ?? 'BiteFeed member',
                cloud: true,
              ),
      );
    });
  }

  void _setSession(PostService? next) {
    _session?.dispose();
    setState(() {
      _loading = false;
      _session = next;
    });
    unawaited(next?.initialize());
  }

  @override
  void dispose() {
    unawaited(_authChanges?.cancel());
    _session?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    final theme = biteFeedTheme(Brightness.light);
    final darkTheme = biteFeedTheme(Brightness.dark);
    if (session != null) {
      return SignedInApp(
        key: ObjectKey(session),
        store: session,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: _themeMode,
        onThemeChanged: _setDark,
        onSignOut: () async {
          if (session.cloud) {
            await _authRepository!.signOut();
          } else {
            _setSession(null);
          }
        },
      );
    }
    return MaterialApp(
      title: 'BiteFeed',
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : LoginView(
              authRepository: _authRepository,
              onDemo: () => _setSession(
                PostService(
                  userId: 'local-demo',
                  userName: 'Demo Diner',
                  cloud: false,
                ),
              ),
            ),
    );
  }
}
