import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Scram drop. Black lockout, then the purge line, then return.
///
/// This is the kill-switch screen. It is not the Hollow and it is not
/// the Void worksheet. The hold already happened on the Bridge.
class ScramDropScreen extends StatefulWidget {
  const ScramDropScreen({super.key});

  static const Key screenKey = Key('scram_drop');

  @override
  State<ScramDropScreen> createState() => _ScramDropScreenState();
}

class _ScramDropScreenState extends State<ScramDropScreen> {
  Timer? _shredTimer;
  Timer? _returnTimer;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _shredTimer = Timer(const Duration(milliseconds: 2500), _finishShred);
  }

  void _finishShred() {
    HapticFeedback.heavyImpact();
    HapticFeedback.vibrate();
    if (!mounted) return;
    setState(() => _confirmed = true);
    _returnTimer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    });
  }

  @override
  void dispose() {
    _shredTimer?.cancel();
    _returnTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        key: ScramDropScreen.screenKey,
        backgroundColor: Colors.black,
        body: Center(
          child: _confirmed
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'SIGNAL PURGED. INTEGRITY STABILIZED.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'RobotoMono',
                      fontSize: 12,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
