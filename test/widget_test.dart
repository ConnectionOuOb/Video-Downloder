import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_downloader/config.dart';
import 'package:video_downloader/downloader.dart';
import 'package:video_downloader/io/args.dart';
import 'package:video_downloader/io/exec.dart';
import 'package:video_downloader/io/process_run.dart';
import 'package:video_downloader/security/url.dart';
import 'package:video_downloader/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('accepts http and https URLs', () {
    expect(parseDownloadUrl('https://example.com/watch?v=1'), isNotNull);
    expect(parseDownloadUrl(' http://example.com/a '), isNotNull);
    expect(parseDownloadUrl('HTTPS://example.com/a'), isNotNull);
  });

  test('rejects unsafe or incomplete URLs', () {
    expect(parseDownloadUrl(''), isNull);
    expect(parseDownloadUrl('-o'), isNull);
    expect(parseDownloadUrl('--exec'), isNull);
    expect(parseDownloadUrl('file:///etc/passwd'), isNull);
    expect(parseDownloadUrl('javascript:alert(1)'), isNull);
    expect(parseDownloadUrl('https://user:pass@example.com/a'), isNull);
    expect(parseDownloadUrl('not a url'), isNull);
    expect(parseDownloadUrl('https://example.com/a b'), isNull);
    expect(parseDownloadUrl('https://example.com/foo\nbar'), isNull);
    expect(parseDownloadUrl('https://example.com/${'a' * 2100}'), isNull);
  });

  test('save directory must be non-empty and free of control characters', () {
    expect(isSafeSaveDirectory(''), isFalse);
    expect(isSafeSaveDirectory('/tmp/videos'), isTrue);
    expect(isSafeSaveDirectory('/tmp/my videos'), isTrue);
    expect(isSafeSaveDirectory('/tmp/videos\n/etc'), isFalse);
    expect(isSafeSaveDirectory('/tmp/\x00videos'), isFalse);
  });

  test('yt-dlp arguments keep the URL behind a terminator', () {
    final args = buildYtDlpArgs(
      url: 'https://example.com/watch?v=1',
      saveTo: '/tmp/save%dir',
      ffmpegDir: '/usr/bin',
    );
    expect(args.contains('--ignore-config'), isTrue);
    expect(args.contains('--no-playlist'), isTrue);
    expect(args.contains('--no-overwrites'), isTrue);
    expect(args.contains('--restrict-filenames'), isTrue);
    expect(args[args.length - 2], '--');
    expect(args.last, 'https://example.com/watch?v=1');
    expect(args, isNot(contains('--exec')));
    final output = args[args.indexOf('-o') + 1];
    expect(output.contains('%%dir'), isTrue);
    expect(output.contains('[%(id)s]'), isTrue);
  });

  test('only yt-dlp binary names are accepted', () {
    expect(looksLikeYtDlpBinary('/usr/bin/yt-dlp'), isTrue);
    expect(looksLikeYtDlpBinary(r'C:\tools\yt-dlp.exe'), isTrue);
    expect(looksLikeYtDlpBinary('/tmp/yt-dlp_linux'), isTrue);
    expect(looksLikeYtDlpBinary('/usr/bin/bash'), isFalse);
    expect(looksLikeYtDlpBinary('/tmp/ffmpeg'), isFalse);
  });

  test('runYtDlp rejects bad URLs and missing folders before spawning',
      () async {
    final badUrl =
        await runYtDlp('file:///etc/passwd', Directory.systemTemp.path);
    expect(badUrl.ok, isFalse);
    expect(badUrl.message, 'invalid_url');

    final missing = await runYtDlp(
      'https://example.com/watch?v=1',
      '${Directory.systemTemp.path}/video-downloader-missing-folder',
    );
    expect(missing.ok, isFalse);
    expect(missing.message, 'invalid_folder');
  });

  test('concurrent stdout and stderr drain does not deadlock', () async {
    final captured = await runCapturedProcess(
      'python3',
      [
        '-c',
        'import sys; sys.stdout.write("o"*200000); sys.stderr.write("e"*200000);',
      ],
      timeout: const Duration(seconds: 15),
    );
    expect(captured.exitCode, 0);
    expect(captured.stdoutText.length, 200000);
    expect(captured.stderrText.length, 200000);
    expect(captured.timedOut, isFalse);
  });

  testWidgets('home shows URL field, folder action, and download button',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: supportedLocales.values.toList(),
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('zh', 'TW'),
        child: Builder(
          builder: (context) {
            return MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: const YouTubeDownloader(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('影片下載器'), findsOneWidget);
    expect(find.text('影片網址'), findsOneWidget);
    expect(find.text('選擇要儲存影片的資料夾'), findsOneWidget);
    expect(find.text('尚未選擇儲存資料夾。'), findsOneWidget);
    expect(find.text('下載'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'file:///etc/passwd');
    await tester.pump();
    final downloadButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, '下載'),
    );
    expect(downloadButton.onPressed, isNull);
  });
}
