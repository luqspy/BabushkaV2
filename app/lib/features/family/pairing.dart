/// What the senior's QR code holds, and how the caregiver's scanner reads it.
/// A prefix stops the scanner accepting any random 6-digit QR code.
String pairingQrData(String code) => 'babushka:pair:$code';

final _qr = RegExp(r'^babushka:pair:([0-9]{6})$');

/// The pairing code inside a scanned QR code, or null if it isn't one of ours.
String? codeFromQr(String? raw) => _qr.firstMatch(raw?.trim() ?? '')?.group(1);
