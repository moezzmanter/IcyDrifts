import '../models/reservation.dart';

abstract class ReservationRepository {
  Stream<List<Reservation>> watchUserReservations(String uid);
  Future<void> createReservation(String uid, Reservation reservation);
  Future<void> updateReservation(String uid, Reservation reservation);
  Future<void> deleteReservation(String uid, String reservationId);
}
