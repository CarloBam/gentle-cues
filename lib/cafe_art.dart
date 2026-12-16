import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// The same painted layers and timing are used for playback and offline export.
/// One frame is 1/24 s. The last frame is held until the learner acts.
const cafeFrames = 108;
const cafeDuration = Duration(milliseconds: 4500);
const cafeRatio = 1920 / 818;

String cafeDescription(int frame) => switch (frame) {
  < 36 => 'Your friend faces you as you speak.',
  < 41 => 'Their eyes move towards the window.',
  < 57 => 'Their head turns to follow their gaze.',
  _ => 'Your friend looks out of the window. Both hands stay on the cup.',
};

/// These are private decodes, so closing the lesson can release the atlases.
class CafeArt {
  CafeArt._(this.base, this.plates, this.turn, this.between);
  final ui.Image base, plates, turn, between;

  static Future<CafeArt> load() async {
    final images = <ui.Image>[];
    try {
      for (final file in [
        'scenes/cafe_before',
        'cafe/backgrounds',
        'cafe/turn',
        'cafe/between',
      ]) {
        final data = await rootBundle.load('assets/$file.png');
        final codec = await ui.instantiateImageCodec(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        try {
          images.add((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      }
      return CafeArt._(images[0], images[1], images[2], images[3]);
    } catch (_) {
      for (final im in images) {
        im.dispose();
      }
      rethrow;
    }
  }

  void dispose() {
    for (final im in [base, plates, turn, between]) {
      im.dispose();
    }
  }

  void paint(Canvas canvas, Size size, int frame, {bool closeUp = false}) {
    final scene = _Scene(canvas, this, frame);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // A fixed alternate crop keeps both faces in view and avoids a moving camera.
    final crop = closeUp
        ? const Rect.fromLTWH(348, 28, 1248, 531.7)
        : const Rect.fromLTWH(0, 0, 1920, 818);
    canvas.scale(size.width / crop.width, size.height / crop.height);
    canvas.translate(-crop.left, -crop.top);
    scene.draw();
    canvas.restore();
  }
}

typedef _Key = (int, double);

/// Held drawings with separate timing for the gaze, hand and breath.
class _Scene {
  _Scene(this.c, this.art, this.f);
  final Canvas c;
  final CafeArt art;
  final int f;
  final Paint texture = Paint()..filterQuality = FilterQuality.medium;
  void fill(Path p, int rgb) => c.drawPath(p, Paint()..color = Color(rgb));
  void pen(Path p, int rgb, double stroke) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Color(rgb)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke,
  );
  double at(List<_Key> keys) {
    for (var i = 1; i < keys.length; i++) {
      final (t, v) = keys[i];
      final (s, u) = keys[i - 1];
      if (f <= t) {
        final w = ((f - s) / (t - s)).clamp(0.0, 1.0);
        return u + (v - u) * w * w * (3 - 2 * w);
      }
    }
    return keys.last.$2;
  }

  void draw() {
    c.drawImage(art.base, Offset.zero, texture);
    // Window revealed at the edges of the moving curls.
    c.save();
    c.clipPath(
      Path()
        ..moveTo(1100, 15)
        ..lineTo(1500, 15)
        ..lineTo(1500, 325)
        ..lineTo(1398, 325)
        ..lineTo(1381, 335)
        ..lineTo(1232, 343)
        ..lineTo(1180, 338)
        ..lineTo(1126, 332)
        ..lineTo(1100, 320)
        ..close(),
    );
    c.drawImageRect(
      art.plates,
      const Rect.fromLTWH(0, 0, 400, 340),
      const Rect.fromLTWH(1100, 15, 400, 340),
      texture,
    );
    c.restore();
    c.save();
    c.clipPath(
      Path()
        ..moveTo(1140, 334)
        ..lineTo(1178, 337)
        ..quadraticBezierTo(1207, 319, 1226, 345)
        ..lineTo(1239, 345)
        ..lineTo(1249, 409)
        ..lineTo(1213, 423)
        ..lineTo(1160, 396)
        ..close(),
    );
    c.drawImageRect(
      art.plates,
      const Rect.fromLTWH(800, 0, 130, 116),
      const Rect.fromLTWH(1130, 322, 130, 116),
      texture,
    );
    c.restore();
    fill(
      Path()
        ..moveTo(1209, 330)
        ..quadraticBezierTo(1226, 330, 1238, 338)
        ..lineTo(1235, 348)
        ..lineTo(1221, 344)
        ..close(),
      0xffb06b22,
    );
    pen(
      Path()
        ..moveTo(1179, 337)
        ..quadraticBezierTo(1203, 320, 1236, 339),
      0xff4e2914,
      1.55,
    );
    pen(
      Path()
        ..moveTo(1213, 345)
        ..quadraticBezierTo(1220, 339, 1233, 345),
      0xff62361b,
      1.35,
    );
    listener();
    gesture();
    speech();
  }

  // Registration points are the centre of the skull in the 1536 x 1024 cel
  // sheets. The chin and ears travel around it. Each angle is a new drawing.
  static const poses = [
    // first frame, sheet, centre x, centre y, drawing scale, yaw progression
    (0, 0, 277.0, 230.0, .813, 0.0),
    (41, 1, 276.0, 233.0, .802, .077),
    (43, 0, 774.0, 232.0, .802, .153),
    (44, 1, 768.0, 234.0, .788, .283),
    (46, 0, 1274.0, 231.0, .799, .428),
    (47, 1, 1274.0, 235.0, .785, .505),
    (48, 0, 268.0, 745.0, .785, .595),
    (49, 1, 763.0, 743.0, .784, .737),
    (51, 0, 766.0, 741.0, .791, .841),
    (53, 1, 1268.0, 740.0, .790, .931),
    (56, 0, 1266.0, 739.0, .793, 1.0),
  ];

  void listener() {
    final (_, sheet, cx, cy, scale, yaw) = poses.lastWhere((p) => p.$1 <= f);
    final breath = math.sin(f / 14.0);
    final x =
        1299.0 +
        at(const [(0, 0), (18, -3), (36, 0), (60, 6), (71, 3), (107, 3)]);
    final y =
        225.5 +
        at(const [
          (0, 0),
          (8, -1),
          (15, 6),
          (27, 0),
          (37, 0),
          (45, 5),
          (58, -11),
          (68, -7),
          (107, -8),
        ]) -
        1.3 * breath;
    final roll = at(const [
      (0, -.013),
      (16, .016),
      (29, -.006),
      (39, -.007),
      (47, .013),
      (57, -.026),
      (70, -.008),
      (107, -.009),
    ]);
    // The ribbed collar and the shoulders remain fixed. The shadow of the jaw
    // moves over the neck as the head changes direction.
    final neck = Path()
      ..moveTo(1231, 257)
      ..lineTo(1364, 257)
      ..quadraticBezierTo(1359, 314, 1374, 358)
      ..cubicTo(1381, 411, 1335, 448, 1298, 445)
      ..cubicTo(1270, 443, 1243, 413, 1233, 388)
      ..quadraticBezierTo(1239, 319, 1231, 257)
      ..close();
    c.drawPath(
      neck,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(1280, 306),
          const Offset(1315, 447),
          const [Color(0xffa45b2c), Color(0xffd38a4b), Color(0xffde9757)],
          [0, .74, 1],
        ),
    );
    c.save();
    c.clipPath(neck);
    final jaw = 1248 + yaw * 111;
    fill(
      Path()
        ..moveTo(1205, 279)
        ..lineTo(1396, 279)
        ..lineTo(1396, 346)
        ..quadraticBezierTo(jaw + 36, 393, jaw, 405 + (y - 225) * .56)
        ..quadraticBezierTo(jaw - 12, 409, 1205, 340)
        ..close(),
      0x7045220e,
    );
    final tendon = 1284 + yaw * 5;
    pen(
      Path()
        ..moveTo(tendon, 440)
        ..quadraticBezierTo(1263 + yaw * 15, 419, 1252 + yaw * 15, 395),
      0xb563351b,
      1.3,
    );
    pen(
      Path()
        ..moveTo(1307 - yaw * 5, 438)
        ..quadraticBezierTo(1320 - yaw * 11, 414, 1324 - yaw * 16, 398),
      0x8a67341b,
      1.3,
    );
    c.restore();
    pen(neck, 0xff4d2813, 1.65);
    c.save();
    c.translate(x, y);
    c.rotate(roll);
    c.scale(scale);
    c.translate(-cx, -cy);
    final src = Rect.fromLTWH(
      (cx / 512).floor() * 512.0,
      (cy / 512).floor() * 512.0,
      512,
      512,
    );
    if (sheet == 1) {
      texture.colorFilter = const ColorFilter.matrix([
        .987,
        0,
        0,
        0,
        0,
        0,
        .959,
        0,
        0,
        0,
        0,
        0,
        .925,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]);
    }
    c.drawImageRect(sheet == 0 ? art.turn : art.between, src, src, texture);
    texture.colorFilter = null;
    // A brief eye movement anticipates the head. Keep both pupils inside
    // their own lid shapes, even at the extreme angles.
    if (f < 44) {
      final amount = at(const [(0, 0), (35, 0), (39, 1), (43, 1)]);
      final blink = at(const [(0, 0), (11, 0), (13, 1), (14, 1), (17, 0)]);
      if (amount > 0 || blink > 0) {
        if (f < 41) {
          eye(135, 245, 27, 36, 0.11, .37, .69, amount, blink, 0xffd58b50);
          eye(212, 262, 44, 40, .17, .21, .73, amount, blink, 0xffd78e52);
        } else if (f < 43) {
          eye(147, 251, 33, 40, .10, .27, .7, amount, blink, 0xffd8955c);
          eye(231, 264, 48, 40, .14, .20, .74, amount, blink, 0xffda925b);
        } else {
          eye(648, 247, 31, 38, .1, .25, .72, amount, blink, 0xffd58a50);
          eye(739, 261, 48, 39, .1, .25, .75, amount, blink, 0xffd78d52);
        }
      }
    }
    if (f >= 56) {
      final blink = at(const [(0, 0), (77, 0), (79, 1), (80, 1), (83, 0)]);
      if (blink > 0) {
        eye(1316, 762, 43, 40, -.24, .75, .75, 0, blink, 0xffd78e52);
        eye(1400, 748, 24, 40, -.12, .76, .76, 0, blink, 0xffd28a4e);
      }
    }
    c.restore();
  }

  void eye(
    double left,
    double top,
    double w,
    double h,
    double angle,
    double start,
    double end,
    double glance,
    double blink,
    int skin, {
    bool lashes = false,
  }) {
    c.save();
    c.translate(left + w / 2, top + h / 2);
    c.rotate(angle);
    c.translate(-w / 2, -h / 2);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-4, -5, w + 4, h + 3),
        const Radius.circular(9),
      ),
      Paint()..color = Color(skin),
    );
    final corner = h * (.52 + .22 * blink);
    final endY = h * (.48 + .21 * blink);
    final arch = h * (-.005 + .91 * blink);
    final lid = Path()
      ..moveTo(-1, corner)
      ..cubicTo(w * .18, arch + h * .09, w * .75, arch, w + 1, endY);
    if (blink < .99) {
      final opening = Path.from(lid)
        ..cubicTo(
          w * .98,
          h * (1.10 - .28 * blink),
          w * .24,
          h * (1.10 - .28 * blink),
          -1,
          corner,
        );
      fill(opening, 0xffedd4b6);
      c.save();
      c.clipPath(opening);
      final ix = w * (start + (end - start) * glance);
      final iy = h * (.52 - .08 * glance);
      final rx = math.min(7.5, w * .195);
      c.drawOval(
        Rect.fromCenter(center: Offset(ix, iy), width: rx * 2, height: h * .91),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(ix, iy - h * .2),
            Offset(ix, iy + h * .54),
            const [Color(0xff251813), Color(0xff865033)],
          ),
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(ix, iy),
          width: rx * 1.15,
          height: h * .57,
        ),
        Paint()..color = const Color(0xff231711),
      );
      c.drawOval(
        Rect.fromCenter(
          center: Offset(ix + 1.1, iy - h * .162),
          width: rx * .53,
          height: h * .18,
        ),
        Paint()..color = const Color(0xfffff4d7),
      );
      c.restore();
      pen(opening, 0xff5d331d, 1.1);
    }
    pen(lid, 0xff281912, lashes ? 3.4 : 3.6);
    if (lashes) {
      pen(
        Path()
          ..moveTo(w * .93, endY - 2)
          ..relativeLineTo(7, -3)
          ..moveTo(w * .85, endY - 5)
          ..relativeLineTo(6, -4),
        0xff392116,
        1.7,
      );
    }
    c.restore();
  }

  // The speaker's elbow is supported on the table. Her forearm turns about
  // that joint and the palm follows with a smaller, delayed wrist movement.
  void gesture() {
    final swing = at(const [
      (0, .026),
      (6, .056),
      (16, -.046),
      (23, -.035),
      (33, .018),
      (55, .034),
      (64, -.019),
      (71, -.038),
      (81, -.014),
      (101, .052),
      (107, .052),
    ]);
    final wrist = at(const [
      (0, .035),
      (8, .019),
      (18, -.029),
      (32, .005),
      (54, .018),
      (68, -.032),
      (85, .01),
      (104, .044),
    ]);
    c.save();
    c.clipPath(
      Path()
        ..moveTo(531, 604)
        ..cubicTo(568, 524, 561, 471, 539, 427)
        ..lineTo(567, 394)
        ..quadraticBezierTo(579, 388, 607, 396)
        ..lineTo(646, 410)
        ..lineTo(687, 410)
        ..lineTo(820, 397)
        ..lineTo(887, 420)
        ..lineTo(896, 490)
        ..lineTo(804, 530)
        ..lineTo(808, 764)
        ..lineTo(665, 763)
        ..lineTo(579, 752)
        ..lineTo(512, 760)
        ..quadraticBezierTo(562, 674, 531, 604)
        ..close(),
    );
    c.drawImageRect(
      art.plates,
      const Rect.fromLTWH(400, 0, 400, 410),
      const Rect.fromLTWH(520, 380, 400, 410),
      texture,
    );
    c.restore();

    final sleeve = Path()
      ..moveTo(426, 713)
      ..lineTo(443, 670)
      ..quadraticBezierTo(455, 650, 473, 640)
      ..quadraticBezierTo(485, 633, 496, 624)
      ..lineTo(553, 585)
      ..quadraticBezierTo(567, 573, 575, 583)
      ..lineTo(586, 601)
      ..lineTo(620, 667)
      ..lineTo(603, 688)
      ..lineTo(540, 750)
      ..quadraticBezierTo(477, 767, 426, 760)
      ..close();
    final arm = Path()
      ..moveTo(571, 586)
      ..lineTo(614, 545)
      ..quadraticBezierTo(637, 517, 650, 497)
      ..lineTo(666, 484)
      ..lineTo(696, 522)
      ..lineTo(690, 537)
      ..lineTo(667, 565)
      ..lineTo(609, 661)
      ..close();
    final hand = Path()
      ..moveTo(637, 517)
      ..quadraticBezierTo(651, 499, 656, 481)
      ..quadraticBezierTo(661, 465, 685, 451)
      ..lineTo(713, 431)
      ..quadraticBezierTo(731, 420, 747, 417)
      ..cubicTo(760, 411, 766, 405, 770, 413)
      ..cubicTo(774, 427, 751, 440, 737, 450)
      ..lineTo(724, 465)
      ..quadraticBezierTo(782, 472, 799, 466)
      ..lineTo(829, 441)
      ..cubicTo(843, 431, 854, 438, 846, 447)
      ..lineTo(815, 477)
      ..lineTo(851, 458)
      ..cubicTo(866, 447, 887, 451, 875, 463)
      ..lineTo(863, 470)
      ..cubicTo(881, 461, 885, 474, 873, 481)
      ..lineTo(817, 505)
      ..quadraticBezierTo(797, 507, 773, 524)
      ..lineTo(714, 530)
      ..quadraticBezierTo(688, 533, 684, 543)
      ..close();
    void part(Path path) {
      c.save();
      c.clipPath(path);
      c.drawImage(art.base, Offset.zero, texture);
      c.restore();
    }

    c.save();
    c.translate(396, 717);
    c.rotate(swing);
    c.translate(-396, -717);
    part(arm);
    pen(
      Path()
        ..moveTo(573, 586)
        ..lineTo(617, 545)
        ..lineTo(645, 511)
        ..moveTo(609, 660)
        ..quadraticBezierTo(652, 583, 689, 535),
      0xff5b331c,
      1.4,
    );
    c.save();
    c.translate(669, 518);
    c.rotate(wrist);
    c.translate(-669, -518);
    part(hand);
    pen(
      Path()
        ..moveTo(686, 538)
        ..quadraticBezierTo(697, 529, 718, 529)
        ..lineTo(771, 524)
        ..quadraticBezierTo(797, 507, 817, 505)
        ..lineTo(874, 479),
      0xff5c2e13,
      1.45,
    );
    c.restore();
    part(sleeve);
    c.restore();

    // The red cup sits in front of the cuff.
    part(
      Path()
        ..moveTo(651, 630)
        ..lineTo(788, 630)
        ..lineTo(780, 781)
        ..lineTo(674, 781)
        ..lineTo(669, 754)
        ..quadraticBezierTo(599, 727, 608, 678)
        ..quadraticBezierTo(613, 649, 651, 653)
        ..close()
        ..moveTo(652, 671)
        ..cubicTo(617, 645, 600, 709, 663, 734)
        ..lineTo(652, 671)
        ..close(),
    );
  }

  void speech() {
    final blink = at(const [
      (0, 0),
      (25, 0),
      (27, 1),
      (28, 1),
      (31, 0),
      (89, 0),
      (91, 1),
      (92, 1),
      (95, 0),
    ]);
    if (blink > 0) {
      c.drawOval(
        const Rect.fromLTWH(643, 235, 36, 45),
        Paint()..color = const Color(0xffdf9150),
      );
      eye(646, 243, 27, 36, -.31, .8, .8, 0, blink, 0xffdf9150, lashes: true);
    }
    // Small irregular runs of two- and three-frame drawings, with rests.
    const beats = [
      (0, 3),
      (3, 1),
      (5, 0),
      (7, 2),
      (10, 4),
      (13, 1),
      (15, 3),
      (19, 1),
      (21, 0),
      (25, 2),
      (28, 4),
      (31, 2),
      (33, 1),
      (35, 0),
      (39, 2),
      (41, 3),
      (44, 1),
      (47, 0),
      (51, 2),
      (53, 1),
      (55, 4),
      (58, 2),
      (60, 0),
      (64, 1),
      (66, 3),
      (70, 1),
      (72, 2),
      (76, 0),
      (81, 1),
      (84, 4),
      (86, 3),
      (89, 1),
      (91, 0),
      (94, 2),
      (97, 3),
      (100, 1),
      (103, 0),
    ];
    final pose = beats.lastWhere((b) => b.$1 <= f).$2;
    if (pose == 3) return;
    // Follow the profile as lips open and close.
    c.save();
    c.clipPath(
      Path()
        ..moveTo(647, 330)
        ..lineTo(687, 337)
        ..lineTo(686, 363)
        ..lineTo(679, 368)
        ..lineTo(648, 366)
        ..close(),
    );
    final depth = [0.0, 5.0, 11.0, 17.0, 18.5][pose];
    final corner = pose == 1 ? 661.0 : 656.0;
    final lower = 343 + depth * .82;
    if (pose == 0 || pose == 1) {
      c.drawRect(
        const Rect.fromLTWH(663, 342, 23, 7),
        Paint()..color = const Color(0xff888d82),
      );
    }
    final skin = Path()
      ..moveTo(642, 323)
      ..lineTo(690, 331)
      ..lineTo(685, 343.3)
      ..quadraticBezierTo(680, 346, 678.5, 348)
      ..quadraticBezierTo(676.5, 354, 679, 359)
      ..quadraticBezierTo(681.5, 363, 678.5, 370)
      ..lineTo(641, 373)
      ..close();
    fill(skin, 0xffd78a4c);
    pen(
      Path()
        ..moveTo(687, 342)
        ..quadraticBezierTo(678, 342, 678, 352)
        ..cubicTo(677, 359, 684, 359, 678, 369),
      0xff482417,
      1.5,
    );
    final lips = Path()
      ..moveTo(corner, 337)
      ..quadraticBezierTo(667, 341, 683, 342.3);
    if (pose > 0) {
      lips
        ..quadraticBezierTo(676, 343, 676.5, lower)
        ..quadraticBezierTo(corner + 8, lower - 1, corner, 337);
      fill(lips, 0xff663124);
      c.save();
      c.clipPath(lips);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(670, lower),
          width: 20,
          height: depth * .95,
        ),
        Paint()..color = const Color(0xffd66854),
      );
      if (pose > 1) {
        pen(
          Path()
            ..moveTo(corner, 339)
            ..quadraticBezierTo(666, 343, 685, 344),
          0xffffebc9,
          4.2,
        );
      }
      c.restore();
    }
    pen(lips, 0xff3c2319, 1.9);
    c.restore();
  }
}
