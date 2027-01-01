import 'config.dart';
import 'io/copy.dart';
import 'io/exec.dart';
import 'io/picker.dart';
import 'security/url.dart';
import 'ui/dialog.dart';
import 'package:flutter/foundation.dart';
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
  String? folderError;
  bool busy = false;
  bool preparingTools = true;
  final TextEditingController urlInput = TextEditingController();
  final DownloadController downloadController = DownloadController();
  late final Future<void> toolsReady;

  @override
  void initState() {
    super.initState();
    toolsReady = _prepareTools();
  }

  Future<void> _prepareTools() async {
    try {
      await copyFolder();
    } finally {
      if (mounted) {
        setState(() => preparingTools = false);
      }
    }
  }

  @override
  void dispose() {
    downloadController.cancel();
    urlInput.dispose();
    super.dispose();
  }

  Future<void> _chooseFolder() async {
    final value = await selectFolder();
    if (!mounted || value == null) {
      return;
    }
    if (!isSafeSaveDirectory(value)) {
      setState(() => folderError = 'invalid_folder'.tr());
      return;
    }
    setState(() {
      saveFolder = value;
      folderError = null;
    });
  }

  Future<void> _download() async {
    final uri = parseDownloadUrl(urlInput.text);
    if (uri == null) {
      setState(() => urlError = 'invalid_url'.tr());
      return;
    }
    if (!isSafeSaveDirectory(saveFolder)) {
      setState(() => folderError = 'invalid_folder'.tr());
      return;
    }

    downloadController.reset();
    setState(() {
      urlError = null;
      folderError = null;
      busy = true;
    });
    EasyLoading.show(status: 'downloading'.tr());
    try {
      await toolsReady;
      if (!mounted) return;
      if (downloadController.isCancelled) {
        showResult(
          context,
          'download_cancelled'.tr(),
          'download_cancelled_message'.tr(),
        );
        return;
      }
      final result = await downloadController.run(uri.toString(), saveFolder);
      if (!mounted) return;
      final failKey = switch (result.message) {
        'missing_tools' => 'missing_tools_message',
        'invalid_url' => 'invalid_url',
        'invalid_folder' => 'invalid_folder',
        'cancelled' => 'download_cancelled_message',
        'timeout' => 'download_timeout_message',
        _ => 'download_fail_message',
      };
      final failTitle = switch (result.message) {
        'cancelled' => 'download_cancelled',
        'missing_tools' => 'missing_tools',
        _ => 'download_fail',
      };
      showResult(
        context,
        result.ok ? 'download_success'.tr() : failTitle.tr(),
        result.ok ? 'download_success_message'.tr() : failKey.tr(),
      );
    } finally {
      EasyLoading.dismiss();
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  void _cancel() {
    downloadController.cancel();
    EasyLoading.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: Text('title'.tr())),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('web_unsupported'.tr()),
          ),
        ),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final textTheme = Theme.of(context).textTheme;
    final canDownload = !busy &&
        !preparingTools &&
        parseDownloadUrl(urlInput.text) != null &&
        isSafeSaveDirectory(saveFolder);

    return Scaffold(
      appBar: AppBar(
        title: Text('title'.tr()),
        actions: [
          for (final entry in supportedLocaleEntries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: busy ? null : () => context.setLocale(entry.locale),
                child: Text(entry.label),
              ),
            ),
        ],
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
                if (preparingTools) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Text('preparing_tools'.tr(), style: textTheme.bodyMedium),
                  const SizedBox(height: 24),
                ],
                TextField(
                  autofocus: true,
                  controller: urlInput,
                  enabled: !busy,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    setState(() => urlError = null);
                  },
                  onSubmitted: (_) {
                    if (canDownload) {
                      _download();
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'input_label'.tr(),
                    hintText: 'input_hint'.tr(),
                    errorText: urlError,
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: busy ? null : _chooseFolder,
                    icon: const Icon(Icons.folder_open),
                    label: Text('select_folder'.tr()),
                  ),
                ),
                if (folderError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    folderError!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                if (saveFolder.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('${'save_to'.tr()} $saveFolder'),
                ] else ...[
                  const SizedBox(height: 12),
                  Text('folder_empty'.tr(), style: textTheme.bodyMedium),
                ],
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: canDownload ? _download : null,
                      icon: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download),
                      label: Text('download'.tr()),
                    ),
                    if (busy)
                      OutlinedButton.icon(
                        onPressed: _cancel,
                        icon: const Icon(Icons.cancel_outlined),
                        label: Text('cancel'.tr()),
                      ),
                  ],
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
