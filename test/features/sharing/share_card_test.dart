import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/sharing/presentation/share_card_screen.dart';

class _Images implements ShareImageGateway {
  Uint8List? shared;
  Uint8List? saved;
  @override
  Future<void> share(Uint8List png, Rect origin) async {
    shared = png;
  }

  @override
  Future<void> save(Uint8List png) async {
    saved = png;
  }
}

void main() {
  testWidgets('actual square and Story PNGs render selected metrics', (
    tester,
  ) async {
    final images = _Images();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ShareCardScreen(
          title: 'Workout complete',
          metrics: const {'sets': '12', 'volume': '640 kg'},
          gateway: images,
        ),
      ),
    );
    expect(find.text('12  sets'), findsOneWidget);
    expect(find.text('LIFTFLOW'), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'volume'));
    await tester.pump();
    expect(find.text('640 kg  volume'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Share PNG'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share PNG'));
    await tester.pump();
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && images.shared == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(images.shared, isNotNull);
    final squareSize = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(images.shared!);
      final frame = await codec.getNextFrame();
      final result = [frame.image.width, frame.image.height];
      frame.image.dispose();
      codec.dispose();
      return result;
    });
    expect(squareSize, [1080, 1080]);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Story'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Story'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save image'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save image'));
    await tester.pump();
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && images.saved == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    expect(images.saved, isNotNull);
    final storySize = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(images.saved!);
      final frame = await codec.getNextFrame();
      final result = [frame.image.width, frame.image.height];
      frame.image.dispose();
      codec.dispose();
      return result;
    });
    expect(storySize, [1080, 1920]);
    await tester.pumpAndSettle();
    expect(find.text('Image saved to Photos.'), findsOneWidget);
  });
}
