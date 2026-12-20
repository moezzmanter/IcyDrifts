class AuthAccount {
  const AuthAccount({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.emailVerified,
    required this.isPasswordProvider,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final bool emailVerified;
  final bool isPasswordProvider;
}

abstract class AuthRepository {
  Stream<AuthAccount?> get authStateChanges;
  AuthAccount? get currentAccount;

  Future<AuthAccount> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  });

  Future<AuthAccount> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthAccount?> signInWithGoogle();
  Future<void> sendEmailVerification();
  Future<AuthAccount?> reloadCurrentAccount();
  Future<void> sendPasswordResetEmail(String email);

  Future<AuthAccount> updateProfile({
    required String displayName,
    String? photoUrl,
  });

  Future<void> signOut();
}
