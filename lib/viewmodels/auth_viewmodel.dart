import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/connectivity_service.dart';
import '../core/utils/auth_error_mapper.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required this._authRepository,
    required ConnectivityService connectivityService,
  }) : _connectivity = connectivityService {
    _authSubscription = _authRepository.authStateChanges.listen((account) {
      _account = account;
      _isInitializing = false;
      _safeNotify();
    });
    _initConnectivity();
  }

  final AuthRepository _authRepository;
  final ConnectivityService _connectivity;

  StreamSubscription<AuthAccount?>? _authSubscription;
  StreamSubscription<bool>? _connectivitySubscription;
  bool _disposed = false;

  AuthAccount? _account;
  bool _isInitializing = true;
  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;
  String? _infoMessage;

  AuthAccount? get account => _account;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;

  bool get needsEmailVerification =>
      _account != null &&
      _account!.isPasswordProvider &&
      !_account!.emailVerified;

  bool get canAccessApp => _account != null && !needsEmailVerification;

  Future<void> _initConnectivity() async {
    _isOffline = !(await _connectivity.hasConnection());
    _safeNotify();
    _connectivitySubscription = _connectivity.onStatusChange.listen((online) {
      final offlineNow = !online;
      if (_isOffline != offlineNow) {
        _isOffline = offlineNow;
        _safeNotify();
      }
    });
  }

  void clearMessages() {
    if (_errorMessage == null && _infoMessage == null) return;
    _errorMessage = null;
    _infoMessage = null;
    _safeNotify();
  }

  void syncAccount(AuthAccount updated) {
    _account = updated;
    _safeNotify();
  }

  Future<bool> _ensureOnline() async {
    final online = await _connectivity.hasConnection();
    _isOffline = !online;
    if (!online) {
      _errorMessage = 'Aucune connexion Internet. Vérifiez votre réseau.';
      _safeNotify();
      return false;
    }
    return true;
  }

  Future<bool> signUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    clearMessages();
    if (!await _ensureOnline()) return false;

    _isLoading = true;
    _safeNotify();
    try {
      _account = await _authRepository.signUpWithEmail(
        displayName: displayName,
        email: email,
        password: password,
      );
      _infoMessage = 'Un email de vérification a été envoyé à ${email.trim()}.';
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    clearMessages();
    if (!await _ensureOnline()) return false;

    _isLoading = true;
    _safeNotify();
    try {
      _account = await _authRepository.signInWithEmail(
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> signInWithGoogle() async {
    clearMessages();
    if (!await _ensureOnline()) return false;

    _isLoading = true;
    _safeNotify();
    try {
      final result = await _authRepository.signInWithGoogle();
      if (result == null) return false; // User canceled picker
      _account = result;
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> resendEmailVerification() async {
    clearMessages();
    if (!await _ensureOnline()) return false;

    _isLoading = true;
    _safeNotify();
    try {
      await _authRepository.sendEmailVerification();
      _infoMessage = 'Email de vérification renvoyé.';
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> checkEmailVerified() async {
    clearMessages();
    if (!await _ensureOnline()) return false;

    _isLoading = true;
    _safeNotify();
    try {
      final refreshed = await _authRepository.reloadCurrentAccount();
      _account = refreshed;
      if (refreshed != null && refreshed.emailVerified) {
        return true;
      }
      _errorMessage =
          'Votre email n\'est pas encore vérifié. Cliquez sur le lien reçu.';
      return false;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    clearMessages();
    if (!await _ensureOnline()) return false;

    _isLoading = true;
    _safeNotify();
    try {
      await _authRepository.sendPasswordResetEmail(email);
      _infoMessage = 'Si un compte existe pour cet email, un lien de réinitialisation a été envoyé.';
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<void> signOut() async {
    clearMessages();
    _isLoading = true;
    _safeNotify();
    try {
      await _authRepository.signOut();
      _account = null;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
