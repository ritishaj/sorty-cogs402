import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sorty/services/replay_latest.dart';

void main() {
  test('a listener who joins late still gets the latest value (like a profile over the Swaps board)', () async {
    // Firestore's web streams behave like this: broadcast, no replay.
    final source = StreamController<int>.broadcast();
    final shared = replayLatest(source.stream);
    final board = <int>[], profile = <int>[];
    final a = shared.listen(board.add);
    source.add(1);
    await pumpEventQueue();
    final b = shared.listen(profile.add);
    await pumpEventQueue();
    expect(profile, [1], reason: 'the late listener sees the current data at once');
    source.add(2);
    await pumpEventQueue();
    expect(board, [1, 2]);
    expect(profile, [1, 2]);
    await a.cancel();
    await b.cancel();
    expect(source.hasListener, isFalse, reason: 'stops listening when no one is left');
    await source.close();
  });
}
