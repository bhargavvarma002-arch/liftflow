import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void registerThirdPartyLicenses() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'third_party/licenses/roboto.txt',
    );
    yield LicenseEntryWithLineBreaks(const ['Roboto'], license);
  });
}
