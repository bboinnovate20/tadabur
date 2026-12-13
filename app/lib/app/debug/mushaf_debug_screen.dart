import 'dart:convert';

import 'package:dk_mushaf/dk_mushaf.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens_ext.dart';

/// Page geometry the engine was tuned on (DigitalKhatt/mushaf-android).
const mushafPageAspect = 1080 / 1700;

/// Loads the shaper and the page 293 fixture (DigitalKhatt's 1441 Madinah text).
Future<(DkShaper, List<String>)> loadPage293() async {
  final shaper = await DkShaper.load();
  final json = await rootBundle.loadString(page293FixtureAsset);
  return (shaper, (jsonDecode(json) as List).cast<String>());
}

/// Debug-only: Madinah page 293 drawn by the dk_mushaf engine, to check it
/// against the spike. Replaced by the Quran feature's page view.
class MushafDebugScreen extends StatefulWidget {
  const MushafDebugScreen({super.key});

  @override
  State<MushafDebugScreen> createState() => _MushafDebugScreenState();
}

class _MushafDebugScreenState extends State<MushafDebugScreen> {
  final _page = loadPage293();
  var _justify = true;
  var _tajweed = true;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Scaffold(
      appBar: AppBar(title: const Text('Mushaf · page 293')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(t.space.m),
          children: [
            Wrap(
              spacing: t.space.s,
              children: [
                FilterChip(
                  label: const Text('Justified'),
                  selected: _justify,
                  onSelected: (v) => setState(() => _justify = v),
                ),
                FilterChip(
                  label: const Text('Tajweed'),
                  selected: _tajweed,
                  onSelected: (v) => setState(() => _tajweed = v),
                ),
              ],
            ),
            SizedBox(height: t.space.m),
            MushafPage(future: _page, justify: _justify, tajweed: _tajweed),
            SizedBox(height: t.space.s),
            Text(
              "DigitalKhatt's 1441 Madinah text (debug fixture), drawn with the HarfBuzz fork.",
              style: t.text.caption.copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One mushaf page on the theme's surface, sized to the page aspect ratio.
class MushafPage extends StatelessWidget {
  const MushafPage({
    super.key,
    required this.future,
    this.justify = true,
    this.tajweed = true,
  });

  final Future<(DkShaper, List<String>)> future;
  final bool justify, tajweed;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = t.color;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(t.radius.card),
        border: Border.all(color: c.line),
      ),
      padding: EdgeInsets.all(t.space.s),
      child: AspectRatio(
        aspectRatio: mushafPageAspect,
        child: FutureBuilder(
          future: future,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: Text(
                  '${snap.error}',
                  style: t.text.caption.copyWith(color: c.ink),
                ),
              );
            }
            final data = snap.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return CustomPaint(
              painter: MushafPagePainter(
                shaper: data.$1,
                lines: data.$2,
                justify: justify,
                tajweed: tajweed,
                ink: c.ink,
              ),
            );
          },
        ),
      ),
    );
  }
}
