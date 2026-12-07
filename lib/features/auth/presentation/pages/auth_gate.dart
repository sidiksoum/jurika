import 'package:jurika/features/auth/presentation/pages/auth_screen.dart';
import 'package:jurika/features/home/presentation/pages/main_shell.dart';
import 'package:jurika/features/shared/data/sample_data.dart';
import 'package:jurika/core/services/database_helper.dart'; 
import 'package:flutter/material.dart';
import 'package:jurika/core/services/firebase_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isCheckingLocalSession = true;

  @override
  void initState() {
    super.initState();
    _checkOfflineSession();
  }

  void _checkOfflineSession() async {
    final localUser = await DatabaseHelper.instance.getUserSession();
    if (localUser != null) {
      currentUser = localUser;

      currentSessionUserNotifier.value = localUser;
      
      // AJOUTÉ : Active l'écoute en continu dès que la session est détectée au démarrage
      FirebaseService().startLivePremiumObserver();
    }
    setState(() => _isCheckingLocalSession = false);
  }

  void _rebuild() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingLocalSession) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (currentUser == null) {
      return AuthScreen(
        onContinue: () {
          currentUser = AppUser(name: "Invité Jurika", email: "invite@jurika.app", level: "Licence 1", filiere: "Droit général", premium: false, isActive: true);
          _rebuild();
        },
        onLoggedIn: (user) {
          currentUser = user;
          currentSessionUserNotifier.value = user;
          FirebaseService().startLivePremiumObserver();
          _rebuild();
        },
      );
    }

    return MainShell(
      onLogout: () async {
        currentUser = null;
        _rebuild();
      },
    );
  }
}