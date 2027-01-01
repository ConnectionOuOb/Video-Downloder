import 'dart:async';
import 'dart:convert';
import 'dart:io';

class CapturedProcess {
  const CapturedProcess({
    required this.exitCode,
    required this.stdoutText,
    required this.stderrText,
    required this.timedOut,
    required this.cancelled,
  });

  final int exitCode;
  final String stdoutText;
  final String stderrText;
  final bool timedOut;
  final bool cancelled;
}

/// Starts [executable] with an argument list (never a shell) and drains
/// stdout and stderr at the same time so a full pipe cannot deadlock.
Future<CapturedProcess> runCapturedProcess(
  String executable,
  List<String> arguments, {
  Duration timeout = const Duration(hours: 6),
  void Function(Process process)? onStarted,
  bool Function()? isCancelled,
}) async {
  final process = await Process.start(
    executable,
    arguments,
    runInShell: false,
  );
  onStarted?.call(process);

  final stdoutFuture = process.stdout.transform(utf8.decoder).join();
  final stderrFuture = process.stderr.transform(utf8.decoder).join();

  var timedOut = false;
  var cancelled = false;
  int exitCode;
  try {
    exitCode = await process.exitCode.timeout(
      timeout,
      onTimeout: () {
        timedOut = true;
        process.kill();
        return -1;
      },
    );
  } on TimeoutException {
    timedOut = true;
    process.kill();
    exitCode = -1;
  }

  if (isCancelled?.call() == true) {
    cancelled = true;
    process.kill();
  }

  final stdoutText = await stdoutFuture;
  final stderrText = await stderrFuture;
  if (isCancelled?.call() == true) {
    cancelled = true;
  }
  return CapturedProcess(
    exitCode: exitCode,
    stdoutText: stdoutText,
    stderrText: stderrText,
    timedOut: timedOut,
    cancelled: cancelled,
  );
}

void killProcess(Process? process) {
  if (process == null) {
    return;
  }
  process.kill();
}
