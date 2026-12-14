import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Scram drop. Thirty seconds of empty black, then the purge line, then return.
///
/// The field has no countdown and no skip. It is not the Hollow and it is
/// not the Void. The 1.25s hold already happened on the Bridge.
class ScramDropScreen extends StatefulWidget {
  const ScramDropScreen({super.key});

  static const Key screenKey = Key('scram_drop');

  /// Empty black before the purge line. No countdown.
  static const Duration blankDuration = Duration(seconds: 30);

  static const Duration lineDuration = Duration(milliseconds: 1200);

  /// True while the black field or the purge line is on screen.
  static final ValueNotifier<bool> fieldOpen = ValueNotifier<bool>(false);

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
    ScramDropScreen.fieldOpen.value = true;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    HapticFeedback.mediumImpact();
    _shredTimer = Timer(ScramDropScreen.blankDuration, _finishShred);
  }

  void _finishShred() {
    HapticFeedback.heavyImpact();
    HapticFeedback.vibrate();
    if (!mounted) return;
    setState(() => _confirmed = true);
    _returnTimer = Timer(ScramDropScreen.lineDuration, () {
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    });
  }

  @override
  void dispose() {
    _shredTimer?.cancel();
    _returnTimer?.cancel();
    ScramDropScreen.fieldOpen.value = false;
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
