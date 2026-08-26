import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/features/animation/theater_models.dart';
import 'package:lovable_little_artist/features/animation/theater_stage_painter.dart';
import 'package:lovable_little_artist/shared/widgets/sketch_painter.dart';

/// One rendered frame of the film.
class TheaterFilmFrame {
  const TheaterFilmFrame({required this.rgba, required this.durationMs});

  /// Straight RGBA bytes, `width * height * 4` long.
  final Uint8List rgba;
  final int durationMs;
}

/// A finished, in-memory film ready to be encoded.
class TheaterFilm {
  const TheaterFilm({
    required this.frames,
    required this.width,
    required this.height,
  });

  final List<TheaterFilmFrame> frames;
  final int width;
  final int height;

  int get totalMs =>
      frames.fold<int>(0, (sum, frame) => sum + frame.durationMs);
}

/// Renders the three acts into frames off-screen.
///
/// Deliberately independent of the widget tree: rasterising the live stage via
/// RepaintBoundary would capture whatever is on screen at that instant, so it
/// could only ever record in real time and would bake in overlay chrome such as
/// the act badge. Painting straight onto a [ui.PictureRecorder] lets one tap
/// produce the whole film in well under a second, with nothing but the stage
/// and the actor in it.
class TheaterFilmRenderer {
  const TheaterFilmRenderer._();

  /// Frames per second of the exported film.
  ///
  /// 12 is the classic hand-drawn animation rate: high enough that motion reads
  /// as smooth, low enough that a three act film stays a shareable few hundred
  /// KB instead of several MB over a messaging app.
  static const fps = 12;

  /// Long edge of the exported frame, in pixels.
  ///
  /// 480 keeps the GIF palette work fast on a low-end tablet while still
  /// looking sharp in a chat bubble. Larger frames mostly buy file size.
  static const longEdge = 480;

  /// Minimum time an act contributes, so a barely-directed act is still seen.
  static const minimumActMs = 1200;

  /// Rasterises the chosen artwork once, for reuse across every frame.
  ///
  /// Decoding per frame would repeat the same PNG decode dozens of times and
  /// dominate the export cost.
  static Future<ui.Image> actorImage(GalleryArtwork artwork) async {
    final bytes = artwork.pngBytes;
    if (bytes != null) {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    }
    // Sample artwork has no bitmap, only a painter. Rasterising it here means a
    // child who has not saved a drawing yet can still export a film instead of
    // hitting an error they cannot act on.
    const side = 320;
    const bounds = Rect.fromLTWH(0, 0, 320, 320);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, bounds);
    canvas.drawRect(bounds, Paint()..color = artwork.color);
    SketchPainter(
      artwork.kind ?? SketchKind.sun,
    ).paint(canvas, bounds.size);
    final picture = recorder.endRecording();
    // Awaited before disposing: toImage is asynchronous and reading a disposed
    // picture crashes the engine rather than throwing a Dart error.
    final image = await picture.toImage(side, side);
    picture.dispose();
    return image;
  }

  static Future<TheaterFilm> render({
    required TheaterProject project,
    required ui.Image actor,
    double aspectRatio = 4 / 3,
  }) async {
    final width = longEdge;
    final height = (longEdge / aspectRatio).round();
    final size = Size(width.toDouble(), height.toDouble());
    final frameMs = (1000 / fps).round();

    final frames = <TheaterFilmFrame>[];
    for (final act in project.acts) {
      // Trim the trailing freeze, but never below the minimum: an act the child
      // only tapped once still deserves to appear in their film.
      final contentMs = math.max(theaterActContentMs(act), minimumActMs);
      final frameCount = math.max(1, (contentMs / frameMs).ceil());
      for (var index = 0; index < frameCount; index++) {
        final image = await _paintFrame(
          act: act,
          actor: actor,
          size: size,
          milliseconds: index * frameMs,
        );
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        image.dispose();
        if (data == null) {
          throw StateError('Unable to rasterise theater frame');
        }
        frames.add(
          TheaterFilmFrame(
            rgba: data.buffer.asUint8List(
              data.offsetInBytes,
              data.lengthInBytes,
            ),
            durationMs: frameMs,
          ),
        );
      }
    }

    return TheaterFilm(frames: frames, width: width, height: height);
  }

  static Future<ui.Image> _paintFrame({
    required TheaterActProject act,
    required ui.Image actor,
    required Size size,
    required int milliseconds,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & size);

    TheaterStagePainter(act.background).paint(canvas, size);

    final position = theaterPositionAt(act, milliseconds);
    final cue = theaterCueAt(act, milliseconds);

    // The actor card keeps the same proportions as the on-screen stage so the
    // exported film is recognisably the one the child rehearsed.
    final cardWidth = size.width * .30;
    final cardHeight = cardWidth * (138 / 158);
    final center = Offset(
      position.dx * size.width,
      position.dy * size.height,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    _applyCue(canvas, cue);
    _drawActorCard(canvas, actor, Size(cardWidth, cardHeight));
    canvas.restore();

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      size.width.round(),
      size.height.round(),
    );
    picture.dispose();
    return image;
  }

  /// Mirrors the on-screen cue transforms, in canvas space around the origin.
  static void _applyCue(Canvas canvas, (TheaterAction, double)? cue) {
    if (cue == null) return;
    final value = Curves.easeOut.transform(cue.$2.clamp(0.0, 1.0));
    switch (cue.$1) {
      case TheaterAction.jump:
        canvas.translate(0, -math.sin(value * math.pi) * 70);
      case TheaterAction.blink:
        canvas.scale(1, value > .35 ? .12 : 1);
      case TheaterAction.spin:
        canvas.rotate(value * math.pi * 2);
      case TheaterAction.fly:
        canvas.translate(0, -math.sin(value * math.pi) * 45);
        canvas.rotate(math.sin(value * math.pi) * .18);
      case TheaterAction.magic:
        final scale = 1 + math.sin(value * math.pi) * .22;
        canvas.scale(scale, scale);
    }
  }

  static void _drawActorCard(Canvas canvas, ui.Image actor, Size card) {
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: card.width,
      height: card.height,
    );
    final rounded = RRect.fromRectAndRadius(rect, const Radius.circular(18));

    canvas.drawRRect(
      rounded.shift(const Offset(0, 5)),
      Paint()
        ..color = Colors.black.withValues(alpha: .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawRRect(
      rounded,
      Paint()..color = Colors.white.withValues(alpha: .94),
    );

    // Contain rather than cover: cropping a child's drawing to fill a frame is
    // exactly the kind of edit that makes them say "that's not my picture".
    final inner = rect.deflate(5);
    final scale = math.min(
      inner.width / actor.width,
      inner.height / actor.height,
    );
    final drawn = Rect.fromCenter(
      center: inner.center,
      width: actor.width * scale,
      height: actor.height * scale,
    );
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(inner, const Radius.circular(14)),
    );
    canvas.drawImageRect(
      actor,
      Rect.fromLTWH(0, 0, actor.width.toDouble(), actor.height.toDouble()),
      drawn,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }
}
