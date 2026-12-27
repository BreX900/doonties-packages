// import 'dart:async';
//
// import 'package:flutter/foundation.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:mek/mek.dart';
// import 'package:mek/src/notifiers/notifier_mount.dart';
//
// class MutationControllerV2<T> extends ValueNotifier<MutationState<T>>
//     with MutationController<T>, DisposableMixin {
//   final ValueNotifier<bool> _keyIsPendingNotifier;
//   final ProviderContainer Function() _containerReader;
//   final void Function() onRemoveAllListeners;
//
//   MutationControllerV2(this._containerReader, this._keyIsPendingNotifier, this.onRemoveAllListeners)
//     : super(_keyIsPendingNotifier.value ? MutationPending<T>() : MutationIdle<T>()) {
//     _keyIsPendingNotifier.addListener(_onKeyIsPending);
//   }
//
//   @override
//   void removeListener(VoidCallback listener) {
//     super.removeListener(listener);
//     if (!hasListeners) onRemoveAllListeners();
//   }
//
//   @override
//   Future<R> run<R extends T>({
//     required Future<R> Function(MutationRef ref) mutator,
//     required ErrorMutationListenerV2? onError,
//     DataMutationListenerV2<R>? onSuccess,
//     ResultMutationListenerV2<R>? onSettled,
//   }) async {
//     _keyIsPendingNotifier.removeListener(_onKeyIsPending);
//     _keyIsPendingNotifier.value = true;
//     try {
//       return await runWithContainer(
//         container: _containerReader(),
//         mutator: mutator,
//         onError: onError,
//         onSuccess: onSuccess,
//         onSettled: onSettled,
//       );
//     } finally {
//       _keyIsPendingNotifier.value = false;
//       _keyIsPendingNotifier.addListener(_onKeyIsPending);
//     }
//   }
//
//   @override
//   void ensureCanMutate() {
//     if (_keyIsPendingNotifier.value) throw StateError("Can't mutate if parent is mutating!");
//     super.ensureCanMutate();
//   }
//
//   @override
//   void dispose() {
//     _keyIsPendingNotifier.removeListener(_onKeyIsPending);
//     super.dispose();
//   }
//
//   void _onKeyIsPending() {
//     value = _keyIsPendingNotifier.value ? value.toPending() : value.toIdle();
//   }
// }
//
// // class MutationControllerV2<T> with MutationController<T>, Disposable, DisposableMixin {
// //   final ValueNotifier<int> _notifier;
// //   final ProviderContainer Function() _containerReader;
// //   var _listeners = <VoidCallback>[];
// //
// //   new({required this._notifier, required this._containerReader}) {
// //     // Keep alive
// //     _notifier.addListener(_keepAliveListener);
// //   }
// //
// //   @override
// //   MutationState<T> get value => _notifier.value;
// //
// //   @override
// //   set value(MutationState<T> value) => _notifier.value = value;
// //
// //   @override
// //   Future<R> run<R extends T>({
// //     required Future<R> Function(MutationRef ref) mutator,
// //     required ErrorMutationListenerV2? onError,
// //     DataMutationListenerV2<R>? onSuccess,
// //     ResultMutationListenerV2<R>? onSettled,
// //   }) {
// //     return super.runWithContainer(
// //       container: _containerReader(),
// //       mutator: mutator,
// //       onError: onError,
// //       onSuccess: onSuccess,
// //       onSettled: onSettled,
// //     );
// //   }
// //
// //   void _keepAliveListener() {}
// //
// //   @override
// //   void addListener(VoidCallback listener) {
// //     _listeners.add(listener);
// //     _notifier.addListener(listener);
// //   }
// //
// //   @override
// //   void removeListener(VoidCallback listener) {
// //     _listeners.remove(listener);
// //     _notifier.removeListener(listener);
// //   }
// //
// //   @override
// //   void dispose() {
// //     _notifier.removeListener(_keepAliveListener);
// //     _listeners.forEach(_notifier.removeListener);
// //     _listeners = const [];
// //     super.dispose();
// //   }
// // }
