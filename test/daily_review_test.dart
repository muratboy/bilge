import 'dart:io';
import 'dart:math' as math;

import 'package:bilge/app_scope.dart';
import 'package:bilge/core/schema.dart';
import 'package:bilge/core/store.dart';
import 'package:bilge/core/text_utils.dart';
import 'package:bilge/l10n/l10n.dart';
import 'package:bilge/lesson/exercises.dart';
import 'package:bilge/mascot/mascot_art.dart';
import 'package:bilge/mascot/mascot_view.dart';
import 'package:bilge/screens/home.dart';
import 'package:bilge/ui/sfx.dart';
import 'package:bilge/ui/theme.dart';
import 'package:bilge/ui/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Course _makeCourse(String id, String title, int questions, {bool withCard = false}) => Course(
      id: id,
      title: title,
      units: [
        Unit(
          id: 'u1',
          title: 'Ünite 1',
          lessons: [
            Lesson(
              id: 'u1/l1',
              title: 'Ders 1',
              exercises: [
                for (var i = 0; i < questions; i++)
                  Exercise({
                    'type': 'choice',
                    'question': '$id soru $i',
                    'answer': '$id doğru $i',
                    'distractors': ['$id yanlış $i'],
                  }),
                if (withCard)
                  Exercise({
                    'type': 'flashcard',
                    'front': '$id kart ön',
                    'back': '$id kart arka',
                  }),
              ],
            ),
          ],
        ),
      ],
    );

Finder _label(String key, [Map<String, Object?> args = const {}]) => find.text(upper(t(key, args)));

Finder _rich(String text) {
  final md = find.byWidgetPredicate((w) => w is MdInline && w.text == text);
  return md.evaluate().isNotEmpty ? md : find.text(text, findRichText: true);
}

Future<void> _tap(WidgetTester tester, Finder finder, {int wait = 450}) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await tester.pump(Duration(milliseconds: wait));
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _answerCurrent(WidgetTester tester, {bool wrong = false}) async {
  final view = tester.widget<ExerciseView>(find.byType(ExerciseView));
  final ex = view.exercise;
  if (ex.type == 'flashcard') {
    await _tap(tester, _rich(ex.text('front')));
    await _tap(tester, _label(wrong ? 'lesson.again' : 'lesson.knew'));
    return;
  }
  await _tap(tester, _rich(wrong ? ex.list('distractors').first : ex.text('answer')), wait: 150);
  await _tap(tester, _label('lesson.check'));
  await _tap(tester, _label('common.continue'));
}

void main() {
  setUp(() {
    MascotView.animate = false;
    Sfx.enabled = false;
    L.code = 'tr';
  });

  testWidgets('günün tekrarında yarıda çıkılınca doğru ve yanlış cevaplar korunur, bekleyen sayı düşer', (tester) async {
    final now = DateTime(2026, 12, 21, 14);
    final storage = MemoryStorage();
    final state = AppState(storage, clock: () => now, random: math.Random(7));
    await state.load();
    state.companion = MascotId.puhu;
    state.putCourse(_makeCourse('c1', 'Kurs 1', 4, withCard: true));
    state.putCourse(_makeCourse('c2', 'Kurs 2', 3));

    final dueDate = addDays(state.today, -1);
    for (var i = 0; i < 5; i++) {
      state.progressOf('c1').memory['u1/l1#$i'] = (box: 1, due: dueDate);
    }
    for (var i = 0; i < 3; i++) {
      state.progressOf('c2').memory['u1/l1#$i'] = (box: 2, due: dueDate);
    }
    state.commit();
    await tester.pump();
    final courseWritesBefore = storage.courseWrites;

    expect(state.dueTotal, 8);

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: buildTheme(Palette.light),
          home: Scaffold(body: LearnScreen(onOpenCourses: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byKey(const ValueKey('review-pill')), matching: find.text('8')), findsOneWidget);

    await _tap(tester, find.byKey(const ValueKey('review-pill')));
    expect(find.byType(ExerciseView), findsOneWidget);

    // 3 soru/kart doğru, 1 soru yanlış cevaplanır; ardından seans bitirilmeden çıkılır
    String currentTag() {
      final ex = tester.widget<ExerciseView>(find.byType(ExerciseView)).exercise;
      return ex.type == 'flashcard' ? ex.text('front') : ex.text('question');
    }

    final answeredRight = <String>[];
    String? answeredWrong;

    for (var step = 0; step < 4; step++) {
      final tag = currentTag();
      final isWrong = answeredWrong == null && !tag.contains('kart') && step >= 2;
      await _answerCurrent(tester, wrong: isWrong);
      if (isWrong) {
        answeredWrong = tag;
      } else {
        answeredRight.add(tag);
      }
    }
    expect(answeredRight.length, 3);
    expect(answeredWrong, isNotNull);

    // Yarıda çık (X -> Çık)
    await _tap(tester, find.byIcon(Icons.close_rounded));
    await _tap(tester, _label('lesson.leave'));

    final expectedLeft = 8 - answeredRight.length;
    expect(state.dueTotal, expectedLeft);
    expect(find.descendant(of: find.byKey(const ValueKey('review-pill')), matching: find.text('$expectedLeft')), findsOneWidget);
    expect(storage.courseWrites, courseWritesBefore, reason: 'tekrar kaydı kurs dosyasını yeniden yazmamalı');
    expect(state.profile.spacedSessions, 0, reason: 'yarıda çıkan seans tamamlanmış sayılmaz');

    if (answeredWrong != null) {
      final parts = answeredWrong.split(' ');
      final cId = parts.first;
      final qIdx = parts.last;
      final key = 'u1/l1#$qIdx';
      expect(state.progressOf(cId).memory[key], (box: 0, due: state.today));
      expect(state.progressOf(cId).mistakes[key], 1);
    }

    // Uygulama kapanıp yeniden açıldığında aynı kayıt korunmalı
    final reloaded = AppState(storage, clock: () => now, random: math.Random(7));
    await reloaded.load();
    expect(reloaded.dueTotal, expectedLeft);
    for (final tag in answeredRight) {
      final cId = tag.split(' ').first;
      final key = tag.contains('kart') ? 'u1/l1#4' : 'u1/l1#${tag.split(' ').last}';
      final mem = reloaded.progressOf(cId).memory[key]!;
      expect(mem.due.compareTo(reloaded.today), greaterThan(0), reason: 'doğru bilinen soru bugünün tekrarından düşmüş olmalı');
    }
    if (answeredWrong != null) {
      final parts = answeredWrong.split(' ');
      final cId = parts.first;
      final key = 'u1/l1#${parts.last}';
      expect(reloaded.progressOf(cId).memory[key], (box: 0, due: reloaded.today));
      expect(reloaded.progressOf(cId).mistakes[key], 1);
    }
  });

  testWidgets('günün tekrarı normal bitince güncelleme iki kez uygulanmaz ve yanlış-sonra-doğru kuralı korunur', (tester) async {
    final now = DateTime(2026, 12, 21, 14);
    final storage = MemoryStorage();
    final state = AppState(storage, clock: () => now, random: math.Random(3));
    await state.load();
    state.companion = MascotId.puhu;
    state.putCourse(_makeCourse('c1', 'Kurs 1', 3, withCard: true));

    final dueDate = addDays(state.today, -1);
    // 3 soru + 1 ezber kartı, hepsi kutu 1'de ve vadesi gelmiş
    for (var i = 0; i < 4; i++) {
      state.progressOf('c1').memory['u1/l1#$i'] = (box: 1, due: dueDate);
    }
    state.progressOf('c1').mistakes['u1/l1#0'] = 2;
    state.commit();

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          theme: buildTheme(Palette.light),
          home: Scaffold(body: LearnScreen(onOpenCourses: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await _tap(tester, find.byKey(const ValueKey('review-pill')));

    String? wrongKey;
    final rightKeys = <String>{};

    // İlk turda 1 normal soruyu yanlış yap, diğerlerini doğru yap; yeniden sorulunca doğru yap
    var firstChoiceMissed = false;
    while (find.byType(ExerciseView).evaluate().isNotEmpty) {
      final ex = tester.widget<ExerciseView>(find.byType(ExerciseView)).exercise;
      final key = ex.type == 'flashcard' ? 'u1/l1#3' : 'u1/l1#${ex.text('question').split(' ').last}';
      if (ex.type == 'choice' && !firstChoiceMissed) {
        firstChoiceMissed = true;
        wrongKey = key;
        await _answerCurrent(tester, wrong: true);
      } else {
        if (key != wrongKey) rightKeys.add(key);
        await _answerCurrent(tester, wrong: false);
      }
    }

    // Bitiş ekranı geldi
    expect(find.text(t('finish.daily')), findsOneWidget);
    expect(find.text(t('finish.dailyMore', {'n': 1})), findsOneWidget);
    await _tap(tester, _label('common.continue'));

    // Doğru bilinenlerin kutusu tam 1 adım ilerlemeli (1 -> 2, 3 gün sonra), 2 kez ilerlememeli
    final prog = state.progressOf('c1');
    expect(rightKeys.length, 3);
    for (final k in rightKeys) {
      expect(prog.memory[k], (box: 2, due: addDays(state.today, reviewDays[2])), reason: '$k yalnızca bir kez ilerlemeli');
    }
    // Yanlış yapılıp aynı seansta sonradan doğru bilinen soru kutu 0 / bugün kalmalı, yanlış sayacı yalnızca 1 artmalı
    expect(wrongKey, isNotNull);
    expect(prog.memory[wrongKey!], (box: 0, due: state.today));
    final expectedMistakes = wrongKey == 'u1/l1#0' ? 3 : 1;
    expect(prog.mistakes[wrongKey], expectedMistakes);
    if (rightKeys.contains('u1/l1#0')) {
      expect(prog.mistakes.containsKey('u1/l1#0'), isFalse);
    }

    expect(state.dueTotal, 1);
    expect(state.profile.spacedSessions, 1);
    expect(state.profile.lessonsDone, 1);
    expect(state.profile.xp, greaterThan(0));
  });

  test('FileStorage ile anlık tekrar kaydı diskten yeniden yüklemede korunur', () async {
    final dir = await Directory.systemTemp.createTemp('bilge_daily_review_test_');
    addTearDown(() => dir.delete(recursive: true));

    final now = DateTime(2026, 12, 21, 14);
    final storage = FileStorage(() async => dir);
    final s = AppState(storage, clock: () => now);
    await s.load();
    s.putCourse(_makeCourse('c1', 'Kurs 1', 3));
    for (var i = 0; i < 3; i++) {
      s.progressOf('c1').memory['u1/l1#$i'] = (box: 1, due: s.today);
    }
    s.commit();

    s.recordReviewAnswer('c1', 'u1/l1#0', correct: true);
    s.recordReviewAnswer('c1', 'u1/l1#1', correct: false);
    // Kuyruktaki asenkron dosya yazımının bitmesini bekle
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final reloaded = AppState(FileStorage(() async => dir), clock: () => now);
    await reloaded.load();
    expect(reloaded.dueTotal, 2);
    expect(reloaded.progressOf('c1').memory['u1/l1#0'], (box: 2, due: addDays(reloaded.today, reviewDays[2])));
    expect(reloaded.progressOf('c1').memory['u1/l1#1'], (box: 0, due: reloaded.today));
    expect(reloaded.progressOf('c1').mistakes['u1/l1#1'], 1);
  });
}
