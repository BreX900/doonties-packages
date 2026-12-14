import 'package:flutter/widgets.dart';
import 'package:mek/src/form_v2/controls/field_bloc.dart';
import 'package:mek/src/form_v2/validation/validation_error.dart';

class ReactiveFormConfig extends InheritedWidget {
  final String Function(BuildContext context, FieldError error) errorTranslator;

  const ReactiveFormConfig({super.key, required this.errorTranslator, required super.child});

  static ReactiveFormConfig of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<ReactiveFormConfig>();
    if (result != null) return result;

    return ReactiveFormConfig(
      errorTranslator: (context, error) => '$error',
      child: const SizedBox.shrink(),
    );
  }

  static String translateError(BuildContext context, FieldError error) {
    return ReactiveFormConfig.of(context).errorTranslator(context, error);
  }

  @override
  bool updateShouldNotify(ReactiveFormConfig oldWidget) =>
      errorTranslator != oldWidget.errorTranslator;
}

class ReactiveField<T> extends StatefulWidget {
  final FormControl<T> control;
  final String? Function(BuildContext context, FieldError error) errorTranslator;
  final Widget Function(ReactiveFieldState<T> fieldState) builder;

  const new({
    super.key,
    required this.control,
    this.errorTranslator = ReactiveFormConfig.translateError,
    required this.builder,
  });

  @override
  State<ReactiveField> createState() => ReactiveFieldState();
}

class ReactiveFieldState<T> extends State<ReactiveField<T>> {
  late VoidCallback _listenerRemover;
  late FormControlState<T> _state;

  FormControl<T> get control => widget.control;
  FormControlState<T> get state => _state;

  String? get errorText {
    if (_state.error case final error?) return widget.errorTranslator(context, error.first);
    return null;
  }

  void changeValue(T value) => widget.control.changeValue(value);

  @override
  void initState() {
    super.initState();
    _initializeState();
  }

  @override
  void didUpdateWidget(covariant ReactiveField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.control != oldWidget.control) {
      _listenerRemover();
      _initializeState();
    }
  }

  @override
  void dispose() {
    super.dispose();
    _listenerRemover();
  }

  void _initializeState() {
    var isInitialized = false;
    _listenerRemover = widget.control.addListener((state) {
      if (!isInitialized) {
        isInitialized = true;
        _state = state;
        return;
      }

      setState(() => _state = state);
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(this);
}
