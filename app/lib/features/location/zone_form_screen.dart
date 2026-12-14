import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';
import '../../core/location/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/reveal_problem.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import 'location_format.dart';
import 'location_logic.dart';
import 'location_providers.dart';
import 'zone_map.dart';

/// Caregiver: add a safe place, or change or remove one ([zoneId] set).
/// The place can be chosen four ways, so the map is never the only one
/// (skill §10): the senior's last known position, where the caregiver is
/// now, typing an address (phone app), or tapping the map. The size is one
/// of three labelled presets. Where a map is shown, the caregiver can
/// instead draw the place's own shape by tapping its corners, with Undo
/// last corner and Start again buttons (no freehand gesture needed).
class ZoneFormScreen extends ConsumerStatefulWidget {
  const ZoneFormScreen({super.key, required this.seniorId, this.zoneId});

  final String seniorId;
  final String? zoneId;

  @override
  ConsumerState<ZoneFormScreen> createState() => _ZoneFormScreenState();
}

class _ZoneFormScreenState extends ConsumerState<ZoneFormScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final _nameKey = GlobalKey();
  final _placeKey = GlobalKey();
  final _saveKey = GlobalKey();
  final _address = TextEditingController();
  GeoPoint? _center;

  /// How [_center] was chosen, said under the map.
  String? _chosenHow;
  int _radius = radiusPresets[1];

  /// Drawing the place's own shape instead of a circle.
  bool _drawn = false;
  final _corners = <GeoPoint>[];
  bool _loaded = false;
  bool _busy = false;
  bool _removing = false;
  bool _locating = false;
  bool _searching = false;
  bool _tried = false;
  List<AddressMatch>? _matches;
  String? _placeProblem;
  BackendError? _error;

  bool get _isNew => widget.zoneId == null;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    _address.dispose();
    super.dispose();
  }

  void _load(SafeZone? zone) {
    if (_loaded) return;
    _loaded = true;
    if (zone == null) return;
    _name.text = zone.name;
    _center = zone.center;
    _radius = zone.radiusM;
    if (zone.boundary case final corners?) {
      _drawn = true;
      _corners.addAll(corners);
    }
    _chosenHow = AppLocalizations.of(context).placeSavedBefore;
  }

  void _choose(GeoPoint point, String how) => setState(() {
    _center = point;
    _chosenHow = how;
    _placeProblem = null;
    _matches = null;
  });

  Future<void> _useMyPosition() async {
    final l10n = AppLocalizations.of(context);
    final service = ref.read(locationServiceProvider);
    setState(() {
      _locating = true;
      _placeProblem = null;
    });
    try {
      var access = await service.access();
      if (access == LocationAccess.notAllowed) {
        access = await service.requestAccess();
      }
      if (access != LocationAccess.allowed) {
        setState(() => _placeProblem = l10n.cannotUseMyPosition);
        return;
      }
      final fix = await service.current();
      if (fix == null) {
        setState(() => _placeProblem = l10n.cannotFindMyPosition);
      } else {
        _choose(fix.point, l10n.placeFromMyPosition);
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _search() async {
    final l10n = AppLocalizations.of(context);
    final query = _address.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _placeProblem = null;
      _matches = null;
    });
    try {
      final found = await ref
          .read(locationServiceProvider)
          .searchAddress(query, Localizations.localeOf(context));
      setState(() {
        _matches = found;
        if (found.isEmpty) _placeProblem = l10n.addressNotFound;
      });
    } on Object {
      setState(() => _placeProblem = l10n.addressNotFound);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _addCorner(GeoPoint point) {
    final l10n = AppLocalizations.of(context);
    setState(() {
      if (_corners.length >= maxCorners) {
        _placeProblem = l10n.tooManyCorners(maxCorners);
      } else {
        _corners.add(point);
        _placeProblem = null;
      }
    });
  }

  String _boundaryProblemText(AppLocalizations l10n, BoundaryProblem p) =>
      switch (p) {
        BoundaryProblem.corners => l10n.cornersNeeded(minCorners),
        BoundaryProblem.crossing => l10n.cornersCrossing,
        BoundaryProblem.narrow => l10n.shapeTooThin,
        BoundaryProblem.large => l10n.shapeTooBig,
      };

  String? get _nameProblem => _name.text.trim().isEmpty
      ? AppLocalizations.of(context).zoneNameRequired
      : null;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _tried = true);
    if (_nameProblem != null) {
      revealProblem(target: _nameKey, anchor: _saveKey, focus: _nameFocus);
      return;
    }
    final corners = _drawn ? List<GeoPoint>.of(_corners) : null;
    if (corners != null) {
      final problem = boundaryProblem(corners);
      if (problem != null) {
        setState(() => _placeProblem = _boundaryProblemText(l10n, problem));
        revealProblem(target: _placeKey, anchor: _saveKey);
        return;
      }
    } else if (_center == null) {
      setState(() => _placeProblem = l10n.zonePlaceRequired);
      revealProblem(target: _placeKey, anchor: _saveKey);
      return;
    }
    final shape = corners == null ? null : boundaryShape(corners);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(backendProvider)!
          .saveZone(
            ZoneDraft(
              id: widget.zoneId,
              seniorId: widget.seniorId,
              name: _name.text.trim(),
              center: shape?.center ?? _center!,
              radiusM: shape?.radiusM ?? _radius,
              boundary: corners,
            ),
          );
      ref.invalidate(seniorLocationProvider(widget.seniorId));
      if (mounted) context.pop();
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(SafeZone zone, String seniorName) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeZoneTitle(zone.name, seniorName)),
        content: Text(l10n.removeZoneBody(seniorName)),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.removeZone),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _removing = true;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.deleteZone(zone.id);
      ref.invalidate(seniorLocationProvider(widget.seniorId));
      if (mounted) context.pop();
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final location = ref.watch(seniorLocationProvider(widget.seniorId));
    final seniorName =
        ref
            .watch(linksProvider)
            .value
            ?.where((l) => l.seniorId == widget.seniorId)
            .firstOrNull
            ?.otherName ??
        '';
    final title = _isNew ? l10n.addSafePlace : l10n.changeSafePlace;

    final data = location.value;
    if (data == null) {
      return AppPage(
        title: title,
        children: [
          if (location.hasError) ...[
            ErrorPanel(errorText(l10n, location.error)),
            const SizedBox(height: AppTokens.gap),
            FilledButton(
              onPressed: () =>
                  ref.invalidate(seniorLocationProvider(widget.seniorId)),
              child: Text(l10n.tryAgain),
            ),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      );
    }
    final zone = widget.zoneId == null ? null : data.zone(widget.zoneId!);
    if (!_isNew && zone == null) {
      return AppPage(title: title, children: [ErrorPanel(l10n.zoneGone)]);
    }
    _load(zone);

    final service = ref.watch(locationServiceProvider);
    final lastPing = data.lastPing;
    final nameProblem = _tried ? _nameProblem : null;
    final sizes = {...radiusPresets, _radius}.toList()..sort();
    final mapShown = ref.watch(mapsAvailableProvider);
    final cornerProblem = _drawn && _corners.length >= minCorners
        ? boundaryProblem(_corners)
        : null;
    final shape = _drawn && _corners.length >= minCorners
        ? boundaryShape(_corners)
        : null;
    final SafeZone? preview;
    if (_drawn) {
      preview = shape == null
          ? null
          : SafeZone(
              id: zone?.id ?? 'new',
              seniorId: widget.seniorId,
              name: _name.text.trim(),
              center: shape.center,
              radiusM: shape.radiusM,
              boundary: List.of(_corners),
            );
    } else {
      preview = _center == null
          ? null
          : SafeZone(
              id: zone?.id ?? 'new',
              seniorId: widget.seniorId,
              name: _name.text.trim(),
              center: _center!,
              radiusM: _radius,
            );
    }

    Widget heading(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        header: true,
        child: Text(label, style: text.titleLarge),
      ),
    );

    return AppPage(
      lead: seniorName,
      title: title,
      children: [
        TextField(
          key: _nameKey,
          controller: _name,
          focusNode: _nameFocus,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.zoneNameLabel,
            hintText: l10n.zoneNameHint,
            errorText: nameProblem,
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        heading(l10n.whereIsIt),
        // Drawing needs a map; without one only a circle can be set (a
        // shape drawn elsewhere is kept as it is).
        if (mapShown) ...[
          ChoiceCard(
            label: l10n.zoneShapeCircle,
            selected: !_drawn,
            onTap: () => setState(() {
              _drawn = false;
              _placeProblem = null;
            }),
          ),
          const SizedBox(height: 12),
          ChoiceCard(
            label: l10n.zoneShapeDrawn,
            description: l10n.zoneShapeDrawnHint,
            selected: _drawn,
            onTap: () => setState(() {
              _drawn = true;
              _placeProblem = null;
            }),
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        if (_drawn) ...[
          if (mapShown) ...[
            Text(
              l10n.drawShapeHint(minCorners, maxCorners),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                _corners.isEmpty
                    ? l10n.noCornersYet
                    : l10n.cornersSoFar(_corners.length),
                style: text.titleMedium,
              ),
            ),
          ] else
            InfoPanel(
              icon: Icons.map_outlined,
              tone: BadgeTone.neutral,
              body: l10n.drawnShapeNeedsMap,
            ),
          const SizedBox(height: 12),
        ] else if (preview != null) ...[
          Text(_chosenHow ?? '', style: text.titleMedium),
          Text(
            preview.center.toString(),
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 12),
        ] else ...[
          Text(l10n.noPlaceChosen, style: text.bodyLarge),
          const SizedBox(height: 12),
        ],
        ZoneMap(
          focus:
              _center ??
              lastPing?.point ??
              data.zones.firstOrNull?.center ??
              const GeoPoint(3.1390, 101.6869),
          description: preview == null
              ? l10n.noPlaceChosen
              : l10n.zoneOnMap(preview.name, zoneSizeText(l10n, preview)),
          zones: [
            for (final z in data.zones)
              if (z.id != zone?.id) z,
            ?preview,
          ],
          highlight: preview,
          corners: _drawn ? _corners : null,
          pins: [
            if (lastPing != null) MapPin('senior', lastPing.point, seniorName),
          ],
          onTap: _drawn ? _addCorner : (p) => _choose(p, l10n.placeFromMap),
          height: 280,
        ),
        if (_drawn && mapShown) ...[
          if (cornerProblem != null) ...[
            const SizedBox(height: 12),
            ErrorPanel(_boundaryProblemText(l10n, cornerProblem)),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _corners.isEmpty
                ? null
                : () => setState(() {
                    _corners.removeLast();
                    _placeProblem = null;
                  }),
            icon: const Icon(Icons.undo_rounded),
            label: Text(l10n.undoLastCorner),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _corners.isEmpty
                ? null
                : () => setState(() {
                    _corners.clear();
                    _placeProblem = null;
                  }),
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.startAgain),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.moveMapHint,
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        ],
        const SizedBox(height: 12),
        if (lastPing != null) ...[
          OutlinedButton.icon(
            onPressed: () =>
                _choose(lastPing.point, l10n.placeFromSenior(seniorName)),
            icon: const Icon(Icons.person_pin_circle_rounded),
            label: Text(l10n.useSeniorPosition(seniorName)),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: _locating ? () {} : _useMyPosition,
          icon: const Icon(Icons.my_location_rounded),
          label: Text(_locating ? l10n.loading : l10n.useMyPosition),
        ),
        const SizedBox(height: AppTokens.gap),
        if (service.canSearchAddress) ...[
          TextField(
            controller: _address,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              labelText: l10n.addressLabel,
              hintText: l10n.addressHint,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _searching ? () {} : _search,
            icon: const Icon(Icons.search_rounded),
            label: Text(_searching ? l10n.loading : l10n.findAddress),
          ),
          for (final m in _matches ?? const <AddressMatch>[]) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _choose(m.point, m.label),
              icon: const Icon(Icons.place_rounded),
              label: Text(l10n.useThisAddress(m.label)),
            ),
          ],
        ] else
          InfoPanel(
            icon: Icons.info_outline_rounded,
            tone: BadgeTone.neutral,
            body: ref.watch(mapsAvailableProvider)
                ? l10n.addressSearchPhoneOnly
                : l10n.addressSearchPhoneOnlyNoMap,
          ),
        if (_placeProblem != null) ...[
          const SizedBox(height: 12),
          ErrorPanel(_placeProblem!, key: _placeKey),
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        if (!_drawn) ...[
          heading(l10n.howBig),
          Text(
            l10n.howBigHint(seniorName),
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 12),
          for (final (i, r) in sizes.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            ChoiceCard(
              label: radiusText(l10n, r),
              selected: _radius == r,
              onTap: () => setState(() => _radius = r),
            ),
          ],
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        if (_error != null) ...[
          ErrorPanel(backendErrorText(l10n, _error!)),
          const SizedBox(height: AppTokens.gap),
        ],
        BusyButton(
          key: _saveKey,
          label: _isNew ? l10n.addSafePlace : l10n.saveChanges,
          busyLabel: l10n.saving,
          busy: _busy,
          icon: Icons.check_rounded,
          onPressed: _save,
        ),
        if (zone != null) ...[
          const SizedBox(height: AppTokens.gap * 2),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: _removing ? () {} : () => _remove(zone, seniorName),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(_removing ? l10n.saving : l10n.removeZone),
          ),
        ],
      ],
    );
  }
}
