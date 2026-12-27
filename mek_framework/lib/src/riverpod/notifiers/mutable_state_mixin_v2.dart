// import 'package:flutter/foundation.dart';
// import 'package:flutter/widgets.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:mek/mek.dart';
// import 'package:mek/src/riverpod/notifiers/mutation_controller_v2.dart';
//
// @immutable
// class const MutationKeyBase<T extends Object>();
//
// class MutationKey<T extends Object>() implements MutationKeyBase<T> {
//   MutationKeyBase<T> call(T? arg) => arg != null ? _MutationArgKey(this, arg) : this;
// }
//
// class const _MutationArgKey<T extends Object>(final MutationKey<T> parent, final T arg)
//     implements MutationKeyBase<T> {
//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is _MutationArgKey &&
//           runtimeType == other.runtimeType &&
//           parent == other.parent &&
//           arg == other.arg;
//
//   @override
//   int get hashCode => Object.hash(T, parent, arg);
// }
//
// mixin MutableStateMixinV2<T extends StatefulWidget> on State<T> {
//   ModalRoute<dynamic>? _route;
//   late final _PopEntry _popEntry;
//
//   var _mutators = <MutationController<Object?>>{};
//
//   late final _controller = ValueNotifier(_mutators.any((e) => e.value.isPending));
//
//   @optionalTypeArgs
//   MutationController<R> mutation<R>(MutationKeyBase<Object?> key) {
//     final controller = MutationScope.containerOf(context).getController<R>(key);
//     _mutators.add(controller);
//     return controller;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _popEntry = _PopEntry(_controller);
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//
//     final ModalRoute<dynamic>? nextRoute = ModalRoute.of(context);
//     if (nextRoute != _route) {
//       _route?.unregisterPopEntry(_popEntry);
//       _route = nextRoute;
//       _route?.registerPopEntry(_popEntry);
//     }
//   }
//
//   @override
//   void dispose() {
//     _route?.unregisterPopEntry(_popEntry);
//     for (final mutator in _mutators.values) {
//       mutator.dispose();
//     }
//     _mutators = const {};
//     _controller.dispose();
//     super.dispose();
//   }
//
//   // ProviderContainer _readContainer() => ProviderScope.containerOf(context, listen: false);
// }
//
// class _PopEntry(final ValueNotifier<bool> _controller)
//     extends PopEntry<dynamic>
//     implements ValueListenable<bool> {
//   @override
//   ValueListenable<bool> get canPopNotifier => this;
//
//   @override
//   bool get value => _controller.value;
//
//   @override
//   void addListener(VoidCallback listener) => _controller.addListener(listener);
//
//   @override
//   void removeListener(VoidCallback listener) => _controller.removeListener(listener);
// }
//
// class _MutationElement({required final VoidCallback onRemoveAllListeners}) {
//   final notifier = ValueNotifier(false);
//   var _controllers = <Type, MutationControllerV2<Object?>>{};
//
//   MutationController<R> getController<R>(ProviderContainer container) {
//     final controller = _controllers.putIfAbsent(R, () {
//       return MutationControllerV2(() => container, notifier, () {
//         _controllers.remove(R)?.dispose();
//         if (_controllers.isEmpty) onRemoveAllListeners();
//       });
//     });
//     return controller as MutationController<R>;
//   }
//
//   void dispose() {
//     for (final controller in _controllers.values) {
//       controller.dispose();
//     }
//     _controllers = const {};
//     notifier.dispose();
//   }
// }
//
// class MutationContainer(final ProviderContainer _container) {
//   var _mounted = true;
//   var _pendingCount = 0;
//   final _notifier = ValueNotifier<bool>(false);
//   var _elements = <MutationKeyBase<Object?>, _MutationElement>{};
//
//   ValueNotifier<bool> getNotifier(MutationKeyBase<Object?> key) {
//     if (!_mounted) throw StateError('Not mounted');
//     return _getElement(key).notifier;
//   }
//
//   MutationController<R> getController<R>(MutationKeyBase<Object?> key) {
//     if (!_mounted) throw StateError('Not mounted');
//     return _getElement(key).getController(_container);
//   }
//
//   _MutationElement _getElement(MutationKeyBase<Object?> key) {
//     if (!_mounted) throw StateError('Not mounted');
//     return _elements.putIfAbsent(key, () {
//       return _MutationElement(onRemoveAllListeners: () => _elements.remove(key)?.dispose())
//         ..notifier.listenValue((isPending) {
//           _pendingCount = isPending ? 1 : -1;
//           _notifier.value = _pendingCount > 0;
//         });
//     });
//   }
//
//   void dispose() {
//     _mounted = false;
//     for (final notifier in _elements.values) {
//       notifier.dispose();
//     }
//     _elements = const {};
//   }
// }
//
// class MutationScope extends StatefulWidget {
//   final Widget child;
//
//   const new({super.key, required this.child});
//
//   static MutationContainer containerOf(BuildContext context) {
//     final result = context.findAncestorStateOfType<_MutationScopeState>();
//     assert(result != null, 'No _MutationScope found in context');
//     return result!._container!;
//   }
//
//   @override
//   State<MutationScope> createState() => _MutationScopeState();
// }
//
// class _MutationScopeState extends State<MutationScope> {
//   ProviderContainer? _providerContainer;
//   MutationContainer? _container;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final providerContainer = ProviderScope.containerOf(context);
//     if (_providerContainer != providerContainer) {
//       _container?.dispose();
//       _container = MutationContainer(providerContainer);
//       _providerContainer = providerContainer;
//     }
//   }
//
//   @override
//   void dispose() {
//     _container?.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) => widget.child;
// }
//
// class _MutationNotifier extends ValueNotifier<bool> {
//   final VoidCallback onRemoveAllListeners;
//
//   new({required this.onRemoveAllListeners}) : super(false);
//
//   @override
//   void removeListener(VoidCallback listener) {
//     super.removeListener(listener);
//     if (!hasListeners) onRemoveAllListeners();
//   }
// }
