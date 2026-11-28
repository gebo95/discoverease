import 'package:discoverease/features/listing/widgets/photo_viewer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(List<String> images, {int start = 0}) => MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => PhotoViewerPage.open(context, images: images, initialIndex: start),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );

  testWidgets('opens full screen on the tapped photo and closes', (tester) async {
    await tester.pumpWidget(host(['a', 'b', 'c'], start: 1));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerPage), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerPage), findsNothing);
  });

  testWidgets('swiping moves to the next photo', (tester) async {
    await tester.pumpWidget(host(['a', 'b', 'c']));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('a single photo shows no counter, and no photos opens nothing', (tester) async {
    await tester.pumpWidget(host(['a']));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining(' / '), findsNothing);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(const []));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerPage), findsNothing);
  });
}
