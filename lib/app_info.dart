/// Uygulama sürümü ve açık kaynak lisans kayıtları.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Uygulamanın görünen sürümü (`pubspec.yaml` içindeki `+` öncesi değerle eşleşir).
const appVersion = '0.20.0-beta';

bool _licensesRegistered = false;

/// Yazı tipi, uygulama ve (Linux'ta varsa) gömülü bileşen lisanslarını Flutter lisans kayıt defterine ekler.
void registerAppLicenses() {
  if (_licensesRegistered) return;
  _licensesRegistered = true;
  LicenseRegistry.addLicense(collectAppLicenses);
}

Stream<LicenseEntry> collectAppLicenses({bool? isLinux, Directory? linuxDocDir}) async* {
  final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
  yield LicenseEntryWithLineBreaks(const ['Nunito'], ofl);

  final gpl = await rootBundle.loadString('LICENSE');
  yield LicenseEntryWithLineBreaks(const ['Yedi Bilge'], gpl);

  final linux = isLinux ?? (!kIsWeb && Platform.isLinux && defaultTargetPlatform == TargetPlatform.linux);
  if (!linux) return;

  final docDir = linuxDocDir ?? Directory('${File(Platform.resolvedExecutable).parent.path}/../../share/doc/bilge');
  if (!docDir.existsSync()) return;

  final files = docDir
      .listSync()
      .whereType<File>()
      .where((f) {
        final name = f.uri.pathSegments.last;
        return name.startsWith('LICENSE-') && name.endsWith('.txt');
      })
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final pkg = switch (name) {
      'LICENSE-piper.txt' => 'Piper',
      _ => name.substring('LICENSE-'.length, name.length - '.txt'.length),
    };
    try {
      final text = await file.readAsString();
      if (text.trim().isNotEmpty) {
        yield LicenseEntryWithLineBreaks([pkg], text);
      }
    } catch (_) {
      // Okunamayan lisans dosyası sayfayı bozmasın
    }
  }
}
