import 'package:flutter_test/flutter_test.dart';
import 'package:video_downloader/security/url.dart';

void main() {
  test('accepts http and https URLs', () {
    expect(parseDownloadUrl('https://example.com/watch?v=1'), isNotNull);
    expect(parseDownloadUrl(' http://example.com/a '), isNotNull);
  });

  test('rejects unsafe or incomplete URLs', () {
    expect(parseDownloadUrl(''), isNull);
    expect(parseDownloadUrl('-o'), isNull);
    expect(parseDownloadUrl('file:///etc/passwd'), isNull);
    expect(parseDownloadUrl('javascript:alert(1)'), isNull);
    expect(parseDownloadUrl('https://user:pass@example.com/a'), isNull);
    expect(parseDownloadUrl('not a url'), isNull);
  });

  test('save directory must be non-empty', () {
    expect(isSafeSaveDirectory(''), isFalse);
    expect(isSafeSaveDirectory('/tmp/videos'), isTrue);
  });
}
