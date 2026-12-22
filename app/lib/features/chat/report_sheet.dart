import 'package:flutter/material.dart';

import '../../core/backend/chat_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';

/// "Report this message": what is wrong (one of four, in plain words), an
/// optional note, and Send. Returns true once the report was sent.
Future<bool> showReportSheet(
  BuildContext context, {
  required String name,
  required Future<void> Function(ReportCategory, String?) onSend,
  String? title,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _ReportSheet(name: name, onSend: onSend, title: title),
    ) ==
    true;

String reportCategoryText(AppLocalizations l10n, ReportCategory c) =>
    switch (c) {
      ReportCategory.scam => l10n.reportScam,
      ReportCategory.rude => l10n.reportRude,
      ReportCategory.unwanted => l10n.reportUnwanted,
      ReportCategory.other => l10n.reportOther,
    };

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.name, required this.onSend, this.title});

  final String name;

  /// "Report this message" unless given (e.g. "Report Pak Ali").
  final String? title;
  final Future<void> Function(ReportCategory, String?) onSend;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _note = TextEditingController();
  ReportCategory? _category;
  bool _busy = false;
  String? _problem;
  Object? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final category = _category;
    if (category == null) {
      setState(() => _problem = l10n.reportPick);
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
      _error = null;
    });
    try {
      await widget.onSend(category, _note.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        0,
        AppTokens.pagePadding,
        AppTokens.pagePadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.title ?? l10n.reportTitle,
              style: text.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          Text(l10n.reportIntro(widget.name), style: text.bodyLarge),
          const SizedBox(height: AppTokens.gap),
          for (final c in ReportCategory.values) ...[
            ChoiceCard(
              label: reportCategoryText(l10n, c),
              selected: _category == c,
              onTap: () => setState(() {
                _category = c;
                _problem = null;
              }),
            ),
            const SizedBox(height: 12),
          ],
          if (_problem case final problem?) ...[
            ErrorPanel(problem),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          Text(l10n.reportNote, style: text.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 500,
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 12),
          if (_error case final error?) ...[
            ErrorPanel(errorText(l10n, error)),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.flag_rounded),
            label: Text(l10n.reportSend),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}
