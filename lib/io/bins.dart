import 'dart:io';
import 'package:path/path.dart' as path;

import '../config.dart';

class ToolPaths {
  const ToolPaths({required this.ytDlp, required this.ffmpegDir});

  final String ytDlp;
  final String? ffmpegDir;
}

Future<ToolPaths?> resolveTools() async {
  if (Platform.isWindows) {
    final yt = path.join(binFolder, 'yt-dlp.exe');
    final ffmpeg = path.join(binFolder, 'ffmpeg.exe');
    if (File(yt).existsSync()) {
      return ToolPaths(
        ytDlp: yt,
        ffmpegDir: File(ffmpeg).existsSync() ? binFolder : null,
      );
    }
  }

  final yt = await _which(Platform.isWindows ? 'yt-dlp.exe' : 'yt-dlp');
  if (yt == null) {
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
    final result = await Process.run(command, [name]);
    if (result.exitCode != 0) {
      return null;
    }
    final line = result.stdout.toString().split(RegExp(r'\r?\n')).first.trim();
    if (line.isEmpty || !File(line).existsSync()) {
      return null;
    }
    return line;
  } catch (_) {
    return null;
  }
}
