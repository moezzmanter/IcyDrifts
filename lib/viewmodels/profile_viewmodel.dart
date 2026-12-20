import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/services/connectivity_service.dart';
import '../core/utils/auth_error_mapper.dart';
import '../repositories/auth_repository.dart';
import '../repositories/image_storage_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._authRepository,
    required ImageStorageRepository imageStorageRepository,
    required ConnectivityService connectivityService,
  }) : _imageStorage = imageStorageRepository,
       _connectivity = connectivityService;

  final AuthRepository _authRepository;
  final ImageStorageRepository _imageStorage;
  final ConnectivityService _connectivity;

  bool _disposed = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void clearMessages() {
    if (_errorMessage == null && _successMessage == null) return;
    _errorMessage = null;
    _successMessage = null;
    _safeNotify();
  }

  Future<AuthAccount?> saveProfile({
    required String displayName,
    File? newAvatarFile,
  }) async {
    clearMessages();
    if (!await _connectivity.hasConnection()) {
      _errorMessage =
          'Aucune connexion Internet. Impossible de mettre à jour le profil.';
      _safeNotify();
      return null;
    }

    _isSaving = true;
    _safeNotify();
    try {
      String? uploadedUrl;
      if (newAvatarFile != null) {
        uploadedUrl = await _imageStorage.uploadProfileImage(newAvatarFile);
      }
      final updated = await _authRepository.updateProfile(
        displayName: displayName,
        photoUrl: uploadedUrl,
      );
      _successMessage = 'Profil mis à jour avec succès.';
      return updated;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return null;
    } finally {
      _isSaving = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
