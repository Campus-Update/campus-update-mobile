import 'package:campus_update/shared/widgets/image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                openImageViewer(context, 'https://cdn.test/photo.jpg'),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens full screen and the close button leaves', (tester) async {
    await open(tester);
    expect(find.byType(ImageViewer), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsNothing);
  });

  testWidgets('a swipe down closes it', (tester) async {
    await open(tester);
    await tester.fling(
      find.byType(InteractiveViewer),
      const Offset(0, 400),
      1500,
    );
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsNothing);
  });

  testWidgets('a short drag springs back', (tester) async {
    await open(tester);
    await tester.drag(find.byType(InteractiveViewer), const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewer), findsOneWidget);
  });
}
