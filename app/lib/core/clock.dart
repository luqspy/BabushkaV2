import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time. Read through a provider so tests can fix the date.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
