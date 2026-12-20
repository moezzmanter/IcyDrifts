import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/app_constants.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  bool _googleInitialized = false;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    const serverClientId = AppConstants.googleServerClientId;
    if (serverClientId.isEmpty ||
        serverClientId.startsWith('YOUR_WEB_CLIENT_ID')) {
      throw StateError(
        'Configurez AppConstants.googleServerClientId (ID client OAuth Web).',
      );
    }
    await GoogleSignIn.instance.initialize(serverClientId: serverClientId);
    _googleInitialized = true;
  }

  AuthAccount _mapUser(
    User user, {
    String? overrideName,
    String? overridePhoto,
  }) {
    final usesPassword = user.providerData.any(
      (p) => p.providerId == 'password',
    );
    return AuthAccount(
      uid: user.uid,
      email: user.email ?? '',
      displayName: overrideName ?? user.displayName ?? '',
      photoUrl: overridePhoto ?? user.photoURL,
      emailVerified: user.emailVerified,
      isPasswordProvider: usesPassword,
    );
  }

  @override
  Stream<AuthAccount?> get authStateChanges =>
      _auth.userChanges().map((u) => u == null ? null : _mapUser(u));

  @override
  AuthAccount? get currentAccount {
    final user = _auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Future<AuthAccount> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final cleanName = displayName.trim();
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(cleanName);
    await _firestore.collection('users').doc(user.uid).set({
      'displayName': cleanName,
      'email': email.trim(),
      'photoUrl': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await user.sendEmailVerification();
    return _mapUser(user, overrideName: cleanName);
  }

  @override
  Future<AuthAccount> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _mapUser(cred.user!);
  }

  @override
  Future<AuthAccount?> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw UnsupportedError(
        'Google Sign-In n\'est pas pris en charge sur cette plateforme.',
      );
    }

    final GoogleSignInAccount googleUser;
    try {
      googleUser = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw Exception(
        e.description ?? 'Échec de la connexion Google (${e.code.name}).',
      );
    }

    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Jeton d\'identification Google manquant.');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user!;

    final docRef = _firestore.collection('users').doc(user.uid);
    final existing = await docRef.get();
    if (!existing.exists) {
      await docRef.set({
        'displayName': user.displayName ?? '',
        'email': user.email ?? '',
        'photoUrl': user.photoURL,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return _mapUser(user);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  @override
  Future<AuthAccount?> reloadCurrentAccount() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    await user.reload();
    final refreshed = _auth.currentUser;
    return refreshed == null ? null : _mapUser(refreshed);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  @override
  Future<AuthAccount> updateProfile({
    required String displayName,
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Utilisateur non connecté.');

    final cleanName = displayName.trim();
    await user.updateDisplayName(cleanName);
    if (photoUrl != null) {
      await user.updatePhotoURL(photoUrl);
    }
    await _firestore.collection('users').doc(user.uid).set({
      'displayName': cleanName,
      'photoUrl': ?photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return _mapUser(user, overrideName: cleanName, overridePhoto: photoUrl);
  }

  @override
  Future<void> signOut() async {
    final user = _auth.currentUser;
    final usedGoogle =
        user?.providerData.any((p) => p.providerId == 'google.com') ?? false;
    if (usedGoogle || _googleInitialized) {
      try {
        await _ensureGoogleInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Proceed with Firebase sign-out even if Google sign-out fails.
      }
    }
    await _auth.signOut();
  }
}
