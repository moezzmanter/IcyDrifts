import 'package:cloud_firestore/cloud_firestore.dart';

class DriftEvent {
  const DriftEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    required this.eventDate,
    required this.basePriceTnd,
    required this.capacity,
    this.imageUrl,
  });

  final String id;
  final String title;
  final String description;
  final String location;
  final String category;
  final DateTime eventDate;
  final double basePriceTnd;
  final int capacity;
  final String? imageUrl;

  factory DriftEvent.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawDate = data['eventDate'];
    final parsedDate = switch (rawDate) {
      Timestamp ts => ts.toDate(),
      String s => DateTime.tryParse(s) ?? DateTime.now(),
      _ => DateTime.now(),
    };

    return DriftEvent(
      id: doc.id,
      title: (data['title'] as String?) ?? 'Événement Drift',
      description: (data['description'] as String?) ?? '',
      location: (data['location'] as String?) ?? 'Lieu à confirmer',
      category: (data['category'] as String?) ?? 'Track Day',
      eventDate: parsedDate,
      basePriceTnd: (data['basePriceTnd'] as num?)?.toDouble() ?? 0.0,
      capacity: (data['capacity'] as num?)?.toInt() ?? 0,
      imageUrl: data['imageUrl'] as String?,
    );
  }
}
