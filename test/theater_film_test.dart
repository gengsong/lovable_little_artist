import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/features/animation/theater_film_renderer.dart';
import 'package:lovable_little_artist/features/animation/theater_gif_encoder.dart';
import 'package:lovable_little_artist/features/animation/theater_models.dart';

TheaterActProject act({
  int lastPointMs = 2400,
  List<TheaterActionCue> cues = const [],
  TheaterBackground background = TheaterBackground.forest,
}) => TheaterActProject(
  background: background,
  points: [
    const TheaterMotionPoint(milliseconds: 0, x: .2, y: .5),
    TheaterMotionPoint(milliseconds: lastPointMs, x: .8, y: .4),
  ],
  cues: cues,
);

TheaterProject project({List<TheaterActProject>? acts}) => TheaterProject(
  id: 'film-test',
  storyId: theaterStories.first.id,
  artworkId: 'art',
  acts: acts ?? [act(), act(lastPointMs: 1500), act(lastPointMs: 900)],
);

const sampleArtwork = GalleryArtwork(
  id: 'art',
  title: 'sample',
  createdLabel: 'now',
  color: Color(0xFFFFE0B2),
  kind: SketchKind.cat,
);

void main() {
  test('interpolates the actor between recorded points', () {
    final single = act(lastPointMs: 1000);

    expect(theaterPositionAt(single, 0).dx, closeTo(.2, 1e-9));
    expect(theaterPositionAt(single, 500).dx, closeTo(.5, 1e-9));
    expect(theaterPositionAt(single, 1000).dx, closeTo(.8, 1e-9));
    // Past the end the actor holds its final pose rather than snapping back.
    expect(theaterPositionAt(single, 9000).dx, closeTo(.8, 1e-9));
  });

  test('an act with no points keeps the actor centre stage', () {
    final empty = TheaterActProject(background: TheaterBackground.sky);
    expect(theaterPositionAt(empty, 1200), const Offset(.5, .56));
    expect(theaterCueAt(empty, 1200), isNull);
  });

  test('cue window fades in and out around the cue time', () {
    final withCue = act(
      cues: const [
        TheaterActionCue(milliseconds: 1000, action: TheaterAction.spin),
      ],
    );

    expect(theaterCueAt(withCue, 1000)?.$1, TheaterAction.spin);
    expect(theaterCueAt(withCue, 1000)?.$2, closeTo(1, 1e-9));
    expect(theaterCueAt(withCue, 1000 + theaterCueWindowMs ~/ 2)?.$2,
        closeTo(.5, .01));
    expect(theaterCueAt(withCue, 1000 + theaterCueWindowMs + 1), isNull);
  });

  test('content length trims the trailing freeze but honours cues', () {
    expect(theaterActContentMs(act(lastPointMs: 1800)), 1800);
    // A cue near the end extends the act so its animation is not cut off.
    expect(
      theaterActContentMs(
        act(
          lastPointMs: 1800,
          cues: const [
            TheaterActionCue(milliseconds: 2600, action: TheaterAction.magic),
          ],
        ),
      ),
      2600 + theaterCueWindowMs,
    );
    // Never longer than one act, no matter how late a cue was recorded.
    expect(
      theaterActContentMs(
        act(
          lastPointMs: 4900,
          cues: const [
            TheaterActionCue(milliseconds: 4900, action: TheaterAction.jump),
          ],
        ),
      ),
      theaterActDuration.inMilliseconds,
    );
  });

  // Deliberately plain test() rather than testWidgets(): reading pixels back
  // off an offscreen picture with toByteData kills the test process (exit 137)
  // inside the testWidgets binding, whatever byte format is asked for. None of
  // these cases need a widget tree anyway.
  test('renders every act into frames of one size', () async {
    final actor = await TheaterFilmRenderer.actorImage(sampleArtwork);
    addTearDown(actor.dispose);

    final film = await TheaterFilmRenderer.render(
      project: project(),
      actor: actor,
    );

    expect(film.width, TheaterFilmRenderer.longEdge);
    expect(film.height, (TheaterFilmRenderer.longEdge / (4 / 3)).round());
    expect(film.frames, isNotEmpty);
    for (final frame in film.frames) {
      expect(frame.rgba.length, film.width * film.height * 4);
      expect(frame.durationMs, greaterThan(0));
    }
    // Three acts of 2400 / 1500 / 900 ms; the last is padded up to the minimum
    // so a barely-directed act still appears in the film.
    final frameMs = (1000 / TheaterFilmRenderer.fps).round();
    expect(
      film.frames.length,
      (2400 / frameMs).ceil() +
          (1500 / frameMs).ceil() +
          (TheaterFilmRenderer.minimumActMs / frameMs).ceil(),
    );
  });

  test('sample artwork without a bitmap still renders an actor', () async {
    final actor = await TheaterFilmRenderer.actorImage(sampleArtwork);
    addTearDown(actor.dispose);

    expect(actor.width, greaterThan(0));
    expect(actor.height, greaterThan(0));
  });

  test('encodes rendered frames into an animated GIF', () async {
    final actor = await TheaterFilmRenderer.actorImage(sampleArtwork);
    addTearDown(actor.dispose);

    final film = await TheaterFilmRenderer.render(
      project: project(acts: [act(lastPointMs: 1300)]),
      actor: actor,
    );
    // Encoded on this isolate rather than through compute(): the production
    // path uses compute, but the encoder itself is what needs asserting.
    final bytes = encodeTheaterGif(
      TheaterGifRequest(
        frames: [for (final frame in film.frames) frame.rgba],
        durationsMs: [for (final frame in film.frames) frame.durationMs],
        width: film.width,
        height: film.height,
      ),
    );

    expect(String.fromCharCodes(bytes.sublist(0, 6)), 'GIF89a');
    // Little-endian canvas size in the logical screen descriptor.
    expect(bytes[6] | (bytes[7] << 8), film.width);
    expect(bytes[8] | (bytes[9] << 8), film.height);
    expect(bytes.last, 0x3B); // GIF trailer
    expect(bytes.length, greaterThan(1024));
    // A short film clears the budget on the first rung, so it must not have
    // been scaled down: quality is only traded away when size demands it.
    expect(bytes.length, lessThanOrEqualTo(TheaterGifEncoder.maxBytes));
  });

  test('a full-length film is stepped down under the share size budget', () {
    // Three fully directed acts are the worst case a parent can produce. At
    // full resolution this overshoots what a chat app will accept, so the
    // encoder must fall back rather than hand over an unsendable file.
    const width = 480;
    const height = 360;
    final frames = <Uint8List>[];
    final durations = <int>[];
    for (var index = 0; index < 132; index++) {
      final rgba = Uint8List(width * height * 4);
      for (var pixel = 0; pixel < width * height; pixel++) {
        // Noisy on purpose: flat fills compress to almost nothing and would
        // pass the budget without exercising the fallback at all.
        rgba[pixel * 4] = (pixel * 7 + index * 31) & 0xFF;
        rgba[pixel * 4 + 1] = (pixel * 13 + index * 17) & 0xFF;
        rgba[pixel * 4 + 2] = (pixel * 3 + index * 61) & 0xFF;
        rgba[pixel * 4 + 3] = 0xFF;
      }
      frames.add(rgba);
      durations.add(83);
    }

    final bytes = encodeTheaterGif(
      TheaterGifRequest(
        frames: frames,
        durationsMs: durations,
        width: width,
        height: height,
      ),
    );

    expect(String.fromCharCodes(bytes.sublist(0, 6)), 'GIF89a');
    // Scaled down, so the canvas in the header is smaller than what was fed in.
    expect(bytes[6] | (bytes[7] << 8), lessThan(width));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('encoding an empty film is rejected rather than silently empty', () {
    expect(
      () => encodeTheaterGif(
        TheaterGifRequest(
          frames: const <Uint8List>[],
          durationsMs: const <int>[],
          width: 10,
          height: 10,
        ),
      ),
      throwsArgumentError,
    );
  });
}
