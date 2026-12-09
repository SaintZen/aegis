import 'package:flutter/material.dart';

/// The Eternal Dance Pendulum.
///
/// The plate: one hub, three bobs, dark on one side and light on the other.
/// This is the app mark and the face of the Scram control. The Anchor glyph
/// is a different instrument and does not stand in for this plate.
class PendulumMark extends StatelessWidget {
  const PendulumMark({super.key, required this.size});

  static const String assetPath = 'assets/images/eternal_dance_pendulum.png';

  /// Spoken name of the plate.
  static const String title = 'The Eternal Dance Pendulum';

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        semanticLabel: title,
      ),
    );
  }
}
