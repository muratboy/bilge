<div align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="128" alt="Yedi Bilge app icon">
  <h1>Yedi Bilge</h1>
  <p><a href="README.md">Türkçe</a> · <b>English</b></p>
</div>

An Android and Linux app that lets you learn any topic level by level, through play.
You choose the topic, an AI generates the content based on a **template**, and Yedi Bilge turns it into a game.

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1.png" width="180" alt="Learning path and Tarçın">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2.png" width="180" alt="Course creation screen">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4.png" width="180" alt="Profile screen and Puhu">
</p>

## Features

<img align="right" width="89" src="docs/images/puhu.png" alt="Puhu reading a book">

- Courses on any topic, tailored to your level.
- Have any AI chat write a course from a template, or generate it right in the app with your own API key.
- 10 question types such as multiple choice, true/false, fill-in-the-blank, matching, and ordering, plus info cards and flashcards; support for formulas, charts, and text-to-speech.
- On Android, text-to-speech uses the phone's speech engine; on phones without Google's speech engine, a free engine such as SherpaTTS can be installed from F-Droid for a natural voice.
- Levels, XP, streaks, badges, and the ability to test out of units you already know.
- Spaced repetition: due questions and past mistakes resurface in daily reviews.
- Lessons work offline; no accounts, ads, or tracking.
- Turkish and English interface, light and dark themes.
- Share courses as a single file or a bundle.

<br clear="right">

## Creating a course

<img align="right" width="130" src="docs/images/sekiz.png" alt="Sekiz looking at a test tube">

1. Enter your topic and level.
2. Copy the template and paste it into any AI chat, or generate directly with your API key.
3. Paste the output into Yedi Bilge.

<br clear="right">

## Team

Yedi Bilge has a team of seven mascots. On first launch you pick your companion, and the mascots take turns hosting the units.

| <img src="docs/images/puhu.png" height="90" alt="Puhu"><br>Puhu | <img src="docs/images/tarcin.png" height="90" alt="Tarçın"><br>Tarçın | <img src="docs/images/zifir.png" height="90" alt="Zifir"><br>Zifir | <img src="docs/images/tosbi.png" height="90" alt="Tosbi"><br>Tosbi | <img src="docs/images/pasa.png" height="90" alt="Paşa"><br>Paşa | <img src="docs/images/sekiz.png" height="90" alt="Sekiz"><br>Sekiz | <img src="docs/images/dalga.png" height="90" alt="Dalga"><br>Dalga |
| :-: | :-: | :-: | :-: | :-: | :-: | :-: |

## About the name

*Yedi Bilge* means "Seven Sages" in Turkish — one for each of the seven mascots. The app keeps the name **Yedi Bilge** in every language.

## Sharing courses

<img align="right" width="105" src="docs/images/tarcin.png" alt="Tarçın looking through binoculars">

A course is shared as a single `.bilge.json` file. When the recipient taps the file, Yedi Bilge opens and asks whether to add it. Content from shared courses is never run as code.

<br clear="right">

## Building from source

Flutter is required to build and run the app.

```sh
flutter pub get
flutter run
flutter build apk --release
flutter build linux --release
```

Text-to-speech on Linux: The Piper engine is bundled inside the AppImage; speech is performed using Piper natural voices downloaded from within the app (Profile › Natural voices), and listening steps can be skipped for languages without a downloaded voice. Third-party licenses in the AppImage are located under `usr/share/doc/bilge/`.

To package a standalone Linux AppImage (requires `cmake` and `appimagetool`):

```sh
./linux/packaging/build-appimage.sh
```

## License

© 2026 Murat Boy

Yedi Bilge is free software: you can use, modify and redistribute it under the terms of the GNU General Public License, version 3 or (at your option) any later version (GPL-3.0-or-later). It comes with no warranty; see [LICENSE](LICENSE).

The Nunito fonts are distributed under the SIL Open Font License 1.1: [assets/fonts/OFL.txt](assets/fonts/OFL.txt).

## Development note

Yedi Bilge was developed with the help of AI coding tools. Most of the code, tests, documentation, and packaging scripts were written with AI assistance; design decisions, review, and device testing are my own.
