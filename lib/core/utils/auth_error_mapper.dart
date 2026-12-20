import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

class AppErrorMapper {
  AppErrorMapper._();

  static String message(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'Adresse email invalide.',
        'user-disabled' => 'Ce compte a été désactivé.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Email ou mot de passe incorrect.',
        'email-already-in-use' => 'Un compte existe déjà avec cet email.',
        'weak-password' => 'Mot de passe trop faible (minimum 6 caractères).',
        'too-many-requests' =>
          'Trop de tentatives. Veuillez réessayer dans quelques instants.',
        'network-request-failed' =>
          'Erreur réseau. Vérifiez votre connexion Internet.',
        'operation-not-allowed' =>
          'Cette méthode de connexion n\'est pas activée.',
        _ => error.message ?? 'Erreur d\'authentification (${error.code}).',
      };
    }

    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' =>
          'Accès refusé par les règles de sécurité Firestore.',
        'unavailable' =>
          'Service temporairement indisponible. Vérifiez votre connexion.',
        'not-found' => 'Document introuvable.',
        _ => error.message ?? 'Erreur Firestore (${error.code}).',
      };
    }

    if (error is SocketException) {
      return 'Aucune connexion Internet. Vérifiez votre réseau.';
    }
    if (error is TimeoutException) {
      return 'Délai d\'attente dépassé. Réessayez.';
    }
    if (error is StateError) {
      return error.message;
    }
    if (error is UnsupportedError) {
      return error.message ?? 'Action non prise en charge.';
    }

    return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
  }
}
