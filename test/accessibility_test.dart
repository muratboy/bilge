import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:bilge/app_scope.dart';
import 'package:bilge/core/schema.dart';
import 'package:bilge/core/store.dart';
import 'package:bilge/core/text_utils.dart' show addDays;
import 'package:bilge/l10n/l10n.dart';
import 'package:bilge/lesson/lesson_screen.dart';
import 'package:bilge/main.dart';
import 'package:bilge/mascot/mascot_art.dart';
import 'package:bilge/mascot/mascot_view.dart';
import 'package:bilge/screens/manage.dart';
import 'package:bilge/ui/sfx.dart';
import 'package:bilge/ui/theme.dart';
import 'package:bilge/ui/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppState> _makeState({String lang = 'tr', bool withData = true}) async {
  final state = AppState(MemoryStorage(), clock: () => DateTime(2026, 11, 20, 12));
  await state.load();
  state
    ..settings.lang = lang
    ..companion = MascotId.tarcin;
  if (withData) {
    final sample = parseCourse(File('assets/courses/gunes-sistemi.bilge.json').readAsStringSync()).course!;
    state.putCourse(sample);
    final today = state.today;
    state.profile
      ..xp = 120
      ..totalXp = 120
      ..xpByDay[today] = 40
      ..xpByDay[addDays(today, -2)] = 30
      ..xpByDay[addDays(today, -10)] = 50;
    state.progressOf(sample.id).mistakes['u1/l1#1'] = 2;
  }
  return state;
}

Course _questionCourse() => parseCourse(
      '{"id":"erisim","title":"Erişim Kursu","units":[{"id":"u1","title":"Ünite 1","lessons":[{"id":"l1","title":"Ders 1","exercises":['
      '{"type":"choice","question":"Güneş sisteminin en büyük gezegeni hangisidir?","answer":"Jüpiter","distractors":["Mars","Venüs","Merkür"],"explanation":"Jüpiter en büyük gaz devidir.","solution":"1. Gezegenleri karşılaştır.\\n2. Jüpiter en büyüktür."},'
      '{"type":"flashcard","front":"Ön yüz","back":"Arka yüz"}'
      ']}]}]}',
    ).course!;

void main() {
  setUpAll(() {
    MascotView.animate = false;
    Sfx.enabled = false;
  });

  tearDown(() {
    L.code = 'tr';
    debugDefaultTargetPlatformOverride = null;
  });

  group('Bileşen erişilebilirliği', () {
    testWidgets('Segments seçenekleri Semantics, 48dp yükseklik ve büyük yazıda büyüme sağlar', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        var value = 'auto';
        await tester.pumpWidget(
          MaterialApp(
            theme: buildTheme(Palette.light),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: StatefulBuilder(
                  builder: (context, setState) => Segments<String>(
                    value: value,
                    options: const {'auto': 'Otomatik', 'tr': 'Türkçe', 'en': 'English'},
                    onChanged: (v) => setState(() => value = v),
                  ),
                ),
              ),
            ),
          ),
        );

        final normalHeight = tester.getSize(find.byType(Segments<String>)).height;
        expect(normalHeight, greaterThanOrEqualTo(48));
        expect(find.byType(FittedBox), findsNothing);

        final autoNode = tester.getSemantics(find.text('Otomatik'));
        expect(autoNode.label, 'Otomatik');
        expect(autoNode.flagsCollection.isButton, isTrue);
        expect(autoNode.flagsCollection.isSelected, Tristate.isTrue);
        expect(autoNode.flagsCollection.isInMutuallyExclusiveGroup, isTrue);

        final trNode = tester.getSemantics(find.text('Türkçe'));
        expect(trNode.label, 'Türkçe');
        expect(trNode.flagsCollection.isButton, isTrue);
        expect(trNode.flagsCollection.isSelected, Tristate.isFalse);
        expect(trNode.flagsCollection.isInMutuallyExclusiveGroup, isTrue);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.pumpWidget(
          MaterialApp(
            theme: buildTheme(Palette.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child!,
            ),
            home: Scaffold(
              body: SizedBox(
                width: 360,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Segments<String>(
                    value: value,
                    options: const {'auto': 'Otomatik', 'tr': 'Türkçe', 'en': 'English'},
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(Segments<String>)).height, greaterThan(normalHeight));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('TapCard good, bad ve matched durumlarını Semantics ve simge ile bildirir', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        Widget buildCards() => MaterialApp(
              theme: buildTheme(Palette.light),
              home: Scaffold(
                body: Column(
                  children: [
                    TapCard(
                      key: const ValueKey('card-good'),
                      state: CardState.good,
                      onTap: () {},
                      child: const Text('Seçenek A'),
                    ),
                    TapCard(
                      key: const ValueKey('card-bad'),
                      state: CardState.bad,
                      onTap: () {},
                      child: const Text('Seçenek B'),
                    ),
                    TapCard(
                      key: const ValueKey('card-matched'),
                      state: CardState.matched,
                      onTap: () {},
                      child: const Text('Seçenek C'),
                    ),
                  ],
                ),
              ),
            );

        L.code = 'tr';
        await tester.pumpWidget(buildCards());

        expect(tester.getSemantics(find.byKey(const ValueKey('card-good'))).value, 'Doğru');
        expect(tester.getSemantics(find.byKey(const ValueKey('card-bad'))).value, 'Yanlış');
        expect(tester.getSemantics(find.byKey(const ValueKey('card-matched'))).value, 'Eşleşti');
        expect(find.descendant(of: find.byKey(const ValueKey('card-good')), matching: find.byIcon(Icons.check_rounded)), findsOneWidget);
        expect(find.descendant(of: find.byKey(const ValueKey('card-bad')), matching: find.byIcon(Icons.close_rounded)), findsOneWidget);
        expect(find.descendant(of: find.byKey(const ValueKey('card-matched')), matching: find.byIcon(Icons.check_rounded)), findsNothing);

        L.code = 'en';
        await tester.pumpWidget(buildCards());
        expect(tester.getSemantics(find.byKey(const ValueKey('card-good'))).value, 'Correct');
        expect(tester.getSemantics(find.byKey(const ValueKey('card-bad'))).value, 'Wrong');
        expect(tester.getSemantics(find.byKey(const ValueKey('card-matched'))).value, 'Matched');
      } finally {
        handle.dispose();
      }
    });

    testWidgets('Profil ısı haritası tek Semantics özeti verir ve kutuları gizler (TR/EN)', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        for (final lang in ['tr', 'en']) {
          final state = await _makeState(lang: lang);
          await tester.pumpWidget(BilgeApp(state: state));
          await tester.pump(const Duration(milliseconds: 300));

          await tester.tap(find.text(t('nav.profile')));
          await tester.pump(const Duration(milliseconds: 400));

          final heatmap = find.byKey(const ValueKey('heatmap-panel'));
          await tester.scrollUntilVisible(heatmap, 250, scrollable: find.byType(Scrollable).first);
          await tester.pump(const Duration(milliseconds: 200));

          final node = tester.getSemantics(heatmap);
          expect(node.label, t('profile.heatmapSummary', {'days': 3, 'xp': 120}));
          expect(find.descendant(of: heatmap, matching: find.byType(Tooltip)), findsNWidgets(84));
          expect(find.descendant(of: heatmap, matching: find.byType(ExcludeSemantics)), findsWidgets);
        }
      } finally {
        handle.dispose();
      }
    });
  });

  group('Ana ekranlar erişilebilirlik yönergeleri', () {
    testWidgets('Öğren ekranı dokunma hedefi ve etiket yönergelerini geçer', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        tester.view
          ..physicalSize = const Size(412, 892)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final state = await _makeState();
        await tester.pumpWidget(BilgeApp(state: state));
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('Soru içeren ders ekranı ve geri bildirim düğmeleri yönergeleri geçer', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        tester.view
          ..physicalSize = const Size(412, 892)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final state = await _makeState(withData: false);
        final course = _questionCourse();
        state.putCourse(course);
        final node = state.nodes(course).first;

        await tester.pumpWidget(
          AppScope(
            state: state,
            child: MaterialApp(
              theme: buildTheme(Palette.light),
              home: LessonScreen(course: course, node: node),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(find.text('Jüpiter', findRichText: true));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text(upper(t('lesson.check'))));
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        final flagSize = tester.getSize(find.bySemanticsLabel(t('lesson.flag')));
        final editSize = tester.getSize(find.bySemanticsLabel(t('lesson.edit')));
        expect(flagSize.height, greaterThanOrEqualTo(48));
        expect(flagSize.width, greaterThanOrEqualTo(48));
        expect(editSize.height, greaterThanOrEqualTo(48));
        expect(editSize.width, greaterThanOrEqualTo(48));

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('Kurslar ve kart yönetimi ekranları yönergeleri geçer', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        tester.view
          ..physicalSize = const Size(412, 892)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final state = await _makeState();
        await tester.pumpWidget(BilgeApp(state: state));
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text(t('nav.courses')));
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Kartlar ekranındaki düzenleme kalemlerini de sına
        final course = state.currentCourse!;
        await tester.pumpWidget(
          AppScope(
            state: state,
            child: MaterialApp(
              theme: buildTheme(Palette.light),
              home: CardsScreen(courseId: course.id),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Hatalarım sekmesine geç
        await tester.tap(find.textContaining(t('cards.tabMistakes')));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });

    testWidgets('Profil ve ayarlar (Android hatırlatıcı dahil) yönergeleri geçer', (tester) async {
      final handle = tester.ensureSemantics();
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        tester.view
          ..physicalSize = const Size(412, 892)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final state = await _makeState();
        state.settings.reminder = true;

        await tester.pumpWidget(BilgeApp(state: state));
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text(t('nav.profile')));
        await tester.pump(const Duration(milliseconds: 400));

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Ayarlar bölümüne kaydır ve tekrar denetle
        final settingsTitle = find.text(t('profile.settings'));
        await tester.scrollUntilVisible(settingsTitle, 300, scrollable: find.byType(Scrollable).first);
        await tester.pump(const Duration(milliseconds: 300));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Alt kısma (Lisanslar) kaydır ve 48dp yüksekliği denetle
        final licensesBtn = find.byKey(const ValueKey('profile-licenses-btn'));
        await tester.scrollUntilVisible(licensesBtn, 300, scrollable: find.byType(Scrollable).first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.getSize(licensesBtn).height, greaterThanOrEqualTo(48));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        debugDefaultTargetPlatformOverride = null;
        handle.dispose();
      }
    });
  });

  group('Metin kontrastı (açık ve koyu tema)', () {
    // Düğme renkleri kısa bir canlandırmayla değişir; ölçümden önce bitsin
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
    }

    void phone(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(412, 892)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    for (final dark in [false, true]) {
      final name = dark ? 'koyu' : 'açık';
      final palette = dark ? Palette.night : Palette.light;

      testWidgets('Öğren, Kurslar ve Profil metin kontrastı yönergesini geçer ($name tema)', (tester) async {
        final handle = tester.ensureSemantics();
        try {
          phone(tester);
          final state = await _makeState();
          state.settings.theme = dark ? 'dark' : 'light';
          await tester.pumpWidget(BilgeApp(state: state));
          await settle(tester);
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await tester.tap(find.text(t('nav.courses')));
          await settle(tester);
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await tester.tap(find.text(t('nav.profile')));
          await settle(tester);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          for (final target in [find.text(t('profile.settings')), find.byKey(const ValueKey('profile-licenses-btn'))]) {
            await tester.scrollUntilVisible(target, 300, scrollable: find.byType(Scrollable).first);
            await settle(tester);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
        } finally {
          handle.dispose();
        }
      });

      for (final correct in [true, false]) {
        testWidgets('Ders ve ${correct ? 'doğru' : 'yanlış'} cevap geri bildirimi metin kontrastı yönergesini geçer ($name tema)', (tester) async {
          final handle = tester.ensureSemantics();
          try {
            phone(tester);
            final state = await _makeState(withData: false);
            final course = _questionCourse();
            state.putCourse(course);
            await tester.pumpWidget(
              AppScope(
                state: state,
                child: MaterialApp(theme: buildTheme(palette), home: LessonScreen(course: course, node: state.nodes(course).first)),
              ),
            );
            await settle(tester);
            await expectLater(tester, meetsGuideline(textContrastGuideline));

            await tester.tap(find.text(correct ? 'Jüpiter' : 'Mars', findRichText: true));
            await settle(tester);
            await expectLater(tester, meetsGuideline(textContrastGuideline));

            await tester.tap(find.text(upper(t('lesson.check'))));
            await settle(tester);
            expect(tester.takeException(), isNull);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          } finally {
            handle.dispose();
          }
        });
      }

      testWidgets('Kartlar ekranı metin kontrastı yönergesini geçer ($name tema)', (tester) async {
        final handle = tester.ensureSemantics();
        try {
          phone(tester);
          final state = await _makeState();
          await tester.pumpWidget(
            AppScope(
              state: state,
              child: MaterialApp(theme: buildTheme(palette), home: CardsScreen(courseId: state.currentCourse!.id)),
            ),
          );
          await settle(tester);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        } finally {
          handle.dispose();
        }
      });
    }

    test('readable vurgu rengini en zor zemine karşı okunur kılar, okunur rengi değiştirmez', () {
      for (final p in [Palette.light, Palette.night]) {
        for (final c in [...Palette.unitColors, Palette.fire, Palette.gold, Palette.blue, p.good, p.bad, p.primary, p.ink3]) {
          expect(Palette.contrast(p.readable(c), p.surface2), greaterThanOrEqualTo(4.5), reason: '$c (${p.dark ? 'koyu' : 'açık'})');
        }
        expect(p.readable(p.ink), p.ink);
      }
      // Beyaz yazı alan dolgular
      for (final c in [...Palette.unitColors, Palette.light.primary, Palette.light.good, Palette.light.bad, Palette.night.primary, Palette.night.good, Palette.night.bad]) {
        expect(Palette.contrast(Colors.white, c), greaterThanOrEqualTo(4.5), reason: '$c');
      }
    });
  });

  group('Büyük yazı (textScaler 2.0) ve dar yükseklik (892x412) taşma testleri', () {
    for (final mode in [
      (name: 'textScaler 2.0', size: const Size(412, 892), scale: 2.0),
      (name: 'dar yükseklik 892x412', size: const Size(892, 412), scale: 1.0),
    ]) {
      testWidgets('Ana sekmeler (Öğren, Kurslar, Profil) taşmaz (${mode.name})', (tester) async {
        tester.view
          ..physicalSize = mode.size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = mode.scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final state = await _makeState();
        await tester.pumpWidget(BilgeApp(state: state));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(t('nav.courses')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        await tester.tap(find.text(t('nav.profile')));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);

        final licensesBtn = find.byKey(const ValueKey('profile-licenses-btn'));
        await tester.scrollUntilVisible(licensesBtn, 250, scrollable: find.byType(Scrollable).first);
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Soru içeren ders ve geri bildirim taşmaz (${mode.name})', (tester) async {
        tester.view
          ..physicalSize = mode.size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = mode.scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final state = await _makeState(withData: false);
        final course = _questionCourse();
        state.putCourse(course);
        final node = state.nodes(course).first;

        await tester.pumpWidget(
          AppScope(
            state: state,
            child: MaterialApp(
              theme: buildTheme(Palette.light),
              home: LessonScreen(course: course, node: node),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Jüpiter', findRichText: true));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text(upper(t('lesson.check'))));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
