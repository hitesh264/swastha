import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/db.dart';

class AddVisitScreen extends StatefulWidget {
  final String patientId;
  const AddVisitScreen({super.key, required this.patientId});

  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final _diagnosis = TextEditingController();
  final _medications = TextEditingController();
  final _notes = TextEditingController();
  final List<PlatformFile> _files = [];
  bool _saving = false;

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true, // we need the bytes to upload
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null) {
      setState(() => _files.addAll(result.files));
    }
  }

  Future<void> _save() async {
    if (_diagnosis.text.trim().isEmpty && _medications.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please enter a diagnosis or medications')));
      return;
    }
    setState(() => _saving = true);
    try {
      await Db.addVisit(
        widget.patientId,
        diagnosis: _diagnosis.text.trim(),
        medications: _medications.text.trim(),
        notes: _notes.text.trim(),
        files: _files,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }

  Widget _field(TextEditingController c, String label, int lines) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        maxLines: lines,
        decoration:
            InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Visit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field(_diagnosis, 'Diagnosis', 3),
          _field(_medications, 'Medications / prescription', 3),
          _field(_notes, 'Notes / follow-up', 3),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickFiles,
            icon: const Icon(Icons.attach_file),
            label: const Text('Attach reports (PDF / photo)'),
          ),
          ..._files.asMap().entries.map((e) => ListTile(
                dense: true,
                leading: const Icon(Icons.insert_drive_file),
                title: Text(e.value.name),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _saving
                      ? null
                      : () => setState(() => _files.removeAt(e.key)),
                ),
              )),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Save Visit'),
          ),
          if (_saving)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Saving / uploading… please wait',
                  textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}
