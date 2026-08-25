import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:lovable_little_artist/data/models/drawing_stroke.dart';

import 'package:lovable_little_artist/features/drawing/native_canvas_painter.dart';

Future<Uint8List> renderDrawingPng(
  List<DrawingStroke> strokes,
  Size size,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.scale(2);
  NativeCanvasPainter(strokes: strokes).paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    math.max(1, (size.width * 2).round()),
    math.max(1, (size.height * 2).round()),
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  if (data == null) throw StateError('无法生成作品图片');
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}
