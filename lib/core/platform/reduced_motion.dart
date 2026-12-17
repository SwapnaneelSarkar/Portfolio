/// Whether the visitor's system asks for less motion, kept up to date.
///
/// Flutter 3.29's web engine never reports `prefers-reduced-motion`, so
/// `MediaQuery.disableAnimations` stays false in a browser. This reads the
/// media query directly; main.dart feeds it back into [MediaQuery].
library;

export 'reduced_motion_stub.dart'
    if (dart.library.js_interop) 'reduced_motion_web.dart';
