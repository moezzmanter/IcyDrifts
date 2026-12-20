import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/auth_error_mapper.dart';
import '../models/drift_event.dart';
import '../repositories/event_repository.dart';

class EventViewModel extends ChangeNotifier {
  EventViewModel({required this._eventRepository});

  final EventRepository _eventRepository;
  StreamSubscription<List<DriftEvent>>? _subscription;
  bool _disposed = false;
  bool _subscribed = false;

  static const List<String> availableCategories = [
    'Tous',
    'Night Drift',
    'Tandem',
    'Track Day',
  ];

  List<DriftEvent> _events = const [];
  String _selectedCategory = 'Tous';
  bool _isLoading = false;
  String? _errorMessage;

  List<DriftEvent> get events => _events;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<DriftEvent> get filteredEvents {
    if (_selectedCategory == 'Tous') return _events;
    return _events
        .where(
          (e) => e.category.toLowerCase() == _selectedCategory.toLowerCase(),
        )
        .toList();
  }

  void bindAuthState(bool isAuthenticated) {
    if (isAuthenticated && _subscribed) return;
    if (!isAuthenticated && !_subscribed) return;

    _subscription?.cancel();
    _subscription = null;
    _subscribed = isAuthenticated;

    if (!isAuthenticated) {
      _events = const [];
      _isLoading = false;
      _errorMessage = null;
      _notifyLater();
      return;
    }

    _listen();
  }

  void _listen() {
    _isLoading = true;
    _errorMessage = null;
    _notifyLater();

    _subscription = _eventRepository.watchUpcomingEvents().listen(
      (items) {
        _events = items;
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
    if (!_subscribed) return;
    _subscription?.cancel();
    _listen();
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _safeNotify();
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
