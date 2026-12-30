import 'package:flutter/material.dart';
import 'package:flutter_hbb/models/model.dart';

/// The mouse-mode pointer for an Android peer, which sends no cursor of its own.
///
/// It keeps its size at every zoom, and its tip is on the pixel that is tapped.
class AndroidPeerPointer extends StatelessWidget {
  const AndroidPeerPointer({Key? key, required this.ffi}) : super(key: key);

  final FFI ffi;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([ffi.cursorModel, ffi.canvasModel]),
        builder: (context, _) {
          final canvas = ffi.canvasModel;
          return CustomPaint(
            painter: _ArrowPainter(Offset(
              ffi.cursorModel.x * canvas.scale + canvas.x,
              ffi.cursorModel.y * canvas.scale + canvas.y + canvas.getAdjustY(),
            )),
          );
        },
      );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.tip);

  final Offset tip;

  static final _arrow = Path()
    ..moveTo(0, 0)
    ..lineTo(0, 10.5)
    ..lineTo(2.5, 8.5)
    ..lineTo(4.25, 12.5)
    ..lineTo(6.25, 11.75)
    ..lineTo(4.5, 8)
    ..lineTo(8, 8)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(tip.dx, tip.dy);
    // White, then black, then white: the shape shows on any background.
    for (final (color, width) in [(Colors.white, 3.0), (Colors.black, 1.75)]) {
      canvas.drawPath(
          _arrow,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = width);
    }
    canvas.drawPath(_arrow, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.tip != tip;
}
