import '../config.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

Future<void> copyFolder() async {
  if (!Platform.isWindows) {
    return;
  }

  final dirTemp = await getApplicationCacheDirectory();
  binFolder = dirTemp.path;
  await Directory(binFolder).create(recursive: true);

  for (final program in programWindows) {
    final from = '$binWindows/$program';
    final to = path.join(binFolder, program);
    await movePrograms(from, to, doChmod: program.endsWith('.exe'));
  }
}

Future<void> movePrograms(String from, String to,
    {bool doChmod = false}) async {
  try {
    final bytes = await rootBundle.load(from);
    final file = File(to);
    await file.create(recursive: true);
    await file.writeAsBytes(
      bytes.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      ),
    );
    if (doChmod && !Platform.isWindows) {
      await Process.run('chmod', ['+x', to], runInShell: false);
    }
  } catch (_) {
    // Missing bundled tools are reported later when a download starts.
  }
}
