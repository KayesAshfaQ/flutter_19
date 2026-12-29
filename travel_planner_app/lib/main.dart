import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner_app/core/route.dart';
import 'package:travel_planner_app/core/services/ai_service.dart';
import 'package:travel_planner_app/core/services/auth_service.dart';
import 'package:travel_planner_app/core/theme/app_theme.dart';
import 'package:travel_planner_app/feat/auth/provider/auth_provider.dart';
import 'package:travel_planner_app/firebase_options.dart';

import 'core/services/firestore_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
      ? const AndroidDebugProvider()
      : const AndroidPlayIntegrityProvider(),
  providerApple: kDebugMode
      ? const AppleDebugProvider()
      : const AppleDeviceCheckProvider(),
  );

  runApp(const TravelPlannerApp());
}

class TravelPlannerApp extends StatefulWidget {
  const TravelPlannerApp({super.key, this.authService, this.aiService, this.firestoreService});

  final AuthService? authService;
  final AiService? aiService;
  final StoreService? firestoreService;

  @override
  State<TravelPlannerApp> createState() => _TravelPlannerAppState();
}

class _TravelPlannerAppState extends State<TravelPlannerApp> {
  late final AuthProvider _authProvider;
  late final AiService _aiService;
  late final StoreService _firestoreService;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider(
      authService: widget.authService ?? FirebaseAuthService(),
    );
    _aiService = widget.aiService ?? AiService();
    _firestoreService = widget.firestoreService ?? FirebaseFirestoreService();
    _router = createAppRouter(_authProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        Provider<AiService>.value(value: _aiService),
         Provider<StoreService>.value(value: _firestoreService),
      ],
      child: MaterialApp.router(
        title: 'Travel Planner',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}
