import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/app_provider.dart';
import 'utils/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const FlavourFlowApp());
}

class FlavourFlowApp extends StatelessWidget {
  const FlavourFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'FlavourFlow',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    // Show splash while checking stored JWT
    if (provider.isInitializing) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.restaurant_menu, color: AppColors.primary, size: 64),
            SizedBox(height: 16),
            CircularProgressIndicator(color: AppColors.primary),
          ]),
        ),
      );
    }

    return provider.isLoggedIn ? const MainShell() : const LoginScreen();
  }
}