import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:liftflow/app/theme/app_colors.dart';

abstract interface class ShareImageGateway {
  Future<void> share(Uint8List png, Rect origin);
  Future<void> save(Uint8List png);
}

class NativeShareImageGateway implements ShareImageGateway {
  const NativeShareImageGateway();
  @override
  Future<void> share(Uint8List png, Rect origin) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: ['liftflow-achievement.png'],
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Future<void> save(Uint8List png) async {
    await Gal.putImageBytes(
      png,
      name: 'LiftFlow-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}

/// Receives deliberate, aggregate selections. No account identifiers, body
/// measurements or workout notes are ever read by the share renderer.
class ShareCardScreen extends StatefulWidget {
  const ShareCardScreen({
    super.key,
    required this.title,
    required this.metrics,
    this.gateway = const NativeShareImageGateway(),
  });
  final String title;
  final Map<String, String> metrics;
  final ShareImageGateway gateway;
  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  final boundary = GlobalKey();
  bool story = false;
  bool branding = false;
  bool busy = false;
  late final title = TextEditingController(text: widget.title);
  late final selected = widget.metrics.keys.toSet();
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> _export(bool save) async {
    if (busy) return;
    final render = context.findRenderObject() as RenderBox;
    final origin = render.localToGlobal(Offset.zero) & render.size;
    setState(() => busy = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final object =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await object.toImage(pixelRatio: 3);
      late final Uint8List png;
      try {
        png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
            .asUint8List();
      } finally {
        image.dispose();
      }
      if (!mounted) return;
      if (save) {
        await widget.gateway.save(png);
      } else {
        await widget.gateway.share(png, origin);
      }
      if (save && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Image saved to Photos.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not export the image. Check photo permissions or try sharing instead.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Share achievement')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Review exactly what you want to share. Personal account details and workout notes are excluded.',
        ),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Square')),
            ButtonSegment(value: true, label: Text('Story')),
          ],
          selected: {story},
          onSelectionChanged: busy
              ? null
              : (v) => setState(() => story = v.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: title,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Card title'),
          onChanged: (_) => setState(() {}),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final key in widget.metrics.keys)
              FilterChip(
                label: Text(key),
                selected: selected.contains(key),
                onSelected: busy
                    ? null
                    : (on) => setState(() {
                        if (on) {
                          selected.add(key);
                        } else {
                          selected.remove(key);
                        }
                      }),
              ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Include LiftFlow branding'),
          value: branding,
          onChanged: busy ? null : (v) => setState(() => branding = v),
        ),
        SizedBox(
          height: story ? 480 : 360,
          child: FittedBox(
            child: RepaintBoundary(
              key: boundary,
              child: SizedBox(
                width: 360,
                height: story ? 640 : 360,
                child: ColoredBox(
                  color: AppColors.background,
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.bolt,
                          color: AppColors.neonLime,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title.text.trim(),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 20),
                        for (final entry
                            in widget.metrics.entries
                                .where((e) => selected.contains(e.key))
                                .take(3))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                              '${entry.value}  ${entry.key}',
                              style: const TextStyle(
                                color: AppColors.neonLime,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (branding)
                          const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              'LIFTFLOW',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                letterSpacing: 3,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: busy ? null : () => _export(false),
          icon: const Icon(Icons.share_outlined),
          label: const Text('Share PNG'),
        ),
        OutlinedButton.icon(
          onPressed: busy ? null : () => _export(true),
          icon: const Icon(Icons.save_alt),
          label: const Text('Save image'),
        ),
      ],
    ),
  );
}
