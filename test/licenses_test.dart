import 'dart:io';

import 'package:bilge/app_info.dart';
import 'package:bilge/core/store.dart';
import 'package:bilge/l10n/l10n.dart';
import 'package:bilge/main.dart';
import 'package:bilge/mascot/mascot_art.dart';
import 'package:bilge/mascot/mascot_view.dart';
import 'package:bilge/ui/sfx.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    MascotView.animate = false;
    Sfx.enabled = false;
  });

  tearDown(() => L.code = 'tr');

  test('appVersion pubspec.yaml sürümüyle (+ öncesi) eşleşir', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(r'^version:\s*([^+\s]+)', multiLine: true).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(appVersion, match!.group(1));
  });

  test('LicenseRegistry içinde Nunito ve Yedi Bilge kayıtları bulunur', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerAppLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    final nunito = entries.where((e) => e.packages.contains('Nunito')).toList();
    final bilge = entries.where((e) => e.packages.contains('Yedi Bilge')).toList();

    expect(nunito, isNotEmpty);
    expect(nunito.first.paragraphs.map((p) => p.text).join('\n'), contains('SIL OPEN FONT LICENSE'));
    expect(bilge, isNotEmpty);
    expect(bilge.first.paragraphs.map((p) => p.text).join('\n'), contains('GNU GENERAL PUBLIC LICENSE'));
  });

  test('Linux gömülü lisansları yalnızca Linux ve mevcut klasör için eklenir', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final docDir = Directory('linux/packaging/licenses');

    final linuxEntries = await collectAppLicenses(isLinux: true, linuxDocDir: docDir).toList();
    final linuxPackages = linuxEntries.expand((e) => e.packages).toSet();
    expect(linuxPackages, containsAll(['Nunito', 'Yedi Bilge', 'Piper', 'piper-phonemize', 'onnxruntime', 'espeak-ng']));

    final androidEntries = await collectAppLicenses(isLinux: false, linuxDocDir: docDir).toList();
    final androidPackages = androidEntries.expand((e) => e.packages).toSet();
    expect(androidPackages, containsAll(['Nunito', 'Yedi Bilge']));
    expect(androidPackages, isNot(contains('Piper')));
    expect(androidPackages, isNot(contains('piper-phonemize')));
    expect(androidPackages, isNot(contains('onnxruntime')));
    expect(androidPackages, isNot(contains('espeak-ng')));

    final missingDirEntries = await collectAppLicenses(
      isLinux: true,
      linuxDocDir: Directory('linux/packaging/nonexistent_doc_dir'),
    ).toList();
    expect(missingDirEntries.expand((e) => e.packages).toSet(), {'Nunito', 'Yedi Bilge'});
  });

  testWidgets('Profil ekranındaki Lisanslar bağlantısı LicensePage açar', (tester) async {
    registerAppLicenses();
    final state = AppState(MemoryStorage());
    await state.load();
    state
      ..settings.lang = 'tr'
      ..companion = MascotId.tarcin;

    await tester.pumpWidget(BilgeApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text(t('nav.profile')));
    await tester.pump(const Duration(milliseconds: 400));

    final btn = find.byKey(const ValueKey('profile-licenses-btn'));
    await tester.scrollUntilVisible(btn, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Yedi Bilge $appVersion'), findsOneWidget);
    expect(find.text(t('profile.licenses')), findsOneWidget);

    await tester.tap(btn);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.text('Yedi Bilge'), findsAtLeastNWidgets(1));
    expect(find.text(appVersion), findsOneWidget);
    expect(find.text(t('profile.legalese')), findsOneWidget);
  });

  testWidgets('Profil dar yükseklikte (892x412) Lisanslar satırı dahil taşmaz', (tester) async {
    tester.view
      ..physicalSize = const Size(892, 412)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    registerAppLicenses();
    final state = AppState(MemoryStorage());
    await state.load();
    state
      ..settings.lang = 'en'
      ..companion = MascotId.tarcin;

    await tester.pumpWidget(BilgeApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text(t('nav.profile')));
    await tester.pump(const Duration(milliseconds: 400));

    final btn = find.byKey(const ValueKey('profile-licenses-btn'));
    await tester.scrollUntilVisible(btn, 250, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    expect(find.text('Yedi Bilge $appVersion'), findsOneWidget);
    expect(find.text('Licenses'), findsOneWidget);
  });
}
