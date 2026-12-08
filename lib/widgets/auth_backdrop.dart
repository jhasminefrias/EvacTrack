import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Decorative sky clouds and layered rolling hills from the Figma
/// Loading Screen (`3:10`) and Personnel login (`57:44`) frames.
class AuthBackdrop extends StatelessWidget {
  final Widget child;

  const AuthBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          // Figma frame width is 424; scale decorative vectors proportionally
          // while capping on desktop browsers so hills don't grow overly tall.
          final s = (w / 424.0).clamp(0.75, 1.35);

          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned(
                        top: 44 * s,
                        right: 0,
                        child: SvgPicture.asset(
                          'assets/images/cloud_right.svg',
                          width: 129 * s,
                          height: 90 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        top: 169 * s,
                        left: 0,
                        child: SvgPicture.asset(
                          'assets/images/cloud_left.svg',
                          width: 62 * s,
                          height: 51 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        bottom: 47.2 * s,
                        right: 0,
                        child: SvgPicture.asset(
                          'assets/images/wave_sun.svg',
                          width: 129.4 * s,
                          height: 57.2 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        bottom: 40.2 * s,
                        left: 0,
                        child: SvgPicture.asset(
                          'assets/images/wave_teal.svg',
                          width: w * (227.3 / 424.0),
                          height: 72 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        bottom: 7.1 * s,
                        left: 0,
                        child: SvgPicture.asset(
                          'assets/images/wave_blue.svg',
                          width: w * (210.4 / 424.0),
                          height: 59 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        bottom: 31.6 * s,
                        right: 0,
                        child: SvgPicture.asset(
                          'assets/images/wave_pale.svg',
                          width: w * (221.2 / 424.0),
                          height: 62.2 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: SvgPicture.asset(
                          'assets/images/wave_navy.svg',
                          width: w,
                          height: 65 * s,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(child: child),
            ],
          );
        },
      ),
    );
  }
}
