import '../models.dart';

/// PLUG-IN POINT FOR AN EXTERNAL FINGERPRINT SCANNER.
///
/// A phone's built-in sensor cannot read other people's fingerprints.
/// To identify patients you need an external USB/OTG scanner and its vendor SDK
/// (e.g. Mantra MFS100, Startek FM220, Morpho). Implement this class using that
/// SDK, then change `scanner` at the bottom to use your implementation.
/// Until then the app works with search by name / ID / phone.
abstract class FingerprintScanner {
  /// true once a real scanner is connected
  bool get available;

  /// Capture a finger and return a template string to store on the patient.
  Future<String?> enroll();

  /// Capture a finger and return the matching patient (or null if none).
  /// Use the vendor SDK's match function to compare against
  /// each candidate's `fingerprintId` template.
  Future<Patient?> identify(List<Patient> candidates);
}

class NoScanner implements FingerprintScanner {
  @override
  bool get available => false;

  @override
  Future<String?> enroll() async => null;

  @override
  Future<Patient?> identify(List<Patient> candidates) async => null;
}

/// Swap NoScanner() for your own implementation when you have a scanner.
final FingerprintScanner scanner = NoScanner();
