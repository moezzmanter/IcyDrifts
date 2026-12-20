import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../widgets/status_banners.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final email = auth.account?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Vérification de l\'email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 64,
                    color: AppTheme.iceBlue,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Vérifiez votre boîte mail',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Un lien de confirmation a été envoyé à :\n$email\n\nPensez à vérifier vos courriers indésirables (spam).',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      height: 1.4,
                    ),
                  ),
                  if (auth.isOffline) ...[
                    const SizedBox(height: 20),
                    const OfflineBanner(),
                  ],
                  if (auth.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    MessageBanner(
                      message: auth.errorMessage!,
                      onDismiss: auth.clearMessages,
                    ),
                  ],
                  if (auth.infoMessage != null) ...[
                    const SizedBox(height: 16),
                    MessageBanner(
                      message: auth.infoMessage!,
                      isError: false,
                      onDismiss: auth.clearMessages,
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: auth.isLoading ? null : auth.checkEmailVerified,
                    icon: const Icon(Icons.refresh_rounded),
                    label: auth.isLoading
                        ? const Text('Vérification...')
                        : const Text('J\'ai vérifié mon email'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: auth.isLoading
                        ? null
                        : auth.resendEmailVerification,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Renvoyer l\'email'),
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: auth.isLoading ? null : auth.signOut,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Se déconnecter'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
