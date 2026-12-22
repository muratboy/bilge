// Uygulama simgesi: yedi maskotun alttan (açık kitaptan) aydınlanan siluet sahnesi (icon_art.dart).
// Maskotlardan birinin çizimi değişirse simge şu komutla yeniden yazılır:
//
//   BILGE_ICON=1 flutter test test/icon_test.dart
//
// Komut android/app/src/main/res/mipmap-*/ içindeki ic_launcher_foreground.png (uyarlanabilir simgenin ön katmanı,
// Android 8+) ve ic_launcher.png (Android 7 için hazır yuvarlak simge) ile 512×512 mağaza ve Linux simgelerini
// yazar. Ortam değişkeni yokken test yalnızca bu dosyaların yerinde ve doğru boyda olduğunu denetler.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'icon_art.dart';

const _res = 'android/app/src/main/res';

/// Yoğunluk klasörü → dp başına piksel.
const _densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

/// Simgenin zemini (values/ic_launcher_background.xml ile aynı olmalı): sahnenin kenar rengi.
const _background = Color(0xFF0A0322);

// Uyarlanabilir simgenin tuvali 108 dp'dir; başlatıcı bunun ortasındaki 72 dp'yi kendi maskesiyle (daire, yumuşak
// kare…) gösterir ve her maskede görünen "güvenli alan" ortadaki 66 dp'lik dairedir.
const _canvas = 108.0, _viewport = 72.0;
const _sceneSize = 1024.0;

Future<ui.Image> _renderMaster() async {
  final recorder = ui.PictureRecorder();
  paintIconScene(Canvas(recorder));
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(_sceneSize.round(), _sceneSize.round());
  } finally {
    picture.dispose();
  }
}

/// Ön katman (108 dp tuval): sahnenin tamamı.
ui.Picture _foreground(ui.Image master, double px) {
  final recorder = ui.PictureRecorder();
  final side = _canvas * px;
  Canvas(recorder).drawImageRect(
    master,
    const Rect.fromLTWH(0, 0, _sceneSize, _sceneSize),
    Rect.fromLTWH(0, 0, side, side),
    Paint()..filterQuality = FilterQuality.high,
  );
  return recorder.endRecording();
}

/// Hazır yuvarlak simge (48 dp veya 512×512): daire içinde, uyarlanabilir simgenin görünen alanıyla (ortadaki
/// 72/108) aynı kadraj, köşeler saydam.
ui.Picture _legacy(ui.Image master, double px) {
  const size = 48.0, disc = 44.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final circle = Path()..addOval(Rect.fromCircle(center: Offset(size / 2 * px, size / 2 * px), radius: disc / 2 * px));
  canvas.drawPath(circle, Paint()..color = _background);
  canvas.clipPath(circle);
  final srcSide = _sceneSize * (_viewport / _canvas);
  final src = Rect.fromCenter(center: const Offset(_sceneSize / 2, _sceneSize / 2), width: srcSide, height: srcSide);
  final dst = Rect.fromCircle(center: Offset(size / 2 * px, size / 2 * px), radius: disc / 2 * px);
  canvas.drawImageRect(master, src, dst, Paint()..filterQuality = FilterQuality.high);
  return recorder.endRecording();
}

Future<Uint8List> _encodePng(ui.Picture picture, int side) async {
  final image = await picture.toImage(side, side);
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

/// PNG dosyasının başlığındaki genişlik ve yükseklik.
(int, int) _pngSize(File file) {
  final head = ByteData.sublistView(file.readAsBytesSync(), 0, 24);
  return (head.getUint32(16), head.getUint32(20));
}

void main() {
  testWidgets('simge dosyalarını yedi maskotlu siluet sahnesinden yeniden üretir (BILGE_ICON=1 ile)', (tester) async {
    if (Platform.environment['BILGE_ICON'] == null) return;
    await tester.runAsync(() async {
      final master = await _renderMaster();
      try {
        for (final MapEntry(key: name, value: px) in _densities.entries) {
          for (final (file, picture, dp) in [
            ('ic_launcher_foreground.png', _foreground(master, px), _canvas),
            ('ic_launcher.png', _legacy(master, px), 48.0),
          ]) {
            final data = await _encodePng(picture, (dp * px).round());
            File('$_res/mipmap-$name/$file').writeAsBytesSync(data);
          }
        }
        const px = 512.0 / 48.0;
        final data = await _encodePng(_legacy(master, px), 512);
        for (final path in ['fastlane/metadata/android/en-US/images/icon.png', 'linux/packaging/io.github.muratboy.bilge.png']) {
          final file = File(path);
          file.parent.createSync(recursive: true);
          file.writeAsBytesSync(data);
        }
      } finally {
        master.dispose();
      }
    });
  });

  test('simge dosyaları yerinde ve doğru boyda', () {
    for (final MapEntry(key: name, value: px) in _densities.entries) {
      expect(_pngSize(File('$_res/mipmap-$name/ic_launcher_foreground.png')), ((_canvas * px).round(), (_canvas * px).round()), reason: name);
      expect(_pngSize(File('$_res/mipmap-$name/ic_launcher.png')), ((48 * px).round(), (48 * px).round()), reason: name);
    }
    final storeIcon = File('fastlane/metadata/android/en-US/images/icon.png');
    if (storeIcon.existsSync()) {
      expect(_pngSize(storeIcon), (512, 512), reason: 'mağaza simgesi 512x512 olmalı');
    }
    final linuxIcon = File('linux/packaging/io.github.muratboy.bilge.png');
    expect(linuxIcon.existsSync(), isTrue, reason: 'Linux masaüstü simgesi yerinde olmalı');
    expect(_pngSize(linuxIcon), (512, 512), reason: 'Linux masaüstü simgesi 512x512 olmalı');
    final adaptive = File('$_res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    expect(adaptive, contains('@mipmap/ic_launcher_foreground'));
    expect(adaptive, contains('@color/ic_launcher_background'));
    final hex = _background.toARGB32().toRadixString(16).substring(2).toUpperCase();
    expect(File('$_res/values/ic_launcher_background.xml').readAsStringSync().toUpperCase(), contains('#$hex'), reason: 'zemin rengi üreticideki renkle aynı olmalı');
    expect(File('$_res/drawable/ic_launcher_foreground.xml').existsSync(), isFalse, reason: 'eski düz çizimli tilki simgesi kalmamalı');
  });

  test('simge sahnesi hatasız çizilir', () {
    final recorder = ui.PictureRecorder();
    paintIconScene(Canvas(recorder));
    recorder.endRecording().dispose();
  });
}
