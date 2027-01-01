import 'package:path/path.dart' as path;

import '../security/url.dart';

List<String> buildYtDlpArgs({
  required String url,
  required String saveTo,
  String? ffmpegDir,
}) {
  final outputTemplate = path.join(
    escapeYtDlpOutputDir(saveTo),
    '%(title).80B [%(id)s].%(ext)s',
  );
  return <String>[
    '--ignore-config',
    '--no-playlist',
    '--restrict-filenames',
    '--no-mtime',
    '--no-overwrites',
    '--newline',
    '-o',
    outputTemplate,
    if (ffmpegDir != null && ffmpegDir.isNotEmpty) ...[
      '--ffmpeg-location',
      ffmpegDir,
    ],
    '--',
    url,
  ];
}
