import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/drift_event.dart';
import 'event_repository.dart';

class FirestoreEventRepository implements EventRepository {
  FirestoreEventRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Stream<List<DriftEvent>> watchUpcomingEvents() {
    return _firestore
        .collection('events')
        .orderBy('eventDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(DriftEvent.fromFirestore).toList(),
        );
  }
}
