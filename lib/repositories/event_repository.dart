import '../models/drift_event.dart';

abstract class EventRepository {
  Stream<List<DriftEvent>> watchUpcomingEvents();
}
