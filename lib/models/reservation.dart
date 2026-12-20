import 'package:cloud_firestore/cloud_firestore.dart';

enum PassTier {
  spectator('Spectateur', 1.0),
  vip('Pass VIP', 1.5),
  driver('Pilote Drift', 2.5);

  const PassTier(this.label, this.priceMultiplier);

  final String label;
  final double priceMultiplier;

  static PassTier fromString(String? value) {
    return PassTier.values.firstWhere(
      (t) => t.name == value,
      orElse: () => PassTier.spectator,
    );
  }
}

class Reservation {
  const Reservation({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventLocation,
    required this.eventDate,
    required this.tier,
    required this.basePriceTnd,
    required this.placesCount,
    this.carModel = '',
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String eventLocation;
  final DateTime eventDate;
  final PassTier tier;
  final double basePriceTnd;
  final int placesCount;
  final String carModel;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get unitPriceTnd => basePriceTnd * tier.priceMultiplier;
  double get totalPriceTnd => unitPriceTnd * placesCount;

  Reservation copyWith({
    String? id,
    PassTier? tier,
    int? placesCount,
    String? carModel,
    String? notes,
    DateTime? updatedAt,
  }) {
    return Reservation(
      id: id ?? this.id,
      eventId: eventId,
      eventTitle: eventTitle,
      eventLocation: eventLocation,
      eventDate: eventDate,
      tier: tier ?? this.tier,
      basePriceTnd: basePriceTnd,
      placesCount: placesCount ?? this.placesCount,
      carModel: carModel ?? this.carModel,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Reservation.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
      return DateTime.now();
    }

    return Reservation(
      id: doc.id,
      eventId: (data['eventId'] as String?) ?? '',
      eventTitle: (data['eventTitle'] as String?) ?? 'Événement',
      eventLocation: (data['eventLocation'] as String?) ?? '',
      eventDate: parseDate(data['eventDate']),
      tier: PassTier.fromString(data['tier'] as String?),
      basePriceTnd: (data['basePriceTnd'] as num?)?.toDouble() ?? 0.0,
      placesCount: (data['placesCount'] as num?)?.toInt() ?? 1,
      carModel: (data['carModel'] as String?) ?? '',
      notes: (data['notes'] as String?) ?? '',
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({bool isCreate = false}) {
    return {
      'eventId': eventId,
      'eventTitle': eventTitle,
      'eventLocation': eventLocation,
      'eventDate': Timestamp.fromDate(eventDate),
      'tier': tier.name,
      'basePriceTnd': basePriceTnd,
      'placesCount': placesCount,
      'unitPriceTnd': unitPriceTnd,
      'totalPriceTnd': totalPriceTnd,
      'carModel': carModel,
      'notes': notes,
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
