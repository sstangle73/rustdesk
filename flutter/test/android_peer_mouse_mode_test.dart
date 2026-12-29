import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/mobile/widgets/android_peer_pointer.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Binding extends Fake implements RustdeskImpl {
  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      name;

  @override
  int versionToNumber({required String v, dynamic hint}) =>
      v.split('.').fold(0, (n, part) => n * 1000 + int.parse(part));

  @override
  String mainGetLocalOption({required String key, dynamic hint}) => '';

  @override
  String getLocalFlutterOption({required String k, dynamic hint}) => '';

  @override
  bool isDisableAb({dynamic hint}) => false;

  @override
  bool isDisableAccount({dynamic hint}) => false;

  @override
  bool isDisableGroupPanel({dynamic hint}) => false;

  @override
  Future<void> sessionSendMouse(
      {required SessionID sessionId,
      required String msg,
      dynamic hint}) async {}
}

void main() {
  setUpAll(() async {
    isTest = true;
    platformFFI.setBindingForTesting(_Binding());
    await initGlobalFFI();
    gFFI.ffiModel.pi.platform = kPeerPlatformAndroid;
  });

  test('an Android peer can be switched to mouse mode, but not before 1.3.8',
      () {
    final model = gFFI.ffiModel;
    for (final (version, switches) in [('1.5.5', true), ('1.3.7', false)]) {
      model.pi.version = version;
      final before = model.touchMode;
      model.toggleTouchMode();
      expect(model.touchMode, switches ? !before : before, reason: version);
    }
  });

  testWidgets(
      'the pointer tip stays on its remote pixel when zoomed and panned',
      (tester) async {
    gFFI.cursorModel.updateDisplayOriginWithCursor(0, 0, 1000, 600);
    await tester.pumpWidget(AndroidPeerPointer(ffi: gFFI));
    for (final (x, y, scale) in [(0.0, 0.0, 0.25), (-300.0, 40.0, 0.5)]) {
      gFFI.canvasModel.update(x, y, scale);
      await tester.pump();
      expect(
          find.byType(CustomPaint),
          paints
            ..translate(x: 1000 * scale + x, y: 600 * scale + y)
            ..path(color: Colors.white)
            ..path(color: Colors.black)
            ..path(color: Colors.white));
    }
  });
}
