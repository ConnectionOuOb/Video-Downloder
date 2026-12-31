import 'config.dart';
import 'io/copy.dart';
import 'io/exec.dart';
import 'io/picker.dart';
import 'security/url.dart';
import 'ui/dialog.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class YouTubeDownloader extends StatefulWidget {
  const YouTubeDownloader({super.key});

  @override
  State<YouTubeDownloader> createState() => _YouTubeDownloaderState();
}

class _YouTubeDownloaderState extends State<YouTubeDownloader> {
  String saveFolder = '';
  String? urlError;
  bool busy = false;
  final TextEditingController urlInput = TextEditingController();

  @override
  void initState() {
    super.initState();
    copyFolder();
  }

  @override
  void dispose() {
    urlInput.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    final uri = parseDownloadUrl(urlInput.text);
    if (uri == null) {
      setState(() => urlError = 'invalid_url'.tr());
      return;
    }
    if (!isSafeSaveDirectory(saveFolder)) {
      return;
    }

    setState(() {
      urlError = null;
      busy = true;
    });
    EasyLoading.show(status: 'downloading'.tr());
    try {
      final result = await runYtDlp(uri.toString(), saveFolder);
      if (!mounted) return;
      final failKey = switch (result.message) {
        'missing_tools' => 'missing_tools_message',
        'invalid_url' => 'invalid_url',
        'invalid_folder' => 'invalid_folder',
        _ => 'download_fail_message',
      };
      showResult(
        context,
        result.ok ? 'download_success'.tr() : 'download_fail'.tr(),
        result.ok ? 'download_success_message'.tr() : failKey.tr(),
      );
    } finally {
      EasyLoading.dismiss();
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('title'.tr()),
        actions: supportedLocales.entries
            .map(
              (entry) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: () => context.setLocale(entry.value),
                  child: Text(entry.key),
                ),
              ),
            )
            .toList(),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: EdgeInsets.symmetric(
                vertical: 32,
                horizontal: width > 800 ? 24 : 16,
              ),
              children: [
                Text('legal_notice'.tr(), style: textTheme.bodyMedium),
                const SizedBox(height: 24),
                TextField(
                  autofocus: true,
                  controller: urlInput,
                  enabled: !busy,
                  keyboardType: TextInputType.url,
                  onChanged: (_) {
                    setState(() => urlError = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'input_label'.tr(),
                    hintText: 'input_hint'.tr(),
                    errorText: urlError,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: busy
                      ? null
                      : () async {
                          final value = await selectFolder();
                          if (!mounted) return;
                          setState(() => saveFolder = value);
                        },
                  icon: const Icon(Icons.folder_open),
                  label: Text('select_folder'.tr()),
                ),
                if (saveFolder.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('${'save_to'.tr()} $saveFolder'),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: busy ||
                          parseDownloadUrl(urlInput.text) == null ||
                          saveFolder.isEmpty
                      ? null
                      : _download,
                  icon: const Icon(Icons.download),
                  label: Text('download'.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          child: Text(
            'copyright'.tr(),
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
        ),
      ),
    );
  }
}
