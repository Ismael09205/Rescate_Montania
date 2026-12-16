import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Procesa solo el último evento: al llegar uno nuevo se cancela el anterior.
EventTransformer<E> restartable<E>() => (events, mapper) {
  StreamSubscription<E>? outer;
  StreamSubscription<E>? inner;
  late final StreamController<E> controller;
  controller = StreamController<E>(
    onListen: () {
      outer = events.listen(
        (event) {
          inner?.cancel();
          inner = mapper(event)
              .listen(controller.add, onError: controller.addError);
        },
        onError: controller.addError,
        onDone: controller.close,
      );
    },
    onCancel: () async {
      await inner?.cancel();
      await outer?.cancel();
    },
  );
  return controller.stream;
};
