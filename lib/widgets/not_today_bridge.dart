import 'package:flutter/material.dart';

import 'package:anxiety_anchor/data/public_surface_copy.dart';

class NotTodayInsuranceHeader extends StatelessWidget {
  const NotTodayInsuranceHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TIME-OUT TEMPLATES',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              fontFamily: 'RobotoMono',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            PublicSurfaceCopy.notTodayDisclaimer,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontFamily: 'RobotoMono',
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
