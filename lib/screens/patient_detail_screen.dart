import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../services/db.dart';
import 'add_visit_screen.dart';
import 'patient_form_screen.dart';

class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  const PatientDetailScreen({super.key, required this.patientId});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Widget _line(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 15),
          children: [
            TextSpan(
                text: '$label: ',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Patient>(
      stream: Db.patient(patientId),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final p = snap.data!;
        return Scaffold(
          appBar: AppBar(
            title: Text(p.name),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PatientFormScreen(patient: p))),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Add Visit'),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddVisitScreen(patientId: p.id))),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line('Patient ID', p.code),
                      _line('Age', p.age?.toString() ?? ''),
                      _line('Gender', p.gender),
                      _line('Guardian', p.guardian),
                      _line('Area', p.area),
                      _line('Phone', p.phone),
                      _line('Allergies', p.allergies),
                      _line('Notes', p.notes),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Visit history',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              StreamBuilder<List<Visit>>(
                stream: Db.visits(p.id),
                builder: (context, vs) {
                  if (vs.hasError) return Text('Error: ${vs.error}');
                  if (!vs.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final visits = vs.data!;
                  if (visits.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No visits recorded yet.'),
                    );
                  }
                  return Column(
                    children: visits.map((v) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('dd MMM yyyy, hh:mm a').format(v.date),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal),
                              ),
                              const SizedBox(height: 8),
                              _line('Diagnosis', v.diagnosis),
                              _line('Medications', v.medications),
                              _line('Notes', v.notes),
                              _line('Doctor', v.doctor),
                              if (v.reports.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: v.reports
                                      .map((r) => ActionChip(
                                            avatar: const Icon(
                                                Icons.picture_as_pdf,
                                                size: 18),
                                            label: Text(r['name'] ?? 'Report'),
                                            onPressed: () => _open(r['url']!),
                                          ))
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
