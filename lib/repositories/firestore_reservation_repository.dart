import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reservation.dart';
import 'reservation_repository.dart';

class FirestoreReservationRepository implements ReservationRepository {
  FirestoreReservationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return _firestore.collection('users').doc(uid).collection('reservations');
  }

  @override
  Stream<List<Reservation>> watchUserReservations(String uid) {
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(Reservation.fromFirestore).toList(),
        );
  }

  @override
  Future<void> createReservation(String uid, Reservation reservation) {
    return _collection(uid).add(reservation.toFirestore(isCreate: true));
  }

  @override
  Future<void> updateReservation(String uid, Reservation reservation) {
    return _collection(uid)
        .doc(reservation.id)
        .update(reservation.toFirestore(isCreate: false));
  }

  @override
  Future<void> deleteReservation(String uid, String reservationId) {
    return _collection(uid).doc(reservationId).delete();
  }
}
