// Uygulama simgesi sahnesi: yedi maskotun açık kitaptan alttan aydınlanan siluet kompozisyonu (1024×1024 tuval).
// Yalnızca uygulamanın kendi vektör maskot çizimlerini (lib/mascot/) kullanır.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bilge/mascot/actions.dart';
import 'package:bilge/mascot/mascot_art.dart';
import 'package:bilge/mascot/pose.dart';
import 'package:bilge/mascot/rig.dart';
import 'package:flutter/rendering.dart';
import 'package:path_parsing/path_parsing.dart';

const _size = 1024.0;
const _center = Offset(_size / 2, _size / 2);
const _sceneBounds = Rect.fromLTWH(0, 0, _size, _size);
const _sceneLift = 46.0;

class _PathProxy extends PathProxy {
  final path = Path();
  @override
  void close() => path.close();
  @override
  void cubicTo(double x1, double y1, double x2, double y2, double x3, double y3) => path.cubicTo(x1, y1, x2, y2, x3, y3);
  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}

final _svgCache = <String, Path>{};
Path _svg(String d) => _svgCache[d] ??= (() {
      final p = _PathProxy();
      writeSvgPathDataToPath(d, p);
      return p.path;
    })();

// Maskot çizimlerindeki imza aksesuar yolları (siluet üstünde renkli bırakılacak parçalar)
const _svgPasaFez =
    'M501 104 C521 104 553 107 569 109 C585 111 590 114 598 117 C606 120 614 123 620 129 C626 135 624 129 632 152 C640 175 665 267 665 267 C665 267 620 249 598 243 C576 237 557 234 532 233 C507 232 474 233 447 238 C420 243 367 263 367 263 C367 263 363 265 372 242 C381 219 406 148 419 126 C432 104 433 116 447 112 C461 108 481 104 501 104 Z';
const _svgPuhuBowL = 'M506 556 C478 528 446 514 428 518 C418 546 418 584 430 604 C452 608 484 592 506 574 Z';
const _svgPuhuBowR = 'M518 556 C546 528 578 514 596 518 C606 546 606 584 594 604 C572 608 540 592 518 574 Z';
const _svgTarcinScarf = [
  'M615 537 C622 535 621 536 623 537 C625 538 626 540 627 545 C628 550 628 558 626 565 C624 572 623 576 615 588 C607 600 591 622 576 637 C561 652 536 669 526 675 C516 681 523 678 517 675 C511 672 498 665 488 657 C478 649 463 635 454 626 C445 617 441 610 436 601 C431 592 424 578 422 569 C420 560 421 553 422 548 C423 543 418 539 428 540 C438 541 467 551 483 554 C499 557 509 561 526 560 C543 559 569 552 584 548 C599 544 608 539 615 537 Z',
  'M633 549 C637 549 647 548 653 549 C659 550 664 551 670 556 C676 561 685 572 689 580 C693 588 696 601 696 601 C696 601 669 599 659 596 C649 593 644 589 638 585 C632 581 628 577 626 571 C624 565 627 555 628 551 C629 547 629 549 633 549 Z',
  'M388 531 C398 529 402 531 408 532 C414 533 422 538 422 538 C422 538 424 553 419 558 C414 563 396 568 390 570 C384 572 388 573 381 570 C374 567 355 556 350 552 C345 548 350 545 350 545 C350 545 378 533 388 531 Z',
  'M657 529 C667 528 680 531 690 534 C700 537 711 542 715 545 C719 548 718 548 715 551 C712 554 704 560 698 563 C692 566 686 569 679 567 C672 565 666 554 658 551 C650 548 628 550 628 550 C628 550 625 544 630 540 C635 536 647 530 657 529 Z',
];
const _svgZifirScarf = [
  'M699 484 C705 481 707 484 710 487 C713 490 716 496 716 502 C716 508 712 520 712 526 C712 532 718 534 719 539 C720 544 720 552 719 558 C718 564 715 570 710 575 C705 580 700 585 691 591 C682 597 670 604 653 611 C636 618 608 626 588 631 C568 636 551 637 533 638 C515 639 501 640 481 638 C461 636 432 632 413 627 C394 622 380 616 368 611 C356 606 348 601 339 595 C330 589 320 581 314 575 C308 569 306 565 305 559 C304 553 304 542 306 537 C308 532 314 532 314 528 C314 524 310 519 309 514 C308 509 308 504 310 499 C312 494 316 487 319 485 C322 483 323 482 328 485 C333 488 343 500 350 505 C357 510 359 512 371 517 C383 522 404 530 420 535 C436 540 452 542 470 544 C488 546 507 547 525 546 C543 545 560 543 578 540 C596 537 616 532 632 526 C648 520 665 512 676 505 C687 498 693 487 699 484 Z',
  'M625 618 C634 616 636 618 636 618 C636 618 641 629 644 645 C647 661 652 696 654 712 C656 728 656 734 653 740 C650 746 642 746 633 749 C624 752 611 755 599 756 C587 757 572 757 563 756 C554 755 546 752 546 752 C546 752 542 726 541 707 C540 688 541 636 541 636 C541 636 570 633 584 630 C598 627 616 620 625 618 Z',
];
const _svgDalgaBand = [
  'M486 206 C515 204 552 206 580 210 C608 214 635 226 653 232 C671 238 678 244 686 249 C694 254 698 252 702 263 C706 274 710 318 710 318 C710 318 712 323 704 318 C696 313 678 296 663 288 C648 280 632 274 616 269 C600 264 582 260 564 258 C546 256 525 254 505 255 C485 256 461 259 443 262 C425 265 411 270 396 275 C381 280 366 288 353 295 C340 302 328 316 321 320 C314 324 314 320 314 320 C314 320 318 279 322 268 C326 257 329 258 337 252 C345 246 359 239 370 234 C381 229 386 226 405 221 C424 216 457 208 486 206 Z',
  'M793 177 C797 176 801 177 801 177 C801 177 800 198 798 208 C796 218 792 228 789 235 C786 242 784 247 777 253 C770 259 761 268 750 271 C739 274 710 273 710 273 C710 273 708 263 708 260 C708 257 712 256 712 256 C712 256 706 257 703 256 C700 255 696 250 695 248 C694 246 692 247 695 241 C698 235 706 218 712 210 C718 202 724 198 734 194 C744 190 765 188 775 185 C785 182 789 178 793 177 Z',
  'M709 276 C709 276 731 280 741 285 C751 290 762 299 769 306 C776 313 778 317 781 327 C784 337 790 364 790 364 C790 364 751 359 739 355 C727 351 724 346 719 341 C714 336 712 334 711 326 C710 318 712 294 712 294 C712 294 715 293 715 293 C715 293 710 291 709 288 C708 285 709 276 709 276 Z',
];

// Karakter ölçü tablosu (200×230 sahne ve 1024 çizim uzayı)
class _Meta {
  const _Meta({
    required this.k,
    required this.cx,
    required this.ground,
    required this.headCenter,
    required this.headRadius,
    required this.neckArt,
  });

  final double k, cx, ground;
  final Offset headCenter;
  final double headRadius;
  final Offset neckArt;

  Offset artToScene(double x, double y) => Offset(100 + (x - cx) * k, 214 - (ground - y) * k);
}

const _metas = <MascotId, _Meta>{
  MascotId.puhu: _Meta(k: 190 / 771, cx: 512, ground: 902, headCenter: Offset(100, 79), headRadius: 56, neckArt: Offset(512, 505)),
  MascotId.tarcin: _Meta(k: 190 / 825, cx: 523, ground: 925, headCenter: Offset(100, 82), headRadius: 55, neckArt: Offset(523, 545)),
  MascotId.zifir: _Meta(k: 190 / 861, cx: 511, ground: 932, headCenter: Offset(100, 82), headRadius: 51, neckArt: Offset(511, 530)),
  MascotId.tosbi: _Meta(k: 190 / 801, cx: 522, ground: 925, headCenter: Offset(98, 70), headRadius: 51, neckArt: Offset(513, 505)),
  MascotId.pasa: _Meta(k: 190 / 825, cx: 512, ground: 912, headCenter: Offset(100.5, 92), headRadius: 56, neckArt: Offset(512, 590)),
  MascotId.sekiz: _Meta(k: 0.282, cx: 515, ground: 706, headCenter: Offset(100, 108), headRadius: 62, neckArt: Offset(515, 540)),
  MascotId.dalga: _Meta(k: 190 / 820, cx: 515, ground: 915, headCenter: Offset(100, 79), headRadius: 49, neckArt: Offset(515, 520)),
};

Pose _pose({
  double lookX = 0,
  double lookY = 0,
  double headTilt = 0,
  double lean = 0,
  double smile = 0.85,
  double open = 0,
  double brow = 0.25,
  double armL = 0,
  double armR = 0,
  double ear = 0.2,
  double tail = 0.15,
  double lids = 0,
}) {
  final p = poseAt(Mood.happy, 0, idle: false);
  p
    ..lookX = lookX
    ..lookY = lookY
    ..headTilt = headTilt
    ..lean = lean
    ..smile = smile
    ..open = open
    ..brow = brow
    ..browTilt = 0
    ..armL = armL
    ..armR = armR
    ..ear = ear
    ..tail = tail
    ..special = 0
    ..lids = lids
    ..gear = 0;
  return p;
}

/// Paşa'nın köstekli saatini açıp aşağıya baktığı poz.
Pose _pasaWatchPose() {
  const clipTime = 6.4;
  final p = poseAt(Mood.happy, clipTime, clip: signatures[MascotId.pasa]![3], clipTime: clipTime, idle: false);
  p
    ..gear = 2.0
    ..armR = 0.78
    ..armL = 0.12
    ..headTilt = 0.10
    ..headX = 5
    ..headY = 2
    ..lookX = 0.95
    ..lookY = 1.05
    ..lids = 0.40
    ..brow = 0.45
    ..ear = -0.18;
  return p;
}

/// İki nokta arasındaki yönü Pose bakış aralığına çevirir.
(double, double) _aimLook(Offset from, Offset toward) {
  final d = toward - from;
  final dist = d.distance;
  if (dist < 1) return (0, 0);
  final nx = (d.dx / dist) * 1.05;
  final ny = (d.dy / dist) * 1.05;
  return (nx.clamp(-1.3, 1.3), ny.clamp(-1.15, 1.15));
}

Pose _clonePose(Pose src) => Pose()
  ..y = src.y
  ..dx = src.dx
  ..rot = src.rot
  ..lean = src.lean
  ..squash = src.squash
  ..headTilt = src.headTilt
  ..headX = src.headX
  ..headY = src.headY
  ..lookX = src.lookX
  ..lookY = src.lookY
  ..lidL = src.lidL
  ..lidR = src.lidR
  ..wide = src.wide
  ..joy = src.joy
  ..brow = src.brow
  ..browTilt = src.browTilt
  ..smile = src.smile
  ..open = src.open
  ..round = src.round
  ..armL = src.armL
  ..armR = src.armR
  ..legL = src.legL
  ..legR = src.legR
  ..tail = src.tail
  ..ear = src.ear
  ..special = src.special
  ..prop = src.prop
  ..propT = src.propT
  ..propA = src.propA
  ..zzz = src.zzz
  ..notes = src.notes
  ..sweat = src.sweat
  ..sparkle = src.sparkle
  ..tear = src.tear
  ..gear = src.gear;

/// `_paintCleanScene` + `paintMascot` gövde dönüşümünün birebir karşılığı. Zemin gölgesini kırpmak için yapılan
/// `_sceneLift` kaydırması dönüş merkezini de kaydırdığından hesaba katılır; böylece eğik pozda açığa çıkan
/// gözler ve aksesuarlar çizimden kaymaz.
Matrix4 _sceneBodyMatrix(Pose pose) {
  final lying = (pose.rot.abs() / 1.57).clamp(0.0, 1.0);
  return Matrix4.identity()
    ..translateByDouble(pose.dx, _sceneLift - 44 * lying, 0, 1)
    ..translateByDouble(100, 212, 0, 1)
    ..rotateZ(pose.rot + pose.lean)
    ..scaleByDouble(1 + pose.squash * 0.08, 1 - pose.squash * 0.1, 1, 1)
    ..translateByDouble(-100, -212 - pose.y - _sceneLift, 0, 1);
}

Path _sceneBodyTransform(Pose pose, Path scenePath) => scenePath.transform(_sceneBodyMatrix(pose).storage);

/// Çizim uzayındaki (1024) bir yolu karakterin güncel duruşuyla sahne uzayına (200×230) taşır.
Path _artPathToScene(MascotId id, Pose pose, Path artPath, {required bool withHeadTransform}) {
  final m = _metas[id]!;
  final mat = _sceneBodyMatrix(pose);
  if (withHeadTransform) {
    final neck = m.artToScene(m.neckArt.dx, m.neckArt.dy);
    mat.translateByDouble(neck.dx + pose.headX, neck.dy + pose.headY, 0, 1);
    mat.rotateZ(pose.headTilt);
    mat.translateByDouble(-neck.dx, -neck.dy, 0, 1);
  }
  mat.translateByDouble(100, 214, 0, 1);
  mat.scaleByDouble(m.k, m.k, 1, 1);
  mat.translateByDouble(-m.cx, -m.ground, 0, 1);
  return artPath.transform(mat.storage);
}

/// İnce bir çizgiyi (saat zinciri, baston vb.) kırpma şeridine dönüştürür.
Path _thickenPath(Path src, double halfWidth) {
  final out = Path();
  for (final metric in src.computeMetrics()) {
    final steps = math.max(10, (metric.length / 2.2).ceil());
    final leftPts = <Offset>[];
    final rightPts = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = metric.getTangentForOffset(metric.length * i / steps);
      if (t == null) continue;
      final n = Offset(-t.vector.dy, t.vector.dx);
      leftPts.add(t.position + n * halfWidth);
      rightPts.add(t.position - n * halfWidth);
    }
    if (leftPts.length < 2) continue;
    final ribbon = Path()..moveTo(leftPts.first.dx, leftPts.first.dy);
    for (var i = 1; i < leftPts.length; i++) {
      ribbon.lineTo(leftPts[i].dx, leftPts[i].dy);
    }
    for (var i = rightPts.length - 1; i >= 0; i--) {
      ribbon.lineTo(rightPts[i].dx, rightPts[i].dy);
    }
    ribbon.close();
    out.addPath(ribbon, Offset.zero);
    final s0 = metric.getTangentForOffset(0)?.position;
    final s1 = metric.getTangentForOffset(metric.length)?.position;
    if (s0 != null) out.addOval(Rect.fromCircle(center: s0, radius: halfWidth));
    if (s1 != null) out.addOval(Rect.fromCircle(center: s1, radius: halfWidth));
  }
  return out;
}

/// Yolun tüm alt parçalarını dönüş yönünden bağımsız olarak dolu sayıp birleştirir.
Path _solid(Path src) {
  var acc = Path();
  for (final contour in src.computeMetrics(forceClosed: true)) {
    acc = Path.combine(PathOperation.union, acc, contour.extractPath(0, contour.length));
  }
  return acc;
}

/// Maskotu yerleşik zemin gölgesi olmadan 200×230 sahne uzayında çizer.
/// Karakter `_sceneLift` kadar yukarı alınıp tuval aşağı kaydırılır; gölge kırpma sınırının dışında kalır.
void _paintCleanScene(Canvas canvas, MascotId id, Pose pose) {
  final p = _clonePose(pose)..y += _sceneLift;
  canvas.save();
  canvas.clipRect(const Rect.fromLTRB(-160, -140, 360, 216));
  canvas.translate(0, _sceneLift);
  paintMascot(canvas, const Size(200, 230), id, p, 1.2);
  canvas.restore();
}

/// Siluet üstünde renkli bırakılacak göz ve imza aksesuarlarının sahne uzayındaki kırpma yolu.
Path _silhouetteRevealPath(MascotId id, Pose p) {
  final headArt = Path();
  final bodyArt = Path();
  final extraScene = Path();
  Path? bodyCut;
  Path? sceneCut;
  Path? headCut;
  final m = _metas[id]!;

  void oval(Path target, double cx, double cy, double rx, double ry) =>
      target.addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));

  void rotOval(Path target, double cx, double cy, double rx, double ry, double angle) {
    final o = Path()..addOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2));
    final mat = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..rotateZ(angle);
    target.addPath(o.transform(mat.storage), Offset.zero);
  }

  switch (id) {
    case MascotId.pasa:
      headArt.addPath(_svg(_svgPasaFez), Offset.zero);
      final tasselCord = Path()
        ..moveTo(628, 118)
        ..quadraticBezierTo(690, 128, 694, 196);
      headArt.addPath(_thickenPath(tasselCord, 8), Offset.zero);
      oval(headArt, 696, 212, 17, 27);
      void eyeBelowLid(double cx, double cy, double lid) {
        final eye = Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 41.5));
        if (lid <= 0.05) {
          headArt.addPath(eye, Offset.zero);
          return;
        }
        final lidY = cy - 44 + 88 * lid - 2;
        headArt.addPath(
          Path.combine(PathOperation.intersect, eye, Path()..addRect(Rect.fromLTRB(cx - 50, lidY, cx + 50, cy + 50))),
          Offset.zero,
        );
      }

      eyeBelowLid(411, 401, p.lidL);
      eyeBelowLid(613, 402, p.lidR);
      if (p.gear > 1.5) {
        final eye = Offset(613 + p.headX / m.k, 402 + p.headY / m.k);
        oval(bodyArt, eye.dx, eye.dy, 68, 68);
        oval(bodyArt, eye.dx + 46, eye.dy + 40, 14, 14);
      }
      if (p.prop == Prop.pocketWatch && p.propA > 0.5) {
        const r = 56.0;
        final theta = p.armR * 1.5 + math.atan2(384 - 334.0, 742 - 634.0);
        final hand = Offset(2 * 512 - (384 - math.sin(theta) * 119.0), 634 + math.cos(theta) * 119.0);
        final up = p.propT.clamp(0.0, 1.0), lid = (p.propT - 1).clamp(0.0, 1.0);
        final at = hand + Offset.lerp(const Offset(-6, -30), const Offset(6, -58), up)!;
        final crown = at + Offset(0, -(r + 16) * p.propA.clamp(0.0, 1.0));
        final chain = Path()
          ..moveTo(512, 722)
          ..quadraticBezierTo((512 + crown.dx) / 2, math.max(722.0, crown.dy) + 46, crown.dx, crown.dy);
        bodyArt.addPath(_thickenPath(chain, 6.5), Offset.zero);
        oval(bodyArt, at.dx, at.dy, r + 5, r + 5);
        oval(bodyArt, at.dx, at.dy - r - 16, 13, 13);
        bodyArt.addRect(Rect.fromLTWH(at.dx - 13, at.dy - 70, 26, 18));
        final open = math.cos(lid * 2.6);
        if (open.abs() > 0.04) {
          // Açık kapak yalnızca ince altın kenarıyla görünür, içi gölgede kalır
          final cover = Rect.fromCenter(center: Offset(at.dx - r + r * open, at.dy), width: 2 * r * open.abs(), height: 2 * r);
          bodyArt.addOval(cover.inflate(3.5));
          if (cover.width > 24) bodyCut = Path()..addOval(cover.deflate(10));
        }
      }
      for (final y in const [676.0, 722.0, 768.0]) {
        oval(bodyArt, 512, y, 12, 12);
      }

    case MascotId.puhu:
      oval(headArt, 412, 362, 81, 81);
      oval(headArt, 612, 362, 81, 81);
      headArt.addRect(const Rect.fromLTRB(482, 324, 542, 358));
      headArt.addPath(_thickenPath(Path()..moveTo(338, 356)..lineTo(296, 344), 7), Offset.zero);
      headArt.addPath(_thickenPath(Path()..moveTo(686, 356)..lineTo(728, 344), 7), Offset.zero);
      bodyArt.addPath(_svg(_svgPuhuBowL), Offset.zero);
      bodyArt.addPath(_svg(_svgPuhuBowR), Offset.zero);
      oval(bodyArt, 512, 564, 27, 29);

    case MascotId.tarcin:
      oval(headArt, 438, 384, 46, 52);
      oval(headArt, 607, 384, 46, 52);
      for (final d in _svgTarcinScarf) {
        bodyArt.addPath(_svg(d), Offset.zero);
      }

    case MascotId.zifir:
      for (final d in _svgZifirScarf) {
        bodyArt.addPath(_svg(d), Offset.zero);
      }
      oval(headArt, 410, 367, 49, 49);
      oval(headArt, 613, 367, 49, 49);

    case MascotId.tosbi:
      // Gözle gözlük çerçevesi arasındaki yüz ve göz kapağı siluette kalır
      for (final (cx, cy, lid) in [(428.0, 311.0, p.lidL), (610.0, 313.0, p.lidR)]) {
        oval(headArt, cx, cy, 75.5, 75.5);
        final eye = Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 39));
        var cut = Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 60.5)), eye);
        if (lid > 0.05) {
          final lidY = cy - 42 + 84 * lid - 2;
          cut = Path.combine(
            PathOperation.union,
            cut,
            Path.combine(PathOperation.intersect, eye, Path()..addRect(Rect.fromLTRB(cx - 46, cy - 46, cx + 46, lidY))),
          );
        }
        headCut = headCut == null ? cut : Path.combine(PathOperation.union, headCut, cut);
      }
      headArt.addPath(_thickenPath(Path()..moveTo(495, 306)..cubicTo(508, 292, 530, 292, 543, 306), 7), Offset.zero);
      headArt.addPath(_thickenPath(Path()..moveTo(361, 300)..lineTo(316, 292), 7), Offset.zero);
      headArt.addPath(_thickenPath(Path()..moveTo(677, 302)..lineTo(716, 294), 7), Offset.zero);
      final rest = math.atan2(392 - 340.0, 712 - 592.0);
      final reach = const Offset(340 - 392, 712 - 592).distance * m.k;
      final shoulder = m.artToScene(392, 592);
      final a = p.armL * 1.5;
      final hand = Offset(shoulder.dx - math.sin(a + rest) * reach, shoulder.dy + math.cos(a + rest) * reach);
      final stick = Path()
        ..moveTo(hand.dx + 8, hand.dy - 1)
        ..quadraticBezierTo(hand.dx + 1, hand.dy - 15, hand.dx - 6, hand.dy - 2)
        ..lineTo(hand.dx - 5, math.min(213.0, hand.dy + 50));
      extraScene.addPath(_sceneBodyTransform(p, _thickenPath(stick, 4.3)), Offset.zero);
      // Bastonu tutan el ve kol siluette kalsın diye oyulur
      final arm = _solid(_thickenPath(Path()..moveTo(shoulder.dx, shoulder.dy)..lineTo(hand.dx, hand.dy), 30 * m.k))
        ..addOval(Rect.fromCircle(center: hand, radius: 35 * m.k));
      sceneCut = _sceneBodyTransform(p, _solid(arm));

    case MascotId.sekiz:
      oval(headArt, 431, 399, 52, 52);
      oval(headArt, 604, 399, 52, 52);
      rotOval(headArt, 417, 208, 79, 61, -0.10);
      rotOval(headArt, 618, 208, 79, 61, 0.08);
      headArt.addRect(const Rect.fromLTRB(474, 188, 560, 222));

    case MascotId.dalga:
      oval(headArt, 408, 350, 48, 48);
      oval(headArt, 602, 350, 48, 48);
      for (final d in _svgDalgaBand) {
        headArt.addPath(_svg(d), Offset.zero);
      }
  }

  final parts = Path()
    ..addPath(_artPathToScene(id, p, headArt, withHeadTransform: true), Offset.zero)
    ..addPath(_artPathToScene(id, p, bodyArt, withHeadTransform: false), Offset.zero)
    ..addPath(extraScene, Offset.zero);
  final all = _solid(parts);
  final cuts = [
    if (headCut != null) _artPathToScene(id, p, headCut, withHeadTransform: true),
    if (bodyCut != null) _artPathToScene(id, p, bodyCut, withHeadTransform: false),
    ?sceneCut,
  ];
  return cuts.fold(all, (acc, cut) => Path.combine(PathOperation.difference, acc, cut));
}

/// Maskotu yönlü iç kenar ışıklı siluet olarak çizer, gözleri ve imza aksesuarlarını renkli bırakır.
void _placeSilhouette(
  Canvas canvas,
  MascotId id,
  Pose pose, {
  required Offset at,
  required double scale,
  required Offset lightPos,
  required Color bounceLightColor,
  required Color rimColor,
  required double rimAlpha,
  required double rimWidth,
  required double rimDirShift,
  required double rimRadius,
  required double outerHaloAlpha,
  double rot = 0,
  double revealGlowAlpha = 0.0,
}) {
  const silhouetteColor = Color(0xFF140A2E);
  const rimSoftness = 0.85;
  const outerHaloBlur = 3.2;
  const revealGlowBlur = 8.0;

  final m = _metas[id]!;
  final effScale = scale * (55.0 / m.headRadius);
  final ref = m.headCenter;

  void applyTransform(Canvas c) {
    c.translate(at.dx, at.dy);
    if (rot != 0) c.rotate(rot);
    c.scale(effScale, effScale);
    c.translate(-ref.dx, -ref.dy);
  }

  final rec = ui.PictureRecorder();
  final cRec = Canvas(rec);
  cRec.save();
  applyTransform(cRec);
  _paintCleanScene(cRec, id, pose);
  cRec.restore();
  final charPic = rec.endRecording();

  final delta = lightPos - at;
  final dist = delta.distance;
  final lightDir = dist > 6 ? Offset(delta.dx / dist, delta.dy / dist) : const Offset(0, -1);

  // Dış kenar halosu
  canvas.saveLayer(
    _sceneBounds,
    Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: outerHaloBlur, sigmaY: outerHaloBlur),
  );
  canvas.drawPicture(charPic);
  canvas.drawRect(
    _sceneBounds,
    Paint()
      ..blendMode = BlendMode.srcIn
      ..shader = ui.Gradient.radial(
        lightPos,
        rimRadius * 1.15,
        [
          rimColor.withValues(alpha: outerHaloAlpha),
          rimColor.withValues(alpha: outerHaloAlpha * 0.45),
          rimColor.withValues(alpha: 0),
        ],
        const [0.0, 0.58, 1.0],
      ),
  );
  canvas.restore();

  // Ana siluet, alt ışık yansıması ve yönlü iç kenar ışığı
  canvas.saveLayer(_sceneBounds, Paint());

  canvas.saveLayer(_sceneBounds, Paint()..colorFilter = const ColorFilter.mode(silhouetteColor, BlendMode.srcIn));
  canvas.drawPicture(charPic);
  canvas.restore();

  canvas.saveLayer(_sceneBounds, Paint()..blendMode = BlendMode.srcATop);
  canvas.drawRect(
    _sceneBounds,
    Paint()
      ..shader = ui.Gradient.radial(
        lightPos,
        rimRadius * 0.85,
        [bounceLightColor, bounceLightColor.withValues(alpha: 0.25), const Color(0x00000000)],
        const [0.0, 0.48, 1.0],
      ),
  );
  canvas.restore();

  canvas.saveLayer(_sceneBounds, Paint()..blendMode = BlendMode.srcATop);
  canvas.saveLayer(_sceneBounds, Paint());
  canvas.saveLayer(
    _sceneBounds,
    Paint()
      ..colorFilter = const ColorFilter.matrix(<double>[
        1, 0, 0, 0, 0, //
        0, 1, 0, 0, 0, //
        0, 0, 1, 0, 0, //
        0, 0, 0, 8, 0, //
      ]),
  );
  canvas.drawPicture(charPic);
  canvas.restore();
  canvas.drawRect(
    _sceneBounds,
    Paint()
      ..blendMode = BlendMode.srcIn
      ..shader = ui.Gradient.radial(
        lightPos,
        rimRadius,
        [
          rimColor.withValues(alpha: rimAlpha),
          rimColor.withValues(alpha: rimAlpha * 0.68),
          rimColor.withValues(alpha: rimAlpha * 0.16),
        ],
        const [0.0, 0.62, 1.0],
      ),
  );

  final innerFilter = ui.ImageFilter.compose(
    outer: ui.ImageFilter.blur(sigmaX: rimSoftness, sigmaY: rimSoftness),
    inner: ui.ImageFilter.erode(radiusX: rimWidth, radiusY: rimWidth),
  );
  canvas.saveLayer(
    _sceneBounds,
    Paint()
      ..blendMode = BlendMode.dstOut
      ..imageFilter = innerFilter,
  );
  canvas.save();
  canvas.translate(-lightDir.dx * rimDirShift, -lightDir.dy * rimDirShift);
  canvas.drawPicture(charPic);
  canvas.restore();
  canvas.restore();

  canvas.restore();
  canvas.restore();
  canvas.restore();

  // Gözler ve imza aksesuarları tam renkli
  final revealScene = _silhouetteRevealPath(id, pose);

  void drawRevealed({double brightness = 1.0}) {
    canvas.save();
    applyTransform(canvas);
    canvas.clipPath(revealScene);
    if ((brightness - 1.0).abs() > 0.01) {
      final b = brightness;
      canvas.saveLayer(
        const Rect.fromLTRB(-200, -200, 400, 400),
        Paint()
          ..colorFilter = ColorFilter.matrix([
            b, 0, 0, 0, 10 * (b - 1),
            0, b, 0, 0, 10 * (b - 1),
            0, 0, b, 0, 12 * (b - 1),
            0, 0, 0, 1, 0,
          ]),
      );
      _paintCleanScene(canvas, id, pose);
      canvas.restore();
    } else {
      _paintCleanScene(canvas, id, pose);
    }
    canvas.restore();
  }

  if (revealGlowAlpha > 0.01) {
    canvas.saveLayer(
      _sceneBounds,
      Paint()
        ..color = Color.fromRGBO(255, 255, 255, revealGlowAlpha)
        ..imageFilter = ui.ImageFilter.blur(sigmaX: revealGlowBlur, sigmaY: revealGlowBlur)
        ..blendMode = BlendMode.screen,
    );
    drawRevealed(brightness: 1.25);
    canvas.restore();
  }

  drawRevealed();
  charPic.dispose();
}

void _drawRadialBg(Canvas canvas, {required Color inner, required Color mid, required Color outer, required Offset center, required double radius}) {
  canvas.drawRect(
    _sceneBounds,
    Paint()..shader = ui.Gradient.radial(center, radius, [inner, mid, outer], const [0.0, 0.52, 1.0]),
  );
}

void _drawGlow(Canvas canvas, Offset center, double radius, Color color) {
  canvas.drawCircle(
    center,
    radius,
    Paint()..shader = ui.Gradient.radial(center, radius, [color, color.withValues(alpha: 0)], const [0.0, 1.0]),
  );
}

void _drawStarfield(Canvas canvas, Rect bounds, {required int count, required int seed, required Color color, required double maxAlpha}) {
  final rng = math.Random(seed);
  for (var i = 0; i < count; i++) {
    final x = bounds.left + rng.nextDouble() * bounds.width;
    final y = bounds.top + rng.nextDouble() * bounds.height;
    final r = 0.7 + rng.nextDouble() * 1.9;
    final a = (0.18 + rng.nextDouble() * 0.82) * maxAlpha;
    canvas.drawCircle(Offset(x, y), r, Paint()..color = color.withValues(alpha: a));
  }
}

void _drawSparkles(Canvas canvas, List<(double x, double y, double r, Color c)> stars) {
  for (final (x, y, r, c) in stars) {
    final p = Path()
      ..moveTo(x, y - r)
      ..quadraticBezierTo(x, y, x + r, y)
      ..quadraticBezierTo(x, y, x, y + r)
      ..quadraticBezierTo(x, y, x - r, y)
      ..quadraticBezierTo(x, y, x, y - r)
      ..close();
    canvas.drawPath(p, Paint()..color = c);
  }
}

void _drawVignette(Canvas canvas, {required double strength}) {
  canvas.drawRect(
    _sceneBounds,
    Paint()
      ..shader = ui.Gradient.radial(
        _center,
        660,
        [const Color(0x00000000), const Color(0x00000000), Color.fromRGBO(18, 6, 48, strength)],
        const [0.0, 0.56, 1.0],
      ),
  );
}

/// Alt ön planda ışıldayan açık kitap.
void _drawGlowingOpenBook(Canvas canvas, Offset center, double scale) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale);

  // Kitaptan yükselen sıcak altın ışık konisi
  final cone = Path()
    ..moveTo(-98, -14)
    ..lineTo(-270, -440)
    ..lineTo(270, -440)
    ..lineTo(98, -14)
    ..close();
  canvas.drawPath(
    cone,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -10),
        const Offset(0, -430),
        const [Color(0x66FFE89A), Color(0x28FFD066), Color(0x00FFBA40)],
        const [0.0, 0.48, 1.0],
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
  );

  // Sıcak merkez parıltısı
  canvas.drawCircle(
    const Offset(0, -24),
    130,
    Paint()
      ..shader = ui.Gradient.radial(
        const Offset(0, -24),
        130,
        const [Color(0xCCFFF8D4), Color(0x55FFD166), Color(0x00FFAA22)],
        const [0.0, 0.48, 1.0],
      ),
  );

  // Alt gölge
  canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 34), width: 224, height: 34),
    Paint()
      ..color = const Color(0x9007021A)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );

  // Deri cilt kapağı
  final cover = Path()
    ..moveTo(-108, 6)
    ..quadraticBezierTo(-55, -2, 0, 26)
    ..quadraticBezierTo(55, -2, 108, 6)
    ..lineTo(102, 22)
    ..quadraticBezierTo(52, 14, 0, 38)
    ..quadraticBezierTo(-52, 14, -102, 22)
    ..close();
  canvas.drawPath(cover, Paint()..color = const Color(0xFF4A1F38));
  canvas.drawPath(
    cover,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = const Color(0xFFFFD878),
  );

  // Alt sayfa yığını
  final lowerPages = Path()
    ..moveTo(-100, 2)
    ..quadraticBezierTo(-50, -14, 0, 18)
    ..quadraticBezierTo(50, -14, 100, 2)
    ..lineTo(96, 15)
    ..quadraticBezierTo(48, 4, 0, 29)
    ..quadraticBezierTo(-48, 4, -96, 15)
    ..close();
  canvas.drawPath(lowerPages, Paint()..color = const Color(0xFFEBD299));

  // Açık sol ve sağ sayfalar
  final leftPage = Path()
    ..moveTo(0, 18)
    ..cubicTo(-32, -22, -74, -22, -98, -2)
    ..lineTo(-86, -34)
    ..cubicTo(-58, -50, -24, -42, 0, -12)
    ..close();
  final rightPage = Path()
    ..moveTo(0, 18)
    ..cubicTo(32, -22, 74, -22, 98, -2)
    ..lineTo(86, -34)
    ..cubicTo(58, -50, 24, -42, 0, -12)
    ..close();

  final pagePaint = Paint()
    ..shader = ui.Gradient.radial(
      const Offset(0, -10),
      110,
      const [Color(0xFFFFFFFF), Color(0xFFFFF4C8), Color(0xFFFFDC88)],
      const [0.0, 0.55, 1.0],
    );
  canvas.drawPath(leftPage, pagePaint);
  canvas.drawPath(rightPage, pagePaint);

  final pageStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..strokeJoin = StrokeJoin.round
    ..color = const Color(0xFFD69A3A);
  canvas.drawPath(leftPage, pageStroke);
  canvas.drawPath(rightPage, pageStroke);

  // Sayfalardaki yazı çizgileri
  final linePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..color = const Color(0x88C88424);
  for (final dy in const [-26.0, -17.0, -8.0]) {
    canvas.drawPath(Path()..moveTo(-72, dy)..quadraticBezierTo(-42, dy - 7, -14, dy + 6), linePaint);
    canvas.drawPath(Path()..moveTo(72, dy)..quadraticBezierTo(42, dy - 7, 14, dy + 6), linePaint);
  }

  // Sırt dikişi ve yükselen parıltılar
  canvas.drawLine(const Offset(0, -12), const Offset(0, 22), Paint()..color = const Color(0xFFC47B20)..strokeWidth = 2.6);
  _drawSparkles(canvas, const [
    (-46, -68, 7, Color(0xEEFFF6C8)),
    (52, -78, 8, Color(0xEEFFF6C8)),
    (6, -102, 10, Color(0xFFFFFFFF)),
    (-78, -94, 5, Color(0xCCFFE488)),
    (82, -106, 5.5, Color(0xCCFFE488)),
    (-22, -132, 6, Color(0xBBFFE9A0)),
    (34, -146, 5, Color(0xAAFFE9A0)),
  ]);

  canvas.restore();
}

/// Uygulama simgesi sahnesini 1024×1024 tuvale çizer.
void paintIconScene(Canvas canvas) {
  const bookCenter = Offset(512, 728);
  _drawRadialBg(
    canvas,
    inner: const Color(0xFF422378),
    mid: const Color(0xFF1A0C45),
    outer: const Color(0xFF0A0322),
    center: bookCenter,
    radius: 640,
  );
  _drawGlow(canvas, bookCenter.translate(0, -40), 340, const Color(0x55FFBE55));
  _drawGlow(canvas, bookCenter.translate(0, -130), 280, const Color(0x32FFE49A));
  _drawStarfield(canvas, const Rect.fromLTWH(160, 160, 704, 340), count: 28, seed: 94, color: const Color(0xFFFFF2C8), maxAlpha: 0.45);

  const warmRim = Color(0xFFFFDF80);
  const warmBounce = Color(0x45FFAC3E);

  final puhuAim = _aimLook(const Offset(368, 336), bookCenter);
  _placeSilhouette(
    canvas,
    MascotId.puhu,
    _pose(lookX: puhuAim.$1, lookY: puhuAim.$2, headTilt: 0.08, brow: 0.42, smile: 0.8),
    at: const Offset(368, 336),
    scale: 1.32,
    lightPos: bookCenter,
    rot: -0.04,
    bounceLightColor: warmBounce,
    rimColor: warmRim,
    rimAlpha: 0.92,
    rimWidth: 1.6,
    rimDirShift: 3.0,
    rimRadius: 520,
    outerHaloAlpha: 0.22,
  );

  final zifirAim = _aimLook(const Offset(656, 336), bookCenter);
  _placeSilhouette(
    canvas,
    MascotId.zifir,
    _pose(lookX: zifirAim.$1, lookY: zifirAim.$2, headTilt: -0.08, brow: 0.45, smile: 0.55, lids: 0.14),
    at: const Offset(656, 336),
    scale: 1.32,
    lightPos: bookCenter,
    rot: 0.04,
    bounceLightColor: warmBounce,
    rimColor: warmRim,
    rimAlpha: 0.92,
    rimWidth: 1.6,
    rimDirShift: 3.0,
    rimRadius: 520,
    outerHaloAlpha: 0.22,
  );

  final tarcinAim = _aimLook(const Offset(278, 478), bookCenter);
  _placeSilhouette(
    canvas,
    MascotId.tarcin,
    _pose(lookX: tarcinAim.$1, lookY: tarcinAim.$2, headTilt: 0.10, lean: 0.05, smile: 0.9, ear: 0.45, tail: -0.45, brow: 0.4),
    at: const Offset(278, 478),
    scale: 1.26,
    lightPos: bookCenter,
    rot: -0.05,
    bounceLightColor: warmBounce,
    rimColor: warmRim,
    rimAlpha: 0.95,
    rimWidth: 1.7,
    rimDirShift: 3.2,
    rimRadius: 480,
    outerHaloAlpha: 0.25,
  );

  final dalgaAim = _aimLook(const Offset(742, 478), bookCenter);
  _placeSilhouette(
    canvas,
    MascotId.dalga,
    _pose(lookX: dalgaAim.$1, lookY: dalgaAim.$2, headTilt: -0.10, lean: -0.05, smile: 0.95, open: 0.25, brow: 0.45),
    at: const Offset(742, 478),
    scale: 1.26,
    lightPos: bookCenter,
    rot: 0.05,
    bounceLightColor: warmBounce,
    rimColor: warmRim,
    rimAlpha: 0.95,
    rimWidth: 1.7,
    rimDirShift: 3.2,
    rimRadius: 480,
    outerHaloAlpha: 0.25,
  );

  final sekizAim = _aimLook(const Offset(334, 616), bookCenter);
  _placeSilhouette(
    canvas,
    MascotId.sekiz,
    _pose(lookX: sekizAim.$1, lookY: sekizAim.$2, headTilt: 0.09, smile: 0.95, open: 0.2, brow: 0.55),
    at: const Offset(334, 616),
    scale: 1.20,
    lightPos: bookCenter,
    rot: -0.03,
    bounceLightColor: const Color(0x58FFB84D),
    rimColor: const Color(0xFFFFEBA0),
    rimAlpha: 0.98,
    rimWidth: 1.8,
    rimDirShift: 3.4,
    rimRadius: 420,
    outerHaloAlpha: 0.28,
  );

  final tosbiAim = _aimLook(const Offset(688, 610), bookCenter);
  _placeSilhouette(
    canvas,
    MascotId.tosbi,
    _pose(lookX: tosbiAim.$1, lookY: tosbiAim.$2, headTilt: -0.08, lean: -0.03, smile: 0.85, brow: 0.35, armL: 0.28, armR: -0.22),
    at: const Offset(688, 610),
    scale: 1.18,
    lightPos: bookCenter,
    rot: 0.03,
    bounceLightColor: const Color(0x58FFB84D),
    rimColor: const Color(0xFFFFEBA0),
    rimAlpha: 0.98,
    rimWidth: 1.8,
    rimDirShift: 3.4,
    rimRadius: 420,
    outerHaloAlpha: 0.28,
  );

  _placeSilhouette(
    canvas,
    MascotId.pasa,
    _pasaWatchPose(),
    at: const Offset(506, 476),
    scale: 1.50,
    lightPos: bookCenter,
    bounceLightColor: const Color(0x60FFBE52),
    rimColor: const Color(0xFFFFF0A8),
    rimAlpha: 0.98,
    rimWidth: 1.9,
    rimDirShift: 3.4,
    rimRadius: 440,
    outerHaloAlpha: 0.28,
    revealGlowAlpha: 0.25,
  );

  _drawGlowingOpenBook(canvas, bookCenter, 1.05);
  _drawVignette(canvas, strength: 0.38);
}
