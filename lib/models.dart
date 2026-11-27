import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String id;
  final String code; // short ID shown to doctors
  final String name;
  final String guardian;
  final int? age;
  final String gender;
  final String area;
  final String phone;
  final String allergies;
  final String notes;
  final String fingerprintId; // filled when a scanner is connected

  const Patient({
    required this.id,
    required this.code,
    required this.name,
    required this.guardian,
    required this.age,
    required this.gender,
    required this.area,
    required this.phone,
    required this.allergies,
    required this.notes,
    required this.fingerprintId,
  });

  factory Patient.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Patient(
      id: d.id,
      code: m['code'] ?? '',
      name: m['name'] ?? '',
      guardian: m['guardian'] ?? '',
      age: (m['age'] as num?)?.toInt(),
      gender: m['gender'] ?? '',
      area: m['area'] ?? '',
      phone: m['phone'] ?? '',
      allergies: m['allergies'] ?? '',
      notes: m['notes'] ?? '',
      fingerprintId: m['fingerprintId'] ?? '',
    );
  }
}

class Visit {
  final String id;
  final DateTime date;
  final String diagnosis;
  final String medications;
  final String notes;
  final String doctor;
  final List<Map<String, String>> reports; // [{name, url}]

  const Visit({
    required this.id,
    required this.date,
    required this.diagnosis,
    required this.medications,
    required this.notes,
    required this.doctor,
    required this.reports,
  });

  factory Visit.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final reps = (m['reports'] as List? ?? [])
        .map((e) => {
              'name': (e['name'] ?? '').toString(),
              'url': (e['url'] ?? '').toString(),
            })
        .toList();
    return Visit(
      id: d.id,
      date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      diagnosis: m['diagnosis'] ?? '',
      medications: m['medications'] ?? '',
      notes: m['notes'] ?? '',
      doctor: m['doctor'] ?? '',
      reports: reps,
    );
  }
}