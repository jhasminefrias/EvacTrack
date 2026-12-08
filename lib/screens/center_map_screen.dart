import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/evacuation_center.dart';
import '../models/evacuee.dart';
import '../services/firestore_service.dart';
import '../widgets/app_card.dart';

class CenterMapScreen extends StatefulWidget {
  const CenterMapScreen({super.key});

  @override
  State<CenterMapScreen> createState() => _CenterMapScreenState();
}

class _CenterMapScreenState extends State<CenterMapScreen> {
  static const _valenciaCenter = LatLng(7.928, 125.045);

  final MapController _mapController = MapController();
  late final Stream<List<EvacuationCenter>> _centersStream;
  late final Stream<List<Evacuee>> _evacueesStream;

  String? _selectedCenterId;

  @override
  void initState() {
    super.initState();
    final fs = context.read<FirestoreService>();
    _centersStream = fs.activeCenters();
    _evacueesStream = fs.evacuees();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Resolves real GPS coordinates from Firestore fields or known Valencia City barangay coords.
  static LatLng _coordinatesFor(EvacuationCenter center, int index) {
    if (center.latitude != null && center.longitude != null) {
      return LatLng(center.latitude!, center.longitude!);
    }
    final brgy = center.barangay.toLowerCase();
    if (brgy.contains('poblacion')) return const LatLng(7.9042, 125.0928);
    if (brgy.contains('bagontaas')) return const LatLng(7.9494, 125.1076);
    if (brgy.contains('lilingayon')) return const LatLng(7.9658, 124.9144);
    const fallbacks = [
      LatLng(7.9042, 125.0928),
      LatLng(7.9494, 125.1076),
      LatLng(7.9658, 124.9144),
    ];
    return fallbacks[index % fallbacks.length];
  }

  /// Display order: 1 Valencia City Gym, 2 Bagontaas, 3 Lilingayon.
  List<EvacuationCenter> _orderedCenters(List<EvacuationCenter> centers) {
    int rank(EvacuationCenter c) {
      final b = c.barangay.toLowerCase();
      if (b.contains('poblacion')) return 0;
      if (b.contains('bagontaas')) return 1;
      if (b.contains('lilingayon')) return 2;
      return 3;
    }

    final sorted = [...centers];
    sorted.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.centerName.compareTo(b.centerName);
    });
    return sorted;
  }

  void _selectCenter(EvacuationCenter center, int index) {
    final nextId = _selectedCenterId == center.id ? null : center.id;
    setState(() => _selectedCenterId = nextId);
    if (nextId != null) {
      _mapController.move(_coordinatesFor(center, index), 14.0);
    } else {
      _mapController.move(_valenciaCenter, 11.4);
    }
  }

  void _fitAllCenters(List<EvacuationCenter> centers) {
    setState(() => _selectedCenterId = null);
    if (centers.isEmpty) {
      _mapController.move(_valenciaCenter, 11.4);
      return;
    }
    final points = [
      for (var i = 0; i < centers.length; i++) _coordinatesFor(centers[i], i),
    ];
    if (points.length == 1) {
      _mapController.move(points.first, 14.0);
      return;
    }
    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(54)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EvacuationCenter>>(
      stream: _centersStream,
      builder: (context, centerSnap) {
        return StreamBuilder<List<Evacuee>>(
          stream: _evacueesStream,
          builder: (context, evSnap) {
            if (centerSnap.hasError || evSnap.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load centers.\n${centerSnap.error ?? evSnap.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              );
            }
            if (!centerSnap.hasData || !evSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final centers = _orderedCenters(centerSnap.data!);
            final activeEvacuees =
                evSnap.data!.where((e) => e.isActive).toList();
            final occupancy = <String, int>{};
            for (final e in activeEvacuees) {
              occupancy[e.currentCenterId] =
                  (occupancy[e.currentCenterId] ?? 0) + 1;
            }

            EvacuationCenter? selectedCenter;
            int selectedNumber = 0;
            LatLng? selectedPoint;
            if (_selectedCenterId != null) {
              for (var i = 0; i < centers.length; i++) {
                if (centers[i].id == _selectedCenterId) {
                  selectedCenter = centers[i];
                  selectedNumber = i + 1;
                  selectedPoint = _coordinatesFor(centers[i], i);
                  break;
                }
              }
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                const Text(
                  'OPERATING EVACUATION CENTERS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Center map',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Interactive map of Valencia City centers. Tap a numbered pin to focus and view details.',
                  style: TextStyle(color: AppColors.muted, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 400,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _valenciaCenter,
                          initialZoom: 11.4,
                          minZoom: 5,
                          maxZoom: 18,
                          onTap: (_, _) {
                            if (_selectedCenterId != null) {
                              setState(() => _selectedCenterId = null);
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.cmu.evactrack',
                            evictErrorTileStrategy:
                                EvictErrorTileStrategy.dispose,
                          ),
                          MarkerLayer(
                            markers: [
                              for (var i = 0; i < centers.length; i++)
                                _buildMarker(
                                  center: centers[i],
                                  number: i + 1,
                                  point: _coordinatesFor(centers[i], i),
                                  selected: _selectedCenterId == centers[i].id,
                                  onTap: () => _selectCenter(centers[i], i),
                                ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x16000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Valencia City · Bukidnon',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Column(
                          children: [
                            _MapControlButton(
                              tooltip: 'Zoom in',
                              icon: Icons.add,
                              onPressed: () {
                                final cam = _mapController.camera;
                                _mapController.move(
                                  cam.center,
                                  (cam.zoom + 1).clamp(5.0, 18.0),
                                );
                              },
                            ),
                            const SizedBox(height: 6),
                            _MapControlButton(
                              tooltip: 'Zoom out',
                              icon: Icons.remove,
                              onPressed: () {
                                final cam = _mapController.camera;
                                _mapController.move(
                                  cam.center,
                                  (cam.zoom - 1).clamp(5.0, 18.0),
                                );
                              },
                            ),
                            const SizedBox(height: 6),
                            _MapControlButton(
                              tooltip: 'Fit all centers',
                              icon: Icons.my_location,
                              onPressed: () => _fitAllCenters(centers),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x16000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.teal,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                '${centers.length} operating ${centers.length == 1 ? 'center' : 'centers'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.teal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '© OpenStreetMap',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (selectedCenter == null)
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select a center',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (centers.isEmpty)
                          const Text(
                            'No active evacuation centers.',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        for (var i = 0; i < centers.length; i++)
                          _CenterListRow(
                            number: i + 1,
                            center: centers[i],
                            occupied: occupancy[centers[i].id] ?? 0,
                            onTap: () => _selectCenter(centers[i], i),
                          ),
                      ],
                    ),
                  )
                else
                  _SelectedCenterCard(
                    number: selectedNumber,
                    center: selectedCenter,
                    point: selectedPoint!,
                    occupied: occupancy[selectedCenter.id] ?? 0,
                    onShowAll: () => _fitAllCenters(centers),
                  ),
                const SizedBox(height: 14),
                const Text(
                  'Center locations via OpenStreetMap. No live GPS tracking of evacuees, responders, or vehicles.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Marker _buildMarker({
    required EvacuationCenter center,
    required int number,
    required LatLng point,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final pinColor = selected ? AppColors.navy : AppColors.teal;
    final labelBg = selected ? AppColors.navy : Colors.white;
    final labelFg = selected ? Colors.white : AppColors.text;

    return Marker(
      point: point,
      width: 120,
      height: 82,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 38,
              height: 44,
              child: CustomPaint(
                painter: _PinPainter(color: pinColor),
                child: Align(
                  alignment: const Alignment(0, -0.35),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: labelBg,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x20000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                center.barangay,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: labelFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(8),
      elevation: 2,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 18, color: AppColors.text),
          ),
        ),
      ),
    );
  }
}

class _CenterListRow extends StatelessWidget {
  final int number;
  final EvacuationCenter center;
  final int occupied;
  final VoidCallback onTap;

  const _CenterListRow({
    required this.number,
    required this.center,
    required this.occupied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.tealSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  color: AppColors.teal,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    center.centerName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${center.barangay} · Operating · $occupied / ${center.capacity} evacuees',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.teal,
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedCenterCard extends StatelessWidget {
  final int number;
  final EvacuationCenter center;
  final LatLng point;
  final int occupied;
  final VoidCallback onShowAll;

  const _SelectedCenterCard({
    required this.number,
    required this.center,
    required this.point,
    required this.occupied,
    required this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = center.capacity == 0
        ? 0.0
        : (occupied / center.capacity).clamp(0.0, 1.0);
    final barColor = ratio >= 0.9
        ? AppColors.danger
        : ratio >= 0.7
            ? AppColors.amber
            : AppColors.teal;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.teal,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'OPERATING CENTER $number',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            center.centerName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${center.barangay}, Valencia City, Bukidnon',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Coordinates: ${point.latitude.toStringAsFixed(4)}° N, ${point.longitude.toStringAsFixed(4)}° E',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.subtle,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Current occupancy',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                '$occupied / ${center.capacity} evacuees',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              color: barColor,
              backgroundColor: AppColors.divider,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: onShowAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.teal,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text(
              'All operating centers',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  final Color color;

  const _PinPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.5, h)
      ..cubicTo(w * 0.15, h * 0.65, 0, h * 0.45, 0, w * 0.48)
      ..arcToPoint(
        Offset(w, w * 0.48),
        radius: Radius.circular(w * 0.5),
        clockwise: true,
      )
      ..cubicTo(w, h * 0.45, w * 0.85, h * 0.65, w * 0.5, h)
      ..close();
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.28), 4, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PinPainter oldDelegate) =>
      oldDelegate.color != color;
}
