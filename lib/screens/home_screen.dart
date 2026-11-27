import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services/db.dart';
import '../services/fingerprint_service.dart';
import '../services/seed_data.dart';
import 'patient_detail_screen.dart';
import 'patient_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  List<Patient> _all = [];

  Future<void> _scanFingerprint() async {
    if (!scanner.available) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Fingerprint scanner not connected'),
          content: const Text(
              'Patient fingerprint scanning needs an external fingerprint scanner '
              'connected to the phone. For now, search by name, Patient ID, '
              'guardian, area or phone number.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), child: const Text('OK'))
          ],
        ),
      );
      return;
    }
    final match = await scanner.identify(_all);
    if (!mounted) return;
    if (match == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No matching patient found. Register as a new patient.')));
    } else {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: match.id)));
    }
  }

  // TESTING ONLY - remove this and the menu below before real use.
  Future<void> _seed(bool add) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(
        content: Text(add ? 'Adding 50 dummy patients...' : 'Deleting dummy patients...')));
    try {
      final n = add
          ? await SeedData.addDummyPatients(count: 50)
          : await SeedData.deleteDummyPatients();
      messenger.showSnackBar(SnackBar(
          content: Text(add ? 'Added $n dummy patients' : 'Deleted $n dummy patients')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Records'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Testing tools',
            onSelected: (v) => _seed(v == 'add'),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'add', child: Text('Add 50 dummy patients')),
              PopupMenuItem(value: 'del', child: Text('Delete dummy patients')),
            ],
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('New Patient'),
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const PatientFormScreen())),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search name, ID, guardian, area, phone',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Scan patient fingerprint',
                  icon: const Icon(Icons.fingerprint),
                  onPressed: _scanFingerprint,
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Patient>>(
              stream: Db.patients(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                _all = snap.data!;
                final list = _all.where((p) {
                  if (_query.isEmpty) return true;
                  final text =
                      '${p.name} ${p.code} ${p.guardian} ${p.area} ${p.phone}'
                          .toLowerCase();
                  return text.contains(_query);
                }).toList();
                if (list.isEmpty) {
                  return const Center(child: Text('No patients found'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return ListTile(
                      leading: CircleAvatar(
                          child: Text(p.name.isEmpty ? '?' : p.name[0].toUpperCase())),
                      title: Text(p.name),
                      subtitle: Text([
                        'ID: ${p.code}',
                        if (p.age != null) '${p.age} yrs',
                        if (p.guardian.isNotEmpty) 'Guardian: ${p.guardian}',
                      ].join('  •  ')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PatientDetailScreen(patientId: p.id))),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}