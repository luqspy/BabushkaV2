// Malaysian mobile numbers. Seniors type them the way they say them
// ("012-345 6789"); Supabase needs the international form ("+60123456789").

final _separators = RegExp(r'[\s\-().]');
final _mobile = RegExp(r'^1[0-9]{8,9}$');

/// The number in international form, or null if it is not a Malaysian
/// mobile number (01X followed by 7 or 8 digits).
String? normaliseMalaysianMobile(String input) {
  var digits = input.replaceAll(_separators, '');
  if (digits.startsWith('+60')) {
    digits = digits.substring(3);
  } else if (digits.startsWith('60')) {
    digits = digits.substring(2);
  } else if (digits.startsWith('0')) {
    digits = digits.substring(1);
  } else {
    return null;
  }
  return _mobile.hasMatch(digits) ? '+60$digits' : null;
}

/// "+60120000001" → "012-000 0001"; "+601112345678" → "011-1234 5678".
String formatMalaysianMobile(String international) {
  final local = '0${international.replaceFirst('+60', '')}';
  if (local.length == 10) {
    return '${local.substring(0, 3)}-${local.substring(3, 6)} '
        '${local.substring(6)}';
  }
  if (local.length == 11) {
    return '${local.substring(0, 3)}-${local.substring(3, 7)} '
        '${local.substring(7)}';
  }
  return local;
}
