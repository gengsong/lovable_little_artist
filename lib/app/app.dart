
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/theme/app_theme.dart';

import 'package:lovable_little_artist/app/studio_home.dart';

class LittleArtistVerseApp extends StatefulWidget {
  const LittleArtistVerseApp({super.key, this.store});

  final ArtistStore? store;

  @override
  State<LittleArtistVerseApp> createState() => _LittleArtistVerseAppState();
}

class _LittleArtistVerseAppState extends State<LittleArtistVerseApp> {
  late final ArtistStore _store = widget.store ?? LocalArtistStore();
  Locale? _locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr('小小画室 Little Art Studio'),
      locale: _locale,
      supportedLocales: StudioLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      home: StudioHome(
        store: _store,
        onLocaleChanged: (locale) => setState(() => _locale = locale),
      ),
    );
  }
}
