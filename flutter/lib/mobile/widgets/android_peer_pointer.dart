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
    ..lineTo(0, 13)
    ..lineTo(3, 10.5)
    ..lineTo(5.25, 15.5)
    ..lineTo(7.75, 14.5)
    ..lineTo(5.5, 9.75)
    ..lineTo(9.75, 9.75)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(tip.dx, tip.dy);
    // White, then black, then white: the shape shows on any background.
    for (final (color, width) in [(Colors.white, 3.5), (Colors.black, 2.0)]) {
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
