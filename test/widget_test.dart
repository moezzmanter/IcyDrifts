import 'package:flutter_test/flutter_test.dart';
import 'package:icydrifts/core/utils/validators.dart';
import 'package:icydrifts/models/reservation.dart';

void main() {
  test('Validators.email validates email format', () {
    expect(Validators.email('pilot@icydrifts.tn'), isNull);
    expect(Validators.email('invalid-email'), isNotNull);
  });

  test('Reservation computes total price from tier multiplier', () {
    final now = DateTime(2026, 12, 20);
    final reservation = Reservation(
      id: 'r1',
      eventId: 'e1',
      eventTitle: 'Night Drift',
      eventLocation: 'Sousse',
      eventDate: now,
      tier: PassTier.vip,
      basePriceTnd: 40,
      placesCount: 2,
      createdAt: now,
      updatedAt: now,
    );

    expect(reservation.unitPriceTnd, 60);
    expect(reservation.totalPriceTnd, 120);
  });
}
