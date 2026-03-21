import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/admin/admin_home_screen.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/medecin/medecin_home_screen.dart';
import 'features/patient/patient_home_screen.dart';

class DokiraApp extends StatelessWidget {
  const DokiraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dokira Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E7C86)),
        useMaterial3: true,
      ),
      home: Consumer<AuthController>(
        builder: (context, auth, _) {
          if (auth.isRestoringSession) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!auth.isAuthenticated || auth.role == null) {
            return const LoginScreen();
          }

          switch (auth.role!) {
            case UserRole.patient:
              return const PatientHomeScreen();
            case UserRole.medecin:
              return const MedecinHomeScreen();
            case UserRole.admin:
              return const AdminHomeScreen();
          }
        },
      ),
    );
  }
}

