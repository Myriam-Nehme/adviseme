import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'data/booking_repository.dart';
import 'data/demo_repository.dart';
import 'data/firebase_repository.dart';
import 'firebase_options.dart'; // created by "flutterfire configure"
import 'screens/home_router.dart';
import 'screens/sign_in_screen.dart';
import 'services/reminders.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

const useFirebase = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
  ));

  tzdata.initializeTimeZones();
  await Reminders.init();

  final BookingRepository repo;
  if (useFirebase) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    repo = FirebaseRepository();
  } else {
    repo = DemoRepository();
  }

  final state = AppState(repo)..startTicker();
  await state.loadTheme();
  runApp(AdviseMeApp(state: state));
}

class AdviseMeApp extends StatelessWidget {
  final AppState state;
  const AdviseMeApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) => MaterialApp(
          title: 'AdviseMe',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.themeMode,
          builder: (context, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: 2.0, child: child!),
          home: const StartScreen(),
        ),
      ),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late final Future<bool> _restored = AppScope.read(context).restoreSession();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _restored,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.data != true) return const SignInScreen();
        return homeFor(AppScope.read(context));
      },
    );
  }
}
