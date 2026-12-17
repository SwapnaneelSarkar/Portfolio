import 'package:flutter/foundation.dart';

/// Off the web the engine fills in `MediaQuery.disableAnimations` itself.
final ValueListenable<bool> systemReducedMotion = ValueNotifier(false);
