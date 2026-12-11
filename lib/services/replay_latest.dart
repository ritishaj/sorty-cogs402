import 'dart:async';

/// Shares [source] between several listeners and gives each new one the
/// latest value straight away.
///
/// Firestore's web snapshot streams are broadcast streams: only the first
/// listener gets the current data, and anyone who listens later waits for
/// the next change. So a screen opened on top of another that is already
/// listening (like a profile over the Swaps board) would show nothing.
Stream<T> replayLatest<T>(Stream<T> source) {
  late T last;
  var hasLast = false;
  final listeners = <MultiStreamController<T>>{};
  StreamSubscription<T>? sub;
  return Stream.multi((c) {
    if (hasLast) c.add(last);
    listeners.add(c);
    sub ??= source.listen(
      (v) {
        last = v;
        hasLast = true;
        for (final l in [...listeners]) {
          l.add(v);
        }
      },
      onError: (Object e, StackTrace s) {
        for (final l in [...listeners]) {
          l.addError(e, s);
        }
      },
    );
    c.onCancel = () {
      listeners.remove(c);
      if (listeners.isEmpty) {
        sub?.cancel();
        sub = null;
      }
    };
  });
}
