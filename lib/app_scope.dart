import 'package:flutter/widgets.dart';

import 'services/repository.dart';
import 'services/voice.dart';

/// Gives every screen access to the data ([Repository]) and the teacher's
/// voice ([Voice]). Screens that call [AppScope.of] rebuild when data changes.
class AppScope extends InheritedNotifier<Repository> {
  final Voice voice;

  const AppScope({
    super.key,
    required Repository repo,
    required this.voice,
    required super.child,
  }) : super(notifier: repo);

  static Repository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read without subscribing to changes (for use in callbacks).
  static Repository read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static Voice voiceOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.voice;
}
