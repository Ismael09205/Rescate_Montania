import 'dart:async';

import 'package:flutter/widgets.dart';

/// Reconstruye su contenido cada [interval], para mantener al día textos
/// como la antigüedad de una posición ("hace 4 min").
class PeriodicBuilder extends StatefulWidget {
  const PeriodicBuilder({
    super.key,
    required this.builder,
    this.interval = const Duration(seconds: 5),
  });

  final WidgetBuilder builder;
  final Duration interval;

  @override
  State<PeriodicBuilder> createState() => _PeriodicBuilderState();
}

class _PeriodicBuilderState extends State<PeriodicBuilder> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.interval, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
