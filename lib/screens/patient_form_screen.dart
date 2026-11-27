import 'package:flutter/material.dart';

import '../models.dart';
import '../services/db.dart';
import '../services/fingerprint_service.dart';
import 'patient_detail_screen.dart';

/// Used for both registering a new patient and editing an existing one.
class PatientFormScreen extends StatefulWidget {
  final Patient? patient;
  const PatientFormScreen({super.key, this.patient});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _guardian;
  late final TextEditingController _age;
  late final TextEditingController _area;
  late final TextEditingController _phone;
  late final TextEditingController _allergies;
  late final TextEditingController _notes;
  String _gender = '';
  String _fingerprintId = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _name = TextEditingController(text: p?.name ?? '');
    _guardian = TextEditingController(text: p?.guardian ?? '');
    _age = TextEditingController(text: p?.age?.toString() ?? '');
    _area = TextEditingController(text: p?.area ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _allergies = TextEditingController(text: p?.allergies ?? '');
    _notes = TextEditingController(text: p?.notes ?? '');
    _gender = p?.gender ?? '';
    _fingerprintId = p?.fingerprintId ?? '';
  }

  Future<void> _enrollFingerprint() async {
    final t = await scanner.enroll();
    if (t != null && mounted) {
      setState(() => _fingerprintId = t);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final data = <String, dynamic>{
        'name': _name.text.trim(),
        'guardian': _guardian.text.trim(),
        'age': int.tryParse(_age.text.trim()),
        'gender': _gender,
        'area': _area.text.trim(),
        'phone': _phone.text.trim(),
        'allergies': _allergies.text.trim(),
        'notes': _notes.text.trim(),
        'fingerprintId': _fingerprintId,
      };
      final id = await Db.savePatient(data, id: widget.patient?.id);
      if (!mounted) return;
      if (widget.patient == null) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: id)));
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }

  Widget _field(TextEditingController c, String label,
      {bool required = false,
      TextInputType? type,
      int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        maxLines: maxLines,
        decoration:
            InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.patient == null ? 'New Patient' : 'Edit Patient')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, 'Child name *', required: true),
            _field(_guardian, 'Parent / guardian name'),
            _field(_age, 'Age (years)', type: TextInputType.number),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String>(
                value: _gender.isEmpty ? null : _gender,
                decoration: const InputDecoration(
                    labelText: 'Gender', border: OutlineInputBorder()),
                items: const ['Male', 'Female', 'Other']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v ?? ''),
              ),
            ),
            _field(_area, 'Area / slum / location'),
            _field(_phone, 'Contact phone', type: TextInputType.phone),
            _field(_allergies, 'Known allergies', maxLines: 2),
            _field(_notes, 'Other notes', maxLines: 3),
            Card(
              child: ListTile(
                leading: const Icon(Icons.fingerprint),
                title: Text(_fingerprintId.isEmpty
                    ? 'Fingerprint not registered'
                    : 'Fingerprint registered'),
                subtitle: scanner.available
                    ? null
                    : const Text('Requires an external fingerprint scanner'),
                trailing: scanner.available
                    ? TextButton(
                        onPressed: _enrollFingerprint, child: const Text('Scan'))
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
