import 'package:rescate_montania/core/time/clock.dart';

class FakeClock implements Clock {
  FakeClock(this.now);

  DateTime now;

  void advance(Duration d) => now = now.add(d);

  @override
  DateTime nowUtc() => now;
}
