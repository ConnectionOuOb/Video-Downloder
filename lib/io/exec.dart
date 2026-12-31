import 'dart:io';
import 'package:path/path.dart' as path;

import '../security/url.dart';
import 'bins.dart';

class DownloadResult {
  const DownloadResult({required this.ok, required this.message});

  final bool ok;
  final String message;
}

Future<DownloadResult> runYtDlp(String url, String saveTo) async {
  final uri = parseDownloadUrl(url);
  if (uri == null) {
    return const DownloadResult(ok: false, message: 'invalid_url');
  }
  if (!isSafeSaveDirectory(saveTo) || !Directory(saveTo).existsSync()) {
    return const DownloadResult(ok: false, message: 'invalid_folder');
  }

  final tools = await resolveTools();
  if (tools == null) {
    return const DownloadResult(ok: false, message: 'missing_tools');
  }

  final outputTemplate = path.join(saveTo, '%(title).80s.%(ext)s');
  final args = <String>[
    '--no-playlist',
    '--restrict-filenames',
    '--no-mtime',
    '-o',
    outputTemplate,
    if (tools.ffmpegDir != null) ...['--ffmpeg-location', tools.ffmpegDir!],
    '--',
    uri.toString(),
  ];

  try {
    final result = await Process.run(tools.ytDlp, args);
    if (result.exitCode == 0) {
      return const DownloadResult(ok: true, message: 'ok');
    }
    return DownloadResult(ok: false, message: result.stderr.toString());
  } catch (e) {
    return DownloadResult(ok: false, message: e.toString());
  }
}
