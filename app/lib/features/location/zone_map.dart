import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/backend/location_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'location_providers.dart';

/// A map pin with a label (shown when tapped).
@immutable
class MapPin {
  const MapPin(this.id, this.point, this.label, {this.urgent = false});

  final String id;
  final GeoPoint point;
  final String label;

  /// Red (an SOS) instead of blue.
  final bool urgent;
}

/// A Google map (free tier) with safe zones as circles or drawn shapes, and
/// pins.
/// Everything it shows is also written in words around it, so the map is
/// never the only way to know where someone is (G13). Without a Maps key it
/// says so instead of drawing a broken map.
class ZoneMap extends ConsumerStatefulWidget {
  const ZoneMap({
    super.key,
    required this.focus,
    required this.description,
    this.zones = const [],
    this.pins = const [],
    this.highlight,
    this.onTap,
    this.corners,
    this.height = 320,
  });

  /// Where the map is centred (it follows when this changes).
  final GeoPoint focus;

  /// What the map shows, for screen readers.
  final String description;
  final List<SafeZone> zones;
  final List<MapPin> pins;

  /// A zone being edited: drawn bolder.
  final SafeZone? highlight;
  final ValueChanged<GeoPoint>? onTap;

  /// A shape being drawn: its corners so far, joined in order (and closed
  /// once there are three).
  final List<GeoPoint>? corners;
  final double height;

  @override
  ConsumerState<ZoneMap> createState() => _ZoneMapState();
}

class _ZoneMapState extends ConsumerState<ZoneMap> {
  GoogleMapController? _controller;

  @override
  void didUpdateWidget(ZoneMap old) {
    super.didUpdateWidget(old);
    if (old.focus != widget.focus) {
      _controller?.animateCamera(CameraUpdate.newLatLng(_latLng(widget.focus)));
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  static LatLng _latLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

  Circle _circle(SafeZone z, Color colour, {bool bold = false}) => Circle(
    circleId: CircleId(z.id),
    center: _latLng(z.center),
    radius: z.radiusM.toDouble(),
    strokeColor: colour,
    strokeWidth: bold ? 4 : 2,
    fillColor: colour.withValues(alpha: bold ? 0.22 : 0.12),
  );

  Polygon _polygon(SafeZone z, Color colour, {bool bold = false}) => Polygon(
    polygonId: PolygonId(z.id),
    points: [for (final c in z.boundary!) _latLng(c)],
    strokeColor: colour,
    strokeWidth: bold ? 4 : 2,
    fillColor: colour.withValues(alpha: bold ? 0.22 : 0.12),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!ref.watch(mapsAvailableProvider)) {
      return InfoPanel(
        icon: Icons.map_outlined,
        tone: BadgeTone.neutral,
        title: l10n.mapNotSetUpTitle,
        body: l10n.mapNotSetUpBody,
      );
    }
    final primary = Theme.of(context).colorScheme.primary;
    final highlight = widget.highlight;
    final corners = widget.corners;
    final drawing = <SafeZone>[
      for (final z in widget.zones)
        if (z.isDrawn && z.id != highlight?.id) z,
    ];
    return Semantics(
      label: widget.description,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.radius),
        child: SizedBox(
          height: widget.height,
          child: GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _latLng(widget.focus),
              zoom: 15,
            ),
            onMapCreated: (c) => _controller = c,
            // The map takes drags inside it; the page scrolls outside it.
            gestureRecognizers: {
              Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
            },
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
            onTap: widget.onTap == null
                ? null
                : (p) => widget.onTap!(GeoPoint(p.latitude, p.longitude)),
            circles: {
              for (final z in widget.zones)
                if (!z.isDrawn && z.id != highlight?.id) _circle(z, primary),
              if (highlight != null && !highlight.isDrawn)
                _circle(highlight, primary, bold: true),
              // Each corner tapped so far, as a dot.
              for (final (i, c) in (corners ?? const <GeoPoint>[]).indexed)
                Circle(
                  circleId: CircleId('corner-$i'),
                  center: _latLng(c),
                  radius: 15,
                  strokeColor: primary,
                  strokeWidth: 3,
                  fillColor: Colors.white,
                  zIndex: 3,
                ),
            },
            polygons: {
              for (final z in drawing) _polygon(z, primary),
              if (highlight != null && highlight.isDrawn)
                _polygon(highlight, primary, bold: true),
            },
            polylines: {
              // Fewer than three corners: the sides drawn so far.
              if (corners != null && corners.length == 2)
                Polyline(
                  polylineId: const PolylineId('drawing'),
                  points: [for (final c in corners) _latLng(c)],
                  color: primary,
                  width: 4,
                ),
            },
            markers: {
              // The web map ignores marker colours, so a place pin would look
              // exactly like the senior's own pin. There the circle alone
              // marks a safe place; the phone apps show a faded green pin.
              for (final z in widget.zones)
                if (!kIsWeb && z.id != highlight?.id)
                  Marker(
                    markerId: MarkerId('zone-${z.id}'),
                    position: _latLng(z.center),
                    alpha: 0.6,
                    infoWindow: InfoWindow(title: z.name),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueGreen,
                    ),
                  ),
              for (final p in widget.pins)
                Marker(
                  markerId: MarkerId(p.id),
                  position: _latLng(p.point),
                  infoWindow: InfoWindow(title: p.label),
                  zIndexInt: p.urgent ? 2 : 1,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    p.urgent
                        ? BitmapDescriptor.hueRed
                        : BitmapDescriptor.hueAzure,
                  ),
                ),
            },
          ),
        ),
      ),
    );
  }
}
