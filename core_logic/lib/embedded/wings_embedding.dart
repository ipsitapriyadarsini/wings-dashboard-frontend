import 'package:flutter/widgets.dart';

/// Whether the dashboard runs inside another app, and how to leave it. Set by
/// [WingsDashboardModule] while it is open.
class WingsEmbedding {
  WingsEmbedding._();

  /// Goes back to the host app; null when the dashboard runs on its own.
  static VoidCallback? onExit;

  static bool get isEmbedded => onExit != null;
}
