import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/connectivity_service.dart';
import '../core/utils/auth_error_mapper.dart';
import '../models/drift_event.dart';
import '../models/reservation.dart';
import '../repositories/reservation_repository.dart';

class ReservationViewModel extends ChangeNotifier {
  ReservationViewModel({
    required this._reservationRepository,
    required ConnectivityService connectivityService,
  }) : _connectivity = connectivityService;

  final ReservationRepository _reservationRepository;
  final ConnectivityService _connectivity;

  StreamSubscription<List<Reservation>>? _subscription;
  bool _disposed = false;
  String? _boundUid;

  List<Reservation> _reservations = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<Reservation> get reservations => _reservations;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  void bindUser(String? uid) {
    if (_boundUid == uid) return;
    _boundUid = uid;
    _subscription?.cancel();
    _subscription = null;

    if (uid == null) {
      _reservations = const [];
      _isLoading = false;
      _errorMessage = null;
      _notifyLater();
      return;
    }

    _listen(uid);
  }

  void _listen(String uid) {
    _isLoading = true;
    _errorMessage = null;
    _notifyLater();

    _subscription = _reservationRepository
        .watchUserReservations(uid)
        .listen(
          (items) {
            _reservations = items;
            _isLoading = false;
            _errorMessage = null;
            _safeNotify();
          },
          onError: (Object error) {
            _isLoading = false;
            _errorMessage = AppErrorMapper.message(error);
            _safeNotify();
          },
        );
  }

  void retry() {
    final uid = _boundUid;
    if (uid == null) return;
    _subscription?.cancel();
    _listen(uid);
  }

  Future<bool> _ensureOnline() async {
    if (!await _connectivity.hasConnection()) {
      _errorMessage =
          'Action impossible hors ligne. Vérifiez votre connexion Internet.';
      _safeNotify();
      return false;
    }
    return true;
  }

  Future<bool> createReservation({
    required DriftEvent event,
    required PassTier tier,
    required int placesCount,
    String carModel = '',
    String notes = '',
  }) async {
    final uid = _boundUid;
    if (uid == null) {
      _errorMessage = 'Veuillez vous connecter pour réserver.';
      _safeNotify();
      return false;
    }
    clearError();
    if (!await _ensureOnline()) return false;

    _isSubmitting = true;
    _safeNotify();
    try {
      final now = DateTime.now();
      final reservation = Reservation(
        id: '',
        eventId: event.id,
        eventTitle: event.title,
        eventLocation: event.location,
        eventDate: event.eventDate,
        tier: tier,
        basePriceTnd: event.basePriceTnd,
        placesCount: placesCount,
        carModel: tier == PassTier.driver ? carModel.trim() : '',
        notes: notes.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await _reservationRepository.createReservation(uid, reservation);
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> updateReservation({
    required Reservation existing,
    required PassTier tier,
    required int placesCount,
    String carModel = '',
    String notes = '',
  }) async {
    final uid = _boundUid;
    if (uid == null) {
      _errorMessage = 'Utilisateur non connecté.';
      _safeNotify();
      return false;
    }
    clearError();
    if (!await _ensureOnline()) return false;

    _isSubmitting = true;
    _safeNotify();
    try {
      final updated = existing.copyWith(
        tier: tier,
        placesCount: placesCount,
        carModel: tier == PassTier.driver ? carModel.trim() : '',
        notes: notes.trim(),
        updatedAt: DateTime.now(),
      );
      await _reservationRepository.updateReservation(uid, updated);
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  Future<bool> deleteReservation(String reservationId) async {
    final uid = _boundUid;
    if (uid == null) return false;
    clearError();
    if (!await _ensureOnline()) return false;

    _isSubmitting = true;
    _safeNotify();
    try {
      await _reservationRepository.deleteReservation(uid, reservationId);
      return true;
    } catch (e) {
      _errorMessage = AppErrorMapper.message(e);
      return false;
    } finally {
      _isSubmitting = false;
      _safeNotify();
    }
  }

  void _notifyLater() {
    Future.microtask(_safeNotify);
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
