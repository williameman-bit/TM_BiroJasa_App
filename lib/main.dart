import 'package:flutter/material.dart';
// Perhatikan alamat import ini, harus mengarah ke dalam folder screens
import 'screens/login_page.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const BiroJasaApp());
}

class BiroJasaApp extends StatelessWidget {
  const BiroJasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biro Jasa Pro System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: AppColors.primaryDark,
        scaffoldBackgroundColor: AppColors.backgroundGray,
        // Gunakan w900 sebagai pengganti .black jika error
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryDark),
      ),
      home: LoginPage(),
    );
  }
}
