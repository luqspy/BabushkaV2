import 'package:flutter/material.dart';

import '../../core/backend/learning_models.dart';
import '../../l10n/gen/app_localizations.dart';

/// English and Bahasa Melayu side by side (stacked on a narrow screen), so
/// the translation is written next to the original.
class BilingualField extends StatelessWidget {
  const BilingualField({
    super.key,
    required this.label,
    required this.en,
    required this.ms,
    required this.maxLength,
    this.minLines = 1,
    this.maxLines = 1,
    this.required = true,
    this.showErrors = false,
  });

  final String label;
  final TextEditingController en;
  final TextEditingController ms;
  final int maxLength;
  final int minLines;
  final int maxLines;

  /// English must be filled in (the database needs it).
  final bool required;
  final bool showErrors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final english = TextField(
      controller: en,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: l10n.adminInEnglish(label),
        errorText: showErrors && required && en.text.trim().isEmpty
            ? l10n.adminEnglishNeeded
            : null,
      ),
    );
    final malay = TextField(
      controller: ms,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: l10n.adminInMalay(label),
        helperText: ms.text.trim().isEmpty
            ? l10n.adminMalayBeforePublish
            : null,
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 700
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: english),
                const SizedBox(width: 16),
                Expanded(child: malay),
              ],
            )
          : Column(children: [english, const SizedBox(height: 8), malay]),
    );
  }
}

/// A pair of controllers for one bilingual text.
class BilingualText {
  BilingualText([LocalText? from])
    : en = TextEditingController(text: from?.byLanguage['en'] ?? ''),
      ms = TextEditingController(text: from?.byLanguage['ms'] ?? '');

  final TextEditingController en;
  final TextEditingController ms;

  bool get isEmpty => en.text.trim().isEmpty && ms.text.trim().isEmpty;

  LocalText get value => LocalText({
    'en': en.text.trim(),
    if (ms.text.trim().isNotEmpty) 'ms': ms.text.trim(),
  });

  void addListener(VoidCallback f) {
    en.addListener(f);
    ms.addListener(f);
  }

  void dispose() {
    en.dispose();
    ms.dispose();
  }
}

/// The server's "what still needs Malay" items, in the app's language.
String missingMalayText(AppLocalizations l10n, String item) {
  final lesson = RegExp(r'^lesson (\d+) (title|text|question (\d+))$');
  if (item == 'course title') return l10n.adminMissingCourseTitle;
  if (item == 'course summary') return l10n.adminMissingCourseSummary;
  final m = lesson.firstMatch(item);
  if (m == null) return item;
  final n = int.parse(m.group(1)!);
  return switch (m.group(2)) {
    'title' => l10n.adminMissingLessonTitle(n),
    'text' => l10n.adminMissingLessonText(n),
    _ => l10n.adminMissingQuestion(n, int.parse(m.group(3)!)),
  };
}
