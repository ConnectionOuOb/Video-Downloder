import 'dart:io';
import 'package:path/path.dart' as path;

import '../config.dart';
import '../security/url.dart';

class ToolPaths {
  const ToolPaths({required this.ytDlp, required this.ffmpegDir});

  final String ytDlp;
  final String? ffmpegDir;
}

Future<ToolPaths?> resolveTools() async {
  if (Platform.isWindows) {
    final yt = path.join(binFolder, 'yt-dlp.exe');
    final ffmpeg = path.join(binFolder, 'ffmpeg.exe');
    if (File(yt).existsSync() && looksLikeYtDlpBinary(yt)) {
      return ToolPaths(
        ytDlp: yt,
        ffmpegDir: File(ffmpeg).existsSync() ? binFolder : null,
      );
    }
  }

  final yt = await _which(Platform.isWindows ? 'yt-dlp.exe' : 'yt-dlp');
  if (yt == null || !looksLikeYtDlpBinary(yt)) {
    return null;
  }
  final ffmpeg = await _which(Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg');
  return ToolPaths(
    ytDlp: yt,
    ffmpegDir: ffmpeg == null ? null : path.dirname(ffmpeg),
  );
}

Future<String?> _which(String name) async {
  final command = Platform.isWindows ? 'where' : 'which';
  try {
    final result = await Process.run(command, [name], runInShell: false);
    if (result.exitCode != 0) {
      return null;
    }
    final lines = result.stdout
        .toString()
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty);
    for (final line in lines) {
      if (File(line).existsSync()) {
        return line;
      }
    }
    return null;
  } catch (_) {
    return null;
  }
}
