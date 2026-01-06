import 'package:eam/core/localization/app_localizations.dart' show AppLocalizations;
import 'package:flutter/cupertino.dart';

/// Shorthand for [AppLocalizations.of(context)!]
extension Localization on BuildContext {
  AppLocalizations get local => AppLocalizations.of(this)!;
}
