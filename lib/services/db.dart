import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models.dart';

class Db {
  static final _patients = FirebaseFirestore.instance.collection('patients');

  /// All patients, sorted by name (fine for a small NGO database).
  static Stream<List<Patient>> patients() {
    return _patients.snapshots().map((s) {
      final list = s.docs.map(Patient.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  static Stream<Patient> patient(String id) =>
      _patients.doc(id).snapshots().map(Patient.fromDoc);

  static Stream<List<Visit>> visits(String patientId) {
    return _patients
        .doc(patientId)
        .collection('visits')
        .orderBy('date', descending: true)
        .snapshots()
        .map((s) => s.docs.map(Visit.fromDoc).toList());
  }

  /// Creates (id == null) or updates a patient. Returns the patient id.
  static Future<String> savePatient(Map<String, dynamic> data, {String? id}) async {
    if (id == null) {
      final doc = _patients.doc();
      data['code'] = doc.id.substring(0, 6).toUpperCase();
      data['createdAt'] = Timestamp.now();
      await doc.set(data);
      return doc.id;
    } else {
      await _patients.doc(id).update(data);
      return id;
    }
  }

  static String _contentType(String? ext) {
    switch ((ext ?? '').toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'png':
        return 'image/png';
      default:
        return 'image/jpeg';
    }
  }

  /// Uploads attached files, then saves the visit.
  static Future<void> addVisit(
    String patientId, {
    required String diagnosis,
    required String medications,
    required String notes,
    required List<PlatformFile> files,
  }) async {
    final reports = <Map<String, String>>[];
    for (final f in files) {
      if (f.bytes == null) continue;
      final ref = FirebaseStorage.instance.ref(
          'patients/$patientId/reports/${DateTime.now().millisecondsSinceEpoch}_${f.name}');
      await ref.putData(
          f.bytes!, SettableMetadata(contentType: _contentType(f.extension)));
      reports.add({'name': f.name, 'url': await ref.getDownloadURL()});
    }
    await _patients.doc(patientId).collection('visits').add({
      'date': Timestamp.now(),
      'diagnosis': diagnosis,
      'medications': medications,
      'notes': notes,
      'doctor': FirebaseAuth.instance.currentUser?.email ?? '',
      'reports': reports,
    });
  }
}
