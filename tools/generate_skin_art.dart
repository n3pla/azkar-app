// Dev-only asset generator for the Stone skin, using Pollinations.ai's free
// image-generation endpoint (no API key, no billing, no signup).
//
// Not part of the Flutter app or its build (lives outside lib/, nothing
// here is bundled into the web/Telegram Mini App output). Generates
// candidate images into tools/generated/ for manual review/crop/resize
// before you copy one into assets/skins/stone/ yourself.
//
// Uses only dart:io/dart:convert (no pub packages, no pub get needed).
//
// Usage (run with the `dart` that ships in the Flutter SDK):
//   dart tools/generate_skin_art.dart header_plate "a stretchable marble
//       title plate with ornate scrollwork end-caps, sandstone texture,
//       transparent background" --width=990 --height=252
//   dart tools/generate_skin_art.dart floral_accent "a 5x2 grid sprite
//       sheet of ten small pink lily flower accents, consistent lighting,
//       transparent background"
//
// The asset name only picks an output filename
// (tools/generated/<name>_<timestamp>.png) -- it does not fetch the
// current asset or enforce exact pixel dimensions (header_plate.png is
// 990x252, floral_accent.png is a 5x2 grid). Resize/crop the result
// yourself before promoting it into assets/skins/stone/.

import 'dart:io';
import 'dart:math';

Future<void> main(List<String> args) async {
  final positional = <String>[];
  var width = 1024;
  var height = 1024;

  for (final arg in args) {
    if (arg.startsWith('--width=')) {
      width = int.parse(arg.substring('--width='.length));
    } else if (arg.startsWith('--height=')) {
      height = int.parse(arg.substring('--height='.length));
    } else {
      positional.add(arg);
    }
  }

  if (positional.length != 2) {
    stderr.writeln(
      'Usage: dart tools/generate_skin_art.dart <asset_name> <prompt> '
      '[--width=W] [--height=H]',
    );
    exit(1);
  }
  final [assetName, prompt] = positional;

  final seed = Random().nextInt(1 << 31);
  final uri = Uri.parse(
    'https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}',
  ).replace(
    queryParameters: {
      'width': '$width',
      'height': '$height',
      'nologo': 'true',
      'seed': '$seed',
    },
  );

  print('Requesting: $uri');

  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 90);
  try {
    final request = await client.getUrl(uri);
    final response = await request.close().timeout(
      const Duration(seconds: 120),
    );

    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
    }

    if (response.statusCode != 200) {
      stderr.writeln(
        'Pollinations error (${response.statusCode}): '
        '${String.fromCharCodes(bytes)}',
      );
      exit(1);
    }

    final outputDir = Directory(
      '${File(Platform.script.toFilePath()).parent.path}/generated',
    );
    await outputDir.create(recursive: true);
    final outPath =
        '${outputDir.path}/${assetName}_'
        '${DateTime.now().millisecondsSinceEpoch}.png';
    await File(outPath).writeAsBytes(bytes);
    print('Saved $outPath (${bytes.length} bytes)');
  } finally {
    client.close();
  }
}
