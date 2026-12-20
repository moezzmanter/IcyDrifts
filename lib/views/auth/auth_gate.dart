import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (auth.isInitializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (auth.account == null) {
      return const Scaffold(
        body: Center(child: Text('Écran de connexion à venir')),
      );
    }

    if (auth.needsEmailVerification) {
      return const Scaffold(
        body: Center(child: Text('Vérification email à venir')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('IcyDrifts')),
      body: Center(
        child: FilledButton(
          onPressed: auth.signOut,
          child: const Text('Déconnexion'),
        ),
      ),
    );
  }
}
