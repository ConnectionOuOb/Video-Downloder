Uri? parseDownloadUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.startsWith('-')) {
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
  if (directory.trim().isEmpty) {
    return false;
  }
  if (directory.contains('\x00')) {
    return false;
  }
  return true;
}
