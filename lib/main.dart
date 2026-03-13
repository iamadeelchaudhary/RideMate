import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init bypassed for UI development: $e');
  }

  runApp(
    const ProviderScope(
      child: RideMateApp(),
    ),
  );
}

class RideMateApp extends ConsumerWidget {
  const RideMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the router provider to handle navigation
    final goRouter = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'RideMate',
      debugShowCheckedModeBanner: false,
      theme: RideMateTheme.theme,
      routerConfig: goRouter,
    );
  }
}