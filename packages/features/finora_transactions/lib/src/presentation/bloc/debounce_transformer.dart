import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Waits [duration] of silence before handling an event, then handles it
/// restartably: a newer event cancels an in-flight handler. Built for search
/// fields, where every keystroke would otherwise fire a request.
EventTransformer<E> debounceRestartable<E>(Duration duration) =>
    (events, mapper) =>
        restartable<E>()(events.transform(_Debounce(duration)), mapper);

final class _Debounce<E> extends StreamTransformerBase<E, E> {
  const _Debounce(this.duration);

  final Duration duration;

  @override
  Stream<E> bind(Stream<E> stream) {
    late final StreamController<E> controller;
    Timer? timer;
    StreamSubscription<E>? subscription;
    controller = StreamController<E>(
      onListen: () {
        subscription = stream.listen(
          (event) {
            timer?.cancel();
            timer = Timer(duration, () => controller.add(event));
          },
          onError: controller.addError,
          onDone: () {
            timer?.cancel();
            unawaited(controller.close());
          },
        );
      },
      onPause: () => subscription?.pause(),
      onResume: () => subscription?.resume(),
      onCancel: () {
        timer?.cancel();
        return subscription?.cancel() ?? Future<void>.value();
      },
    );
    return controller.stream;
  }
}
