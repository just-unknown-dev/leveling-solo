import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/bootstrap/app_bootstrapper.dart';
import 'app/router/launch_location.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LaunchLocation.capture();
  _registerFontLicenses();
  runApp(const AppBootstrapper());
}

/// Adds the bundled fonts' OFL licences to the app's licence page.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('DM Sans', 'OFL-DMSans.txt'),
      ('Space Grotesk', 'OFL-SpaceGrotesk.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/fonts/$file');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}
