import 'package:flutter/material.dart';

class LocaleChoice {
  const LocaleChoice({required this.label, required this.locale});

  final String label;
  final Locale locale;
}

const List<LocaleChoice> supportedLocaleEntries = [
  LocaleChoice(label: '中文', locale: Locale('zh', 'TW')),
  LocaleChoice(label: 'English', locale: Locale('en', 'US')),
];

const Map<String, Locale> supportedLocales = {
  '中文': Locale('zh', 'TW'),
  'English': Locale('en', 'US'),
};

String binFolder = '';
const String binWindows = 'assets/bin/Windows_x64';
const List<String> programWindows = [
  'ffmpeg.exe',
  'yt-dlp.exe',
  'avcodec-61.dll',
  'avdevice-61.dll',
  'avfilter-10.dll',
  'avformat-61.dll',
  'avutil-59.dll',
  'postproc-58.dll',
  'swresample-5.dll',
  'swscale-8.dll',
];
