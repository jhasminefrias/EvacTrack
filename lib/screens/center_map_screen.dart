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

  /// Illustrative normalized coordinates matching the Figma map layout.
  static Offset _pinFraction(EvacuationCenter center, int index) {
    final brgy = center.barangay.toLowerCase();
    if (brgy.contains('poblacion')) return const Offset(0.47, 0.44);
    if (brgy.contains('bagontaas')) return const Offset(0.19, 0.21);
    if (brgy.contains('lilingayon')) return const Offset(0.73, 0.69);
    const fallbacks = [
      Offset(0.47, 0.44),
      Offset(0.19, 0.21),
      Offset(0.73, 0.69),
      Offset(0.72, 0.25),
      Offset(0.24, 0.72),
    ];
    return fallbacks[index % fallbacks.length];
  }

  /// Display order matching Figma: 1 Valencia City Gym, 2 Bagontaas, 3 Lilingayon.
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
            if (_selectedCenterId != null) {
              for (var i = 0; i < centers.length; i++) {
                if (centers[i].id == _selectedCenterId) {
                  selectedCenter = centers[i];
                  selectedNumber = i + 1;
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
                  'Select a numbered pin to view center details.',
                  style: TextStyle(color: AppColors.muted, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 390,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD7E1D9)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _SchematicMapPainter(),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x12000000),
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
                          for (var i = 0; i < centers.length; i++)
                            _buildPin(
                              center: centers[i],
                              number: i + 1,
                              pos: _pinFraction(centers[i], i),
                              width: w,
                              height: h,
                              selected: _selectedCenterId == centers[i].id,
                            ),
                          Positioned(
                            left: 12,
                            bottom: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x12000000),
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
                          const Positioned(
                            right: 12,
                            bottom: 16,
                            child: Text(
                              'Illustrative pin positions',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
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
                            onTap: () => setState(
                                () => _selectedCenterId = centers[i].id),
                          ),
                      ],
                    ),
                  )
                else
                  _SelectedCenterCard(
                    number: selectedNumber,
                    center: selectedCenter,
                    occupied: occupancy[selectedCenter.id] ?? 0,
                    onShowAll: () => setState(() => _selectedCenterId = null),
                  ),
                const SizedBox(height: 14),
                const Text(
                  'Center locations only. No live GPS tracking of evacuees, responders, or vehicles.',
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

  Widget _buildPin({
    required EvacuationCenter center,
    required int number,
    required Offset pos,
    required double width,
    required double height,
    required bool selected,
  }) {
    final pinColor = selected ? AppColors.navy : AppColors.teal;
    final labelBg = selected ? AppColors.navy : Colors.white;
    final labelFg = selected ? Colors.white : AppColors.text;

    final left = (pos.dx * width - 58).clamp(8.0, width - 124.0);
    final top = (pos.dy * height - 42).clamp(48.0, height - 110.0);

    return Positioned(
      left: left,
      top: top,
      width: 116,
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedCenterId = selected ? null : center.id;
        }),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 42,
              height: 48,
              child: CustomPaint(
                painter: _PinPainter(color: pinColor),
                child: Align(
                  alignment: const Alignment(0, -0.35),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: labelBg,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18000000),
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
                  fontSize: 12,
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
  final int occupied;
  final VoidCallback onShowAll;

  const _SelectedCenterCard({
    required this.number,
    required this.center,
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
          const Text(
            'Exact street address and coordinates not provided.',
            style: TextStyle(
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
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.25), 4, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PinPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SchematicMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blockPaint = Paint()..color = const Color(0xFFE1E8DC);
    final parkPaint = Paint()..color = const Color(0xFFD5E8D1);

    const cols = 4;
    const rows = 5;
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final isPark = (r + c * 2) % 5 == 0;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c * cellW + 8,
            r * cellH + 8,
            cellW - 16,
            cellH - 16,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(rect, isPark ? parkPaint : blockPaint);
      }
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 11
      ..style = PaintingStyle.stroke;

    // Slight angled roads matching Figma schematic grid
    for (var c = 0; c <= cols; c++) {
      final topX = c * cellW + 18;
      final botX = c * cellW - 22;
      canvas.drawLine(Offset(topX, -20), Offset(botX, size.height + 20), roadPaint);
    }

    final crossPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;

    for (var r = 1; r < rows; r++) {
      final leftY = r * cellH + 14;
      final rightY = r * cellH - 18;
      canvas.drawLine(Offset(-20, leftY), Offset(size.width + 20, rightY), crossPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
