/// The anonymous client id sent with the answers.
library;

import 'dart:math';

/// Makes the anonymous client id of [QuizClient.submit].
///
/// The id is a version 4 GUID. Generate it once, store it on the device and
/// send the same value on every submit: the server keeps one answer session
/// per quiz and client id, and a registration flow can attach the session to
/// the new account by this id.
abstract final class QuizClientId {
  /// A new random version 4 GUID in lowercase `8-4-4-4-12` form.
  static String generate([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // Version 4.
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // Variant 1.
    final hex = [
      for (final b in bytes) b.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }
}
