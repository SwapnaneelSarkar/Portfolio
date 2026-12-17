import 'dart:js_interop';

import 'package:flutter/foundation.dart';

@JS('matchMedia')
external _MediaQueryList _matchMedia(String query);

extension type _MediaQueryList(JSObject _) implements JSObject {
  external bool get matches;
  external void addEventListener(String type, JSFunction listener);
}

final ValueListenable<bool> systemReducedMotion = _watch();

ValueNotifier<bool> _watch() {
  final query = _matchMedia('(prefers-reduced-motion: reduce)');
  final notifier = ValueNotifier(query.matches);
  query.addEventListener(
    'change',
    ((JSAny? _) => notifier.value = query.matches).toJS,
  );
  return notifier;
}
