import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../widgets/status_banners.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _nameController;
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    final name = context.read<AuthViewModel>().account?.displayName ?? '';
    _nameController = TextEditingController(text: name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _showImageSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir depuis la galerie'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null || !mounted) {
      return;
    }

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null || !mounted) {
        return;
      }
      setState(() {
        _pickedImage = File(picked.path);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'accéder à la galerie ou à la caméra.'),
        ),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();

    final authVm = context.read<AuthViewModel>();
    final profileVm = context.read<ProfileViewModel>();
    final updated = await profileVm.saveProfile(
      displayName: _nameController.text,
      newAvatarFile: _pickedImage,
    );

    if (!mounted) {
      return;
    }
    if (updated != null) {
      authVm.syncAccount(updated);
      setState(() {
        _pickedImage = null;
        _nameController.text = updated.displayName;
      });
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous devrez vous reconnecter pour voir vos réservations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthViewModel>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final profileVm = context.watch<ProfileViewModel>();
    final account = auth.account;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (auth.isOffline) ...[
                  const OfflineBanner(),
                  const SizedBox(height: 16),
                ],
                Center(
                  child: Stack(
                    children: [
                      _ProfileAvatar(
                        localFile: _pickedImage,
                        photoUrl: account?.photoUrl,
                        displayName: account?.displayName ?? '',
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Material(
                          color: AppTheme.iceBlue,
                          shape: const CircleBorder(),
                          child: IconButton(
                            onPressed: profileVm.isSaving
                                ? null
                                : _showImageSourceSheet,
                            icon: const Icon(
                              Icons.camera_alt_rounded,
                              size: 20,
                              color: AppTheme.deepSlate,
                            ),
                            tooltip: 'Changer la photo',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  account?.email ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.78)),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 15,
                          color: Colors.greenAccent.shade400,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          account?.isPasswordProvider == false
                              ? 'Compte Google'
                              : 'Email vérifié',
                          style: TextStyle(
                            color: Colors.greenAccent.shade200,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (profileVm.errorMessage != null) ...[
                  const SizedBox(height: 18),
                  MessageBanner(
                    message: profileVm.errorMessage!,
                    onDismiss: profileVm.clearMessages,
                  ),
                ],
                if (profileVm.successMessage != null) ...[
                  const SizedBox(height: 18),
                  MessageBanner(
                    message: profileVm.successMessage!,
                    isError: false,
                    onDismiss: profileVm.clearMessages,
                  ),
                ],
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: Validators.displayName,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: profileVm.isSaving ? null : _saveProfile,
                  icon: profileVm.isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    profileVm.isSaving
                        ? 'Enregistrement...'
                        : 'Enregistrer les modifications',
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: profileVm.isSaving ? null : _confirmSignOut,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: Theme.of(context).colorScheme.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Se déconnecter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.localFile,
    required this.photoUrl,
    required this.displayName,
  });

  final File? localFile;
  final String? photoUrl;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    const double size = 108;

    Widget fallback() {
      final initial = displayName.trim().isNotEmpty
          ? displayName.trim()[0].toUpperCase()
          : '?';
      return Container(
        width: size,
        height: size,
        color: AppTheme.cardSlate,
        alignment: Alignment.center,
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.bold,
            color: AppTheme.iceBlue,
          ),
        ),
      );
    }

    Widget content;
    if (localFile != null) {
      content = Image.file(
        localFile!,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else if (photoUrl != null && photoUrl!.isNotEmpty) {
      content = Image.network(
        photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      );
    } else {
      content = fallback();
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.iceBlue.withValues(alpha: 0.6),
          width: 2.5,
        ),
      ),
      child: ClipOval(child: content),
    );
  }
}
