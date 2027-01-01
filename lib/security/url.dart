const int maxDownloadUrlLength = 2048;

final _blockedUrlChars = RegExp(r'[\x00-\x20\x7F]');
final _blockedPathChars = RegExp(r'[\x00\n\r]');

Uri? parseDownloadUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.length > maxDownloadUrlLength) {
    return null;
  }
  if (trimmed.startsWith('-') || _blockedUrlChars.hasMatch(trimmed)) {
    return null;
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null) {
    return null;
  }
  if (uri.scheme != 'http' && uri.scheme != 'https') {
    return null;
  }
  if (uri.host.isEmpty) {
    return null;
  }
  if (uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri;
}

bool isSafeSaveDirectory(String directory) {
  final trimmed = directory.trim();
  if (trimmed.isEmpty) {
    return false;
  }
  if (_blockedPathChars.hasMatch(trimmed)) {
    return false;
  }
  return true;
}

bool looksLikeYtDlpBinary(String filePath) {
  final normalized = filePath.replaceAll('\\', '/');
  final name = normalized.split('/').last.toLowerCase();
  return name == 'yt-dlp' ||
      name == 'yt-dlp.exe' ||
      name.startsWith('yt-dlp.') ||
      name.startsWith('yt-dlp_');
}

String escapeYtDlpOutputDir(String directory) {
  return directory.replaceAll('%', '%%');
}
