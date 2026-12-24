// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

/// Vẽ mã QR của [data] (gói `qr` thuần Dart, không plugin). Luôn đen trên nền trắng kể cả chủ đề Tối để camera đọc được.
class TsuQrView extends StatelessWidget {
  const TsuQrView({
    super.key,
    required this.data,
    this.size = 220,
    this.semanticLabel,
  });

  final String data;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = QrImage(
      QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M),
    );
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _QrPainter(image)),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final n = image.moduleCount;
    final cell = size.shortestSide / n;
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    final path = Path();
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (image.isDark(r, c)) {
          path.addRect(
            Rect.fromLTWH(c * cell, r * cell, cell + 0.01, cell + 0.01),
          );
        }
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image;
}
