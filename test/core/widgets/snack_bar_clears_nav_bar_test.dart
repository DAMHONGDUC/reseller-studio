import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/theme/app_padding.dart';
import 'package:reseller_studio/core/widgets/app_header.dart';
import 'package:system_design/system_design.dart';

import '../../support/pump_app.dart';

/// Hands the test the context a screen would raise a message from.
///
/// The message looks up the overlay from its *caller's* context, so that is
/// where a test has to present it from.
class _ContextProbe extends StatelessWidget {
  const _ContextProbe({required this.onContext});

  final void Function(BuildContext context) onContext;

  @override
  Widget build(BuildContext context) {
    onContext(context);

    return const SizedBox.expand();
  }
}

/// Where a message lands, and what it does to the screen under it.
///
/// Messages come from the top (owner's rule), so they can never cover the tab
/// bar. They may lie over the header, which is why a tap has to pass through.
void main() {
  tearDown(SDNotice.dismiss);

  testWidgets('it rests under the status bar, far from the tab bar', (
    WidgetTester tester,
  ) async {
    late BuildContext screenContext;

    await pumpScreen(
      tester,
      SDScaffold(
        header: const AppHeader(title: 'Detail'),
        body: _ContextProbe(
          onContext: (BuildContext context) => screenContext = context,
        ),
      ),
    );

    const SDNotice(message: 'Saved').show(screenContext);
    await tester.pumpAndSettle();

    final Rect message = tester.getRect(find.byType(SDNotice));

    expect(
      message.top,
      greaterThanOrEqualTo(AppPadding.statusBarInset(screenContext)),
    );
    expect(
      message.bottom,
      lessThan(
        tester.view.physicalSize.height / tester.view.devicePixelRatio -
            AppPadding.floatingBarInset(screenContext),
      ),
    );
  });

  testWidgets('and it never takes a tap from the screen under it', (
    WidgetTester tester,
  ) async {
    late BuildContext screenContext;
    int taps = 0;

    // A full-screen target under the overlay: whatever the card covers, this
    // still has to receive.
    await pumpScreen(
      tester,
      SDScaffold(
        body: GestureDetector(
          // Opaque, or an empty SizedBox under it answers no hit test and the
          // tap this asserts on never lands anywhere.
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: _ContextProbe(
            onContext: (BuildContext context) => screenContext = context,
          ),
        ),
      ),
    );

    const SDNotice(message: 'Saved').show(screenContext);
    await tester.pumpAndSettle();

    await tester.tapAt(tester.getCenter(find.byType(SDNotice)));
    await tester.pump();

    expect(taps, 1);
  });
}
