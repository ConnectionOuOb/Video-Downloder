import 'dart:io';

import '../security/url.dart';
import 'args.dart';
import 'bins.dart';
import 'process_run.dart';

class DownloadResult {
  const DownloadResult({required this.ok, required this.message});

  final bool ok;
  final String message;
}

class DownloadController {
  Process? _process;
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void reset() {
    _cancelled = false;
    _process = null;
  }

  void cancel() {
    _cancelled = true;
    killProcess(_process);
  }

  Future<DownloadResult> run(String url, String saveTo) {
    return runYtDlp(url, saveTo, controller: this);
  }

  void attach(Process process) {
    _process = process;
    if (_cancelled) {
      killProcess(process);
    }
  }

  void detach() {
    _process = null;
  }
}

Future<DownloadResult> runYtDlp(
  String url,
  String saveTo, {
  DownloadController? controller,
}) async {
  final uri = parseDownloadUrl(url);
  if (uri == null) {
    return const DownloadResult(ok: false, message: 'invalid_url');
  }
  if (!isSafeSaveDirectory(saveTo)) {
    return const DownloadResult(ok: false, message: 'invalid_folder');
  }
  final directory = Directory(saveTo);
  if (!directory.existsSync()) {
    return const DownloadResult(ok: false, message: 'invalid_folder');
  }

  if (controller?.isCancelled == true) {
    return const DownloadResult(ok: false, message: 'cancelled');
  }

  final tools = await resolveTools();
  if (tools == null || !looksLikeYtDlpBinary(tools.ytDlp)) {
    return const DownloadResult(ok: false, message: 'missing_tools');
  }

  final args = buildYtDlpArgs(
    url: uri.toString(),
    saveTo: saveTo,
    ffmpegDir: tools.ffmpegDir,
  );

  try {
    final captured = await runCapturedProcess(
      tools.ytDlp,
      args,
      onStarted: controller?.attach,
      isCancelled: () => controller?.isCancelled ?? false,
    );
    controller?.detach();
    if (captured.cancelled || controller?.isCancelled == true) {
      return const DownloadResult(ok: false, message: 'cancelled');
    }
    if (captured.timedOut) {
      return const DownloadResult(ok: false, message: 'timeout');
    }
    if (captured.exitCode == 0) {
      return const DownloadResult(ok: true, message: 'ok');
    }
    return const DownloadResult(ok: false, message: 'download_failed');
  } catch (_) {
    controller?.detach();
    if (controller?.isCancelled == true) {
      return const DownloadResult(ok: false, message: 'cancelled');
    }
    return const DownloadResult(ok: false, message: 'download_failed');
  }
}
