import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/supervisor_auth_provider.dart';
import 'providers/supervisor_data_provider.dart';
import 'providers/navigation_provider.dart';
import 'pages/login_page.dart';
import 'pages/home_container.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SupervisorAuthProvider()),
        ChangeNotifierProvider(create: (_) => SupervisorDataProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: const SupervisorApp(),
    ),
  );
}

class SupervisorApp extends StatelessWidget {
  const SupervisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Transglobe Supervisor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<SupervisorAuthProvider>(
        builder: (context, auth, _) {
          if (auth.isAuthenticated) {
            return const HomeContainer();
          }
          return const LoginPage();
        },
      ),
    );
  }
}
