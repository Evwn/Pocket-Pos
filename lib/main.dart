import 'package:flutter/material.dart';
import 'package:pocketbranch/theme.dart';
import 'package:pocketbranch/supabase/supabase_config.dart';
import 'package:pocketbranch/services/auth_service.dart';
import 'package:pocketbranch/services/product_service.dart';
import 'package:pocketbranch/screens/login_screen.dart';
import 'package:pocketbranch/screens/cashier/pos_screen.dart';
import 'package:pocketbranch/screens/manager/manager_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  await AuthService().init();
  await ProductService().initSampleData();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final currentUser = authService.currentUser;

    return MaterialApp(
      title: 'POS System',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: currentUser == null
          ? const LoginScreen()
          : currentUser.role == 'manager'
              ? const ManagerDashboard()
              : const POSScreen(),
    );
  }
}
